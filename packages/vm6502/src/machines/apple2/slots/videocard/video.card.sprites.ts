// The video card's hardware sprites (docs/apple2/VIDEOCARD.md): 64 of them, each a VRAM rect (an image, usually off screen)
// shown at a screen position over the bitmap, its pixels of a key colour left out. SPRITES sets a pending table, shown
// from the next VBL (like DISPLAY); the picture draws them over each row shown, flipped or not, in layers: the sprites
// behind the bitmap, the bitmap's pixels not of its background colour (0), the sprites in front; a lower id on top.
// At each VBL, the card finds the collisions of the frame shown: sprite with sprite, sprite with the bitmap.

import { displayedRow } from "./video.card.display";
import { BITMAP_HEIGHT, BITMAP_WIDTH } from "./video.card.modes";

export const SPRITE_COUNT = 64;
/** An entry in the //e's memory: x, y (signed), the image's x, y (16 bits each), w, h, key, flags (a byte each) */
export const SPRITE_ENTRY_SIZE = 12;

// oxfmt-ignore
export const SpriteFlag = {
	/** It is shown */
	VISIBLE: 0x80,
	/** Under the bitmap: shown only where its pixel is of the background colour */
	BEHIND:  0x40,
	/** Its position the VRAM's, not the screen's: it scrolls with the bitmap (the display start) */
	SCROLLS: 0x20,
	/** Its image upside down */
	FLIP_V:  0x02,
	/** Its image mirrored */
	FLIP_H:  0x01,
} as const;

/** The flags known; the others must be 0 */
export const SPRITE_FLAGS = Object.values(SpriteFlag).reduce((flags, flag) => flags | flag, 0);

/** The bitmap's background colour: sprites behind it show there, they collide with the others */
export const BACKGROUND_COLOR = 0;

/** COLL register: a collision's interrupt is pending (set at a VBL after a frame with one; written 1: cleared) */
export const COLL_IRQ_PENDING = 0x80;
/** COLL register: the interrupt enabled */
export const COLL_IRQ_ENABLED = 0x40;
/**
 * The collision masks' bytes (COLL_DATA), in halves of 32 sprites, the first one's as with 32 sprites: sprites 0-31
 * that hit another (0-3), that hit the bitmap (4-7); sprites 32-63 likewise (8-11, 12-15)
 */
export const COLL_BYTES = 16;

/** A sprite's byte and bit in the masks: in the sprite-sprite one (`bitmap` false) or the sprite-bitmap one */
export const collisionBit = (id: number, bitmap: boolean) => ({
	byte: (id >> 5) * 8 + (bitmap ? 4 : 0) + ((id >> 3) & 3),
	bit: 1 << (id & 7),
});

export interface Sprite {
	/** Where it is on the screen (signed: off its edges), whatever the display start */
	readonly x: number;
	readonly y: number;
	/** Its image: a VRAM rect */
	readonly imageX: number;
	readonly imageY: number;
	readonly w: number;
	readonly h: number;
	/** The image's pixels of this colour are left out */
	readonly key: number;
	readonly flags: number;
}

export const hiddenSprite = (): Sprite => ({ x: 0, y: 0, imageX: 0, imageY: 0, w: 0, h: 0, key: 0, flags: 0 });

export const hiddenSprites = () => Array.from({ length: SPRITE_COUNT }, hiddenSprite);

const word = (bytes: number[], at: number) => bytes[at]! | (bytes[at + 1]! << 8);
const signed = (value: number) => (value << 16) >> 16;

/** An entry's 12 bytes */
export function decodeSprite(bytes: number[]): Sprite {
	return {
		x: signed(word(bytes, 0)),
		y: signed(word(bytes, 2)),
		imageX: word(bytes, 4),
		imageY: word(bytes, 6),
		w: bytes[8]!,
		h: bytes[9]!,
		key: bytes[10]!,
		flags: bytes[11]!,
	};
}

/** A visible sprite where it shows on the screen this frame, its position the screen's */
export interface PlacedSprite {
	readonly sprite: Sprite;
	readonly id: number;
}

const mod = (value: number, by: number) => ((value % by) + by) % by;

/**
 * The visible sprites where they show on the screen, by id. A SCROLLS one's position is the VRAM's: the display start
 * (`row`, `x`) taken off, wrapping as the bitmap does, at `rows` and at 320; across a seam, it shows on both sides of
 * it (its places 320 or `rows` apart: they never overlap). The others' is the screen's.
 */
export function placeSprites(sprites: readonly Sprite[], row: number, x: number, rows: number): PlacedSprite[] {
	const placed: PlacedSprite[] = [];
	sprites.forEach((sprite, id) => {
		if (!(sprite.flags & SpriteFlag.VISIBLE)) return;
		if (!(sprite.flags & SpriteFlag.SCROLLS)) {
			placed.push({ sprite, id });
			return;
		}
		const left = mod(sprite.x - x, BITMAP_WIDTH);
		const top = mod(sprite.y - row, rows);
		for (const atY of [top, top - rows])
			for (const atX of [left, left - BITMAP_WIDTH])
				if (atX + sprite.w > 0 && atX < BITMAP_WIDTH && atY + sprite.h > 0 && atY < BITMAP_HEIGHT)
					placed.push({ sprite: { ...sprite, x: atX, y: atY }, id });
	});
	return placed;
}

/**
 * Row `y` of the screen into `row`: `bitmap` (its row as shown) and the sprites placed (`placeSprites`), in layers:
 * the ones behind it (where its pixel is the background colour), then the ones in front; in each, the highest id
 * first, so a lower one ends up on top. Their pixels of their key colour are left out, the rest clipped to the screen.
 */
export function drawSprites(
	vram: Uint8Array,
	placed: readonly PlacedSprite[],
	y: number,
	bitmap: Uint8Array,
	row: Uint8Array,
) {
	row.set(bitmap);
	for (const behind of [SpriteFlag.BEHIND, 0])
		for (let at = placed.length - 1; at >= 0; at--) {
			const { sprite } = placed[at]!;
			if ((sprite.flags & SpriteFlag.BEHIND) !== behind) continue;
			forEachPixel(vram, sprite, y, (x, pixel) => {
				if (!behind || bitmap[x] === BACKGROUND_COLOR) row[x] = pixel;
			});
		}
}

/** Its pixels on row `y` of the screen, flipped or not: on the screen and not of its key colour */
function forEachPixel(vram: Uint8Array, sprite: Sprite, y: number, visit: (x: number, pixel: number) => void) {
	const { x: left, imageX, imageY, w, h, key, flags } = sprite;
	const line = y - sprite.y;
	if (line < 0 || line >= h) return;
	const src = (imageY + (flags & SpriteFlag.FLIP_V ? h - 1 - line : line)) * BITMAP_WIDTH + imageX;
	const flipH = (flags & SpriteFlag.FLIP_H) !== 0;
	const end = Math.min(left + w, BITMAP_WIDTH);
	for (let x = Math.max(left, 0); x < end; x++) {
		const pixel = vram[src + (flipH ? left + w - 1 - x : x - left)]!;
		if (pixel !== key) visit(x, pixel);
	}
}

/**
 * The collisions of the frame shown: the visible sprites' pixels on the screen (not of their key colour), over each
 * other's or over the bitmap's (shown from the display start `row`, `x`, its rows wrapping at `rows`)
 */
export function findCollisions(
	vram: Uint8Array,
	sprites: readonly Sprite[],
	row: number,
	x: number,
	rows: number,
): Uint8Array {
	// The masks' bytes (COLL_DATA's layout): a sprite's pixels over another sprite's; over the bitmap's not of the
	// background colour (in front or behind)
	const found = new Uint8Array(COLL_BYTES);
	const mark = (id: number, bitmap: boolean) => {
		const { byte, bit } = collisionBit(id, bitmap);
		found[byte]! |= bit;
	};
	const shown = placeSprites(sprites, row, x, rows);
	if (!shown.length) return found;
	const bitmap = new Uint8Array(BITMAP_WIDTH);
	// The sprite with a pixel there first, on the row being looked at
	const owner = new Int8Array(BITMAP_WIDTH);
	for (let y = 0; y < BITMAP_HEIGHT; y++) {
		const onRow = shown.filter(({ sprite }) => y >= sprite.y && y < sprite.y + sprite.h);
		if (!onRow.length) continue;
		displayedRow(vram, y, row, x, rows, bitmap);
		owner.fill(-1);
		for (const { sprite, id } of onRow)
			forEachPixel(vram, sprite, y, (at) => {
				if (bitmap[at] !== BACKGROUND_COLOR) mark(id, true);
				const other = owner[at]!;
				if (other < 0) owner[at] = id;
				else if (other !== id) {
					mark(id, false);
					mark(other, false);
				}
			});
	}
	return found;
}
