// The video card's text: the //e's text page, drawn by the card with its 8x8 font (video.card.font.ts) instead of the
// motherboard's 14x16 glyphs. 40 columns at 320x200, 80 at 640x200: an 80-column dot is half as wide, as on the //e.
// Drawn at 640x200 either way (a 40-column dot two pixels wide). 24 rows of 8 lines: 192 of the 200, 4 lines of
// background above and below. The page, the charset, the flashing and the colours are the //e's, as the motherboard
// draws them. The glyphs: the ROM's, or a RAM font in the VRAM (FONT, video.card.font.ts), the //e's hardware's
// numbering: the primary charset's codes as they are, flashing by inverting their dots; the alt charset's $40-$7F
// from 256. Their colours: the //e's, or a colour plane in the VRAM (COLOURS), a foreground and a background a cell.

import { ALT_GLYPH_BASE, GLYPH_MAPS } from "../../video/charset";
import { textScreenLineOffsets } from "../../video/constants";
import type { AppleFrame } from "../../video/picture";
import { FONT_8X8, FONT_CELL } from "./video.card.font";
import { BITMAP_HEIGHT, BITMAP_WIDTH } from "./video.card.modes";

export const TEXT_ROWS = 24;
/** The text's pixels: 640x200 */
export const TEXT_WIDTH = 640;
export const TEXT_HEIGHT = BITMAP_HEIGHT;
/** The text's lines: 192, where DISPLAY's scrolling wraps */
export const TEXT_LINES = TEXT_ROWS * FONT_CELL;
/** The first line of row 0 */
export const TEXT_TOP = (TEXT_HEIGHT - TEXT_LINES) / 2;
/** In the colour plane (COLOURS), a row's backgrounds: after its 80 foregrounds, a row every 320 bytes */
export const COLOUR_PLANE_BG = 80;
/** The colour plane's bytes from its address: 24 rows of 320, the last one's 160 */
export const COLOUR_PLANE_SIZE = (TEXT_ROWS - 1) * BITMAP_WIDTH + 2 * COLOUR_PLANE_BG;
/** Frames between two flips of the flashing characters (the motherboard's text renderer's), and of the cursor */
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
 * textAddress's inverse for page 1 ($400-$7FF): the cell a byte of it is, as its offset in the colour plane
 * (row * 320 + col); -1 for a screen hole, or for aux memory in 40 columns (not shown)
 */
export function textCell(address: number, aux: boolean, is80Col: boolean) {
	const offset = address - 0x400;
	const inBlock = offset & 0x7f;
	if (inBlock >= 120 || (aux && !is80Col)) return -1;
	const row = Math.floor(inBlock / 40) * 8 + (offset >> 7);
	const x = inBlock % 40;
	const col = is80Col ? x * 2 + (aux ? 0 : 1) : x;
	return row * BITMAP_WIDTH + col;
}

/**
 * The console's cursor, as drawn: its cell's address (40 columns, main memory), the character there (the one before
 * RDKEY made it flash), the cursor's glyph when shown (undefined: the blink's off phase), XORed over the character
 * (`overlay`) or in its place
 */
export interface TextCursor {
	address: number;
	char: number;
	glyph?: number;
	overlay: boolean;
}

/** The codes the //e's alt charset and its flashing apply to: $40-$7F */
const isFlashingCode = (code: number) => (code & 0xc0) === 0x40;

/** A RAM font's glyph for each code, a charset's: the primary's the code itself, the alt's $40-$7F from 256 */
export const RAM_MAPS = {
	primary: Uint16Array.from({ length: 256 }, (_, code) => code),
	alt: Uint16Array.from({ length: 256 }, (_, code) => (isFlashingCode(code) ? ALT_GLYPH_BASE + code - 0x40 : code)),
};

/** Code -> glyph: a RAM font's by charset; the ROM's by charset and flash phase (it has the inverse glyphs) */
function glyphMap(isRamFont: boolean, isAltCharset: boolean, flashOn: boolean) {
	if (isRamFont) return isAltCharset ? RAM_MAPS.alt : RAM_MAPS.primary;
	if (isAltCharset) return GLYPH_MAPS.alt;
	return flashOn ? GLYPH_MAPS.primaryInverse : GLYPH_MAPS.primaryNormal;
}

/**
 * Draws the text page into `pixels` (640x200, a palette index a pixel). `ram`: from $0000 of main memory, aux at
 * $10000. `flashOn`: the flashing characters ($40-$7F of the primary charset) shown inverse, normal otherwise.
 * `ramFont`: the RAM font's FONT_SIZE bytes; the ROM's without one. `colours`: the colour plane's COLOUR_PLANE_SIZE
 * bytes, the cell (row, col)'s foreground at row * 320 + col, its background COLOUR_PLANE_BG further; the //e's
 * colours without one (and above and below the rows with one). `cursor`: the console's, in its cell's colours.
 */
export function drawTextPage(
	pixels: Uint8Array,
	ram: Uint8Array,
	frame: TextFrame,
	flashOn: boolean,
	ramFont?: Uint8Array,
	colours?: Uint8Array,
	cursor?: TextCursor,
) {
	const { is80Col, isPage2, isAltCharset, bgIdx, fgIdx } = frame;
	const font = ramFont ?? FONT_8X8;
	const map = glyphMap(ramFont !== undefined, isAltCharset, flashOn);
	// A RAM font's flashing characters, on: their dots inverted (the ROM has their inverse glyphs)
	const flashing = ramFont !== undefined && !isAltCharset && flashOn;
	const cols = textColumns(is80Col);
	// Pixels a dot: 2 in 40 columns
	const dotWidth = TEXT_WIDTH / (cols * FONT_CELL);
	const cellWidth = FONT_CELL * dotWidth;
	pixels.fill(bgIdx, 0, TEXT_TOP * TEXT_WIDTH);
	pixels.fill(bgIdx, (TEXT_TOP + TEXT_ROWS * FONT_CELL) * TEXT_WIDTH);

	for (let row = 0; row < TEXT_ROWS; row++) {
		const top = (TEXT_TOP + row * FONT_CELL) * TEXT_WIDTH;
		for (let col = 0; col < cols; col++) {
			const at = row * BITMAP_WIDTH + col;
			const fg = colours ? colours[at]! : fgIdx;
			const bg = colours ? colours[at + COLOUR_PLANE_BG]! : bgIdx;
			const address = textAddress(row, col, is80Col, isPage2);
			const atCursor = address === cursor?.address;
			let code = atCursor ? cursor!.char : (ram[address] ?? 0);
			// The cursor's glyph XORed over the character: OVERLAY
			let over = -1;
			if (atCursor && cursor!.glyph !== undefined) {
				if (cursor!.overlay) over = map[cursor!.glyph]! * FONT_CELL;
				else code = cursor!.glyph;
			}
			const glyph = map[code]! * FONT_CELL;
			const invert = flashing && isFlashingCode(code) ? 0xff : 0;
			let dst = top + col * cellWidth;
			for (let line = 0; line < FONT_CELL; line++, dst += TEXT_WIDTH) {
				const bits = font[glyph + line]! ^ invert ^ (over < 0 ? 0 : font[over + line]!);
				for (let x = 0; x < cellWidth; x++) pixels[dst + x] = bits & (0x80 >> ((x / dotWidth) | 0)) ? fg : bg;
			}
		}
	}
}
