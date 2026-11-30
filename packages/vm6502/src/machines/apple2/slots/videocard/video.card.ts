// A video card: its own output, which the monitor can be plugged into (the monitor selector, see AppleVideo).
// Its modes: the //e's (their text drawn by the card, in its 8x8 font, the others by the motherboard's picture) or
// its own 320x200x8, a byte per pixel in its own memory (VRAM), through its 256-colour palette. No I/O, no ROM yet:
// only its video tests drive it.

import type { ApplePicture, PictureContext } from "../../video/picture";
import type { ISlotCard } from "../slotcard.interface";
import { VideoCardPicture } from "./video.card.picture";
import { BITMAP_HEIGHT, BITMAP_WIDTH, defaultVideoCardPalette, VideoCardMode } from "./video.card.modes";

export { BITMAP_HEIGHT, BITMAP_WIDTH, VideoCardMode } from "./video.card.modes";

export class VideoCard implements ISlotCard {
	public mode: VideoCardMode = VideoCardMode.APPLE;
	/** The 320x200x8 bitmap: a byte per pixel, row after row */
	public readonly vram = new Uint8Array(BITMAP_WIDTH * BITMAP_HEIGHT);
	/** 256 RGBA entries */
	public readonly palette = defaultVideoCardPalette();
	/** The palette changed since the picture last sent it to the monitor */
	public paletteDirty = false;

	constructor(public slot: number) {}

	public setMode(mode: VideoCardMode) {
		this.mode = mode;
	}

	public setColor(index: number, r: number, g: number, b: number) {
		this.palette.set([r, g, b, 0xff], (index & 0xff) * 4);
		this.paletteDirty = true;
	}

	/** RESET: back to the //e's modes (the VRAM and the palette are kept) */
	public reset() {
		this.mode = VideoCardMode.APPLE;
	}

	readRom(_offset: number): number {
		return 0;
	}

	readIo(_offset: number): number {
		return 0;
	}

	writeIo(_offset: number, _value: number): void {}

	readExpansion(_offset: number): number {
		return 0;
	}

	createPicture(motherboard: ApplePicture, context: PictureContext): ApplePicture {
		return new VideoCardPicture(this, motherboard, context);
	}

	public snapshot() {
		return { mode: this.mode, vram: this.vram.slice(), palette: this.palette.slice() };
	}

	public restoreSnapshot(state: unknown) {
		const { mode, vram, palette } = state as ReturnType<VideoCard["snapshot"]>;
		this.mode = mode;
		this.vram.set(vram);
		this.palette.set(palette);
		this.paletteDirty = true;
	}
}
