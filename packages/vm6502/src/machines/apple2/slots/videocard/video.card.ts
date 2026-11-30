// A video card: its own output, which the monitor can be plugged into (the monitor selector, see AppleVideo).
// Its modes: the //e's (their text drawn by the card, in its 8x8 font, the others by the motherboard's picture) or
// its own 320x200x8, a byte per pixel in its own memory (VRAM, 128K, the bitmap at its start), through its 256-colour
// palette. The 6502 drives it through its registers (video.card.regs.ts, docs/VIDEOCARD.md) and its command lists in
// the //e's memory, read by DMA (video.card.commands.ts). No ROM yet.

import type { IBus } from "@/types/bus.interface";
import type { ApplePicture, PictureContext } from "../../video/picture";
import type { ISlotCard } from "../slotcard.interface";
import { VideoCardPicture } from "./video.card.picture";
import { defaultVideoCardPalette, VideoCardMode } from "./video.card.modes";
import { runCommandList } from "./video.card.commands";
import { STATUS_ERROR, VideoCardReg, VRAM_SIZE } from "./video.card.regs";

export { BITMAP_HEIGHT, BITMAP_WIDTH, VideoCardMode } from "./video.card.modes";
export { VideoCardCmd, VideoCardRop, VRAM_ROWS } from "./video.card.commands";
export { STATUS_BUSY, STATUS_ERROR, VideoCardReg, VRAM_SIZE } from "./video.card.regs";

/** What the card needs of the bus: the //e's memory as the 6502 sees it (its DMA), the clock (the cycles it takes) */
export type VideoCardBus = Pick<IBus, "read" | "tick">;

const MODES = new Set<number>(Object.values(VideoCardMode));

export class VideoCard implements ISlotCard {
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

	constructor(
		public slot: number,
		private readonly bus?: VideoCardBus,
	) {}

	public setMode(mode: VideoCardMode) {
		this.mode = mode;
	}

	public setColor(index: number, r: number, g: number, b: number) {
		this.palette.set([r, g, b, 0xff], (index & 0xff) * 4);
		this.paletteDirty = true;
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
	}

	/**
	 * GO: the list at CMD, read by DMA with its commands' data; the 6502 halted a cycle per byte read (the rest of the machine goes on). The
	 * commands run at once.
	 */
	private runList() {
		const bus = this.bus;
		if (!bus) return;
		const { bytesRead, error } = runCommandList(this.vram, (address) => bus.read(address), this.cmdPtr);
		this.status = error ? STATUS_ERROR : 0;
		bus.tick(bytesRead);
	}

	readRom(_offset: number): number {
		return 0;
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

	readExpansion(_offset: number): number {
		return 0;
	}

	createPicture(motherboard: ApplePicture, context: PictureContext): ApplePicture {
		return new VideoCardPicture(this, motherboard, context);
	}

	public snapshot() {
		const { mode, address, step, palIndex, palComponent, cmdPtr, status } = this;
		return {
			mode,
			vram: this.vram.slice(),
			palette: this.palette.slice(),
			regs: { address, step, palIndex, palComponent, cmdPtr, status },
		};
	}

	/** A state from before the registers (and its 64000-byte VRAM): the registers at their power-on values */
	public restoreSnapshot(state: unknown) {
		const { mode, vram, palette, regs } = state as ReturnType<VideoCard["snapshot"]>;
		this.reset();
		this.mode = mode;
		this.vram.fill(0);
		this.vram.set(vram);
		this.palette.set(palette);
		this.paletteDirty = true;
		if (regs) Object.assign(this, regs);
	}
}
