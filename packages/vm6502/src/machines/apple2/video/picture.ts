// What the //e's monitor shows inside its border: the picture of the output it is plugged into. The
// motherboard's (MotherboardPicture: TEXT, GR, HGR, DHGR…), or a video card's, which draws the //e's
// modes too and adds its own (see ISlotCard.createPicture). AppleVideo is the monitor: the buffer, the
// border, the debug bar, the palette.

import type { Dict } from "@/types/dict.type";
import type { ScreenLocation } from "@/types/video.interface";
import type { AppleDisplayMode } from "./screen.locate";

/** The //e's video state for a frame, the debug overrides applied (a forced mode, page, colours…). */
export interface AppleFrame extends AppleDisplayMode {
	isAltCharset: boolean;
	/** The text colours, palette indices (TBCOLOR's, or the overrides') */
	bgIdx: number;
	fgIdx: number;
	/** On a monochrome monitor: the graphics drawn as dots, not colours (the monitor shows them in its phosphor) */
	isMonochrome: boolean;
	/** The Video-7 mode register (2 bits) */
	video7Register: number;
}

export interface ApplePicture {
	/**
	 * Its size in buffer pixels: it is drawn centred in the buffer, the border around it. Read every frame, it
	 * can change with the mode (the border is then painted again).
	 */
	readonly width: number;
	readonly height: number;
	/**
	 * The mode's own resolution, its pixels (`width` x `height` divides by it: a pixel is a block of buffer pixels).
	 * Read every frame, like the size. Unset: its size.
	 */
	readonly resolution?: { width: number; height: number };
	/**
	 * The //e's state for the coming frame, given before its size and palette are read: for a picture whose size
	 * follows the //e's mode (the video card draws the //e's text itself, the rest with the motherboard's picture).
	 */
	setFrame?(frame: AppleFrame): void;
	/** Draws the frame into the buffer. */
	draw(frame: AppleFrame): void;
	/** The mode drawn, for the debug bar ("TEXT 80 FULL P1"). */
	describe(frame: AppleFrame): string;
	/** The memory behind the point (x, y) from its top-left corner, as the last frame drew it. */
	screenToAddress?(x: number, y: number): ScreenLocation | undefined;
	/**
	 * Its own palette, 256 RGBA entries, while it uses all of them (an 8-bit mode): the monitor shows with it instead
	 * of its own, the border and the debug bar too (their colours are then its entries 0-15; no translucent debug
	 * bar). Read every frame: call `PictureContext.paletteChanged` when its colours change.
	 */
	readonly palette?: Uint8Array;
	/** The "video" debug options, the card's own among them (SlotCardType.debug). */
	setDebugOverrides?(overrides: Dict): void;
}

/** What a video card draws with (see ISlotCard.createPicture). */
export interface PictureContext {
	/** The buffer it draws into, `width` x `height` (a palette index per pixel) */
	buffer: Uint8Array;
	width: number;
	height: number;
	/**
	 * The palette, 256 RGBA entries. The motherboard's colours are in 0-15, 17-24 and 32-47; 128-255 are
	 * the debug bar's blend: a card's own colours go in what is left below 128 (48-127), or in a palette of
	 * its own (`ApplePicture.palette`). Call `paletteChanged` after changing either.
	 */
	palette: Uint8Array;
	paletteChanged(): void;
	/** The //e's memory, from $0000 of main memory (aux at $10000), as the motherboard's picture reads it */
	ram: Uint8Array;
	/** Runs one of the //e's video tests ("TEXT40"…: soft switches and memory, see VideoTester), as its option does */
	runTest(test: string): void;
}
