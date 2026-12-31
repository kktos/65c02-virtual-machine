// Shared by the Applesoft2 runtime's tests: the runtime built with tsasm, a headless //e booted to the BASIC prompt.
import { vi } from "vitest";
import { parseHexData } from "@/lib/array.utils";
import { isHypercallByte, type Hypercall } from "@/lib/hypercalls.lib";
import { assembleListing } from "@/lib/mini-assembler/listing";
import { initCPU, setHypercalls, setRunning, stepInstruction } from "@/virtualmachine/cpu/cpu.65c02";
import {
	MEMORY_OFFSET,
	REG_PC_OFFSET,
	REG_STATUS_OFFSET,
	STACK_METADATA_OFFSET,
} from "@/virtualmachine/cpu/shared-memory";
import { loadDevices } from "@/virtualmachine/cpu/loaders/device.loader";
import { AppleBus } from "@/machines/apple2/apple.bus";
import { tokenizeApplesoft } from "applesoft2/tokenizer";
import { apple2e } from "@/machines/apple2/apple.machine";

// Node's modules, whose types the app's tsconfig leaves out (as in the benches)
declare const process: {
	getBuiltinModule(id: "node:fs"): {
		readFileSync(path: string | URL): Uint8Array;
		cpSync(
			source: URL,
			destination: string,
			options: { recursive: true; filter: (source: string) => boolean },
		): void;
		mkdtempSync(prefix: string): string;
		rmSync(path: string, options: { recursive: true }): void;
	};
	getBuiltinModule(id: "node:child_process"): {
		execFileSync(file: string, args: string[], options: { cwd?: string; stdio: "ignore" | "pipe" }): unknown;
	};
	getBuiltinModule(id: "node:os"): { tmpdir(): string };
	getBuiltinModule(id: "node:path"): { basename(path: string): string; join(...paths: string[]): string };
};
export const { readFileSync, cpSync, mkdtempSync, rmSync } = process.getBuiltinModule("node:fs");
export const { execFileSync } = process.getBuiltinModule("node:child_process");
const { tmpdir } = process.getBuiltinModule("node:os");
const { basename, join } = process.getBuiltinModule("node:path");
export const project = new URL("../", import.meta.url);
export const examples = new URL("../../vm6502/examples/", import.meta.url);
export const MENU_FX = 0x2400;

export const assembleMenuFx = () => {
	const hex = [..."0123456789ABCDEF"].map((c) => c.charCodeAt(0)).join(",");
	const listing = new TextDecoder()
		.decode(readFileSync(new URL("demo-menu.asm", examples)))
		.replace(/\.STR "0123456789ABCDEF"/, `.DB ${hex}`) // the listing assembler has no strings
		.split("\n")
		.filter((line) => !/^asm /i.test(line) && line.trim() !== ".")
		.join("\n");
	return assembleListing(MENU_FX, listing);
};

export const RUNTIME = 0xd000; // in the aux language card, bank 1 (START)
const RUNTIME_ORG = RUNTIME;
const TXTTAB = 0x67; // the standard program's start: the runtime's own zero page (aux) has to be told
const CHRGET = 0xb1; // the ROM's CHRGET copy and RNDSEED ($B1-$CD), set by the ROM's cold start in the main zero page
const RNDSEED_END = 0xcd;
export const STUB_BASE = 0xbc00; // the stub's first page: its helpers
export const STUB = STUB_BASE + 0x100; // main RAM: JMP to the dispatcher
export const STUB_RUN = STUB + 3; // JMP to LCEnter
export const STUB_LC_VECTOR = STUB + 5 * 3; // word after the five JMP entries
export const PROGRAM = 0x6800; // between the test driver and the graphics shape table
export const DRIVER = 0x6000;
export const SPIN = DRIVER + 7; // where the driver waits once the runtime has returned
export const KEYIN_LOOP = 0xc28b;

export const hasTsasm = (() => {
	try {
		execFileSync("tsasm", ["--help"], { stdio: "ignore" });
		return true;
	} catch {
		return false;
	}
})();

export type Machine = { bus: AppleBus; regs: DataView; hypercalls: Hypercall[] };
export const pc = (m: Machine) => m.regs.getUint16(REG_PC_OFFSET, true);

const keyboardDevices = (await loadDevices(apple2e.devices)).filter((d) => d.config.id === "keyboard");

/** A headless //e; `keyboard` installs the keyboard (INPUT and GET read it): `typeKeys` then types. */
export const boot = (keyboard = false): Machine => {
	const hypercalls: Hypercall[] = [];
	vi.stubGlobal("self", {
		postMessage: (message: { type: string; call: Hypercall }) => {
			if (message.type === "hypercall") hypercalls.push(message.call);
		},
	});
	vi.stubGlobal("performance", { now: () => 0 });
	const size = apple2e.memory.size;
	const buffer = new SharedArrayBuffer(MEMORY_OFFSET + size);
	const regs = new DataView(buffer, 0, MEMORY_OFFSET);
	const mem = new Uint8Array(buffer, MEMORY_OFFSET, size);
	const bus = new AppleBus(mem);
	bus.setRegistersView(regs);
	if (keyboard) bus.installDevices(keyboardDevices);
	for (const c of apple2e.memory.chunks ?? [])
		bus.load(c.addr, typeof c.data === "string" ? parseHexData(c.data) : (c.data as Uint8Array), c.bank, c.tag);
	initCPU(bus, regs, null, mem, new Uint8Array(buffer, STACK_METADATA_OFFSET, 256));
	setHypercalls(!!apple2e.hypercalls);
	setRunning(false);
	return { bus, regs, hypercalls };
};

/** Types keys for the program (\n is Return): once the BASIC prompt is up, or the prompt would take them. */
export const typeKeys = (m: Machine, keys: string) => m.bus.keyboard?.typeText(keys);

export const runUntil = (m: Machine, until: () => boolean, maxSteps = 5_000_000) => {
	for (let i = 0; i < maxSteps; i++) {
		if (until()) return;
		const address = pc(m);
		if (
			m.bus.readAsCpu(address) === 0x00 &&
			!(apple2e.hypercalls && isHypercallByte(m.bus.readAsCpu((address + 1) & 0xffff)))
		) {
			throw new Error(`BRK at $${address.toString(16)}`);
		}
		stepInstruction();
	}
	throw new Error(`not reached (PC=$${pc(m).toString(16)})`);
};

let stubBytes: Uint8Array;
export let residentBytes: Uint8Array;
export let listerBytes: Uint8Array;
let runtimeApiBytes: Uint8Array;
let symbols: Record<string, Record<string, number>>;
let basicSymbols: Record<string, Record<string, number>>; // the BASIC command's assembly: it holds the runtime and the lister
export const LISTER = 0xd000; // aux language card bank 2
export let BASIC_ORG: number; // default placement of BIN/BASIC in the ProDOS fixture
export let BASIC_HEAP_TOP: number;
export const PRODOS_BLOCK_SIZE = 0x200;
export const saplingBlocks = (size: number) => 1 + Math.ceil(size / PRODOS_BLOCK_SIZE);
export const SHELL_ORG = 0xa400;
export const RESIDENT_ORG = 0xac00;
export let BASIC_ESTK: number;
export let BASIC_WORKSPACE_SIZE: number;
const SYSTEM_ORG = 0x2000; // where ProDOS loads the system file: an image's address in the file, less this, is its offset
const PAGE = 0x100;
export const INITIAL_HIMEM = SHELL_ORG - PAGE;

/** Symbols by namespace. Labels in the BASIC command are offsets within its code segment. */
const symbolSections = (text: string): Record<string, Record<string, number>> => {
	const sections: Record<string, Record<string, number>> = {};
	let section: Record<string, number> = {};
	/* a long entry is folded onto three lines ("NAME: >-", then its value and its location): join them back */
	for (const line of text.replace(/: >-\n\s+(.*)\n\s+(.*)/g, ": $1 $2").split("\n")) {
		const header = /^(\w+):$/.exec(line);
		if (header) {
			section = sections[header[1]!] = {};
			continue;
		}
		const symbol = /^\s+(\w+): (?:label|const) (?:number = \$|reloc = BASIC\+\$)([0-9A-F]+)/.exec(line);
		if (symbol) section[symbol[1]!] = Number.parseInt(symbol[2]!, 16);
	}
	return sections;
};

/** The image the relocator's table `table` points at (SYSTEM's `t_*`, upper-cased in the symbol file, set by the linker script): `pages` pages of the file. */
const image = (file: Uint8Array, table: string, pages: number): Uint8Array => {
	const at = symbols.SYSTEM![table.toUpperCase()]! - SYSTEM_ORG;
	const start = (file[at]! | (file[at + 1]! << 8)) - SYSTEM_ORG;
	return file.slice(start, start + pages * PAGE);
};
const pagesOf = (from: number, end: number) => Math.ceil((end - from) / PAGE);

/**
 * Builds ASOFT2.SYSTEM and the disk commands, then extracts the relocated images.
 * Returns the runtime image in whole pages.
 */
export let systemFile: Uint8Array;
export let shellBasic: Uint8Array;
export let basicLc: Uint8Array; // BASIC.LC: the lister, runtime, and runtime API pages
export let listerSize: number; // unpadded length used by the memory map
export let runtimeSize: number;
export let shellEcho: Uint8Array;
export let shellCatalog: Uint8Array;
export let shellMd: Uint8Array;
export let shellType: Uint8Array;
export let shellCols: Uint8Array;
export let shellMem: Uint8Array;
export let shellMon: Uint8Array;
export let shellAlias: Uint8Array;
export let shellBload: Uint8Array;
export let shellBrun: Uint8Array;
export let shellEdit: Uint8Array;
export let editAux: Uint8Array;
export let editSymbols: Record<string, Record<string, number>>;
export const buildRuntime = (): Uint8Array => {
	// Each suite builds from its own project directory so parallel runs have independent output files.
	const scratch = mkdtempSync(join(tmpdir(), "applesoft2-"));
	try {
		cpSync(project, scratch, {
			recursive: true,
			filter: (source) => !["build", "node_modules"].includes(basename(source)),
		});
		execFileSync("node", ["tools/build.mjs"], { cwd: scratch, stdio: "pipe" });
		systemFile = new Uint8Array(readFileSync(join(scratch, "build", "ASOFT2.SYSTEM")));
		shellBasic = new Uint8Array(readFileSync(join(scratch, "build", "BASIC#f00000")));
		basicLc = new Uint8Array(readFileSync(join(scratch, "build", "BASIC.LC#06d000")));
		shellEcho = new Uint8Array(readFileSync(join(scratch, "build", "ECHO#f00000")));
		shellCatalog = new Uint8Array(readFileSync(join(scratch, "build", "CATALOG#f00000")));
		shellMd = new Uint8Array(readFileSync(join(scratch, "build", "MD#f00000")));
		shellType = new Uint8Array(readFileSync(join(scratch, "build", "TYPE#f00000")));
		shellCols = new Uint8Array(readFileSync(join(scratch, "build", "COLS#f00000")));
		shellMem = new Uint8Array(readFileSync(join(scratch, "build", "MEM#f00000")));
		shellMon = new Uint8Array(readFileSync(join(scratch, "build", "MON#f00000")));
		shellAlias = new Uint8Array(readFileSync(join(scratch, "build", "ALIAS#f00000")));
		shellBload = new Uint8Array(readFileSync(join(scratch, "build", "BLOAD#f00000")));
		shellBrun = new Uint8Array(readFileSync(join(scratch, "build", "BRUN#f00000")));
		shellEdit = new Uint8Array(readFileSync(join(scratch, "build", "EDIT#f00000")));
		editAux = new Uint8Array(readFileSync(join(scratch, "build", "EDIT.AUX#060800")));
		editSymbols = symbolSections(new TextDecoder().decode(readFileSync(join(scratch, "build", "edit.sym"))));
		symbols = symbolSections(new TextDecoder().decode(readFileSync(join(scratch, "build", "asoft2.sym"))));
		basicSymbols = symbolSections(new TextDecoder().decode(readFileSync(join(scratch, "build", "basic.sym"))));
	} finally {
		rmSync(scratch, { recursive: true });
	}
	const { RUNTIME, LISTER: lister } = basicSymbols;
	BASIC_ORG = INITIAL_HIMEM - saplingBlocks(shellBasic.length) * PRODOS_BLOCK_SIZE;
	BASIC_HEAP_TOP = BASIC_ORG - basicSymbols.global!.WORKSPACE_PAGES! * PAGE;
	BASIC_ESTK = BASIC_HEAP_TOP + PAGE;
	BASIC_WORKSPACE_SIZE = basicSymbols.global!.WORKSPACE_SIZE!;
	const listerEnd = lister!.LISTEREND!;
	const runtimeEnd = RUNTIME!.RUNTIMEEND!;
	listerSize = listerEnd - LISTER;
	runtimeSize = runtimeEnd - RUNTIME_ORG;
	const listerPages = pagesOf(LISTER, listerEnd);
	stubBytes = image(systemFile, "t_stub", symbols.SYSTEM!.STUBPAGES!);
	residentBytes = image(systemFile, "t_resident", pagesOf(SHELL_ORG, symbols.RESIDENT!.RESIDENTEND!));
	listerBytes = basicLc.slice(0, listerPages * PAGE);
	const runtimeEndInFile = (listerPages + pagesOf(RUNTIME_ORG, runtimeEnd)) * PAGE;
	runtimeApiBytes = basicLc.slice(runtimeEndInFile);
	return basicLc.slice(listerPages * PAGE, runtimeEndInFile);
};

/** Apply the CLI workspace offsets and return the start of the LC fixups. */
const bindCliWorkspace = (command: DataView, at: number, workspace: number) => {
	for (let offset = command.getUint16(at, true); offset !== 0; offset = command.getUint16(at, true)) {
		command.setUint8(offset, workspace >> 8);
		at += 2;
	}
	return at + 2;
};

/** Bind the language-card image for tests that install the runtime directly. */
export const bindRuntime = (runtime: Uint8Array, workspace = BASIC_HEAP_TOP): Uint8Array => {
	const bound = runtime.slice();
	const command = new DataView(shellBasic.slice().buffer);
	let at = command.getUint16(2, true);
	while (command.getUint8(at++) !== 0) {
		// Skip the shell's fixups for the main RAM command.
	}
	at = bindCliWorkspace(command, at, workspace);
	for (let address = command.getUint16(at, true); address !== 0; address = command.getUint16(at, true)) {
		bound[address - RUNTIME_ORG]! += workspace >> 8;
		at += 2;
	}
	bound[basicSymbols.RUNTIME!.WORKPAGE! - RUNTIME_ORG] = workspace >> 8;
	return bound;
};

/** The direct-runtime fixture loads BASIC's handlers and sets their dispatcher targets. */
const installBasicServices = (m: Machine) => {
	const command = shellBasic.slice();
	const table = command[2]! | (command[3]! << 8);
	let offset = 0;
	let at = table;
	for (; command[at] !== 0; at++) {
		offset += command[at]!;
		command[offset]! += BASIC_ORG >> 8;
	}
	bindCliWorkspace(new DataView(command.buffer), at + 1, BASIC_HEAP_TOP);
	command.subarray(0, table).forEach((byte, i) => m.bus.write(BASIC_ORG + i, byte));

	const { WORKSPACE_PAGE, BASIC_SERVICES, BASIC_SERVICES_END } = basicSymbols.BASIC!;
	const code = BASIC_ORG + basicSymbols.global!.RELOC_HEADER!;
	m.bus.write(code + WORKSPACE_PAGE!, BASIC_HEAP_TOP >> 8);
	const descriptorSize = 4; // The id, the target and the mapping flags.
	const entrySize = 4; // The global table's row also stores the owner.
	const tableAt = code + BASIC_SERVICES! - BASIC_ORG;
	const tableEnd = code + BASIC_SERVICES_END! - BASIC_ORG;
	const { IDS, DISPATCHTABLE, SHELL_SERVICES } = symbols.STUB!;
	// What REGISTER_SERVICE does: the descriptors go in the first slots after the shell's.
	for (let at = tableAt, slot = SHELL_SERVICES!; at < tableEnd; at += descriptorSize, slot++) {
		m.bus.write(IDS! + slot, command[at]!);
		command
			.subarray(at + 1, at + descriptorSize)
			.forEach((byte, i) => m.bus.write(DISPATCHTABLE! + slot * entrySize + i, byte));
	}
};

const LC_ROM_ON = 0xc082; // read the ROM, the card write-protected
const LC_RAM_ON = 0xc08b; // read the card's RAM (bank 1), writable: read twice
const LC_BANK2_ON = 0xc083;
const LC_RAM_WRITE_ROM_READ = 0xc081; // read the ROM, the card writable: read twice
const MONITOR = 0xf800;
/** The card as the stub leaves it between runs: the ROM mapped. */
export const romOn = (m: Machine) => m.bus.read(LC_ROM_ON);
/** The card mapped (what the stub does on entry), for a test that calls into the runtime itself. */
export const cardOn = (m: Machine) => {
	m.bus.read(LC_RAM_ON);
	m.bus.read(LC_RAM_ON);
};
/**
 * The runtime where ASOFT2.SYSTEM puts it: in the aux language card (bank 1) with the monitor copied under it
 * ($F800-$FFFF), the lister in bank 2, and the stub and resident layer in main RAM. With `aux: false` the runtime goes in
 * the main card (the float tests call the routines with the main zero page).
 */
export const installRuntime = (m: Machine, runtime: Uint8Array, aux = true) => {
	const monitor = Array.from({ length: 0x10000 - MONITOR }, (_, i) => m.bus.read(MONITOR + i)); // (the ROM's)
	m.bus.read(LC_RAM_WRITE_ROM_READ);
	m.bus.read(LC_RAM_WRITE_ROM_READ);
	const rom = Array.from({ length: RNDSEED_END - CHRGET + 1 }, (_, i) => m.bus.read(CHRGET + i));
	m.bus.altZp = aux;
	cardOn(m);
	monitor.forEach((byte, i) => m.bus.write(MONITOR + i, byte));
	bindRuntime(runtime).forEach((byte, i) => m.bus.write(RUNTIME + i, byte));
	const workspacePtr = basicSymbols.global!.WORKPTR!;
	m.bus.write(workspacePtr, 0);
	m.bus.write(workspacePtr + 1, BASIC_HEAP_TOP >> 8);
	// The direct fixture bypasses the relocator's scratch-pointer handoff.
	const scratchPtr = basicSymbols.global!.SBUF!;
	const scratch = symbols.RESIDENT!.DIRBUF!;
	m.bus.write(scratchPtr, scratch & 0xff);
	m.bus.write(scratchPtr + 1, scratch >> 8);
	if (aux) {
		m.bus.write(TXTTAB, 0x01); // (the ROM's TXTTAB, $0801: DOS reads it)
		m.bus.write(TXTTAB + 1, 0x08);
		rom.forEach((byte, i) => m.bus.write(CHRGET + i, byte));
		m.bus.read(LC_BANK2_ON);
		m.bus.read(LC_BANK2_ON);
		listerBytes.forEach((byte, i) => m.bus.write(LISTER + i, byte));
		const apiStart = basicSymbols.global!.RUNTIME_API_ORG!;
		runtimeApiBytes.forEach((byte, i) => m.bus.write(apiStart + i, byte));
	}
	romOn(m);
	m.bus.altZp = false;
	stubBytes.forEach((byte, i) => m.bus.write(STUB_BASE + i, byte));
	m.bus.write(STUB_LC_VECTOR, RUNTIME & 0xff);
	m.bus.write(STUB_LC_VECTOR + 1, RUNTIME >> 8);
	residentBytes.forEach((byte, i) => m.bus.write(SHELL_ORG + i, byte));
	// Direct runtime fixtures bypass the installer. Seed its table from the same boot records.
	const start = symbols.SYSTEM!.FIXED_REGIONS! - SYSTEM_ORG;
	const table = new Uint8Array(PAGE);
	table.set(systemFile.subarray(start, start + symbols.SYSTEM!.FIXED_BYTES!));
	table.forEach((byte, i) => m.bus.write(INITIAL_HIMEM + i, byte));
	m.bus.write(symbols.RESIDENT!.HIMEMPAGE!, BASIC_HEAP_TOP >> 8);
	installBasicServices(m);
};

/** The runtime's labels and global symbols from the assembler's symbol file. */
export const runtimeSymbols = (): Record<string, number> => {
	const { global, RUNTIME } = basicSymbols;
	return { ...global, ...RUNTIME };
};

/** The resident shell's labels. */
export const listerSymbols = (): Record<string, number> => basicSymbols.LISTER!;
export const residentSymbols = (): Record<string, number> => symbols.RESIDENT!;
export const stubSymbols = (): Record<string, number> => symbols.STUB!;

export const dispatcherSymbols = () => ({
	entry: STUB,
	selectors: basicSymbols.SERVICE!,
	shellSelectors: symbols.SHELLSERVICE!,
	kernelSelectors: symbols.KERNELSERVICE!,
	imageOps: symbols.IMAGEOP!,
	loadErrors: symbols.LOADERROR!,
	memoryOps: symbols.MEMORYOP!,
	memoryErrors: symbols.MEMORYERROR!,
	memoryBankStates: symbols.MEMORYBANKSTATE!,
	memorySpaces: symbols.MEMORYSPACE!,
	memoryRegionFlags: symbols.MEMORYREGIONFLAG!,
	basicRuntimeComponent: basicSymbols.global!.BASIC_RUNTIME_COMPONENT!,
	registerService: STUB + 6, // third JMP in StubEntrypoints
	slotCount: symbols.global!.SERVICE_COUNT!,
	mapRom: symbols.global!.MAP_ROM!,
});

export const memorySymbols = (): Record<string, number> => symbols.MEMORY!;
export const firmwareSymbols = (): Record<string, number> => symbols.SYS!;

/** The text screen without its banner, the prompt before the output (and the one after it, if `prompt`). */
export const screenOutput = (m: Machine): string[] => {
	const lines = m.bus
		.getTextScreen()
		.map((line) => line.trimEnd())
		.filter((line) => line.trim() && line.trim() !== "Apple //e");
	if (lines[0]?.startsWith("]")) lines[0] = lines[0].slice(1);
	return lines;
};

/** A memory range `[from, length]` to append (as a hash) to the screens `run` and `runRom` return: graphics. Set by the tests. */
export const probe: { range?: [number, number] } = {};
export const memoryHash = (m: Machine): string => {
	if (!probe.range) return "";
	let hash = 0x811c9dc5;
	for (let i = 0; i < probe.range[1]; i++)
		hash = Math.imul(hash ^ m.bus.readPhysical(probe.range[0] + i), 0x01000193);
	return `\nMEM ${(hash >>> 0).toString(16)}`;
};

/** The program on the ROM's own Applesoft (the oracle): typed as `RUN`, the screen between the command and the prompt. */
export const runRom = (source: string, keys?: string, maxSteps = 20_000_000, setup?: (m: Machine) => void): string => {
	const m = boot(keys !== undefined);
	runUntil(m, () => pc(m) === KEYIN_LOOP);
	if (keys !== undefined) typeKeys(m, keys);
	setup?.(m);
	const std = tokenizeApplesoft(source);
	const end = std.address + std.bytes.length;
	std.bytes.forEach((byte, i) => m.bus.write(std.address + i, byte));
	// TXTTAB is already $0801; VARTAB, ARYTAB, STREND and PRGEND past the program
	for (const lo of [0x69, 0x6b, 0x6d, 0xaf]) {
		m.bus.write(lo, end & 0xff);
		m.bus.write(lo + 1, end >> 8);
	}
	m.regs.setUint16(REG_PC_OFFSET, 0xd566, true); // RUN, as typed with no argument (Z set)
	m.regs.setUint8(REG_STATUS_OFFSET, 0x32);
	for (let i = 0; i < maxSteps; i++) {
		stepInstruction();
		if (i % 1000 === 0 && pc(m) === KEYIN_LOOP) {
			const lines = screenOutput(m);
			if (lines.at(-1) === "]") return lines.slice(0, -1).join("\n") + memoryHash(m);
		}
	}
	throw new Error("the ROM's program did not end");
};
