// The video card's modes and its palette at power on (VideoCard, its picture and its tests share them).

import { IIgsPaletteRGB } from "../../video/constants";

export const VideoCardMode = {
	/** The //e's modes: its text drawn by the card (TEXT320x200, TEXT640x200), the others by the motherboard */
	APPLE: 0,
	/** 320x200, a byte per pixel: an index in the card's palette. Left for APPLE by a //e mode switch (videoSwitch) */
	BITMAP_320X200X8: 1,
} as const;
export type VideoCardMode = (typeof VideoCardMode)[keyof typeof VideoCardMode];

export const BITMAP_WIDTH = 320;
export const BITMAP_HEIGHT = 200;

/**
 * The palette at power on, 256 RGBA entries: 0-15 the IIgs colours (the border's and the debug bar's while the
 * monitor uses the card's palette), 16-31 a grey ramp, 32-247 a 6x6x6 colour cube (32 + 36r + 6g + b), 248-255
 * the greys in between.
 */
export function defaultVideoCardPalette() {
	const palette = new Uint8Array(256 * 4);
	const set = (index: number, r: number, g: number, b: number) => palette.set([r, g, b, 0xff], index * 4);
	IIgsPaletteRGB.forEach(([r, g, b], i) => set(i, r, g, b));
	for (let i = 0; i < 16; i++) set(16 + i, i * 17, i * 17, i * 17);
	for (let r = 0; r < 6; r++)
		for (let g = 0; g < 6; g++) for (let b = 0; b < 6; b++) set(32 + r * 36 + g * 6 + b, r * 51, g * 51, b * 51);
	for (let i = 0; i < 8; i++) set(248 + i, 8 + i * 34, 8 + i * 34, 8 + i * 34);
	return palette;
}
