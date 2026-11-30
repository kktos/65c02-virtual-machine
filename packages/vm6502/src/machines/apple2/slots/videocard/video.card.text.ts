// The video card's text: the //e's text page, drawn by the card with its 8x8 font (video.card.font.ts) instead of the
// motherboard's 14x16 glyphs. 40 columns at 320x200, 80 at 640x200: an 80-column dot is half as wide, as on the //e.
// Drawn at 640x200 either way (a 40-column dot two pixels wide). 24 rows of 8 lines: 192 of the 200, 4 lines of
// background above and below. The page, the charset, the flashing and the colours are the //e's, as the motherboard
// draws them.

import { GLYPH_MAPS } from "../../video/charset";
import { textScreenLineOffsets } from "../../video/constants";
import type { AppleFrame } from "../../video/picture";
import { FONT_8X8, FONT_CELL } from "./video.card.font";
import { BITMAP_HEIGHT } from "./video.card.modes";

export const TEXT_ROWS = 24;
/** The text's pixels: 640x200 */
export const TEXT_WIDTH = 640;
export const TEXT_HEIGHT = BITMAP_HEIGHT;
/** The first line of row 0 */
export const TEXT_TOP = (TEXT_HEIGHT - TEXT_ROWS * FONT_CELL) / 2;
/** Frames between two flips of the flashing characters (the motherboard's text renderer's) */
export const FLASH_FRAMES = 16;

/** The aux memory, in the linear addresses (bank 1) */
const AUX = 0x10000;

type TextFrame = Pick<AppleFrame, "is80Col" | "isPage2" | "isAltCharset" | "bgIdx" | "fgIdx">;

export function textColumns(is80Col: boolean) {
	return is80Col ? 80 : 40;
}

/**
 * The memory behind a character. 40 columns: from $400 (page 1) or $800 (page 2). 80 columns: the even ones in aux,
 * the odd ones in main, page 1 only (with 80STORE, PAGE2 banks aux in instead of showing page 2). The //e's
 * interleaved rows.
 */
export function textAddress(row: number, col: number, is80Col: boolean, isPage2: boolean) {
	const lineBase = textScreenLineOffsets[row]!;
	if (is80Col) return (col & 1 ? 0 : AUX) + lineBase + (col >> 1);
	return lineBase + (isPage2 ? 0x400 : 0) + col;
}

/**
 * Draws the text page into `pixels` (640x200, a palette index a pixel). `ram`: from $0000 of main memory, aux at
 * $10000. `flashOn`: the flashing characters ($40-$7F of the primary charset) shown inverse, normal otherwise.
 */
export function drawTextPage(pixels: Uint8Array, ram: Uint8Array, frame: TextFrame, flashOn: boolean) {
	const { is80Col, isPage2, isAltCharset, bgIdx, fgIdx } = frame;
	const map = isAltCharset ? GLYPH_MAPS.alt : flashOn ? GLYPH_MAPS.primaryInverse : GLYPH_MAPS.primaryNormal;
	const cols = textColumns(is80Col);
	// Pixels a dot: 2 in 40 columns
	const dotWidth = TEXT_WIDTH / (cols * FONT_CELL);
	const cellWidth = FONT_CELL * dotWidth;
	pixels.fill(bgIdx, 0, TEXT_TOP * TEXT_WIDTH);
	pixels.fill(bgIdx, (TEXT_TOP + TEXT_ROWS * FONT_CELL) * TEXT_WIDTH);

	for (let row = 0; row < TEXT_ROWS; row++) {
		const top = (TEXT_TOP + row * FONT_CELL) * TEXT_WIDTH;
		for (let col = 0; col < cols; col++) {
			const glyph = map[ram[textAddress(row, col, is80Col, isPage2)] ?? 0]! * FONT_CELL;
			let dst = top + col * cellWidth;
			for (let line = 0; line < FONT_CELL; line++, dst += TEXT_WIDTH) {
				const bits = FONT_8X8[glyph + line]!;
				for (let x = 0; x < cellWidth; x++)
					pixels[dst + x] = bits & (0x80 >> ((x / dotWidth) | 0)) ? fgIdx : bgIdx;
			}
		}
	}
}
