import { describe, expect, it } from "vitest";
import { convert, findBackground, findSprites, medianCut, type Rgb, toAsm, toBytes } from "@/lib/image-convert.lib";
import type { RgbaImage } from "@/lib/png.lib";

const BG: Rgb = [20, 10, 30];
const RED: Rgb = [220, 40, 40];
const GREEN: Rgb = [40, 200, 40];

/** A picture of `width` x `height` on BG, its rects filled */
function picture(
	width: number,
	height: number,
	fills: { x: number; y: number; w: number; h: number; rgb: Rgb }[],
): RgbaImage {
	const rgba = new Uint8Array(width * height * 4);
	for (let i = 0; i < width * height; i++) rgba.set([...BG, 255], i * 4);
	for (const f of fills)
		for (let y = f.y; y < f.y + f.h; y++)
			for (let x = f.x; x < f.x + f.w; x++) rgba.set([...f.rgb, 255], (y * width + x) * 4);
	return { width, height, rgba };
}

describe("findBackground", () => {
	it("is the border's most common colour, or the transparent pixels", () => {
		const img = picture(10, 10, [{ x: 0, y: 0, w: 3, h: 1, rgb: RED }]);
		expect(findBackground(img)).toEqual({ rgb: BG });
		img.rgba[3] = 0;
		expect(findBackground(img)).toEqual({ rgb: null });
	});
});

describe("findSprites", () => {
	// Two rows: a red 8x8 at (30, 4) and a green one at (4, 6) (the same row), a red at (4, 30); a 1x1 dot (a star)
	const img = picture(48, 48, [
		{ x: 30, y: 4, w: 8, h: 8, rgb: RED },
		{ x: 4, y: 6, w: 8, h: 8, rgb: GREEN },
		{ x: 4, y: 30, w: 8, h: 8, rgb: RED },
		{ x: 40, y: 40, w: 1, h: 1, rgb: GREEN },
	]);

	it("finds the blobs in reading order, the dust dropped", () => {
		expect(findSprites(img, findBackground(img))).toEqual([
			{ x: 4, y: 6, w: 8, h: 8 },
			{ x: 30, y: 4, w: 8, h: 8 },
			{ x: 4, y: 30, w: 8, h: 8 },
		]);
	});

	it("merges the blobs within the gap", () => {
		const parts = picture(32, 16, [
			{ x: 2, y: 2, w: 8, h: 8, rgb: RED },
			{ x: 13, y: 2, w: 2, h: 2, rgb: GREEN },
		]);
		expect(findSprites(parts, findBackground(parts), 4)).toEqual([{ x: 2, y: 2, w: 13, h: 8 }]);
		expect(findSprites(parts, findBackground(parts), 2, 1)).toHaveLength(2);
	});
});

describe("medianCut", () => {
	it("cuts the colours to n boxes where it leaves the least error, each its weighted mean", () => {
		const colours = [
			{ rgb: [0, 0, 0] as Rgb, weight: 3 },
			{ rgb: [10, 0, 0] as Rgb, weight: 1 },
			{ rgb: [250, 250, 250] as Rgb, weight: 1 },
		];
		expect(medianCut(colours, 2)).toEqual([
			[3, 0, 0],
			[250, 250, 250],
		]);
	});
});

describe("convert", () => {
	// A 4x4 pixel-art sprite drawn 4 times bigger: red, a green middle 2x2, a transparent (BG) corner
	const art = picture(24, 24, [
		{ x: 4, y: 4, w: 16, h: 16, rgb: RED },
		{ x: 8, y: 8, w: 8, h: 8, rgb: GREEN },
		{ x: 4, y: 4, w: 4, h: 4, rgb: BG },
	]);

	it("resamples pixel art by majority, the background the key (-1), one palette, the most used first", () => {
		const conv = convert(art, { width: 4, height: 4, colours: 16 });

		expect(conv.palette).toEqual([RED, GREEN]);
		const [img] = conv.images;
		expect([img?.width, img?.height]).toEqual([4, 4]);
		expect([...(img?.pixels ?? [])]).toEqual([-1, 0, 0, 0, 0, 1, 1, 0, 0, 1, 1, 0, 0, 0, 0, 0]);
	});

	it("votes a JPEG's noise out, keeps a colour's cluster mean", () => {
		const noisy = picture(8, 8, [{ x: 0, y: 0, w: 8, h: 8, rgb: RED }]);
		// Every other pixel a little off
		for (let i = 0; i < 64; i += 2) noisy.rgba.set([226, 36, 44], i * 4);
		const conv = convert(noisy, {
			rects: [{ x: 0, y: 0, w: 8, h: 8 }],
			width: 2,
			height: 2,
			colours: 16,
			opaque: true,
		});

		expect(conv.palette).toHaveLength(1);
		conv.palette[0]?.forEach((v, c) => expect(Math.abs(v - (RED[c] as number))).toBeLessThanOrEqual(4));
	});

	it("fits within the size keeping the aspect, centred on the key", () => {
		const wide = picture(20, 12, [{ x: 2, y: 4, w: 16, h: 4, rgb: RED }]);
		const [img] = convert(wide, { width: 4, height: 4, fit: true, colours: 4 }).images;

		expect([...(img?.pixels ?? [])]).toEqual([-1, -1, -1, -1, 0, 0, 0, 0, -1, -1, -1, -1, -1, -1, -1, -1]);
	});

	it("cuts the palette to its size", () => {
		const fills = Array.from({ length: 8 }, (_, i) => ({
			x: i * 4,
			y: 0,
			w: 4,
			h: 4,
			rgb: [i * 30, 0, 255 - i * 30] as Rgb,
		}));
		const conv = convert(picture(32, 4, fills), {
			rects: [{ x: 0, y: 0, w: 32, h: 4 }],
			width: 8,
			height: 1,
			colours: 3,
			opaque: true,
		});

		expect(conv.palette).toHaveLength(3);
		expect(new Set(conv.images[0]?.pixels).size).toBe(3);
	});
});

describe("toAsm, toBytes", () => {
	const conv = convert(
		picture(8, 8, [
			{ x: 2, y: 2, w: 4, h: 4, rgb: RED },
			{ x: 2, y: 2, w: 2, h: 2, rgb: GREEN },
		]),
		{ width: 2, height: 2, colours: 4 },
	);

	it("ascii: the palette, the key's colour the background's; a .STR a row, a letter a colour", () => {
		const lines = toAsm(conv, { label: "ship", format: "ascii" });

		expect(lines).toContain(":SHIP_NPAL EQU 3");
		expect(lines).toContain(":SHIP_PAL  .DB $2E, $14, $0A, $1E ; the key: the background");
		expect(lines).toContain("           .DB $41, $DC, $28, $28 ; 'A'");
		expect(lines).toContain(':SHIP0     .STR "BA"');
		expect(lines).toContain('           .STR "AA"');
		expect(lines).toContain(";       .DW 0, 200, 2, 2, :SHIP0, 2");
	});

	it("hex: the entries from `first`, the key `key`; bytes as hex numbers them", () => {
		const opts = { label: "s", format: "hex" as const, first: 16, key: 0 };
		expect(toAsm(conv, opts)).toContain(":S0      .DB $11,$10");
		expect([...toBytes(conv, opts)]).toEqual([0x11, 0x10, 0x10, 0x10]);
		expect(() => toAsm(conv, { ...opts, first: 255 })).toThrow("pass 255");
	});
});
