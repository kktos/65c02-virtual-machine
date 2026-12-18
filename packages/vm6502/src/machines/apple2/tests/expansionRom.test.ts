// $C800-$CFFF: the expansion ROM a slot's $Cn page selects, or the internal one (INTC8ROM, INTCXROM); $CFFF releases it.
import { beforeAll, beforeEach, describe, expect, it, vi } from "vitest";
import { loadDevices } from "@/virtualmachine/cpu/loaders/device.loader";
import { MEMORY_OFFSET } from "@/virtualmachine/cpu/shared-memory";
import type { LoadedDevice } from "@/types/machine.interface";
import { AppleBus } from "../apple.bus";
import { apple2e } from "../apple.machine";
import type { ISlotCard } from "../slots/slotcard.interface";

let devices: LoadedDevice[] = [];
beforeAll(async () => {
	devices = await loadDevices(apple2e.devices);
});

/** A card whose $Cn page is `$n0` and whose $C800-$CFFF ROM is `$n8` (`$nF` at $CFFF), its writes there kept. */
function card(slot: number): ISlotCard & { written: number[] } {
	const written: number[] = [];
	return {
		slot,
		written,
		readRom: () => slot * 0x10,
		readIo: () => 0,
		writeIo: () => undefined,
		readExpansion: (offset) => (offset === 0x7ff ? slot * 0x10 + 0xf : slot * 0x10 + 8),
		writeExpansion: (offset) => void written.push(offset),
	};
}

describe("AppleBus $C800-$CFFF", () => {
	let bus: AppleBus;
	let cards: ReturnType<typeof card>[];
	beforeEach(() => {
		vi.stubGlobal("self", { postMessage: () => undefined });
		vi.stubGlobal("performance", { now: () => 0 });
		bus = new AppleBus(new Uint8Array(apple2e.memory.size), { slots: {} });
		bus.installDevices(devices);
		cards = [2, 4, 5].map(card);
		for (const c of cards) bus.installCard(c);
		bus.writePhysical(0xc800, 0xc8, "INT");
		bus.writePhysical(0xc300, 0xc3, "INT");
		bus.slotC3Rom = false;
		bus.intCxRom = false;
	});

	it("gives the expansion ROM of the slot whose $Cn page was accessed last", () => {
		expect(bus.read(0xc400)).toBe(0x40);
		expect(bus.read(0xc800)).toBe(0x48);
		expect(bus.read(0xc500)).toBe(0x50);
		expect(bus.read(0xc800)).toBe(0x58);
		expect(bus.readAsCpu(0xc900)).toBe(0x58);
	});

	it("is released by $CFFF", () => {
		bus.read(0xc200);
		expect(bus.read(0xcfff)).toBe(0x2f);
		expect(bus.read(0xc800)).toBe(0);
	});

	it("shares the selected video card ROM with the debugger bus", () => {
		const memory = new Uint8Array(apple2e.memory.size);
		const registers = new DataView(new SharedArrayBuffer(MEMORY_OFFSET));
		const options = { slots: { 1: "videocard" } };
		const cpuBus = new AppleBus(memory, options);
		const debuggerBus = new AppleBus(memory, options);
		cpuBus.setRegistersView(registers);
		cpuBus.installDevices(devices);

		cpuBus.read(0xc105);
		cpuBus.syncState();
		debuggerBus.syncStateFromBuffer(registers);
		const pc = 0xc846;
		const opcode = cpuBus.read(pc);
		expect(opcode).not.toBe(0);
		expect(debuggerBus.readPhysical(pc)).toBe(opcode);
		expect(debuggerBus.readPhysicalRange(pc, 3)).toEqual(
			new Uint8Array([opcode, cpuBus.read(pc + 1), cpuBus.read(pc + 2)]),
		);

		debuggerBus.readPhysical(0xcfff);
		expect(debuggerBus.readPhysical(pc)).toBe(opcode);
		cpuBus.read(0xcfff);
		cpuBus.syncState();
		debuggerBus.syncStateFromBuffer(registers);
		expect(debuggerBus.readPhysical(pc)).toBe(0);

		cpuBus.read(0xc105);
		cpuBus.reset();
		debuggerBus.syncStateFromBuffer(registers);
		expect(debuggerBus.readPhysical(pc)).toBe(0);
	});

	it("takes writes for the selected slot's card", () => {
		bus.read(0xc400);
		bus.write(0xcc00, 1);
		expect(cards[1]!.written).toEqual([0x400]);
		expect(cards[0]!.written).toEqual([]);
	});

	it("is the internal one after the internal $C3 page (SLOTC3ROM off), until $CFFF", () => {
		bus.read(0xc400);
		expect(bus.read(0xc300)).toBe(0xc3);
		expect(bus.intC8Rom).toBe(true);
		expect(bus.read(0xc800)).toBe(0xc8);
		expect(bus.readAsCpu(0xc800)).toBe(0xc8);
		bus.read(0xcfff);
		expect(bus.intC8Rom).toBe(false);
		expect(bus.read(0xc800)).toBe(0);
	});

	it("a write to the internal $C3 page selects it too", () => {
		bus.write(0xc3ff, 0);
		expect(bus.intC8Rom).toBe(true);
	});

	it("is not switched by $C3xx with SLOTC3ROM on (a slot 3 card's page)", () => {
		bus.installCard(card(3));
		bus.slotC3Rom = true;
		expect(bus.read(0xc300)).toBe(0x30);
		expect(bus.intC8Rom).toBe(false);
		expect(bus.read(0xc800)).toBe(0x38);
	});

	it("INTCXROM: the internal ROM, a slot's $Cn page selecting nothing", () => {
		bus.intCxRom = true;
		bus.read(0xc400);
		expect(bus.read(0xc800)).toBe(0xc8);
		bus.intCxRom = false;
		expect(bus.read(0xc800)).toBe(0);
	});
});
