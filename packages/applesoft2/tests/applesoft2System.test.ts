// ASOFT2.SYSTEM (applesoft2/src/system/): the system program run on the headless //e as ProDOS would start it (loaded at
// $2000, the MLI replaced by a trap at $BF00), then a program run through the stub it installed.
import { beforeAll, describe, expect, it } from "vitest";
import { HC_ADD_REGION, HC_REMOVE_REGION, HC_REMOVE_REGIONS } from "@/lib/hypercalls.lib";
import {
	REG_A_OFFSET,
	REG_PC_OFFSET,
	REG_SP_OFFSET,
	REG_STATUS_OFFSET,
	REG_X_OFFSET,
	REG_Y_OFFSET,
} from "@/virtualmachine/cpu/shared-memory";
import { assembleListing } from "@/lib/mini-assembler/listing";
import { compileApplesoft, MAGIC } from "applesoft2/compiler";
import { tokenizeApplesoft } from "applesoft2/tokenizer";
import {
	assembleMenuFx,
	boot,
	buildRuntime,
	residentBytes,
	BASIC_ESTK,
	BASIC_ORG,
	BASIC_HEAP_TOP,
	BASIC_WORKSPACE_SIZE,
	bindRuntime,
	dispatcherSymbols,
	PRODOS_BLOCK_SIZE,
	saplingBlocks,
	basicLc,
	residentSymbols,
	stubSymbols,
	examples,
	firmwareSymbols,
	systemFile,
	hasTsasm,
	KEYIN_LOOP,
	listerBytes,
	listerSize,
	listerSymbols,
	memorySymbols,
	MENU_FX,
	pc,
	readFileSync,
	runUntil,
	runtimeSymbols,
	runtimeSize,
	screenOutput,
	shellAlias,
	shellBasic,
	shellBload,
	shellBrun,
	shellCatalog,
	shellEcho,
	shellMd,
	shellCols,
	shellMem,
	shellType,
	shellMon,
	INITIAL_HIMEM,
	SHELL_ORG,
	RESIDENT_ORG,
	shellEdit,
	editAux,
	editSymbols,
	STUB,
	STUB_BASE,
	STUB_LC_VECTOR,
	STUB_RUN,
	typeKeys,
	type Machine,
} from "./applesoft2.helpers";

const SYSTEM = 0x2000;
const MLI = 0xbf00;
const BITMAP = 0xbf58;
const MLI_QUIT = 0x65;
const MLI_CREATE = 0xc0;
const MLI_DESTROY = 0xc1;
const MLI_RENAME = 0xc2;
const MLI_WRITE = 0xcb;
const LC_RAM_ON = 0xc08b;
const LC_ROM_ON = 0xc082;
const LC_ORG = 0xd000;
const BANKSEL = 0xc073;
const AUX_PROBE = 0x00fd;
const BANK_SIZE = 0x10000;
const BASIC_RUNTIME_MLI = 0xf7f3;
const STUB_PAGE_BITS = 0x0e; // $BC, $BD and $BE in the BITMAP's byte $BF6F
const STUB_MAP_BYTE = BITMAP + 23;
const STUB_ENTRIES_SIZE = STUB_LC_VECTOR + 2 - STUB;
const GETLN = 0xfd6a; // the command line's input: reached at each prompt
const PROMPT = 0x33; // monitor prompt character
const PROGRAM = 0x4000; // where the test's program is compiled for: not the command line's page
const PROGSTART = 0x0801; // BASIC's default program address
// The example programs (vm6502/examples) EDIT saves as the host compiles them
const CORPUS = [
	"demo.bas",
	"demo.applesoft.bas",
	"demo-intro.bas",
	"demo-keys.bas",
	"soundcard/play.mod.bas",
	"videocard/colours-40.bas",
	"videocard/colours-80.bas",
];
const CARRY = 0x01;
const ZERO = 0x02;
const NEGATIVE = 0x80;
const FILE_NOT_FOUND = 0x46;
const DUPLICATE_NAME = 0x47;
const DIRECTORY_NOT_FOUND = 0x44;
const EOF_ERROR = 0x4c;
const BAD_BUFFER = 0x56;
const IO_ERROR = 0x27;
const BAD_REFNUM = 0x43;
const PREFIX_BUFFER_SIZE = 64;
const TYPE_BIN = 0x06;
const TYPE_AS2 = 0xf1;
const RELOCATABLE = 0x0000; // the aux type of a command that goes where it fits
const RELOC_VERSION = 1; // as src/includes/abi.asm
const BLOCK_SIZE = PRODOS_BLOCK_SIZE;
const ECHO_AT = INITIAL_HIMEM - BLOCK_SIZE;
const HIMEM_MARKER = "HIMEM";
const isHimemMarker = (call: { cmd: number; region?: { name: string } }) =>
	call.cmd === HC_ADD_REGION && call.region?.name === HIMEM_MARKER;
const TYPE_TXT = 0x04;
const TYPE_DIR = 0x0f;
const STORAGE_SEEDLING = 0x01;
const STORAGE_SAPLING = 0x02;
const STORAGE_SUBDIRECTORY = 0x0d;
const STORAGE_VOLUME = 0x0f;
const CSW = 0x36;
const KSW = 0x38;
const SLOT_PAGE_BASE = 0xc0;
const SLOT = 3;
const ENTRY_SIZE = 0x27;
const BLOCK = 512;

/* ProDOS' calls the command line makes, served from a table of files (the headless machine has no ProDOS) */
type File = {
	type: number;
	aux: number;
	data: Uint8Array;
	storage?: number;
	beforeRead?: () => void;
	eofError?: number;
	reportedLength?: number;
	readErrorAt?: number;
	writeError?: number;
	close?: () => number;
};
type Files = {
	files: Map<string, File>;
	prefix: string;
	quit: boolean;
	fileInfoPaths?: string[];
	aliasReads?: number;
	aliasWriteError?: number;
	aliasRenameError?: number;
};

let runtime: Uint8Array;
let system: Uint8Array;

const word = (m: Machine, at: number) => m.bus.read(at) | (m.bus.read(at + 1) << 8);
const pathAt = (m: Machine, at: number) => {
	const length = m.bus.read(at);
	return String.fromCharCode(...Array.from({ length }, (_, i) => m.bus.read(at + 1 + i)));
};

/** Answers the MLI call the CPU is at (a JSR $BF00, the call number and the parameter block after it) and returns from it. */
const mli = (m: Machine, fs: Files, open: { file?: File; at: number }) => {
	const sp = 0x100 + m.regs.getUint8(REG_SP_OFFSET);
	const ret = m.bus.read(sp + 1) | (m.bus.read(sp + 2) << 8);
	const call = m.bus.read(ret + 1);
	const parms = word(m, ret + 2);
	let error = 0;
	const lookup = () => fs.files.get(pathAt(m, word(m, parms + 1)));
	if (call === 0xca) open.file?.beforeRead?.();
	if (call === MLI_QUIT) fs.quit = true;
	else if (call === MLI_CREATE) {
		const path = pathAt(m, word(m, parms + 1));
		const fullPath = path.startsWith("/") ? path : fs.prefix + path;
		const parent = fs.files.get(fullPath.slice(0, fullPath.lastIndexOf("/")));
		expect(m.bus.read(parms)).toBe(7);
		expect(m.bus.read(parms + 3)).toBe(0xc3);
		const fileType = m.bus.read(parms + 4);
		const storage = m.bus.read(parms + 7);
		expect(word(m, parms + 5)).toBe(0);
		expect(storage).toBe(fileType === TYPE_DIR ? STORAGE_SUBDIRECTORY : STORAGE_SEEDLING);
		if (parent?.type !== TYPE_DIR) error = DIRECTORY_NOT_FOUND;
		else if (fs.files.has(fullPath)) error = DUPLICATE_NAME;
		else
			fs.files.set(fullPath, {
				type: fileType,
				aux: 0,
				storage,
				data: fileType === TYPE_DIR ? directory([]) : new Uint8Array(),
				writeError: fs.aliasWriteError,
			});
	} else if (call === MLI_DESTROY) {
		if (!fs.files.delete(pathAt(m, word(m, parms + 1)))) error = FILE_NOT_FOUND;
	} else if (call === MLI_RENAME) {
		const oldPath = pathAt(m, word(m, parms + 1));
		const newPath = pathAt(m, word(m, parms + 3));
		const file = fs.files.get(oldPath);
		if (!file) error = FILE_NOT_FOUND;
		else if (fs.files.has(newPath)) error = DUPLICATE_NAME;
		else if (oldPath.endsWith("/ALIASES.TMP") && fs.aliasRenameError) error = fs.aliasRenameError;
		else {
			fs.files.set(newPath, file);
			fs.files.delete(oldPath);
		}
	} else if (call === 0xc4) {
		fs.fileInfoPaths?.push(pathAt(m, word(m, parms + 1)));
		const file = lookup();
		if (!file) error = FILE_NOT_FOUND;
		else {
			m.bus.write(parms + 4, file.type);
			m.bus.write(parms + 5, file.aux & 0xff);
			m.bus.write(parms + 6, file.aux >> 8);
			m.bus.write(parms + 7, file.storage ?? STORAGE_SEEDLING);
			const blocks =
				file.storage === STORAGE_SAPLING
					? saplingBlocks(file.data.length)
					: Math.max(1, Math.ceil(file.data.length / BLOCK_SIZE));
			m.bus.write(parms + 8, blocks & 0xff);
			m.bus.write(parms + 9, blocks >> 8);
		}
	} else if (call === 0xc8) {
		open.file = lookup();
		open.at = 0;
		if (pathAt(m, word(m, parms + 1)) === "/VOL/ALIASES") {
			fs.aliasReads = (fs.aliasReads ?? 0) + 1;
			for (let i = 0; i < 0x100; i++) m.bus.write(0x0200 + i, 0);
		}
		if (!open.file) error = FILE_NOT_FOUND;
		else m.bus.write(parms + 5, 1);
	} else if (call === 0xd1 && open.file) {
		error = open.file.eofError ?? 0;
		const length = open.file.reportedLength ?? open.file.data.length;
		m.bus.write(parms + 2, length & 0xff);
		m.bus.write(parms + 3, (length >> 8) & 0xff);
		m.bus.write(parms + 4, length >> 16);
	} else if (call === 0xca && open.file?.readErrorAt === open.at) {
		error = IO_ERROR;
	} else if (call === 0xca && open.file) {
		const buffer = word(m, parms + 2);
		if (open.file === fs.files.get("/VOL/BIN/BASIC")) {
			// Real ProDOS can use the monitor input page as scratch while loading a shell command.
			for (let i = 0; i < 0x100; i++) m.bus.write(0x0200 + i, 0);
		}
		const request = word(m, parms + 4);
		const chunk = open.file.data.subarray(open.at, open.at + request);
		chunk.forEach((byte, i) => m.bus.write(buffer + i, byte));
		open.at += chunk.length;
		m.bus.write(parms + 6, chunk.length & 0xff);
		m.bus.write(parms + 7, chunk.length >> 8);
		if (!chunk.length && request) error = EOF_ERROR; // as ProDOS: a short read is no error, only a read at the end is
	} else if (call === MLI_WRITE && open.file) {
		const buffer = word(m, parms + 2);
		const request = word(m, parms + 4);
		if (open.file.writeError) error = open.file.writeError;
		else {
			open.file.data = Uint8Array.from({ length: request }, (_, i) => m.bus.read(buffer + i));
			m.bus.write(parms + 6, request & 0xff);
			m.bus.write(parms + 7, request >> 8);
		}
	} else if (call === 0xcc && open.file) {
		error = open.file.close?.() ?? 0;
		if (!error) delete open.file;
	} else if (call === 0xc7) {
		const buffer = word(m, parms + 1);
		const lastPage = (buffer + PREFIX_BUFFER_SIZE - 1) >> 8;
		for (let page = buffer >> 8; page <= lastPage; page++) {
			if (page >= 0xc0 || m.bus.read(BITMAP + (page >> 3)) & (0x80 >> (page & 7))) {
				error = BAD_BUFFER;
				break;
			}
		}
		if (!error) {
			m.bus.write(buffer, fs.prefix.length);
			[...fs.prefix].forEach((c, i) => m.bus.write(buffer + 1 + i, c.charCodeAt(0)));
		}
	} else if (call === 0xc6) fs.prefix = pathAt(m, word(m, parms + 1)) + "/";
	m.regs.setUint8(REG_A_OFFSET, error);
	const status = m.regs.getUint8(REG_STATUS_OFFSET);
	m.regs.setUint8(REG_STATUS_OFFSET, error ? status | CARRY : status & ~CARRY);
	m.regs.setUint8(REG_SP_OFFSET, (sp - 0x100 + 2) & 0xff);
	m.regs.setUint16(REG_PC_OFFSET, ret + 4, true);
};

/** The directory's blocks: a header, then the entries (`name/` for a subdirectory) */
const directory = (names: string[]): Uint8Array => {
	const block = new Uint8Array(BLOCK);
	const put = (index: number, storage: number, name: string) => {
		const at = 4 + index * ENTRY_SIZE;
		block[at] = (storage << 4) | name.length;
		[...name].forEach((c, i) => (block[at + 1 + i] = c.charCodeAt(0)));
	};
	put(0, 0xf, "VOL");
	names.forEach((name, i) => put(i + 1, name.endsWith("/") ? 0xd : 0x1, name.replace("/", "")));
	return block;
};

/** The machine with the system program started as ProDOS would, up to the first prompt (or the QUIT). */
const bootSystem = (files: Files, bitmapByte = 0, setup?: (m: Machine) => void) => {
	const m = boot(true);
	runUntil(m, () => pc(m) === KEYIN_LOOP);
	system.forEach((byte, i) => m.bus.write(SYSTEM + i, byte));
	m.bus.write(STUB_MAP_BYTE, bitmapByte);
	setup?.(m);
	m.regs.setUint16(REG_PC_OFFSET, SYSTEM, true);
	go(m, files, () => pc(m) === GETLN);
	return m;
};

const opened: { file?: File; at: number } = { at: 0 };
/** Runs until `until`, serving the MLI calls, or until the program quits. */
const go = (m: Machine, files: Files, until: () => boolean) =>
	runUntil(
		m,
		() => {
			if (pc(m) === MLI) mli(m, files, opened);
			return files.quit || until();
		},
		60_000_000,
	);

/** A line typed at the prompt, run until the next prompt. */
const type = (m: Machine, files: Files, line: string) => {
	typeKeys(m, `${line}\n`);
	runUntil(m, () => pc(m) !== GETLN);
	go(m, files, () => pc(m) === GETLN);
	return screenOutput(m).join("\n");
};

const startBasic = (files: Files) => {
	const m = bootSystem(files);
	type(m, files, "BASIC");
	return m;
};

const newFiles = (): Files => ({
	files: new Map([
		["/VOL/BIN/BASIC", { type: TYPE_BIN, aux: RELOCATABLE, storage: STORAGE_SAPLING, data: shellBasic }],
		["/VOL/BIN/BASIC.LC", { type: TYPE_BIN, aux: LC_ORG, data: basicLc }],
		["/VOL/BIN/BLOAD", { type: TYPE_BIN, aux: RELOCATABLE, data: shellBload }],
		["/VOL/BIN/BRUN", { type: TYPE_BIN, aux: RELOCATABLE, data: shellBrun }],
	]),
	prefix: "/VOL/",
	quit: false,
});

const installProgram = (files: Files, name: string, source: string) => {
	const std = tokenizeApplesoft(source);
	const { bytes } = compileApplesoft(std.bytes, std.address, PROGRAM);
	files.files.set(name, { type: TYPE_BIN, aux: PROGRAM, data: bytes });
	return bytes;
};

describe.skipIf(!hasTsasm)("ASOFT2.SYSTEM", () => {
	beforeAll(() => {
		runtime = buildRuntime();
		system = systemFile;
	});

	const aliasPath = "/VOL/ALIASES";
	const aliasFiles = (aliases?: string) => {
		const files = newFiles();
		files.files.set("/VOL", { type: TYPE_DIR, aux: 0, storage: STORAGE_VOLUME, data: directory([]) });
		files.files.set("/VOL/BIN/ALIAS", { type: TYPE_BIN, aux: RELOCATABLE, data: shellAlias });
		files.files.set("/VOL/BIN/ECHO", { type: TYPE_BIN, aux: RELOCATABLE, data: shellEcho });
		if (aliases !== undefined) files.files.set(aliasPath, { type: TYPE_TXT, aux: 0, data: Buffer.from(aliases) });
		return files;
	};
	const aliasText = (files: Files) => Buffer.from(files.files.get(aliasPath)!.data).toString();

	it("caches aliases from the startup volume and expands once before dispatch", () => {
		const files = aliasFiles('ECHO=ECHO default\r\nT=ECHO "Mixed Case"\nC=CD /OTHER\rHOME=ECHO shadow');
		const m = bootSystem(files);
		expect(type(m, files, 't "Tail Case"')).toContain('"Mixed Case" "Tail Case"');
		expect(type(m, files, "echo ARG")).toContain("default ARG");
		expect(type(m, files, "C")).toContain(">C");
		expect(files.prefix).toBe("/OTHER/");
		expect(type(m, files, "ECHO STILL")).toContain("default STILL");
		expect(files.aliasReads).toBe(1);
		expect(type(m, files, "HOME")).not.toContain("shadow");
	});

	it("creates, lists, changes and deletes persistent aliases", () => {
		const files = aliasFiles();
		const m = bootSystem(files);
		type(m, files, "ECHO TEST"); // caches a missing aliases file
		expect(type(m, files, 'ALIAS Hi=ECHO "Mixed Case"')).not.toContain("COMMAND EXIT");
		expect(aliasText(files)).toBe('Hi=ECHO "Mixed Case"\r');
		expect(type(m, files, "HI ARG")).toContain('"Mixed Case" ARG');
		expect(type(m, files, "ALIAS hi")).toContain('Hi=ECHO "Mixed Case"');
		expect(type(m, files, "ALIAS")).toContain('Hi=ECHO "Mixed Case"');
		expect(type(m, files, "ALIAS HI=ECHO new=tail")).not.toContain("COMMAND EXIT");
		expect(aliasText(files)).toBe("HI=ECHO new=tail\r");
		expect(type(m, files, "HI")).toContain("new=tail");
		expect(type(m, files, "ALIAS -d hi")).not.toContain("COMMAND EXIT");
		expect(aliasText(files)).toBe("");
		expect(files.files.has(aliasPath + ".TMP")).toBe(false);
		expect(files.files.has(aliasPath + ".BAK")).toBe(false);
	});

	it("keeps the previous file when writing or installing an alias edit fails", () => {
		const files = aliasFiles("HI=ECHO old\r");
		const m = bootSystem(files);
		files.aliasWriteError = IO_ERROR;
		expect(type(m, files, "ALIAS HI=ECHO change")).toContain("COMMAND EXIT $27");
		expect(aliasText(files)).toBe("HI=ECHO old\r");
		delete files.aliasWriteError;
		files.aliasRenameError = IO_ERROR;
		expect(type(m, files, "ALIAS HI=ECHO change")).toContain("COMMAND EXIT $27");
		expect(aliasText(files)).toBe("HI=ECHO old\r");
		expect(type(m, files, "HI")).toContain("old");
		expect(files.files.has(aliasPath + ".TMP")).toBe(false);
		expect(files.files.has(aliasPath + ".BAK")).toBe(false);
	});

	it("uses all four cache pages and rejects lines beyond the input buffer", () => {
		const line = "T=ECHO " + "X".repeat(244);
		const last = "END=ECHO last";
		const aliases = line + "\r" + "#".repeat(1024 - line.length - last.length - 2) + "\r" + last;
		const files = aliasFiles(aliases);
		const m = bootSystem(files);
		expect(type(m, files, "END")).toContain("last");
		expect(type(m, files, "T OVERFLOW")).toContain("ALIAS LINE TOO LONG");
	});

	it("protects BASIC's variables and heap while editing aliases from the shell", () => {
		const files = aliasFiles();
		installProgram(files, "DEMO", '10 N%=42: A$=CHR$(65)+"BC": STOP');
		const m = startBasic(files);
		expect(type(m, files, "RUN DEMO")).toContain("BREAK IN 10");
		type(m, files, "EXIT");
		const page = (start: number) => Array.from({ length: 0x100 }, (_, offset) => m.bus.read(start + offset));
		const variables = page(0x8000);
		const heap = page(BASIC_HEAP_TOP - 0x100);
		expect(type(m, files, "ALIAS B=BASIC")).not.toContain("COMMAND EXIT");
		expect(page(0x8000)).toEqual(variables);
		expect(page(BASIC_HEAP_TOP - 0x100)).toEqual(heap);
		expect(type(m, files, "B CONT")).toContain("CAN'T CONTINUE");
	});

	it("expands aliases once through BASIC's SHELL statement with the usual command restrictions", () => {
		const files = aliasFiles("LL=CATALOG -l\rCATALOG=ECHO SECOND EXPANSION\rSTOP=QUIT\r");
		files.files.set("/VOL/BIN/CATALOG", { type: TYPE_BIN, aux: RELOCATABLE, data: shellCatalog });
		files.files.get("/VOL")!.data = directory(["ALIASES", "BIN/"]);
		installProgram(files, "DEMO", '10 SHELL "LL /VOL": SHELL "STOP"');
		const m = startBasic(files);
		const listing = type(m, files, "RUN DEMO");
		expect(listing).toContain("name             typ    bytes modified");
		expect(listing).toContain("ALIASES");
		expect(listing).not.toContain("SECOND EXPANSION");
		expect(listing).toContain("NOT FROM A PROGRAM");
		expect(files.quit).toBe(false);
		expect(type(m, files, "HELP")).toContain("SHELL COMMAND");
		expect(type(m, files, "LL /VOL")).toContain("?SYNTAX ERROR");
		expect(type(m, files, "SHELL LL /VOL")).toContain("name             typ    bytes modified");
	});

	it("rejects an oversized alias file and still runs ordinary disk commands", () => {
		const files = aliasFiles("ECHO=ECHO SHOULD NOT EXPAND\r".padEnd(1025, "#"));
		const m = bootSystem(files);
		const output = type(m, files, "ECHO plain");
		expect(output).toContain("ALIASES READ $4B");
		expect(output).toMatch(/\nplain$/);
		expect(type(m, files, "ALIAS ECHO=ECHO edited")).toContain("COMMAND EXIT $4B");
		expect(files.files.get(aliasPath)?.data).toHaveLength(1025);
	});

	it("runs relocatable MD at the shell prompt and returns ProDOS creation errors", () => {
		const files = newFiles();
		files.files.set("/VOL/BIN/MD", { type: TYPE_BIN, aux: RELOCATABLE, data: shellMd });
		files.files.set("/VOL", { type: TYPE_DIR, aux: 0, storage: STORAGE_VOLUME, data: directory([]) });
		const m = bootSystem(files);

		expect(type(m, files, "md work")).toMatch(/>md work$/);
		expect(files.files.get("/VOL/WORK")?.storage).toBe(STORAGE_SUBDIRECTORY);
		expect(type(m, files, 'MD "/VOL/WORK/CHILD"')).toMatch(/>MD "\/VOL\/WORK\/CHILD"$/);
		expect(files.files.get("/VOL/WORK/CHILD")?.storage).toBe(STORAGE_SUBDIRECTORY);
		type(m, files, 'MD "work/with space"  ');
		expect(files.files.get("/VOL/WORK/WITH SPACE")?.storage).toBe(STORAGE_SUBDIRECTORY);
		const maxPath = "A".repeat(64);
		type(m, files, `MD "${maxPath}"`);
		expect(files.files.get(`/VOL/${maxPath}`)?.storage).toBe(STORAGE_SUBDIRECTORY);
		expect(files.prefix).toBe("/VOL/");

		expect(type(m, files, "MD WORK")).toMatch(/\?COMMAND EXIT \$47$/);
		expect(type(m, files, "MD /VOL/MISSING/CHILD")).toMatch(/\?COMMAND EXIT \$44$/);
		for (const line of [
			"MD",
			'MD ""',
			'MD "UNFINISHED',
			"MD EXTRA ARG",
			'MD "EXTRA" ARG',
			`MD ${"A".repeat(65)}`,
		]) {
			expect(type(m, files, line)).toMatch(/\?COMMAND EXIT \$40$/);
		}
	});

	it("displays a text file with TYPE and reports its errors", () => {
		const files = newFiles();
		files.files.set("/VOL/BIN/TYPE", { type: TYPE_BIN, aux: RELOCATABLE, data: shellType });
		files.files.set("/VOL", { type: TYPE_DIR, aux: 0, storage: STORAGE_VOLUME, data: directory([]) });
		const text = new TextEncoder().encode(
			`HELLO\rWORLD\n\x01!\r${"X".repeat(30)}\r`.repeat(1) + `${"Y".repeat(30)}\r`.repeat(6),
		);
		files.files.set("/VOL/NOTES", { type: TYPE_BIN, aux: 0, data: text });
		files.files.set("/VOL/WORK", { type: TYPE_DIR, aux: 0, storage: STORAGE_SUBDIRECTORY, data: directory([]) });
		const m = bootSystem(files);

		const out = type(m, files, "type /vol/notes");
		expect(out).toContain(`HELLO\nWORLD!\n${"X".repeat(30)}\n${"Y".repeat(30)}\n`);
		expect(type(m, files, 'TYPE "/VOL/NOTES"')).toContain("HELLO");
		expect(type(m, files, 'TYPE "/vol/notes   " ignored')).toContain("HELLO");
		expect(type(m, files, 'TYPE "/vol/notes')).toContain("HELLO");
		const maxPath = "A".repeat(64);
		files.files.set(maxPath, { type: TYPE_TXT, aux: 0, data: text });
		expect(type(m, files, `TYPE ${maxPath}B`)).toContain("HELLO");
		expect(type(m, files, "TYPE")).toContain("USAGE: TYPE PATH");
		expect(type(m, files, "TYPE /VOL/MISSING")).toMatch(/\?COMMAND EXIT \$46$/);
		expect(type(m, files, "TYPE /VOL/WORK")).toMatch(/NOT A FILE\n\?COMMAND EXIT \$4B$/);
	});

	it('runs the monitor with MON, its "!" lines through the shell, the rest filtered, until Q', () => {
		const files = newFiles();
		files.files.set("/VOL/BIN/MON", { type: TYPE_BIN, aux: RELOCATABLE, data: shellMon });
		files.files.set("/VOL/BIN/ECHO", { type: TYPE_BIN, aux: RELOCATABLE, data: shellEcho });
		files.files.set("/VOL", { type: TYPE_DIR, aux: 0, storage: STORAGE_VOLUME, data: directory([]) });
		const m = bootSystem(files);

		expect(type(m, files, "MON X")).toContain("USAGE: MON");
		for (const line of [
			"MON",
			"300:C1 C2",
			"300.301",
			"!ECHO FROM THE SHELL",
			"300",
			"\x03", // Ctrl-C, the ROM's BASIC: rejected
			"300R", // the cassette: rejected
			"0\x0b", // Ctrl-K: IN#0, harmless now
			"301:c3", // lower case, upper-cased for the monitor
			"300.301",
			"\x19", // Ctrl-Y: a new prompt
			"q",
			"ECHO BACK",
		]) {
			type(m, files, line);
		}
		expect(screenOutput(m).slice(-16)).toEqual([
			"0300- C1 C2",
			"*!ECHO FROM THE SHELL",
			"FROM THE SHELL",
			"*300",
			"0300- C1",
			"*",
			"*300R",
			"*0",
			"*301:c3",
			"*300.301",
			"0300- C1 C3",
			"*",
			" 00 00 00 00 00 00",
			"*q",
			">ECHO BACK",
			"BACK",
		]);
	});

	it("reads decimal and hexadecimal COLS arguments through ReadInt", () => {
		const files = newFiles();
		files.files.set("/VOL/BIN/COLS", { type: TYPE_BIN, aux: RELOCATABLE, data: shellCols });
		files.files.set("/VOL", { type: TYPE_DIR, aux: 0, storage: STORAGE_VOLUME, data: directory([]) });
		const m = bootSystem(files);

		const answer = (line: string) => type(m, files, line).split(`>${line}`).pop();
		for (const line of [
			"COLS",
			"COLS 41",
			"COLS 4",
			"COLS 040x",
			"COLS 80 x",
			"COLS 99999",
			"COLS 65576",
			"COLS 296",
			"COLS $",
			"COLS $ 28",
			"COLS $28G",
			"COLS $10028",
		]) {
			expect(answer(line)).toContain("USAGE: COLS 40|80");
		}
		for (const line of ["COLS 40", "COLS   40  ", "COLS 080", "COLS $28", "COLS   $0028  "]) {
			expect(answer(line)).not.toContain("USAGE");
		}
	});

	it("reads a bare word, upper-cased, through the shell's ReadWord service", () => {
		const files = newFiles();
		const { entry, shellSelectors } = dispatcherSymbols();
		const commandAddress = 0x9000;
		const result = 0x6100;
		const buffer = 0x6400;
		const PATH_ARGS = 0x06;
		const PATH_DEST = 0x08;
		files.files.set("/VOL", { type: TYPE_DIR, aux: 0, storage: STORAGE_VOLUME, data: directory([]) });
		files.files.set("/VOL/BIN/WORD", {
			type: TYPE_BIN,
			aux: commandAddress,
			data: assembleListing(
				commandAddress,
				[
					`STX ${PATH_ARGS}`,
					`STY ${PATH_ARGS + 1}`,
					`LDA #${buffer & 0xff}`,
					`STA ${PATH_DEST}`,
					`LDA #${buffer >> 8}`,
					`STA ${PATH_DEST + 1}`,
					"LDY #0",
					`JSR ${entry}`,
					`.DB ${shellSelectors.READWORD!}`,
					`STA ${result}`,
					`STX ${result + 1}`,
					"PHP",
					"PLA",
					`STA ${result + 2}`,
					"LDA #0",
					"RTS",
				].join("\n"),
			),
		});
		const m = bootSystem(files);
		const read = (line: string) => {
			type(m, files, line);
			const length = m.bus.read(buffer);
			return {
				carry: m.bus.read(result + 2) & CARRY,
				stop: m.bus.read(result),
				length: m.bus.read(result + 1),
				text: String.fromCharCode(...Array.from({ length }, (_, i) => m.bus.read(buffer + 1 + i))),
			};
		};

		expect(read("WORD  abC-1=x")).toMatchObject({
			carry: 0,
			length: 5,
			text: "ABC-1",
			stop: "=".charCodeAt(0) | 0x80,
		});
		expect(read("WORD name value")).toMatchObject({
			carry: 0,
			length: 4,
			text: "NAME",
			stop: " ".charCodeAt(0) | 0x80,
		});
		expect(read("WORD end")).toMatchObject({ carry: 0, length: 3, text: "END", stop: 0x8d });
		for (const line of ["WORD", "WORD   ", "WORD =x", `WORD ${"A".repeat(65)}`]) {
			expect(read(line).carry).toBe(CARRY);
		}
	});

	it("boots and runs a disk command without BASIC or BASIC.LC", () => {
		const files = aliasFiles();
		files.files.delete("/VOL/BIN/BASIC");
		files.files.delete("/VOL/BIN/BASIC.LC");
		const m = bootSystem(files);
		expect(m.bus.read(PROMPT) & 0x7f).toBe(">".charCodeAt(0));
		expect(screenOutput(m)).toEqual([`APPLESOFT2 ${MAGIC[1]}.0`, "256K RAM", "HELP FOR THE COMMANDS"]);
		expect(m.bus.read(STUB_MAP_BYTE) & STUB_PAGE_BITS).toBe(STUB_PAGE_BITS);
		expect(m.bus.auxbank2.slice(0, listerBytes.length)).not.toEqual(listerBytes); // BASIC's: not installed yet
		expect(m.bus.read(STUB)).toBe(0x4c); // JMP to DISPATCH
		expect(m.bus.read(STUB_RUN)).toBe(0x4c); // JMP to LCENTER
		const regions = m.hypercalls.filter((call) => call.cmd === HC_ADD_REGION).map((call) => call.region);
		const stubRegions = regions.filter(({ start }) => start >= STUB_BASE && start < MLI);
		expect(stubRegions).toHaveLength(3);
		for (const { size } of stubRegions) {
			expect(size).toBeGreaterThan(0);
			expect(size).toBeLessThanOrEqual(0x100);
		}
		const [helpers, stub, data] = stubRegions;
		expect(regions.filter((r) => r.name !== HIMEM_MARKER)).toEqual([
			{ name: "Asoft2 Regions", start: INITIAL_HIMEM, size: 0x100, bank: 0 },
			{ name: "Asoft2 Shell", start: SHELL_ORG, size: 0x700, bank: 0 },
			{ name: "Asoft2 Kernel", start: RESIDENT_ORG, size: residentBytes.length - (RESIDENT_ORG - SHELL_ORG), bank: 0 },
			{ name: "Asoft2 Stub Helpers", start: STUB_BASE, size: helpers!.size, bank: 0 },
			{ name: "Asoft2 Stub", start: STUB, size: stub!.size, bank: 0 },
			{ name: "Asoft2 Stub Data", start: STUB + 0x100, size: data!.size, bank: 0 },
			{ name: "Asoft2 Shell Arguments", start: RESIDENT_ORG - 0x100, size: 0x100, bank: 0 },
			{ name: "Asoft2 Directory and String Scratch Buf", start: 0xb600, size: 0x200, bank: 0 },
			{ name: "Asoft2 ProDOS I/O Buf", start: 0xb800, size: 0x400, bank: 0 },
			{ name: "Asoft2 Aux Monitor", start: 0xf800, size: 0x800, bank: 1 },
		]);
		expect(type(m, files, "ECHO ready")).toMatch(/\nready$/);
	});

	it("enters an address supplied by a language-card client", () => {
		const m = bootSystem(newFiles());
		const entry = LC_ORG + 0x100;
		const result = PROGRAM + 0x100;
		const client = assembleListing(entry, `STA ${result}\nSTX ${result + 1}\nRTS`);
		m.bus.altZp = true;
		m.bus.read(LC_RAM_ON);
		m.bus.read(LC_RAM_ON);
		client.forEach((byte, i) => m.bus.write(entry + i, byte));
		m.bus.read(LC_ROM_ON);
		m.bus.altZp = false;

		const caller = assembleListing(PROGRAM, `LDA #$12\nLDX #$34\nJSR ${STUB_RUN}`);
		const call = () => {
			m.bus.load(PROGRAM, caller);
			m.regs.setUint16(REG_PC_OFFSET, PROGRAM, true);
			runUntil(m, () => pc(m) === PROGRAM + caller.length);
		};
		call();
		expect(word(m, result)).toBe(0);
		m.bus.write(STUB_LC_VECTOR, entry & 0xff);
		m.bus.write(STUB_LC_VECTOR + 1, entry >> 8);
		call();
		expect(word(m, result)).toBe(0x3412);
		expect(m.bus.altZp).toBe(false);
	});

	it("reports 128K when the auxiliary bank selector has no effect", () => {
		const m = bootSystem(newFiles(), 0, ({ bus }) => {
			bus.selectAuxBank = () => {};
		});
		expect(screenOutput(m)).toContain("128K RAM");
	});

	it.each([
		{ name: "stock", total: 128, ranges: "NONE", selectors: new Map([[0, 1]]) },
		{ name: "default VM", total: 256, ranges: "$01-$02" },
		{
			name: "sparse",
			total: 256,
			ranges: "$09 $FF",
			selectors: new Map([
				[0, 1],
				[9, 2],
				[0xfe, 2],
				[0xff, 3],
			]),
		},
	])("shows the $name RAM inventory through MEM", ({ total, ranges, selectors }) => {
		const files = newFiles();
		files.files.set("/VOL/BIN/MEM", { type: TYPE_BIN, aux: RELOCATABLE, data: shellMem });
		const m = bootSystem(files, 0, ({ bus }) => {
			if (!selectors) return;
			const select = bus.selectAuxBank.bind(bus);
			bus.selectAuxBank = (bank) => {
				const mapped = selectors.get(bank - 1);
				if (mapped !== undefined) select(mapped);
				else bus.auxMemBank = bus.lastAuxBank + 1;
			};
		});
		expect(type(m, files, "MEM").split("\n").slice(-4)).toEqual([
			`${total}K RAM`,
			"AUX BANK $00 USED BY APPLESOFT2",
			"EXPANSION BANKS",
			ranges,
		]);
		expect(m.bus.readPhysical(BANKSEL)).toBe(0);
	});

	it("shows live MAIN and AUX reservations in MEM MAP and releases its own image", () => {
		const files = newFiles();
		files.files.set("/VOL/BIN/MEM", { type: TYPE_BIN, aux: RELOCATABLE, storage: STORAGE_SAPLING, data: shellMem });
		const m = bootSystem(files);
		const table = memorySymbols().REGIONS!;
		const { memorySpaces } = dispatcherSymbols();
		// Put a lease in the last slot beyond empty records.
		const last = table + 31 * 8;
		const lease = Uint8Array.of(memorySpaces.AUXBANK!, 0xff, 0, 0, 7, 0, 42, 0);
		m.bus.load(last, lease);
		const pages = saplingBlocks(shellMem.length) * 2;
		const top = INITIAL_HIMEM >> 8;
		const hex = (n: number) => n.toString(16).toUpperCase().padStart(2, "0");
		const self = `MAIN     $00 $${hex(top - pages)}-$${hex(top - 1)}${String(pages * 256).padStart(6)} $01 MEM`;
		const lines = type(m, files, "mem map   ").split("\n").slice(-16);
		expect(lines).toEqual([
			"SPACE    SEL PAGES   BYTES OWNER",
			"MAIN     $00 $00-$02   768 SYSTEM",
			"MAIN     $00 $04-$07  1024 SYSTEM",
			`MAIN     $00 $${hex(top)}-$BF${String(0xc000 - INITIAL_HIMEM).padStart(6)} SYSTEM`,
			"AUX      $00 $00-$01   512 SYSTEM",
			"AUX      $00 $04-$07  1024 SYSTEM",
			"AUX      $00 $BC-$BE   768 SYSTEM",
			"MAIN LC1 $00 $D0-$DF  4096 SYSTEM",
			"MAIN LC2 $00 $D0-$DF  4096 SYSTEM",
			"MAIN LC* $00 $E0-$FF  8192 SYSTEM",
			"AUX LC1  $00 $D0-$DF  4096 SYSTEM",
			"AUX LC2  $00 $D0-$DF  4096 SYSTEM",
			"AUX LC*  $00 $E0-$FF  8192 SYSTEM",
			self,
			"AUX BANK $FF ALL     65536 $07",
			"UNLISTED MEMORY IS UNCLASSIFIED",
		]);
		expect(m.bus.readPhysical(table + 12 * 8)).toBe(0);
		expect(Array.from(m.bus.readPhysicalRange(last, 8))).toEqual(Array.from(lease));
		expect(m.bus.readPhysical(BANKSEL)).toBe(0);
		expect(type(m, files, "MEM MAP EXTRA")).toContain("USAGE: MEM [MAP]");
		expect(type(m, files, "MEM MA")).toContain("USAGE: MEM [MAP]");
	});

	it("unwinds BASIC startup when only the command image fits in the reservation table", () => {
		const files = newFiles();
		const m = bootSystem(files);
		const table = memorySymbols().REGIONS!;
		const { AUXBANK } = dispatcherSymbols().memorySpaces;
		for (let slot = 13; slot < 32; slot++) m.bus.write(table + slot * 8, AUXBANK!);
		files.files.get("/VOL/BIN/BASIC.LC")!.beforeRead = () => {
			throw new Error("runtime installation started without a workspace");
		};
		expect(type(m, files, "BASIC")).toContain("?PROGRAM TOO BIG");
		expect(m.bus.read(table + 12 * 8)).toBe(0);
		expect(m.bus.read(residentSymbols().HIMEMPAGE!)).toBe(INITIAL_HIMEM >> 8);
		expect(m.bus.read(PROMPT) & 0x7f).toBe(">".charCodeAt(0));
	});

	it("rebinds a fresh BASIC session and the cached runtime across a gap below the image", () => {
		const files = newFiles();
		installProgram(files, "DEMO", '10 FOR I=1 TO 2: PRINT I*3: NEXT\n20 STOP\n30 PRINT "RESUMED"');
		const m = startBasic(files);
		type(m, files, "RUN DEMO");
		expect(type(m, files, "LIST 20")).toMatch(/\]LIST 20\n 20  STOP$/);
		type(m, files, "EXIT");
		// Poison the next workspace so a stale LOADED or READY byte is visible.
		m.bus.load(BASIC_HEAP_TOP - 0x100, new Uint8Array(BASIC_WORKSPACE_SIZE).fill(0xff));
		const guard = memorySymbols().REGIONS! + 31 * 8;
		const page = (BASIC_ORG >> 8) - 1;
		// Occupy the page after the loader has placed BASIC but before it requests its workspace.
		files.files.get("/VOL/BIN/BASIC")!.beforeRead = () => {
			m.bus.load(guard, Uint8Array.of(dispatcherSymbols().memorySpaces.MAIN!, 0, page, 1, 7, 0, 42, 0));
			m.bus.write(page << 8, 0xa5);
		};
		type(m, files, "BASIC");
		expect(m.bus.read(residentSymbols().HIMEMPAGE!)).toBe((BASIC_HEAP_TOP >> 8) - 1);
		expect(type(m, files, "LIST")).toContain("NO PROGRAM");
		expect(type(m, files, "CONT")).toContain("CAN'T CONTINUE");
		expect(type(m, files, "RUN DEMO")).toMatch(/\n3\n6/);
		const listing = type(m, files, "LIST 20-30").split("]LIST 20-30").at(-1)!;
		expect(listing).toContain(" 20  STOP");
		expect(listing).toContain("RESUMED");
		expect(listing).not.toContain("FOR");
		expect(type(m, files, "CONT")).toMatch(/\nRESUMED$/);
		type(m, files, "EXIT");
		expect(m.bus.read(page << 8)).toBe(0xa5);
		expect(m.bus.read(guard)).toBe(dispatcherSymbols().memorySpaces.MAIN);
	});

	it("holds the BASIC workspace and stacks across a child and releases them on EXIT", () => {
		const files = newFiles();
		files.files.set("/VOL/BIN/MEM", { type: TYPE_BIN, aux: RELOCATABLE, storage: STORAGE_SAPLING, data: shellMem });
		const m = startBasic(files);
		const table = memorySymbols().REGIONS!;
		const parent = table + 12 * 8;
		const workspace = parent + 8;
		const before = Array.from(m.bus.readPhysicalRange(parent, 16));
		expect(before.slice(8, 13)).toEqual([
			dispatcherSymbols().memorySpaces.MAIN,
			0,
			BASIC_HEAP_TOP >> 8,
			(BASIC_ORG - BASIC_HEAP_TOP) >> 8,
			1,
		]);
		const output = type(m, files, "SHELL MEM MAP");
		expect(output).toMatch(/(MAIN +\$00 \$..-\$.. +\d+ \$01\n){2}MAIN +\$00 \$..-\$.. +\d+ \$02 MEM\n/);
		expect(Array.from(m.bus.readPhysicalRange(parent, 16))).toEqual(before);
		expect(m.bus.readPhysical(workspace + 8)).toBe(0);
		type(m, files, "EXIT");
		expect(m.bus.readPhysical(parent)).toBe(0);
		expect(m.bus.readPhysical(workspace)).toBe(0);
		expect(m.bus.read(residentSymbols().HIMEMPAGE!)).toBe(INITIAL_HIMEM >> 8);
	});

	it("wraps MEM output between ranges on a 40-column screen", () => {
		const files = newFiles();
		files.files.set("/VOL/BIN/MEM", { type: TYPE_BIN, aux: RELOCATABLE, data: shellMem });
		const m = bootSystem(files);
		const bitmap = residentSymbols().RAM_INFO! + 2;
		for (const start of [1, 4, 7, 10, 13, 16]) {
			for (const selector of [start, start + 1]) {
				const byte = bitmap + (selector >> 3);
				m.bus.write(byte, m.bus.read(byte) | (1 << (selector & 7)));
			}
		}
		expect(type(m, files, "MEM").split("\n").slice(-2)).toEqual([
			"$01-$02 $04-$05 $07-$08 $0A-$0B $0D-$0E",
			"$10-$11",
		]);
	});

	it("reports sparse auxiliary banks to callers without counting mirrors or changing their contents", () => {
		const bank0 = BANK_SIZE + AUX_PROBE;
		const bankFF = 3 * BANK_SIZE + AUX_PROBE;
		const m = bootSystem(newFiles(), 0, ({ bus }) => {
			bus.writePhysical(bank0, 0x16);
			bus.writePhysical(bankFF, 0x73);
			const select = bus.selectAuxBank.bind(bus);
			bus.selectAuxBank = (bank) => {
				const selector = bank - 1;
				if (selector === 0 || selector === 0x80) select(1);
				else if (selector === 0xff) select(3);
				else bus.auxMemBank = bus.lastAuxBank + 1; // Unmapped auxiliary RAM reads zero and ignores writes.
			};
		});
		expect(screenOutput(m)).toContain("192K RAM");
		expect(m.bus.readPhysical(BANKSEL)).toBe(0);
		expect(m.bus.readPhysical(bank0)).toBe(0x16);
		expect(m.bus.readPhysical(bankFF)).toBe(0x73);

		const { entry, kernelSelectors } = dispatcherSymbols();
		const caller = assembleListing(PROGRAM, `JSR ${entry}\n.DB ${kernelSelectors.GETRAMINFO}`);
		m.bus.load(PROGRAM, caller);
		m.regs.setUint16(REG_PC_OFFSET, PROGRAM, true);
		runUntil(m, () => pc(m) === PROGRAM + caller.length);

		expect(m.regs.getUint8(REG_STATUS_OFFSET) & CARRY).toBe(0);
		const info = m.regs.getUint8(REG_A_OFFSET) | (m.regs.getUint8(REG_X_OFFSET) << 8);
		expect(word(m, info)).toBe(192);
		const bitmap = new Uint8Array(32);
		bitmap[0] = 0x01;
		bitmap[31] = 0x80;
		expect(m.bus.readPhysicalRange(info + 2, bitmap.length)).toEqual(bitmap);
	});

	it("exposes the unified reservation table and allocates contiguous MAIN pages within child bounds", () => {
		const m = bootSystem(newFiles(), 0, ({ bus }) => {
			bus.load(INITIAL_HIMEM, new Uint8Array(0x100).fill(0xff));
		});
		const { entry, kernelSelectors, memoryOps, memoryErrors, memorySpaces, memoryRegionFlags } = dispatcherSymbols();
		const call = (op: number, arg = 0, space = 0) => {
			const code = assembleListing(
				PROGRAM,
				`LDY #${space}\nLDX #${arg}\nLDA #${op}\nJSR ${entry}\n.DB ${kernelSelectors.MEMORY}`,
			);
			m.bus.load(PROGRAM, code);
			m.regs.setUint16(REG_PC_OFFSET, PROGRAM, true);
			runUntil(m, () => pc(m) === PROGRAM + code.length);
			return {
				a: m.regs.getUint8(REG_A_OFFSET),
				x: m.regs.getUint8(REG_X_OFFSET),
				carry: m.regs.getUint8(REG_STATUS_OFFSET) & CARRY,
			};
		};
		const table = call(memoryOps.GETREGIONS!);
		expect(table.carry).toBe(0);
		const pointer = table.a | (table.x << 8);
		const count = m.regs.getUint8(REG_Y_OFFSET);
		const recordSize = 8;
		expect(pointer).toBe(INITIAL_HIMEM);
		expect(count).toBe(32);
		const records = Array.from({ length: count }, (_, index) =>
			Array.from(m.bus.readPhysicalRange(pointer + index * recordSize, recordSize)),
		);
		const fixed = [
			[memorySpaces.MAIN, 0, 0, 3],
			[memorySpaces.MAIN, 0, 4, 4],
			[memorySpaces.MAIN, 0, INITIAL_HIMEM >> 8, 0xc0 - (INITIAL_HIMEM >> 8)],
			[memorySpaces.AUX, 0, 0, 2],
			[memorySpaces.AUX, 0, 4, 4],
			[memorySpaces.AUX, 0, STUB_BASE >> 8, 3],
			[memorySpaces.MAINLC1, 0, 0xd0, 0x10],
			[memorySpaces.MAINLC2, 0, 0xd0, 0x10],
			[memorySpaces.MAINLCSHARED, 0, 0xe0, 0x20],
			[memorySpaces.AUXLC1, 0, 0xd0, 0x10],
			[memorySpaces.AUXLC2, 0, 0xd0, 0x10],
			[memorySpaces.AUXLCSHARED, 0, 0xe0, 0x20],
		].map((r) => [...r, 0, memoryRegionFlags.FIXED, 0, 0]);
		expect(records.slice(0, fixed.length)).toEqual(fixed);
		expect(records.slice(fixed.length)).toEqual(
			Array.from({ length: count - fixed.length }, () => Array(recordSize).fill(0)),
		);
		expect(call(memoryOps.MAINBOUNDS!)).toEqual({ a: 3, x: INITIAL_HIMEM >> 8, carry: 0 });
		const { LOADMODE, LOADBASE, LOADTOP, HIMEMPAGE } = residentSymbols();
		m.bus.write(LOADMODE!, 0x80);
		m.bus.write(LOADBASE!, 0x40);
		m.bus.write(LOADTOP!, 0x80);
		m.bus.write(HIMEMPAGE!, 0x70);
		expect(call(memoryOps.MAINBOUNDS!)).toEqual({ a: 0x40, x: 0x70, carry: 0 });
		m.bus.write(HIMEMPAGE!, 0x90);
		expect(call(memoryOps.MAINBOUNDS!)).toEqual({ a: 0x40, x: 0x80, carry: 0 });
		m.bus.write(LOADBASE!, 0x81);
		expect(call(memoryOps.MAINBOUNDS!)).toEqual({ a: 0x80, x: 0x80, carry: 0 });
		expect(call(memoryOps.FREEMEM! + 1)).toMatchObject({ a: memoryErrors.INVALIDOP, carry: CARRY });
		expect(call(0xff)).toMatchObject({ a: memoryErrors.INVALIDOP, carry: CARRY });
		const alloc = (pages: number) => call(memoryOps.ALLOCMEM!, pages, memorySpaces.MAIN!);
		m.bus.write(LOADBASE!, 0x7d);
		expect(alloc(3)).toMatchObject({ a: memoryErrors.NOOWNER, carry: CARRY });
		m.bus.write(stubSymbols().CURRENT_OWNER!, 1);
		expect(call(memoryOps.ALLOCMEM!, 1, memorySpaces.AUX!)).toMatchObject({
			a: memoryErrors.INVALIDBANK,
			carry: CARRY,
		});
		expect(alloc(0)).toMatchObject({ a: memoryErrors.NOMEMORY, carry: CARRY });
		expect(alloc(4)).toMatchObject({ a: memoryErrors.NOMEMORY, carry: CARRY });
		const guard = pointer + 31 * recordSize;
		m.bus.load(guard, Uint8Array.of(memorySpaces.MAIN!, 0, 0x7f, 1, 7, 0, 42, 0));
		expect(alloc(3)).toMatchObject({ a: memoryErrors.NOMEMORY, carry: CARRY });
		expect(m.bus.read(HIMEMPAGE!)).toBe(0x90);
		const first = pointer + fixed.length * recordSize;
		const result = alloc(2);
		expect(result.carry).toBe(0);
		expect(m.regs.getUint8(REG_Y_OFFSET)).toBe(0x7d);
		expect(Array.from(m.bus.readPhysicalRange(first, 5))).toEqual([memorySpaces.MAIN, 0, 0x7d, 2, 1]);
		expect(result.a | (result.x << 8)).toBe(word(m, first + 6));
		expect(word(m, first + 6)).not.toBe(0);
		expect(m.bus.read(HIMEMPAGE!)).toBe(0x7d);
		expect(alloc(1)).toMatchObject({ a: memoryErrors.NOMEMORY, carry: CARRY });
		expect(m.bus.read(guard)).toBe(memorySpaces.MAIN);
	});

	it("resizes an owned image in place and preserves its claim on failure", () => {
		const m = bootSystem(newFiles());
		const { entry, kernelSelectors, loadErrors, imageOps, memorySpaces } = dispatcherSymbols();
		const { REGIONS, NEXT_HANDLE } = memorySymbols();
		const request = PROGRAM + 0x100;
		const owner = stubSymbols().CURRENT_OWNER!;
		const start = 0x60fd;
		const limit = 0x6500;
		const recordSize = 8;
		const first = REGIONS! + 12 * recordSize;
		const handleAddress = request + 12;
		const call = (op: number, size: number, at = start) => {
			const code = assembleListing(
				PROGRAM,
				`LDA #${request & 0xff}\nLDX #${request >> 8}\nLDY #${op}\nJSR ${entry}\n.DB ${kernelSelectors.LOADIMAGE}`,
			);
			m.bus.load(PROGRAM, code);
			const words = [start, limit, at, size];
			m.bus.load(request + 4, Uint8Array.from(words.flatMap((value) => [value & 0xff, value >> 8])));
			m.regs.setUint16(REG_PC_OFFSET, PROGRAM, true);
			runUntil(m, () => pc(m) === PROGRAM + code.length);
			return {
				a: m.regs.getUint8(REG_A_OFFSET),
				flags: m.regs.getUint8(REG_STATUS_OFFSET) & (CARRY | 0x40),
			};
		};
		m.bus.write(owner, 1);
		const claim = imageOps.CLAIM!;
		const resize = imageOps.RESIZE!;
		expect(call(resize, 3)).toEqual({ a: loadErrors.INVALIDCLAIM, flags: CARRY });
		expect(call(claim, 3).flags).toBe(0);
		const handle = word(m, handleAddress);
		expect(handle).not.toBe(0);
		expect(m.bus.read(first + 3)).toBe(1);

		// Scramble the occupied ranges and fill every slot. The nearest MAIN claim starts at $6300.
		for (let i = 13; i < 32; i++) m.bus.write(REGIONS! + i * recordSize, memorySpaces.AUXBANK!);
		m.bus.load(REGIONS! + 13 * recordSize, Uint8Array.of(memorySpaces.MAIN!, 0, 0x64, 1, 7, 0, 50, 0));
		m.bus.load(REGIONS! + 31 * recordSize, Uint8Array.of(memorySpaces.MAIN!, 0, 0x63, 1, 7, 0, 51, 0));
		m.bus.load(NEXT_HANDLE!, Uint8Array.of(0xff, 0xff));
		const exact = 0x6300 - start;
		expect(call(resize, exact).flags).toBe(0);
		expect(m.bus.read(first + 3)).toBe(3);
		const snapshot = () => m.bus.readPhysicalRange(REGIONS!, 32 * recordSize);
		const grown = snapshot();
		for (const size of [0, exact + 1, 0xffff]) {
			expect(call(resize, size)).toEqual({ a: loadErrors.TOOLARGE, flags: CARRY });
			expect(snapshot()).toEqual(grown);
		}
		expect(call(resize, 3, 0x6100)).toEqual({ a: loadErrors.INVALIDCLAIM, flags: CARRY });
		m.bus.write(owner, 2);
		expect(call(resize, 3)).toEqual({ a: loadErrors.INVALIDCLAIM, flags: CARRY });
		expect(snapshot()).toEqual(grown);
		m.bus.write(owner, 1);
		expect(call(resize, 3).flags).toBe(0);
		expect(m.bus.read(first + 3)).toBe(1);
		expect(word(m, handleAddress)).toBe(handle);
		expect(word(m, NEXT_HANDLE!)).toBe(0xffff);
	});

	it("grants the largest eligible MAIN range and returns its live record", () => {
		const m = bootSystem(newFiles());
		const { entry, kernelSelectors, memoryOps, memoryErrors, memorySpaces } = dispatcherSymbols();
		const { REGIONS, NEXT_HANDLE } = memorySymbols();
		const { LOADMODE, LOADBASE, LOADTOP, HIMEMPAGE } = residentSymbols();
		const owner = stubSymbols().CURRENT_OWNER!;
		const largest = (space = memorySpaces.MAIN!) => {
			const code = assembleListing(
				PROGRAM,
				`LDY #${space}\nLDA #${memoryOps.ALLOCLARGEST}\nJSR ${entry}\n.DB ${kernelSelectors.MEMORY}`,
			);
			m.bus.load(PROGRAM, code);
			m.regs.setUint16(REG_PC_OFFSET, PROGRAM, true);
			runUntil(m, () => pc(m) === PROGRAM + code.length);
			const a = m.regs.getUint8(REG_A_OFFSET);
			if (m.regs.getUint8(REG_STATUS_OFFSET) & CARRY) return a;
			const record = a | (m.regs.getUint8(REG_X_OFFSET) << 8);
			expect(word(m, record + 6)).toBe(word(m, NEXT_HANDLE!));
			expect(m.regs.getUint8(REG_Y_OFFSET)).toBe(m.bus.read(record + 2));
			expect(m.bus.read(HIMEMPAGE!)).toBe(m.bus.read(record + 2));
			return Array.from(m.bus.readPhysicalRange(record, 5));
		};
		const snapshot = () => [
			m.bus.read(HIMEMPAGE!),
			word(m, NEXT_HANDLE!),
			...m.bus.readPhysicalRange(REGIONS!, 256),
		];
		const initial = snapshot();
		expect(largest()).toBe(memoryErrors.NOOWNER);
		m.bus.write(owner, 1);
		expect(largest(memorySpaces.AUX!)).toBe(memoryErrors.INVALIDBANK);
		expect(snapshot()).toEqual(initial);
		m.bus.write(LOADMODE!, 0x80);
		m.bus.write(LOADBASE!, 0x40);
		m.bus.write(LOADTOP!, 0x80);
		const main = memorySpaces.MAIN!;
		const put = (slot: number, space: number, page: number, count: number) =>
			m.bus.load(REGIONS! + slot * 8, Uint8Array.of(space, 0, page, count, 7, 0, slot, 0));
		put(31, main, 0x41, 1);
		put(28, main, 0x70, 2);
		put(22, memorySpaces.AUX!, 0x40, 4);
		put(13, main, 0x3f, 2);
		const blocked = snapshot();
		expect(largest()).toBe(memoryErrors.NOMEMORY);
		expect(snapshot()).toEqual(blocked);
		put(13, main, 0x3f, 1);
		expect(largest()).toEqual([main, 0, 0x40, 1, 1]);
		const empty = snapshot();
		expect(largest()).toBe(memoryErrors.NOMEMORY);
		expect(snapshot()).toEqual(empty);
		m.bus.write(LOADMODE!, 0);
		expect(largest()).toEqual([main, 0, 0x08, 0x3f - 0x08, 1]);
		for (let i = 12; i < 32; i++) put(i, memorySpaces.AUX!, i, 1);
		m.bus.write(HIMEMPAGE!, INITIAL_HIMEM >> 8);
		const full = snapshot();
		expect(largest()).toBe(memoryErrors.TABLEFULL);
		expect(snapshot()).toEqual(full);
	});

	it("frees only live owned MAIN allocations and recovers the contiguous HIMEM window", () => {
		const m = bootSystem(newFiles());
		const { entry, kernelSelectors, memoryOps, memoryErrors, memorySpaces, memoryRegionFlags } =
			dispatcherSymbols();
		const { REGIONS, NEXT_HANDLE } = memorySymbols();
		const { HIMEMPAGE, LOADMODE, LOADBASE, LOADTOP } = residentSymbols();
		const owner = stubSymbols().CURRENT_OWNER!;
		const table = REGIONS!;
		const recordSize = 8;
		const handleOffset = 6;
		const imagePage = 0x90;
		const image = table + 12 * recordSize;
		const first = image + recordSize;
		const call = (op: number, x = 0, y = 0) => {
			const code = assembleListing(
				PROGRAM,
				`LDX #${x}\nLDY #${y}\nLDA #${op}\nJSR ${entry}\n.DB ${kernelSelectors.MEMORY}`,
			);
			m.bus.load(PROGRAM, code);
			m.regs.setUint16(REG_PC_OFFSET, PROGRAM, true);
			runUntil(m, () => pc(m) === PROGRAM + code.length);
			return {
				a: m.regs.getUint8(REG_A_OFFSET),
				x: m.regs.getUint8(REG_X_OFFSET),
				y: m.regs.getUint8(REG_Y_OFFSET),
				carry: m.regs.getUint8(REG_STATUS_OFFSET) & CARRY,
			};
		};
		const handle = ({ a, x }: { a: number; x: number }) => a | (x << 8);
		const free = (id: number) => call(memoryOps.FREEMEM!, id & 0xff, id >> 8);
		const alloc = (pages: number) => call(memoryOps.ALLOCMEM!, pages, memorySpaces.MAIN!);
		const himem = () => m.bus.read(HIMEMPAGE!);
		const snapshot = () => ({
			himem: himem(),
			handle: word(m, NEXT_HANDLE!),
			regions: m.bus.readPhysicalRange(table, 0x100),
			markers: m.hypercalls.filter(isHimemMarker).length,
		});
		const rejects = (id: number, error: number) => {
			const before = snapshot();
			expect(free(id)).toMatchObject({ a: error, carry: CARRY });
			expect(snapshot()).toEqual(before);
		};

		m.bus.write(owner, 1);
		m.bus.write(0x05, INITIAL_HIMEM >> 8); // CMD_HIMEM
		m.bus.write(HIMEMPAGE!, imagePage);
		m.bus.write(LOADMODE!, 0x80);
		m.bus.write(LOADBASE!, 0x70);
		m.bus.write(LOADTOP!, 0x8e);
		// The command and its retained LoadImage record use separate release paths.
		const imageHandle = 0x00fe;
		const retainedHandle = 0x00ff;
		m.bus.load(image, Uint8Array.of(memorySpaces.MAIN!, 0, imagePage, 1, 1, 0, imageHandle, 0));
		m.bus.load(
			table + 31 * recordSize,
			Uint8Array.of(memorySpaces.MAIN!, 0, 0x60, 1, 1, memoryRegionFlags.IMAGE!, retainedHandle, 0),
		);
		m.bus.write(NEXT_HANDLE!, 0xff);

		const high = alloc(1);
		expect(high).toMatchObject({ carry: 0, y: 0x8d });
		expect(handle(high)).toBe(0x0100);
		const low = alloc(2);
		expect(low).toMatchObject({ carry: 0, y: 0x8b });
		const bank = call(memoryOps.ALLOCBANK!);
		expect(bank.carry).toBe(0);
		rejects(0, memoryErrors.INVALIDHANDLE!);
		rejects(imageHandle, memoryErrors.INVALIDHANDLE!);
		rejects(retainedHandle, memoryErrors.INVALIDHANDLE!);
		rejects(handle(bank), memoryErrors.INVALIDHANDLE!);
		m.bus.write(owner, 2);
		rejects(handle(low), memoryErrors.NOTOWNER!);
		m.bus.write(owner, 1);

		expect(free(handle(high)).carry).toBe(0);
		expect(m.bus.read(first)).toBe(0);
		expect(himem()).toBe(low.y);
		const largest = call(memoryOps.ALLOCLARGEST!, 0, memorySpaces.MAIN!);
		expect(largest).toMatchObject({ carry: 0, y: 0x70 });
		expect(handle(largest)).toBe(first); // The vacated slot is reused with a new handle.
		const largestHandle = word(m, first + handleOffset);
		rejects(handle(high), memoryErrors.INVALIDHANDLE!);
		expect(free(largestHandle).carry).toBe(0);
		expect(himem()).toBe(low.y);
		expect(free(handle(low)).carry).toBe(0);
		expect(himem()).toBe(imagePage);
		expect(call(memoryOps.MAINBOUNDS!)).toMatchObject({ a: 0x70, x: 0x8e, carry: 0 });
		expect(m.hypercalls.filter(isHimemMarker).at(-1)?.region?.start).toBe(imagePage << 8);
		expect(m.bus.read(image)).toBe(memorySpaces.MAIN);
	});

	it("returns the largest MAIN allocation to the shell even on command error", () => {
		const files = newFiles();
		const { entry, kernelSelectors, memoryOps, memorySpaces } = dispatcherSymbols();
		const at = BASIC_HEAP_TOP - BLOCK_SIZE;
		const marker = 0x6100;
		const data = assembleListing(
			at,
			[
				`LDY #${memorySpaces.MAIN}`,
				`LDA #${memoryOps.ALLOCLARGEST}`,
				`JSR ${entry}`,
				`.DB ${kernelSelectors.MEMORY}`,
				`STY ${marker}`,
				"STA $06",
				"STX $07",
				"LDY #3",
				"LDA ($06),Y",
				`STA ${marker + 1}`,
				"LDA #7",
				"RTS",
			].join("\n"),
		);
		files.files.set("/VOL/BIN/LARGEST", { type: TYPE_BIN, aux: at, data });
		const m = bootSystem(files);
		for (let i = 0; i < 2; i++) {
			m.bus.write(marker, 0);
			expect(type(m, files, "LARGEST")).toContain("COMMAND EXIT $07");
			expect(m.bus.read(marker)).toBe(0x08);
			expect(m.bus.read(marker + 1)).toBe((at >> 8) - 0x08);
			expect(m.bus.read(residentSymbols().HIMEMPAGE!)).toBe(INITIAL_HIMEM >> 8);
			expect(m.bus.read(memorySymbols().REGIONS! + 13 * 8)).toBe(0);
		}
		installProgram(files, "DEMO", '10 DIM A%(20): A%(0)=42: S$="KE"+"PT": STOP\n20 PRINT S$;A%(0)');
		type(m, files, "BASIC");
		expect(type(m, files, "RUN DEMO")).toContain("BREAK IN 10");
		m.bus.write(marker, 0);
		expect(type(m, files, "SHELL LARGEST")).toContain("COMMAND EXIT $07");
		const page = m.bus.read(marker);
		expect(page).toBeGreaterThanOrEqual(0x80);
		expect(page + m.bus.read(marker + 1)).toBe(at >> 8);
		expect(m.bus.read(residentSymbols().HIMEMPAGE!)).toBe(BASIC_HEAP_TOP >> 8);
		expect(type(m, files, "CONT")).toContain("KEPT42");
	});

	it("allocates MAIN downward across unordered claims without filling interior gaps", () => {
		const m = bootSystem(newFiles());
		const { memorySpaces, memoryErrors } = dispatcherSymbols();
		const { LOWPAGE, LIMITPAGE } = residentSymbols();
		const { ALLOC_MAIN, REGIONS, RELEASE_OWNER, NEXT_HANDLE } = memorySymbols();
		const owner = stubSymbols().CURRENT_OWNER!;
		const invoke = (address: number, pages = 0, first = 0) => {
			// Load X last so the allocator cannot depend on incoming Z for the page count.
			const code = assembleListing(PROGRAM, `LDA #${pages}\nLDX #${first}\nJSR ${address}`);
			m.bus.load(PROGRAM, code);
			m.regs.setUint16(REG_PC_OFFSET, PROGRAM, true);
			runUntil(m, () => pc(m) === PROGRAM + code.length);
			return [m.regs.getUint8(REG_A_OFFSET), m.regs.getUint8(REG_STATUS_OFFSET) & CARRY];
		};
		const alloc = (pages: number, first = 0) => invoke(ALLOC_MAIN!, pages, first);
		const snapshot = () => Array.from(m.bus.readPhysicalRange(REGIONS!, 256));
		m.bus.write(LOWPAGE!, 0x40);
		m.bus.write(LIMITPAGE!, 0x80);
		expect(alloc(1)).toEqual([memoryErrors.NOOWNER, CARRY]);
		m.bus.write(owner, 1);
		expect(alloc(4, 0x70)).toEqual([0x70, 0]);
		expect(alloc(2, 0x78)).toEqual([0x78, 0]);
		const parent = snapshot();
		m.bus.write(owner, 2);
		expect(alloc(2)).toEqual([0x6e, 0]);
		expect(snapshot().slice(14 * 8, 14 * 8 + 5)).toEqual([memorySpaces.MAIN, 0, 0x6e, 2, 2]);
		const live = snapshot();
		const handle = word(m, NEXT_HANDLE!);
		expect(alloc(1, 0x70)).toEqual([memoryErrors.BUSY, CARRY]);
		for (const [pages, first] of [[0, 0x60], [0x2f, 0], [1, 0x3f], [2, 0x7f], [0xff, 0x50]] as const) {
			expect(alloc(pages, first)).toEqual([memoryErrors.NOMEMORY, CARRY]);
		}
		expect(snapshot()).toEqual(live);
		expect(word(m, NEXT_HANDLE!)).toBe(handle);
		expect(alloc(0x2e)).toEqual([0x40, 0]);
		invoke(RELEASE_OWNER!);
		expect(snapshot().slice(0, 14 * 8)).toEqual(parent.slice(0, 14 * 8));
		expect(alloc(2)).toEqual([0x6e, 0]);
	});

	it("reserves command pages before READ and unwinds exact fits and failed reads", () => {
		const files = newFiles();
		const m = bootSystem(files);
		const table = memorySymbols().REGIONS!;
		const { memorySpaces } = dispatcherSymbols();
		const first = table + 12 * 8;
		const fixed = Array.from(m.bus.readPhysicalRange(table, first - table));
		const record = () => Array.from(m.bus.readPhysicalRange(first, 8));
		const check = (file: File, expected: number[]) => {
			let live: number[] = [];
			files.files.set("/VOL/BIN/PROBE", {
				...file,
				beforeRead: () => {
					live = record();
				},
			});
			type(m, files, "PROBE");
			if (expected.length) expect(live.slice(0, expected.length)).toEqual(expected);
			else expect(live).toEqual([]);
			expect(record()[0]).toBe(0);
			expect(m.bus.read(stubSymbols().CURRENT_OWNER!)).toBe(0);
			expect(Array.from(m.bus.readPhysicalRange(table, first - table))).toEqual(fixed);
		};
		const data = new Uint8Array(0x100);
		data.set([0xa9, 0, 0x60]);
		const file = { type: TYPE_BIN, aux: INITIAL_HIMEM - data.length, data };
		const main = memorySpaces.MAIN!;
		check(file, [main, 0, file.aux >> 8, 1, 1, 0]);
		check({ ...file, readErrorAt: 0 }, [main, 0, file.aux >> 8, 1, 1, 0]);
		check({ ...file, aux: RELOCATABLE, data: shellEcho }, [main, 0, ECHO_AT >> 8, 2, 1, 0]);
		check({ ...file, aux: RELOCATABLE }, [main, 0, ECHO_AT >> 8, 2, 1, 0]);
		// Alias lookup has warmed the empty cache. A rejected image must never reach READ.
		const scratch = new Uint8Array(BLOCK_SIZE).fill(0x55);
		m.bus.load(0xb600, scratch);
		check({ ...file, aux: INITIAL_HIMEM }, []);
		check({ ...file, aux: 0xb600 }, []);
		expect(Array.from(m.bus.readPhysicalRange(0xb600, BLOCK_SIZE))).toEqual(Array.from(scratch));
		m.bus.write(file.aux, 0x55);
		check({ ...file, data: new Uint8Array(data.length + 1) }, []);
		check({ ...file, data: new Uint8Array(0x10001) }, []);
		check({ ...file, data: new Uint8Array(0xffff) }, []);
		expect(m.bus.read(file.aux)).toBe(0x55);
		// A live range in the candidate window must win even when HIMEM would allow the load.
		m.bus.load(first, Uint8Array.of(main, 0, file.aux >> 8, 1, 2, 0, 1, 0));
		files.files.set("/VOL/BIN/PROBE", file);
		const before = record();
		type(m, files, "PROBE");
		expect(record()).toEqual(before);
		expect(m.bus.read(file.aux)).toBe(0x55);
		// With the same claim in place, the relocatable image must move below it.
		let placed: number[] = [];
		files.files.set("/VOL/BIN/ECHO", {
			type: TYPE_BIN,
			aux: RELOCATABLE,
			data: shellEcho,
			beforeRead: () => {
				placed = Array.from(m.bus.readPhysicalRange(first + 8, 5));
			},
		});
		expect(type(m, files, "ECHO MOVED")).toMatch(/\nMOVED$/);
		expect(placed).toEqual([main, 0, (file.aux - BLOCK_SIZE) >> 8, 2, 1]);
		expect(record()).toEqual(before);
		expect(m.bus.read(file.aux)).toBe(0x55);
		expect(m.bus.read(first + 8)).toBe(0);
		for (let i = 0; i < 20; i++) m.bus.write(first + i * 8, memorySpaces.AUXBANK!);
		type(m, files, "PROBE");
		expect(m.bus.read(file.aux)).toBe(0x55);
		expect(m.bus.read(stubSymbols().CURRENT_OWNER!)).toBe(0);
	});

	it("leases expansion banks by physical selector with nested owner cleanup and stale-handle rejection", () => {
		const files = newFiles();
		const { entry, kernelSelectors, shellSelectors, memoryOps, memoryErrors, memoryBankStates } =
			dispatcherSymbols();
		const results = 0x6100;
		const line = 0x6200;
		const parentHandle = results;
		const call = (op: number, slot: number, arg?: number) => [
			...(arg === undefined ? [] : [`LDX #${arg}`]),
			`LDA #${op}`,
			`JSR ${entry}`,
			`.DB ${kernelSelectors.MEMORY}`,
			`STA ${results + slot * 4}`,
			`STX ${results + slot * 4 + 1}`,
			`STY ${results + slot * 4 + 2}`,
			"PHP",
			"PLA",
			`STA ${results + slot * 4 + 3}`,
		];
		const handle = [`LDX ${parentHandle}`, `LDY ${parentHandle + 1}`];
		const file = (addr: number, code: string[]) => ({
			type: TYPE_BIN,
			aux: addr,
			data: assembleListing(addr, code.join("\n")),
		});
		files.files.set(
			"/VOL/BIN/CHILD",
			file(0x8f00, [
				...call(memoryOps.RESERVEBANK!, 1, 9),
				...handle,
				...call(memoryOps.FREEBANK!, 2),
				...call(memoryOps.ALLOCBANK!, 3),
				...call(memoryOps.ALLOCBANK!, 4),
				"LDA #7",
				"RTS",
			]),
		);
		files.files.set(
			"/VOL/BIN/PARENT",
			file(0x9000, [
				...call(memoryOps.ALLOCBANK!, 0),
				`LDA #${line & 0xff}`,
				`LDX #${line >> 8}`,
				`JSR ${entry}`,
				`.DB ${shellSelectors.EXECUTE}`,
				...call(memoryOps.BANKSTATE!, 5, 9),
				...call(memoryOps.BANKSTATE!, 6, 0xff),
				...handle,
				...call(memoryOps.FREEBANK!, 7),
				...handle,
				...call(memoryOps.FREEBANK!, 8),
				...call(memoryOps.RESERVEBANK!, 9, 0xff),
				...call(memoryOps.RESERVEBANK!, 10, 0xfe),
				...call(memoryOps.RESERVEBANK!, 11, 0),
				"LDA #0",
				"RTS",
			]),
		);
		const m = bootSystem(files, 0, ({ bus }) => {
			const select = bus.selectAuxBank.bind(bus);
			bus.selectAuxBank = (bank) => {
				const selector = bank - 1;
				if (selector === 0) select(1);
				else if (selector === 9 || selector === 0xfe) select(2);
				else if (selector === 0xff) select(3);
				else bus.auxMemBank = bus.lastAuxBank + 1;
			};
		});
		m.bus.load(
			line,
			Uint8Array.from("CHILD\r", (char) => char.charCodeAt(0)),
		);
		const regions = memorySymbols().REGIONS!;
		const active = () =>
			Array.from({ length: 20 }, (_, i) => Array.from(m.bus.readPhysicalRange(regions + (12 + i) * 8, 5))).filter(
				([space]) => space,
			);
		let nested: number[][] = [];
		files.files.get("/VOL/BIN/CHILD")!.close = () => {
			nested = active();
			return 0;
		};
		const result = (slot: number) => Array.from(m.bus.readPhysicalRange(results + slot * 4, 4));
		const status = (slot: number) => result(slot)[3]! & CARRY;
		const error = (slot: number, code: number) => {
			expect(status(slot)).toBe(CARRY);
			expect(result(slot)[0]).toBe(code);
		};
		type(m, files, "PARENT");
		const { MAIN, AUXBANK } = dispatcherSymbols().memorySpaces;
		expect(nested).toEqual([
			[MAIN, 0, 0x90, 1, 1],
			[AUXBANK, 9, 0, 0, 1],
			[MAIN, 0, 0x8f, 1, 2],
		]);
		expect(active()).toEqual([]);
		expect(result(0).slice(0, 3)).toEqual([2, 0, 9]);
		expect(status(0)).toBe(0);
		error(1, memoryErrors.BUSY!);
		error(2, memoryErrors.NOTOWNER!);
		expect(result(3).slice(0, 3)).toEqual([4, 0, 0xff]);
		expect(status(3)).toBe(0);
		error(4, memoryErrors.NOMEMORY!);
		expect(result(5).slice(0, 2)).toEqual([memoryBankStates.LEASED, 1]);
		expect(result(6).slice(0, 2)).toEqual([memoryBankStates.AVAILABLE, 0]);
		expect(status(7)).toBe(0);
		error(8, memoryErrors.INVALIDHANDLE!);
		expect(result(9).slice(0, 3)).toEqual([5, 0, 0xff]);
		expect(status(9)).toBe(0);
		error(10, memoryErrors.INVALIDBANK!);
		error(11, memoryErrors.INVALIDBANK!);
		expect(m.bus.readPhysical(BANKSEL)).toBe(0);
		// Owner depth is reused, but handles are not; both banks must be available again.
		type(m, files, "PARENT");
		expect(result(0).slice(0, 3)).toEqual([7, 0, 9]);
		expect(result(3).slice(0, 3)).toEqual([9, 0, 0xff]);
		expect(result(9).slice(0, 3)).toEqual([10, 0, 0xff]);
	});

	it("distinguishes expansion table exhaustion, absent RAM and exhausted handles without modifying leases", () => {
		const m = bootSystem(newFiles(), 0, ({ bus }) => {
			bus.selectAuxBank = () => {}; // stock 128K
		});
		const { entry, kernelSelectors, memoryOps, memoryErrors, memoryBankStates, memorySpaces } = dispatcherSymbols();
		const call = (op: number, low = 0, high = 0) => {
			const code = assembleListing(
				PROGRAM,
				`LDX #${low}\nLDY #${high}\nLDA #${op}\nJSR ${entry}\n.DB ${kernelSelectors.MEMORY}`,
			);
			m.bus.load(PROGRAM, code);
			m.regs.setUint16(REG_PC_OFFSET, PROGRAM, true);
			runUntil(m, () => pc(m) === PROGRAM + code.length);
			return {
				a: m.regs.getUint8(REG_A_OFFSET),
				x: m.regs.getUint8(REG_X_OFFSET),
				y: m.regs.getUint8(REG_Y_OFFSET),
				carry: m.regs.getUint8(REG_STATUS_OFFSET) & CARRY,
			};
		};
		const error = (op: number, expected: number, low = 0, high = 0) =>
			expect(call(op, low, high)).toMatchObject({ a: expected, carry: CARRY });
		// Exercise the internal lookup's register contract on every return path.
		const find = (selector: number, expected: number, flags: number) => {
			const sentinel = 0xa5;
			const code = assembleListing(
				PROGRAM,
				`LDX #${sentinel}\nLDA #${selector}\nJSR ${memorySymbols().FIND_BANK}`,
			);
			m.bus.load(PROGRAM, code);
			m.regs.setUint16(REG_PC_OFFSET, PROGRAM, true);
			runUntil(m, () => pc(m) === PROGRAM + code.length);
			expect(m.regs.getUint8(REG_A_OFFSET)).toBe(expected);
			expect(m.regs.getUint8(REG_X_OFFSET)).toBe(sentinel);
			expect(m.regs.getUint8(REG_STATUS_OFFSET) & (ZERO | NEGATIVE)).toBe(flags);
		};
		expect(memoryBankStates).toMatchObject({ AVAILABLE: 0, ABSENT: 1, SYSTEM: 2, LEASED: 0x80 });
		find(0, memoryBankStates.SYSTEM!, 0);
		find(1, memoryBankStates.ABSENT!, 0);
		expect(call(memoryOps.BANKSTATE!, 0)).toMatchObject({ a: memoryBankStates.SYSTEM, x: 0, carry: 0 });
		expect(call(memoryOps.BANKSTATE!, 1)).toMatchObject({ a: memoryBankStates.ABSENT, x: 0, carry: 0 });
		error(memoryOps.ALLOCBANK!, memoryErrors.NOMEMORY!);

		const table = call(memoryOps.GETREGIONS!);
		expect(table.carry).toBe(0);
		const pointer = table.a | (table.x << 8);
		const recordSize = 8;
		const record = (slot: number) => Array.from(m.bus.readPhysicalRange(pointer + slot * recordSize, recordSize));
		const fixedCount = 12;
		const fixed = Array.from({ length: fixedCount }, (_, slot) => record(slot));
		const dynamicCount = table.y - fixedCount;

		// Supply a synthetic inventory only for the allocator test; no actual MMU accesses are made.
		const bitmap = residentSymbols().RAM_INFO! + 2;
		m.bus.write(bitmap, 0xff);
		m.bus.write(bitmap + 1, 0xff);
		m.bus.write(bitmap + 2, 0x3f); // selectors 1..21 exist (capacity plus one)
		error(memoryOps.ALLOCBANK!, memoryErrors.NOOWNER!);
		m.bus.write(stubSymbols().CURRENT_OWNER!, 1);
		for (let selector = 1; selector <= dynamicCount; selector++)
			expect(call(memoryOps.ALLOCBANK!)).toEqual({ a: selector, x: 0, y: selector, carry: 0 });
		const spare = dynamicCount + 1;
		for (let index = 0; index < dynamicCount; index++) {
			const selector = index + 1;
			expect(record(fixedCount + index)).toEqual([memorySpaces.AUXBANK, selector, 0, 0, 1, 0, selector, 0]);
		}
		find(spare, memoryBankStates.AVAILABLE!, ZERO);
		find(2, memoryBankStates.LEASED!, NEGATIVE);
		error(memoryOps.ALLOCBANK!, memoryErrors.TABLEFULL!);
		expect(call(memoryOps.BANKSTATE!, spare)).toMatchObject({ a: memoryBankStates.AVAILABLE, x: 0, carry: 0 });
		error(memoryOps.FREEBANK!, memoryErrors.INVALIDHANDLE!, 0);
		expect(call(memoryOps.FREEBANK!, dynamicCount)).toMatchObject({ carry: 0 });
		expect(record(table.y - 1)[0]).toBe(memorySpaces.UNUSED);
		expect(call(memoryOps.RESERVEBANK!, dynamicCount)).toEqual({
			a: spare, x: 0, y: dynamicCount, carry: 0,
		});
		expect(call(memoryOps.FREEBANK!, 1)).toMatchObject({ carry: 0 });
		expect(record(fixedCount)[0]).toBe(memorySpaces.UNUSED);
		// Force the counter near its limit to check the full word and non-recycling policy.
		const counter = memorySymbols().NEXT_HANDLE!;
		m.bus.write(counter, 0xfe);
		m.bus.write(counter + 1, 0xff);
		expect(call(memoryOps.RESERVEBANK!, spare)).toEqual({ a: 0xff, x: 0xff, y: spare, carry: 0 });
		expect(record(fixedCount)).toEqual([memorySpaces.AUXBANK, spare, 0, 0, 1, 0, 0xff, 0xff]);
		error(memoryOps.FREEBANK!, memoryErrors.INVALIDHANDLE!, 0xff, 0);
		expect(call(memoryOps.FREEBANK!, 0xff, 0xff)).toMatchObject({ carry: 0 });
		error(memoryOps.ALLOCBANK!, memoryErrors.HANDLEEXHAUSTED!);
		expect(call(memoryOps.BANKSTATE!, spare)).toMatchObject({ a: memoryBankStates.AVAILABLE, x: 0, carry: 0 });
		expect(call(memoryOps.BANKSTATE!, 2)).toMatchObject({ a: memoryBankStates.LEASED, x: 1, carry: 0 });
		expect(word(m, counter)).toBe(0xffff);
		expect(record(fixedCount)[0]).toBe(memorySpaces.UNUSED);
		expect(Array.from({ length: fixedCount }, (_, slot) => record(slot))).toEqual(fixed);
		expect(m.bus.readPhysical(BANKSEL)).toBe(0);
	});

	it("disconnects /RAM and copies the stub to aux RAM", () => {
		const NODEV = 0xbf10;
		const DEVADR32 = 0xbf26;
		const DEVCNT = 0xbf31;
		const DEVLST = 0xbf32;
		const RAM_DRIVER = 0xff00; // any address but NODEV's
		const NO_DEVICE = 0xbe00;
		const units = [0x60, 0xbf, 0x70]; // S6D1, /RAM (S3D2), S7D1
		const m = bootSystem(newFiles(), 0, (m) => {
			m.bus.write(NODEV, NO_DEVICE & 0xff);
			m.bus.write(NODEV + 1, NO_DEVICE >> 8);
			m.bus.write(DEVADR32, RAM_DRIVER & 0xff);
			m.bus.write(DEVADR32 + 1, RAM_DRIVER >> 8);
			m.bus.write(DEVCNT, units.length - 1);
			units.forEach((unit, i) => m.bus.write(DEVLST + i, unit));
		});
		// what runs on both sides of the crossing: the entries and the trampoline (the dispatcher patches itself in main)
		const { AUXENTER, AUXEND } = stubSymbols();
		const copies = (from: number, to: number) =>
			(["MAIN", "AUX"] as const).map((ramView) =>
				Array.from(m.bus.readPhysicalRange(from, to - from, { ramView })),
			);
		const [entries, auxEntries] = copies(STUB, STUB + STUB_ENTRIES_SIZE);
		expect(auxEntries).toEqual(entries);
		const [crossing, auxCrossing] = copies(AUXENTER!, AUXEND!);
		expect(auxCrossing).toEqual(crossing);
		expect(word(m, DEVADR32)).toBe(NO_DEVICE);
		expect(m.bus.read(DEVCNT)).toBe(units.length - 2);
		expect([0, 1].map((i) => m.bus.read(DEVLST + i))).toEqual([0x60, 0x70]);
	});

	describe("EDIT", () => {
		const ESC = 0x1b;
		const LEFT = 0x08;
		const UP = 0x0b;
		const DOWN = 0x0a;
		const CTRL_Y = 0x19;
		const DEL = 0x7f;
		const EDIT_ZP = 0xe0;
		const EDIT_ZP_SIZE = 0x20;
		const editFiles = () => {
			const files = newFiles();
			files.files.set("/VOL", { type: TYPE_DIR, aux: 0, storage: STORAGE_VOLUME, data: directory([]) });
			files.files.set("/VOL/BIN/EDIT", { type: TYPE_BIN, aux: RELOCATABLE, data: shellEdit });
			files.files.set("/VOL/BIN/EDIT.AUX", { type: TYPE_BIN, aux: 0x0800, data: editAux });
			files.files.set("/VOL/BIN/COLS", { type: TYPE_BIN, aux: RELOCATABLE, data: shellCols });
			return files;
		};
		const getKey = () => editSymbols.EDITOR!.GETKEY!;
		/** The editor waiting for a key, none left to read. */
		const waiting = (m: Machine) =>
			pc(m) === getKey() &&
			m.bus.ramRdAux &&
			!m.bus.keyboard!.getKeyboardState().queued &&
			!(m.bus.read(0xc000) & 0x80);
		/** Keys (text, or key codes) given to the editor, run until it waits for the next one. */
		const keys = (m: Machine, files: Files, ...input: (string | number)[]) => {
			for (const key of input) {
				if (typeof key === "number") m.bus.keyboard!.type([key]);
				else typeKeys(m, key);
				runUntil(m, () => pc(m) !== getKey());
				go(m, files, () => waiting(m));
			}
		};
		const rows = (m: Machine) => m.bus.getTextScreen().map((line) => line.trimEnd());
		const startEdit = (files: Files) => {
			const m = bootSystem(files);
			type(m, files, "COLS 80");
			typeKeys(m, "EDIT\n");
			runUntil(m, () => pc(m) !== GETLN);
			go(m, files, () => waiting(m));
			return m;
		};

		it("needs the 80 columns and its aux image", () => {
			const files = editFiles();
			const m = bootSystem(files);
			expect(type(m, files, "EDIT")).toMatch(/80 COLUMNS ONLY: COLS 80 FIRST$/);
			type(m, files, "COLS 80");
			expect(type(m, files, "EDIT X Y")).toContain("USAGE: EDIT [PATH]");
			expect(type(m, files, "EDIT X")).toContain("RUN BASIC ONCE BEFORE EDITING A FILE");
			files.files.set("/VOL/BIN/EDIT.AUX", { type: TYPE_BIN, aux: 0x0800, data: editAux.slice(0, 0x100) });
			expect(type(m, files, "EDIT")).toContain("EDIT.AUX DOES NOT MATCH EDIT");
			files.files.delete("/VOL/BIN/EDIT.AUX");
			expect(type(m, files, "EDIT")).toMatch(/\?COMMAND EXIT \$46$/);
		});

		it("keeps blank editing available when a registered BASIC runtime is incompatible", () => {
			const files = editFiles();
			const m = startBasic(files);
			type(m, files, "EXIT");
			type(m, files, "COLS 80");
			installProgram(files, "DEMO", "10 END");
			const { entry, kernelSelectors, basicRuntimeComponent } = dispatcherSymbols();
			const incompatible = basicLc[0]! - 1;
			const caller = assembleListing(
				PROGRAM,
				`LDX #${basicRuntimeComponent}\nLDA #${incompatible}\nJSR ${entry}\n.DB ${kernelSelectors.SETCOMPONENT}`,
			);
			m.bus.load(PROGRAM, caller);
			m.regs.setUint16(REG_PC_OFFSET, PROGRAM, true);
			runUntil(m, () => pc(m) === PROGRAM + caller.length);
			expect(m.regs.getUint8(REG_STATUS_OFFSET) & CARRY).toBe(0);
			m.regs.setUint16(REG_PC_OFFSET, GETLN, true);

			expect(type(m, files, "EDIT DEMO")).toContain("RUN BASIC ONCE BEFORE EDITING A FILE");
			typeKeys(m, "EDIT\n");
			runUntil(m, () => pc(m) !== GETLN);
			go(m, files, () => waiting(m));
			expect(rows(m)[1]).toBe("");
			m.bus.keyboard!.type([ESC]);
			go(m, files, () => pc(m) === GETLN);
		});

		it("opens an empty buffer in aux RAM and draws its status bar", () => {
			const files = editFiles();
			const m = startEdit(files);
			const screen = rows(m);
			expect(screen[0]).toMatch(/^EDIT {3}POS 1 1 {3}FREE \d+$/);
			expect(screen.slice(1)).toEqual(Array(23).fill(""));
			expect(m.bus.ramRdAux && m.bus.ramWrAux && !m.bus.altZp).toBe(true);

			const { BUF_START, BUF_END, EDITOR } = editSymbols.EDITOR!;
			const regions = [
				{ name: "Asoft2 EDIT.AUX", start: EDITOR, size: editAux.length, bank: 1 },
				{ name: "Asoft2 EDIT Buffer", start: BUF_START, size: BUF_END! - BUF_START!, bank: 1 },
			];
			expect(m.hypercalls.slice(-2)).toMatchObject(regions.map((region) => ({ cmd: HC_ADD_REGION, region })));
			const beforeExit = m.hypercalls.length;
			m.bus.keyboard!.type([ESC]);
			go(m, files, () => pc(m) === GETLN);
			expect(m.hypercalls.slice(beforeExit, beforeExit + 2)).toMatchObject(
				regions.map(({ name }) => ({ cmd: HC_REMOVE_REGION, name })),
			);
		});

		it("opens the loaded BASIC listing at the first character and discards edits on exit", () => {
			const files = editFiles();
			const remark = "A".repeat(90) + "  Keep this spacing";
			const statements = Array.from({ length: 40 }, () => "RETURN").join(":");
			const longLine = `40  ${statements.replaceAll(":", " : ")} `;
			const program = installProgram(
				files,
				"DEMO",
				`10 REM ${remark}\n20 PRINT 1.25,COUNT: REM  Tail\n30 END\n40 ${statements}`,
			);
			const m = startBasic(files);
			type(m, files, "SHELL COLS 80");
			type(m, files, "LOAD DEMO");
			const csw = word(m, CSW);

			typeKeys(m, "EDIT\n");
			runUntil(m, () => pc(m) !== GETLN);
			go(m, files, () => waiting(m));
			const first = `10  REM ${remark}`;
			expect(rows(m)[0]).toMatch(/POS 1 1 {3}FREE/);
			expect(rows(m).slice(1, 4)).toEqual([first.slice(0, 80), "20  PRINT 1.25,CO: REM  Tail", "30  END"]);

			const { GAPHI, BUF_END } = editSymbols.EDITOR!;
			let listing = "";
			for (let addr = word(m, GAPHI!); addr < BUF_END!; addr++) listing += String.fromCharCode(m.bus.read(addr));
			expect(listing).toBe(`${first}\r20  PRINT 1.25,CO: REM  Tail\r30  END \r${longLine}\r`);

			keys(m, files, DOWN, DOWN, DOWN);
			m.bus.pressKey("Alt", "AltLeft");
			keys(m, files, 0x15); // Open-Apple Right
			m.bus.releaseKey("Alt", "AltLeft");
			expect(rows(m)[0]).toContain(`POS ${longLine.length + 1} 4 `);
			expect(rows(m)[4]).toBe(longLine.slice(-79).trimEnd());

			m.bus.pressKey("Alt", "AltLeft");
			keys(m, files, "<");
			m.bus.releaseKey("Alt", "AltLeft");
			keys(m, files, "X");
			typeKeys(m, "\x1bY");
			go(m, files, () => pc(m) === GETLN);
			expect(word(m, CSW)).toBe(csw);
			expect(Uint8Array.from(program, (_, i) => m.bus.read(PROGRAM + i))).toEqual(program);
			expect(type(m, files, "LIST 30")).toContain("30  END");
		});

		it("opens a listing that ends exactly on a buffer page boundary", () => {
			const files = editFiles();
			const listing = [`10  REM ${"A".repeat(120)}`, `20  REM ${"B".repeat(118)}`].join("\r") + "\r";
			expect(listing.length).toBe(256);
			installProgram(files, "ONEPAGE", listing.replaceAll("\r", "\n").trimEnd());
			const m = startBasic(files);
			type(m, files, "SHELL COLS 80");
			type(m, files, "LOAD ONEPAGE");
			typeKeys(m, "EDIT\n");
			runUntil(m, () => pc(m) !== GETLN);
			go(m, files, () => waiting(m));

			const { BUF_START, BUF_END, GAPLO, GAPHI } = editSymbols.EDITOR!;
			expect(word(m, GAPLO!)).toBe(BUF_START);
			const start = word(m, GAPHI!);
			expect(BUF_END! - start).toBe(listing.length);
			const text = Array.from(listing, (_, i) => String.fromCharCode(m.bus.read(start + i))).join("");
			expect(text).toBe(listing);
		});

		it("previews the disk demo while SHELL EDIT lists it", () => {
			const files = editFiles();
			files.files.set("DEMO", {
				type: TYPE_AS2,
				aux: 0x0801,
				data: readFileSync(new URL("demo.fast%23f10801", examples)),
			});
			const m = startBasic(files);
			type(m, files, "SHELL COLS 80");
			type(m, files, "LOAD DEMO");
			typeKeys(m, "SHELL EDIT\n");
			runUntil(m, () => pc(m) !== GETLN);
			const firstLine = "5  DEFINT C,E,I - K,N,S,V: REM B HOLDS ADDRESSES ABOVE 32767";
			let steps = 0;
			let sawFirstLine = false;
			go(m, files, () => {
				if (!sawFirstLine && ++steps % 256 === 0) {
					const [bar, first, , third] = rows(m);
					sawFirstLine = bar === "EDIT   LOADING..." && first === firstLine && third === "";
				}
				return waiting(m);
			});
			expect(sawFirstLine).toBe(true);
			expect(rows(m)[0]).toMatch(/^EDIT {3}POS 1 1 /);
			expect(rows(m)[1]).toBe(firstLine);
			expect(rows(m)[2]).toBe("10  REM");
			expect(rows(m)[3]).toContain("DEMO: AN APPLESOFT2 MENU");
		});

		it("opens a named AS2 file from the shell after BASIC exits", () => {
			const files = editFiles();
			const loadAddress = 0x3000;
			const source = tokenizeApplesoft("10 A=1.25\n20 PRINT A\n30 GOTO 20");
			const { bytes } = compileApplesoft(source.bytes, source.address, loadAddress);
			files.files.set("/VOL/DEMO", { type: TYPE_AS2, aux: loadAddress, data: bytes });
			files.files.set("SHORT", { type: TYPE_AS2, aux: loadAddress, data: bytes.slice(0, -1) });
			files.files.set("WRONG", { type: TYPE_BIN, aux: PROGRAM, data: Uint8Array.of(0x60) });
			const m = startBasic(files);
			type(m, files, "EXIT");
			type(m, files, "COLS 80");

			typeKeys(m, 'EDIT "/vol/demo"\n');
			runUntil(m, () => pc(m) !== GETLN);
			go(m, files, () => pc(m) === BASIC_RUNTIME_MLI && m.bus.altZp);
			expect(rows(m).slice(0, 4)).toEqual(["EDIT   LOADING...", "", "", ""]);
			go(m, files, () => waiting(m));
			expect(rows(m).slice(1, 4)).toEqual(["10 A= 1.25", "20  PRINT A", "30  GOTO 20"]);

			m.bus.keyboard!.type([ESC]);
			go(m, files, () => pc(m) === GETLN);
			expect(m.bus.altZp || m.bus.ramRdAux || m.bus.ramWrAux).toBe(false);
			expect(type(m, files, "EDIT MISSING")).toMatch(/\?COMMAND EXIT \$46$/);
			expect(type(m, files, "EDIT WRONG")).toContain("NOT AN AS2 PROGRAM");
			expect(type(m, files, "EDIT SHORT")).toContain("NOT AN AS2 PROGRAM");
		});

		it("rejects a named file while BASIC owns the program area", () => {
			const files = editFiles();
			const program = installProgram(files, "CURRENT", "10 PRINT 1234");
			installProgram(files, "OTHER", "20 END");
			const m = startBasic(files);
			type(m, files, "LOAD CURRENT");
			type(m, files, "SHELL COLS 80");

			expect(type(m, files, "SHELL EDIT OTHER")).toContain("EXIT BASIC BEFORE EDITING A FILE");
			expect(Uint8Array.from(program, (_, i) => m.bus.read(PROGRAM + i))).toEqual(program);
			expect(type(m, files, "LIST")).toContain("10  PRINT 1234");
		});

		it("reports an older BASIC that lacks the EDIT service", () => {
			const files = editFiles();
			const m = startBasic(files);
			type(m, files, "SHELL COLS 80");
			const { IDS, MAX_SERVICE_COUNT } = stubSymbols();
			const listingService = dispatcherSymbols().selectors.LISTFOREDIT;
			const slot = Array.from({ length: MAX_SERVICE_COUNT }, (_, i) => IDS + i).find(
				(addr) => m.bus.read(addr) === listingService,
			);
			expect(slot).toBeDefined();
			m.bus.write(slot!, 0);
			expect(type(m, files, "SHELL EDIT")).toContain("UPDATE BASIC AND BASIC.LC, THEN REBOOT");
		});

		it("reports a listing that exceeds the aux buffer", () => {
			const files = editFiles();
			const statements = Array.from({ length: 40 }, () => "RETURN").join(":");
			installProgram(files, "BIG", Array.from({ length: 115 }, (_, i) => `${i + 1} ${statements}`).join("\n"));
			const m = startBasic(files);
			type(m, files, "SHELL COLS 80");
			type(m, files, "LOAD BIG");
			expect(type(m, files, "SHELL EDIT")).toContain("PROGRAM TOO BIG TO EDIT");
			expect(type(m, files, "LIST 115")).toContain("115  RETURN");
		});

		it("opens empty from BASIC and rejects EDIT from a running program", () => {
			const files = editFiles();
			installProgram(files, "BUSY", '10 SHELL "EDIT"');
			const m = startBasic(files);
			type(m, files, "SHELL COLS 80");
			typeKeys(m, "EDIT\n");
			runUntil(m, () => pc(m) !== GETLN);
			go(m, files, () => waiting(m));
			expect(rows(m)[1]).toBe("");
			m.bus.keyboard!.type([ESC]);
			go(m, files, () => pc(m) === GETLN);
			expect(type(m, files, "RUN BUSY")).toContain("RUN EDIT FROM THE BASIC PROMPT");
		});

		it("types, splits and joins lines, moves, deletes, then quits on Esc and Y", () => {
			const files = editFiles();
			const m = startEdit(files);
			keys(m, files, "10 PRINT", "\n", "20 GOTO 10");
			expect(rows(m).slice(1, 3)).toEqual(["10 PRINT", "20 GOTO 10"]);
			expect(rows(m)[0]).toMatch(/POS 11 2 {3}\*/);
			keys(m, files, UP, "X");
			expect(rows(m).slice(1, 3)).toEqual(["10 PRINTX", "20 GOTO 10"]);
			keys(m, files, DOWN, LEFT, LEFT, LEFT, "5");
			expect(rows(m)[2]).toBe("20 GOT5O 10");
			keys(m, files, ...Array(7).fill(LEFT), DEL);
			expect(rows(m).slice(1, 3)).toEqual(["10 PRINTX20 GOT5O 10", ""]);
			keys(m, files, CTRL_Y);
			expect(rows(m).slice(1, 3)).toEqual(["", ""]);
			keys(m, files, "A".repeat(239), "B");
			expect(rows(m)[23]).toBe("LINE TOO LONG");
			expect(rows(m)[1]).toBe("A".repeat(79)); // scrolled: the cursor, past the line's end, on the last column
			keys(m, files, ESC);
			expect(rows(m)[23]).toBe("QUIT WITHOUT SAVING? (Y/N)");
			keys(m, files, "N");
			expect(rows(m)[23]).toBe("");
			typeKeys(m, "\x1bY");
			go(m, files, () => pc(m) === GETLN);
			expect(m.bus.ramRdAux || m.bus.ramWrAux || m.bus.altZp).toBe(false);
		});

		it("keeps physical keystrokes typed during a full redraw after inserting a line", () => {
			const files = editFiles();
			const lines = Array.from({ length: 22 }, (_, i) => `${100 + i * 10} REM ${"X".repeat(65)}`);
			installProgram(files, "LINES", lines.join("\n"));
			const m = startBasic(files);
			type(m, files, "SHELL COLS 80");
			type(m, files, "LOAD LINES");
			typeKeys(m, "SHELL EDIT\n");
			runUntil(m, () => pc(m) !== GETLN);
			go(m, files, () => waiting(m));
			const before = rows(m).slice(1, 23);
			expect(before[21]).toContain("310");

			// Return splits at the start of the first row. Up and the new text arrive while the screen shifts down.
			m.bus.pressKey("Enter");
			m.bus.releaseKey("Enter");
			for (const key of ["ArrowUp", ..."96 rem test"]) {
				const next = m.bus.totalCycles + 8_000;
				runUntil(m, () => m.bus.totalCycles >= next);
				m.bus.pressKey(key);
				m.bus.releaseKey(key);
			}
			go(m, files, () => waiting(m));
			expect(rows(m).slice(1, 23)).toEqual(["96 rem test", ...before.slice(0, 21)]);
		});

		it("moves the cursor within the view without waiting for a full redraw", () => {
			const files = editFiles();
			const m = startEdit(files);
			const upperRow = 0x06d0; // screen row 21
			const lowerRow = 0x0750; // screen row 22
			const evenColumn2 = (row: number) => m.bus.readPhysical(row + 1, { ramView: "AUX" });
			keys(m, files, "10 REM FIRST\n".repeat(20) + "aBc\nxYz", LEFT);
			expect(evenColumn2(lowerRow)).toBe(0x7a); // inverse z

			const pressedAt = m.bus.totalCycles;
			m.bus.pressKey("ArrowUp");
			m.bus.releaseKey("ArrowUp");
			runUntil(m, () => evenColumn2(upperRow) === 0x63); // inverse c
			expect(m.bus.totalCycles - pressedAt).toBeLessThan(4_000);
			expect(evenColumn2(lowerRow)).toBe(0xfa); // z restored
			go(m, files, () => waiting(m));
			expect(rows(m)[0]).toMatch(/POS 3 21 /);

			keys(m, files, LEFT);
			expect(evenColumn2(upperRow)).toBe(0xe3); // c restored
			expect(m.bus.readPhysical(upperRow)).toBe(0x02); // inverse B in odd column 1, in main RAM
		});

		it("scrolls one line in either direction without rebuilding the viewport", () => {
			const files = editFiles();
			const m = startEdit(files);
			const lines = Array.from(
				{ length: 23 },
				(_, i) => `${100 + i * 10} REM ${String.fromCharCode(65 + i).repeat(65)}`,
			);
			keys(m, files, lines.join("\n"));
			m.bus.pressKey("Alt", "AltLeft");
			keys(m, files, "<");
			m.bus.releaseKey("Alt", "AltLeft");
			keys(m, files, ...Array(21).fill(DOWN));

			const scroll = (arrow: string) => {
				const start = m.bus.totalCycles;
				m.bus.pressKey(arrow);
				m.bus.releaseKey(arrow);
				go(m, files, () => waiting(m));
				return m.bus.totalCycles - start;
			};
			const firstColumn = (address: number) => m.bus.readPhysical(address, { ramView: "AUX" });
			const downCycles = scroll("ArrowDown");
			expect(rows(m).slice(1, 23)).toEqual(lines.slice(1));
			expect(rows(m)[0]).toMatch(/POS 1 23 /);
			expect(firstColumn(0x06d0)).toBe(0xb3); // row 21: old cursor's '3' restored
			expect(firstColumn(0x0750)).toBe(0x33); // row 22: new cursor's inverse '3'

			keys(m, files, ...Array(21).fill(UP));
			const upCycles = scroll("ArrowUp");
			expect(rows(m).slice(1, 23)).toEqual(lines.slice(0, 22));
			expect(rows(m)[0]).toMatch(/POS 1 1 /);
			expect(firstColumn(0x0500)).toBe(0xb1); // row 2: old cursor's '1' restored
			expect(firstColumn(0x0480)).toBe(0x31); // row 1: new cursor's inverse '1'
			expect(Math.max(downCycles, upCycles), `Down: ${downCycles}, Up: ${upCycles}`).toBeLessThan(55_000);
		});

		it("scrolls the view with the cursor and moves by Open-Apple keys", () => {
			const files = editFiles();
			const m = startEdit(files);
			const RIGHT = 0x15;
			const CTRL_D = 0x04;
			const openApple = (key: string | number) => {
				m.bus.pressKey("Alt", "AltLeft");
				keys(m, files, key);
				m.bus.releaseKey("Alt", "AltLeft");
			};
			const lines = Array.from({ length: 30 }, (_, i) => `${(i + 1) * 10} REM ${i + 1}`);
			keys(m, files, lines.join("\n"));
			expect(rows(m)[0]).toMatch(/POS 11 30 /);
			expect(rows(m).slice(1, 23)).toEqual(lines.slice(8));
			openApple("<");
			expect(rows(m)[0]).toMatch(/POS 1 1 /);
			expect(rows(m).slice(1, 23)).toEqual(lines.slice(0, 22));
			openApple(DOWN);
			expect(rows(m)[0]).toMatch(/POS 1 23 /);
			expect(rows(m)[22]).toBe(lines[22]);
			openApple(UP);
			expect(rows(m)[0]).toMatch(/POS 1 1 /);
			openApple(RIGHT);
			expect(rows(m)[0]).toMatch(/POS 9 1 /);
			keys(m, files, CTRL_D);
			expect(rows(m)[1]).toBe("10 REM 120 REM 2");
			openApple(LEFT);
			expect(rows(m)[0]).toMatch(/POS 1 1 /);
			openApple(">");
			expect(rows(m)[0]).toMatch(/POS 11 29 /);
		});

		const openApple = (m: Machine, files: Files, key: string | number) => {
			m.bus.pressKey("Alt", "AltLeft");
			keys(m, files, key);
			m.bus.releaseKey("Alt", "AltLeft");
		};
		/** The text in the editor's buffer, the gap wherever it is. */
		const bufferText = (m: Machine) => {
			const { BUF_START, BUF_END, GAPLO, GAPHI } = editSymbols.EDITOR!;
			const read = (from: number, to: number) =>
				Array.from({ length: to - from }, (_, i) => String.fromCharCode(m.bus.read(from + i))).join("");
			return read(BUF_START!, word(m, GAPLO!)) + read(word(m, GAPHI!), BUF_END!);
		};
		/** EDIT opened from the BASIC prompt on the program loaded from `name`. */
		const editLoaded = (files: Files, name: string) => {
			const m = startBasic(files);
			type(m, files, "SHELL COLS 80");
			type(m, files, `LOAD ${name}`);
			typeKeys(m, "EDIT\n");
			runUntil(m, () => pc(m) !== GETLN);
			go(m, files, () => waiting(m));
			return m;
		};
		/** The fast form the host makes of the editor's text, at PROGRAM. */
		const hostFast = (text: string) =>
			compileApplesoft(tokenizeApplesoft(text.replaceAll("\r", "\n")).bytes, undefined, PROGRAM).bytes;
		const memory = (m: Machine, from: number, length: number) =>
			Uint8Array.from({ length }, (_, i) => m.bus.readPhysical(from + i)); // main RAM, whatever RAMRD says

		it.each([
			{ first: 0x3f, count: 2, extra: 0, saved: false },
			{ first: 0x41, count: 1, extra: 1, saved: false },
			{ first: 0x41, count: 1, extra: 0, saved: true },
			{ first: 0x42, count: 1, extra: 1, saved: true, nested: true },
		])("checks MAIN reservations before EDIT writes the program ($first, $extra extra bytes)", (test) => {
			const { first, count, extra, saved, nested } = test;
			const files = editFiles();
			const prefix = "10 END\n20 REM " + "A".repeat(100) + "\n30 REM B";
			const addition = "40 PRINT 1";
			const padding = 256 + extra - hostFast(prefix + "\n" + addition).length;
			const source = prefix + "B".repeat(padding);
			const program = installProgram(files, "PROG", source);
			const fast = hostFast(source + "\n" + addition);
			expect(fast.length).toBe(256 + extra);
			const slot = memorySymbols().REGIONS! + 14 * 8;
			const result = 0x6200;
			if (nested) {
				const at = BASIC_HEAP_TOP - BLOCK_SIZE;
				const line = result + 2;
				const { entry, shellSelectors } = dispatcherSymbols();
				files.files.set("/VOL/BIN/NESTEDIT", {
					type: TYPE_BIN,
					aux: at,
					data: assembleListing(
						at,
						[
							`LDA #${line & 0xff}`,
							`LDX #${line >> 8}`,
							`JSR ${entry}`,
							`.DB ${shellSelectors.EXECUTE!}`,
							`LDA ${slot + 3}`,
							`STA ${result}`,
							`LDA ${stubSymbols().CURRENT_OWNER!}`,
							`STA ${result + 1}`,
							"LDA #0",
							"RTS",
						].join("\n"),
					),
				});
			}
			const m = startBasic(files);
			if (nested) m.bus.load(result + 2, Uint8Array.from("EDIT\r", (char) => char.charCodeAt(0)));
			type(m, files, "SHELL COLS 80");
			type(m, files, "LOAD PROG");
			const claim = () => Array.from(m.bus.readPhysicalRange(slot, 8));
			const originalClaim = claim();
			const guard = PROGRAM + (saved ? fast.length : 256);
			m.bus.write(guard, 0xa5);
			typeKeys(m, nested ? "SHELL NESTEDIT\n" : "EDIT\n");
			runUntil(m, () => pc(m) !== GETLN);
			go(m, files, () => waiting(m));
			// Live claims can change after the editor starts. The save must check them at resize.
			const { MAIN, AUX } = dispatcherSymbols().memorySpaces;
			const last = memorySymbols().REGIONS! + 31 * 8;
			m.bus.load(last - 8, Uint8Array.of(AUX!, 0, 0x40, 1, 7, 0, 41, 0));
			m.bus.load(last, Uint8Array.of(MAIN!, 0, first, count, 7, 0, 42, 0));
			openApple(m, files, ">");
			keys(m, files, "\n" + addition);
			m.bus.pressKey("Alt", "AltLeft");
			typeKeys(m, "S");
			go(m, files, () => pc(m) === editSymbols.EDITOR!.RESUMESAVE! && m.bus.ramRdAux);
			m.bus.releaseKey("Alt", "AltLeft");
			const pages = Math.ceil(fast.length / 256);
			const expectedClaim = saved ? originalClaim.with(3, pages) : originalClaim;
			expect(claim()).toEqual(expectedClaim);
			expect(memory(m, PROGRAM, program.length)).toEqual(program);
			go(m, files, () => waiting(m));
			expect(rows(m)[23]).toBe(saved ? "SAVED" : "OUT OF MEMORY");
			const expected = saved ? fast : program;
			expect(memory(m, PROGRAM, expected.length)).toEqual(expected);
			expect(m.bus.readPhysical(guard)).toBe(0xa5);
			expect(claim()).toEqual(expectedClaim);
			if (saved) {
				m.bus.keyboard!.type([ESC]);
				go(m, files, () => pc(m) === GETLN);
				if (nested) {
					expect(m.bus.read(result)).toBe(pages);
					expect(m.bus.read(result + 1)).toBe(2);
				}
			}
		});

		it("saves into BASIC's program with Open-Apple S: RUN runs it, CONT is refused", () => {
			const files = editFiles();
			const source = `10 FOR I = 1 TO 3: PRINT I * 1.5;: NEXT\n20 GOSUB 100: END\n100 PRINT " SUB": RETURN`;
			installProgram(files, "PROG", source);
			const m = startBasic(files);
			type(m, files, "SHELL COLS 80");
			type(m, files, "LOAD PROG");
			const before = type(m, files, "RUN");
			expect(before).toContain("1.534.5 SUB");
			typeKeys(m, "EDIT\n");
			runUntil(m, () => pc(m) !== GETLN);
			go(m, files, () => waiting(m));

			openApple(m, files, ">");
			keys(m, files, '15 PRINT "ADDED"'); // typed last, saved in its place
			expect(rows(m)[0]).toMatch(/ {3}\*/);
			openApple(m, files, "S");
			expect(rows(m)[23]).toBe("SAVED");
			expect(rows(m)[0]).not.toMatch(/\*/);
			expect(rows(m)[0]).toMatch(/POS 17 4 /); // the cursor where it was
			const text = bufferText(m);
			const fast = hostFast(text);
			expect(memory(m, PROGRAM, fast.length)).toEqual(fast);

			keys(m, files, "X"); // a change after the save, dropped
			typeKeys(m, "\x1bY");
			go(m, files, () => pc(m) === GETLN);
			expect(memory(m, PROGRAM, fast.length)).toEqual(fast);
			expect(type(m, files, "CONT")).toContain("?CAN'T CONTINUE ERROR");
			expect(type(m, files, "RUN")).toContain("1.534.5ADDED\n SUB");
			expect(type(m, files, "LIST 15")).toContain('15  PRINT "ADDED"');
		});

		it("runs a program saved unchanged as it ran before", () => {
			const files = editFiles();
			const source = [
				"5 DEFINT I-K",
				"10 DIM A(5), N$(2): DEF FN SQ(X) = X * X + .5: REM SET UP",
				"20 FOR I = 1 TO 5: A(I) = FN SQ(I) / 3: NEXT",
				"30 READ N$(1), N$(2), R: PRINT N$(1); N$(2); R * 1E3",
				'40 FOR I = 5 TO 1 STEP -2: PRINT A(I);" ";: NEXT: PRINT',
				"50 GOSUB 100: ON 2 GOTO 60, 70",
				'60 PRINT "NO"',
				'70 PRINT "ON"; $FF; 2.5E-3; -1.75: END',
				"100 J = 7: K = J / 2: PRINT K, J: RETURN",
				'200 DATA "AB",CD, -1.5E-2',
			].join("\n");
			installProgram(files, "PROG", source);
			const m = startBasic(files);
			type(m, files, "SHELL COLS 80");
			type(m, files, "LOAD PROG");
			const before = type(m, files, "RUN");
			expect(before).toContain("ABCD-15");
			typeKeys(m, "EDIT\n");
			runUntil(m, () => pc(m) !== GETLN);
			go(m, files, () => waiting(m));
			openApple(m, files, "S");
			expect(rows(m)[23]).toBe("SAVED");
			m.bus.keyboard!.type([ESC]);
			go(m, files, () => pc(m) === GETLN);
			const output = (screen: string) => screen.slice(screen.lastIndexOf("RUN\n"));
			expect(output(type(m, files, "RUN"))).toBe(output(before));
		});

		it("saves a new program from the BASIC prompt at the default address", () => {
			const files = editFiles();
			const m = startBasic(files);
			type(m, files, "SHELL COLS 80");
			typeKeys(m, "EDIT\n");
			runUntil(m, () => pc(m) !== GETLN);
			go(m, files, () => waiting(m));
			keys(m, files, '10 PRINT "NEW"');
			openApple(m, files, "s");
			expect(rows(m)[23]).toBe("SAVED");
			const fast = compileApplesoft(tokenizeApplesoft('10 PRINT "NEW"').bytes).bytes;
			expect(memory(m, PROGSTART, fast.length)).toEqual(fast);
			m.bus.keyboard!.type([ESC]);
			go(m, files, () => pc(m) === GETLN);
			const { memorySpaces, memoryRegionFlags } = dispatcherSymbols();
			const table = memorySymbols().REGIONS!;
			const claims = Array.from({ length: 32 }, (_, i) => Array.from(m.bus.readPhysicalRange(table + i * 8, 6)));
			const flags = memoryRegionFlags.PROGRAM! | memoryRegionFlags.IMAGE!;
			expect(claims.filter((r) => r[0] === memorySpaces.MAIN && r[5] === flags)).toEqual([
				[memorySpaces.MAIN, 0, PROGSTART >> 8, 1, 1, flags],
			]);
			expect(type(m, files, "RUN")).toContain("NEW");
		});

		it.each([false, true])("handles a full reservation table when saving in EDIT (replacement %s)", (replace) => {
			const files = editFiles();
			const m = startBasic(files);
			type(m, files, "SHELL COLS 80");
			if (replace) {
				installProgram(files, "PROG", "10 END");
				type(m, files, "LOAD PROG");
			}
			const table = memorySymbols().REGIONS!;
			const { memorySpaces } = dispatcherSymbols();
			const live = () =>
				Array.from({ length: 32 }, (_, i) => m.bus.readPhysical(table + i * 8)).filter(Boolean).length;
			const initial = live();
			expect(initial).toBe(replace ? 15 : 14);
			const image = files.files.get("/VOL/BIN/EDIT")!;
			for (let attempt = 0; attempt < 2; attempt++) {
				image.beforeRead = () => {
					delete image.beforeRead;
					expect(live()).toBe(initial + 1);
					const owner = m.bus.read(stubSymbols().CURRENT_OWNER!);
					for (let i = 0; i < 32; i++) {
						const slot = table + i * 8;
						if (!m.bus.readPhysical(slot)) {
							m.bus.load(slot, Uint8Array.of(memorySpaces.AUXBANK!, i, 0, 0, owner, 0, i, 0xff));
						}
					}
				};
				typeKeys(m, "EDIT\n");
				runUntil(m, () => pc(m) !== GETLN);
				go(m, files, () => waiting(m));
				expect(live()).toBe(32);
				const start = replace ? PROGRAM : PROGSTART;
				const before = memory(m, start, 32);
				openApple(m, files, ">");
				keys(m, files, replace ? `\n${20 + attempt} REM ADD` : "10 END");
				openApple(m, files, "S");
				expect(rows(m)[23]).toBe(replace ? "SAVED" : "OUT OF MEMORY");
				if (replace) {
					const fast = hostFast(bufferText(m));
					expect(memory(m, start, fast.length)).toEqual(fast);
				} else {
					expect(memory(m, start, before.length)).toEqual(before);
				}
				typeKeys(m, replace ? "\x1b" : "\x1bY");
				go(m, files, () => pc(m) === GETLN);
				expect(live()).toBe(initial);
			}
			type(m, files, "EXIT");
			expect(live()).toBe(12);
		});

		it("shows a compile error on row 23 with the cursor on it, the program untouched", () => {
			const files = editFiles();
			const program = installProgram(files, "PROG", "10 PRINT 1\n20 END");
			const m = editLoaded(files, "PROG");
			openApple(m, files, ">");
			keys(m, files, "\n30 A=1E99\n40 GOTO $10\n", "PRINT");
			for (const [message, position] of [
				["SYNTAX ERROR", "POS 1 6 "],
				["OVERFLOW", "POS 3 4 "], // after the line's number
			] as const) {
				openApple(m, files, "S");
				expect(rows(m)[23]).toBe(message);
				expect(rows(m)[0]).toContain(position);
				expect(rows(m)[0]).toMatch(/\*/);
				expect(memory(m, PROGRAM, program.length)).toEqual(program);
				keys(m, files, CTRL_Y);
			}
			openApple(m, files, "S");
			expect(rows(m)[23]).toBe("HEX LINE NUMBER");
			expect(rows(m)[0]).toContain("POS 3 4 ");
			typeKeys(m, "\x1bY");
			go(m, files, () => pc(m) === GETLN);
			expect(memory(m, PROGRAM, program.length)).toEqual(program);
			expect(type(m, files, "RUN")).toContain("1");
		});

		it("does not save without BASIC's program", () => {
			const files = editFiles();
			const m = startEdit(files);
			keys(m, files, "10 PRINT");
			openApple(m, files, "S");
			expect(rows(m)[23]).toBe("OPEN FROM BASIC TO SAVE");
			expect(rows(m)[0]).toMatch(/\*/);
		});

		it.each(CORPUS)("saves %s as the host compiles its listing", (path) => {
			const files = editFiles();
			installProgram(files, "PROG", readFileSync(new URL(path, examples), "latin1"));
			const m = editLoaded(files, "PROG");
			const text = bufferText(m);
			openApple(m, files, "S");
			expect(rows(m)[23]).toBe("SAVED");
			const fast = hostFast(text);
			expect(memory(m, PROGRAM, fast.length)).toEqual(fast);
			m.bus.keyboard!.type([ESC]);
			go(m, files, () => pc(m) === GETLN);
			typeKeys(m, "EDIT\n"); // the saved program lists as the text it was saved from
			runUntil(m, () => pc(m) !== GETLN);
			go(m, files, () => waiting(m));
			expect(bufferText(m)).toBe(text);
		});

		it("leaves main memory and its zero page as they were", () => {
			const files = editFiles();
			const m = bootSystem(files);
			type(m, files, "COLS 80");
			const zp = Array.from({ length: EDIT_ZP_SIZE }, (_, i) => (i * 37 + 5) & 0xff);
			zp.forEach((byte, i) => m.bus.write(EDIT_ZP + i, byte));
			const program = (from: number, to: number) =>
				Array.from({ length: to - from }, (_, i) => m.bus.read(from + i));
			const before = program(0x0800, 0x9000);
			typeKeys(m, "EDIT\n");
			runUntil(m, () => pc(m) !== GETLN);
			go(m, files, () => waiting(m));
			keys(m, files, "HELLO", "\n", "WORLD");
			typeKeys(m, "\x1bY");
			go(m, files, () => pc(m) === GETLN);
			expect(Array.from({ length: EDIT_ZP_SIZE }, (_, i) => m.bus.read(EDIT_ZP + i))).toEqual(zp);
			expect(program(0x0800, 0x9000)).toEqual(before);
			typeKeys(m, "EDIT\n"); // again: Esc on an unchanged text quits at once
			runUntil(m, () => pc(m) !== GETLN);
			go(m, files, () => waiting(m));
			expect(rows(m)[1]).toBe("");
			m.bus.keyboard!.type([ESC]);
			go(m, files, () => pc(m) === GETLN);
		});
	});

	it("marks HIMEM on the memory map, and moves it while a command is loaded", () => {
		const files = newFiles();
		const m = bootSystem(files);
		const marks = () =>
			m.hypercalls
				.filter((call) => isHimemMarker(call))
				.map((call) => (call as { region: { start: number } }).region.start);
		expect(marks()).toEqual([INITIAL_HIMEM]);
		type(m, files, "BASIC");
		expect(marks()).toContain(BASIC_ORG);
		expect(marks()).toContain(BASIC_HEAP_TOP);
		type(m, files, "EXIT");
		expect(marks().at(-1)).toBe(INITIAL_HIMEM);
	});

	it("refuses when the stub's pages are taken", () => {
		const m = bootSystem(newFiles(), 0x02);
		expect(screenOutput(m).join("\n")).toContain("NO ROOM UNDER PRODOS");
		expect(m.bus.read(STUB)).not.toBe(0x4c);
		expect(m.hypercalls).toEqual([]);
	});

	it("removes the startup memory regions before quitting to ProDOS", () => {
		const files = newFiles();
		const m = bootSystem(files);
		const startupCalls = m.hypercalls.length;
		const added = m.hypercalls.filter((call) => call.cmd === HC_ADD_REGION).map((call) => call.region.name);
		// the VM deletes by name prefix: one name takes all of Applesoft2's regions (BASIC's own included), HIMEM is the shell's
		const prefix = "Asoft2 ";
		expect(added.filter((name) => !name.startsWith(prefix))).toEqual(["HIMEM"]);
		const names = [prefix, "HIMEM"];

		// The shell can reuse the memory where ProDOS loaded the system image.
		system.forEach((_, i) => m.bus.write(SYSTEM + i, 0));
		typeKeys(m, "quit\n");
		go(m, files, () => false);
		expect(files.quit).toBe(true);
		expect(m.hypercalls.slice(startupCalls)).toMatchObject([{ cmd: HC_REMOVE_REGIONS, names }]);
	});

	it("loads BASIC from BIN after setting a prefix", () => {
		const files = newFiles();
		files.prefix = "";
		files.files.set("/VOL/BIN/ECHO", { type: TYPE_BIN, aux: RELOCATABLE, data: shellEcho });
		const m = bootSystem(files);
		const calls = () => m.hypercalls.filter((call) => !isHimemMarker(call));
		const startupCalls = calls().length;

		expect(type(m, files, "BASIC")).toContain("?SET A PRODOS PREFIX WITH CD");
		type(m, files, "CD /VOL/WORK");
		const basic = files.files.get("/VOL/BIN/BASIC")!;
		files.files.delete("/VOL/BIN/BASIC");
		expect(type(m, files, "BASIC")).toContain("?FILE NOT FOUND");
		expect(m.bus.read(PROMPT) & 0x7f).toBe(">".charCodeAt(0));
		files.files.set("/VOL/BIN/BASIC", { ...basic, data: new Uint8Array(0x10000) });
		expect(type(m, files, "BASIC")).toContain("?PROGRAM TOO BIG");
		expect(calls()).toHaveLength(startupCalls);
		files.files.set("/VOL/BIN/BASIC", basic);
		type(m, files, "BASIC");
		expect(m.bus.read(PROMPT) & 0x7f).toBe("]".charCodeAt(0));
		const workspace = BASIC_HEAP_TOP;
		const basicRegion = { name: "BASIC", start: BASIC_ORG, size: shellBasic.length, bank: 0 };
		const workspaceRegions = [
			{ name: "BASIC Workspace", start: workspace, size: BASIC_WORKSPACE_SIZE, bank: 0 },
			{ name: "BASIC Expr Stack", start: BASIC_ESTK, size: 0x100, bank: 0 },
			{ name: "BASIC Ctrl Stack", start: BASIC_ESTK + 0x100, size: 0x100, bank: 0 },
		];
		expect(calls().slice(startupCalls)).toMatchObject([
			{ cmd: HC_ADD_REGION, region: basicRegion },
			// the first time, BASIC's relocator installs the runtime and the lister in the aux card
			{
				cmd: HC_ADD_REGION,
				region: { name: "Asoft2 Runtime (LC Bank 1)", start: LC_ORG, size: runtimeSize, bank: 1 },
			},
			{
				cmd: HC_ADD_REGION,
				region: { name: "Asoft2 Lister (LC Bank 2)", start: LC_ORG, size: listerSize, bank: 1 },
			},
			...workspaceRegions.map((region) => ({ cmd: HC_ADD_REGION, region })),
		]);
		m.bus.altZp = true;
		m.bus.read(LC_RAM_ON);
		const card = runtime.map((_, i) => m.bus.read(LC_ORG + i));
		m.bus.read(LC_ROM_ON);
		m.bus.altZp = false;
		expect(card).toEqual(bindRuntime(runtime));
		expect(m.bus.auxbank2.slice(0, listerBytes.length)).toEqual(listerBytes);
		type(m, files, "LOAD MISSING"); // BASIC reuses the pathname buffer before returning.
		type(m, files, "EXIT");
		expect(calls().slice(startupCalls + 6)).toMatchObject([
			...[...workspaceRegions, basicRegion].map(({ name }) => ({ cmd: HC_REMOVE_REGION, name })),
		]);
		expect(type(m, files, "echo hello")).toMatch(/\nhello$/);
		expect(calls().slice(startupCalls + 10)).toMatchObject([
			{ cmd: HC_ADD_REGION, region: { name: "ECHO", start: ECHO_AT, size: shellEcho.length, bank: 0 } },
			{ cmd: HC_REMOVE_REGION, name: "ECHO" },
		]);
		const beforeRestart = calls().length;
		type(m, files, "BASIC");
		expect(calls().slice(beforeRestart)).toMatchObject(
			[basicRegion, ...workspaceRegions].map((region) => ({ cmd: HC_ADD_REGION, region })),
		);
		expect(type(m, files, "CONT")).toContain("CAN'T CONTINUE");
	});

	it("publishes the runtime version only after successful installation and keeps it across BASIC invocations", () => {
		const files = newFiles();
		installProgram(files, "DEMO", "10 PRINT 1234");
		const path = "/VOL/BIN/BASIC.LC";
		const image = files.files.get(path)!;
		const { entry, kernelSelectors, basicRuntimeComponent } = dispatcherSymbols();
		const commandAddress = 0x9000;
		const versionResult = 0x6100;
		files.files.set("/VOL/BIN/PROBE", {
			type: TYPE_BIN,
			aux: commandAddress,
			data: assembleListing(
				commandAddress,
				[
					`LDX #${basicRuntimeComponent}`,
					`JSR ${entry}`,
					`.DB ${kernelSelectors.GETCOMPONENT}`,
					"BCS :DONE",
					`STA ${versionResult}`,
					":DONE LDA #0",
					"RTS",
				].join("\n"),
			),
		});
		const m = bootSystem(files);
		const idleVector = word(m, STUB_LC_VECTOR);
		const installedVersion = () => {
			m.bus.write(versionResult, 0xff);
			type(m, files, "PROBE");
			return m.bus.read(versionResult);
		};
		expect(installedVersion()).toBe(0);

		files.files.delete(path);
		let lines = type(m, files, "BASIC").split("\n");
		expect(lines.filter((line) => line === "?FILE NOT FOUND")).toHaveLength(1);
		expect(m.bus.read(memorySymbols().REGIONS! + 13 * 8)).toBe(0);
		expect(m.bus.read(residentSymbols().HIMEMPAGE!)).toBe(INITIAL_HIMEM >> 8);
		expect(m.bus.read(PROMPT) & 0x7f).toBe(">".charCodeAt(0));

		files.files.set(path, { ...image, readErrorAt: BLOCK_SIZE });
		lines = type(m, files, "BASIC").split("\n");
		expect(lines.filter((line) => line === "?ERROR $27")).toHaveLength(1);
		expect(lines.some((line) => line.includes("COMMAND EXIT"))).toBe(false);
		expect(m.bus.read(PROMPT) & 0x7f).toBe(">".charCodeAt(0));
		expect(installedVersion()).toBe(0);

		const previousImage = image.data.slice();
		previousImage[0] = basicLc[0]! - 1;
		files.files.set(path, { ...image, data: previousImage });
		expect(type(m, files, "BASIC")).toContain("?BASIC.LC DOES NOT MATCH BASIC");
		expect(installedVersion()).toBe(0);

		files.files.set(path, { ...image, readErrorAt: image.data.length - 0x100 });
		expect(type(m, files, "BASIC")).toContain("?ERROR $27");
		expect(installedVersion()).toBe(0);

		files.files.set(path, image);
		type(m, files, "BASIC");
		expect(m.bus.read(PROMPT) & 0x7f).toBe("]".charCodeAt(0));
		type(m, files, "EXIT");
		expect(installedVersion()).toBe(basicLc[0]);

		files.files.delete(path);
		m.bus.write(STUB_LC_VECTOR, idleVector & 0xff);
		m.bus.write(STUB_LC_VECTOR + 1, idleVector >> 8);
		type(m, files, "BASIC");
		expect(m.bus.read(PROMPT) & 0x7f).toBe("]".charCodeAt(0));
		expect(type(m, files, "RUN DEMO")).toMatch(/\n1234$/);
	});

	it.each([false, true])("calls the runtime from aux RAM and restores LC bank 2 = %s", (bank2) => {
		const files = newFiles();
		const m = startBasic(files);
		type(m, files, "EXIT");

		const source = tokenizeApplesoft("10 PRINT 1.25");
		const { bytes } = compileApplesoft(source.bytes, source.address, PROGRAM);
		const sink = 0x6200;
		const output = 0x6300;
		const count = 0x6400;
		const probe = 0x60fc; // The first inline call crosses a page boundary.
		const params = 0x6500;
		const invalidParams = params + 5;
		const load = (address: number, data: Uint8Array) => data.forEach((byte, i) => m.bus.write(address + i, byte));
		load(PROGRAM, bytes);
		m.bus.write(count, 0);
		load(
			sink,
			assembleListing(
				sink,
				["PHX", `LDX ${count}`, `STA ${output},X`, `INC ${count}`, "PLX", "CLC", "RTS"].join("\n"),
			),
		);

		m.bus.ramWrAux = true;
		load(params, Uint8Array.of(2, PROGRAM & 0xff, PROGRAM >> 8, sink & 0xff, sink >> 8, 0));
		load(
			probe,
			assembleListing(
				probe,
				[
					`JSR ${BASIC_RUNTIME_MLI}`,
					".DB 0",
					`.DW ${params}`,
					`JSR ${BASIC_RUNTIME_MLI}`,
					".DB $FF",
					`.DW ${params}`,
					`JSR ${BASIC_RUNTIME_MLI}`,
					".DB 0",
					`.DW ${invalidParams}`,
				].join("\n"),
			),
		);
		m.bus.ramRdAux = true;
		m.bus.altZp = true;
		m.bus.read(bank2 ? 0xc083 : LC_RAM_ON);
		m.regs.setUint8(REG_SP_OFFSET, 0xff);
		const status = m.regs.getUint8(REG_STATUS_OFFSET);
		m.regs.setUint8(REG_STATUS_OFFSET, status | 0x04);
		m.regs.setUint16(REG_PC_OFFSET, probe, true);

		for (const [index, error] of [0, 1, 2].entries()) {
			runUntil(m, () => pc(m) === probe + (index + 1) * 6);
			expect(m.regs.getUint8(REG_A_OFFSET)).toBe(error);
			expect(Boolean(m.regs.getUint8(REG_STATUS_OFFSET) & CARRY)).toBe(error !== 0);
			expect(m.regs.getUint8(REG_SP_OFFSET)).toBe(0xff);
			expect(m.bus.lcBank2).toBe(bank2);
			expect(m.bus.ramRdAux && m.bus.ramWrAux).toBe(true);
		}

		m.bus.ramRdAux = false;
		const listing = String.fromCharCode(
			...Array.from({ length: m.bus.read(count) }, (_, i) => m.bus.read(output + i) & 0x7f),
		);
		expect(listing).toBe("10  PRINT 1.25\r");
	});

	it("clears only the services owned by the returning command", () => {
		const files = newFiles();
		const { entry, selectors, shellSelectors, registerService } = dispatcherSymbols();
		const commandAddress = BASIC_HEAP_TOP - BLOCK_SIZE;
		const workspaceResult = 0x6100;
		const listResult = workspaceResult + 3;
		const childResult = listResult + 3;
		const occupiedStatus = childResult + 3;
		const shellStatus = occupiedStatus + 1;
		const childId = 0x40; // in the commands' range, offered by nobody
		const descriptor = 0x6200;
		const handler = 0x6300;
		const childValue = 0x5678;
		const probe = (selector: number, result: number) => [
			"LDY #0",
			`JSR ${entry}`,
			`.DB ${selector}`,
			`STA ${result}`,
			`STX ${result + 1}`,
			"PHP",
			"PLA",
			`STA ${result + 2}`,
		];
		const file = (lines: string[]) => ({
			type: TYPE_BIN,
			aux: commandAddress,
			data: assembleListing(commandAddress, lines.join("\n")),
		});
		const workspaceProbe = probe(selectors.WORKSPACE!, workspaceResult);
		const listProbe = probe(selectors.ROMGET!, listResult);
		const childProbe = probe(childId, childResult);
		const register = (id: number) => [
			`LDA #${id}`,
			`STA ${descriptor}`, // the descriptor's id; its handler and mapping are set below
			`LDA #${descriptor & 0xff}`,
			`LDX #${descriptor >> 8}`,
			`JSR ${registerService}`,
		];
		files.files.set("/VOL/BIN/PROBE", file([...workspaceProbe, "LDA #0", "RTS"]));
		files.files.set("/VOL/BIN/PROBELIST", file([...listProbe, "LDA #0", "RTS"]));
		files.files.set("/VOL/BIN/PROBECHILD", file([...childProbe, "LDA #0", "RTS"]));
		files.files.set(
			"/VOL/BIN/CLAIM",
			file([
				...register(selectors.WORKSPACE!),
				"PHP",
				"PLA",
				`STA ${occupiedStatus}`,
				...register(shellSelectors.READPATH!),
				"PHP",
				"PLA",
				`STA ${shellStatus}`,
				...register(childId),
				...workspaceProbe,
				...childProbe,
				"LDA #7",
				"RTS",
			]),
		);
		const program = tokenizeApplesoft('10 PRINT "REGISTERED"');
		files.files.set("DEMO", {
			type: TYPE_BIN,
			aux: PROGRAM,
			data: compileApplesoft(program.bytes, program.address, PROGRAM).bytes,
		});
		files.files.set("/VOL/BIN/TYPE", { type: TYPE_BIN, aux: RELOCATABLE, data: shellType });
		files.files.set("NOTES", { type: TYPE_TXT, aux: 0, data: Buffer.from("SHELL PATH SERVICE\r") });
		const m = bootSystem(files);
		m.bus.write(descriptor + 1, handler & 0xff);
		m.bus.write(descriptor + 2, handler >> 8);
		m.bus.write(descriptor + 3, 0); // Keep the current mapping.
		assembleListing(handler, `LDA #${childValue & 0xff}\nLDX #${childValue >> 8}\nCLC\nRTS`).forEach((byte, i) =>
			m.bus.write(handler + i, byte),
		);
		const carry = (result: number) => m.bus.read(result + 2) & CARRY;
		const basicField = BASIC_HEAP_TOP + runtimeSymbols().BANKS_VARS_BASE_OFFSET!;

		type(m, files, "PROBE");
		expect(carry(workspaceResult)).toBe(CARRY);
		type(m, files, "PROBELIST");
		expect(carry(listResult)).toBe(CARRY);
		type(m, files, "BASIC");
		type(m, files, "SHELL PROBE");
		expect(carry(workspaceResult)).toBe(0);
		expect(word(m, workspaceResult)).toBe(basicField);
		expect(type(m, files, "SHELL CLAIM")).toContain("?COMMAND EXIT $07");
		expect(m.bus.read(occupiedStatus) & CARRY).toBe(CARRY);
		expect(m.bus.read(shellStatus) & CARRY).toBe(CARRY);
		expect(carry(workspaceResult)).toBe(0);
		expect(word(m, workspaceResult)).toBe(basicField);
		expect(carry(childResult)).toBe(0);
		expect(word(m, childResult)).toBe(childValue);
		type(m, files, "SHELL PROBECHILD");
		expect(carry(childResult)).toBe(CARRY);
		type(m, files, "LOAD DEMO");
		expect(type(m, files, "LIST")).toMatch(/10\s+PRINT\s*"REGISTERED"/);
		type(m, files, "EXIT");
		expect(type(m, files, "TYPE notes")).toContain("SHELL PATH SERVICE");
		type(m, files, "PROBE");
		expect(carry(workspaceResult)).toBe(CARRY);
		type(m, files, "PROBELIST");
		expect(carry(listResult)).toBe(CARRY);
	});

	it("calls a routine by the address and flags that follow ShellService::Call, with the registers untouched", () => {
		const files = newFiles();
		const { entry, shellSelectors } = dispatcherSymbols();
		const commandAddress = 0x9000;
		const handler = 0x6300;
		const seen = 0x6400; // A, X and Y as the routine got them
		const returned = 0x6403; // A the routine returned
		const after = 0x6404; // set by the code after the operands
		const mapKeep = 0;
		const call = (selector: number) => [
			"LDA #$11",
			"LDX #$22",
			"LDY #$33",
			`JSR ${entry}`,
			`.DB ${selector}`,
			`.DW ${handler}`,
			`.DB ${mapKeep}`,
			`STA ${returned}`,
			"LDA #$5A",
			`STA ${after}`,
			"LDA #0",
			"RTS",
		];
		files.files.set("/VOL/BIN/PROBECALL", {
			type: TYPE_BIN,
			aux: commandAddress,
			data: assembleListing(commandAddress, call(shellSelectors.CALL!).join("\n")),
		});
		const m = bootSystem(files);
		assembleListing(
			handler,
			[`STA ${seen}`, `STX ${seen + 1}`, `STY ${seen + 2}`, "LDA #$99", "RTS"].join("\n"),
		).forEach((byte, i) => m.bus.write(handler + i, byte));

		type(m, files, "PROBECALL");
		expect([m.bus.read(seen), m.bus.read(seen + 1), m.bus.read(seen + 2)]).toEqual([0x11, 0x22, 0x33]);
		expect(m.bus.read(returned)).toBe(0x99);
		expect(m.bus.read(after)).toBe(0x5a);
	});

	it("reads the initial BASIC command from the pointer passed at entry", () => {
		const files = newFiles();
		const m = bootSystem(files);
		typeKeys(m, "BASIC\n");
		const binCall = residentSymbols().BINCALL!;
		go(m, files, () => pc(m) === binCall);

		const tail = "HELP";
		for (const [i, char] of [...tail, "\r"].entries()) {
			m.bus.write(PROGRAM + i, char.charCodeAt(0) | 0x80);
		}
		m.regs.setUint8(REG_A_OFFSET, tail.length);
		m.regs.setUint8(REG_X_OFFSET, PROGRAM & 0xff);
		m.regs.setUint8(REG_Y_OFFSET, PROGRAM >> 8);

		go(m, files, () => pc(m) === GETLN);
		expect(screenOutput(m).join("\n")).toContain("SHELL COMMAND");
	});

	it("rebinds BASIC when the shell loads it at a different address", () => {
		const files = newFiles();
		files.files.set("/VOL/BIN/ECHO", { type: TYPE_BIN, aux: RELOCATABLE, data: shellEcho });
		const source = [
			"10 ONERR GOTO 100",
			"20 D%=0: X=1/D%",
			"30 IF X=0.5 THEN PRINT 32767+2",
			"40 STOP",
			'50 PRINT "CONTINUED": END',
			"100 D%=2: RESUME",
		].join("\n");
		const std = tokenizeApplesoft(source);
		files.files.set("DEMO", {
			type: TYPE_BIN,
			aux: PROGRAM,
			data: compileApplesoft(std.bytes, std.address, PROGRAM).bytes,
		});
		const m = startBasic(files);
		type(m, files, "EXIT");

		const himem = residentSymbols().HIMEMPAGE!;
		const lowerLimit = INITIAL_HIMEM - BLOCK_SIZE;
		m.bus.write(himem, lowerLimit >> 8);
		expect(type(m, files, "BASIC HELP")).toContain("SHELL COMMAND");
		expect(m.bus.read(himem) << 8).toBe(BASIC_HEAP_TOP - BLOCK_SIZE);
		expect(type(m, files, "SHELL ECHO hook")).toMatch(/\nHOOK$/);
		expect(type(m, files, "SHELL BASIC")).toMatch(/\n\?(?:PROGRAM TOO BIG|NOT FROM A PROGRAM)$/);
		expect(type(m, files, "RUN DEMO")).toMatch(/\n32769\nBREAK IN 40$/);
		expect(type(m, files, "CONT")).toMatch(/\nCONTINUED$/);
		type(m, files, "EXIT");
		expect(m.bus.read(himem) << 8).toBe(lowerLimit);

		const variableBase = 0x8000;
		const tightLimit = variableBase + (BASIC_ORG - BASIC_HEAP_TOP) + saplingBlocks(shellBasic.length) * BLOCK_SIZE;
		m.bus.write(himem, tightLimit >> 8);
		expect(type(m, files, "BASIC")).toContain("?PROGRAM TOO BIG");
		expect(m.bus.read(PROMPT) & 0x7f).toBe(">".charCodeAt(0));
		expect(m.bus.read(himem) << 8).toBe(tightLimit);
	});

	it("runs a program file, and comes back to the prompt", () => {
		const files = newFiles();
		const std = tokenizeApplesoft('10 FOR I=1 TO 3: PRINT I;"A";: NEXT\n20 PRINT SQR(2);LEN("HI")');
		const fast = compileApplesoft(std.bytes, std.address, PROGRAM);
		files.files.set("HELLO", { type: TYPE_BIN, aux: PROGRAM, data: fast.bytes });
		const m = startBasic(files);
		const out = type(m, files, 'run "hello"');
		expect(out).toContain("1A2A3A1.414213562");
		expect(pc(m)).toBe(GETLN); // the prompt again
		expect(type(m, files, "run hello")).toContain("1A2A3A1.414213562"); // the quotes are optional
		expect(type(m, files, '  RuN"hello"')).toContain("1A2A3A1.414213562");
		expect(type(m, files, "RUN HELLO  , ignored")).toContain("1A2A3A1.414213562");
	});

	it("keeps a stopped program and isolates the next child allocation after failed preflight", () => {
		const files = newFiles();
		const original = installProgram(files, "OLD", '10 STOP\n20 PRINT "STILL HERE"');
		const m = startBasic(files);
		expect(type(m, files, "RUN OLD")).toContain("BREAK IN 10");
		const { REGIONS, NEXT_HANDLE } = memorySymbols();
		const { memorySpaces } = dispatcherSymbols();
		const guard = REGIONS! + 15 * 8;
		m.bus.load(guard, Uint8Array.of(memorySpaces.MAIN!, 0, (PROGRAM >> 8) + 1, 1, 7, 0, 42, 0));
		const table = Array.from(m.bus.readPhysicalRange(REGIONS!, 256));
		const handle = word(m, NEXT_HANDLE!);
		let closes = 0;
		const file = {
			type: TYPE_BIN,
			aux: PROGRAM,
			data: new Uint8Array(257),
			beforeRead: () => {
				throw new Error("rejected program reached READ");
			},
			close: () => {
				closes++;
				return 0;
			},
		};
		files.files.set("CLASH", file);
		files.files.set("OVER", { ...file, aux: 0x7f00 });
		files.files.set("LOW", { ...file, aux: 0x0800 });
		files.files.set("EMPTY", { ...file, data: new Uint8Array() });
		files.files.set("HUGE", { ...file, data: new Uint8Array(0x10001) });
		files.files.set("BADSIZE", { ...file, eofError: IO_ERROR });
		expect(type(m, files, "RUN CLASH")).toContain("?PROGRAM TOO BIG");
		expect(type(m, files, "LOAD OVER")).toContain("?PROGRAM TOO BIG");
		expect(type(m, files, "LOAD LOW")).toContain("?LOADS OUTSIDE");
		expect(type(m, files, "LOAD EMPTY")).toContain("NOT AN APPLESOFT2 PROGRAM");
		expect(type(m, files, "LOAD HUGE")).toContain("?PROGRAM TOO BIG");
		expect(type(m, files, "LOAD BADSIZE")).toContain("$27");
		expect(closes).toBe(5);
		expect(Array.from(m.bus.readPhysicalRange(REGIONS!, 256))).toEqual(table);
		expect(word(m, NEXT_HANDLE!)).toBe(handle);
		expect(Array.from(m.bus.readPhysicalRange(PROGRAM, original.length))).toEqual(Array.from(original));
		// A stale replacement slot would let this child overwrite the program record.
		const at = BASIC_HEAP_TOP - BLOCK_SIZE;
		files.files.set("/VOL/BIN/PROBE", { type: TYPE_BIN, aux: at, data: assembleListing(at, "LDA #7\nRTS") });
		expect(type(m, files, "SHELL PROBE")).toContain("COMMAND EXIT $07");
		expect(Array.from(m.bus.readPhysicalRange(REGIONS!, 15 * 8))).toEqual(table.slice(0, 15 * 8));
		expect(type(m, files, "CONT")).toMatch(/\nSTILL HERE$/);
	});

	it("loads an image with caller-supplied byte bounds and type policy and rejects foreign replacement", () => {
		const files = newFiles();
		const data = Uint8Array.of(1, 2, 3, 4, 5, 6);
		const start = 0x60fd;
		const limit = start + data.length;
		const at = BASIC_HEAP_TOP - BLOCK_SIZE;
		const request = 0x6200;
		const path = 0x6220;
		const types = 0x6240;
		const result = 0x6250;
		const { entry, kernelSelectors, loadErrors, imageOps, memorySpaces } = dispatcherSymbols();
		const table = memorySymbols().REGIONS!;
		const temporarySlot = table + 13 * 8;
		const temporary = () => Array.from(m.bus.readPhysicalRange(temporarySlot, 5));
		const probes = (op: number) => ({
			type: TYPE_BIN,
			aux: at,
			data: assembleListing(
				at,
				[
					`LDA #${request & 0xff}`,
					`LDX #${request >> 8}`,
					`LDY #${op}`,
					`JSR ${entry}`,
					`.DB ${kernelSelectors.LOADIMAGE!}`,
					`STA ${result}`,
					`STX ${result + 1}`,
					"PHP",
					"PLA",
					`STA ${result + 2}`,
					"LDA #0",
					"RTS",
				].join("\n"),
			),
		});
		const live: number[][] = [];
		files.files.set("/VOL/BIN/TEMP", probes(imageOps.TEMPORARY!));
		files.files.set("/VOL/BIN/RETAIN", probes(imageOps.RETAIN!));
		const file = {
			type: TYPE_TXT,
			aux: start,
			data,
			beforeRead: () => live.push(temporary()),
			close: () => {
				live.push(temporary());
				return 0;
			},
		};
		files.files.set("IMAGE", file);
		installProgram(files, "BPROG", "10 END");
		const m = bootSystem(files);
		m.bus.load(path, Uint8Array.of(5, ...Buffer.from("IMAGE")));
		m.bus.load(types, Uint8Array.of(1, TYPE_TXT));
		const requestBytes = (last: number, handle = 0) => {
			const bytes = new Uint8Array(15);
			const view = new DataView(bytes.buffer);
			for (const [offset, value] of [[0, path], [2, types], [4, start], [6, last], [12, handle]] as const) {
				view.setUint16(offset, value, true);
			}
			return bytes;
		};
		const error = (code: number) => {
			expect(m.bus.read(result)).toBe(code);
			expect(m.bus.read(result + 2) & (CARRY | 0x40)).toBe(CARRY);
		};
		m.bus.load(request, requestBytes(limit));
		type(m, files, "TEMP");
		expect(m.bus.read(result + 2) & CARRY).toBe(0);
		expect(word(m, request + 8)).toBe(start);
		expect(word(m, request + 10)).toBe(data.length);
		expect(m.bus.readPhysicalRange(start, data.length)).toEqual(data);
		expect(live).toEqual(Array(2).fill([memorySpaces.MAIN, 0, start >> 8, 2, 1]));
		expect(m.bus.read(temporarySlot)).toBe(0);

		m.bus.load(request, requestBytes(limit - 1));
		type(m, files, "TEMP");
		error(loadErrors.TOOLARGE!);
		expect(live).toHaveLength(3); // the rejected open closes without reaching READ
		m.bus.write(types + 1, TYPE_BIN);
		type(m, files, "TEMP");
		error(loadErrors.NOTBINARY!);
		expect(live).toHaveLength(3);

		type(m, files, "BASIC");
		type(m, files, "LOAD BPROG");
		const basicSlot = table + 14 * 8;
		const basicRecord = m.bus.readPhysicalRange(basicSlot, 8);
		const handle = word(m, basicSlot + 6);
		expect(handle).not.toBe(0);
		m.bus.load(request, requestBytes(limit, handle));
		m.bus.write(types + 1, TYPE_TXT);
		type(m, files, "SHELL RETAIN");
		error(loadErrors.INVALIDCLAIM!);
		expect(m.bus.readPhysicalRange(basicSlot, 8)).toEqual(basicRecord);
		expect(live).toHaveLength(3);
	});

	it("refuses a full table without writing and accepts the first legal program byte after recovery", () => {
		const files = newFiles();
		const m = startBasic(files);
		const start = 0x0801;
		const std = tokenizeApplesoft('10 PRINT "RECOVERED"');
		const { bytes } = compileApplesoft(std.bytes, std.address, start);
		let reads = 0;
		files.files.set("DEMO", {
			type: TYPE_BIN,
			aux: start,
			data: bytes,
			beforeRead: () => {
				reads++;
			},
		});
		const table = memorySymbols().REGIONS!;
		const { memorySpaces } = dispatcherSymbols();
		for (let i = 14; i < 32; i++) m.bus.write(table + i * 8, memorySpaces.AUXBANK!);
		const before = Array.from(m.bus.readPhysicalRange(table, 256));
		m.bus.write(start, 0x55);
		expect(type(m, files, "LOAD DEMO")).toContain("?PROGRAM TOO BIG");
		expect(reads).toBe(0);
		expect(m.bus.read(start)).toBe(0x55);
		expect(Array.from(m.bus.readPhysicalRange(table, 256))).toEqual(before);
		m.bus.write(table + 31 * 8, 0);
		expect(type(m, files, "RUN DEMO")).toMatch(/\nRECOVERED$/);
		expect(reads).toBe(1);
		expect(m.bus.read(table + 31 * 8)).toBe(memorySpaces.MAIN);
	});

	it("reserves through CLOSE then retains only the unaligned BASIC program", () => {
		const files = newFiles();
		const m = startBasic(files);
		const { memorySpaces } = dispatcherSymbols();
		const first = memorySymbols().REGIONS! + 12 * 8;
		const basic = Array.from(m.bus.readPhysicalRange(first, 16));
		const slot = first + 16;
		const record = () => Array.from(m.bus.readPhysicalRange(slot, 5));
		const start = 0x7dff;
		const std = tokenizeApplesoft('10 PRINT "EXACT"');
		const { bytes } = compileApplesoft(std.bytes, std.address, start);
		const data = new Uint8Array(0x8000 - start);
		data.set(bytes);
		const live: number[][] = [];
		files.files.set("EXACT", {
			type: TYPE_BIN,
			aux: start,
			data,
			beforeRead: () => live.push(record()),
			close: () => {
				live.push(record());
				return 0;
			},
		});
		for (let i = 0; i < 2; i++) {
			m.bus.write(0x8000, 0x55);
			type(m, files, "LOAD EXACT");
			expect(m.bus.read(0x8000)).toBe(0x55);
			expect(record()).toEqual([memorySpaces.MAIN, 0, 0x7d, Math.ceil((0xff + bytes.length) / 256), 1]);
			expect(Array.from(m.bus.readPhysicalRange(first, 16))).toEqual(basic);
		}
		expect(live).toEqual(Array(4).fill([memorySpaces.MAIN, 0, 0x7d, 3, 1]));
		expect(type(m, files, "RUN")).toMatch(/\nEXACT$/);
	});

	it("moves the same BASIC claim with a full table and releases it on EXIT", () => {
		const files = newFiles();
		installProgram(files, "OLD", "10 END");
		const start = 0x3201;
		const std = tokenizeApplesoft("10 PRINT 123");
		const { bytes } = compileApplesoft(std.bytes, std.address, start);
		files.files.set("NEWPROG", { type: TYPE_BIN, aux: start, data: bytes });
		const m = startBasic(files);
		const { memorySpaces, memoryRegionFlags } = dispatcherSymbols();
		const table = memorySymbols().REGIONS!;
		const slot = table + 14 * 8;
		type(m, files, "LOAD OLD");
		const handle = word(m, slot + 6);
		expect(handle).not.toBe(0);
		for (let i = 15; i < 32; i++) m.bus.write(table + i * 8, memorySpaces.AUXBANK!);
		for (const [file, page] of [
			["NEWPROG", start >> 8],
			["OLD", PROGRAM >> 8],
		] as const) {
			type(m, files, "LOAD " + file);
			expect(Array.from(m.bus.readPhysicalRange(slot, 6))).toEqual([
				memorySpaces.MAIN,
				0,
				page,
				1,
				1,
				memoryRegionFlags.PROGRAM! | memoryRegionFlags.IMAGE!,
			]);
			expect(word(m, slot + 6)).toBe(handle);
		}
		type(m, files, "EXIT");
		expect(m.bus.read(slot)).toBe(0);
	});

	it("drops the old claim for a truncated header or an end past EOF", () => {
		const files = newFiles();
		const data = installProgram(files, "OLD", "10 PRINT 123");
		const m = startBasic(files);
		for (const length of [2, data.length - 1]) {
			type(m, files, "LOAD OLD");
			files.files.set("SHORT", { type: TYPE_BIN, aux: PROGRAM, data: data.slice(0, length) });
			expect(type(m, files, "LOAD SHORT")).toContain("NOT AN APPLESOFT2 PROGRAM");
			expect(m.bus.read(memorySymbols().REGIONS! + 14 * 8)).toBe(0);
			expect(type(m, files, "LIST")).toContain("NO PROGRAM");
		}
	});

	it("invalidates BASIC after transfer errors and releases the program reservation", () => {
		const files = newFiles();
		const data = installProgram(files, "OLD", "10 END");
		const m = startBasic(files);
		const slot = memorySymbols().REGIONS! + 14 * 8;
		for (const fault of [{ readErrorAt: 0 }, { close: () => IO_ERROR }, { reportedLength: data.length + 1 }]) {
			type(m, files, "LOAD OLD");
			files.files.set("BAD", { type: TYPE_BIN, aux: PROGRAM, data, ...fault });
			expect(type(m, files, "LOAD BAD")).toContain("reportedLength" in fault ? "$4C" : "$27");
			expect(m.bus.read(slot)).toBe(0);
			expect(type(m, files, "RUN")).toContain("NO PROGRAM");
		}
	});

	it("keeps the loaded program and its CONT state when RUN cannot find a file", () => {
		const files = newFiles();
		const std = tokenizeApplesoft('10 STOP\n20 PRINT "RESUMED"');
		const { bytes } = compileApplesoft(std.bytes, std.address, PROGRAM);
		files.files.set("DEMO", { type: TYPE_BIN, aux: PROGRAM, data: bytes });
		const m = startBasic(files);
		expect(type(m, files, "RUN DEMO")).toContain("BREAK IN 10");
		expect(type(m, files, "RUN NOPE")).toContain("FILE NOT FOUND");
		expect(type(m, files, "LIST")).toContain(" 10  STOP");
		expect(type(m, files, "CONT")).toMatch(/\nRESUMED$/);
		expect(type(m, files, "RUN")).toMatch(/\nBREAK IN 10$/);
	});

	it.each([
		{ handler: "", output: "BREAK IN 30", trapped: false },
		{ handler: "5 ONERR GOTO 100\n", output: "TRAPPED 255/30\nRESUMED", trapped: true },
	])("handles Ctrl-C during a running program ($output)", ({ handler, output, trapped }) => {
		const files = newFiles();
		const call = 0x2400;
		const source =
			handler +
			"10 FOR I%=1 TO 1: GOSUB 30: NEXT: END\n" +
			`30 CALL ${call}: PRINT "RESUMED": RETURN\n` +
			'100 PRINT "TRAPPED ";PEEK(222);"/";PEEK(218)+256*PEEK(219): RESUME';
		const std = tokenizeApplesoft(source);
		const fast = compileApplesoft(std.bytes, std.address, PROGRAM);
		files.files.set("DEMO", { type: TYPE_BIN, aux: PROGRAM, data: fast.bytes });
		const m = startBasic(files);
		m.bus.write(call, 0x60); // RTS
		typeKeys(m, "RUN DEMO\n");
		go(m, files, () => pc(m) === call);
		m.bus.keyboard?.pressKey("c", "KeyC", true);
		go(m, files, () => pc(m) === GETLN);
		expect(screenOutput(m).join("\n")).toContain(output);
		if (!trapped) {
			expect(screenOutput(m)).not.toContain("RESUMED");
			expect(type(m, files, "CONT")).toMatch(/\nRESUMED$/);
			expect(type(m, files, "CONT")).toContain("?CAN'T CONTINUE ERROR");
		}
	});

	it("breaks while GET is waiting for a key and retries it on CONT", () => {
		const files = newFiles();
		const std = tokenizeApplesoft('10 GET A$: PRINT "KEY=";A$');
		const fast = compileApplesoft(std.bytes, std.address, PROGRAM);
		files.files.set("DEMO", { type: TYPE_BIN, aux: PROGRAM, data: fast.bytes });
		const m = startBasic(files);
		typeKeys(m, "RUN DEMO\n");
		const get = runtimeSymbols().S_GET;
		go(m, files, () => m.bus.altZp && pc(m) === get);
		runUntil(m, () => pc(m) === KEYIN_LOOP);
		m.bus.keyboard?.pressKey("c", "KeyC", true);
		go(m, files, () => pc(m) === GETLN);
		const output = screenOutput(m).join("\n");
		expect(output).toContain("BREAK IN 10");
		expect(output).not.toContain("KEY=");
		expect(type(m, files, "CONT\nX")).toContain("KEY=X");
	});

	it("accepts only runner commands at the BASIC prompt", () => {
		const files = newFiles();
		const m = startBasic(files);
		for (const line of ['PRINT "SCREEN"', "GOTO 100", "N%=42", "10 PRINT 123", "CONT EXTRA", "HELPER"]) {
			expect(type(m, files, line)).toMatch(/\n\?SYNTAX ERROR$/);
		}
		expect(type(m, files, "PR# 0")).toMatch(/\n\]PR# 0$/);
		expect(type(m, files, "PR#0")).toMatch(/\n\]PR#0$/);
		expect(type(m, files, "help")).toMatch(
			/\nLOAD "PATH"\nRUN \["PATH"\]\nCONT\nLIST \[FIRST-LAST\]\nEDIT\nPR# SLOT\nSHELL COMMAND\nHELP\nEXIT\nQUIT$/,
		);
	});

	it("LIST decodes ROM tokens in ampersand arguments through the next statement separator", () => {
		const files = newFiles();
		const std = tokenizeApplesoft('10 &A,1-2,"X:Y":PRINT 1');
		const { bytes } = compileApplesoft(std.bytes, std.address, PROGRAM);
		files.files.set("DEMO", { type: TYPE_BIN, aux: PROGRAM, data: bytes });
		const m = startBasic(files);
		type(m, files, "LOAD DEMO");
		expect(type(m, files, "LIST").replaceAll(/\s/g, "")).toContain('10&A,1-2,"X:Y":PRINT1');
	});

	it("runs compiled hex literals and lists them with their original radix", () => {
		const files = newFiles();
		const std = tokenizeApplesoft(
			'10 DEF FN F(X)=X+$100+$3A+LEN("A:B"):PRINT "DEFINED"\n20 PRINT FN F($0),-$ff,$ffff\n30 PRINT $C030;"/";49200\n40 PRINT FN F(1)',
		);
		const { bytes } = compileApplesoft(std.bytes, std.address, PROGRAM);
		files.files.set("DEMO", { type: TYPE_BIN, aux: PROGRAM, data: bytes });
		const m = startBasic(files);
		type(m, files, "LOAD DEMO");
		const listed = type(m, files, "LIST").replaceAll(/\s/g, "");
		expect(listed).toContain('10DEFFNF(X)=X+$100+$3A+LEN("A:B"):PRINT"DEFINED"');
		expect(listed).toContain("20PRINTFNF($0),-$FF,$FFFF");
		expect(listed).toContain('30PRINT$C030;"/";49200');
		const output = type(m, files, "RUN");
		expect(output).toMatch(/DEFINED\n\s*317\s+-255\s+65535/);
		expect(output).toContain("49200/49200");
		expect(output).toMatch(/\n318$/);
	});

	it.each(["LIST", "RUN"])("interrupts a listing started by %s with Ctrl-C", (command) => {
		const files = newFiles();
		const std = tokenizeApplesoft('10 LIST 100-: PRINT "DONE": END\n100 REM\n110 PRINT "LAST LINE"');
		const { bytes } = compileApplesoft(std.bytes, std.address, PROGRAM);
		files.files.set("DEMO", { type: TYPE_BIN, aux: PROGRAM, data: bytes });
		const m = startBasic(files);
		type(m, files, "LOAD DEMO");
		typeKeys(m, `${command}\n`);
		const { COUT } = firmwareSymbols();
		const { LISTSTART } = listerSymbols();
		go(m, files, () => pc(m) === LISTSTART && m.bus.altZp && m.bus.lcBank2);
		go(m, files, () => pc(m) === COUT);
		m.bus.keyboard?.pressKey("c", "KeyC", true);
		go(m, files, () => pc(m) === GETLN);
		const out = screenOutput(m).join("\n");
		expect(out).not.toContain("LAST LINE");
		if (command === "RUN") {
			expect(out).toContain("BREAK IN 10");
			expect(out).not.toContain("DONE");
			expect(type(m, files, "CONT")).toMatch(/\nDONE$/);
		} else {
			expect(out).not.toContain("BREAK");
			expect(type(m, files, "LIST 110")).toContain("LAST LINE");
		}
	});

	it("branches within a compiled program and continues with its variables intact", () => {
		const files = newFiles();
		installProgram(files, "DEMO", "10 A%=11: STOP\n20 IF A%=11 THEN 100\n30 END\n100 A%=A%+1: PRINT A%");
		const m = startBasic(files);
		expect(type(m, files, "RUN DEMO")).toContain("BREAK IN 10");
		expect(type(m, files, "CONT")).toMatch(/\n12$/);
	});

	it("rejects a version 4 fast file", () => {
		const files = newFiles();
		const std = tokenizeApplesoft("10 PRINT 42");
		const { bytes } = compileApplesoft(std.bytes, std.address, PROGRAM);
		bytes[1] = 4;
		files.files.set("OLD", { type: TYPE_BIN, aux: PROGRAM, data: bytes });
		const m = startBasic(files);
		expect(type(m, files, "LOAD OLD")).toContain("NOT AN APPLESOFT2 PROGRAM");
		expect(type(m, files, "LIST")).toContain("NO PROGRAM");
	});

	it.each([
		{ key: "Escape", label: "Esc" },
		{ key: "c", code: "KeyC", ctrl: true, label: "Ctrl-C" },
	])("runs the fast-form demo from disk, draws its menu, and quits on $label", ({ key, code, ctrl }) => {
		const demo = 0x0801;
		const data = readFileSync(new URL("demo.fast%23f10801", examples));
		const files = newFiles();
		files.files.set("DEMO.FAST", { type: TYPE_BIN, aux: demo, data });
		files.files.set("MENU.FX", { type: TYPE_BIN, aux: MENU_FX, data: assembleMenuFx() });
		const m = startBasic(files);
		typeKeys(m, "RUN DEMO.FAST\n");
		runUntil(m, () => pc(m) !== GETLN);
		const get = runtimeSymbols().S_GET;
		go(m, files, () => pc(m) === GETLN || (m.bus.altZp && pc(m) === get));
		const screen = screenOutput(m).join("\n");
		expect(screen).toContain("VM6502 //E: THE EXAMPLES");
		expect(screen).toContain("DEMOSCENE INTRO");
		expect(screen).toContain("A LOGO, RAINBOWS AND LETTERS COLOURED");
		expect(files.prefix).toBe("EXAMPLES/");
		m.bus.keyboard?.pressKey("ArrowDown");
		runUntil(m, () => pc(m) !== get);
		go(m, files, () => m.bus.altZp && pc(m) === get);
		m.bus.keyboard?.releaseKey("ArrowDown");
		expect(screenOutput(m).join("\n")).toContain("A WATERFALL, A LAKE, LAVA AND STARS:");
		runUntil(m, () => pc(m) === KEYIN_LOOP);
		m.bus.keyboard?.pressKey(key, code, ctrl);
		go(m, files, () => pc(m) === GETLN);
		expect(m.bus.read(975)).toBe(2);
		const output = screenOutput(m).join("\n");
		expect(output).not.toContain("Error 255");
		expect(output).not.toContain("BREAK");
	});

	it("launches the fast INTRO and falls back to silent graphics when MODPLAYER is absent", () => {
		const files = newFiles();
		files.prefix = "/VOL/EXAMPLES/";
		files.fileInfoPaths = [];
		files.files.set("/VOL/DEMO", {
			type: TYPE_BIN,
			aux: 0x0801,
			data: readFileSync(new URL("demo.fast%23f10801", examples)),
		});
		files.files.set("MENU.FX", { type: TYPE_BIN, aux: MENU_FX, data: assembleMenuFx() });
		const intro = new TextDecoder().decode(readFileSync(new URL("demo-intro.bas", examples)));
		const launcher = tokenizeApplesoft(intro);
		const { bytes, address } = compileApplesoft(launcher.bytes, launcher.address);
		files.files.set("INTRO.FAST", { type: TYPE_BIN, aux: address, data: bytes });
		// Model INTRO.FX's loading entry and mark when the main entry is called.
		const graphics = assembleListing(0x4000, "JMP :INTRO\nLDA #1\nSTA $7B16\nRTS\n:INTRO LDA #1\nSTA $6000\nRTS");
		files.files.set("/VOL/EXAMPLES/INTRO.FX", { type: TYPE_BIN, aux: 0x4000, data: graphics });
		const m = startBasic(files);
		const get = runtimeSymbols().S_GET;
		const inMenu = () => m.bus.altZp && pc(m) === get;
		typeKeys(m, "RUN /VOL/DEMO\n");
		go(m, files, inMenu);
		typeKeys(m, "\n");
		runUntil(m, () => pc(m) !== get);
		go(m, files, inMenu);
		expect(m.bus.read(0x6000)).toBe(1);
		expect(files.fileInfoPaths).toContain("/VOL/MODPLAYER");
		expect(screenOutput(m).join("\n")).toContain("DEMOSCENE INTRO");
	});

	it("gracefully stops PLAY.MOD when its Applesoft2 player is absent", () => {
		const files = newFiles();
		files.fileInfoPaths = [];
		const source = new TextDecoder().decode(readFileSync(new URL("soundcard/play.mod.bas", examples)));
		installProgram(files, "PLAY.MOD", source);
		const m = startBasic(files);
		expect(type(m, files, "RUN PLAY.MOD")).toContain("MODPLAYER VERSION 6 REQUIRED");
		expect(files.fileInfoPaths).toContain("MODPLAYER");
		expect(files.fileInfoPaths).not.toContain("TRACKER");
	});

	it("runs a CALL extension on the main stack and restores the aux runtime with IRQs masked", () => {
		const files = newFiles();
		const { entry, selectors } = dispatcherSymbols();
		const code = 0x6000;
		files.files.set("NATIVE", {
			type: TYPE_BIN,
			aux: code,
			data: assembleListing(
				code,
				[
					"LDA #<:MAIN",
					"LDX #>:MAIN",
					`JSR ${entry}`,
					`.DB ${selectors.CALLMAIN}`,
					"PHP",
					"PLA",
					"STA $7000",
					"LDA $C016",
					"STA $7001",
					"RTS",
					":MAIN LDA $C016",
					"STA $7002",
					"CLI",
					"RTS",
				].join("\n"),
			),
		});
		installProgram(files, "TEST", '10 A%=42: PRINT CHR$(4)"BLOAD NATIVE"\n20 CALL 24576: PRINT A%');
		const m = startBasic(files);
		expect(type(m, files, "RUN TEST")).toMatch(/\n42$/);
		expect(m.bus.read(0x7000) & 0x05).toBe(0x04);
		expect(m.bus.read(0x7001) & 0x80).toBe(0x80);
		expect(m.bus.read(0x7002) & 0x80).toBe(0);
	});

	it("says what is wrong with a file", () => {
		const files = newFiles();
		files.files.set("TEXT", { type: TYPE_TXT, aux: 0, data: new Uint8Array(4) });
		files.files.set("JUNK", { type: TYPE_BIN, aux: PROGRAM, data: new Uint8Array(40) });
		const oldFast = new Uint8Array(40);
		oldFast.set([0xa2, 0x02]);
		files.files.set("OLD", { type: TYPE_BIN, aux: PROGRAM, data: oldFast });
		files.files.set("LOW", { type: TYPE_BIN, aux: 0x0300, data: new Uint8Array(40) });
		files.files.set("BIG", { type: TYPE_BIN, aux: 0x7f00, data: new Uint8Array(0x400) });
		const m = startBasic(files);
		expect(type(m, files, 'RUN "NOPE"')).toContain("FILE NOT FOUND");
		expect(type(m, files, "RUN TEXT")).toContain("NOT AN APPLESOFT2 PROGRAM");
		expect(type(m, files, "RUN JUNK")).toContain("NOT AN APPLESOFT2 PROGRAM");
		expect(type(m, files, "RUN OLD")).toContain("NOT AN APPLESOFT2 PROGRAM");
		expect(type(m, files, "RUN LOW")).toContain("?LOADS OUTSIDE");
		expect(type(m, files, "RUN BIG")).toContain("?PROGRAM TOO BIG");
		expect(type(m, files, "RUN")).toContain("NO PROGRAM");
		expect(type(m, files, "LOAD")).toContain("?SYNTAX ERROR");
		expect(type(m, files, "RUNX")).toContain("?SYNTAX ERROR");
	});

	it("SHELL runs a command from a program, and a failure is an error ONERR catches", () => {
		const files = newFiles();
		files.prefix = "/VOL/";
		files.files.set("/VOL/BIN/ECHO", { type: TYPE_BIN, aux: RELOCATABLE, data: shellEcho });
		const source = [
			'10 A$="echo Hello": SHELL A$+" there"',
			'20 PRINT "NEXT"',
			"30 ONERR GOTO 60",
			'40 SHELL "nope"',
			'50 PRINT "NOT HERE": END',
			'60 PRINT "CAUGHT";PEEK(222)',
		].join("\n");
		const std = tokenizeApplesoft(source);
		files.files.set("PROG", {
			type: TYPE_BIN,
			aux: PROGRAM,
			data: compileApplesoft(std.bytes, std.address, PROGRAM).bytes,
		});
		const m = startBasic(files);
		const out = type(m, files, "RUN PROG");
		expect(out).toContain("HELLO THERE"); // the line is parsed as GETLN's: upper case
		expect(out).toContain("NEXT");
		expect(out).toContain("?FILE NOT FOUND");
		expect(out).toContain("CAUGHT253");
		expect(out).not.toContain("NOT HERE");
		expect(out).not.toContain("\u0004");
	});

	it.each([
		{ command: "MISSING", message: "FILE NOT FOUND" },
		{ command: "JUNK", message: "NOT A BINARY FILE" },
		{ command: "QUIT", message: "NOT FROM A PROGRAM" },
	])("reports a failed SHELL $command once and lets ONERR catch it", ({ command, message }) => {
		const files = newFiles();
		files.files.set("/VOL/BIN/JUNK", { type: TYPE_TXT, aux: 0, data: Uint8Array.of(0) });
		installProgram(
			files,
			"PROG",
			[
				"10 ONERR GOTO 40",
				`20 SHELL "${command}"`,
				'30 PRINT "NOT HERE": END',
				'40 PRINT "CAUGHT";PEEK(222)',
			].join("\n"),
		);
		const m = startBasic(files);
		const output = type(m, files, "RUN PROG");
		expect(output.split("\n").filter((line) => line === `?${message}`)).toHaveLength(1);
		expect(output).toContain("CAUGHT253");
		expect(output).not.toContain("NOT HERE");
	});

	it("protects the loaded BASIC program, arrays and strings when SHELL runs at the prompt", () => {
		const files = newFiles();
		const heapTop = BASIC_HEAP_TOP;
		const program = installProgram(
			files,
			"PROG",
			[
				`10 HIMEM: ${heapTop}`,
				"20 LOMEM: $3000",
				'30 DIM A%(100): A%(0)=1234: S$="KEEP"+" ME"',
				'40 STOP: PRINT A%(0);":";S$',
				"50 HIMEM: $4200: STOP",
			].join("\n"),
		);
		const command = Uint8Array.of(0x60); // RTS with the argument length (zero) still in A.
		const crossingHeap = new Uint8Array(BLOCK_SIZE);
		crossingHeap.set(command);
		for (const [name, aux, data] of [
			["ARRAYS", 0x3000, command],
			["PROGRAM", PROGRAM, command],
			["FREE", 0x6000, command],
			["CROSS", heapTop - BLOCK_SIZE, crossingHeap],
			["HEAP", heapTop - 0x100, command],
			["SMALL", 0xb600, command],
			["ECHO", RELOCATABLE, shellEcho],
		] as const) {
			files.files.set(`/VOL/BIN/${name}`, { type: TYPE_BIN, aux, data });
		}

		const m = startBasic(files);
		expect(type(m, files, "RUN PROG")).toContain("BREAK IN 40");
		expect(type(m, files, "SHELL FREE")).not.toContain("?");
		expect(m.bus.read(0x6000)).toBe(command[0]);
		expect(type(m, files, "SHELL ECHO OK")).toMatch(/\nOK$/);
		for (const name of ["ARRAYS", "PROGRAM", "HEAP", "SMALL"]) {
			expect(type(m, files, `SHELL ${name}`)).toMatch(/\n\?BAD COMMAND ADDRESS$/);
		}
		expect(type(m, files, "SHELL CROSS")).toMatch(/\n\?PROGRAM TOO BIG$/);
		expect(type(m, files, "CONT")).toMatch(/\n1234:KEEP ME\nBREAK IN 50$/);
		expect(type(m, files, "SHELL ECHO NO ROOM")).toMatch(/\n\?PROGRAM TOO BIG$/);
		expect(Array.from(program, (_, offset) => m.bus.read(PROGRAM + offset))).toEqual([...program]);
	});

	it("resolves SHELL commands in the shell even when their names are BASIC commands", () => {
		const files = aliasFiles("RESUME=CONT\r");
		files.files.set("/VOL/BIN/CONT", { type: TYPE_BIN, aux: RELOCATABLE, data: shellEcho });
		installProgram(files, "PROG", '10 SHELL "CONT FROM PROGRAM"');
		const m = startBasic(files);
		expect(type(m, files, "CONT")).toContain("CAN'T CONTINUE");
		expect(type(m, files, "SHELL CONT FROM PROMPT")).toMatch(/\nFROM PROMPT$/);
		expect(type(m, files, "SHELL RESUME FROM ALIAS")).toMatch(/\nFROM ALIAS$/);
		expect(type(m, files, "RUN PROG")).toMatch(/\nFROM PROGRAM$/);
	});

	it("passes the literal SHELL command tail at the BASIC prompt", () => {
		const files = newFiles();
		files.files.set("/VOL/BIN/ECHO", { type: TYPE_BIN, aux: RELOCATABLE, data: shellEcho });
		const m = startBasic(files);
		expect(type(m, files, "shell help")).toContain("CD [PATH]");
		type(m, files, "SHELL CD /VOL/WORK");
		expect(files.prefix).toBe("/VOL/WORK/");
		expect(type(m, files, "SHELL PREFIX")).toMatch(/\n\/VOL\/WORK\/$/);
		expect(type(m, files, 'SHELL echo two  "words: here"')).toMatch(/\nTWO  "WORDS: HERE"$/);
		expect(type(m, files, "SHELL MISSING")).toContain("?FILE NOT FOUND");
		expect(type(m, files, "SHELL")).toMatch(/\n\?SYNTAX ERROR$/);
	});

	it("resolves CD / and PREFIX / against the working volume", () => {
		const files = newFiles();
		files.prefix = "";
		const m = bootSystem(files);
		expect(type(m, files, "CD /")).toMatch(/\?PATH NOT FOUND$/);
		expect(files.prefix).toBe("");

		type(m, files, "CD /VOL/WORK");
		type(m, files, "cd /");
		expect(files.prefix).toBe("/VOL/");

		type(m, files, "CD /OTHER.VOL/WORK/SUB");
		type(m, files, 'PREFIX "/"');
		expect(type(m, files, "PREFIX")).toMatch(/\n\/OTHER\.VOL\/$/);
		type(m, files, "CD /");
		expect(files.prefix).toBe("/OTHER.VOL/");
	});

	it("runs disk commands from the shell and starts BASIC fresh on reentry", () => {
		const files = newFiles();
		files.prefix = "/VOL/WORK/";
		const std = tokenizeApplesoft('10 A$="Retained": STOP\n20 PRINT A$');
		const { bytes } = compileApplesoft(std.bytes, std.address, PROGRAM);
		files.files.set("DEMO", { type: TYPE_BIN, aux: PROGRAM, data: bytes });
		const command = { type: TYPE_BIN, aux: RELOCATABLE, data: shellEcho };
		files.files.set("/VOL/BIN/ECHO", command);
		const fixed = { ...command, aux: INITIAL_HIMEM - BLOCK_SIZE };
		files.files.set("/VOL/BIN/WRONG", { ...command, aux: PROGRAM + 1 });
		files.files.set("/VOL/BIN/HIGH", { ...command, aux: INITIAL_HIMEM });
		files.files.set("/VOL/BIN/EMPTY", { ...command, data: new Uint8Array() });
		files.files.set("/VOL/BIN/LARGE", { ...fixed, data: new Uint8Array(0x201) });
		files.files.set("/VOL/BIN/TEXT", { ...command, type: TYPE_TXT });
		files.files.set("/VOL/BIN/FAIL", { ...fixed, data: Uint8Array.of(0xa9, 0x07, 0x60) });
		// relocatable ones: a size the file does not have, and a file with more blocks than the memory below HIMEM
		files.files.set("/VOL/BIN/BADSIZE", { ...command, data: Uint8Array.of(0x00, RELOC_VERSION, 0xff, 0x7f, 0x60) });
		files.files.set("/VOL/BIN/NOTRAP", { ...command, data: Uint8Array.of(0x60, RELOC_VERSION, 0x05, 0x00, 0x60) });
		files.files.set("/VOL/BIN/OLDVER", { ...command, data: Uint8Array.of(0x00, 0x00, 0x05, 0x00, 0x60) });
		// BRK, the version, the table at 13; then: jmp NEXT (its address is the fixup, at 6), NEXT: lda #$42, sta $6100, rts
		files.files.set("/VOL/BIN/FIXUP", {
			...command,
			data: Uint8Array.of(
				0x00,
				RELOC_VERSION,
				0x0d,
				0x00,
				0x4c,
				0x07,
				0x00,
				0xa9,
				0x42,
				0x8d,
				0x00,
				0x61,
				0x60,
				0x06,
				0x00,
			),
		});
		files.files.set("/VOL/BIN/HUGE", { ...command, data: new Uint8Array(0x10000) });

		const m = startBasic(files);
		expect(type(m, files, "RUN DEMO")).toContain("BREAK IN 10");
		type(m, files, "exit");
		expect(type(m, files, "help")).toMatch(/\nCD \[PATH\]/);
		type(m, files, "cd /OTHER/WORK");
		expect(files.prefix).toBe("/OTHER/WORK/");
		expect(type(m, files, 'echo Mixed  Case "as typed"')).toMatch(/\nMixed  Case "as typed"$/);
		expect(type(m, files, "echo")).not.toContain("?SYNTAX ERROR");
		expect(type(m, files, "missing")).toContain("?FILE NOT FOUND");
		expect(type(m, files, "wrong")).toContain("?BAD COMMAND ADDRESS");
		expect(type(m, files, "high")).toContain("?LOADS OUTSIDE");
		expect(type(m, files, "empty")).toContain("?EMPTY COMMAND FILE");
		expect(type(m, files, "large")).toContain("?PROGRAM TOO BIG");
		expect(type(m, files, "badsize")).toContain("?BAD RELOCATABLE COMMAND");
		expect(type(m, files, "notrap")).toContain("?BAD RELOCATABLE COMMAND");
		expect(type(m, files, "oldver")).toContain("?BAD RELOCATABLE COMMAND");
		expect(type(m, files, "huge")).toContain("?PROGRAM TOO BIG");
		m.bus.write(0x6100, 0);
		type(m, files, "fixup");
		expect(m.bus.read(0x6100)).toBe(0x42); // the jmp went to where the command was loaded
		expect(type(m, files, "text")).toContain("?NOT A BINARY FILE");
		expect(type(m, files, "fail")).toContain("?COMMAND EXIT $07");
		type(m, files, "basic");
		expect(type(m, files, "CONT")).toContain("CAN'T CONTINUE");
		expect(type(m, files, "LIST")).toContain("NO PROGRAM");
		type(m, files, "EXIT");
		expect(type(m, files, "BASIC RUN DEMO")).toContain("BREAK IN 10");
		expect(type(m, files, "CONT")).toMatch(/\nRetained$/);
	});

	it("validates the whole relocation table before patching a command", () => {
		const files = newFiles();
		files.prefix = "/VOL/";
		const m = bootSystem(files);
		const malformed = [
			["SHORT", [0, RELOC_VERSION, 7]],
			["NOCODE", [0, RELOC_VERSION, 4, 0, 0]],
			["INHEADER", [0, RELOC_VERSION, 7, 0, 0x60, 0, 0, 1, 0]],
			["INTABLE", [0, RELOC_VERSION, 7, 0, 0x60, 0, 0, 5, 2, 0]],
			["NOEND", [0, RELOC_VERSION, 7, 0, 0x60, 0, 0, 5]],
		] as const;

		for (const [name, bytes] of malformed) {
			const data = Uint8Array.from(bytes);
			files.files.set(`/VOL/BIN/${name}`, { type: TYPE_BIN, aux: RELOCATABLE, data });
			m.bus.write(ECHO_AT + data.length, 0); // A zero in RAM beyond EOF cannot terminate the table.
			expect(type(m, files, name)).toMatch(new RegExp(`>${name}\n\\?BAD RELOCATABLE COMMAND$`));
			expect(Array.from(data, (_, offset) => m.bus.read(ECHO_AT + offset))).toEqual([...data]);
		}

		const data = new Uint8Array(0x102);
		data.set([0, RELOC_VERSION, 0xff, 0, 0x60]);
		data.set([5, 249, 0], 0xff); // Table crosses a page. Fixups are at offsets 5 and 254.
		files.files.set("/VOL/BIN/CROSSPAGE", { type: TYPE_BIN, aux: RELOCATABLE, data });
		expect(type(m, files, "CROSSPAGE")).toMatch(/>CROSSPAGE$/);
		expect(m.bus.read(ECHO_AT + 5)).toBe(ECHO_AT >> 8);
		expect(m.bus.read(ECHO_AT + 254)).toBe(ECHO_AT >> 8);
	});

	it("checks every destination page before BLOAD or BRUN writes an unaligned binary", () => {
		const files = newFiles();
		const m = bootSystem(files);
		const table = memorySymbols().REGIONS!;
		const { memorySpaces } = dispatcherSymbols();
		const first = table + 12 * 8;
		const main = memorySpaces.MAIN!;
		const parent = Uint8Array.of(main, 0, 0x61, 1, 7, 0, 42, 0);
		m.bus.load(first, parent);
		const at = 0x60fe;
		const sentinel = Uint8Array.of(0x55, 0x66, 0x77);
		m.bus.load(at, sentinel);
		const reads: number[][] = [];
		const file = {
			type: TYPE_BIN,
			aux: at,
			data: Uint8Array.of(0x60, 0x11, 0x22),
			beforeRead: () => reads.push(Array.from(m.bus.readPhysicalRange(first + 8, 5))),
		};
		files.files.set("EDGE", file);
		for (const cmd of ["BLOAD EDGE", "BRUN EDGE", "BLOAD EDGE,A$0400", "BLOAD EDGE,A$03FF", "BLOAD EDGE,A$0000"]) {
			expect(type(m, files, cmd)).toContain("?");
			expect(reads).toEqual([]);
			expect(Array.from(m.bus.readPhysicalRange(at, sentinel.length))).toEqual(Array.from(sentinel));
			expect(m.bus.read(first + 8)).toBe(0);
		}
		type(m, files, "BLOAD EDGE,A$60FD");
		expect(reads.pop()).toEqual([main, 0, 0x60, 1, 1]);
		expect(m.bus.read(0x6100)).toBe(0x77);
		type(m, files, "BLOAD EDGE,A$62FE");
		expect(reads.pop()).toEqual([main, 0, 0x62, 2, 1]);
		expect(Array.from(m.bus.readPhysicalRange(0x62fe, 3))).toEqual(Array.from(file.data));
		files.files.set("EDGE", { ...file, aux: 0x62fe, readErrorAt: 0 });
		expect(type(m, files, "BRUN EDGE")).toContain("?");
		expect(m.bus.read(first + 8)).toBe(0);
		expect(Array.from(m.bus.readPhysicalRange(first, 8))).toEqual(Array.from(parent));
		expect(m.bus.read(stubSymbols().CURRENT_OWNER!)).toBe(0);
	});

	it("hands off the loader image for an exact fit and protects BRUN during shell reentry", () => {
		const files = newFiles();
		const m = bootSystem(files);
		const first = memorySymbols().REGIONS! + 12 * 8;
		const { entry, shellSelectors, memorySpaces } = dispatcherSymbols();
		const at = INITIAL_HIMEM - BLOCK_SIZE;
		const line = 0x6200;
		const marker = 0x6300;
		const code = assembleListing(
			at,
			[
				`LDA #${line & 0xff}`,
				`LDX #${line >> 8}`,
				`JSR ${entry}`,
				`.DB ${shellSelectors.EXECUTE}`,
				"LDA #42",
				`STA ${marker}`,
				"RTS",
			].join("\n"),
		);
		const data = new Uint8Array(BLOCK_SIZE);
		data.set(code);
		files.files.set("EXACT", { type: TYPE_BIN, aux: at, data });
		files.files.set("OVER", {
			type: TYPE_BIN,
			aux: at,
			data: new Uint8Array(BLOCK_SIZE + 1),
			beforeRead: () => {
				throw new Error("oversized payload reached READ");
			},
		});
		expect(type(m, files, "BLOAD OVER")).toContain("?PROGRAM TOO BIG");
		type(m, files, "BLOAD EXACT");
		expect(Array.from(m.bus.readPhysicalRange(at, BLOCK_SIZE))).toEqual(Array.from(data));
		m.bus.load(line, Uint8Array.from("ECHO NESTED\r", (c) => c.charCodeAt(0)));
		let nested: number[][] = [];
		files.files.set("/VOL/BIN/ECHO", {
			type: TYPE_BIN,
			aux: RELOCATABLE,
			data: shellEcho,
			beforeRead: () => {
				nested = [first, first + 8].map((p) => Array.from(m.bus.readPhysicalRange(p, 5)));
			},
		});
		// Run directly over BRUN, then move the payload to prove its claim follows the binary.
		expect(type(m, files, "BRUN EXACT")).toContain("NESTED");
		expect(nested).toEqual([
			[memorySpaces.MAIN, 0, at >> 8, 2, 1],
			[memorySpaces.MAIN, 0, (at - BLOCK_SIZE) >> 8, 2, 2],
		]);
		expect(m.bus.read(marker)).toBe(42);
		m.bus.write(marker, 0);
		expect(type(m, files, "BRUN EXACT,A$7000")).toContain("NESTED");
		expect(nested).toEqual([
			[memorySpaces.MAIN, 0, 0x70, 2, 1],
			[memorySpaces.MAIN, 0, 0x6e, 2, 2],
		]);
		expect(m.bus.read(marker)).toBe(42);
		expect(m.bus.read(first)).toBe(0);
		expect(m.bus.read(first + 8)).toBe(0);
		expect(m.bus.read(residentSymbols().HIMEMPAGE!)).toBe(INITIAL_HIMEM >> 8);
	});

	it("loads and runs binary files from the shell", () => {
		const files = newFiles();
		const MARK = 0x6100;
		const BIN_AT = 0x6000;
		const OTHER = 0x6200;
		const MARKER = 0x42;
		// LDA #$42 / STA $6100 / RTS
		const code = new Uint8Array([0xa9, MARKER, 0x8d, MARK & 0xff, MARK >> 8, 0x60]);
		files.files.set("CODE", { type: TYPE_BIN, aux: BIN_AT, data: code });
		files.files.set("TEXT", { type: TYPE_TXT, aux: 0, data: new Uint8Array(4) });
		files.files.set("LOW", { type: TYPE_BIN, aux: 0x0100, data: code });
		const m = bootSystem(files);
		const loaded = (at: number) => code.every((b, i) => m.bus.read(at + i) === b);
		expect(type(m, files, "bload -h")).toMatch(/\nBLOAD "PATH"\[,A ADDR\]$/);
		expect(type(m, files, "brun -H")).toMatch(/\nBRUN "PATH"\[,A ADDR\]$/);
		expect(type(m, files, 'bload"code"')).not.toContain("?");
		expect(loaded(BIN_AT)).toBe(true);
		type(m, files, "BLOAD CODE,A$6200");
		expect(loaded(OTHER)).toBe(true);
		type(m, files, `BLOAD CODE,A=${OTHER + 0x100}`);
		expect(loaded(OTHER + 0x100)).toBe(true);
		expect(m.bus.read(MARK)).not.toBe(MARKER);
		type(m, files, 'BRUN "CODE", A = $6a00');
		expect(loaded(0x6a00)).toBe(true);
		expect(m.bus.read(MARK)).toBe(MARKER);
		expect(pc(m)).toBe(GETLN); // back at the prompt
		expect(type(m, files, "BLOAD")).toContain("?SYNTAX ERROR");
		expect(type(m, files, "BLOAD CODE,B$6000")).toContain("?SYNTAX ERROR");
		expect(type(m, files, "BLOAD CODE,A$")).toContain("?SYNTAX ERROR");
		expect(type(m, files, "BLOAD CODE,A$6000 X")).toContain("?SYNTAX ERROR");
		expect(type(m, files, "BLOAD CODE,A$16200")).toContain("?SYNTAX ERROR");
		expect(type(m, files, `BLOAD CODE,A=${0x10000 + OTHER}`)).toContain("?SYNTAX ERROR");
		expect(type(m, files, "BLOAD TEXT")).toContain("?NOT A BINARY FILE");
		expect(type(m, files, "BLOAD LOW")).toContain("LOADS OUTSIDE");
		const lastPage = INITIAL_HIMEM - 0x100;
		type(m, files, `BLOAD CODE,A=${lastPage}`);
		expect(loaded(lastPage)).toBe(true);
		const commandAt = INITIAL_HIMEM - BLOCK_SIZE; // Both command files occupy one ProDOS block.
		type(m, files, `BLOAD CODE,A=${commandAt}`);
		expect(loaded(commandAt)).toBe(true);
		expect(type(m, files, `BLOAD CODE,A$${BASIC_ORG.toString(16)}`)).toContain("LOADS OUTSIDE");
		expect(type(m, files, "BLOAD NOPE")).toContain("FILE NOT FOUND");
		// A launched binary can overwrite BRUN's image and return a nonzero accumulator.
		const overwritesCommand = Uint8Array.of(
			0xa2,
			0x00, // LDX #0
			0xa9,
			0xea, // LDA #$EA
			0x9d,
			commandAt & 0xff,
			commandAt >> 8, // STA commandAt,X
			0xe8, // INX
			0xd0,
			0xfa, // BNE to STA
			0x60, // RTS
		);
		files.files.set("REUSE", { type: TYPE_BIN, aux: BIN_AT, data: overwritesCommand });
		expect(type(m, files, "BRUN REUSE")).toMatch(/>BRUN REUSE$/);
		expect(m.bus.read(commandAt)).toBe(0xea);
		files.files.delete("/VOL/BIN/BLOAD");
		files.files.delete("/VOL/BIN/BRUN");
		expect(type(m, files, "BLOAD CODE")).toContain("FILE NOT FOUND");
		expect(type(m, files, "BRUN CODE")).toContain("FILE NOT FOUND");
	});

	it("keeps the BASIC command's memory from BLOAD only while it is active", () => {
		const files = newFiles();
		const code = new Uint8Array([0xa9, 0x42, 0x60]); // LDA #$42 / RTS
		files.files.set("CODE", { type: TYPE_BIN, aux: BASIC_ORG, data: code });
		const m = bootSystem(files);
		const limit = () => m.bus.read(residentSymbols().HIMEMPAGE!);
		expect(limit()).toBe(INITIAL_HIMEM >> 8);
		type(m, files, "BLOAD CODE");
		expect(code.every((b, i) => m.bus.read(BASIC_ORG + i) === b)).toBe(true);
		type(m, files, "BASIC");
		expect(limit()).toBe(BASIC_HEAP_TOP >> 8);
		type(m, files, "EXIT");
		expect(limit()).toBe(INITIAL_HIMEM >> 8);
	});

	it("reinitializes BASIC after a shell binary load overwrites its workspace", () => {
		const files = newFiles();
		installProgram(files, "DEMO", "10 PRINT N%: N%=42: STOP");
		const m = startBasic(files);
		const workspace = BASIC_HEAP_TOP;
		expect(workspace + BASIC_WORKSPACE_SIZE).toBeLessThanOrEqual(BASIC_ESTK);
		expect(workspace).toBeLessThan(BASIC_ESTK);
		expect(type(m, files, "RUN DEMO")).toContain("BREAK IN 10");
		type(m, files, "EXIT");

		files.files.set("CODE", {
			type: TYPE_BIN,
			aux: workspace - 1,
			data: new Uint8Array(BASIC_ESTK - workspace + 1).fill(0xff),
		});
		type(m, files, "BLOAD CODE");
		expect(m.bus.read(workspace)).toBe(0xff);
		type(m, files, "BASIC");
		expect(type(m, files, "RUN DEMO")).toMatch(/\n0\nBREAK IN 10$/);
	});

	it('takes a command from a program: PRINT CHR$(4);"BLOAD ..."', () => {
		const files = newFiles();
		const MARK = 0x6100;
		const BIN_AT = 0x6000;
		const MARKER = 0x42;
		const code = new Uint8Array([0xa9, MARKER, 0x8d, MARK & 0xff, MARK >> 8, 0x60]); // LDA #$42 / STA $6100 / RTS
		files.files.set("CODE", { type: TYPE_BIN, aux: BIN_AT, data: code });
		files.files.set("/VOL", {
			type: TYPE_DIR,
			storage: STORAGE_VOLUME,
			aux: 0,
			data: directory(["HELLO", "CODE"]),
		});
		const source = [
			'10 PRINT "A";',
			'20 PRINT CHR$(4);"bload code"',
			'30 C$ = CHR$(4) + "CATALOG": PRINT "B";C$;',
			'35 PRINT ""',
			'36 X = FRE(C$): PRINT "[";VAL("42");",";MID$(C$,2);"]"',
			'40 PRINT CHR$(4);"BRUN CODE"',
			'50 PRINT CHR$(4);"LOAD CODE"',
			'60 PRINT CHR$(4);"MISSING"',
			'70 PRINT "Z"',
		].join("\n");
		const std = tokenizeApplesoft(source);
		files.files.set("PROG", {
			type: TYPE_BIN,
			aux: PROGRAM,
			data: compileApplesoft(std.bytes, std.address, PROGRAM).bytes,
		});
		const m = startBasic(files);
		const out = type(m, files, "RUN PROG");
		expect(out).toContain("AB");
		expect(out).not.toContain("HELLO"); // CATALOG is a disk command: a program cannot give it
		expect(out).toContain("[42,CATALOG]"); // collection and VAL reuse the directory buffer, with C$ still live
		expect(out).toContain("NOT FROM A PROGRAM");
		expect(out).toContain("?FILE NOT FOUND"); // An unknown command falls through to disk.
		expect(out).toContain("Z"); // and the program went on
		expect(out).not.toContain("\u0004");
		for (let i = 0; i < code.length; i++) expect(m.bus.read(BIN_AT + i)).toBe(code[i]);
		expect(m.bus.read(MARK)).toBe(MARKER);
		expect(pc(m)).toBe(GETLN);
		expect(m.bus.read(CSW + 1)).not.toBe(BASIC_ORG >> 8); // the hook is off at the prompt
	});

	it('chains: PRINT CHR$(4);"RUN NEXT" leaves the program for the other, which runs flat', () => {
		const files = newFiles();
		const put = (name: string, lines: string[]) => {
			const std = tokenizeApplesoft(lines.join("\n"));
			files.files.set(name, {
				type: TYPE_BIN,
				aux: PROGRAM,
				data: compileApplesoft(std.bytes, std.address, PROGRAM).bytes,
			});
		};
		put("PROG", [
			'10 PRINT "ONE"',
			"20 FOR I = 1 TO 2: GOSUB 100: NEXT",
			'30 PRINT CHR$(4);"RUN NEXT"',
			'40 PRINT "NEVER"',
			'100 PRINT "SUB";: RETURN',
		]);
		put("NEXT", ['10 PRINT "TWO"', '20 PRINT CHR$(4);"RUN NOPE"', '30 PRINT "STILL"']);
		const m = startBasic(files);
		const out = type(m, files, "RUN PROG");
		expect(out).toContain("ONE");
		expect(out).toContain("TWO");
		expect(out).not.toContain("NEVER");
		expect(out).toContain("FILE NOT FOUND"); // a RUN that fails: the program goes on
		expect(out).toContain("STILL");
		expect(pc(m)).toBe(GETLN);
		expect(m.bus.read(CSW + 1)).not.toBe(BASIC_ORG >> 8);
	});

	it('gives the prefix to the INPUT after PRINT CHR$(4);"PREFIX", as BASIC.SYSTEM does', () => {
		const files = newFiles();
		const source = ["10 D$ = CHR$(4)", '20 PRINT D$"PREFIX": INPUT P$', '30 PRINT "[" P$ "]"'].join("\n");
		const std = tokenizeApplesoft(source);
		files.files.set("PROG", {
			type: TYPE_BIN,
			aux: PROGRAM,
			data: compileApplesoft(std.bytes, std.address, PROGRAM).bytes,
		});
		const m = startBasic(files);
		const out = type(m, files, "RUN PROG");
		expect(out).toContain("[/VOL/]");
		expect(out).not.toContain("?");
		expect(pc(m)).toBe(GETLN);
	});

	it("lists a directory, shows and sets the prefix, prints help, and clears the screen", () => {
		const files = newFiles();
		files.fileInfoPaths = [];
		files.files.set("/VOL", {
			type: TYPE_DIR,
			storage: STORAGE_VOLUME,
			aux: 0,
			data: directory(["HELLO", "SUB/", "WORLD"]),
		});
		files.files.set("/VOL/BIN/CATALOG", { type: TYPE_BIN, aux: RELOCATABLE, data: shellCatalog });
		const m = bootSystem(files);
		const listing = type(m, files, "catalog");
		expect(listing).toContain("HELLO\nSUB/\nWORLD");
		expect(listing).not.toContain("VOL\n");
		expect(type(m, files, "CATALOG /VOL")).toContain("HELLO\nSUB/\nWORLD");
		expect(files.fileInfoPaths).not.toContain("/VOL");
		const himem = residentSymbols().HIMEMPAGE!;
		m.bus.write(himem, BASIC_HEAP_TOP >> 8);
		files.files.set("/VOL/SUB", {
			type: TYPE_DIR,
			storage: STORAGE_SUBDIRECTORY,
			aux: 0,
			data: directory(["NESTED"]),
		});
		expect(type(m, files, 'CATALOG "/VOL/SUB"')).toContain("NESTED");
		expect(files.fileInfoPaths).toContain("/VOL/SUB");
		files.files.set("/VOL/Mixed", {
			type: TYPE_DIR,
			storage: STORAGE_SUBDIRECTORY,
			aux: 0,
			data: directory(["MIXED"]),
		});
		expect(type(m, files, 'CATALOG -l   "/VOL/Mixed   " ignored')).toContain("MIXED");
		expect(files.fileInfoPaths).toContain("/VOL/Mixed");
		expect(m.bus.read(himem)).toBe(BASIC_HEAP_TOP >> 8);
		m.bus.write(himem, INITIAL_HIMEM >> 8);
		expect(type(m, files, "PREFIX")).toContain("/VOL/");
		expect(type(m, files, "PREFIX /OTHER")).not.toContain("ERROR");
		expect(type(m, files, "PREFIX")).toContain("/OTHER/");
		expect(type(m, files, "CATALOG /NOWHERE")).toContain("COMMAND EXIT $46");
		expect(type(m, files, "HELP")).toContain(
			[
				">HELP",
				"CD [PATH]",
				"PREFIX [PATH]",
				"PR# SLOT",
				"IN# SLOT",
				"CLS",
				"HOME",
				"HELP",
				"ALIAS [NAME[=COMMAND] | -D NAME]",
				"QUIT",
			].join("\n"),
		);
		expect(type(m, files, "CLS")).toBe("");
		expect(type(m, files, "HELP")).toContain("CD [PATH]");
		expect(type(m, files, "home")).toBe("");
	});

	it("reports non-directories and incomplete CATALOG listings", () => {
		const files = newFiles();
		files.files.set("/VOL/BIN/CATALOG", { type: TYPE_BIN, aux: RELOCATABLE, data: shellCatalog });
		const first = directory(["FIRST", "SECOND"]);
		const m = bootSystem(files);
		let closes = 0;
		const dir = (data: Uint8Array): File => ({
			type: TYPE_DIR,
			storage: STORAGE_VOLUME,
			aux: 0,
			data,
			close: () => {
				closes++;
				return 0;
			},
		});
		files.files.set("/VOL/FILE", { type: TYPE_DIR, aux: 0, data: first });
		expect(type(m, files, "CATALOG /VOL/FILE")).toMatch(/\nNOT A DIRECTORY\n\?COMMAND EXIT \$4B$/);

		files.files.set("/VOL", dir(first.subarray(0, 4 + 2 * ENTRY_SIZE + 3)));
		expect(type(m, files, "CATALOG")).toMatch(/\nFIRST\nDIRECTORY STRUCTURE DAMAGED\n\?COMMAND EXIT \$51$/);

		files.files.set("/VOL", dir(first.subarray(0, 4 + 2 * ENTRY_SIZE)));
		expect(type(m, files, "CATALOG")).toMatch(/\nFIRST\nDIRECTORY STRUCTURE DAMAGED\n\?COMMAND EXIT \$51$/);

		first[2] = 3; // The first block claims a successor.
		files.files.set("/VOL", dir(first));
		expect(type(m, files, "CATALOG")).toMatch(/\nSECOND\nDIRECTORY STRUCTURE DAMAGED\n\?COMMAND EXIT \$51$/);

		const twoBlocks = new Uint8Array(2 * BLOCK);
		twoBlocks.set(first);
		const next = new Uint8Array(BLOCK);
		const name = new TextEncoder().encode("THIRD");
		next[4] = (STORAGE_SEEDLING << 4) | name.length;
		next.set(name, 5);
		twoBlocks.set(next, BLOCK);
		files.files.set("/VOL", dir(twoBlocks));
		expect(type(m, files, "CATALOG")).toMatch(/\nFIRST\nSECOND\nTHIRD$/);
		expect(closes).toBe(4);
	});

	it("reports CATALOG read and close errors and preserves the first failure", () => {
		const files = newFiles();
		files.files.set("/VOL/BIN/CATALOG", { type: TYPE_BIN, aux: RELOCATABLE, data: shellCatalog });
		const m = bootSystem(files);
		let closes = 0;
		const dir: File = {
			type: TYPE_DIR,
			storage: STORAGE_VOLUME,
			aux: 0,
			data: directory(["FIRST", "SECOND"]),
			close: () => {
				closes++;
				return BAD_REFNUM;
			},
		};
		files.files.set("/VOL", dir);
		expect(type(m, files, "CATALOG")).toMatch(/\nFIRST\nSECOND\n\?COMMAND EXIT \$43$/);

		dir.readErrorAt = 4 + 2 * ENTRY_SIZE;
		expect(type(m, files, "CATALOG")).toMatch(/\nFIRST\n\?COMMAND EXIT \$27$/);

		dir.readErrorAt = BLOCK; // A failure when trying to read the next block is also reported.
		expect(type(m, files, "CATALOG")).toMatch(/\nFIRST\nSECOND\n\?COMMAND EXIT \$27$/);
		expect(closes).toBe(3);
	});

	it("shows ProDOS directory entry details with CATALOG -l", () => {
		const files = newFiles();
		const entries = directory(["FIFTEEN.CHARS.X", "FIFTEEN.DIR.ABC/", "OTHER", "EMPTY"]);
		const hello = new DataView(entries.buffer, 4 + ENTRY_SIZE, ENTRY_SIZE);
		hello.setUint8(0x10, TYPE_BIN);
		hello.setUint16(0x15, 0x3456, true);
		hello.setUint8(0x17, 0x02);
		hello.setUint16(0x1f, 0x2000, true);
		hello.setUint16(0x21, (26 << 9) | (12 << 5) | 19, true);
		hello.setUint16(0x23, (14 << 8) | 5, true);
		const sub = new DataView(entries.buffer, 4 + 2 * ENTRY_SIZE, ENTRY_SIZE);
		sub.setUint8(0x10, 0x0f);
		sub.setUint16(0x15, BLOCK_SIZE, true);
		sub.setUint16(0x1f, 0x4321, true);
		sub.setUint16(0x21, (86 << 9) | (3 << 5) | 7, true);
		sub.setUint16(0x23, 59, true);
		const other = new DataView(entries.buffer, 4 + 3 * ENTRY_SIZE, ENTRY_SIZE);
		other.setUint8(0x10, 0x42);
		other.setUint16(0x15, 0xffff, true);
		other.setUint8(0x17, 0xff);
		entries[4 + 4 * ENTRY_SIZE + 0x10] = TYPE_TXT;
		files.files.set("/VOL", { type: TYPE_DIR, storage: STORAGE_VOLUME, aux: 0, data: entries });
		files.files.set("/VOL/BIN/CATALOG", { type: TYPE_BIN, aux: RELOCATABLE, data: shellCatalog });
		const m = bootSystem(files);
		const filename = (name: string) => name.padEnd(17);
		const details = [
			`${filename("name")}typ    bytes modified`,
			`${filename("FIFTEEN.CHARS.X")}bin   144470 261219 14`,
			`${filename("FIFTEEN.DIR.ABC/")}dir ${" ".repeat(9)}860307 00`,
			`${filename("OTHER")}$42 16777215 -`,
			`${filename("EMPTY")}txt        0 -`,
		].join("\n");
		expect(type(m, files, "catalog -l")).toContain(details);
		expect(type(m, files, 'catalog -L   "/VOL"')).toContain(details);
		expect(type(m, files, "catalog -l /NOWHERE")).toContain("COMMAND EXIT $46");
		expect(type(m, files, "catalog -list")).toContain("COMMAND EXIT $46");
		expect(type(m, files, "catalog")).toContain(">catalog\nFIFTEEN.CHARS.X\nFIFTEEN.DIR.ABC/");
		type(m, files, "PR# 3");
		expect(type(m, files, "catalog -l")).toContain(
			[
				`${filename("name")}typ aux     bytes modified`,
				`${filename("FIFTEEN.CHARS.X")}bin 2000   144470 2026-12-19 14:05`,
				`${filename("FIFTEEN.DIR.ABC/")}dir ${" ".repeat(14)}1986-03-07 00:59`,
				`${filename("OTHER")}$42 0000 16777215 -`,
				`${filename("EMPTY")}txt 0000        0 -`,
			].join("\n"),
		);
	});

	it("keeps interactive disk commands out of the BASIC prompt", () => {
		const files = newFiles();
		const m = startBasic(files);
		for (const command of ["BLOAD CODE", "BRUN CODE", "CD /OTHER", "PREFIX /OTHER"]) {
			expect(type(m, files, command)).toMatch(/\n\?SYNTAX ERROR$/);
		}
		expect(files.prefix).toBe("/VOL/");
		expect(files.quit).toBe(false);
	});

	it("leaves BASIC for the shell on QUIT, without quitting ProDOS", () => {
		const files = newFiles();
		const m = startBasic(files);
		type(m, files, "QUIT");
		expect(files.quit).toBe(false);
		expect(type(m, files, "help")).toMatch(/\nCD \[PATH\]/);
	});

	it("loads, lists, and runs a BASIC program", () => {
		const files = newFiles();
		files.files.set("JUNK", { type: TYPE_BIN, aux: PROGRAM, data: new Uint8Array(40) });
		const source = [
			"10 REM TEXT",
			"20 DIM A%(5),N$(2)",
			"25 LET CO=2.5E3+7",
			"30 FOR I=1 TO 3: NEXT",
			'35 N$(1)="HI;:": PRINT N$(1)',
			"40 IF I>3 THEN 60",
			"50 ON I GOTO 20,30,60: GOSUB 70",
			'60 DATA 1,"X",A',
			"65 DEF FN SQ(X)=X*X",
			"70 PRINT FN SQ(I): RETURN",
			"80 DEFINT J-L",
		].join("\n");
		const std = tokenizeApplesoft(source);
		files.files.set("FAST", {
			type: TYPE_BIN,
			aux: PROGRAM,
			data: compileApplesoft(std.bytes, std.address, PROGRAM).bytes,
		});
		const hello = tokenizeApplesoft('10 PRINT "HELLO"');
		const end = tokenizeApplesoft("10 END");
		const legacy = compileApplesoft(end.bytes, end.address, PROGRAM).bytes;
		legacy[1] = 6; // A keyword-only program has the same body in version 6.
		files.files.set("LEGACY", { type: TYPE_BIN, aux: PROGRAM, data: legacy });
		files.files.set("HELLO", {
			type: TYPE_BIN,
			aux: PROGRAM,
			data: compileApplesoft(hello.bytes, hello.address, PROGRAM).bytes,
		});
		const m = startBasic(files);
		const last = (command: string) => {
			const out = type(m, files, command);
			return out.slice(out.lastIndexOf(`]${command}`)); // (the screen holds the earlier commands too)
		};
		expect(last("LIST")).toContain("?NO PROGRAM");
		expect(last("LOAD JUNK")).toContain("?NOT AN APPLESOFT2 PROGRAM");
		expect(last("LOAD LEGACY")).toContain("?NOT AN APPLESOFT2 PROGRAM");
		expect(last("LIST")).toContain("?NO PROGRAM"); // (the failed LOAD left nothing)
		expect(last("LOAD NOPE")).toContain("?FILE NOT FOUND");
		expect(last("LOAD FAST")).not.toContain("?");
		const all = type(m, files, "LIST");
		for (const line of [
			" 10  REM  TEXT\n",
			" 20  DIM A%(5),N$(2)\n",
			" 25  LET CO= 2500 + 7\n",
			" 30  FOR I= 1 TO 3: NEXT\n",
			' 35 N$(1)= "HI;:": PRINT N$(1)\n',
			" 40  IF I > 3 THEN 60\n",
			" 50  ON I GOTO 20,30,60: GOSUB 70\n",
			' 60  DATA  1,"X",A\n',
			" 65  DEF  FN SQ(X)= X * X\n",
			" 70  PRINT  FN SQ(I): RETURN",
			" 80  DEFINT J - L",
		])
			expect(all).toContain(line);
		const range = last("LIST 25 - 40");
		expect(range).toContain(" 25  LET");
		expect(range).toContain(" 40  IF");
		expect(range).not.toContain(" 20  DIM");
		expect(range).not.toContain(" 50  ON");
		expect(last("LIST 60")).not.toContain(" 50  ON");
		expect(last("LIST -20")).not.toContain(" 25  LET");
		expect(type(m, files, "LIST 65,")).toContain(" 70  PRINT");
		expect(type(m, files, "LIST 5 X")).toContain("?SYNTAX ERROR");
		expect(last("LIST 65536")).toContain("?SYNTAX ERROR");
		expect(last("LIST 10-65536")).toContain("?SYNTAX ERROR");
		expect(last("LIST 10-65535")).toContain(" 80  DEFINT");
		const listing = range.slice(range.indexOf("\n"));
		for (const command of ["LIST $19 - 40", "LIST 25 - $28"]) {
			expect(last(command).slice(command.length + 1)).toBe(listing);
		}
		expect(last("LIST $a-$fFfF")).toContain(" 80  DEFINT");
		expect(last("LIST 10-$10000")).toContain("?SYNTAX ERROR");
		expect(last("LIST 10-$")).toContain("?SYNTAX ERROR");
		expect(type(m, files, 'RUN "HELLO"')).toContain("HELLO"); // (the program just loaded replaces it)
		expect(type(m, files, "LIST")).toContain(' 10  PRINT "HELLO"');
		expect(last("LOAD FAST")).not.toContain("ERROR");
		expect(last("RUN")).toContain("HI;:"); // the loaded one runs (the string N$(1) it prints)
		expect(last("RUN")).not.toContain("NO PROGRAM");
	});

	it.each([`PRINT CHR$(4);"PR#${SLOT}"`, `PR#${SLOT}`])(
		"keeps the BASIC hook and pending INPUT across %s and restores CSW on return",
		(redirect) => {
			const files = newFiles();
			const { entry, shellSelectors } = dispatcherSymbols();
			// Leave room above the command for the string allocated by INPUT.
			const commandAddress = BASIC_HEAP_TOP - BLOCK_SIZE;
			const line = 0x6200;
			files.files.set("/VOL/BIN/NESTED", {
				type: TYPE_BIN,
				aux: commandAddress,
				data: assembleListing(
					commandAddress,
					[
						`LDA #${line & 0xff}`,
						`LDX #${line >> 8}`,
						`JSR ${entry}`,
						`.DB ${shellSelectors.EXECUTE}`,
						"LDA #0",
						"RTS",
					].join("\n"),
				),
			});
			installProgram(
				files,
				"PROG",
				[
					'10 PRINT "BEFORE": PRINT CHR$(4);"PREFIX"',
					`20 ${redirect}`,
					'30 INPUT P$: PRINT "[";P$;"]"',
					"40 ONERR GOTO 70",
					'50 SHELL "NESTED"',
					'60 PRINT "NOT HERE": END',
					'70 PRINT "CAUGHT";PEEK(222)',
				].join("\n"),
			);
			const m = startBasic(files);
			m.bus.load(
				line,
				Uint8Array.from("MISSING\r", (char) => char.charCodeAt(0)),
			);
			const screen = word(m, CSW);
			const output = type(m, files, "RUN PROG");
			expect(output).toContain("[/VOL/]");
			expect(output.split("\n").filter((line) => line === "?FILE NOT FOUND")).toHaveLength(1);
			expect(output).toContain("CAUGHT253");
			expect(output).not.toContain("NOT HERE");
			const slotSink = word(m, CSW);
			expect(slotSink >> 8).toBe(SLOT_PAGE_BASE + SLOT);
			type(m, files, "EXIT");
			expect(word(m, CSW)).toBe(slotSink);
			type(m, files, "PR#0");
			expect(word(m, CSW)).toBe(screen);
		},
	);

	it("redirects shell output with PR#", () => {
		const files = newFiles();
		const m = bootSystem(files);
		expect(type(m, files, "PR# 9")).toContain("?SYNTAX ERROR");
		expect(type(m, files, "PR# $0 X")).toContain("?SYNTAX ERROR");
		expect(type(m, files, "PR#")).toContain("?SYNTAX ERROR");
		type(m, files, `PR#${SLOT}`);
		expect(m.bus.read(CSW + 1)).toBe(SLOT_PAGE_BASE + SLOT);
		type(m, files, "PR#$0");
		expect(m.bus.read(CSW + 1)).not.toBe(SLOT_PAGE_BASE + SLOT);
		type(m, files, `PR# $${SLOT}`);
		expect(m.bus.read(CSW + 1)).toBe(SLOT_PAGE_BASE + SLOT);
		type(m, files, "PR# 0");
		expect(m.bus.read(CSW + 1)).not.toBe(SLOT_PAGE_BASE + SLOT);
	});

	it("redirects input with IN# from the shell and a compiled BASIC program", () => {
		const files = newFiles();
		installProgram(files, "PROG", `10 IN#${SLOT}\n20 PRINT "REDIRECTED"`);
		const shell = bootSystem(files);
		const keyboard = word(shell, KSW);
		expect(type(shell, files, "IN# 9")).toContain("?SYNTAX ERROR");
		expect(word(shell, KSW)).toBe(keyboard);
		type(shell, files, "IN#0");
		expect(word(shell, KSW)).toBe(keyboard);
		type(shell, files, `IN#$${SLOT}`);
		expect(word(shell, KSW) >> 8).toBe(SLOT_PAGE_BASE + SLOT);

		const basic = startBasic(files);
		expect(type(basic, files, "RUN PROG")).toContain("REDIRECTED");
		expect(word(basic, KSW) >> 8).toBe(SLOT_PAGE_BASE + SLOT);
	});
});
