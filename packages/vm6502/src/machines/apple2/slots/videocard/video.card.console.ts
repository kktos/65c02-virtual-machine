// The video card's console (docs/apple2/VIDEOCARD.md, The console): the //e's text in colours, the //e's own firmware
// printing it. PR#n hooks the card's ROM (video.card.rom.ts) in front of the firmware: the card takes the colour codes
// (Ctrl-F, Ctrl-B and a hex digit: the pen; Ctrl-C, a hex digit and a character: the cursor), the firmware gets the
// rest. And the card watches the text page on the bus
// ($400-$7FF, main and aux as the bus resolves them): what is written there takes the pen's colours in the colour
// plane, or the colours of the cell the character was just read from (a scroll's copy keeps them).

import { FONTS_ROW } from "./video.card.font";
import { BITMAP_WIDTH } from "./video.card.modes";
import { COLOUR_PLANE_BG, TEXT_ROWS, textCell } from "./video.card.text";

/** The plane PR#n sets when there is none: the 24 rows just above the fonts' (row 731, $391C0) */
export const CONSOLE_PLANE = (FONTS_ROW - TEXT_ROWS) * BITMAP_WIDTH;

/** The colour codes: the next character a hex digit, the pen's foreground or background */
export const CONSOLE_FG = 0x06;
export const CONSOLE_BG = 0x02;
/** The cursor code: then a hex digit (its flags, VideoCardCursor) and a character (its glyph) */
export const CONSOLE_CURSOR = 0x03;
/** `pending`: the cursor code's character comes next, its flags in the low byte */
const CURSOR_GLYPH = 0x100;

/** The cursor's flags (CURSOR, the console's Ctrl-C) */
// oxfmt-ignore
export const VideoCardCursor = {
	/** Its glyph XORed over the character; without it, shown in the character's place */
	OVERLAY: 0x01,
	/** Not blinking */
	STEADY:  0x02,
	/** Not shown */
	HIDDEN:  0x04,
} as const;
export const CURSOR_FLAGS = VideoCardCursor.OVERLAY | VideoCardCursor.STEADY | VideoCardCursor.HIDDEN;
/** The cursor at power on (replace mode): the //e's checkerboard, in the character's place, 16 frames on, 16 off */
export const CURSOR_GLYPH_DEFAULT = 0xff;
export const CURSOR_FLAGS_DEFAULT = 0;
export const CURSOR_FRAMES_DEFAULT = 16;
/** The cursor in insert mode (the line input's, the card's firmware): an underscore XORed over the character */
export const INSERT_CURSOR_GLYPH = 0xdf;

/** A text page byte just read: the cell (its plane offset) and the character, for the write that may copy it */
interface LastRead {
	cell: number;
	value: number;
}

/**
 * What the console keeps: the pen, the code waiting for its digit or character, whether the text page is watched, the
 * cursor
 */
export interface ConsoleState {
	fg: number;
	bg: number;
	/** CONSOLE_FG, CONSOLE_BG or CONSOLE_CURSOR: its digit comes next; CURSOR_GLYPH | flags: the character; 0: none */
	pending: number;
	/** The text page's writes coloured in the plane (COLOURS' TRACK) */
	tracking: boolean;
	/** The cursor's text page address (BASL + CH), drawn by the card while its input waits; -1: none */
	cursor: number;
	/** The character under it, as it was before RDKEY made it flash */
	cursorChar: number;
	/** Its glyph: a screen code, through the font shown */
	cursorGlyph: number;
	/** VideoCardCursor */
	cursorFlags: number;
	/** Frames on, then as many off, blinking */
	cursorFrames: number;
	/** The line input in insert mode (Open-Apple-E, the card's firmware): its cursor INSERT_CURSOR_GLYPH; else replace */
	insert: boolean;
}

export const initialConsole = (): ConsoleState => ({
	fg: 15,
	bg: 0,
	pending: 0,
	tracking: false,
	cursor: -1,
	cursorChar: 0xa0,
	cursorGlyph: CURSOR_GLYPH_DEFAULT,
	cursorFlags: CURSOR_FLAGS_DEFAULT,
	cursorFrames: CURSOR_FRAMES_DEFAULT,
	insert: false,
});

/** A hex digit's value (0-9, A-F, a-f; bit 7 ignored); -1 for another character */
function hexDigit(char: number) {
	const c = char & 0x7f;
	if (c >= 0x30 && c <= 0x39) return c - 0x30;
	const upper = c & 0xdf;
	if (upper >= 0x41 && upper <= 0x46) return upper - 0x41 + 10;
	return -1;
}

/**
 * A character sent to the card's output: taken (a code, its digit or character: the pen or the cursor set) or not
 * (the firmware prints it). A code not followed by a digit (the cursor's: by its flags, 0-7) is dropped, the
 * character after it printed. The cursor code's character is its glyph, whatever it is.
 */
export function consoleChar(state: ConsoleState, char: number) {
	if (state.pending) {
		const pending = state.pending;
		state.pending = 0;
		if (pending & CURSOR_GLYPH) {
			state.cursorFlags = pending & CURSOR_FLAGS;
			state.cursorGlyph = char;
			return true;
		}
		const digit = hexDigit(char);
		if (pending === CONSOLE_CURSOR && digit >= 0 && (digit & ~CURSOR_FLAGS) === 0) {
			state.pending = CURSOR_GLYPH | digit;
			return true;
		}
		if (pending !== CONSOLE_CURSOR && digit >= 0) {
			if (pending === CONSOLE_FG) state.fg = digit;
			else state.bg = digit;
			return true;
		}
	}
	const code = char & 0x7f;
	if (code === CONSOLE_FG || code === CONSOLE_BG || code === CONSOLE_CURSOR) {
		state.pending = code;
		return true;
	}
	return false;
}

/**
 * Watches the text page for the colour plane at `plane` (its VRAM offset): a read remembered, a write coloured. A
 * write of the character just read from another cell copies its colours (the firmware's scrolls: LDA (src),Y /
 * STA (dst),Y); to the cell just read, they stay (the cursor's blink, a character picked and printed back); any other
 * write takes the pen's. The screen holes are not cells: their accesses change nothing.
 */
export class TextWatcher {
	private lastRead: LastRead | undefined;

	constructor(
		private readonly vram: Uint8Array,
		private readonly state: ConsoleState,
	) {}

	public forget() {
		this.lastRead = undefined;
	}

	public access(plane: number, address: number, value: number, aux: boolean, write: boolean, is80Col: boolean) {
		const cell = textCell(address, aux, is80Col);
		if (cell < 0) return;
		if (!write) {
			this.lastRead = { cell, value };
			return;
		}
		const read = this.lastRead;
		this.lastRead = undefined;
		const at = plane + cell;
		if (read?.cell === cell) return;
		const vram = this.vram;
		if (read?.value === value) {
			const from = plane + read.cell;
			vram[at] = vram[from]!;
			vram[at + COLOUR_PLANE_BG] = vram[from + COLOUR_PLANE_BG]!;
			return;
		}
		vram[at] = this.state.fg;
		vram[at + COLOUR_PLANE_BG] = this.state.bg;
	}
}
