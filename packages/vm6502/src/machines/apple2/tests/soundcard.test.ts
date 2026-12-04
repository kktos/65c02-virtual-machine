// The sound card (docs/apple2/SOUNDCARD.md): its Mockingboard, its ID, the sample RAM's port, UPLOAD by DMA, its IRQ;
// its voices (SAMPLE, PLAY, SET, STOP, ENDED), heard or, the sound off, moving on unheard.
import { beforeEach, describe, expect, it, vi } from "vitest";
import { AppleBus } from "../apple.bus";
import { apple2e } from "../apple.machine";
import { MEMORY_OFFSET } from "@/virtualmachine/cpu/shared-memory";
import type { IBus } from "@/types/bus.interface";
import { Speaker } from "../speaker";
import {
	IRQ_ENABLED,
	IRQ_ENDED,
	IRQ_PENDING,
	AMIGA_CLOCK,
	MIXER_FULL,
	NO_VOICE,
	PlayFlag,
	SampleFormat,
	SetField,
	SAMPLE_RAM_SIZE,
	SOUNDCARD_VERSION,
	STATUS_ERROR,
	SoundCard,
	SoundCardCmd,
	SoundCardError,
	SoundCardReg,
} from "../slots/soundcard/sound.card";

/** A bus of 64K: the //e's memory as the DMA reads it, the cycles it took, the IRQ line's updates */
const makeCard = () => {
	const memory = new Uint8Array(0x10000);
	const bus = { read: (address: number) => memory[address]!, tick: vi.fn(), updateIrq: vi.fn() };
	return { card: new SoundCard(bus, 4), memory, bus };
};

/** Runs the list at `address` (its bytes written there first): GO, then STATUS */
const runList = (card: SoundCard, memory: Uint8Array, address: number, list: number[]) => {
	memory.set(list, address);
	card.writeIo(SoundCardReg.CMD_LO, address & 0xff);
	card.writeIo(SoundCardReg.CMD_HI, address >> 8);
	card.writeIo(SoundCardReg.GO, 0);
	return card.readIo(SoundCardReg.GO);
};

const setAddress = (card: SoundCard, address: number) => {
	card.writeIo(SoundCardReg.ADDR_LO, address & 0xff);
	card.writeIo(SoundCardReg.ADDR_MID, (address >> 8) & 0xff);
	card.writeIo(SoundCardReg.ADDR_HI, address >> 16);
};

describe("Sound card", () => {
	it("reads `SC` and its version in its I/O space", () => {
		const { card } = makeCard();
		expect([SoundCardReg.ID_0, SoundCardReg.ID_1].map((reg) => card.readIo(reg))).toEqual([0x53, 0x43]);
		expect(card.readIo(SoundCardReg.VERSION)).toBe(SOUNDCARD_VERSION);
		expect(card.readIo(SoundCardReg.ENDED)).toBe(NO_VOICE);
	});

	it("is a Mockingboard in its ROM space: a VIA's port read back", () => {
		const { card } = makeCard();
		card.writeRom(0x82, 0xff); // the second VIA's DDRB
		card.writeRom(0x80, 0x5a);
		expect(card.readRom(0x80)).toBe(0x5a);
	});

	it("writes and reads the sample RAM through ADDR / DATA, the address moving on and wrapping at 1M", () => {
		const { card } = makeCard();
		setAddress(card, 0x12345);
		card.writeIo(SoundCardReg.DATA, 0xaa);
		card.writeIo(SoundCardReg.DATA, 0xbb);
		expect(card.sampleRam.subarray(0x12345, 0x12347)).toEqual(new Uint8Array([0xaa, 0xbb]));
		expect([1, 2, 3].map((reg) => card.readIo(reg))).toEqual([0x47, 0x23, 0x01]);

		setAddress(card, 0xfffff);
		card.writeIo(SoundCardReg.DATA, 0x11);
		expect(card.address).toBe(0);
		setAddress(card, 0xfffff);
		expect(card.peekIo(SoundCardReg.DATA)).toBe(0x11);
		expect(card.address).toBe(0xfffff); // a peek doesn't move it
		expect(card.readIo(SoundCardReg.DATA)).toBe(0x11);
		expect(card.address).toBe(0);
	});

	it("keeps 20 bits of ADDR_HI", () => {
		const { card } = makeCard();
		card.writeIo(SoundCardReg.ADDR_HI, 0xff);
		expect(card.address).toBe(0xf0000);
	});

	it("UPLOADs the //e's memory to the sample RAM, the 6502 halted a cycle per byte read", () => {
		const { card, memory, bus } = makeCard();
		memory.set([1, 2, 3, 4], 0x2000);
		// oxfmt-ignore
		const status = runList(card, memory, 0x6000, [
			SoundCardCmd.UPLOAD, 0x00, 0x00, 0x05, 0x00, 0x20, 0x04, 0x00, // $50000 <- $2000, 4 bytes
			SoundCardCmd.END,
		]);
		expect(status).toBe(0);
		expect(card.sampleRam.subarray(0x50000, 0x50004)).toEqual(new Uint8Array([1, 2, 3, 4]));
		expect(bus.tick).toHaveBeenCalledWith(8 + 4 + 1);
	});

	it("UPLOADs 64K for a length of 0, wrapping at the sample RAM's end", () => {
		const { card, memory } = makeCard();
		memory.fill(0x77);
		memory.set([SoundCardCmd.UPLOAD, 0x00, 0x80, 0x0f, 0x00, 0x00, 0x00, 0x00, SoundCardCmd.END], 0x6000);
		card.writeIo(SoundCardReg.CMD_LO, 0x00);
		card.writeIo(SoundCardReg.CMD_HI, 0x60);
		card.writeIo(SoundCardReg.GO, 0);
		expect(card.sampleRam[SAMPLE_RAM_SIZE - 1]).toBe(0x77);
		expect(card.sampleRam[0x7fff]).toBe(0x77);
		expect(card.sampleRam[0x8000]).toBe(0);
	});

	it("stops on an unknown opcode, CMD at it", () => {
		const { card, memory } = makeCard();
		// oxfmt-ignore
		const status = runList(card, memory, 0x6000, [
			SoundCardCmd.UPLOAD, 0, 0, 0, 0x00, 0x20, 0x01, 0x00,
			0x7f,
		]);
		expect(status).toBe(STATUS_ERROR | SoundCardError.OPCODE);
		expect([SoundCardReg.CMD_LO, SoundCardReg.CMD_HI].map((reg) => card.readIo(reg))).toEqual([0x08, 0x60]);
		// A list that runs to END clears it
		expect(runList(card, memory, 0x7000, [SoundCardCmd.END])).toBe(0);
	});

	it("enables and clears its IRQ, ORed with its VIAs'", () => {
		const { card, bus } = makeCard();
		bus.updateIrq.mockClear();
		card.irqCauses = IRQ_ENDED;
		expect(card.irq).toBe(false);
		card.writeIo(SoundCardReg.IRQ, IRQ_ENABLED);
		expect(card.irq).toBe(true);
		expect(card.readIo(SoundCardReg.IRQ)).toBe(IRQ_PENDING | IRQ_ENABLED | IRQ_ENDED);
		expect(bus.updateIrq).toHaveBeenCalledTimes(1);
		card.writeIo(SoundCardReg.IRQ, IRQ_PENDING | IRQ_ENABLED);
		expect(card.irq).toBe(false);
		expect(card.readIo(SoundCardReg.IRQ)).toBe(IRQ_ENABLED);
		expect(bus.updateIrq).toHaveBeenCalledTimes(2);
	});

	it("RESET puts the registers back, keeps the sample RAM", () => {
		const { card } = makeCard();
		setAddress(card, 0x100);
		card.writeIo(SoundCardReg.DATA, 0x42);
		card.writeIo(SoundCardReg.IRQ, IRQ_ENABLED);
		card.reset();
		expect(card.address).toBe(0);
		expect(card.irqEnabled).toBe(false);
		expect(card.sampleRam[0x100]).toBe(0x42);
	});

	it("saves and restores its state: the sample RAM, the registers, the Mockingboard's", () => {
		const { card } = makeCard();
		setAddress(card, 0x300);
		card.writeIo(SoundCardReg.DATA, 0x99);
		card.writeRom(0x02, 0xff);
		card.writeRom(0x00, 0x33);
		const state = structuredClone(card.snapshot());

		const { card: other } = makeCard();
		other.restoreSnapshot(state);
		expect(other.sampleRam[0x300]).toBe(0x99);
		expect(other.address).toBe(0x301);
		expect(other.readRom(0x00)).toBe(0x33);
	});
});

describe("Sound card on the //e", () => {
	beforeEach(() => {
		vi.stubGlobal("self", { postMessage: () => undefined });
		vi.stubGlobal("performance", { now: () => 0 });
	});

	it("is found where the layout puts it: its VIAs at $Cn00, `SC` at $C08E + slot * $10", () => {
		const bus = new AppleBus(new Uint8Array(apple2e.memory.size), { slots: { 4: "soundcard" } });
		expect(bus.slots[4]).toBeInstanceOf(SoundCard);
		bus.write(0xc402, 0xff);
		bus.write(0xc400, 0x5a);
		expect(bus.read(0xc400)).toBe(0x5a);
		expect([bus.read(0xc0ce), bus.read(0xc0cf)]).toEqual([0x53, 0x43]);
	});

	it("UPLOADs the //e's memory by DMA, through the bus", () => {
		const bus = new AppleBus(new Uint8Array(apple2e.memory.size), { slots: { 4: "soundcard" } });
		bus.setRegistersView(new DataView(new ArrayBuffer(MEMORY_OFFSET)));
		const card = bus.slots[4] as SoundCard;
		[0xde, 0xad].forEach((byte, index) => bus.write(0x2000 + index, byte));
		// oxfmt-ignore
		[SoundCardCmd.UPLOAD, 0x10, 0x00, 0x00, 0x00, 0x20, 0x02, 0x00, SoundCardCmd.END].forEach((byte, index) =>
			bus.write(0x6000 + index, byte),
		);
		bus.write(0xc0ca, 0x00);
		bus.write(0xc0cb, 0x60);
		bus.write(0xc0cc, 0);
		expect(bus.read(0xc0cc)).toBe(0);
		expect(card.sampleRam.subarray(0x10, 0x12)).toEqual(new Uint8Array([0xde, 0xad]));
	});
});

const SAMPLE_RATE = 22050;

/** SAMPLE's bytes: the sample, its address, length, loop start, loop length, format */
const sampleCmd = (index: number, address: number, length: number, loopStart = 0, loopLength = 0, format = 0) => {
	const triple = (value: number) => [value & 0xff, (value >> 8) & 0xff, value >> 16];
	return [
		SoundCardCmd.SAMPLE,
		index,
		...triple(address),
		...triple(length),
		...triple(loopStart),
		...triple(loopLength),
		format,
	];
};
/** PLAY's bytes */
const playCmd = (voice: number, sample: number, rate: number, volume = 64, pan = 128, flags = 0, offset = 0) => [
	SoundCardCmd.PLAY,
	voice,
	sample,
	rate & 0xff,
	rate >> 8,
	volume,
	pan,
	flags,
	offset & 0xff,
	(offset >> 8) & 0xff,
	offset >> 16,
];
/** SET's bytes */
const setCmd = (voice: number, which: number, rate = 0, volume = 0, pan = 0) => [
	SoundCardCmd.SET,
	voice,
	which,
	rate & 0xff,
	rate >> 8,
	volume,
	pan,
];

/** The card's `count` samples, left and right */
const render = (card: SoundCard, count: number) => {
	const left = new Float32Array(count);
	const right = new Float32Array(count);
	card.render(left, right, 0, count, SAMPLE_RATE);
	return { left: [...left], right: [...right] };
};

const near = (values: number[], expected: number[]) =>
	expected.forEach((value, index) => expect(values[index]).toBeCloseTo(value, 5));

describe("Sound card's voices", () => {
	/** A card, the S8 sample 0 at $100 (`bytes`, or 0, 64, -64, 127: its 4 frames) defined, the list's status */
	const withSample = (list: number[], bytes = [0, 64, 0xc0, 127], loopStart = 0, loopLength = 0, format = 0) => {
		const { card, memory, bus } = makeCard();
		card.sampleRam.set(bytes, 0x100);
		const status = runList(card, memory, 0x6000, [
			...sampleCmd(0, 0x100, bytes.length / (format === SampleFormat.S16 ? 2 : 1), loopStart, loopLength, format),
			...list,
			SoundCardCmd.END,
		]);
		return { card, memory, bus, status };
	};

	it("plays a sample at the output's rate: its frames, at the speaker's level, in the middle on both sides", () => {
		const { card, status } = withSample(playCmd(0, 0, SAMPLE_RATE));
		expect(status).toBe(0);
		const { left, right } = render(card, 4);
		near(left, [0, 0.125, -0.125, 0.25 * (127 / 128)]);
		expect(right).toEqual(left);
	});

	it("interpolates between frames, at half the rate", () => {
		const { card } = withSample(playCmd(0, 0, SAMPLE_RATE / 2));
		near(render(card, 4).left, [0, 0.0625, 0.125, 0]);
	});

	it.each([
		["U8", [128, 192], SampleFormat.U8, [0, 0.125]],
		["S16", [0x00, 0x00, 0x00, 0x40], SampleFormat.S16, [0, 0.125]],
	])("reads %s frames", (_name, bytes, format, expected) => {
		const { card } = withSample(playCmd(0, 0, SAMPLE_RATE), bytes, 0, 0, format);
		near(render(card, 2).left, expected);
	});

	it("pans: 0 all left, 255 all right; the volume out of 64", () => {
		const { card } = withSample([...playCmd(0, 0, SAMPLE_RATE, 32, 0), ...playCmd(1, 0, SAMPLE_RATE, 64, 255)]);
		const { left, right } = render(card, 2);
		near(left, [0, 0.0625]);
		near(right, [0, 0.125]);
	});

	it("starts at its offset; past the sample's end, it ends at once", () => {
		const { card } = withSample([
			...playCmd(0, 0, SAMPLE_RATE, 64, 128, 0, 2),
			...playCmd(1, 0, SAMPLE_RATE, 64, 0, 0, 9),
		]);
		near(render(card, 2).right, [-0.125, 0.25 * (127 / 128)]);
		expect(card.readIo(SoundCardReg.ENDED)).toBe(1);
	});

	it("takes a rate as an Amiga period", () => {
		const { card } = withSample(playCmd(3, 0, 428, 64, 128, PlayFlag.PERIOD));
		expect(card.voices.voices[3]!.rate).toBeCloseTo(AMIGA_CLOCK / 428);
	});

	it("ends a sample without a loop: ENDED gives its voice once, the IRQ raised then cleared by it", () => {
		const { card, bus } = withSample(playCmd(5, 0, SAMPLE_RATE));
		card.writeIo(SoundCardReg.IRQ, IRQ_ENABLED);
		bus.updateIrq.mockClear();
		render(card, 3);
		expect(card.irq).toBe(false);
		render(card, 2);
		expect(card.voices.voices[5]!.playing).toBe(false);
		expect(card.irq).toBe(true);
		expect(card.readIo(SoundCardReg.IRQ)).toBe(IRQ_PENDING | IRQ_ENABLED | IRQ_ENDED);
		expect(card.peekIo(SoundCardReg.ENDED)).toBe(5);
		expect(card.readIo(SoundCardReg.ENDED)).toBe(5);
		expect(card.readIo(SoundCardReg.ENDED)).toBe(NO_VOICE);
		expect(card.irq).toBe(false);
		expect(bus.updateIrq).toHaveBeenCalledTimes(2);
	});

	it("gives the ended voices lowest first", () => {
		const { card } = withSample([
			...playCmd(9, 0, SAMPLE_RATE),
			...playCmd(2, 0, SAMPLE_RATE),
			...playCmd(31, 0, SAMPLE_RATE),
		]);
		render(card, 8);
		expect([0, 1, 2, 3].map(() => card.readIo(SoundCardReg.ENDED))).toEqual([2, 9, 31, NO_VOICE]);
	});

	it("loops from the loop's start", () => {
		const { card } = withSample(playCmd(0, 0, SAMPLE_RATE), [10, 20, 30, 40], 1, 3);
		expect(render(card, 8).left.map((value) => Math.round((value / 0.25) * 128))).toEqual([
			10, 20, 30, 40, 20, 30, 40, 20,
		]);
		expect(card.voices.voices[0]!.playing).toBe(true);
	});

	it("loops back and forth, ping-pong", () => {
		const { card } = withSample(playCmd(0, 0, SAMPLE_RATE), [10, 20, 30, 40], 1, 3, SampleFormat.PING_PONG);
		expect(render(card, 9).left.map((value) => Math.round((value / 0.25) * 128))).toEqual([
			10, 20, 30, 40, 30, 20, 30, 40, 30,
		]);
	});

	it("SET changes a playing voice without restarting it; STOP stops it, not ended", () => {
		const { card, memory } = withSample(playCmd(0, 0, SAMPLE_RATE), [10, 20, 30, 40], 0, 4);
		render(card, 2);
		runList(card, memory, 0x7000, [...setCmd(0, SetField.VOLUME | SetField.PAN, 0, 32, 0), SoundCardCmd.END]);
		const { left, right } = render(card, 2);
		near(left, [(30 / 128) * 0.125, (40 / 128) * 0.125]);
		near(right, [0, 0]);
		runList(card, memory, 0x7000, [SoundCardCmd.STOP, 0x01, 0, 0, 0, SoundCardCmd.END]);
		expect(card.voices.voices[0]!.playing).toBe(false);
		expect(card.readIo(SoundCardReg.ENDED)).toBe(NO_VOICE);
		expect(render(card, 2).left).toEqual([0, 0]);
	});

	it("SET takes a period too", () => {
		const { card, memory } = withSample(playCmd(0, 0, SAMPLE_RATE), [10, 20, 30, 40], 0, 4);
		runList(card, memory, 0x7000, [...setCmd(0, SetField.RATE | SetField.PERIOD, 214), SoundCardCmd.END]);
		expect(card.voices.voices[0]!.rate).toBeCloseTo(AMIGA_CLOCK / 214);
	});

	it("keeps playing a sample redefined: the voice has its copy", () => {
		const { card, memory } = withSample(playCmd(0, 0, SAMPLE_RATE), [10, 20, 30, 40]);
		runList(card, memory, 0x7000, [...sampleCmd(0, 0x200, 1), SoundCardCmd.END]);
		expect(render(card, 4).left.map((value) => Math.round((value / 0.25) * 128))).toEqual([10, 20, 30, 40]);
	});

	it.each([
		["SAMPLE's format 3", sampleCmd(0, 0, 4, 0, 0, 3), SoundCardError.SAMPLE.FORMAT],
		["SAMPLE's format bit 2", sampleCmd(0, 0, 4, 0, 0, 0x04), SoundCardError.SAMPLE.FORMAT],
		["SAMPLE's loop past its end", sampleCmd(0, 0, 4, 2, 3), SoundCardError.SAMPLE.LOOP],
		["PLAY's voice 32", playCmd(32, 0, 8000), SoundCardError.PLAY.VOICE],
		["PLAY's volume 65", playCmd(0, 0, 8000, 65), SoundCardError.PLAY.VOLUME],
		["PLAY's flags", playCmd(0, 0, 8000, 64, 128, 0x02), SoundCardError.PLAY.FLAGS],
		["PLAY's rate 0", playCmd(0, 0, 0), SoundCardError.PLAY.RATE],
		["SET's voice 32", setCmd(32, SetField.VOLUME), SoundCardError.SET.VOICE],
		["SET's which", setCmd(0, 0x10), SoundCardError.SET.FIELDS],
		["SET's volume 65", setCmd(0, SetField.VOLUME, 0, 65), SoundCardError.SET.VOLUME],
		["SET's rate 0", setCmd(0, SetField.RATE), SoundCardError.SET.RATE],
	])("stops on %s", (_name, command, error) => {
		const { card, memory } = makeCard();
		expect(runList(card, memory, 0x6000, [...command, SoundCardCmd.END])).toBe(STATUS_ERROR | error);
	});

	it("RESET stops the voices, keeps the samples' definitions", () => {
		const { card } = withSample(playCmd(0, 0, SAMPLE_RATE), [10, 20, 30, 40], 0, 4);
		card.reset();
		expect(card.voices.active).toBe(false);
		expect(card.voices.samples[0]!.length).toBe(4);
	});

	it("saves and restores its voices", () => {
		const { card } = withSample(playCmd(0, 0, SAMPLE_RATE), [10, 20, 30, 40], 0, 4);
		render(card, 2);
		const { card: other } = makeCard();
		other.restoreSnapshot(structuredClone(card.snapshot()));
		expect(render(other, 2)).toEqual(render(card, 2));
	});

	/** MIXER's bytes: the levels, the AYs' channels' pans */
	const mixerCmd = (master: number, ays: number, voices: number, pans = [0, 0, 0, 255, 255, 255]) => [
		SoundCardCmd.MIXER,
		master,
		ays,
		voices,
		...pans,
	];

	it("MIXER: the voices times the master and their level", () => {
		const { card, status } = withSample([...playCmd(0, 0, SAMPLE_RATE), ...mixerCmd(128, MIXER_FULL, 64)]);
		expect(status).toBe(0);
		const gain = (128 * 64) / (MIXER_FULL * MIXER_FULL);
		near(render(card, 2).left, [0, 0.125 * gain]);
	});

	it("MIXER: the AYs times their level, each channel panned", () => {
		const { card } = makeCard();
		// The first AY's tone A at full volume
		for (const [reg, value] of [
			[0, 0x40],
			[7, 0x3e],
			[8, 0x0f],
		] as const) {
			card.writeRom(0x03, 0xff);
			card.writeRom(0x02, 0x07);
			card.writeRom(0x01, reg);
			card.writeRom(0x00, 0x07);
			card.writeRom(0x00, 0x04);
			card.writeRom(0x01, value);
			card.writeRom(0x00, 0x06);
			card.writeRom(0x00, 0x04);
		}
		const amplitude = (values: number[]) => Math.max(...values) - Math.min(...values);
		const full = render(card, 2048);
		expect(amplitude(full.left)).toBeGreaterThan(0.05);
		expect(full.right.every((sample) => sample === 0)).toBe(true);

		// Its channel A to the right, at half the AYs' level
		const { card: other, memory: otherMemory } = makeCard();
		other.restoreSnapshot(structuredClone(card.snapshot()));
		expect(
			runList(other, otherMemory, 0x6000, [
				...mixerCmd(MIXER_FULL, 128, MIXER_FULL, [255, 0, 0, 255, 255, 255]),
				SoundCardCmd.END,
			]),
		).toBe(0);
		expect(other.mockingboard.pans).toEqual([255, 0, 0, 255, 255, 255]);
		const panned = render(other, 2048);
		expect(panned.left.every((sample) => sample === 0)).toBe(true);
		expect(amplitude(panned.right)).toBeCloseTo((amplitude(full.left) * 128) / MIXER_FULL, 1);
	});

	it("MIXER: RESET puts it back, a save state keeps it", () => {
		const { card, memory } = makeCard();
		runList(card, memory, 0x6000, [...mixerCmd(10, 20, 30, [1, 2, 3, 4, 5, 6]), SoundCardCmd.END]);
		expect(card.mixer).toEqual({ master: 10, ays: 20, voices: 30, pans: [1, 2, 3, 4, 5, 6] });
		const { card: other } = makeCard();
		other.restoreSnapshot(structuredClone(card.snapshot()));
		expect(other.mixer).toEqual(card.mixer);
		expect(other.mockingboard.pans).toEqual([1, 2, 3, 4, 5, 6]);
		card.reset();
		expect(card.mixer).toEqual({ master: 255, ays: 255, voices: 255, pans: [0, 0, 0, 255, 255, 255] });
		expect(card.mockingboard.pans).toBe(card.mixer.pans);
	});

	it("moves on unheard with the sound off: the speaker still ticks it, and it ends", () => {
		const posted = vi.fn();
		vi.stubGlobal("self", { postMessage: posted });
		const register = vi.fn();
		const speakerBus = { registerTickHandler: register, unregisterTickHandler: vi.fn() } as unknown as IBus;
		const speaker = new Speaker(speakerBus);
		speaker.init(SAMPLE_RATE);
		speaker.setClockSpeed(1.023);
		speaker.setEnabled(false);
		const { card } = withSample(playCmd(0, 0, SAMPLE_RATE), [10, 20, 30, 40]);
		speaker.addSource(card);
		expect(register).toHaveBeenCalledTimes(2); // at its start, and again for the card
		for (let cycles = 0; cycles < 1000; cycles += 4) speaker.tick(4);
		expect(card.readIo(SoundCardReg.ENDED)).toBe(0);
		expect(posted).not.toHaveBeenCalled();
		vi.unstubAllGlobals();
	});
});
