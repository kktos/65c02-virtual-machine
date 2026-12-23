// AppleBus.readPhysical / readPhysicalRange / writePhysical: the memory viewer's views of a bank-0 address, aux being
// the bank BANKSEL (BR) selects.
import { beforeAll, beforeEach, describe, expect, it, vi } from "vitest";
import { loadDevices } from "@/virtualmachine/cpu/loaders/device.loader";
import type { LoadedDevice } from "@/types/machine.interface";
import { AppleBus } from "../apple.bus";
import { apple2e } from "../apple.machine";
import { RAM_OFFSET } from "../shared-memory.consts";

let devices: LoadedDevice[] = [];
beforeAll(async () => {
	devices = await loadDevices(apple2e.devices);
});

describe("AppleBus inspector views", () => {
	let bus: AppleBus;
	// Main, then 3 aux banks, each byte its bank number
	const at = (bank: number, address: number) => RAM_OFFSET + bank * 0x10000 + address;
	beforeEach(() => {
		vi.stubGlobal("self", { postMessage: () => undefined });
		vi.stubGlobal("performance", { now: () => 0 });
		bus = new AppleBus(new Uint8Array(RAM_OFFSET + 4 * 0x10000));
		bus.installDevices(devices);
		for (const bank of [0, 1, 2, 3]) bus.memory.fill(0x10 + bank, at(bank, 0), at(bank, 0x10000));
		bus.bank2.fill(0x20);
		bus.auxbank2.fill(0x21);
		bus.lcReadRam = true;
	});

	it("shows main RAM at a bank-0 address by default, and with ramView MAIN", () => {
		bus.selectAuxBank(2);
		expect(bus.readPhysical(0x2000)).toBe(0x10);
		expect(bus.readPhysical(0x2000, { ramView: "MAIN" })).toBe(0x10);
	});

	it("shows the aux bank BR selects with ramView AUX", () => {
		expect(bus.readPhysical(0x2000, { ramView: "AUX" })).toBe(0x11);
		bus.selectAuxBank(2);
		expect(bus.readPhysical(0x2000, { ramView: "AUX" })).toBe(0x12);
		expect(bus.readPhysicalRange(0x0000, 4, { ramView: "AUX" })).toEqual(new Uint8Array(4).fill(0x12));
	});

	it("shows the linear bank the bank view picks, over ramView and lcAux", () => {
		bus.selectAuxBank(2);
		bus.altZp = true;
		expect(bus.readPhysical(0x2000, { bank: "MAIN", ramView: "AUX" })).toBe(0x10);
		expect(bus.readPhysical(0x2000, { bank: "AUX" })).toBe(0x12);
		expect(bus.readPhysical(0xe000, { bank: "MAIN" })).toBe(0x10);
		expect(bus.readPhysical(0xe000, { bank: "AUX" })).toBe(0x12);
		expect(bus.readPhysical(0xd000, { bank: "AUX", lcView: "BANK2" })).toBe(0x12);
		expect(bus.readPhysical(0xd000, { bank: "MAIN", lcView: "BANK2" })).toBe(0x20);
		expect(bus.readPhysical(0xd000, { bank: "AUX", lcView: "ROM" })).toBe(bus.rom[0]);
	});

	it("follows the CPU's bank with bank AUTO (RAMRD, 80STORE, ALTZP)", () => {
		bus.selectAuxBank(2);
		expect(bus.readPhysical(0x2000, { bank: "AUTO" })).toBe(0x10);
		bus.ramRdAux = true;
		expect(bus.readPhysical(0x2000, { bank: "AUTO" })).toBe(0x12);
		expect(bus.readPhysical(0xe000, { bank: "AUTO" })).toBe(0x10);
		bus.altZp = true;
		expect(bus.readPhysical(0xe000, { bank: "AUTO" })).toBe(0x12);
		bus.ramRdAux = false;
		bus.store80 = true;
		bus.page2 = true;
		expect(bus.readPhysical(0x0400, { bank: "AUTO" })).toBe(0x12);
		expect(bus.readPhysical(0x0800, { bank: "AUTO" })).toBe(0x10);
	});

	it("keeps the bank an address has, whatever the view", () => {
		bus.selectAuxBank(2);
		expect(bus.readPhysical(0x3_2000, { ramView: "AUX" })).toBe(0x13);
		expect(bus.readPhysical(0x1_e000, { lcAux: "AUX" })).toBe(0x11);
		expect(bus.readPhysicalRange(0x1_e000, 2, { lcAux: "AUTO" })).toEqual(new Uint8Array([0x11, 0x11]));
	});

	it("shows the language card of the BR bank with lcAux AUX, or AUTO and ALTZP", () => {
		bus.selectAuxBank(3);
		expect(bus.readPhysical(0xe000, { lcAux: "AUX" })).toBe(0x13);
		expect(bus.readPhysical(0xe000, { lcAux: "AUTO" })).toBe(0x10);
		bus.altZp = true;
		expect(bus.readPhysical(0xe000, { lcAux: "AUTO" })).toBe(0x13);
		expect(bus.readPhysical(0xe000, { lcAux: "MAIN" })).toBe(0x10);
		// Bank 3's own LC bank 2, in its $C000-$CFFF
		expect(bus.readPhysical(0xd000, { lcView: "BANK2", lcAux: "AUTO" })).toBe(0x13);
		expect(bus.readPhysical(0x1_d000, { lcView: "BANK2" })).toBe(0x21);
		expect(bus.readPhysical(0x9_d000, { lcView: "BANK2" })).toBe(0);
	});

	it("reads a range as byte by byte, across RAM, I/O and the language card", () => {
		bus.selectAuxBank(2);
		bus.lcBank2 = true;
		for (const view of [{}, { ramView: "AUX", lcAux: "AUX" }, { lcView: "ROM" }] as const) {
			const range = bus.readPhysicalRange(0xbff0, 0x2020, view);
			const bytes = Array.from({ length: 0x2020 }, (_, i) => bus.readPhysical(0xbff0 + i, view));
			expect(Array.from(range)).toEqual(bytes);
		}
	});

	it("writes where it reads", () => {
		bus.selectAuxBank(2);
		bus.writePhysical(0x2000, 0xaa, { ramView: "AUX" });
		expect(bus.memory[at(2, 0x2000)]).toBe(0xaa);
		expect(bus.memory[at(1, 0x2000)]).toBe(0x11);
		bus.writePhysical(0xe000, 0xbb, { lcAux: "AUX" });
		expect(bus.memory[at(2, 0xe000)]).toBe(0xbb);
		bus.writePhysical(0x3_e000, 0xcc, { lcView: "BANK2" });
		expect(bus.memory[at(3, 0xe000)]).toBe(0xcc);
	});
});

describe("AppleBus CPU access to aux", () => {
	let bus: AppleBus;
	const at = (bank: number, address: number) => RAM_OFFSET + bank * 0x10000 + address;
	beforeEach(() => {
		vi.stubGlobal("self", { postMessage: () => undefined });
		vi.stubGlobal("performance", { now: () => 0 });
		bus = new AppleBus(new Uint8Array(RAM_OFFSET + 4 * 0x10000));
		bus.installDevices(devices);
		for (const bank of [0, 1, 2, 3]) bus.memory.fill(0x10 + bank, at(bank, 0), at(bank, 0x10000));
		bus.selectAuxBank(2);
	});

	it("reads and writes the aux bank BR selects (RAMRD / RAMWRT)", () => {
		bus.ramRdAux = true;
		bus.ramWrAux = true;
		expect(bus.read(0x2000)).toBe(0x12);
		bus.write(0x2000, 0xaa);
		expect(bus.memory[at(2, 0x2000)]).toBe(0xaa);
		expect(bus.memory[at(1, 0x2000)]).toBe(0x11);
	});

	it("puts the zero page, the stack and the language card in the BR bank (ALTZP)", () => {
		bus.altZp = true;
		bus.lcReadRam = true;
		bus.lcWriteRam = true;
		expect(bus.read(0x0080)).toBe(0x12);
		expect(bus.read(0xe000)).toBe(0x12);
		bus.write(0x01ff, 0xbb);
		bus.write(0xe000, 0xcc);
		expect(bus.memory[at(2, 0x01ff)]).toBe(0xbb);
		expect(bus.memory[at(2, 0xe000)]).toBe(0xcc);
		expect(bus.getBank(0x0080)).toBe(2);
	});

	it("gives each aux bank its own language card bank 2", () => {
		bus.altZp = true;
		bus.lcReadRam = true;
		bus.lcWriteRam = true;
		bus.lcBank2 = true;
		bus.selectAuxBank(1);
		bus.write(0xd000, 0xa1);
		bus.selectAuxBank(3);
		bus.write(0xd000, 0xa3);
		expect(bus.read(0xd000)).toBe(0xa3);
		bus.selectAuxBank(2);
		expect(bus.read(0xd000)).toBe(0x12); // untouched: its $C000-$CFFF fill
		bus.selectAuxBank(1);
		expect(bus.read(0xd000)).toBe(0xa1);
		expect(bus.memory[at(3, 0xc000)]).toBe(0xa3);
		expect(bus.readPhysical(0x3_d000, { lcView: "BANK2" })).toBe(0xa3);
		bus.reset();
		expect(bus.auxbank2[0]).toBe(0xa1);
	});
});
