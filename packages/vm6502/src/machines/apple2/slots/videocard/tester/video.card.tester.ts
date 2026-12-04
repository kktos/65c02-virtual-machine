// The video card's tests (its "Video tests" option, videocard.debug.conf.ts): each puts the card in a mode and draws
// a pattern in its memory as a program would, with command lists (video.card.tester.list.ts). Some animate, at each
// frame: the display start, the sprites.

import { ALT_GLYPH_BASE } from "../../../video/charset";
import type { PictureContext } from "../../../video/picture";
import type { VideoCard } from "../video.card";
import { VideoCardColours, VideoCardRop, VideoCardText } from "../video.card.commands";
import { FONT_CELL, FONT_FROM_ROM, FONT_ROM, FONT_ROWS, fontAddress } from "../video.card.font";
import { BITMAP_HEIGHT, BITMAP_WIDTH, VideoCardMode } from "../video.card.modes";
import { CONSOLE_PLANE } from "../video.card.console";
import { COLOUR_PLANE_BG, TEXT_ROWS } from "../video.card.text";
import { testCycle, testScroll } from "./video.card.tester.display";
import { Color, centred, cube, image, startTest, type TestAnimation } from "./video.card.tester.list";
import { testCollisions, testSprites } from "./video.card.tester.sprites";

// The 320x200x8 test's swatches: the 256 colours, 16x16 cells, centred
const CELL_WIDTH = 18;
const CELL_HEIGHT = 11;
const GRID_LEFT = (BITMAP_WIDTH - CELL_WIDTH * 16) / 2;
const GRID_TOP = (BITMAP_HEIGHT - CELL_HEIGHT * 16) / 2;

/**
 * 320x200x8: the default palette, a 1-pixel white frame on the edges (the first and last rows and columns) and the
 * 256 colours in a 16x16 grid, colour 16 * row + column (a black gap between the cells).
 */
function testBitmap320(card: VideoCard) {
	const list = startTest(card, VideoCardMode.BITMAP_320X200X8)
		.fill(0, 0, BITMAP_WIDTH, 1, Color.WHITE)
		.fill(0, BITMAP_HEIGHT - 1, BITMAP_WIDTH, 1, Color.WHITE)
		.fill(0, 0, 1, BITMAP_HEIGHT, Color.WHITE)
		.fill(BITMAP_WIDTH - 1, 0, 1, BITMAP_HEIGHT, Color.WHITE);
	for (let row = 0; row < 16; row++)
		for (let col = 0; col < 16; col++)
			list.fill(
				GRID_LEFT + col * CELL_WIDTH,
				GRID_TOP + row * CELL_HEIGHT,
				CELL_WIDTH - 1,
				CELL_HEIGHT - 1,
				row * 16 + col,
			);
	list.run(card);
}

// The drawing test's three panels, side by side
const PANEL_WIDTH = 96;
const PANEL_TOP = 28;
const PANEL_BOTTOM = 196;
const PANEL_LEFTS = [8, 112, 216] as const;
const TILE_SIZE = 16;

// oxfmt-ignore
const PATTERNS = [
	{ rows: [0xaa, 0x55, 0xaa, 0x55, 0xaa, 0x55, 0xaa, 0x55], fg: Color.WHITE,       bg: Color.DARK_BLUE },
	{ rows: [0x80, 0x40, 0x20, 0x10, 0x08, 0x04, 0x02, 0x01], fg: Color.YELLOW,      bg: Color.BROWN },
	{ rows: [0xff, 0x80, 0x80, 0x80, 0xff, 0x08, 0x08, 0x08], fg: Color.LIGHT_GRAY,  bg: Color.DEEP_RED },
	{ rows: [0x00, 0x18, 0x3c, 0x7e, 0x7e, 0x3c, 0x18, 0x00], fg: Color.AQUAMARINE,  bg: Color.DARK_GREEN },
];

/**
 * FILL, TILE, PAT8: nested rects, each a FILL; a 16x16 tile (drawn with FILLs) repeated below it by TILE; four 8x8
 * patterns (a checkerboard, a diagonal, bricks, dots) by PAT8
 */
function testDraw(card: VideoCard) {
	const [fillLeft, tileLeft, patLeft] = PANEL_LEFTS;
	const list = startTest(card, VideoCardMode.BITMAP_320X200X8).text(4, 2, "DRAWING: FILL, TILE, PAT8", Color.WHITE);
	for (const [left, label] of [
		[fillLeft, "FILL"],
		[tileLeft, "TILE"],
		[patLeft, "PAT8"],
	] as const)
		list.text(centred(left + PANEL_WIDTH / 2, label), 16, label, Color.LIGHT_GRAY);

	const nested = [Color.DEEP_RED, Color.ORANGE, Color.YELLOW, Color.LIGHT_GREEN, Color.AQUAMARINE, Color.MEDIUM_BLUE];
	const height = PANEL_BOTTOM - PANEL_TOP;
	nested.forEach((color, i) =>
		list.fill(fillLeft + i * 8, PANEL_TOP + i * 14, PANEL_WIDTH - i * 16, height - i * 28, color),
	);

	// The tile at a multiple of its size: TILE anchors its pattern to the VRAM's 0, 0
	const tileTop = 32;
	list.fill(tileLeft, tileTop, TILE_SIZE, TILE_SIZE, cube(0, 1, 3))
		.fill(tileLeft, tileTop, 8, 8, cube(5, 3, 0))
		.fill(tileLeft + 8, tileTop + 8, 8, 8, cube(5, 3, 0))
		.fill(tileLeft + 3, tileTop + 11, 2, 2, Color.WHITE)
		.fill(tileLeft + 11, tileTop + 3, 2, 2, Color.WHITE)
		.tile(tileLeft, 52, PANEL_WIDTH, PANEL_BOTTOM - 52, tileLeft, tileTop, TILE_SIZE, TILE_SIZE);

	PATTERNS.forEach(({ rows, fg, bg }, i) => list.pat8(patLeft, PANEL_TOP + i * 42, PANEL_WIDTH, 38, rows, fg, bg));
	list.run(card);
}

// The copy test's source: a 48x48 ball off screen, black (0) around it; its cells, 3x2
const BALL = 48;
const BALL_ROW = 200;
const CELL = 64;
const COPY_CELLS = [
	{ label: "COPY", rop: VideoCardRop.COPY, times: 1 },
	{ label: "KEY 0", rop: VideoCardRop.COPY | VideoCardRop.TRANSPARENT, times: 1 },
	{ label: "XOR", rop: VideoCardRop.XOR, times: 1 },
	{ label: "XOR X2", rop: VideoCardRop.XOR, times: 2 },
	{ label: "OR", rop: VideoCardRop.OR, times: 1 },
	{ label: "AND", rop: VideoCardRop.AND, times: 1 },
];

/** Rings of colours, black (0) out of the disc */
function ball(size: number, rings: number[]) {
	const centre = (size - 1) / 2;
	return image(size, size, (x, y) => {
		const ring = Math.floor((Math.hypot(x - centre, y - centre) / (size / 2)) * rings.length);
		return rings[ring] ?? Color.BLACK;
	});
}

/**
 * COPY: a ball (uploaded off screen) copied onto vertical stripes with each op: COPY (its black corners too), COPY
 * with the transparent colour 0 (the ball alone), XOR, XOR twice (the stripes back), OR, AND
 */
function testCopy(card: VideoCard) {
	const list = startTest(card, VideoCardMode.BITMAP_320X200X8)
		.text(4, 2, "COPY: RASTER OPS, A TRANSPARENT COLOUR", Color.WHITE)
		.upload(0, BALL_ROW, BALL, BALL, ball(BALL, [Color.WHITE, Color.YELLOW, Color.ORANGE, Color.DEEP_RED]), BALL);
	COPY_CELLS.forEach(({ label, rop, times }, i) => {
		const x = 24 + (i % 3) * 104;
		const y = 20 + Math.floor(i / 3) * 88;
		list.pat8(x, y, CELL, CELL, Array(8).fill(0xf0), Color.MEDIUM_BLUE, Color.LIGHT_GREEN);
		for (let n = 0; n < times; n++) list.copy(x + 8, y + 8, BALL, BALL, 0, BALL_ROW, rop, Color.BLACK);
		list.text(centred(x + CELL / 2, label), y + CELL + 2, label, Color.LIGHT_GRAY);
	});
	list.run(card);
}

const PLASMA_WIDTH = 128;
const PLASMA_HEIGHT = 64;

/** The colour cube: red across, green down, blue in waves */
const plasma = () =>
	image(PLASMA_WIDTH, PLASMA_HEIGHT, (x, y) => {
		const waves = (Math.sin(x / 7) + Math.sin(y / 5) + 2) / 4;
		return cube(Math.floor((x * 6) / PLASMA_WIDTH), Math.floor((y * 6) / PLASMA_HEIGHT), Math.floor(waves * 5.99));
	});

/**
 * EXPAND and UPLOAD, from the //e's memory: the font's 96 ASCII characters in a foreground and a background colour;
 * text with a transparent background over grey bars; a 128x64 image (a byte a pixel), and its middle 64x64 (the
 * same bytes, from 32 on, its pitch 128)
 */
function testExpand(card: VideoCard) {
	const list = startTest(card, VideoCardMode.BITMAP_320X200X8)
		.text(4, 2, "EXPAND, UPLOAD: FROM THE //E'S MEMORY", Color.WHITE)
		.text(4, 16, "EXPAND: 1BPP, A FG AND A BG COLOUR", Color.LIGHT_GRAY);
	for (let line = 0; line < 3; line++) {
		const chars = Array.from({ length: 32 }, (_, i) => String.fromCharCode(0x20 + line * 32 + i)).join("");
		list.expandText(32, 28 + line * 8, chars, Color.YELLOW, Color.DARK_BLUE);
	}

	list.text(4, 60, "EXPAND: ITS BACKGROUND TRANSPARENT", Color.LIGHT_GRAY);
	for (let i = 0; i < 16; i++) list.fill(i * 20, 72, 20, 24, 16 + i);
	const through = "THE BARS SHOW THROUGH";
	list.expandText(centred(BITMAP_WIDTH / 2, through), 80, through, cube(5, 0, 0));

	const pixels = plasma();
	list.text(4, 104, "UPLOAD: A BYTE A PIXEL, ITS PITCH", Color.LIGHT_GRAY)
		.upload(16, 116, PLASMA_WIDTH, PLASMA_HEIGHT, pixels, PLASMA_WIDTH)
		.upload(176, 116, PLASMA_HEIGHT, PLASMA_HEIGHT, pixels.subarray(32), PLASMA_WIDTH)
		.text(16, 184, "128X64", Color.LIGHT_GRAY)
		.text(176, 184, "ITS MIDDLE", Color.LIGHT_GRAY)
		.run(card);
}

/**
 * TEXT320x200: the //e's TEXT40 test (a frame, normal, inverse and flashing text in page 1, 40 columns), the card in
 * the //e's modes (it draws their text, in its 8x8 font), the default palette
 */
function testText320(card: VideoCard, context: PictureContext) {
	startTest(card, VideoCardMode.APPLE).run(card);
	context.runTest("TEXT40");
}

/** TEXT640x200: the //e's TEXT80 test (the same in 80 columns, aux and main) */
function testText640(card: VideoCard, context: PictureContext) {
	startTest(card, VideoCardMode.APPLE).run(card);
	context.runTest("TEXT80");
}

/**
 * FONT: the //e's TEXT40 test in a RAM font: the ROM's made bold (each dot doubled to its right; an inverse glyph's
 * dark ones), UPLOADed to the VRAM's last 8 rows (a font is 8 rows of 320) and set. From the next VBL
 */
function testFont(card: VideoCard, context: PictureContext) {
	const bold = (bits: number) => bits | (bits >> 1);
	const font = FONT_FROM_ROM.map((bits, at) => {
		const glyph = Math.floor(at / FONT_CELL);
		const inverse = glyph < 0x40 || glyph >= ALT_GLYPH_BASE + 0x20;
		return inverse ? ~bold(~bits & 0xff) & 0xff : bold(bits);
	});
	const row = fontAddress(0) / BITMAP_WIDTH;
	startTest(card, VideoCardMode.APPLE)
		.upload(0, row, BITMAP_WIDTH, FONT_ROWS, font, BITMAP_WIDTH)
		.font(0, 0)
		.run(card);
	context.runTest("TEXT40");
}

/**
 * COLOURS: the //e's TEXT40 test through a colour plane, by FILL alone: a row's foreground its own (the 15 colours
 * but black, in turn), the background black but a dark blue box (columns 10-29, rows 8-15). From the next VBL
 */
function testColours(card: VideoCard, context: PictureContext) {
	// The console's plane: the 24 rows above the fonts'
	const y = CONSOLE_PLANE / BITMAP_WIDTH;
	const list = startTest(card, VideoCardMode.APPLE);
	for (let row = 0; row < TEXT_ROWS; row++) list.fill(0, y + row, COLOUR_PLANE_BG, 1, (row % 15) + 1);
	list.fill(COLOUR_PLANE_BG + 10, y + 8, 20, 8, Color.DARK_BLUE)
		.colours(VideoCardColours.ON, y * BITMAP_WIDTH)
		.run(card);
	context.runTest("TEXT40");
}

/**
 * TEXT: strings in the card's fonts. The ROM's, its cells 8, 7 and 6 dots wide; screen codes (RAW): inverse, the alt
 * charset's mouse text (ALT); a transparent background over bars; a RAM font (font 2: the ROM's glyphs, made bold)
 */
function testText(card: VideoCard) {
	const BOLD_FONT = 2;
	const sample = "THE QUICK BROWN FOX, 0123456789";
	const list = startTest(card, VideoCardMode.BITMAP_320X200X8)
		.text(4, 2, "TEXT: A STRING IN ONE OF THE CARD'S FONTS", Color.WHITE)
		.text(4, 16, "THE ROM'S FONT, ITS CELLS 8, 7, 6 DOTS WIDE", Color.LIGHT_GRAY)
		.text(16, 28, sample, Color.YELLOW, Color.DARK_BLUE)
		.text(16, 38, sample.toLowerCase(), Color.YELLOW, Color.DARK_BLUE, FONT_ROM, 7)
		.text(16, 48, sample, Color.YELLOW, Color.DARK_BLUE, FONT_ROM, 6)
		.text(4, 64, "RAW: SCREEN CODES, INVERSE; ALT: MOUSE TEXT", Color.LIGHT_GRAY)
		.text(
			16,
			76,
			Array.from("INVERSE", (c) => c.charCodeAt(0) & 0x3f),
			Color.WHITE,
			Color.BLACK,
			FONT_ROM,
			8,
			VideoCardText.RAW,
		)
		.text(
			84,
			76,
			Array.from({ length: 32 }, (_, i) => 0x40 + i),
			Color.LIGHT_GREEN,
			Color.BLACK,
			FONT_ROM,
			7,
			VideoCardText.RAW | VideoCardText.ALT,
		)
		.text(4, 92, "ITS BACKGROUND TRANSPARENT", Color.LIGHT_GRAY);
	for (let i = 0; i < 16; i++) list.fill(i * 20, 104, 20, 16, 16 + i);
	const through = "THE BARS SHOW THROUGH";
	list.text(centred(BITMAP_WIDTH / 2, through), 108, through, cube(5, 0, 0));

	const bold = FONT_FROM_ROM.map((bits) => bits | (bits >> 1));
	list.text(4, 128, "A RAM FONT: FONT 2, THE ROM'S MADE BOLD", Color.LIGHT_GRAY)
		.upload(0, fontAddress(BOLD_FONT) / BITMAP_WIDTH, BITMAP_WIDTH, FONT_ROWS, bold, BITMAP_WIDTH)
		.text(16, 140, sample, Color.WHITE, undefined, BOLD_FONT)
		.text(16, 150, sample.toLowerCase(), cube(5, 3, 0), undefined, BOLD_FONT)
		.run(card);
}

const TESTS: Record<string, (card: VideoCard, context: PictureContext) => TestAnimation | void> = {
	BITMAP320: testBitmap320,
	DRAW: testDraw,
	COPY: testCopy,
	EXPAND: testExpand,
	TEXT: testText,
	CYCLE: testCycle,
	SCROLL: testScroll,
	SPRITES: testSprites,
	COLLISIONS: testCollisions,
	TEXT320: testText320,
	TEXT640: testText640,
	FONT: testFont,
	COLOURS: testColours,
};

/** The test set up; an animated one, its animation (to call at each frame) */
export function runVideoCardTest(card: VideoCard, context: PictureContext, test: string) {
	const run = TESTS[test];
	if (run) return run(card, context) ?? undefined;
	console.error("Unknown video card test:", test);
	return undefined;
}
