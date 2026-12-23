// AppleBus.readAsCpu: the CPU's view of memory, for the disassembler, without the side effects of `read`.
import { beforeAll, beforeEach, describe, expect, it, vi } from "vitest";
import { loadDevices } from "@/virtualmachine/cpu/loaders/device.loader";
import type { LoadedDevice } from "@/types/machine.interface";
import { AppleBus } from "../apple.bus";
import { apple2e } from "../apple.machine";
import { RAM_OFFSET } from "../shared-memory.consts";
import { VideoCardReg } from "../slots/videocard/video.card.regs";

/** A 128K //e: main and one aux bank. */
const MEMORY_128K = RAM_OFFSET + 2 * 0x10000;

let devices: LoadedDevice[] = [];
beforeAll(async () => {
	devices = await loadDevices(apple2e.devices);
});

describe("AppleBus.readAsCpu", () => {
	let bus: AppleBus;
	beforeEach(() => {
		vi.stubGlobal("self", { postMessage: () => undefined });
		vi.stubGlobal("performance", { now: () => 0 });
		// Like the main thread's bus: shared memory, no registers view.
		bus = new AppleBus(new Uint8Array(apple2e.memory.size));
		bus.installDevices(devices);
	});

	it("doesn't trigger soft switches (`read` does)", () => {
		bus.pressKey("A", "KeyA");
		bus.readAsCpu(0xc010); // KBDSTRB
		expect(bus.getKeyboardState().strobe).toBe(true);
		bus.read(0xc010);
		expect(bus.getKeyboardState().strobe).toBe(false);
	});

	it("doesn't switch the expansion ROM on $CFFF or $C3xx (`read` does)", () => {
		bus.intC8Rom = true;
		bus.readAsCpu(0xcfff);
		expect(bus.intC8Rom).toBe(true);
		bus.read(0xcfff);
		expect(bus.intC8Rom).toBe(false);

		bus.slotC3Rom = false;
		bus.readAsCpu(0xc300);
		expect(bus.intC8Rom).toBe(false);
		bus.read(0xc300);
		expect(bus.intC8Rom).toBe(true);
	});

	it("follows the banking like the CPU (ALTZP, RAMRD); `readPhysical` reads main", () => {
		bus.writePhysical(0x00fa, 0x11);
		bus.writePhysical(0x100fa, 0x22);
		bus.writePhysical(0x2000, 0x33);
		bus.writePhysical(0x12000, 0x44);

		expect([bus.readAsCpu(0xfa), bus.readAsCpu(0x2000)]).toEqual([0x11, 0x33]);
		bus.altZp = true;
		bus.ramRdAux = true;
		expect([bus.readAsCpu(0xfa), bus.readAsCpu(0x2000)]).toEqual([0x22, 0x44]);
		expect([bus.readPhysical(0xfa), bus.readPhysical(0x2000)]).toEqual([0x11, 0x33]);
	});

	it("follows ALTZP in the language card, bank 2 and $E000-$FFFF; `readPhysical` reads main", () => {
		bus.lcReadRam = true;
		bus.lcBank2 = true;
		bus.writePhysical(0xd1f9, 0x11);
		bus.writePhysical(0x1d1f9, 0x22);
		bus.writePhysical(0xe000, 0x33);
		bus.writePhysical(0x1e000, 0x44);

		expect([bus.readAsCpu(0xd1f9), bus.readAsCpu(0xe000)]).toEqual([0x11, 0x33]);
		bus.altZp = true;
		expect([bus.readAsCpu(0xd1f9), bus.readAsCpu(0xe000)]).toEqual([0x22, 0x44]);
		expect([bus.readPhysical(0xd1f9), bus.readPhysical(0xe000)]).toEqual([0x11, 0x33]);
	});

	it("follows 80STORE + PAGE2 on the text and hires pages, over RAMRD", () => {
		bus.writePhysical(0x0400, 0x11);
		bus.writePhysical(0x10400, 0x22);
		bus.writePhysical(0x2000, 0x33);
		bus.writePhysical(0x12000, 0x44);

		bus.store80 = true;
		bus.page2 = true;
		bus.hires = true;
		expect([bus.readAsCpu(0x0400), bus.readAsCpu(0x2000)]).toEqual([0x22, 0x44]);
		bus.page2 = false;
		bus.ramRdAux = true;
		expect([bus.readAsCpu(0x0400), bus.readAsCpu(0x2000)]).toEqual([0x11, 0x33]);
	});

	it("reads banked addresses as physical", () => {
		bus.writePhysical(0x100fa, 0x22);
		expect(bus.readAsCpu(0x100fa)).toBe(0x22);
	});
});

// The soft switches and I/O, read without side effects: the value a read gives where reading only reads, 0 where
// reading acts (installSoftSwitches' peekHandlers). `readPhysical` and `readAsCpu` both read them so.
describe("AppleBus: the soft switches, read without side effects", () => {
	let bus: AppleBus;
	beforeEach(() => {
		vi.stubGlobal("self", { postMessage: () => undefined });
		vi.stubGlobal("performance", { now: () => 0 });
		bus = new AppleBus(new Uint8Array(MEMORY_128K), { slots: { 1: "videocard" } });
		bus.installDevices(devices);
	});

	it("reads BANKSEL ($C073), as the BR virtual register does: the RamWorks banks count from 0, aux is its bank 0", () => {
		expect(bus.lastAuxBank).toBe(1);
		for (const value of [0, 1, 3, 0xff]) {
			bus.write(0xc073, value);
			expect(bus.readPhysical(0xc073)).toBe(0);
			expect(bus.readAsCpu(0xc073)).toBe(0);
			expect(bus.auxMemBank).toBe(1);
		}
	});

	it("maps a RamWorks bank to its linear bank (bank 0 is main)", () => {
		const big = new AppleBus(new Uint8Array(MEMORY_128K + 0x20000), { slots: { 1: "videocard" } });
		big.installDevices(devices);
		big.write(0xc073, 2);
		expect(big.auxMemBank).toBe(3);
		expect(big.readPhysical(0xc073)).toBe(2);
	});

	it("keeps BANKSEL within the aux banks the memory has", () => {
		const big = new AppleBus(new Uint8Array(MEMORY_128K + 0x20000), { slots: { 1: "videocard" } });
		expect(big.lastAuxBank).toBe(3);
		big.selectAuxBank(2);
		expect(big.auxMemBank).toBe(2);
		big.selectAuxBank(0);
		expect(big.auxMemBank).toBe(1);
		big.selectAuxBank(9);
		expect(big.auxMemBank).toBe(3);
	});

	it("reads a status switch's flag ($C01A TEXT), the keyboard latch in bits 0-6", () => {
		bus.pressKey("A", "KeyA");
		bus.text = true;
		expect(bus.readPhysical(0xc01a)).toBe(0x80 | 0x41);
		bus.text = false;
		expect(bus.readAsCpu(0xc01a)).toBe(0x41);
	});

	it("reads 0 at a toggle ($C050 TEXTOFF), and doesn't flip it", () => {
		bus.text = true;
		expect(bus.readPhysical(0xc050)).toBe(0);
		expect(bus.text).toBe(true);
	});

	it("doesn't move the language card ($C080-$C08F)", () => {
		bus.read(0xc080);
		const state = [bus.lcBank2, bus.lcReadRam, bus.lcWriteRam];
		for (let address = 0xc080; address <= 0xc08f; address++) bus.readPhysical(address);
		expect([bus.lcBank2, bus.lcReadRam, bus.lcWriteRam]).toEqual(state);
	});

	it("reads the keyboard's latch ($C000) and AKD ($C010) without taking the key nor clearing the strobe", () => {
		bus.pressKey("A", "KeyA");
		expect(bus.readPhysical(0xc000)).toBe(0x80 | 0x41);
		expect(bus.readPhysical(0xc010)).toBe(0x80 | 0x41);
		expect(bus.getKeyboardState().strobe).toBe(true);
	});

	it("reads a card's data port without moving its address (the video card's DATA)", () => {
		const io = 0xc090; // slot 1
		bus.write(io + VideoCardReg.ADDR_LO, 0x10);
		bus.write(io + VideoCardReg.DATA, 0x5a); // at $10, the address moves on to $11
		bus.write(io + VideoCardReg.ADDR_LO, 0x10);
		expect(bus.readPhysical(io + VideoCardReg.DATA)).toBe(0x5a);
		expect(bus.readPhysical(io + VideoCardReg.ADDR_LO)).toBe(0x10);
		expect(bus.read(io + VideoCardReg.DATA)).toBe(0x5a);
		expect(bus.readPhysical(io + VideoCardReg.ADDR_LO)).toBe(0x11);
	});
});
