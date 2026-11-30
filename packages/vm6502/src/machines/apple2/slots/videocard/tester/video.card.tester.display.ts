// The video card's display tests: its palette cycling (CYCLE), its hardware scrolling (DISPLAY, animated).

import type { VideoCard } from "../video.card";
import { VRAM_ROWS } from "../video.card.commands";
import { CYCLE_BACKWARD } from "../video.card.display";
import { BITMAP_WIDTH, VideoCardMode } from "../video.card.modes";
import { Color, image, startTest, type TestAnimation, type TestList } from "./video.card.tester.list";

/** A colour of the hue wheel, 0-1: r, g, b 0-255 */
function hue(h: number): [number, number, number] {
	const channel = (offset: number) => {
		const k = (h * 6 + offset) % 6;
		return Math.round(255 * (1 - Math.max(0, Math.min(k, 4 - k, 1))));
	};
	return [channel(5), channel(3), channel(1)];
}

/** A ramp from `from` to `to` and back, `count` entries */
function ramp(from: number[], to: number[], count: number): [number, number, number][] {
	return Array.from({ length: count }, (_, i) => {
		const t = 1 - Math.abs((i / count) * 2 - 1);
		return [0, 1, 2].map((c) => Math.round(from[c]! + (to[c]! - from[c]!) * t)) as [number, number, number];
	});
}

const BAND_HEIGHT = 34;
const BAND_SPACING = 46;

/** The cycling test's bands: a range each, its entries' colours and its pixels (palette entries, from `first`) */
const BANDS = [
	{
		first: 160,
		colors: Array.from({ length: 32 }, (_, i) => hue(i / 32)),
		frames: 2,
		flags: 0,
		label: "160-191, 2 FRAMES, UP",
		// Bars, 10 pixels each: the colours move right
		pixel: (x: number) => Math.floor(x / 10),
	},
	{
		first: 192,
		colors: ramp([0, 0, 0x40], [0x80, 0xe0, 0xff], 16),
		frames: 4,
		flags: CYCLE_BACKWARD,
		label: "192-207, 4 FRAMES, DOWN",
		pixel: (x: number, y: number) => Math.floor((y + 4 * Math.sin(x / 16)) / 2.5),
	},
	{
		first: 208,
		colors: ramp([0x40, 0, 0], [0xff, 0xe0, 0x40], 16),
		frames: 3,
		flags: 0,
		label: "208-223, 3 FRAMES, UP",
		pixel: (x: number, y: number) => Math.floor((x + y * 2) / 6),
	},
	{
		first: 224,
		colors: ramp([0, 0, 0], [0xff, 0xff, 0xff], 16),
		frames: 1,
		flags: 0,
		label: "224-239, EVERY FRAME, UP",
		// Rings around the band's centre
		pixel: (x: number, y: number) => Math.floor(Math.hypot(x - BITMAP_WIDTH / 2, (y - BAND_HEIGHT / 2) * 2) / 4),
	},
];

/**
 * CYCLE: four bands, one per range, of their own entries (160-239: a hue wheel, blue, fire, grey ramps), cycling at
 * their pace and in their direction, on their own: the card turns them at each VBL
 */
export function testCycle(card: VideoCard) {
	const list = startTest(card, VideoCardMode.BITMAP_320X200X8).text(4, 2, "CYCLE: THE PALETTE CYCLING", Color.WHITE);
	BANDS.forEach(({ first, colors, frames, flags, label, pixel }, range) => {
		colors.forEach(([r, g, b], i) => card.setColor(first + i, r, g, b));
		const top = 24 + range * BAND_SPACING;
		const count = colors.length;
		const pixels = image(BITMAP_WIDTH, BAND_HEIGHT, (x, y) => first + (((pixel(x, y) % count) + count) % count));
		list.text(4, top - 10, `RANGE ${range}: ${label}`, Color.LIGHT_GRAY)
			.upload(0, top, BITMAP_WIDTH, BAND_HEIGHT, pixels, BITMAP_WIDTH)
			.cycle(range, first, first + count - 1, frames, flags);
	});
	list.run(card);
}

// The scrolling test's surface: the whole VRAM, cells of 40x32 (the last row cut), each with its column and row
const SCROLL_CELL_WIDTH = 40;
const SCROLL_CELL_HEIGHT = 32;

/** The cells: a checkerboard, the first one red (the surface's 0, 0), "column,row" in each */
function drawSurface(list: TestList) {
	for (let row = 0; row * SCROLL_CELL_HEIGHT < VRAM_ROWS; row++)
		for (let col = 0; col * SCROLL_CELL_WIDTH < BITMAP_WIDTH; col++) {
			const x = col * SCROLL_CELL_WIDTH;
			const y = row * SCROLL_CELL_HEIGHT;
			const color =
				row === 0 && col === 0 ? Color.DEEP_RED : (row + col) & 1 ? Color.DARK_BLUE : Color.DARK_GREEN;
			list.fill(x, y, SCROLL_CELL_WIDTH, SCROLL_CELL_HEIGHT, color).text(
				x + 4,
				y + 4,
				`${col},${row}`,
				Color.WHITE,
			);
		}
}

/**
 * DISPLAY: the whole VRAM (320x409, its cells numbered) scrolled diagonally, a pixel a frame each way, the display
 * start wrapping on both
 */
export function testScroll(card: VideoCard): TestAnimation {
	const list = startTest(card, VideoCardMode.BITMAP_320X200X8);
	drawSurface(list);
	list.run(card);
	let row = 0;
	let x = 0;
	return () => {
		row = (row + 1) % VRAM_ROWS;
		x = (x + 1) % BITMAP_WIDTH;
		list.display(row, x).run(card);
	};
}
