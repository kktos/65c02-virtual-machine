// The video card's tests draw as a program would: a command list (video.card.commands.ts) and its data in a 64K
// memory of their own, standing in for the //e's, run by the card's own runCommandList (its DMA reads that memory).

import type { VideoCard } from "../video.card";
import {
	type CommandTarget,
	runCommandList,
	VideoCardCmd,
	VideoCardRop,
	VideoCardText,
	VRAM_ROWS,
} from "../video.card.commands";
import { CYCLE_RANGES } from "../video.card.display";
import { FONT_8X8, FONT_CELL, FONT_ROM } from "../video.card.font";
import { BITMAP_WIDTH, defaultVideoCardPalette, type VideoCardMode } from "../video.card.modes";
import { hiddenSprites, type Sprite, SPRITE_ENTRY_SIZE } from "../video.card.sprites";

/** Called at each frame the card shows while its test is on: an animated test */
export type TestAnimation = () => void;

/** The default palette's IIgs colours (0-15) the tests use */
// oxfmt-ignore
export const Color = {
	BLACK: 0, DEEP_RED: 1, DARK_BLUE: 2, PURPLE: 3, DARK_GREEN: 4, DARK_GRAY: 5, MEDIUM_BLUE: 6, LIGHT_BLUE: 7,
	BROWN: 8, ORANGE: 9, LIGHT_GRAY: 10, PINK: 11, LIGHT_GREEN: 12, YELLOW: 13, AQUAMARINE: 14, WHITE: 15,
} as const;

/** The default palette's 6x6x6 colour cube: r, g, b 0-5 */
export const cube = (r: number, g: number, b: number) => 32 + r * 36 + g * 6 + b;

/** A w x h image, a byte a pixel, row after row: `pixel` at each (x, y) */
export function image(w: number, h: number, pixel: (x: number, y: number) => number) {
	const pixels = new Uint8Array(w * h);
	for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) pixels[y * w + x] = pixel(x, y);
	return pixels;
}

/** The x for `text` centred on `x` */
export const centred = (x: number, text: string) => x - (text.length * FONT_CELL) / 2;

/**
 * A test's start: the card in `mode`, the default palette; a list that clears the VRAM, sets the display start back
 * to 0, 0, stops the palette's cycling, hides the sprites, sets the ROM's font and the //e's colours back (what the
 * test before left)
 */
export function startTest(card: VideoCard, mode: VideoCardMode) {
	card.setMode(mode);
	card.palette.set(defaultVideoCardPalette());
	card.paletteDirty = true;
	const list = new TestList().fill(0, 0, BITMAP_WIDTH, VRAM_ROWS, Color.BLACK).display(0, 0);
	for (let range = 0; range < CYCLE_RANGES; range++) list.cycle(range, 0, 1, 0);
	return list.sprites(0, hiddenSprites()).font(0, FONT_ROM).colours(0);
}

/** The list from 0, its commands' data (bitmaps, pixels, sprite tables) from here */
const DATA_START = 0x4000;

export class TestList {
	private readonly memory = new Uint8Array(0x10000);
	private listEnd = 0;
	private dataEnd = DATA_START;

	private put(...bytes: number[]) {
		for (const byte of bytes) this.memory[this.listEnd++] = byte & 0xff;
	}

	private word(value: number) {
		this.put(value, value >> 8);
	}

	private rect(x: number, y: number, w: number, h: number) {
		for (const value of [x, y, w, h]) this.word(value);
	}

	/** `bytes` in the data area: their address */
	private data(bytes: ArrayLike<number>) {
		const address = this.dataEnd;
		this.memory.set(bytes, address);
		this.dataEnd += bytes.length;
		return address;
	}

	fill(x: number, y: number, w: number, h: number, color: number) {
		this.put(VideoCardCmd.FILL);
		this.rect(x, y, w, h);
		this.put(color);
		return this;
	}

	tile(x: number, y: number, w: number, h: number, tileX: number, tileY: number, tileW: number, tileH: number) {
		this.put(VideoCardCmd.TILE);
		this.rect(x, y, w, h);
		this.word(tileX);
		this.word(tileY);
		this.put(tileW, tileH);
		return this;
	}

	pat8(x: number, y: number, w: number, h: number, pattern: number[], fg: number, bg: number) {
		this.put(VideoCardCmd.PAT8);
		this.rect(x, y, w, h);
		this.put(...pattern, fg, bg);
		return this;
	}

	copy(x: number, y: number, w: number, h: number, srcX: number, srcY: number, rop: number, key = 0) {
		this.put(VideoCardCmd.COPY);
		this.rect(x, y, w, h);
		this.word(srcX);
		this.word(srcY);
		this.put(rop, key);
		return this;
	}

	/** 1bpp, `pitch` bytes a row; `bg` undefined: transparent */
	expand(
		x: number,
		y: number,
		w: number,
		h: number,
		bits: ArrayLike<number>,
		pitch: number,
		fg: number,
		bg?: number,
	) {
		const address = this.data(bits);
		this.put(VideoCardCmd.EXPAND);
		this.rect(x, y, w, h);
		this.word(address);
		this.word(pitch);
		this.put(fg, bg ?? 0, bg === undefined ? VideoCardRop.TRANSPARENT : 0);
		return this;
	}

	/**
	 * TEXT: `text` in a font (the ROM's by default), a cell `advance` dots wide; `bg` undefined: transparent. `flags`:
	 * VideoCardText's RAW and ALT, the characters then screen codes
	 */
	text(
		x: number,
		y: number,
		text: string | number[],
		fg: number,
		bg?: number,
		font = FONT_ROM,
		advance = 8,
		flags = 0,
	) {
		const chars = typeof text === "string" ? Array.from(text, (c) => c.charCodeAt(0)) : text;
		const address = this.data(chars);
		this.put(VideoCardCmd.TEXT);
		this.word(x);
		this.word(y);
		this.word(address);
		this.put(chars.length, font, advance, fg, bg ?? 0, flags | (bg === undefined ? VideoCardText.TRANSPARENT : 0));
		return this;
	}

	/** `text` in the card's 8x8 font (its ASCII, normal glyphs), by EXPAND; `bg` undefined: transparent */
	expandText(x: number, y: number, text: string, fg: number, bg?: number) {
		const bits = new Uint8Array(text.length * FONT_CELL);
		for (let i = 0; i < text.length; i++) {
			const glyph = ((text.charCodeAt(i) & 0x7f) | 0x80) * FONT_CELL;
			for (let line = 0; line < FONT_CELL; line++) bits[line * text.length + i] = FONT_8X8[glyph + line]!;
		}
		return this.expand(x, y, text.length * FONT_CELL, FONT_CELL, bits, text.length, fg, bg);
	}

	/** A byte a pixel, `pitch` bytes a row */
	upload(x: number, y: number, w: number, h: number, pixels: ArrayLike<number>, pitch: number) {
		const address = this.data(pixels);
		this.put(VideoCardCmd.UPLOAD);
		this.rect(x, y, w, h);
		this.word(address);
		this.word(pitch);
		return this;
	}

	display(row: number, x: number) {
		this.put(VideoCardCmd.DISPLAY);
		this.word(row);
		this.word(x);
		return this;
	}

	cycle(range: number, first: number, last: number, frames: number, flags = 0) {
		this.put(VideoCardCmd.CYCLE, range, first, last, frames, flags);
		return this;
	}

	sprites(first: number, sprites: readonly Sprite[]) {
		const table = new Uint8Array(sprites.length * SPRITE_ENTRY_SIZE);
		sprites.forEach(({ x, y, imageX, imageY, w, h, key, flags }, id) => {
			const words = [x, y, imageX, imageY];
			words.forEach((value, i) => table.set([value & 0xff, (value >> 8) & 0xff], id * SPRITE_ENTRY_SIZE + i * 2));
			table.set([w, h, key, flags], id * SPRITE_ENTRY_SIZE + 8);
		});
		const address = this.data(table);
		this.put(VideoCardCmd.SPRITES, first, sprites.length);
		this.word(address);
		return this;
	}

	/** FONT: `flags` (VideoCardFont), the font (0 to FONT_COUNT - 1, FONT_ROM) */
	font(flags: number, font: number) {
		this.put(VideoCardCmd.FONT, flags, font);
		return this;
	}

	/** COLOURS: `flags` (VideoCardColours), the colour plane's VRAM address */
	colours(flags: number, address = 0) {
		this.put(VideoCardCmd.COLOURS, flags);
		this.word(address);
		this.put(address >> 16);
		return this;
	}

	/** The list, ended, run by the card; a bad command is a bug in the test. Then empty, for the next one */
	run(card: CommandTarget) {
		this.memory[this.listEnd] = VideoCardCmd.END;
		const { error, at } = runCommandList(card, (address) => this.memory[address]!, 0);
		if (error) console.error(`Video card test: a bad command in its list (at ${at}, error ${error})`);
		this.listEnd = 0;
		this.dataEnd = DATA_START;
	}
}
