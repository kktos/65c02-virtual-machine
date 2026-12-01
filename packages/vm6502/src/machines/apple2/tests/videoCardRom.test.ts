// The video card's ROM: what identifies it in its slot, and its code run by the CPU (PR#n / IN#n, the Pascal entries).
// And what it sees on the bus: the //e's mode switches.
import { beforeEach, describe, expect, it, vi } from "vitest";
import { initCPU, setRunning, stepInstruction } from "@/virtualmachine/cpu/cpu.65c02";
import {
	FLAG_C_MASK,
	MEMORY_OFFSET,
	REG_A_OFFSET,
	REG_PC_OFFSET,
	REG_SP_OFFSET,
	REG_STATUS_OFFSET,
	REG_X_OFFSET,
	STACK_METADATA_OFFSET,
} from "@/virtualmachine/cpu/shared-memory";
import { AppleBus } from "../apple.bus";
import { apple2e } from "../apple.machine";
import {
	VIDEOCARD_ID,
	VIDEOCARD_ID_OFFSET,
	VIDEOCARD_PASCAL_ID,
	VIDEOCARD_VERSION,
	VIDEOCARD_VERSION_OFFSET,
	VideoCard,
	VideoCardMode,
	VideoCardReg,
} from "../slots/videocard/video.card";

const SLOT = 1;
const CN = 0xc000 + SLOT * 0x100;
const COUT1 = 0xfdf0;
const KEYIN = 0xfd1b;

describe("VideoCard: its ROM", () => {
	let bus: AppleBus;
	let regs: DataView;

	const pc = () => regs.getUint16(REG_PC_OFFSET, true);
	const word = (address: number) => bus.read(address) | (bus.read(address + 1) << 8);
	/** Steps until PC is one of `stops` (or gives up) */
	const runTo = (...stops: number[]) => {
		for (let i = 0; i < 1000 && !stops.includes(pc()); i++) stepInstruction();
		return pc();
	};
	/** A call from $0300: its return address on the stack, as a JSR pushes it */
	const call = (address: number) => {
		bus.write(0x1ff, 0x03);
		bus.write(0x1fe, 0x02);
		regs.setUint8(REG_STATUS_OFFSET, 0);
		regs.setUint8(REG_SP_OFFSET, 0xfd);
		regs.setUint16(REG_PC_OFFSET, address, true);
	};
	const setHooks = (csw: number, ksw: number) => {
		[csw & 0xff, csw >> 8, ksw & 0xff, ksw >> 8].forEach((byte, i) => bus.write(0x36 + i, byte));
	};

	const makeMachine = (slots: Record<number, string>) => {
		const size = apple2e.memory.size;
		const buffer = new SharedArrayBuffer(MEMORY_OFFSET + size);
		regs = new DataView(buffer, 0, MEMORY_OFFSET);
		const memory = new Uint8Array(buffer, MEMORY_OFFSET, size);
		bus = new AppleBus(memory, { slots });
		bus.setRegistersView(regs);
		initCPU(bus, regs, null, memory, new Uint8Array(buffer, STACK_METADATA_OFFSET, 256));
		setRunning(false);
	};

	beforeEach(() => {
		vi.stubGlobal("self", { postMessage: () => undefined });
		vi.stubGlobal("performance", { now: () => 0 });
		makeMachine({ [SLOT]: "videocard" });
	});

	it("the Pascal 1.1 signature, its device signature (class $A, ID 1), its own ID and version", () => {
		expect(bus.slots[SLOT]).toBeInstanceOf(VideoCard);
		expect([0x05, 0x07, 0x0b, 0x0c].map((i) => bus.read(CN + i))).toEqual([0x38, 0x18, 0x01, VIDEOCARD_PASCAL_ID]);
		expect(VIDEOCARD_PASCAL_ID).toBe(0xa1);
		expect([0, 1].map((i) => bus.read(CN + VIDEOCARD_ID_OFFSET + i))).toEqual(VIDEOCARD_ID);
		expect(String.fromCharCode(...VIDEOCARD_ID)).toBe("VC");
		expect(bus.read(CN + VIDEOCARD_VERSION_OFFSET)).toBe(VIDEOCARD_VERSION);
	});

	it("the debugger sees it too (the bus's slot ROM space)", () => {
		expect(bus.readAsCpu(CN + 0x0c)).toBe(VIDEOCARD_PASCAL_ID);
		expect(bus.readAsCpu(CN + VIDEOCARD_ID_OFFSET)).toBe(0x56);
	});

	it("not a disk controller to the autostart ROM or ProDOS ($Cn01 = $20, $Cn03 = $00, $Cn05 = $03)", () => {
		expect([0x01, 0x03, 0x05].map((i) => bus.read(CN + i))).not.toEqual([0x20, 0x00, 0x03]);
	});

	it("its Pascal entry points return IORESULT 3 (illegal I/O request) in X", () => {
		for (const entry of [0x0d, 0x0e, 0x0f, 0x10]) {
			regs.setUint8(REG_X_OFFSET, 0);
			call(CN + bus.read(CN + entry));
			expect(runTo(0x0303)).toBe(0x0303);
			expect(regs.getUint8(REG_X_OFFSET)).toBe(3);
		}
	});

	it("PR#n: CSW given back to COUT1, which prints the character", () => {
		setHooks(CN, KEYIN);
		regs.setUint8(REG_A_OFFSET, 0xc1);
		call(CN);
		expect(runTo(COUT1, KEYIN)).toBe(COUT1);
		expect(regs.getUint8(REG_A_OFFSET)).toBe(0xc1);
		expect([word(0x36), word(0x38)]).toEqual([COUT1, KEYIN]);
	});

	it("IN#n: KSW given back to KEYIN, which reads the key", () => {
		setHooks(COUT1, CN);
		call(CN);
		expect(runTo(COUT1, KEYIN)).toBe(KEYIN);
		expect([word(0x36), word(0x38)]).toEqual([COUT1, KEYIN]);
	});

	it("through DOS's vectors (neither hook at it): the character printed, the hooks left alone", () => {
		setHooks(0x9ebd, 0x9e81);
		regs.setUint8(REG_A_OFFSET, 0xc1);
		call(CN);
		expect(runTo(COUT1, KEYIN)).toBe(COUT1);
		expect(regs.getUint8(REG_A_OFFSET)).toBe(0xc1);
		expect([word(0x36), word(0x38)]).toEqual([0x9ebd, 0x9e81]);
	});

	describe("docs/VIDEOCARD.md's findCard (assembled at $0800)", () => {
		// oxfmt-ignore
		const FIND_CARD = [
			0xad, 0x15, 0xc0, 0x48, 0x8d, 0x06, 0xc0, 0x20, 0x11, 0x08, 0x68, 0x10, 0x03, 0x8d, 0x07, 0xc0,
			0x60,
			0xa2, 0x07, 0x8a, 0x09, 0xc0, 0x85, 0x07, 0xa9, 0x00, 0x85, 0x06, 0xa0, 0x05, 0x84, 0x08, 0xb9,
			0x37, 0x08, 0xa8, 0xb1, 0x06, 0xa4, 0x08, 0xd9, 0x3d, 0x08, 0xd0, 0x05, 0x88, 0x10, 0xee, 0x18,
			0x60, 0xca, 0xd0, 0xde, 0x38, 0x60, 0x05, 0x07, 0x0b, 0x0c, 0xf0, 0xf1, 0x38, 0x18, 0x01, 0xa1,
			0x56, 0x43,
		];
		/** INTCXROM: the internal ROM at $C100-$CFFF */
		const intCxRom = () => (bus.read(0xc015) & 0x80) !== 0;
		/** Its result: the slot, or null (carry set) */
		const findCard = () => {
			FIND_CARD.forEach((byte, i) => bus.write(0x0800 + i, byte));
			call(0x0800);
			expect(runTo(0x0303)).toBe(0x0303);
			return regs.getUint8(REG_STATUS_OFFSET) & FLAG_C_MASK ? null : regs.getUint8(REG_X_OFFSET);
		};

		it("the card's slot", () => {
			expect(findCard()).toBe(SLOT);
		});

		it("not the mouse card (the Pascal signature too, class 2), the card past it", () => {
			makeMachine({ 4: "mouse", 2: "videocard", 5: "smartport", 7: "mockingboard" });
			expect(findCard()).toBe(2);
		});

		it("INTCXROM on (the 80-column firmware interrupted): the card found, then INTCXROM back on", () => {
			bus.write(0xc007, 0);
			expect(intCxRom()).toBe(true);
			expect(findCard()).toBe(SLOT);
			expect(intCxRom()).toBe(true);
		});

		it("INTCXROM off: left off", () => {
			expect(intCxRom()).toBe(false);
			expect(findCard()).toBe(SLOT);
			expect(intCxRom()).toBe(false);
		});

		it("none: carry set", () => {
			makeMachine({ 4: "mouse", 5: "smartport" });
			expect(findCard()).toBeNull();
		});
	});

	it("its code in its own slot's space, whatever the slot", () => {
		const card = new VideoCard(6);
		expect(card.readRom(0x02)).toBe(0xc6); // JMP $C615
		expect(card.readRom(0x0c)).toBe(VIDEOCARD_PASCAL_ID);
	});

	it("the //e's mode switches, read or written, put it back in the //e's modes; MIXED and PAGE2 don't", () => {
		const card = bus.slots[SLOT] as VideoCard;
		const io = 0xc080 + SLOT * 0x10 + VideoCardReg.MODE;
		const bitmapAfter = (access: () => void) => {
			bus.write(io, VideoCardMode.BITMAP_320X200X8);
			access();
			return card.mode === VideoCardMode.BITMAP_320X200X8;
		};
		for (const address of [0xc050, 0xc051, 0xc056, 0xc057]) {
			expect(bitmapAfter(() => bus.read(address))).toBe(false);
			expect(bitmapAfter(() => bus.write(address, 0))).toBe(false);
		}
		for (const address of [0xc052, 0xc053, 0xc054, 0xc055]) expect(bitmapAfter(() => bus.read(address))).toBe(true);
		// The //e's switch still set
		bus.read(0xc050);
		expect(bus.read(0xc01a) & 0x80).toBe(0);
		bus.read(0xc051);
		expect(bus.read(0xc01a) & 0x80).toBe(0x80);
	});
});
