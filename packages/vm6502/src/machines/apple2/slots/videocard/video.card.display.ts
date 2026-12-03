// The video card's display (docs/apple2/VIDEOCARD.md): its own frame, timed like the //e's (262 lines of 65 cycles of the
// bus clock, not the CPU's: 60 Hz whatever the CPU's speed, see BUS_MHZ), the bitmap shown in lines 0-199, the
// vertical blank (VBL) in lines 200-261. At the VBL's start: the display start set by DISPLAY takes effect (no
// tearing), the palette's ranges cycle, and the VBL interrupt is raised.

import { BITMAP_HEIGHT, BITMAP_WIDTH } from "./video.card.modes";

export const CYCLES_PER_LINE = 65;
export const LINES_PER_FRAME = 262;
export const CYCLES_PER_FRAME = CYCLES_PER_LINE * LINES_PER_FRAME;
/** Where the VBL starts in a frame: after the bitmap's lines */
export const VBL_START = BITMAP_HEIGHT * CYCLES_PER_LINE;

/** VBL register: an interrupt is pending (set at each VBL's start, enabled or not; written 1: cleared) */
export const VBL_IRQ_PENDING = 0x80;
/** VBL register: the interrupt enabled (written: enables it, or not) */
export const VBL_IRQ_ENABLED = 0x40;
/** VBL register, read: in the vertical blank now */
export const VBL_ACTIVE = 0x01;

/** The palette's ranges cycling at once */
export const CYCLE_RANGES = 4;
/** CYCLE's flags: the colours move down the range (else up) */
export const CYCLE_BACKWARD = 0x01;

export interface CycleRange {
	first: number;
	last: number;
	/** A step every `frames` frames; 0: stopped */
	frames: number;
	backward: boolean;
	/** The frames since its last step */
	count: number;
}

export const stoppedRange = (): CycleRange => ({ first: 0, last: 0, frames: 0, backward: false, count: 0 });

/** Up: each entry gets the one before's colour, the first the last's; backward: the other way */
export function rotatePalette(palette: Uint8Array, { first, last, backward }: CycleRange) {
	const start = first * 4;
	const end = (last + 1) * 4;
	const range = palette.slice(start, end);
	if (backward) {
		palette.set(range.subarray(4), start);
		palette.set(range.subarray(0, 4), end - 4);
	} else {
		palette.set(range.subarray(0, range.length - 4), start + 4);
		palette.set(range.subarray(range.length - 4), start);
	}
}

/**
 * Row `y` of the bitmap's 320x200 as shown, into `out`: the VRAM's rows from `row`, wrapping at `rows`; each one from
 * column `x`, wrapping
 */
export function displayedRow(vram: Uint8Array, y: number, row: number, x: number, rows: number, out: Uint8Array) {
	const start = ((row + y) % rows) * BITMAP_WIDTH;
	out.set(vram.subarray(start + x, start + BITMAP_WIDTH), 0);
	out.set(vram.subarray(start, start + x), BITMAP_WIDTH - x);
}
