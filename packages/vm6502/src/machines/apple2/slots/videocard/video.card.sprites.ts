// The video card's hardware sprites (docs/VIDEOCARD.md): 32 of them, each a VRAM rect (an image, usually off screen)
// shown at a screen position over the bitmap, its pixels of a key colour left out. SPRITES sets a pending table, shown
// from the next VBL (like DISPLAY); the picture draws them over each row shown, flipped or not, in layers: the sprites
// behind the bitmap, the bitmap's pixels not of its background colour (0), the sprites in front; a lower id on top.

import { BITMAP_WIDTH } from "./video.card.modes";

export const SPRITE_COUNT = 32;
/** An entry in the //e's memory: x, y (signed), the image's x, y (16 bits each), w, h, key, flags (a byte each) */
export const SPRITE_ENTRY_SIZE = 12;

// oxfmt-ignore
export const SpriteFlag = {
	/** It is shown */
	VISIBLE: 0x80,
	/** Under the bitmap: shown only where its pixel is of the background colour */
	BEHIND:  0x40,
	/** Its image upside down */
	FLIP_V:  0x02,
	/** Its image mirrored */
	FLIP_H:  0x01,
} as const;

/** The flags known; the others must be 0 */
export const SPRITE_FLAGS = Object.values(SpriteFlag).reduce((flags, flag) => flags | flag, 0);

/** The bitmap's background colour: sprites behind it show there */
export const BACKGROUND_COLOR = 0;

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

/**
 * Row `y` of the screen into `row`: `bitmap` (its row as shown) and the sprites, in layers: the ones behind it (where
 * its pixel is the background colour), then the ones in front; in each, the highest id first, so a lower one ends up
 * on top. Their pixels of their key colour are left out, the rest clipped to the screen.
 */
export function drawSprites(
	vram: Uint8Array,
	sprites: readonly Sprite[],
	y: number,
	bitmap: Uint8Array,
	row: Uint8Array,
) {
	row.set(bitmap);
	for (const behind of [SpriteFlag.BEHIND, 0])
		for (let id = sprites.length - 1; id >= 0; id--) {
			const sprite = sprites[id]!;
			if ((sprite.flags & (SpriteFlag.VISIBLE | SpriteFlag.BEHIND)) === (SpriteFlag.VISIBLE | behind))
				drawSprite(vram, sprite, y, row, behind ? bitmap : undefined);
		}
}

/** Its pixels on row `y`, flipped or not; under `bitmap`: only where its pixel is the background colour */
function drawSprite(vram: Uint8Array, sprite: Sprite, y: number, row: Uint8Array, bitmap?: Uint8Array) {
	const { x: left, imageX, imageY, w, h, key, flags } = sprite;
	const line = y - sprite.y;
	if (line < 0 || line >= h) return;
	const src = (imageY + (flags & SpriteFlag.FLIP_V ? h - 1 - line : line)) * BITMAP_WIDTH + imageX;
	const flipH = (flags & SpriteFlag.FLIP_H) !== 0;
	const end = Math.min(left + w, BITMAP_WIDTH);
	for (let x = Math.max(left, 0); x < end; x++) {
		const pixel = vram[src + (flipH ? left + w - 1 - x : x - left)]!;
		if (pixel === key || (bitmap && bitmap[x] !== BACKGROUND_COLOR)) continue;
		row[x] = pixel;
	}
}
