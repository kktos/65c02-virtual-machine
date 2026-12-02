// What the video card's panel shows (VideoCard.info, videocard.panel.vue): its VRAM, and what the card knows lives
// there, the bitmap shown and the sprites' images.

import type { VideoCardMode } from "./video.card.modes";
import type { Sprite } from "./video.card.sprites";

export interface VideoCardInfo {
	mode: VideoCardMode;
	/** A copy of its 128K: a 320-wide surface, VRAM_ROWS rows (the last 192 bytes on none) */
	vram: Uint8Array;
	/** 256 RGBA entries */
	palette: Uint8Array;
	/** The display start shown: the 320x200 bitmap from this row and column, wrapping at VRAM_ROWS and at 320 */
	display: { row: number; x: number };
	/** The sprites shown (their table's 32, the hidden ones too: their image rect may still be set) */
	sprites: Sprite[];
}
