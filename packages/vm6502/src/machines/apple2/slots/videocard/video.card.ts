// A video card: its own output, which the monitor can be plugged into (the monitor selector, see AppleVideo).
// Its modes: the //e's (their text drawn by the card, in its 8x8 font, the others by the motherboard's picture) or
// its own 320x200x8, a byte per pixel in its own memory (VRAM, 256K, the bitmap at its start), through its 256-colour
// palette. The //e's text in its ROM's font or in one in the VRAM (FONT, video.card.font.ts). The 6502 drives it through its registers (video.card.regs.ts, docs/apple2/VIDEOCARD.md) and its command lists in
// the //e's memory, read by DMA (video.card.commands.ts). Its own frame, timed in the bus clock's cycles: a VBL flag and
// interrupt, the display start, the font and the palette's cycling taking effect at the VBL (video.card.display.ts). Its
// hardware sprites over the bitmap, set at the VBL too, their collisions found there (video.card.sprites.ts). Its
// ROM only identifies it (video.card.rom.ts). The //e's text's colours: the //e's or a colour plane in the VRAM, a
// foreground and a background a cell (COLOURS, video.card.text.ts), taken at the VBL too. Its console: PR#n hooks
// its ROM in front of the //e's firmware, the card takes the colour codes and colours what is written to the text
// page (video.card.console.ts); its input, the 40-column cursor drawn by the card, blinking at the frame's pace.

import type { IBus } from "@/types/bus.interface";
import type { ApplePicture, PictureContext } from "../../video/picture";
import type { ISlotCard } from "../slotcard.interface";
import type { VideoCardInfo } from "./video.card.info";
import { VideoCardPicture } from "./video.card.picture";
import {
	VIDEOCARD_CHAR_OFFSET,
	VIDEOCARD_CURSOR_OFF_OFFSET,
	VIDEOCARD_CURSOR_ON_OFFSET,
	VIDEOCARD_INIT_OFFSET,
	VIDEOCARD_INSERT_OFFSET,
	VIDEOCARD_TAKEN_OFFSET,
	writeVideoCardFirmware,
	writeVideoCardRom,
} from "./video.card.rom";
import { CONSOLE_PLANE, consoleChar, type ConsoleState, initialConsole, TextWatcher } from "./video.card.console";
import { BITMAP_WIDTH, defaultVideoCardPalette, VideoCardMode } from "./video.card.modes";
import { type CommandTarget, runCommandList, VRAM_ROWS } from "./video.card.commands";
import {
	CYCLE_RANGES,
	CYCLES_PER_FRAME,
	type CycleRange,
	rotatePalette,
	stoppedRange,
	VBL_ACTIVE,
	VBL_IRQ_ENABLED,
	VBL_IRQ_PENDING,
	VBL_START,
} from "./video.card.display";
import { definedFonts, FONT_COUNT, FONT_ROM, FONT_SIZE, fontAddress } from "./video.card.font";
import { COLOUR_PLANE_BG, COLOUR_PLANE_SIZE, TEXT_ROWS } from "./video.card.text";
import { STATUS_ERROR, VideoCardReg, VRAM_SIZE } from "./video.card.regs";
import {
	COLL_BYTES,
	COLL_IRQ_ENABLED,
	COLL_IRQ_PENDING,
	findCollisions,
	hiddenSprites,
	type Sprite,
} from "./video.card.sprites";

export type { VideoCardInfo } from "./video.card.info";
export { BITMAP_HEIGHT, BITMAP_WIDTH, VideoCardMode } from "./video.card.modes";
export { VideoCardCursor } from "./video.card.console";
export {
	VideoCardCmd,
	VideoCardColours,
	VideoCardError,
	VideoCardFont,
	VideoCardRop,
	VideoCardText,
	VRAM_ROWS,
} from "./video.card.commands";
export { definedFonts, FONT_COUNT, FONT_FROM_ROM, FONT_ROM, FONT_SIZE, fontAddress } from "./video.card.font";
export { COLOUR_PLANE_BG, COLOUR_PLANE_SIZE } from "./video.card.text";
export {
	VIDEOCARD_CHAR_OFFSET,
	VIDEOCARD_CURSOR_OFF_OFFSET,
	VIDEOCARD_CURSOR_ON_OFFSET,
	VIDEOCARD_ID,
	VIDEOCARD_ID_OFFSET,
	VIDEOCARD_INIT_OFFSET,
	VIDEOCARD_INSERT_OFFSET,
	VIDEOCARD_PASCAL_ID,
	VIDEOCARD_TAKEN_OFFSET,
	VIDEOCARD_VERSION,
	VIDEOCARD_VERSION_OFFSET,
} from "./video.card.rom";
export { CONSOLE_BG, CONSOLE_CURSOR, CONSOLE_FG, CONSOLE_PLANE } from "./video.card.console";
export { STATUS_BUSY, STATUS_ERROR, STATUS_ERROR_CODE, VideoCardReg, VRAM_SIZE } from "./video.card.regs";
export {
	CYCLE_BACKWARD,
	CYCLES_PER_FRAME,
	VBL_ACTIVE,
	VBL_IRQ_ENABLED,
	VBL_IRQ_PENDING,
	VBL_START,
} from "./video.card.display";
export {
	BACKGROUND_COLOR,
	COLL_BYTES,
	COLL_IRQ_ENABLED,
	COLL_IRQ_PENDING,
	SPRITE_COUNT,
	SPRITE_ENTRY_SIZE,
	type Sprite,
	SpriteFlag,
} from "./video.card.sprites";

/**
 * What the card needs of the bus: the //e's memory as the 6502 sees it (its DMA), the clock (the cycles it takes),
 * its IRQ line (`updateIrq`: it changed); the 80COL switch (`col80`: the text page's cells, 40 or 80 a row)
 */
export type VideoCardBus = Pick<IBus, "read" | "tick"> & { updateIrq(): void; readonly col80?: boolean };

const MODES = new Set<number>(Object.values(VideoCardMode));

export class VideoCard implements ISlotCard, CommandTarget {
	public mode: VideoCardMode = VideoCardMode.APPLE;
	/** Its memory; the 320x200x8 bitmap at its start: a byte per pixel, row after row */
	public readonly vram = new Uint8Array(VRAM_SIZE);
	/** 256 RGBA entries */
	public readonly palette = defaultVideoCardPalette();
	/** The palette changed since the picture last sent it to the monitor */
	public paletteDirty = false;

	/** Where the next DATA access goes (ADDR_*) */
	public address = 0;
	/** Added to the address after each DATA access (STEP_*), signed */
	public step = 1;
	/** The palette entry and its component (0 red, 1 green, 2 blue) PAL_DATA is at */
	private palIndex = 0;
	private palComponent = 0;
	/** The command list's address (CMD_*) */
	public cmdPtr = 0;
	/** STATUS (GO read) */
	public status = 0;

	/** Where its frame is: 0 its first line, VBL_START the VBL's */
	public frameCycle = 0;
	public irqEnabled = false;
	public irqPending = false;
	/** The display start shown (row, column), and the one DISPLAY set, shown from the next VBL */
	public dispRow = 0;
	public dispX = 0;
	private nextRow = 0;
	private nextX = 0;
	/** The //e's text's font shown: the RAM font's VRAM address, undefined the ROM's; and the one FONT set */
	public fontAddress: number | undefined;
	private nextFont: number | undefined;
	/** The //e's text's colours: the colour plane's VRAM address, undefined the //e's; and the one COLOURS set */
	public coloursAddress: number | undefined;
	private nextColours: number | undefined;
	/** The console: the pen, a colour code waiting for its digit, the text page watched (COLOURS' TRACK) */
	public readonly console: ConsoleState = initialConsole();
	private readonly watcher = new TextWatcher(this.vram, this.console);
	/** The last character sent to its output taken (a colour code): TAKEN's bit 7 */
	private taken = false;
	/** The //e's text colours last drawn (the picture's, TBCOLOR's): the pen PR#n starts with */
	public appleColours = { fg: 15, bg: 0 };
	public readonly cycles: CycleRange[] = Array.from({ length: CYCLE_RANGES }, stoppedRange);
	/** The sprites shown, and the ones SPRITES set, shown from the next VBL */
	public readonly sprites: Sprite[] = hiddenSprites();
	private readonly nextSprites: Sprite[] = hiddenSprites();
	/** The collisions found since read (COLL_DATA): sprites 0-31 with a sprite (bytes 0-3), with the bitmap (4-7); 32-63 likewise (8-15) */
	public readonly collisions = new Uint8Array(COLL_BYTES);
	/** The byte COLL_DATA reads next */
	public collIndex = 0;
	public collIrqEnabled = false;
	public collIrqPending = false;

	/** Its $C800-$CFFF ROM */
	private readonly firmware = new Uint8Array(0x800);

	/** `rom`: its $Cn00-$CnFF space (the bus's, which the debugger reads), written once */
	constructor(
		public slot: number,
		private readonly bus?: VideoCardBus,
		private readonly rom: Uint8Array = new Uint8Array(0x100),
	) {
		writeVideoCardRom(rom, slot);
		writeVideoCardFirmware(this.firmware, slot);
	}

	public setMode(mode: VideoCardMode) {
		this.mode = mode;
	}

	public setColor(index: number, r: number, g: number, b: number) {
		this.palette.set([r, g, b, 0xff], (index & 0xff) * 4);
		this.paletteDirty = true;
	}

	/** A //e mode switch (TEXT, GR, HIRES…): back to the //e's modes; a program leaving its bitmap gets its screen */
	public videoSwitch() {
		this.mode = VideoCardMode.APPLE;
	}

	/** RESET: back to the //e's modes, the registers to their power-on values (the VRAM and the palette are kept) */
	public reset() {
		this.mode = VideoCardMode.APPLE;
		this.address = 0;
		this.step = 1;
		this.palIndex = 0;
		this.palComponent = 0;
		this.cmdPtr = 0;
		this.status = 0;
		this.irqEnabled = false;
		this.irqPending = false;
		this.dispRow = this.nextRow = 0;
		this.dispX = this.nextX = 0;
		this.fontAddress = this.nextFont = undefined;
		this.coloursAddress = this.nextColours = undefined;
		Object.assign(this.console, initialConsole());
		this.watcher.forget();
		this.taken = false;
		for (let range = 0; range < CYCLE_RANGES; range++) this.cycles[range] = stoppedRange();
		this.sprites.splice(0, Infinity, ...hiddenSprites());
		this.nextSprites.splice(0, Infinity, ...hiddenSprites());
		this.collisions.fill(0);
		this.collIndex = 0;
		this.collIrqEnabled = false;
		this.collIrqPending = false;
	}

	/** Its IRQ line: the VBL's interrupt or the collisions', pending and enabled */
	public get irq() {
		return (this.irqPending && this.irqEnabled) || (this.collIrqPending && this.collIrqEnabled);
	}

	public tick(cycles: number) {
		while (cycles > 0) {
			const toVbl = this.cyclesToVbl();
			if (cycles < toVbl) {
				this.frameCycle = (this.frameCycle + cycles) % CYCLES_PER_FRAME;
				return;
			}
			cycles -= toVbl;
			this.frameCycle = VBL_START;
			this.startVbl();
		}
	}

	/** Its next event: the VBL's start */
	public nextEvent() {
		return this.cyclesToVbl();
	}

	private cyclesToVbl() {
		return ((VBL_START - this.frameCycle + CYCLES_PER_FRAME - 1) % CYCLES_PER_FRAME) + 1;
	}

	/**
	 * The VBL's start: the collisions of the frame shown found; the display start set by DISPLAY, the sprites set by
	 * SPRITES, the font set by FONT and the colours set by COLOURS shown, the palette's ranges cycled, the
	 * interrupts raised
	 */
	private startVbl() {
		const irq = this.irq;
		this.addCollisions();
		this.dispRow = this.nextRow;
		this.dispX = this.nextX;
		this.fontAddress = this.nextFont;
		this.coloursAddress = this.nextColours;
		this.sprites.splice(0, Infinity, ...this.nextSprites);
		for (const range of this.cycles) {
			if (range.frames === 0 || ++range.count < range.frames) continue;
			range.count = 0;
			rotatePalette(this.palette, range);
			this.paletteDirty = true;
		}
		this.irqPending = true;
		if (this.irq !== irq) this.bus?.updateIrq();
	}

	/** The frame shown's collisions (in 320x200x8: the sprites show there only), added to the masks not yet read */
	private addCollisions() {
		if (this.mode !== VideoCardMode.BITMAP_320X200X8) return;
		const found = findCollisions(this.vram, this.sprites, this.dispRow, this.dispX, VRAM_ROWS);
		if (!found.some(Boolean)) return;
		for (let byte = 0; byte < COLL_BYTES; byte++) this.collisions[byte]! |= found[byte]!;
		this.collIrqPending = true;
	}

	/** DISPLAY: shown from the next VBL */
	public setDisplay(row: number, x: number) {
		this.nextRow = row;
		this.nextX = x;
	}

	/** CYCLE: a step every `frames` frames, from the next VBL; 0 stops it */
	public setCycle(range: number, first: number, last: number, frames: number, backward: boolean) {
		this.cycles[range] = { first, last, frames, backward, count: 0 };
	}

	/** FONT: the RAM font at `address` (undefined: the ROM's), from the next VBL */
	public setFont(address: number | undefined) {
		this.nextFont = address;
	}

	/** The RAM font's bytes, read live from the VRAM; undefined: the ROM's */
	public get ramFont() {
		const at = this.fontAddress;
		return at === undefined ? undefined : this.vram.subarray(at, at + FONT_SIZE);
	}

	/**
	 * COLOURS: the colour plane at `address` (undefined: the //e's colours), from the next VBL; `track`, the text page
	 * watched at once (the plane set, not yet shown, already coloured)
	 */
	/** CURSOR: the console's cursor, at once (frames kept when 0: STEADY or HIDDEN) */
	public setCursor(glyph: number, flags: number, frames: number) {
		const console = this.console;
		console.cursorGlyph = glyph;
		console.cursorFlags = flags;
		if (frames) console.cursorFrames = frames;
	}

	public setColours(address: number | undefined, track = false) {
		this.nextColours = address;
		this.console.tracking = track && address !== undefined;
		this.watcher.forget();
	}

	/** The text page watched: the console's tracking, in the plane set */
	public get watchingText() {
		return this.console.tracking;
	}

	public textAccess(address: number, value: number, aux: boolean, write: boolean) {
		if (this.nextColours === undefined) return;
		this.watcher.access(this.nextColours, address, value, aux, write, this.bus?.col80 ?? false);
	}

	/**
	 * PR#n: the console initialised, the text page watched. Without a plane, one at CONSOLE_PLANE, filled with the
	 * //e's colours, the pen's too: the text looks the same until a colour code. A plane already set is kept, as is
	 * the pen.
	 */
	private initConsole() {
		this.console.pending = 0;
		this.taken = false;
		if (this.nextColours !== undefined) {
			this.setColours(this.nextColours, true);
			return;
		}
		const { fg, bg } = this.appleColours;
		this.console.fg = fg;
		this.console.bg = bg;
		for (let row = 0; row < TEXT_ROWS; row++) {
			const at = CONSOLE_PLANE + row * BITMAP_WIDTH;
			this.vram.fill(fg, at, at + COLOUR_PLANE_BG);
			this.vram.fill(bg, at + COLOUR_PLANE_BG, at + 2 * COLOUR_PLANE_BG);
		}
		this.setColours(CONSOLE_PLANE, true);
	}

	/** The colour plane's bytes, read live from the VRAM; undefined: the //e's colours */
	public get colourPlane() {
		const at = this.coloursAddress;
		return at === undefined ? undefined : this.vram.subarray(at, at + COLOUR_PLANE_SIZE);
	}

	/** SPRITES: from `first` on, shown from the next VBL */
	public setSprites(first: number, sprites: Sprite[]) {
		this.nextSprites.splice(first, sprites.length, ...sprites);
	}

	/**
	 * GO: the list at CMD, read by DMA with its commands' data; the 6502 halted a cycle per byte read (the rest of
	 * the machine goes on). The commands run at once.
	 */
	private runList() {
		const bus = this.bus;
		if (!bus) return;
		const { bytesRead, error, at } = runCommandList(this, (address) => bus.read(address), this.cmdPtr);
		this.status = error ? STATUS_ERROR | error : 0;
		// On a bad command, CMD at it: its opcode tells what its error code means
		if (error) this.cmdPtr = at;
		bus.tick(bytesRead);
	}

	readRom(offset: number): number {
		if (offset === VIDEOCARD_TAKEN_OFFSET) return this.taken ? 0x80 : 0;
		if (offset === VIDEOCARD_INSERT_OFFSET) return this.console.insert ? 0x80 : 0;
		return this.rom[offset] ?? 0;
	}

	/**
	 * Its ROM space written: the console's calls (video.card.rom.ts), INIT (PR#n), CHAR (a character sent), CURSOR_ON
	 * (at BASL + CH, read by DMA; the value, the character under it), CURSOR_OFF and INSERT (the line input's mode)
	 */
	writeRom(offset: number, value: number) {
		if (offset === VIDEOCARD_INIT_OFFSET) this.initConsole();
		else if (offset === VIDEOCARD_CHAR_OFFSET) this.taken = consoleChar(this.console, value);
		else if (offset === VIDEOCARD_CURSOR_ON_OFFSET) {
			this.console.cursor = this.cursorAddress();
			this.console.cursorChar = value;
			// The firmware's read of the cell (its character, for CURSOR_ON) copies nothing: the next character
			// printed, a key later, takes the pen's colours, not the cursor cell's
			this.watcher.forget();
		} else if (offset === VIDEOCARD_CURSOR_OFF_OFFSET) this.console.cursor = -1;
		else if (offset === VIDEOCARD_INSERT_OFFSET) this.console.insert = (value & 0x80) !== 0;
	}

	/** BASL + CH, from the //e's zero page */
	private cursorAddress() {
		const bus = this.bus;
		if (!bus) return -1;
		return ((bus.read(0x28) | (bus.read(0x29) << 8)) + bus.read(0x24)) & 0xffff;
	}

	/** `readIo` without its side effects: the data ports don't advance, the collision byte isn't cleared. */
	peekIo(offset: number): number {
		switch (offset) {
			case VideoCardReg.DATA:
				return this.vram[this.address]!;
			case VideoCardReg.PAL_DATA:
				return this.palette[this.palIndex * 4 + this.palComponent]!;
			case VideoCardReg.COLL_DATA:
				return this.collisions[this.collIndex]!;
			default:
				return this.readIo(offset);
		}
	}

	readIo(offset: number): number {
		switch (offset) {
			case VideoCardReg.MODE:
				return this.mode;
			case VideoCardReg.ADDR_LO:
				return this.address & 0xff;
			case VideoCardReg.ADDR_MID:
				return (this.address >> 8) & 0xff;
			case VideoCardReg.ADDR_HI:
				return this.address >> 16;
			case VideoCardReg.STEP_LO:
				return this.step & 0xff;
			case VideoCardReg.STEP_HI:
				return (this.step >> 8) & 0xff;
			case VideoCardReg.DATA: {
				const value = this.vram[this.address]!;
				this.advance();
				return value;
			}
			case VideoCardReg.PAL_INDEX:
				return this.palIndex;
			case VideoCardReg.PAL_DATA: {
				const value = this.palette[this.palIndex * 4 + this.palComponent]!;
				this.nextComponent();
				return value;
			}
			case VideoCardReg.CMD_LO:
				return this.cmdPtr & 0xff;
			case VideoCardReg.CMD_HI:
				return this.cmdPtr >> 8;
			case VideoCardReg.GO:
				return this.status;
			case VideoCardReg.COLL_INDEX:
				return this.collIndex;
			case VideoCardReg.COLL_DATA: {
				const value = this.collisions[this.collIndex]!;
				this.collisions[this.collIndex] = 0;
				this.collIndex = (this.collIndex + 1) % COLL_BYTES;
				return value;
			}
			case VideoCardReg.COLL:
				return (this.collIrqPending ? COLL_IRQ_PENDING : 0) | (this.collIrqEnabled ? COLL_IRQ_ENABLED : 0);
			case VideoCardReg.VBL:
				return (
					(this.irqPending ? VBL_IRQ_PENDING : 0) |
					(this.irqEnabled ? VBL_IRQ_ENABLED : 0) |
					(this.frameCycle >= VBL_START ? VBL_ACTIVE : 0)
				);
			default:
				return 0;
		}
	}

	writeIo(offset: number, value: number): void {
		switch (offset) {
			case VideoCardReg.MODE:
				if (MODES.has(value)) this.mode = value as VideoCardMode;
				break;
			case VideoCardReg.ADDR_LO:
				this.address = (this.address & ~0xff) | value;
				break;
			case VideoCardReg.ADDR_MID:
				this.address = (this.address & ~0xff00) | (value << 8);
				break;
			case VideoCardReg.ADDR_HI:
				this.address = (this.address & 0xffff) | ((value << 16) & (VRAM_SIZE - 1));
				break;
			case VideoCardReg.STEP_LO:
				this.setStep((this.step & ~0xff) | value);
				break;
			case VideoCardReg.STEP_HI:
				this.setStep((this.step & 0xff) | (value << 8));
				break;
			case VideoCardReg.DATA:
				this.vram[this.address] = value;
				this.advance();
				break;
			case VideoCardReg.PAL_INDEX:
				this.palIndex = value;
				this.palComponent = 0;
				break;
			case VideoCardReg.PAL_DATA:
				this.palette[this.palIndex * 4 + this.palComponent] = value;
				this.paletteDirty = true;
				this.nextComponent();
				break;
			case VideoCardReg.CMD_LO:
				this.cmdPtr = (this.cmdPtr & 0xff00) | value;
				break;
			case VideoCardReg.CMD_HI:
				this.cmdPtr = (this.cmdPtr & 0xff) | (value << 8);
				break;
			case VideoCardReg.GO:
				this.runList();
				break;
			case VideoCardReg.VBL: {
				const irq = this.irq;
				if (value & VBL_IRQ_PENDING) this.irqPending = false;
				this.irqEnabled = (value & VBL_IRQ_ENABLED) !== 0;
				if (this.irq !== irq) this.bus?.updateIrq();
				break;
			}
			case VideoCardReg.COLL_INDEX:
				this.collIndex = value % COLL_BYTES;
				break;
			case VideoCardReg.COLL: {
				const irq = this.irq;
				if (value & COLL_IRQ_PENDING) this.collIrqPending = false;
				this.collIrqEnabled = (value & COLL_IRQ_ENABLED) !== 0;
				if (this.irq !== irq) this.bus?.updateIrq();
				break;
			}
		}
	}

	/** `value`'s 16 bits, signed */
	private setStep(value: number) {
		this.step = (value << 16) >> 16;
	}

	private advance() {
		this.address = (this.address + this.step) & (VRAM_SIZE - 1);
	}

	private nextComponent() {
		if (++this.palComponent < 3) return;
		this.palComponent = 0;
		this.palIndex = (this.palIndex + 1) & 0xff;
	}

	/** Its $C800-$CFFF ROM: the firmware (the line input) */
	readExpansion(offset: number): number {
		return this.firmware[offset] ?? 0;
	}

	createPicture(motherboard: ApplePicture, context: PictureContext): ApplePicture {
		return new VideoCardPicture(this, motherboard, context);
	}

	public info(): VideoCardInfo {
		return {
			mode: this.mode,
			vram: this.vram.slice(),
			palette: this.palette.slice(),
			display: { row: this.dispRow, x: this.dispX },
			sprites: this.sprites.slice(),
			font: this.fontAddress,
			fonts: definedFonts(this.vram),
			colours: this.coloursAddress,
			console: { ...this.console },
		};
	}

	/**
	 * Its panel's action `font`: the font shown set as FONT would (a RAM font's number, FONT_ROM the ROM's), at once:
	 * the debugger's, the machine maybe paused
	 */
	public action(name: string, value?: unknown) {
		if (name === "font" && typeof value === "number") {
			const address = value === FONT_ROM ? undefined : value < FONT_COUNT ? fontAddress(value) : null;
			if (address === null) return;
			this.fontAddress = this.nextFont = address;
		}
	}

	public snapshot() {
		const { mode, address, step, palIndex, palComponent, cmdPtr, status } = this;
		const { frameCycle, irqEnabled, irqPending, dispRow, dispX, nextRow, nextX } = this;
		return {
			mode,
			vram: this.vram.slice(),
			palette: this.palette.slice(),
			regs: { address, step, palIndex, palComponent, cmdPtr, status },
			display: {
				frameCycle,
				irqEnabled,
				irqPending,
				dispRow,
				dispX,
				nextRow,
				nextX,
				cycles: this.cycles.map((range) => ({ ...range })),
			},
			sprites: { shown: this.sprites.slice(), next: this.nextSprites.slice() },
			font: { shown: this.fontAddress, next: this.nextFont },
			colours: { shown: this.coloursAddress, next: this.nextColours },
			console: { ...this.console, taken: this.taken },
			collisions: {
				masks: this.collisions.slice(),
				collIndex: this.collIndex,
				collIrqEnabled: this.collIrqEnabled,
				collIrqPending: this.collIrqPending,
			},
		};
	}

	/**
	 * A state from before the registers, the display, the sprites, their collisions, the font, the colours or the
	 * console (or its
	 * 64000-byte or 128K VRAM): them at their power-on values, the VRAM past it 0
	 */
	public restoreSnapshot(state: unknown) {
		const { mode, vram, palette, regs, display, sprites, collisions, font, colours, console } = state as Partial<
			ReturnType<VideoCard["snapshot"]>
		> &
			Pick<ReturnType<VideoCard["snapshot"]>, "mode" | "vram" | "palette">;
		this.reset();
		this.mode = mode;
		this.vram.fill(0);
		this.vram.set(vram);
		this.palette.set(palette);
		this.paletteDirty = true;
		if (regs) Object.assign(this, regs);
		if (display) {
			const { cycles, ...rest } = display;
			Object.assign(this, rest);
			cycles.forEach((range, index) => (this.cycles[index] = { ...range }));
		}
		if (sprites) {
			// A state from 32 sprites: the others hidden
			const table = (saved: Sprite[]) =>
				hiddenSprites().map((hidden, id) => (saved[id] ? { ...saved[id] } : hidden));
			this.sprites.splice(0, Infinity, ...table(sprites.shown));
			this.nextSprites.splice(0, Infinity, ...table(sprites.next));
		}
		if (collisions) {
			const { masks, ...rest } = collisions;
			this.collisions.fill(0).set(masks); // a state from 32 sprites: 8 bytes
			Object.assign(this, rest);
		}
		if (font) {
			this.fontAddress = font.shown;
			this.nextFont = font.next;
		}
		if (colours) {
			this.coloursAddress = colours.shown;
			this.nextColours = colours.next;
		}
		if (console) {
			const { taken, ...rest } = console;
			Object.assign(this.console, rest);
			this.taken = taken;
		}
	}
}
