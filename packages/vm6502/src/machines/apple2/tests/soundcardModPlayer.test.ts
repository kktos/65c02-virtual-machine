// examples/soundcard-mod.asm: the 6502 MOD player, assembled by the console's ASM, run on a //e with the sound card
// (slot 4) and a MOD built here in its RAM. Its VIA interrupts tick the song; the card's voices show what it played.
import "fake-indexeddb/auto";
import { beforeAll, describe, expect, it, vi } from "vitest";
import { parseHexData } from "@/lib/array.utils";
import type { LoadedDevice } from "@/types/machine.interface";
import type { CommandContext, MultiLineRequest } from "@/types/command";
import type { VirtualMachine } from "@/virtualmachine/virtualmachine.class";
import { initCPU, setIrqLine, setRunning, stepInstruction, triggerNmi } from "@/virtualmachine/cpu/cpu.65c02";
import { MEMORY_OFFSET, REG_PC_OFFSET, STACK_METADATA_OFFSET } from "@/virtualmachine/cpu/shared-memory";
import { loadDevices } from "@/virtualmachine/cpu/loaders/device.loader";
import { AppleBus } from "../apple.bus";
import { apple2e } from "../apple.machine";
import { AMIGA_CLOCK, type SoundCard } from "../slots/soundcard/sound.card";
import listing from "../../../../examples/soundcard-mod.asm?raw";

vi.stubGlobal("localStorage", { getItem: () => null, setItem: () => undefined });
await import("@/commands");
const { asmCmd } = await import("@/commands/asm.cmd");

const SLOT = 4;
/** A tick at 125 BPM: the VIA's period, in cycles (its latch + 2) */
const TICK = 20410;

/** The listing's bytes, by address: assembled as the console does (its first line `asm $6000`, its last `.`) */
async function assembleListing() {
	const lines = listing.split("\n");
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

/** A pattern: `rows[row][channel]`, the rows not given empty */
const pattern = (rows: Record<number, Note[]>): Note[][] => Array.from({ length: 64 }, (_, row) => rows[row] ?? []);

describe("examples/soundcard-mod.asm", () => {
	let devices: LoadedDevice[] = [];
	let program: Map<number, number>;
	beforeAll(async () => {
		devices = await loadDevices(apple2e.devices);
		const { result, memory } = await assembleListing();
		expect(JSON.stringify(result)).toMatch(/Assembled \$6000-/);
		program = memory;
	});

	/** A //e with the sound card in slot 4, the player in memory, the MOD in the card's RAM, START called */
	const boot = (mod: Uint8Array, { intCxRom = false } = {}) => {
		vi.stubGlobal("self", { postMessage: () => undefined });
		vi.stubGlobal("performance", { now: () => 0 });
		const size = apple2e.memory.size;
		const buffer = new SharedArrayBuffer(MEMORY_OFFSET + size);
		const regs = new DataView(buffer, 0, MEMORY_OFFSET);
		const mem = new Uint8Array(buffer, MEMORY_OFFSET, size);
		const bus = new AppleBus(mem, { slots: { [SLOT]: "soundcard" } });
		bus.installDevices(devices);
		bus.setRegistersView(regs);
		for (const c of apple2e.memory.chunks ?? [])
			bus.load(c.addr, typeof c.data === "string" ? parseHexData(c.data) : (c.data as Uint8Array), c.bank, c.tag);
		initCPU(bus, regs, null, mem, new Uint8Array(buffer, STACK_METADATA_OFFSET, 256));
		setRunning(false);
		setIrqLine(false);
		bus.setInterruptLines({ irq: setIrqLine, nmi: triggerNmi });
		for (const [at, byte] of program) bus.write(at, byte);
		const card = bus.slots[SLOT] as SoundCard;
		card.action("load", mod);
		// JSR START / STA $06 (C: no card) / JMP *
		[0x20, 0x00, 0x60, 0x08, 0x68, 0x85, 0x06, 0x4c, 0x07, 0x03].forEach((byte, index) =>
			bus.write(0x300 + index, byte),
		);
		regs.setUint16(REG_PC_OFFSET, 0x300, true);
		bus.write(0x06, 0xff);
		// Called from the console, the //e in its keyboard loop: the internal ROM in $C100-$CFFF
		if (intCxRom) bus.write(0xc007, 0);
		const run = (cycles: number) => {
			const end = bus.totalCycles + cycles;
			for (let i = 0; i < 2_000_000 && bus.totalCycles < end; i++) stepInstruction();
		};
		// START done: the status stored ($FF until then), the VIA's T1 counting its first tick from there
		for (let i = 0; i < 200_000 && bus.read(0x06) === 0xff; i++) stepInstruction();
		return { bus, card, run };
	};

	/** Ticks of the song (from START's return), and a little more: its last one done */
	const ticks = (count: number) => TICK * count + TICK / 2;

	const voice = (card: SoundCard, index: number) => card.voices.voices[index]!;
	const square = Array.from({ length: 32 }, (_, index) => (index < 16 ? 0x40 : 0xc0));

	it("finds the card, defines the samples after the patterns, plays the first row's notes", () => {
		const mod = buildMod(
			[{ data: square, volume: 48, loopStart: 0, loopLength: 32 }, { data: [1, 2, 3, 4] }],
			[pattern({ 0: [{ sample: 1, period: 428 }, {}, { sample: 2, period: 214 }] })],
			[0],
		);
		const { bus, card, run } = boot(mod);
		run(ticks(1));
		expect(bus.read(0x06) & 1).toBe(0); // C clear: found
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
		expect(bus.read(0x7e2d) | (bus.read(0x7e2e) << 8)).toBe(Math.round(1020484 / 60) - 2);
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
		const { card, run } = boot(mod);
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
		const { bus, card, run } = boot(mod, { intCxRom: true });
		expect(bus.read(0x06) & 1).toBe(0);
		expect(bus.read(0xc015) & 0x80).toBe(0x80);
		run(ticks(6));
		expect(periodOf(card, 0)).toBe(428);
		run(TICK);
		expect(periodOf(card, 0)).toBe(320);
	});

	it("STOP stops the voices and the ticks", () => {
		const mod = buildMod([{ data: square, loopLength: 32 }], [pattern({ 0: [{ sample: 1, period: 428 }] })], [0]);
		const { bus, card, run } = boot(mod);
		run(ticks(2));
		expect(voice(card, 0).playing).toBe(true);
		// JSR STOP / JMP *
		[0x20, 0x03, 0x60, 0x4c, 0x23, 0x03].forEach((byte, index) => bus.write(0x320 + index, byte));
		bus.write(0x307, 0x4c);
		bus.write(0x308, 0x20);
		run(TICK * 3);
		expect(voice(card, 0).playing).toBe(false);
	});
});
