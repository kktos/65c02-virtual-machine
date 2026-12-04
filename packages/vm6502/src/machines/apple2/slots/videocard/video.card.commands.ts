// The video card's command list (docs/apple2/VIDEOCARD.md): commands in the //e's memory, read by DMA from CMD_PTR when the
// 6502 writes GO, run one after the other until END. The VRAM is a 320-wide surface (VRAM_ROWS rows): the bitmap is
// its first 200 rows, the rest off screen. A rect is clipped to it; a pattern is anchored to it (to its 0, 0), so
// fills side by side join up. COPY moves a rect within the VRAM, a raster op and a transparent colour on the way.
// EXPAND and UPLOAD take their pixels from the //e's memory, by DMA too: 1bpp in two colours, or a byte each.
// DISPLAY and CYCLE set the display (video.card.display.ts): where the picture starts, the palette's cycling.
// SPRITES sets the sprites (video.card.sprites.ts) from a table in the //e's memory, read by DMA. FONT sets the
// //e's text's font: the ROM's or one of the VRAM's, which it can load with the ROM's glyphs (video.card.font.ts).
// COLOURS sets the //e's text's colours: the //e's, or a colour plane in the VRAM, a cell's own (video.card.text.ts).
// TEXT draws a string from the //e's memory in one of the card's fonts: EXPAND, the glyphs the card's own.
// CURSOR sets the console's 40-column cursor (video.card.console.ts): its glyph, how it is drawn, its blink.

import { BITMAP_WIDTH } from "./video.card.modes";
import { CYCLE_BACKWARD, CYCLE_RANGES } from "./video.card.display";
import { FONT_CELL, FONT_COUNT, FONT_FROM_ROM, FONT_ROM, fontAddress } from "./video.card.font";
import { VRAM_SIZE } from "./video.card.regs";
import { COLOUR_PLANE_SIZE, RAM_MAPS } from "./video.card.text";
import { CURSOR_FLAGS, VideoCardCursor } from "./video.card.console";
import {
	decodeSprite,
	SPRITE_COUNT,
	SPRITE_ENTRY_SIZE,
	SPRITE_FLAGS,
	SpriteFlag,
	type Sprite,
} from "./video.card.sprites";

/** The VRAM's full rows, 320 bytes each */
export const VRAM_ROWS = Math.floor(VRAM_SIZE / BITMAP_WIDTH);

// oxfmt-ignore
export const VideoCardCmd = {
	/** The end of the list */
	END:   0x00,
	/** A rect in a colour: x, y, w, h (16 bits each), colour */
	FILL:  0x01,
	/** A rect, a VRAM tile repeated over it: x, y, w, h, the tile's x, y (16 bits each), w, h (1-255) */
	TILE:  0x02,
	/** A rect, an 8x8 1bpp pattern over it: x, y, w, h, the pattern's 8 rows (bit 7 the left pixel), fg, bg colours */
	PAT8:  0x03,
	/** A rect from another: x, y, w, h, the source's x, y (16 bits each), the op (VideoCardRop), the transparent colour */
	COPY:  0x04,
	/**
	 * A rect from 1bpp in the //e's memory (bit 7 the left pixel): x, y, w, h, its address, its pitch (bytes from a row
	 * to the next; 16 bits each), fg, bg colours, flags (VideoCardRop.TRANSPARENT: the bg pixels left out)
	 */
	EXPAND: 0x05,
	/** A rect from bytes in the //e's memory: x, y, w, h, their address, their pitch (16 bits each) */
	UPLOAD: 0x06,
	/** The display start, from the next VBL: its row (0-408), its column (0-319), 16 bits each */
	DISPLAY: 0x07,
	/** A palette range cycling: the range (0-3), its first and last entries, frames a step (0: stop), flags */
	CYCLE: 0x08,
	/** Sprites from a table in the //e's memory, from the next VBL: the first's id, their count, the table's address */
	SPRITES: 0x09,
	/** The //e's text's font, from the next VBL: flags (VideoCardFont), the font (0 to FONT_COUNT - 1, FONT_ROM) */
	FONT: 0x0a,
	/**
	 * The //e's text's colours, from the next VBL: flags (VideoCardColours), the colour plane's VRAM address (18 bits:
	 * 3 bytes, low first), used by ON only
	 */
	COLOURS: 0x0b,
	/**
	 * A string from the //e's memory in a font's glyphs, a cell `advance` dots wide, 8 high: x, y, the string's address
	 * (16 bits each), its length (0: up to a 0 byte), the font (0 to FONT_COUNT - 1, FONT_ROM), the advance (1-255),
	 * fg, bg colours, flags (VideoCardText)
	 */
	TEXT: 0x0c,
	/**
	 * The console's cursor (40 columns), at once: its glyph (a screen code, through the font shown), flags
	 * (VideoCardCursor), frames on then off blinking (1-255; any with STEADY or HIDDEN)
	 */
	CURSOR: 0x0d,
} as const;

/** FONT's flags */
export const VideoCardFont = {
	/** The ROM's glyphs written in the RAM font first, laid out as one (FONT_FROM_ROM): a font to edit */
	LOAD_ROM: 0x80,
} as const;
const FONT_FLAGS = VideoCardFont.LOAD_ROM;

/** TEXT's flags */
// oxfmt-ignore
export const VideoCardText = {
	/** The characters are screen codes, a RAM font's numbering (inverse, flashing shown normal); without it, ASCII */
	RAW:         0x01,
	/** With RAW: the alt charset's, $40-$7F the mouse text and the inverse lowercase */
	ALT:         0x02,
	/** The bg pixels left out */
	TRANSPARENT: 0x80,
} as const;
const TEXT_FLAGS = VideoCardText.RAW | VideoCardText.ALT | VideoCardText.TRANSPARENT;
/** TEXT: a string's characters, at most (its length's, or up to a 0) */
const TEXT_MAX = 255;

/** COLOURS' flags */
export const VideoCardColours = {
	/** The colour plane at the address (COLOUR_PLANE_SIZE bytes); without it, the //e's colours */
	ON: 0x01,
	/**
	 * With ON, the text page watched: a character written there coloured in the plane, the pen's colours or those of
	 * the cell it was read from (the console, video.card.console.ts); without ON, nothing watched
	 */
	TRACK: 0x02,
} as const;
const COLOURS_FLAGS = VideoCardColours.ON | VideoCardColours.TRACK;

/** What the commands act on: the VRAM, the display */
export interface CommandTarget {
	vram: Uint8Array;
	setDisplay(row: number, x: number): void;
	setCycle(range: number, first: number, last: number, frames: number, backward: boolean): void;
	setSprites(first: number, sprites: Sprite[]): void;
	/** `address`: the RAM font's; undefined: the ROM's */
	setFont(address: number | undefined): void;
	/** `address`: the colour plane's; undefined: the //e's colours. `track`: the text page watched (with a plane) */
	setColours(address: number | undefined, track: boolean): void;
	setCursor(glyph: number, flags: number, frames: number): void;
}

/** COPY's op: what a source pixel does to the destination's (bits 0-1) */
// oxfmt-ignore
export const VideoCardRop = {
	COPY: 0,
	XOR:  1,
	OR:   2,
	AND:  3,
	/** Or'd in: the source pixels of the transparent colour are left out */
	TRANSPARENT: 0x80,
} as const;

const ROP_OP = 0x03;

/**
 * Why a list stopped, in STATUS's bits 0-3 with STATUS_ERROR, CMD then at the command: each command its own codes
 * from 1, the list's own from $F down
 */
// oxfmt-ignore
export const VideoCardError = {
	NONE: 0x0,
	/** An unknown opcode */
	OPCODE: 0xf,
	/** No END in 64K bytes (CMD: the list's start, where it came back to) */
	NO_END: 0xe,
	TILE: {
		/** The tile's w or h 0 */
		EMPTY:       0x1,
		/** The tile off the surface */
		OFF_SURFACE: 0x2,
	},
	COPY: {
		/** The op's unknown bits set */
		OP: 0x1,
	},
	EXPAND: {
		/** The flags' unknown bits set */
		FLAGS: 0x1,
	},
	DISPLAY: {
		/** The row past the VRAM's */
		ROW:    0x1,
		/** The column past the VRAM's */
		COLUMN: 0x2,
	},
	CYCLE: {
		/** The range past CYCLE_RANGES */
		RANGE:   0x1,
		/** The first entry not below the last */
		ENTRIES: 0x2,
		/** The flags' unknown bits set */
		FLAGS:   0x3,
	},
	SPRITES: {
		/** first + count over SPRITE_COUNT */
		COUNT:       0x1,
		/** An entry's unknown flags */
		FLAGS:       0x2,
		/** A shown entry's image empty */
		EMPTY:       0x3,
		/** A shown entry's image off the surface */
		OFF_SURFACE: 0x4,
	},
	FONT: {
		/** The flags' unknown bits set; LOAD_ROM with the ROM's font */
		FLAGS: 0x1,
		/** No such font: neither a RAM one's number nor FONT_ROM */
		FONT:  0x2,
	},
	COLOURS: {
		/** The flags' unknown bits set */
		FLAGS:   0x1,
		/** The plane past the VRAM's end (ON) */
		ADDRESS: 0x2,
	},
	TEXT: {
		/** The flags' unknown bits set; ALT without RAW */
		FLAGS:   0x1,
		/** No such font: neither a RAM one's number nor FONT_ROM */
		FONT:    0x2,
		/** The advance 0 */
		ADVANCE: 0x3,
	},
	CURSOR: {
		/** The flags' unknown bits set */
		FLAGS:  0x1,
		/** The frames 0, blinking */
		FRAMES: 0x2,
	},
} as const;

/** The parameters' size of each command, its opcode excluded */
const PARAMS_SIZE: Record<number, number> = {
	[VideoCardCmd.FILL]: 9,
	[VideoCardCmd.TILE]: 14,
	[VideoCardCmd.PAT8]: 18,
	[VideoCardCmd.COPY]: 14,
	[VideoCardCmd.EXPAND]: 15,
	[VideoCardCmd.UPLOAD]: 12,
	[VideoCardCmd.DISPLAY]: 4,
	[VideoCardCmd.CYCLE]: 5,
	[VideoCardCmd.SPRITES]: 4,
	[VideoCardCmd.FONT]: 2,
	[VideoCardCmd.COLOURS]: 4,
	[VideoCardCmd.TEXT]: 12,
	[VideoCardCmd.CURSOR]: 3,
};

/**
 * What the list did: the bytes read, the list's and the commands' data (the cycles taken from the 6502); on a bad
 * command, why it stopped (VideoCardError; NONE: it ran to END) and where, the command's address
 */
export interface ListResult {
	bytesRead: number;
	error: number;
	at: number;
}

interface Rect {
	x: number;
	y: number;
	w: number;
	h: number;
}

/** A byte of the //e's memory, read by DMA; addresses wrap at $FFFF */
type Dma = (address: number) => number;

/** `read`: a byte of the //e's memory (the DMA); the list from `address` */
export function runCommandList(card: CommandTarget, read: (address: number) => number, address: number): ListResult {
	let bytesRead = 0;
	const dma: Dma = (at) => {
		bytesRead++;
		return read(at & 0xffff);
	};
	let listRead = 0;
	const next = () => dma(address + listRead++);
	// A list is no longer than the 6502's memory
	while (listRead < 0x10000) {
		const at = (address + listRead) & 0xffff;
		const opcode = next();
		if (opcode === VideoCardCmd.END) return { bytesRead, error: VideoCardError.NONE, at };
		const size = PARAMS_SIZE[opcode];
		if (size === undefined) return { bytesRead, error: VideoCardError.OPCODE, at };
		const params = Array.from({ length: size }, next);
		const error = runCommand(card, dma, opcode, params);
		if (error) return { bytesRead, error, at };
	}
	return { bytesRead, error: VideoCardError.NO_END, at: address & 0xffff };
}

const word = (params: number[], at: number) => params[at]! | (params[at + 1]! << 8);

/** The rect at params[0..7], clipped to the VRAM's surface; undefined when nothing is left */
function clippedRect(params: number[]): Rect | undefined {
	const x = word(params, 0);
	const y = word(params, 2);
	const w = Math.min(word(params, 4), BITMAP_WIDTH - x);
	const h = Math.min(word(params, 6), VRAM_ROWS - y);
	return w > 0 && h > 0 ? { x, y, w, h } : undefined;
}

/** A bad parameter's VideoCardError, the command's own; NONE: the command ran */
function runCommand(card: CommandTarget, dma: Dma, opcode: number, params: number[]): number {
	const { vram } = card;
	const rect = clippedRect(params);
	switch (opcode) {
		case VideoCardCmd.FILL:
			if (rect) fill(vram, rect, params[8]!);
			return VideoCardError.NONE;
		case VideoCardCmd.TILE: {
			const tile = { x: word(params, 8), y: word(params, 10), w: params[12]!, h: params[13]! };
			if (tile.w === 0 || tile.h === 0) return VideoCardError.TILE.EMPTY;
			if (tile.x + tile.w > BITMAP_WIDTH || tile.y + tile.h > VRAM_ROWS) return VideoCardError.TILE.OFF_SURFACE;
			if (rect) fillTile(vram, rect, tile);
			return VideoCardError.NONE;
		}
		case VideoCardCmd.PAT8:
			if (rect) fillPattern(vram, rect, params.slice(8, 16), params[16]!, params[17]!);
			return VideoCardError.NONE;
		case VideoCardCmd.COPY: {
			const rop = params[12]!;
			if (rop & ~(ROP_OP | VideoCardRop.TRANSPARENT)) return VideoCardError.COPY.OP;
			if (rect) copy(vram, rect, word(params, 8), word(params, 10), rop, params[13]!);
			return VideoCardError.NONE;
		}
		case VideoCardCmd.EXPAND: {
			const flags = params[14]!;
			if (flags & ~VideoCardRop.TRANSPARENT) return VideoCardError.EXPAND.FLAGS;
			const transparent = (flags & VideoCardRop.TRANSPARENT) !== 0;
			if (rect) expand(vram, dma, rect, word(params, 8), word(params, 10), params[12]!, params[13]!, transparent);
			return VideoCardError.NONE;
		}
		case VideoCardCmd.UPLOAD:
			if (rect) upload(vram, dma, rect, word(params, 8), word(params, 10));
			return VideoCardError.NONE;
		case VideoCardCmd.DISPLAY: {
			const row = word(params, 0);
			const x = word(params, 2);
			if (row >= VRAM_ROWS) return VideoCardError.DISPLAY.ROW;
			if (x >= BITMAP_WIDTH) return VideoCardError.DISPLAY.COLUMN;
			card.setDisplay(row, x);
			return VideoCardError.NONE;
		}
		case VideoCardCmd.CYCLE: {
			const [range, first, last, frames, flags] = params as [number, number, number, number, number];
			if (range >= CYCLE_RANGES) return VideoCardError.CYCLE.RANGE;
			if (first >= last) return VideoCardError.CYCLE.ENTRIES;
			if (flags & ~CYCLE_BACKWARD) return VideoCardError.CYCLE.FLAGS;
			card.setCycle(range, first, last, frames, (flags & CYCLE_BACKWARD) !== 0);
			return VideoCardError.NONE;
		}
		case VideoCardCmd.SPRITES: {
			const [first, count] = params as [number, number];
			if (first + count > SPRITE_COUNT) return VideoCardError.SPRITES.COUNT;
			const sprites = readSprites(dma, word(params, 2), count);
			if (typeof sprites === "number") return sprites;
			card.setSprites(first, sprites);
			return VideoCardError.NONE;
		}
		case VideoCardCmd.FONT: {
			const [flags, font] = params as [number, number];
			if (flags & ~FONT_FLAGS) return VideoCardError.FONT.FLAGS;
			if (font === FONT_ROM) {
				if (flags) return VideoCardError.FONT.FLAGS;
				card.setFont(undefined);
				return VideoCardError.NONE;
			}
			if (font >= FONT_COUNT) return VideoCardError.FONT.FONT;
			if (flags & VideoCardFont.LOAD_ROM) vram.set(FONT_FROM_ROM, fontAddress(font));
			card.setFont(fontAddress(font));
			return VideoCardError.NONE;
		}
		case VideoCardCmd.COLOURS: {
			const flags = params[0]!;
			const address = word(params, 1) | (params[3]! << 16);
			if (flags & ~COLOURS_FLAGS) return VideoCardError.COLOURS.FLAGS;
			const on = (flags & VideoCardColours.ON) !== 0;
			if (on && address + COLOUR_PLANE_SIZE > VRAM_SIZE) return VideoCardError.COLOURS.ADDRESS;
			card.setColours(on ? address : undefined, on && (flags & VideoCardColours.TRACK) !== 0);
			return VideoCardError.NONE;
		}
		case VideoCardCmd.TEXT: {
			const [length, font, advance, fg, bg, flags] = params.slice(6) as [
				number,
				number,
				number,
				number,
				number,
				number,
			];
			if (flags & ~TEXT_FLAGS) return VideoCardError.TEXT.FLAGS;
			if (flags & VideoCardText.ALT && !(flags & VideoCardText.RAW)) return VideoCardError.TEXT.FLAGS;
			if (font >= FONT_COUNT && font !== FONT_ROM) return VideoCardError.TEXT.FONT;
			if (advance === 0) return VideoCardError.TEXT.ADVANCE;
			const glyphs = font === FONT_ROM ? FONT_FROM_ROM : vram.subarray(fontAddress(font));
			text(
				vram,
				dma,
				{ x: word(params, 0), y: word(params, 2) },
				word(params, 4),
				length,
				glyphs,
				advance,
				fg,
				bg,
				flags,
			);
			return VideoCardError.NONE;
		}
		case VideoCardCmd.CURSOR: {
			const [glyph, flags, frames] = params as [number, number, number];
			if (flags & ~CURSOR_FLAGS) return VideoCardError.CURSOR.FLAGS;
			const blinking = !(flags & (VideoCardCursor.STEADY | VideoCardCursor.HIDDEN));
			if (blinking && frames === 0) return VideoCardError.CURSOR.FRAMES;
			card.setCursor(glyph, flags, frames);
			return VideoCardError.NONE;
		}
	}
	return VideoCardError.OPCODE;
}

function fill(vram: Uint8Array, { x, y, w, h }: Rect, colour: number) {
	for (let row = y; row < y + h; row++) vram.fill(colour, row * BITMAP_WIDTH + x, row * BITMAP_WIDTH + x + w);
}

/** The tile's pixel at (col mod w, row mod h) for each of the rect's (col, row); the tile read first (may overlap) */
function fillTile(vram: Uint8Array, { x, y, w, h }: Rect, tile: Rect) {
	const pixels = new Uint8Array(tile.w * tile.h);
	for (let row = 0; row < tile.h; row++) {
		const src = (tile.y + row) * BITMAP_WIDTH + tile.x;
		pixels.set(vram.subarray(src, src + tile.w), row * tile.w);
	}
	for (let row = y; row < y + h; row++) {
		const line = (row % tile.h) * tile.w;
		const dst = row * BITMAP_WIDTH;
		for (let col = x; col < x + w; col++) vram[dst + col] = pixels[line + (col % tile.w)]!;
	}
}

function fillPattern(vram: Uint8Array, { x, y, w, h }: Rect, pattern: number[], fg: number, bg: number) {
	for (let row = y; row < y + h; row++) {
		const bits = pattern[row & 7]!;
		const dst = row * BITMAP_WIDTH;
		for (let col = x; col < x + w; col++) vram[dst + col] = bits & (0x80 >> (col & 7)) ? fg : bg;
	}
}

/**
 * The rect from (srcX, srcY), clipped to the surface on both sides; the source read first (they may overlap: a
 * scroll). `rop`: the op, and the transparent colour `key` left out with VideoCardRop.TRANSPARENT.
 */
function copy(vram: Uint8Array, dst: Rect, srcX: number, srcY: number, rop: number, key: number) {
	const w = Math.min(dst.w, BITMAP_WIDTH - srcX);
	const h = Math.min(dst.h, VRAM_ROWS - srcY);
	if (w <= 0 || h <= 0) return;
	const pixels = new Uint8Array(w * h);
	for (let row = 0; row < h; row++) {
		const src = (srcY + row) * BITMAP_WIDTH + srcX;
		pixels.set(vram.subarray(src, src + w), row * w);
	}
	const op = rop & ROP_OP;
	const transparent = (rop & VideoCardRop.TRANSPARENT) !== 0;
	if (op === VideoCardRop.COPY && !transparent) {
		for (let row = 0; row < h; row++)
			vram.set(pixels.subarray(row * w, (row + 1) * w), (dst.y + row) * BITMAP_WIDTH + dst.x);
		return;
	}
	for (let row = 0; row < h; row++) {
		const line = (dst.y + row) * BITMAP_WIDTH + dst.x;
		for (let col = 0; col < w; col++) {
			const pixel = pixels[row * w + col]!;
			if (transparent && pixel === key) continue;
			const at = line + col;
			if (op === VideoCardRop.COPY) vram[at] = pixel;
			else if (op === VideoCardRop.XOR) vram[at]! ^= pixel;
			else if (op === VideoCardRop.OR) vram[at]! |= pixel;
			else vram[at]! &= pixel;
		}
	}
}

/**
 * 1bpp from `address`, a row every `pitch` bytes, bit 7 the left pixel: fg where set, bg (or nothing, `transparent`)
 * where not. Only the bytes of the clipped rect are read.
 */
function expand(
	vram: Uint8Array,
	dma: Dma,
	{ x, y, w, h }: Rect,
	address: number,
	pitch: number,
	fg: number,
	bg: number,
	transparent: boolean,
) {
	for (let row = 0; row < h; row++) {
		const line = (y + row) * BITMAP_WIDTH + x;
		let bits = 0;
		for (let col = 0; col < w; col++) {
			if ((col & 7) === 0) bits = dma(address + row * pitch + (col >> 3));
			if (bits & (0x80 >> (col & 7))) vram[line + col] = fg;
			else if (!transparent) vram[line + col] = bg;
		}
	}
}

/** Bytes from `address`, a row every `pitch` bytes; only the clipped rect's read */
function upload(vram: Uint8Array, dma: Dma, { x, y, w, h }: Rect, address: number, pitch: number) {
	for (let row = 0; row < h; row++) {
		const line = (y + row) * BITMAP_WIDTH + x;
		for (let col = 0; col < w; col++) vram[line + col] = dma(address + row * pitch + col);
	}
}

/**
 * `count` entries from `address`, all read before any is set; a VideoCardError: the first bad one's (unknown flags;
 * shown, an empty image or one off the surface). A hidden one's other fields are not checked: a table of zeros hides
 * them all.
 */
function readSprites(dma: Dma, address: number, count: number): Sprite[] | number {
	const sprites = Array.from({ length: count }, (_, id) => {
		const at = address + id * SPRITE_ENTRY_SIZE;
		return decodeSprite(Array.from({ length: SPRITE_ENTRY_SIZE }, (_, i) => dma(at + i)));
	});
	for (const sprite of sprites) {
		const error = spriteError(sprite);
		if (error) return error;
	}
	return sprites;
}

/** The entry's VideoCardError, NONE when good */
function spriteError({ imageX, imageY, w, h, flags }: Sprite) {
	if (flags & ~SPRITE_FLAGS) return VideoCardError.SPRITES.FLAGS;
	if (!(flags & SpriteFlag.VISIBLE)) return VideoCardError.NONE;
	if (w === 0 || h === 0) return VideoCardError.SPRITES.EMPTY;
	if (imageX + w > BITMAP_WIDTH || imageY + h > VRAM_ROWS) return VideoCardError.SPRITES.OFF_SURFACE;
	return VideoCardError.NONE;
}

/** A TEXT character's glyph: ASCII, its normal one (bit 7 ignored); RAW, the screen code's, in the primary or the alt charset */
function textGlyph(char: number, flags: number) {
	if (!(flags & VideoCardText.RAW)) return char | 0x80;
	return flags & VideoCardText.ALT ? RAM_MAPS.alt[char]! : char;
}

/**
 * The string at `address` (`length` characters, 0: up to a 0 byte, TEXT_MAX at most) from (x, y), a cell `advance`
 * dots wide each: a glyph's 8 dots (`glyphs`, a font's), bg past them; clipped to the surface. The characters drawn
 * only are read: none when the row is off the surface, none past its right edge.
 */
function text(
	vram: Uint8Array,
	dma: Dma,
	{ x, y }: { x: number; y: number },
	address: number,
	length: number,
	glyphs: Uint8Array,
	advance: number,
	fg: number,
	bg: number,
	flags: number,
) {
	const h = Math.min(FONT_CELL, VRAM_ROWS - y);
	if (h <= 0) return;
	const transparent = (flags & VideoCardText.TRANSPARENT) !== 0;
	const count = length || TEXT_MAX;
	for (let i = 0, left = x; i < count && left < BITMAP_WIDTH; i++, left += advance) {
		const char = dma(address + i);
		if (length === 0 && char === 0) return;
		const glyph = textGlyph(char, flags) * FONT_CELL;
		const w = Math.min(advance, BITMAP_WIDTH - left);
		for (let row = 0; row < h; row++) {
			const bits = glyphs[glyph + row]!;
			const line = (y + row) * BITMAP_WIDTH + left;
			for (let col = 0; col < w; col++) {
				if (col < FONT_CELL && bits & (0x80 >> col)) vram[line + col] = fg;
				else if (!transparent) vram[line + col] = bg;
			}
		}
	}
}
