// examples/soundcard/modplayer.asm: the 6502 MOD player, assembled by the console's ASM, run on a //e with the sound card
// (slot 4). Installed as BRUN does (its installer at $2000: the code to the aux memory), then called through its
// API ($9800). A fake ProDOS MLI at $BF00 (OPEN, GET_EOF, READ, CLOSE, ALLOC / DEALLOC_INTERRUPT) serves it a MOD
// built here; LOAD reads it into the card's RAM, START ticks the song on the VIA's interrupts, through a fake ProDOS
// dispatcher. The card's voices show what it played.
import "fake-indexeddb/auto";
import { beforeAll, describe, expect, it, vi } from "vitest";
import { parseHexData } from "@/lib/array.utils";
import type { LoadedDevice } from "@/types/machine.interface";
import type { CommandContext, MultiLineRequest } from "@/types/command";
import type { VirtualMachine } from "@/virtualmachine/virtualmachine.class";
import { initCPU, setIrqLine, setRunning, stepInstruction, triggerNmi } from "@/virtualmachine/cpu/cpu.65c02";
import {
	MEMORY_OFFSET,
	REG_A_OFFSET,
	REG_PC_OFFSET,
	REG_SP_OFFSET,
	REG_STATUS_OFFSET,
	STACK_METADATA_OFFSET,
} from "@/virtualmachine/cpu/shared-memory";
import { loadDevices } from "@/virtualmachine/cpu/loaders/device.loader";
import { AppleBus } from "../apple.bus";
import { apple2e } from "../apple.machine";
import { AMIGA_CLOCK, type SoundCard } from "../slots/soundcard/sound.card";
import listing from "../../../../examples/soundcard/modplayer.asm?raw";

vi.stubGlobal("localStorage", { getItem: () => null, setItem: () => undefined });
await import("@/commands");
const { asmCmd } = await import("@/commands/asm.cmd");

const SLOT = 4;
/** The installer (BRUN), the API's entry point (JSR / .DB the command / .DW its parameters), its commands */
const INSTALL = 0x2000;
const DISPATCH_API = 0x9800;
const BERR = 0x9810;
const LOAD = 0x01;
const START = 0x02;
const STOP = 0x03;
/** The tempo's latch (LATLO, LATHI), in the aux memory */
const LATCH = 0x1e2d;
/** The test program's: LOAD's parameters (their count, the pathname), no parameters, the results ($FF until then) */
const LOAD_PARAMS = 0x0280;
const NO_PARAMS = 0x0290;
const RESULT = 0x0270;
const RESULT2 = 0x0271;
/** ProDOS's MACHID: a 128K //e */
const MACHID = 0xbf98;
const INTTABLE = 0xbf80;
/** The MLI's calls the fake serves; ProDOS's errors it gives */
const MLI = {
	ALLOC: 0x40,
	DEALLOC: 0x41,
	ON_LINE: 0xc5,
	GET_PREFIX: 0xc7,
	OPEN: 0xc8,
	READ: 0xca,
	CLOSE: 0xcc,
	GET_EOF: 0xd1,
};
/** The fake's disk: its volume, its unit (DEVNUM's, the last device used) */
const VOLUME = "HD";
const UNIT = 0x60;
const FILE_NOT_FOUND = 0x46;
const EOF = 0x4c;
/** Where the fake ProDOS's interrupt dispatcher is: JSR the handler, then back from the interrupt */
const DISPATCH = 0xbe00;
/** A tick at 125 BPM: the VIA's period, in cycles (its latch + 2) */
const TICK = 20410;

/** The listing's bytes, by address: assembled as the console does (its first line `asm $6000`, its last `.`) */
async function assembleListing(source: string) {
	const lines = source.split("\n");
	const start = Number.parseInt(lines[0]!.replace(/^asm \$/i, ""), 16);
	const memory = new Map<number, number>();
	const vm = { writePhysical: (at: number, byte: number) => memory.set(at, byte) } as unknown as VirtualMachine;
	const request = (await asmCmd.fn({ vm, params: [start] } as unknown as CommandContext)) as MultiLineRequest;
	lines.slice(1, lines.lastIndexOf(".")).forEach((line, index) => request.onLine(line, index));
	const result = await request.onComplete();
	return { result, memory };
}

type Note = { sample?: number; period?: number; effect?: number; param?: number };
type Sample = { data: number[]; volume?: number; finetune?: number; loopStart?: number; loopLength?: number };

/** A MOD (M.K.): its samples (1-31, lengths even), its patterns (64 rows of 4 channels), its orders */
function buildMod(samples: Sample[], patterns: Note[][][], orders: number[]) {
	const header = new Uint8Array(1084);
	samples.forEach((sample, index) => {
		const at = 20 + index * 30;
		const words = sample.data.length / 2;
		header.set([words >> 8, words & 0xff, sample.finetune ?? 0, sample.volume ?? 64], at + 22);
		const loopStart = (sample.loopStart ?? 0) / 2;
		const loopLength = (sample.loopLength ?? 2) / 2;
		header.set([loopStart >> 8, loopStart & 0xff, loopLength >> 8, loopLength & 0xff], at + 26);
	});
	header[950] = orders.length;
	header[951] = 127;
	header.set(orders, 952);
	header.set([0x4d, 0x2e, 0x4b, 0x2e], 1080); // M.K.
	const patternBytes = patterns.flatMap((rows) =>
		Array.from({ length: 64 }, (_, row) =>
			Array.from({ length: 4 }, (_, channel) => {
				const { sample = 0, period = 0, effect = 0, param = 0 } = rows[row]?.[channel] ?? {};
				return [(sample & 0xf0) | (period >> 8), period & 0xff, ((sample & 0x0f) << 4) | effect, param];
			}).flat(),
		).flat(),
	);
	return new Uint8Array([...header, ...patternBytes, ...samples.flatMap((sample) => sample.data)]);
}

/** JSR DISPATCH_API / .DB the command / .DW its parameters (none: a count of 0) */
const apiCall = (command: number, params = NO_PARAMS, entry = DISPATCH_API) => [
	0x20,
	entry & 0xff,
	entry >> 8,
	command,
	params & 0xff,
	params >> 8,
];

/** A pattern: `rows[row][channel]`, the rows not given empty */
const pattern = (rows: Record<number, Note[]>): Note[][] => Array.from({ length: 64 }, (_, row) => rows[row] ?? []);

describe("examples/soundcard/modplayer.asm", () => {
	let devices: LoadedDevice[] = [];
	let program: Map<number, number>;
	beforeAll(async () => {
		devices = await loadDevices(apple2e.devices);
		const { result, memory } = await assembleListing(listing);
		expect(JSON.stringify(result)).toMatch(/Assembled \$2000-/);
		program = memory;
	});

	type Boot = {
		intCxRom?: boolean;
		path?: string;
		/** ProDOS's prefix (BASIC.SYSTEM leaves it empty) */
		prefix?: string;
		slots?: Record<number, string>;
		files?: Record<string, Uint8Array>;
		/** LOAD's progress hook: its address, after the pathname */
		hook?: number;
		/** Bytes written before it runs, by address */
		poke?: Record<number, number[]>;
		/** Expose an Applesoft2 stub reporting this workspace page. */
		a2Workspace?: number;
	};

	/**
	 * A //e with the sound card in slot 4, the player in memory, a fake MLI with the MOD as /HD/SONG.MOD; the player
	 * installed (BRUN), then LOAD ("song.mod", lower case and partial: the player makes it upper and full), then
	 * START if LOAD went well. `err`: the first error (the installer's BERR, LOAD's, START's), else 0.
	 */
	const boot = (mod: Uint8Array, options: Boot = {}) => {
		const { intCxRom = false, path = "song.mod", prefix = "", slots = { [SLOT]: "soundcard" } } = options;
		vi.stubGlobal("self", { postMessage: () => undefined });
		vi.stubGlobal("performance", { now: () => 0 });
		const size = apple2e.memory.size;
		const buffer = new SharedArrayBuffer(MEMORY_OFFSET + size);
		const regs = new DataView(buffer, 0, MEMORY_OFFSET);
		const mem = new Uint8Array(buffer, MEMORY_OFFSET, size);
		const bus = new AppleBus(mem, { slots });
		bus.installDevices(devices);
		bus.setRegistersView(regs);
		for (const c of apple2e.memory.chunks ?? [])
			bus.load(c.addr, typeof c.data === "string" ? parseHexData(c.data) : (c.data as Uint8Array), c.bank, c.tag);
		initCPU(bus, regs, null, mem, new Uint8Array(buffer, STACK_METADATA_OFFSET, 256));
		setRunning(false);
		setIrqLine(false);
		bus.setInterruptLines({ irq: setIrqLine, nmi: triggerNmi });
		const { a2Workspace } = options;
		const entry = a2Workspace === undefined ? DISPATCH_API : 0x9000;
		const berr = entry + (BERR - DISPATCH_API);
		for (const [at, byte] of program) bus.write(at, byte);
		if (a2Workspace !== undefined) {
			// Three stub entry JMPs, then a Workspace handler that skips the inline selector.
			for (let at = 0xbd00; at < 0xbd09; at += 3) {
				[0x4c, 0x09, 0xbd].forEach((byte, i) => bus.write(at + i, byte));
			}
			[0xba, 0xfe, 0x01, 0x01, 0xa2, a2Workspace, 0x18, 0x60].forEach((byte, i) => bus.write(0xbd09 + i, byte));
			bus.write(berr, 0x7f);
		}
		for (const [at, bytes] of Object.entries(options.poke ?? {}))
			bytes.forEach((byte, i) => bus.write(Number(at) + i, byte));
		const card = bus.slots[SLOT] as SoundCard;

		// The fake MLI: what it was called for, the file open
		const files = new Map(Object.entries(options.files ?? { [`/${VOLUME}/SONG.MOD`]: mod }));
		const opened: string[] = [];
		bus.write(0xbf30, UNIT);
		const writeString = (at: number, text: string) =>
			[text.length, ...[...text].map((c) => c.charCodeAt(0))].forEach((byte, i) => bus.write(at + i, byte));
		const calls: number[] = [];
		let open: { data: Uint8Array; mark: number } | null = null;
		const word = (at: number) => bus.read(at) | (bus.read(at + 1) << 8);
		bus.write(MACHID, 0x30);
		const mliCall = (command: number, params: number) => {
			calls.push(command);
			switch (command) {
				case MLI.OPEN: {
					const at = word(params + 1);
					const name = String.fromCharCode(
						...Array.from({ length: bus.read(at) }, (_, i) => bus.read(at + 1 + i)),
					);
					opened.push(name);
					const data = files.get(name);
					if (!data) return FILE_NOT_FOUND;
					open = { data, mark: 0 };
					bus.write(params + 5, 1);
					return 0;
				}
				case MLI.GET_EOF:
					[0, 8, 16].forEach((shift, i) => bus.write(params + 2 + i, (open!.data.length >> shift) & 0xff));
					return 0;
				case MLI.READ: {
					const file = open!;
					const count = Math.min(word(params + 4), file.data.length - file.mark);
					if (!count) return EOF;
					const to = word(params + 2);
					for (let i = 0; i < count; i++) bus.write(to + i, file.data[file.mark + i]!);
					file.mark += count;
					bus.write(params + 6, count & 0xff);
					bus.write(params + 7, count >> 8);
					return 0;
				}
				case MLI.CLOSE:
					open = null;
					return 0;
				case MLI.GET_PREFIX:
					writeString(word(params + 1), prefix);
					return 0;
				case MLI.ON_LINE: {
					if (bus.read(params + 1) !== UNIT) return 0x28;
					const at = word(params + 2);
					writeString(at, VOLUME);
					bus.write(at, UNIT | VOLUME.length);
					return 0;
				}
				case MLI.ALLOC: {
					// Its dispatcher, the //e's $3FE vector to it: JSR the handler / LDA $45 / RTI
					const handler = word(params + 2);
					bus.write(INTTABLE, handler & 0xff);
					bus.write(INTTABLE + 1, handler >> 8);
					[0x20, handler & 0xff, handler >> 8, 0xa5, 0x45, 0x40].forEach((byte, i) =>
						bus.write(DISPATCH + i, byte),
					);
					bus.write(0x3fe, DISPATCH & 0xff);
					bus.write(0x3ff, DISPATCH >> 8);
					bus.write(params + 1, 1);
					return 0;
				}
				case MLI.DEALLOC:
					bus.write(INTTABLE, 0);
					bus.write(INTTABLE + 1, 0);
					bus.write(0x3fe, 0);
					bus.write(0x3ff, 0);
					return 0;
			}
			return 0x01;
		};
		/** At $BF00 (JSR MLI / .DB command / .DW parameters): the call done, back after its 3 bytes, A and C its error */
		const step = () => {
			if (regs.getUint16(REG_PC_OFFSET, true) !== 0xbf00) return stepInstruction();
			const sp = regs.getUint8(REG_SP_OFFSET);
			const ret = bus.read(0x100 + ((sp + 1) & 0xff)) | (bus.read(0x100 + ((sp + 2) & 0xff)) << 8);
			const error = mliCall(bus.read(ret + 1), word(ret + 2));
			regs.setUint8(REG_SP_OFFSET, (sp + 2) & 0xff);
			regs.setUint16(REG_PC_OFFSET, ret + 4, true);
			regs.setUint8(REG_A_OFFSET, error);
			regs.setUint8(REG_STATUS_OFFSET, (regs.getUint8(REG_STATUS_OFFSET) & ~0x03) | (error ? 0x01 : 0x02));
		};

		const { hook } = options;
		const hookBytes = hook === undefined ? [] : [hook & 0xff, hook >> 8];
		[
			path.length + 1 + hookBytes.length,
			path.length,
			...[...path].map((c) => c.charCodeAt(0)),
			...hookBytes,
		].forEach((byte, i) => bus.write(LOAD_PARAMS + i, byte));
		bus.write(NO_PARAMS, 0);
		// JSR INSTALL / LDA BERR / BNE + / LOAD / BCS + / START / BCS + / LDA #0 / + STA RESULT / JMP *
		// oxfmt-ignore
		const program300 = [
			0x20, INSTALL & 0xff, INSTALL >> 8, 0xad, berr & 0xff, berr >> 8, 0xd0, 0x12,
			...apiCall(LOAD, LOAD_PARAMS, entry), 0xb0, 0x0a,
			...apiCall(START, NO_PARAMS, entry), 0xb0, 0x02,
			0xa9, 0x00, 0x8d, RESULT & 0xff, RESULT >> 8, 0x4c, 0x1d, 0x03,
		];
		program300.forEach((byte, index) => bus.write(0x300 + index, byte));
		regs.setUint16(REG_PC_OFFSET, 0x300, true);
		bus.write(RESULT, 0xff);
		bus.write(RESULT2, 0xff);
		// Called from the console, the //e in its keyboard loop: the internal ROM in $C100-$CFFF
		if (intCxRom) bus.write(0xc007, 0);
		const run = (cycles: number) => {
			const end = bus.totalCycles + cycles;
			for (let i = 0; i < 2_000_000 && bus.totalCycles < end; i++) step();
		};
		// Installed, LOAD and START done: the result stored ($FF until then), the VIA's T1 counting its first tick
		const main = (at: number) => bus.readPhysical(at, { ramView: "MAIN" });
		for (let i = 0; i < 2_000_000 && main(RESULT) === 0xff; i++) step();
		/** The test program's loop ($031D) to `code` at $0320 instead */
		const andThen = (code: number[]) => {
			code.forEach((byte, index) => bus.write(0x320 + index, byte));
			bus.write(0x31e, 0x20);
		};
		return { bus, card, run, andThen, main, calls, opened, err: main(RESULT) };
	};

	/** Ticks of the song (from START's return), and a little more: its last one done */
	const ticks = (count: number) => TICK * count + TICK / 2;

	const voice = (card: SoundCard, index: number) => card.voices.voices[index]!;
	const square = Array.from({ length: 32 }, (_, index) => (index < 16 ? 0x40 : 0xc0));

	it("relocates every address operand that changes between the two layouts", async () => {
		const reference = await assembleListing(listing.replace(":BRIDGE EQU $9800", ":BRIDGE EQU $9000"));
		expect(JSON.stringify(reference.result)).toMatch(/Assembled \$2000-/);
		const withoutTable = await assembleListing(listing.replace(/^:RELOCS\n[\s\S]*$/m, ":RELOCS .DW 0\n."));
		expect(JSON.stringify(withoutTable.result)).toMatch(/Assembled \$2000-/);
		const table = Math.max(...withoutTable.memory.keys()) - 1;
		const patched = new Map(program);
		const read = (at: number) => program.get(at)!;
		for (let at = table; read(at + 1); at += 2) {
			const target = read(at) | (read(at + 1) << 8);
			expect(target).toBeGreaterThanOrEqual(INSTALL);
			expect(target).toBeLessThan(table);
			patched.set(target, (patched.get(target)! - 8) & 0xff);
		}
		expect([...patched].filter(([at, byte]) => at < table && byte !== reference.memory.get(at))).toEqual([]);
	});

	it("plays from the lower Applesoft2 range and skips installation if it would overlap BASIC", () => {
		const mod = buildMod(
			[{ data: square, loopLength: square.length }],
			[pattern({ 0: [{ sample: 1, period: 428 }] })],
			[0],
		);
		const a2 = boot(mod, {
			a2Workspace: 0x92,
			poke: { 0x9012: [0x4d, 0x50, 1], 0x9200: [0x5a], 0x9800: [0xa5] },
		});
		expect(a2.err).toBe(0);
		expect(a2.calls[0]).toBe(MLI.ALLOC);
		a2.run(ticks(1));
		expect(voice(a2.card, 0).playing).toBe(true);
		expect(a2.main(0x9200)).toBe(0x5a);
		expect(a2.main(0x9800)).toBe(0xa5);
		const overlap = boot(mod, { a2Workspace: 0x90, poke: { 0x9000: [0x5a] } });
		expect(overlap.main(0x9000)).toBe(0x5a);
		expect(overlap.calls).toEqual([]);
	});

	it("finds the card, defines the samples after the patterns, plays the first row's notes", () => {
		const mod = buildMod(
			[{ data: square, volume: 48, loopStart: 0, loopLength: 32 }, { data: [1, 2, 3, 4] }],
			[pattern({ 0: [{ sample: 1, period: 428 }, {}, { sample: 2, period: 214 }] })],
			[0],
		);
		const { card, run, err, calls } = boot(mod);
		run(ticks(1));
		expect(err).toBe(0);
		// The interrupt handler given to ProDOS at the install; no prefix: the last device's volume in front of the
		// partial pathname
		expect(calls).toEqual([
			MLI.ALLOC,
			MLI.GET_PREFIX,
			MLI.ON_LINE,
			MLI.OPEN,
			MLI.GET_EOF,
			...calls.slice(5, -1),
			MLI.CLOSE,
		]);
		// Read 512 bytes at a time: the MOD's parts, then the end
		expect(calls.filter((call) => call === MLI.READ)).toHaveLength(Math.ceil(mod.length / 0x200) + 1);
		const samples = card.voices.samples;
		expect(samples[1]).toEqual({ address: 1084 + 1024, length: 32, loopStart: 0, loopLength: 32, format: 0 });
		expect(samples[2]).toMatchObject({ address: 1084 + 1024 + 32, length: 4, loopLength: 0 });
		expect(voice(card, 0)).toMatchObject({ playing: true, volume: 48, pan: 0x40 });
		expect(voice(card, 0).rate).toBeCloseTo(AMIGA_CLOCK / 428);
		expect(voice(card, 2).rate).toBeCloseTo(AMIGA_CLOCK / 214);
		expect(voice(card, 2).pan).toBe(0xc0);
		expect(voice(card, 1).playing).toBe(false);
	});

	it("moves on a row every 6 ticks: the next row's note, a volume set (C)", () => {
		const mod = buildMod(
			[{ data: square, loopLength: 32 }],
			[pattern({ 0: [{ sample: 1, period: 428 }], 1: [{ period: 320, effect: 0xc, param: 0x20 }] })],
			[0],
		);
		const { card, run } = boot(mod);
		run(ticks(6));
		expect(voice(card, 0).rate).toBeCloseTo(AMIGA_CLOCK / 428);
		run(TICK);
		expect(voice(card, 0).rate).toBeCloseTo(AMIGA_CLOCK / 320);
		expect(voice(card, 0).volume).toBe(0x20);
	});

	it("slides the period down a tick at a time (1), and the volume (A)", () => {
		const mod = buildMod(
			[{ data: square, loopLength: 32, volume: 40 }],
			[
				pattern({
					0: [
						{ sample: 1, period: 428, effect: 1, param: 4 },
						{ sample: 1, period: 428, effect: 0xa, param: 0x03 },
					],
				}),
			],
			[0],
		);
		const { card, run } = boot(mod);
		run(ticks(4));
		expect(voice(card, 0).rate).toBeCloseTo(AMIGA_CLOCK / (428 - 12));
		expect(voice(card, 1).volume).toBe(40 - 9);
	});

	it("speeds up (F03): a row every 3 ticks", () => {
		const mod = buildMod(
			[{ data: square, loopLength: 32 }],
			[pattern({ 0: [{ sample: 1, period: 428, effect: 0xf, param: 3 }], 1: [{ period: 214 }] })],
			[0],
		);
		const { card, run } = boot(mod);
		run(ticks(4));
		expect(voice(card, 0).rate).toBeCloseTo(AMIGA_CLOCK / 214);
	});

	it("breaks to the next pattern (D), in its order", () => {
		const mod = buildMod(
			[{ data: square, loopLength: 32 }],
			[
				pattern({ 0: [{ sample: 1, period: 428, effect: 0xd, param: 0x02 }] }),
				pattern({ 2: [{ sample: 1, period: 160 }] }),
			],
			[0, 1],
		);
		const { card, run } = boot(mod);
		run(ticks(7));
		expect(voice(card, 0).rate).toBeCloseTo(AMIGA_CLOCK / 160);
	});

	it("starts a sample at its offset (9), in 256 frames", () => {
		const data = Array.from({ length: 1024 }, () => 0x10);
		const mod = buildMod([{ data }], [pattern({ 0: [{ sample: 1, period: 428, effect: 9, param: 2 }] })], [0]);
		const { card, run } = boot(mod);
		run(ticks(1));
		expect(voice(card, 0).position).toBeGreaterThanOrEqual(512);
	});

	it("arpeggiates (0): the note, + 4 semitones, + 7, a tick each, again", () => {
		const mod = buildMod(
			[{ data: square, loopLength: 32 }],
			[pattern({ 0: [{ sample: 1, period: 428, effect: 0, param: 0x47 }] })],
			[0],
		);
		const { card, run } = boot(mod);
		run(TICK / 2);
		const rates = [0, 1, 2, 3].map(() => {
			run(TICK);
			return Math.round(AMIGA_CLOCK / voice(card, 0).rate);
		});
		expect(rates).toEqual([428, 339, 285, 428]);
	});

	it("slides to the note (3), not past it", () => {
		const mod = buildMod(
			[{ data: square, loopLength: 32 }],
			[
				pattern({
					0: [{ sample: 1, period: 428 }],
					1: [{ period: 404, effect: 3, param: 10 }],
				}),
			],
			[0],
		);
		const { card, run } = boot(mod);
		run(ticks(6) + 2 * TICK);
		expect(Math.round(AMIGA_CLOCK / voice(card, 0).rate)).toBe(418);
		run(4 * TICK);
		expect(Math.round(AMIGA_CLOCK / voice(card, 0).rate)).toBe(404);
	});

	const periodOf = (card: SoundCard, index: number) => Math.round(AMIGA_CLOCK / voice(card, index).rate);
	const one = (rows: Record<number, Note[]>, orders = [0], extra: Note[][][] = []) =>
		buildMod([{ data: square, loopLength: 32 }], [pattern(rows), ...extra], orders);

	it("vibrates (4): the period around the note, back to it on the row's first tick", () => {
		const { card, run } = boot(one({ 0: [{ sample: 1, period: 428, effect: 4, param: 0x8f }] }));
		run(TICK / 2);
		const periods = Array.from({ length: 6 }, () => {
			run(TICK);
			return periodOf(card, 0);
		});
		// Tick 0 the note; then the sine at 0, 8, 16, 24 (of 64), times the depth (15) / 128
		expect(periods[0]).toBe(428);
		expect(periods[1]).toBe(428);
		expect(periods[2]).toBe(428 + ((180 * 15) >> 7));
		expect(periods[3]).toBe(428 + ((255 * 15) >> 7));
		expect(periods[4]).toBe(428 + ((180 * 15) >> 7));
	});

	it("pans (8) and sets the tempo (F, 150 BPM: the VIA's latch)", () => {
		const { bus, card, run } = boot(
			one({
				0: [
					{ sample: 1, period: 428, effect: 8, param: 0x20 },
					{ effect: 0xf, param: 150 },
				],
			}),
		);
		run(ticks(1));
		expect(voice(card, 0).pan).toBe(0x20);
		const aux = (at: number) => bus.readPhysical(at, { ramView: "AUX" });
		expect(aux(LATCH) | (aux(LATCH + 1) << 8)).toBe(Math.round(1020484 / 60) - 2);
	});

	it("delays a note (ED2) to its tick, cuts one (EC3) at its tick", () => {
		const { card, run } = boot(
			one({
				0: [
					{ sample: 1, period: 428, effect: 0xe, param: 0xd2 },
					{ sample: 1, period: 428, effect: 0xe, param: 0xc3 },
				],
			}),
		);
		run(TICK / 2 + TICK * 2);
		expect(voice(card, 0).playing).toBe(false);
		expect(voice(card, 1).volume).toBe(64);
		run(TICK);
		expect(voice(card, 0).playing).toBe(true);
		run(TICK);
		expect(voice(card, 1).volume).toBe(0);
	});

	it("retriggers (E92) every 2 ticks: the voice from its start again", () => {
		const data = Array.from({ length: 64000 }, () => 0x10);
		const mod = buildMod([{ data }], [pattern({ 0: [{ sample: 1, period: 428, effect: 0xe, param: 0x92 }] })], [0]);
		const { card, run, err } = boot(mod);
		expect(err).toBe(0);
		run(ticks(2));
		const before = voice(card, 0).position;
		run(TICK);
		expect(voice(card, 0).position).toBeLessThan(before);
	});

	it("jumps to a position (B), loops a pattern's rows (E6), delays a pattern (EE)", () => {
		const jump = one(
			{ 0: [{ sample: 1, period: 428, effect: 0xb, param: 2 }] },
			[0, 1, 2],
			[pattern({ 0: [{ sample: 1, period: 320 }] }), pattern({ 0: [{ sample: 1, period: 160 }] })],
		);
		const first = boot(jump);
		first.run(ticks(7));
		expect(periodOf(first.card, 0)).toBe(160);

		// Rows 0-1 played twice (E60 at 0, E61 at 1): row 2 at tick 4 * 6, not 2 * 6
		const loop = one({
			0: [{ sample: 1, period: 428, effect: 0xe, param: 0x60 }],
			1: [{ effect: 0xe, param: 0x61 }],
			2: [{ period: 214 }],
		});
		const second = boot(loop);
		second.run(ticks(24));
		expect(periodOf(second.card, 0)).toBe(428);
		second.run(TICK);
		expect(periodOf(second.card, 0)).toBe(214);

		// Row 0 three times (EE2): row 1 at tick 18
		const delay = one({ 0: [{ sample: 1, period: 428, effect: 0xe, param: 0xe2 }], 1: [{ period: 214 }] });
		const third = boot(delay);
		third.run(ticks(18));
		expect(periodOf(third.card, 0)).toBe(428);
		third.run(TICK);
		expect(periodOf(third.card, 0)).toBe(214);
	});

	it("plays a note at its sample's finetune", () => {
		const mod = buildMod(
			[{ data: square, loopLength: 32, finetune: 7 }],
			[pattern({ 0: [{ sample: 1, period: 428 }] })],
			[0],
		);
		const { card, run } = boot(mod);
		run(ticks(1));
		expect(periodOf(card, 0)).toBe(Math.round(428 * 2 ** (-7 / 96)));
	});

	it("loops the song at its end, from its first position", () => {
		const { card, run } = boot(
			one({ 0: [{ sample: 1, period: 428, effect: 0xf, param: 1 }], 32: [{ period: 214 }] }),
		);
		run(ticks(33));
		expect(periodOf(card, 0)).toBe(214);
		run(TICK * 32);
		expect(periodOf(card, 0)).toBe(428);
	});

	it("plays from the console too: INTCXROM on at START (put back), and in each interrupt (the ROM's)", () => {
		const mod = buildMod(
			[{ data: square, loopLength: 32 }],
			[pattern({ 0: [{ sample: 1, period: 428 }], 1: [{ period: 320 }] })],
			[0],
		);
		const { bus, card, run, err } = boot(mod, { intCxRom: true });
		expect(err).toBe(0);
		expect(bus.read(0xc015) & 0x80).toBe(0x80);
		run(ticks(6));
		expect(periodOf(card, 0)).toBe(428);
		run(TICK);
		expect(periodOf(card, 0)).toBe(320);
	});

	it("STOP stops the voices and the ticks, its interrupt handler kept", () => {
		const mod = buildMod([{ data: square, loopLength: 32 }], [pattern({ 0: [{ sample: 1, period: 428 }] })], [0]);
		const { card, run, andThen, calls } = boot(mod);
		run(ticks(2));
		expect(voice(card, 0).playing).toBe(true);
		// STOP / JMP *
		andThen([...apiCall(STOP), 0x4c, 0x26, 0x03]);
		run(TICK * 3);
		expect(voice(card, 0).playing).toBe(false);
		expect(calls).not.toContain(MLI.DEALLOC);
	});

	it("says why it can't: the file not found, no sound card, over the card's 1M; nothing played", () => {
		const mod = buildMod([{ data: square, loopLength: 32 }], [pattern({ 0: [{ sample: 1, period: 428 }] })], [0]);
		const missing = boot(mod, { path: "other.mod" });
		expect(missing.err).toBe(FILE_NOT_FOUND);
		expect(missing.calls).toEqual([MLI.ALLOC, MLI.GET_PREFIX, MLI.ON_LINE, MLI.OPEN]);

		const noCard = boot(mod, { slots: { [SLOT]: "mockingboard" } });
		expect(noCard.err).toBe(0xfe);
		expect(noCard.calls).toEqual([]);

		// 1M exactly fits
		const full = new Uint8Array(0x100000);
		full.set(mod);
		expect(boot(full).err).toBe(0);

		const big = boot(mod, { files: { "/HD/SONG.MOD": new Uint8Array(0x100001) } });
		expect(big.err).toBe(0xfd);
		expect(big.calls).toEqual([MLI.ALLOC, MLI.GET_PREFIX, MLI.ON_LINE, MLI.OPEN, MLI.GET_EOF, MLI.CLOSE]);
		big.run(ticks(2));
		expect(voice(big.card, 0).playing).toBe(false);
	});

	it("opens a full pathname as it is, a partial one after ProDOS's prefix when there is one", () => {
		const mod = buildMod([{ data: square, loopLength: 32 }], [pattern({})], [0]);
		const full = boot(mod, { path: "/hd/song.mod" });
		expect(full.err).toBe(0);
		expect(full.opened).toEqual(["/HD/SONG.MOD"]);
		expect(full.calls).not.toContain(MLI.GET_PREFIX);

		const files = { "/MUSIC/SONGS/SONG.MOD": mod };
		const withPrefix = boot(mod, { prefix: "/MUSIC/SONGS/", files });
		expect(withPrefix.err).toBe(0);
		expect(withPrefix.opened).toEqual(["/MUSIC/SONGS/SONG.MOD"]);
		expect(withPrefix.calls).not.toContain(MLI.ON_LINE);

		const tooLong = boot(mod, { prefix: `/${"A".repeat(60)}/` });
		expect(tooLong.err).toBe(0x40);
	});

	it("calls LOAD's progress hook after each 512 bytes: the part loaded, 0-255", () => {
		const mod = buildMod([{ data: square, loopLength: 32 }], [pattern({ 0: [{ sample: 1, period: 428 }] })], [0]);
		// 8K: 16 parts, the file 32 * 256 bytes
		const file = new Uint8Array(0x2000);
		file.set(mod);
		// The hook, at $0340: LDX $02F0 / STA $0200,X / INC $02F0 / RTS
		const HOOK = 0x0340;
		const { main, err } = boot(mod, {
			hook: HOOK,
			files: { "/HD/SONG.MOD": file },
			poke: { [HOOK]: [0xae, 0xf0, 0x02, 0x9d, 0x00, 0x02, 0xee, 0xf0, 0x02, 0x60], 0x02f0: [0] },
		});
		expect(err).toBe(0);
		const count = main(0x02f0);
		expect(count).toBe(16);
		const values = Array.from({ length: count }, (_, i) => main(0x0200 + i));
		expect(values).toEqual([16, 32, 48, 64, 80, 96, 112, 128, 144, 160, 176, 192, 208, 224, 240, 255]);
	});

	it("START without a song loaded: $FC", () => {
		const mod = buildMod([{ data: square, loopLength: 32 }], [pattern({})], [0]);
		const { main, run, andThen, err } = boot(mod, { path: "nothing" });
		expect(err).toBe(FILE_NOT_FOUND);
		// START / STA RESULT2 / JMP *
		andThen([...apiCall(START), 0x8d, RESULT2 & 0xff, RESULT2 >> 8, 0x4c, 0x29, 0x03]);
		run(5000);
		expect(main(RESULT2)).toBe(0xfc);
	});
});
