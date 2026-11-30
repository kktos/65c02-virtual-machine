// The video card's sprite tests: their flags and layers (still), their collisions (animated).

import type { VideoCard } from "../video.card";
import { VideoCardReg } from "../video.card.regs";
import { FONT_8X8, FONT_CELL } from "../video.card.font";
import { BITMAP_HEIGHT, BITMAP_WIDTH, VideoCardMode } from "../video.card.modes";
import { COLL_BYTES, type Sprite, SpriteFlag } from "../video.card.sprites";
import { Color, centred, cube, image, startTest, type TestAnimation } from "./video.card.tester.list";

/** The images' row, off screen */
const IMAGES_ROW = 200;

/** Whether `char`'s glyph, scaled by `scale`, has its dot at (x, y) */
function glyphDot(char: string, scale: number, x: number, y: number) {
	const glyph = ((char.charCodeAt(0) & 0x7f) | 0x80) * FONT_CELL;
	const col = Math.floor(x / scale);
	const line = Math.floor(y / scale);
	if (col < 0 || col >= FONT_CELL || line < 0 || line >= FONT_CELL) return false;
	return (FONT_8X8[glyph + line]! & (0x80 >> col)) !== 0;
}

/** A disc of `color`, `size` wide, `char` (scaled by 2) in its middle; black (0) around it */
function disc(size: number, color: number, char = "") {
	const centre = (size - 1) / 2;
	const charLeft = size / 2 - FONT_CELL;
	return image(size, size, (x, y) => {
		if (Math.hypot(x - centre, y - centre) > size / 2) return Color.BLACK;
		return char && glyphDot(char, 2, x - charLeft, y - charLeft) ? Color.DARK_GRAY : color;
	});
}

const SIZE = 32;
const LETTER = { imageX: 0, imageY: IMAGES_ROW, w: SIZE, h: SIZE, key: Color.BLACK };
const DISC_COLORS = [Color.ORANGE, Color.LIGHT_GREEN, Color.LIGHT_BLUE];
const PRIORITY_IDS = [5, 6, 7];

/** An F, 4 times the font's, yellow, a red square in its bottom right corner: which way it is shows */
const letterF = () =>
	image(SIZE, SIZE, (x, y) => {
		if (x >= 26 && y >= 26) return Color.DEEP_RED;
		return glyphDot("F", 4, x, y) ? Color.YELLOW : Color.BLACK;
	});

const sprite = (fields: Omit<Sprite, "flags">, flags = 0): Sprite => ({ ...fields, flags: SpriteFlag.VISIBLE | flags });

/**
 * The sprites, still: an F as is, mirrored, upside down, both; in front of bars and behind them (shown in their gaps
 * only); three discs overlapping, a lower id on top; the F with its key colour (0) left out and with a key it has
 * not (its black box shown, over grey); cut by the screen's edges, left, right and bottom
 */
export function testSprites(card: VideoCard) {
	const list = startTest(card, VideoCardMode.BITMAP_320X200X8)
		.text(4, 2, "SPRITES: FLIPS, LAYERS, PRIORITY, KEY", Color.WHITE)
		.upload(0, IMAGES_ROW, SIZE, SIZE, letterF(), SIZE);
	DISC_COLORS.forEach((color, i) =>
		list.upload(SIZE * (i + 1), IMAGES_ROW, SIZE, SIZE, disc(SIZE, color, String(PRIORITY_IDS[i])), SIZE),
	);
	const sprites: Sprite[] = [];
	const label = (x: number, y: number, text: string) => list.text(centred(x, text), y, text, Color.LIGHT_GRAY);

	// Flips
	const flips = [
		["AS IS", 0],
		["FLIP H", SpriteFlag.FLIP_H],
		["FLIP V", SpriteFlag.FLIP_V],
		["FLIP HV", SpriteFlag.FLIP_H | SpriteFlag.FLIP_V],
	] as const;
	flips.forEach(([text, flags], i) => {
		const x = 24 + i * 80;
		sprites[i] = sprite({ ...LETTER, x, y: 16 }, flags);
		label(x + SIZE / 2, 52, text);
	});

	// Layers: bars, 4 pixels on, 4 off
	for (let x = 16; x < 152; x += 8) list.fill(x, 66, 4, 40, Color.MEDIUM_BLUE);
	sprites[4] = sprite({ ...LETTER, x: 40, y: 70 });
	sprites[8] = sprite({ ...LETTER, x: 104, y: 70 }, SpriteFlag.BEHIND);
	label(56, 112, "FRONT");
	label(120, 112, "BEHIND");

	// Priority: 5 over 6 over 7
	PRIORITY_IDS.forEach((id, i) => {
		sprites[id] = sprite({
			imageX: SIZE * (i + 1),
			imageY: IMAGES_ROW,
			w: SIZE,
			h: SIZE,
			key: Color.BLACK,
			x: 192 + i * 20,
			y: 66 + i * 6,
		});
	});
	label(244, 112, "5 OVER 6 OVER 7");

	// Key colour, over grey
	list.fill(24, 128, 120, 44, Color.DARK_GRAY);
	sprites[9] = sprite({ ...LETTER, x: 40, y: 134 });
	sprites[10] = sprite({ ...LETTER, x: 96, y: 134, key: 0xff });
	label(56, 176, "KEY 0");
	label(112, 176, "NO KEY");

	// Clipped
	sprites[11] = sprite({ ...LETTER, x: -16, y: 160 });
	sprites[12] = sprite({ ...LETTER, x: BITMAP_WIDTH - 16, y: 134 });
	sprites[13] = sprite({ ...LETTER, x: 208, y: BITMAP_HEIGHT - 12 });
	label(224, 150, "CLIPPED");

	list.sprites(
		0,
		Array.from(sprites, (entry) => entry ?? { ...LETTER, x: 0, y: 0, flags: 0 }),
	).run(card);
}

// The collision test: balls bouncing below a panel of the masks, across blocks of the bitmap
const BALLS = 8;
const BALL = 16;
const ARENA_TOP = 28;
const BALL_COLORS = [
	Color.ORANGE,
	Color.LIGHT_GREEN,
	Color.LIGHT_BLUE,
	Color.YELLOW,
	Color.PINK,
	Color.AQUAMARINE,
	Color.PURPLE,
	Color.LIGHT_GRAY,
];
/** The images after the balls': a ball hitting another, hitting the bitmap */
const HIT_SPRITE = BALLS;
const HIT_BITMAP = BALLS + 1;
const HIT_BITMAP_COLOR = cube(5, 0, 0);
const BLOCKS = [
	[56, 70, 48, 32, Color.DARK_GREEN],
	[200, 110, 56, 24, Color.BROWN],
	[120, 160, 40, 40, Color.DARK_BLUE],
] as const;
const PANEL_LEFT = 40;
const BOX = 12;

/** A position kept in [min, max], its speed turned back at either end */
function bounce(at: number, speed: number, min: number, max: number): [number, number] {
	if (at < min) return [min, -speed];
	if (at > max) return [max, -speed];
	return [at, speed];
}

/** The masks read as a program would (COLL_INDEX, then COLL_DATA: each byte cleared): sprite-sprite, sprite-bitmap */
function readCollisions(card: VideoCard) {
	card.writeIo(VideoCardReg.COLL_INDEX, 0);
	const bytes = Array.from({ length: COLL_BYTES }, () => card.readIo(VideoCardReg.COLL_DATA));
	const mask = (from: number) => bytes.slice(from, from + 4).reduce((bits, byte, i) => bits | (byte << (i * 8)), 0);
	return { sprites: mask(0), bitmap: mask(4) };
}

/**
 * The collisions: 8 balls bouncing (sprites 0-7), across blocks of the bitmap. At each frame, the masks read: a ball
 * that hit another white, one that hit the bitmap red, their bits lit in the panel above (SPR, BMP)
 */
export function testCollisions(card: VideoCard): TestAnimation {
	const list = startTest(card, VideoCardMode.BITMAP_320X200X8)
		.text(4, 4, "SPR", Color.LIGHT_GRAY)
		.text(4, 14, "BMP", Color.LIGHT_GRAY)
		.text(PANEL_LEFT + BALLS * BOX + 8, 4, "COLLISIONS,", Color.WHITE)
		.text(PANEL_LEFT + BALLS * BOX + 8, 14, "A BIT A SPRITE", Color.WHITE)
		.fill(0, ARENA_TOP - 3, BITMAP_WIDTH, 1, Color.DARK_GRAY);
	[...BALL_COLORS, Color.WHITE, HIT_BITMAP_COLOR].forEach((color, i) =>
		list.upload(i * BALL, IMAGES_ROW, BALL, BALL, disc(BALL, color), BALL),
	);
	for (const [x, y, w, h, color] of BLOCKS) list.fill(x, y, w, h, color);
	list.run(card);
	readCollisions(card);

	const balls = Array.from({ length: BALLS }, (_, i) => ({
		x: 12 + i * 37,
		y: ARENA_TOP + ((i * 41) % (BITMAP_HEIGHT - ARENA_TOP - BALL)),
		dx: i & 1 ? -1 - (i % 3) : 1 + (i % 3),
		dy: i & 2 ? -1 - ((i + 1) % 2) : 1 + ((i + 1) % 2),
	}));
	return () => {
		const hits = readCollisions(card);
		for (let id = 0; id < BALLS; id++) {
			const bit = 1 << id;
			const x = PANEL_LEFT + id * BOX;
			list.fill(x, 4, BOX - 2, 8, hits.sprites & bit ? Color.WHITE : Color.DARK_GRAY);
			list.fill(x, 14, BOX - 2, 8, hits.bitmap & bit ? HIT_BITMAP_COLOR : Color.DARK_GRAY);
		}
		const sprites = balls.map((ball, id) => {
			[ball.x, ball.dx] = bounce(ball.x + ball.dx, ball.dx, 0, BITMAP_WIDTH - BALL);
			[ball.y, ball.dy] = bounce(ball.y + ball.dy, ball.dy, ARENA_TOP, BITMAP_HEIGHT - BALL);
			const bit = 1 << id;
			const imageId = hits.sprites & bit ? HIT_SPRITE : hits.bitmap & bit ? HIT_BITMAP : id;
			return sprite({
				x: ball.x,
				y: ball.y,
				imageX: imageId * BALL,
				imageY: IMAGES_ROW,
				w: BALL,
				h: BALL,
				key: Color.BLACK,
			});
		});
		list.sprites(0, sprites).run(card);
	};
}
