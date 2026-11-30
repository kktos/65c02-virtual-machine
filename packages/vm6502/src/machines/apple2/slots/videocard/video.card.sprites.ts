// The video card's hardware sprites (docs/VIDEOCARD.md): 32 of them, each a VRAM rect (an image, usually off screen)
// shown at a screen position over the bitmap, its pixels of a key colour left out. SPRITES sets a pending table, shown
// from the next VBL (like DISPLAY); the picture draws them over each row shown, a lower id on top.

import { BITMAP_WIDTH } from "./video.card.modes";

export const SPRITE_COUNT = 32;
/** An entry in the //e's memory: x, y (signed), the image's x, y (16 bits each), w, h, key, flags (a byte each) */
export const SPRITE_ENTRY_SIZE = 12;

/** A sprite's flags: it is shown */
export const SPRITE_VISIBLE = 0x80;
/** The flags known; the others must be 0 */
export const SPRITE_FLAGS = SPRITE_VISIBLE;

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
 * Row `y` of the screen, `row` (the bitmap's as shown), the sprites over it: the highest id first, so a lower one ends
 * up on top; their pixels of their key colour left out, the rest clipped to the screen
 */
export function drawSprites(vram: Uint8Array, sprites: readonly Sprite[], y: number, row: Uint8Array) {
	for (let id = sprites.length - 1; id >= 0; id--) {
		const sprite = sprites[id]!;
		if (!(sprite.flags & SPRITE_VISIBLE) || y < sprite.y || y >= sprite.y + sprite.h) continue;
		const src = (sprite.imageY + y - sprite.y) * BITMAP_WIDTH + sprite.imageX - sprite.x;
		const end = Math.min(sprite.x + sprite.w, BITMAP_WIDTH);
		for (let x = Math.max(sprite.x, 0); x < end; x++) {
			const pixel = vram[src + x]!;
			if (pixel !== sprite.key) row[x] = pixel;
		}
	}
}
