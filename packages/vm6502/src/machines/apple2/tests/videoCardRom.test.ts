// The video card's ROM: what identifies it in its slot, and its code run by the CPU (PR#n / IN#n, the console's
// output, the Pascal entries). And what it sees on the bus: the //e's mode switches, the text page.
import { beforeAll, beforeEach, describe, expect, it, vi } from "vitest";
import { parseHexData } from "@/lib/array.utils";
import { initCPU, setRunning, stepInstruction } from "@/virtualmachine/cpu/cpu.65c02";
import {
	FLAG_C_MASK,
	MEMORY_OFFSET,
	REG_A_OFFSET,
	REG_PC_OFFSET,
	REG_SP_OFFSET,
	REG_STATUS_OFFSET,
	REG_X_OFFSET,
	REG_Y_OFFSET,
	STACK_METADATA_OFFSET,
} from "@/virtualmachine/cpu/shared-memory";
import { loadDevices } from "@/virtualmachine/cpu/loaders/device.loader";
import type { LoadedDevice } from "@/types/machine.interface";
import { AppleBus } from "../apple.bus";
import { apple2e } from "../apple.machine";
import {
	VIDEOCARD_ID,
	VIDEOCARD_ID_OFFSET,
	VIDEOCARD_PASCAL_ID,
	VIDEOCARD_VERSION,
	VIDEOCARD_VERSION_OFFSET,
	BITMAP_WIDTH,
	COLOUR_PLANE_BG,
	CONSOLE_PLANE,
	VideoCard,
	VideoCardMode,
	VideoCardReg,
} from "../slots/videocard/video.card";

const SLOT = 1;
const CN = 0xc000 + SLOT * 0x100;
const COUT1 = 0xfdf0;
const KEYIN = 0xfd1b;

let devices: LoadedDevice[] = [];
beforeAll(async () => {
	devices = await loadDevices(apple2e.devices);
});

describe("VideoCard: its ROM", () => {
	let bus: AppleBus;
	let regs: DataView;

	const pc = () => regs.getUint16(REG_PC_OFFSET, true);
	const word = (address: number) => bus.read(address) | (bus.read(address + 1) << 8);
	/** Steps until PC is one of `stops` (or gives up: a scroll takes thousands) */
	const runTo = (...stops: number[]) => {
		for (let i = 0; i < 100000 && !stops.includes(pc()); i++) stepInstruction();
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
		// The //e's ROMs: the console goes on through COUT1, $C307 and the internal firmware
		for (const c of apple2e.memory.chunks ?? [])
			bus.load(c.addr, typeof c.data === "string" ? parseHexData(c.data) : (c.data as Uint8Array), c.bank, c.tag);
		bus.setRegistersView(regs);
		bus.installDevices(devices);
		initCPU(bus, regs, null, memory, new Uint8Array(buffer, STACK_METADATA_OFFSET, 256));
		setRunning(false);
	};

	beforeEach(() => {
		vi.stubGlobal("self", { postMessage: () => undefined });
		vi.stubGlobal("performance", { now: () => 0 });
		makeMachine({ [SLOT]: "videocard" });
		// MODE as the //e's RESET leaves it: the 80-column firmware inactive
		bus.write(0x4fb, 0xff);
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

	it("PR#n: the console initialised (a plane in the //e's colours, the text watched), CSW at $Cn07, KSW at $Cn05, on to COUT1", () => {
		const card = bus.slots[SLOT] as VideoCard;
		card.appleColours = { fg: 13, bg: 2 };
		setHooks(CN, KEYIN);
		regs.setUint8(REG_A_OFFSET, 0xc1);
		call(CN);
		expect(runTo(COUT1, KEYIN)).toBe(COUT1);
		expect(regs.getUint8(REG_A_OFFSET)).toBe(0xc1);
		expect([word(0x36), word(0x38)]).toEqual([CN + 7, CN + 5]);
		expect(card.console).toMatchObject({ fg: 13, bg: 2, tracking: true });
		expect(card.watchingText).toBe(true);
		const plane = CONSOLE_PLANE + 23 * BITMAP_WIDTH;
		expect([
			card.vram[CONSOLE_PLANE],
			card.vram[plane + 79],
			card.vram[plane + 80],
			card.vram[plane + 159],
		]).toEqual([13, 13, 2, 2]);
		card.tick(card.nextEvent());
		expect(card.coloursAddress).toBe(CONSOLE_PLANE);
	});

	it("PR#n with a plane already set: kept, as is the pen; the text watched", () => {
		const card = bus.slots[SLOT] as VideoCard;
		card.setColours(0x100, false);
		card.console.fg = 9;
		card.vram[0x100] = 77;
		setHooks(CN, KEYIN);
		call(CN);
		runTo(COUT1, KEYIN);
		expect([card.console.fg, card.vram[0x100], card.watchingText]).toEqual([9, 77, true]);
		card.tick(card.nextEvent());
		expect(card.coloursAddress).toBe(0x100);
	});

	it("$Cn07: the colour codes taken (back to the caller, the pen set); another character on to COUT1", () => {
		const card = bus.slots[SLOT] as VideoCard;
		setHooks(CN + 7, KEYIN);
		const send = (char: number) => {
			regs.setUint8(REG_A_OFFSET, char);
			call(CN + 7);
			return runTo(0x0303, COUT1, 0xc307);
		};
		expect(send(0x86)).toBe(0x0303); // Ctrl-F
		expect(send(0xc3)).toBe(0x0303); // C
		expect(send(0x82)).toBe(0x0303); // Ctrl-B
		expect(send(0xb6)).toBe(0x0303); // 6
		expect([card.console.fg, card.console.bg]).toEqual([12, 6]);
		expect(send(0xc1)).toBe(COUT1);
		expect(regs.getUint8(REG_A_OFFSET)).toBe(0xc1);
		// Not a digit after the code: the code dropped, the character printed
		expect(send(0x86)).toBe(0x0303);
		expect(send(0xc7)).toBe(COUT1);
		expect(card.console.fg).toBe(12);
	});

	it("$Cn07: the 80-column firmware active (MODE's bits $D6 clear), on to $C307", () => {
		setHooks(CN + 7, 0xc305);
		bus.write(0x4fb, 0x09);
		regs.setUint8(REG_A_OFFSET, 0xc1);
		call(CN + 7);
		expect(runTo(0x0303, COUT1, 0xc307)).toBe(0xc307);
		expect(regs.getUint8(REG_A_OFFSET)).toBe(0xc1);
		bus.write(0x4fb, 0xff);
		call(CN + 7);
		expect(runTo(0x0303, COUT1, 0xc307)).toBe(COUT1);
	});

	describe("$Cn05, the input entry", () => {
		const card = () => bus.slots[SLOT] as VideoCard;
		/** RDKEY's call: the cursor at $0405 (row 0, col 5), A the character under it, the cell flashing */
		const rdkey = () => {
			bus.write(0x24, 5);
			bus.write(0x28, 0x00);
			bus.write(0x29, 0x04);
			bus.write(0x405, 0x41); // A, flashing
			bus.write(0x4e, 0xff);
			bus.write(0x4f, 0x12);
			regs.setUint8(REG_A_OFFSET, 0xc1);
			call(CN + 5);
		};
		/** Steps `n` instructions (the wait loop's) */
		const steps = (n: number) => {
			for (let i = 0; i < n; i++) stepInstruction();
		};

		it("40 columns: the card's cursor at BASL + CH while the key is waited for (RNDL / RNDH counting)", () => {
			rdkey();
			steps(200);
			expect(pc()).toBeGreaterThanOrEqual(CN + 0x70);
			expect(card().console).toMatchObject({ cursor: 0x405, cursorChar: 0xc1 });
			expect(bus.read(0x4f)).toBe(0x13);
			bus.pressKey("B", "KeyB");
			expect(runTo(0x0303)).toBe(0x0303);
			expect(card().console.cursor).toBe(-1);
			expect(regs.getUint8(REG_A_OFFSET)).toBe(0xc2);
			expect(regs.getUint8(REG_Y_OFFSET)).toBe(5);
			expect(bus.read(0x405)).toBe(0xc1); // the character back
			expect(bus.read(0xc000) & 0x80).toBe(0); // the strobe cleared
		});

		it("the character put back keeps its cell's colours", () => {
			const c = card();
			c.setColours(CONSOLE_PLANE, true);
			rdkey();
			c.vram[CONSOLE_PLANE + 5] = 9;
			c.console.fg = 4;
			bus.pressKey("B", "KeyB");
			runTo(0x0303);
			expect(c.vram[CONSOLE_PLANE + 5]).toBe(9);
		});

		it("80 columns (80VID): on to KEYIN, the 80-column firmware's cursor", () => {
			bus.write(0xc00d, 0); // 80VID on
			rdkey();
			expect(runTo(COUT1, KEYIN)).toBe(KEYIN);
			expect(card().console.cursor).toBe(-1);
		});
	});

	describe("the line input, the firmware ($C800-$CFFF): the //e's GETLN, 40 columns", () => {
		const GETLN = 0xfd6a;
		const card = () => bus.slots[SLOT] as VideoCard;
		/** The firmware's key wait (LDA KBD), found in its ROM */
		let waitAt = 0;
		/** Steps until the firmware waits for a key, none queued (or back at the caller) */
		const settle = () => {
			for (let i = 0; i < 400000; i++) {
				if (pc() === 0x0303) return;
				if (pc() === waitAt && bus.getKeyboardState().queued === 0 && !(bus.read(0xc000) & 0x80)) return;
				stepInstruction();
			}
			throw new Error("no key wait");
		};
		const type = (text: string) => {
			bus.typeText(text);
			settle();
		};
		/** Open-Apple held, `key` typed */
		const openApple = (key: string) => {
			bus.pressKey("Alt", "AltLeft");
			type(key);
			bus.releaseKey("Alt", "AltLeft");
		};
		/** The line GETLN returned ($200, X long), the screen's row 0 */
		const result = () => {
			expect(pc()).toBe(0x0303);
			const x = regs.getUint8(REG_X_OFFSET);
			const text = (from: number, length: number) =>
				Array.from({ length }, (_, i) => String.fromCharCode(bus.read(from + i) & 0x7f)).join("");
			return { line: text(0x200, x), screen: text(0x400, 40).trimEnd() };
		};

		beforeEach(() => {
			const rom = Array.from({ length: 0x800 }, (_, i) => card().readExpansion(i));
			waitAt = 0xc800 + rom.findIndex((byte, i) => byte === 0xad && rom[i + 1] === 0x00 && rom[i + 2] === 0xc0);
			bus.setKeyDelay(0);
			card().appleColours = { fg: 15, bg: 0 };
			setHooks(CN, KEYIN);
			call(CN);
			runTo(COUT1);
			setHooks(CN + 7, CN + 5);
			// The full screen, the cursor at the top left, the prompt `]`
			[0, 40, 0, 24, 0, 0].forEach((byte, i) => bus.write(0x20 + i, byte));
			bus.write(0x28, 0x00);
			bus.write(0x29, 0x04);
			bus.write(0x32, 0xff);
			bus.write(0x33, 0xdd);
			for (let i = 0; i < 80; i++) bus.write(0x400 + (i < 40 ? i : 0x80 + i - 40), 0xa0);
			call(GETLN);
			settle();
		});

		it("found: the firmware's code, its key wait", () => {
			expect(waitAt).toBeGreaterThan(0xc800);
			expect(card().console.cursor).toBe(0x401);
		});

		it("replace mode at first: a character typed over; Return inside the line keeps its end", () => {
			type("HELLO\b\bJ\r");
			expect(result()).toEqual({ line: "HELJO", screen: "]HELJO" });
		});

		it("insert mode (Open-Apple-E): the rest moved right, on screen too; again: replace", () => {
			openApple("e");
			expect(card().console.insert).toBe(true);
			type("HELLO\b\b\bXY");
			expect(card().console.insert).toBe(true);
			openApple("E");
			expect(card().console.insert).toBe(false);
			type("Z\r");
			expect(result()).toEqual({ line: "HEXYZLO", screen: "]HEXYZLO" });
		});

		it("insert mode at the line's end: added, as in replace mode", () => {
			openApple("e");
			type("AB\bC\r");
			expect(result()).toEqual({ line: "ACB", screen: "]ACB" });
		});

		it("← at the line's start: nothing (GETLN would start a new line)", () => {
			type("AB\b\b\b\bC\r");
			expect(result()).toEqual({ line: "CB", screen: "]CB" });
		});

		it("Ctrl-D (the host's Delete), insert mode: the character under the cursor taken out, the rest moved left", () => {
			openApple("e");
			type("HELLO\b\b\b\x04");
			expect(bus.read(0x400 + 4)).toBe(0xcf); // ]HELO: O at col 4, its old place blank
			expect(bus.read(0x400 + 5)).toBe(0xa0);
			type("\x04\r");
			expect(result()).toEqual({ line: "HEO", screen: "]HEO" });
		});

		it("DELETE (the host's Backspace), insert mode: the character left of the cursor out; at the line's start, nothing", () => {
			openApple("e");
			type("HELLO\b\x7f");
			expect(bus.read(0x400 + 4)).toBe(0xcf); // ]HELO: O at col 4, the cursor on it
			expect(bus.read(0x400 + 5)).toBe(0xa0);
			expect(card().console.cursor).toBe(0x404);
			type("\x7f\x7f\x7f\x7f\x7f\r"); // L, E, H out, then nothing
			expect(result()).toEqual({ line: "O", screen: "]O" });
		});

		it("replace mode: DELETE a ←, Ctrl-D nothing", () => {
			type("HELLO\x7f\x7f\x04X\r");
			expect(result()).toEqual({ line: "HELXO", screen: "]HELXO" });
		});

		it("→ copies from the screen, as GETLN does (the //e's escape editing)", () => {
			for (let i = 0; i < 5; i++) bus.write(0x403 + i, 0xc1 + i); // ABCDE after ]XY
			type("XY\x15\x15\r");
			expect(result()).toEqual({ line: "XYAB", screen: "]XYAB" }); // Return: GETLN clears the rest of the row
		});

		it("a line wrapping on the next row: inserted into, the rest moved on both rows", () => {
			openApple("e");
			type(`${"A".repeat(38)}BCDE`);
			type(`${"\b".repeat(6)}X\r`);
			const { line } = result();
			expect(line).toBe(`${"A".repeat(36)}XAABCDE`);
			expect(bus.read(0x480 + 3)).toBe(0xc5); // E, row 1 col 3
		});

		it("another read (not GETLN's): the key as it is, Open-Apple-E too", () => {
			call(CN + 5);
			regs.setUint8(REG_A_OFFSET, 0xa0);
			settle();
			bus.pressKey("Alt", "AltLeft");
			type("e");
			expect(pc()).toBe(0x0303);
			expect(regs.getUint8(REG_A_OFFSET)).toBe(0xe5);
			expect(card().console.insert).toBe(false);
		});
	});

	describe("the console printing through the //e's ROM, 40 columns", () => {
		/** The text window, the full screen; the cursor at (row, col) */
		const at = (row: number, col: number) => {
			[0, 40, 0, 24, col, row].forEach((byte, i) => bus.write(0x20 + i, byte));
			const base = 0x400 + (row & 7) * 0x80 + (row >> 3) * 40;
			bus.write(0x28, base & 0xff);
			bus.write(0x29, base >> 8);
			bus.write(0x32, 0xff); // INVFLG: normal
		};
		/** The characters through COUT ($Cn07 in CSW), each until back at the caller */
		const print = (...chars: number[]) => {
			for (const char of chars) {
				regs.setUint8(REG_A_OFFSET, char);
				call(CN + 7);
				expect(runTo(0x0303)).toBe(0x0303);
			}
		};
		const colours = (card: VideoCard, row: number, col: number) => {
			const cell = CONSOLE_PLANE + row * BITMAP_WIDTH + col;
			return [card.vram[cell], card.vram[cell + COLOUR_PLANE_BG]];
		};
		const init = () => {
			const card = bus.slots[SLOT] as VideoCard;
			card.appleColours = { fg: 15, bg: 0 };
			setHooks(CN, KEYIN);
			call(CN);
			runTo(COUT1);
			setHooks(CN + 7, KEYIN);
			return card;
		};

		it("a character in the pen's colours; the pen changed, the next in its own", () => {
			const card = init();
			at(0, 0);
			print(0xc1, 0x86, 0xc3, 0x82, 0xb2, 0xc2);
			expect([bus.read(0x400), bus.read(0x401)]).toEqual([0xc1, 0xc2]);
			expect(colours(card, 0, 0)).toEqual([15, 0]);
			expect(colours(card, 0, 1)).toEqual([12, 2]);
		});

		it("a scroll (a return on the last row): the colours move up with the text; the new row in the pen's", () => {
			const card = init();
			at(1, 5);
			print(0x86, 0xb9, 0x82, 0xb6, 0xc1); // A, 9 on 6, at row 1, col 5
			print(0x86, 0xc6, 0x82, 0xb0); // the pen back to white on black
			at(23, 0);
			bus.write(0x7d0 + 39, 0xa0);
			print(0x8d);
			expect(bus.read(0x400 + 5)).toBe(0xc1);
			expect(colours(card, 0, 5)).toEqual([9, 6]);
			expect(colours(card, 1, 5)).toEqual([15, 0]);
			expect(colours(card, 23, 5)).toEqual([15, 0]);
		});
	});

	it("the text page watched while tracking only: main memory in 40 columns; 80, aux the even columns", () => {
		const card = bus.slots[SLOT] as VideoCard;
		const fgAt = (row: number, col: number) => card.vram[CONSOLE_PLANE + row * BITMAP_WIDTH + col];
		card.setColours(CONSOLE_PLANE, false);
		card.console.fg = 4;
		bus.write(0x400, 0xc1);
		expect(fgAt(0, 0)).toBe(0);
		card.setColours(CONSOLE_PLANE, true);
		bus.write(0x480, 0xc1); // row 1, col 0
		bus.write(0x7f8, 0xc1); // a screen hole: no cell
		expect(fgAt(1, 0)).toBe(4);
		bus.write(0xc00d, 0); // 80COL on
		bus.write(0xc001, 0); // 80STORE on
		bus.read(0xc055); // PAGE2: aux
		card.console.fg = 5;
		bus.write(0x401, 0xc1); // aux: col 2
		bus.read(0xc054);
		card.console.fg = 6;
		bus.write(0x401, 0xc1); // main: col 3
		expect([fgAt(0, 2), fgAt(0, 3)]).toEqual([5, 6]);
	});

	it("the debugger's reads (readAsCpu) not seen: no copy from them", () => {
		const card = bus.slots[SLOT] as VideoCard;
		const cellAt = (row: number) => card.vram[CONSOLE_PLANE + row * BITMAP_WIDTH];
		card.setColours(CONSOLE_PLANE, true);
		card.console.fg = 9;
		bus.write(0x480, 0xc1); // row 1: 9
		card.console.fg = 4;
		bus.readAsCpu(0x480);
		bus.write(0x400, 0xc1); // row 0: the pen's, not row 1's
		expect([cellAt(0), cellAt(1)]).toEqual([4, 9]);
		bus.read(0x480);
		bus.write(0x400, 0xc1); // the CPU's read: copied
		expect(cellAt(0)).toBe(9);
	});

	it("IN#n: KSW at $Cn05, on to the input; the console not initialised", () => {
		setHooks(COUT1, CN);
		call(CN);
		expect(runTo(COUT1, KEYIN, CN + 0x70)).toBe(CN + 0x70);
		expect([word(0x36), word(0x38)]).toEqual([COUT1, CN + 5]);
		expect((bus.slots[SLOT] as VideoCard).watchingText).toBe(false);
	});

	it("PR#n again, KSW at $Cn05 (not $Cn00): PR#n's", () => {
		setHooks(CN, CN + 5);
		call(CN);
		expect(runTo(COUT1, KEYIN)).toBe(COUT1);
		expect((bus.slots[SLOT] as VideoCard).watchingText).toBe(true);
	});

	it("DOS's hooks in place (Applesoft's own PR#, a lowercase pr#1): PR#n's, CSW at $Cn07, DOS's input hook kept", () => {
		setHooks(0x9ebd, 0x9e81);
		regs.setUint8(REG_A_OFFSET, 0xc1);
		call(CN);
		expect(runTo(COUT1, KEYIN)).toBe(COUT1);
		expect(regs.getUint8(REG_A_OFFSET)).toBe(0xc1);
		expect([word(0x36), word(0x38)]).toEqual([CN + 7, 0x9e81]);
	});

	it("PR#n after PR#3: the 80-column firmware's input ($C305) taken", () => {
		setHooks(CN, 0xc305);
		call(CN);
		runTo(COUT1, KEYIN);
		expect(word(0x38)).toBe(CN + 5);
	});

	describe("docs/apple2/VIDEOCARD.md's findCard (assembled at $0800)", () => {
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
