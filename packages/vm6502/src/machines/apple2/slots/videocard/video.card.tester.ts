// The video card's tests (its "Video tests" option, videocard.debug.conf.ts): each puts the card in a mode and
// draws a pattern in its memory, as a program would.

import type { PictureContext } from "../../video/picture";
import type { VideoCard } from "./video.card";
import { BITMAP_HEIGHT, BITMAP_WIDTH, defaultVideoCardPalette, VideoCardMode } from "./video.card.modes";

const WHITE = 15;

// The 320x200x8 test's swatches: the 256 colours, 16x16 cells, centred
const CELL_WIDTH = 18;
const CELL_HEIGHT = 11;
const GRID_LEFT = (BITMAP_WIDTH - CELL_WIDTH * 16) / 2;
const GRID_TOP = (BITMAP_HEIGHT - CELL_HEIGHT * 16) / 2;

function fillRect(card: VideoCard, x: number, y: number, width: number, height: number, color: number) {
	for (let row = y; row < y + height; row++)
		card.vram.fill(color, row * BITMAP_WIDTH + x, row * BITMAP_WIDTH + x + width);
}

/**
 * 320x200x8: the default palette, a 1-pixel white frame on the edges (the first and last rows and columns) and the
 * 256 colours in a 16x16 grid, colour 16 * row + column (a black gap between the cells).
 */
function testBitmap320(card: VideoCard) {
	card.setMode(VideoCardMode.BITMAP_320X200X8);
	card.palette.set(defaultVideoCardPalette());
	card.paletteDirty = true;

	card.vram.fill(0);
	fillRect(card, 0, 0, BITMAP_WIDTH, 1, WHITE);
	fillRect(card, 0, BITMAP_HEIGHT - 1, BITMAP_WIDTH, 1, WHITE);
	fillRect(card, 0, 0, 1, BITMAP_HEIGHT, WHITE);
	fillRect(card, BITMAP_WIDTH - 1, 0, 1, BITMAP_HEIGHT, WHITE);

	for (let row = 0; row < 16; row++)
		for (let col = 0; col < 16; col++)
			fillRect(
				card,
				GRID_LEFT + col * CELL_WIDTH,
				GRID_TOP + row * CELL_HEIGHT,
				CELL_WIDTH - 1,
				CELL_HEIGHT - 1,
				row * 16 + col,
			);
}

/**
 * TEXT320x200: the //e's TEXT40 test (a frame, normal, inverse and flashing text in page 1, 40 columns), the card in
 * the //e's modes (it draws their text, in its 8x8 font), the default palette
 */
function testText320(card: VideoCard, context: PictureContext) {
	card.setMode(VideoCardMode.APPLE);
	card.palette.set(defaultVideoCardPalette());
	card.paletteDirty = true;
	context.runTest("TEXT40");
}

/** TEXT640x200: the //e's TEXT80 test (the same in 80 columns, aux and main) */
function testText640(card: VideoCard, context: PictureContext) {
	card.setMode(VideoCardMode.APPLE);
	card.palette.set(defaultVideoCardPalette());
	card.paletteDirty = true;
	context.runTest("TEXT80");
}

const TESTS: Record<string, (card: VideoCard, context: PictureContext) => void> = {
	BITMAP320: testBitmap320,
	TEXT320: testText320,
	TEXT640: testText640,
};

export function runVideoCardTest(card: VideoCard, context: PictureContext, test: string) {
	const run = TESTS[test];
	if (run) run(card, context);
	else console.error("Unknown video card test:", test);
}
