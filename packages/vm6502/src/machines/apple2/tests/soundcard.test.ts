// The sound card (docs/apple2/SOUNDCARD.md): its Mockingboard, its ID, the sample RAM's port, UPLOAD by DMA, its IRQ.
import { beforeEach, describe, expect, it, vi } from "vitest";
import { AppleBus } from "../apple.bus";
import { apple2e } from "../apple.machine";
import { MEMORY_OFFSET } from "@/virtualmachine/cpu/shared-memory";
import {
	IRQ_ENABLED,
	IRQ_ENDED,
	IRQ_PENDING,
	NO_VOICE,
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
