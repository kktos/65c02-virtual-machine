// The video card's console (docs/apple2/VIDEOCARD.md, The console): the //e's text in colours, the //e's own firmware
// printing it. PR#n hooks the card's ROM (video.card.rom.ts) in front of the firmware: the card takes the colour codes
// (Ctrl-F, Ctrl-B and a hex digit: the pen), the firmware gets the rest. And the card watches the text page on the bus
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

/** A text page byte just read: the cell (its plane offset) and the character, for the write that may copy it */
interface LastRead {
	cell: number;
	value: number;
}

/**
 * What the console keeps: the pen, the colour code waiting for its digit, whether the text page is watched, the
 * cursor
 */
export interface ConsoleState {
	fg: number;
	bg: number;
	/** CONSOLE_FG or CONSOLE_BG: its digit comes next; 0: none */
	pending: number;
	/** The text page's writes coloured in the plane (COLOURS' TRACK) */
	tracking: boolean;
	/** The cursor's text page address (BASL + CH), drawn blinking by the card while its input waits; -1: none */
	cursor: number;
}

export const initialConsole = (): ConsoleState => ({ fg: 15, bg: 0, pending: 0, tracking: false, cursor: -1 });

/** A hex digit's value (0-9, A-F, a-f; bit 7 ignored); -1 for another character */
function hexDigit(char: number) {
	const c = char & 0x7f;
	if (c >= 0x30 && c <= 0x39) return c - 0x30;
	const upper = c & 0xdf;
	if (upper >= 0x41 && upper <= 0x46) return upper - 0x41 + 10;
	return -1;
}

/**
 * A character sent to the card's output: taken (a colour code or its digit, the pen set) or not (the firmware prints
 * it). A colour code not followed by a digit is dropped, the character after it printed.
 */
export function consoleChar(state: ConsoleState, char: number) {
	if (state.pending) {
		const digit = hexDigit(char);
		const pending = state.pending;
		state.pending = 0;
		if (digit >= 0) {
			if (pending === CONSOLE_FG) state.fg = digit;
			else state.bg = digit;
			return true;
		}
	}
	const code = char & 0x7f;
	if (code === CONSOLE_FG || code === CONSOLE_BG) {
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
