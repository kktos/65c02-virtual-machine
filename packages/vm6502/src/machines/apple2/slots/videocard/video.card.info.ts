// What the video card's panel shows (VideoCard.info, videocard.panel.vue): its VRAM, and what the card knows lives
// there, the bitmap shown, the sprites' images, the RAM font, the colour plane.

import type { VideoCardMode } from "./video.card.modes";
import type { ConsoleState } from "./video.card.console";
import type { Sprite } from "./video.card.sprites";

export interface VideoCardInfo {
	mode: VideoCardMode;
	/** A copy of its 256K: a 320-wide surface, VRAM_ROWS rows (the last 64 bytes on none) */
	vram: Uint8Array;
	/** 256 RGBA entries */
	palette: Uint8Array;
	/** The display start shown: the 320x200 bitmap from this row and column, wrapping at VRAM_ROWS and at 320 */
	display: { row: number; x: number };
	/** The sprites shown (their table's 64, the hidden ones too: their image rect may still be set) */
	sprites: Sprite[];
	/** The //e's text's RAM font shown, its VRAM address (FONT_SIZE bytes from there); undefined: the ROM's */
	font: number | undefined;
	/** The RAM fonts defined (definedFonts: their bytes not all 0), by number */
	fonts: number[];
	/** The debugger's: the ROM's font shown over the RAM one (the panel's switch, VideoCard.romFontShown) */
	romFontShown: boolean;
	/** The //e's text's colour plane shown, its VRAM address (COLOUR_PLANE_SIZE bytes from there); undefined: the //e's */
	colours: number | undefined;
	/** The console: its pen, the text page watched */
	console: ConsoleState;
}
