import { describe, expect, it } from "vitest";
import { bytesToBase64, crc32, decodePng, encodeIndexedPng } from "@/lib/png.lib";
import { cropVideoBuffer, grayscalePalette, shrinkPixels } from "@/virtualmachine/video/video.output";

type Chunk = { type: string; data: Uint8Array; crcOk: boolean };

const readChunks = (png: Uint8Array) => {
	const view = new DataView(png.buffer, png.byteOffset, png.byteLength);
	const chunks: Chunk[] = [];
	for (let at = 8; at < png.length;) {
		const length = view.getUint32(at);
		const type = String.fromCharCode(...png.subarray(at + 4, at + 8));
		const data = png.subarray(at + 8, at + 8 + length);
		const crcOk = view.getUint32(at + 8 + length) === crc32(png.subarray(at + 4, at + 8 + length));
		chunks.push({ type, data, crcOk });
		at += 12 + length;
	}
	return chunks;
};

const inflate = async (data: Uint8Array) => {
	const stream = new Blob([data.slice()]).stream().pipeThrough(new DecompressionStream("deflate"));
	return new Uint8Array(await new Response(stream).arrayBuffer());
};

describe("encodeIndexedPng", () => {
	it("writes an 8-bit indexed PNG: signature, IHDR, PLTE, IDAT rows with filter 0, IEND, valid CRCs", async () => {
		const palette = new Uint8Array(256 * 4);
		palette.set([0, 0, 0, 255, 255, 0, 0, 255, 0, 255, 0, 128]); // black, red, green (alpha ignored)
		const pixels = Uint8Array.from([0, 1, 2, 2, 1, 0]); // 3x2

		const png = await encodeIndexedPng(3, 2, pixels, palette);

		expect([...png.subarray(0, 8)]).toEqual([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]);
		const chunks = readChunks(png);
		expect(chunks.map((c) => c.type)).toEqual(["IHDR", "PLTE", "IDAT", "IEND"]);
		expect(chunks.every((c) => c.crcOk)).toBe(true);

		const ihdr = new DataView(chunks[0]!.data.buffer, chunks[0]!.data.byteOffset, 13);
		expect([ihdr.getUint32(0), ihdr.getUint32(4)]).toEqual([3, 2]);
		expect([...chunks[0]!.data.subarray(8)]).toEqual([8, 3, 0, 0, 0]);

		expect(chunks[1]!.data.length).toBe(256 * 3);
		expect([...chunks[1]!.data.subarray(0, 9)]).toEqual([0, 0, 0, 255, 0, 0, 0, 255, 0]);

		expect([...(await inflate(chunks[2]!.data))]).toEqual([0, 0, 1, 2, 0, 2, 1, 0]);
	});

	it("rejects a bad size or too few pixels", async () => {
		await expect(encodeIndexedPng(0, 2, new Uint8Array(4), grayscalePalette())).rejects.toThrow("bad size");
		await expect(encodeIndexedPng(4, 4, new Uint8Array(4), grayscalePalette())).rejects.toThrow("pixels");
	});
});

const deflate = async (data: Uint8Array) => {
	const stream = new Blob([data.slice()]).stream().pipeThrough(new CompressionStream("deflate"));
	return new Uint8Array(await new Response(stream).arrayBuffer());
};

/** A PNG from its IHDR's fields and its filtered rows (each with its filter byte), more chunks before IDAT */
async function makePng(
	width: number,
	height: number,
	depth: number,
	type: number,
	rows: number[],
	more: [string, number[]][] = [],
	interlace = 0,
) {
	const chunk = (name: string, data: Uint8Array) => {
		const out = new Uint8Array(12 + data.length);
		const view = new DataView(out.buffer);
		view.setUint32(0, data.length);
		for (let i = 0; i < 4; i++) out[4 + i] = name.charCodeAt(i);
		out.set(data, 8);
		view.setUint32(8 + data.length, crc32(out.subarray(4, 8 + data.length)));
		return [...out];
	};
	const ihdr = new Uint8Array(13);
	new DataView(ihdr.buffer).setUint32(0, width);
	new DataView(ihdr.buffer).setUint32(4, height);
	ihdr.set([depth, type, 0, 0, interlace], 8);
	return Uint8Array.from([
		0x89,
		0x50,
		0x4e,
		0x47,
		0x0d,
		0x0a,
		0x1a,
		0x0a,
		...chunk("IHDR", ihdr),
		...more.flatMap(([name, data]) => chunk(name, Uint8Array.from(data))),
		...chunk("IDAT", await deflate(Uint8Array.from(rows))),
		...chunk("IEND", new Uint8Array(0)),
	]);
}

describe("decodePng", () => {
	it("reads back what encodeIndexedPng wrote, through its palette", async () => {
		const palette = new Uint8Array(256 * 4);
		palette.set([0, 0, 0, 255, 255, 0, 0, 255, 0, 255, 0, 255]);
		const png = await encodeIndexedPng(3, 1, Uint8Array.from([2, 1, 0]), palette);

		const img = await decodePng(png);

		expect([img.width, img.height]).toEqual([3, 1]);
		expect([...img.rgba]).toEqual([0, 255, 0, 255, 255, 0, 0, 255, 0, 0, 0, 255]);
	});

	it("undoes the filters: sub, up, average, Paeth (RGBA)", async () => {
		// 2x4 RGBA, every pixel (10, 20, 30, 255) + its x * 5; row 0 sub, 1 up, 2 average, 3 Paeth
		const px = (x: number) => [10 + x * 5, 20 + x * 5, 30 + x * 5, 255 + x * 5].map((v) => v & 255);
		const row = [...px(0), ...px(1)];
		const sub = row.map((v, i) => (i < 4 ? v : (v - (row[i - 4] as number)) & 255));
		const up = row.map(() => 0);
		const avg = row.map((v, i) => (v - (((i < 4 ? 0 : (row[i - 4] as number)) + (row[i] as number)) >> 1)) & 255);
		// Paeth: up is the same row, so b predicts exactly when a == c (x 1) and at x 0 (a = c = 0, b nearest)
		const paeth = row.map(() => 0);
		const png = await makePng(2, 4, 8, 6, [1, ...sub, 2, ...up, 3, ...avg, 4, ...paeth]);

		const img = await decodePng(png);

		expect([...img.rgba]).toEqual([...row, ...row, ...row, ...row]);
	});

	it("reads 1-bit grey scaled to 0-255, and RGB's tRNS colour as transparent", async () => {
		const grey = await decodePng(await makePng(4, 1, 1, 0, [0, 0b10100000]));
		expect([...grey.rgba]).toEqual([255, 255, 255, 255, 0, 0, 0, 255, 255, 255, 255, 255, 0, 0, 0, 255]);

		const rgb = await decodePng(await makePng(2, 1, 8, 2, [0, 1, 2, 3, 4, 5, 6], [["tRNS", [0, 4, 0, 5, 0, 6]]]));
		expect([...rgb.rgba]).toEqual([1, 2, 3, 255, 4, 5, 6, 0]);
	});

	it("refuses an interlaced picture, or what is not a PNG", async () => {
		await expect(decodePng(await makePng(1, 1, 8, 0, [0, 0], [], 1))).rejects.toThrow("interlaced");
		await expect(decodePng(Uint8Array.from([1, 2, 3]))).rejects.toThrow("not a PNG");
	});
});

describe("cropVideoBuffer", () => {
	it("copies the rect, row after row", () => {
		// 4x3 buffer, values = index
		const buffer = Uint8Array.from({ length: 12 }, (_, i) => i);
		expect([...cropVideoBuffer(buffer, 4, { x: 1, y: 1, width: 2, height: 2 })]).toEqual([5, 6, 9, 10]);
		expect([...cropVideoBuffer(buffer, 4, { x: 0, y: 0, width: 4, height: 3 })]).toEqual([...buffer]);
	});
});

describe("shrinkPixels", () => {
	it("keeps a pixel of each block: 4x4 in 2x2 blocks, 4x2 rows doubled", () => {
		// oxfmt-ignore
		const pixels = Uint8Array.from([
			1, 1, 2, 2,
			1, 1, 2, 2,
			3, 3, 4, 4,
			3, 3, 4, 4,
		]);
		expect([...shrinkPixels(pixels, 4, 4, 2, 2)]).toEqual([1, 2, 3, 4]);
		expect([...shrinkPixels(pixels, 4, 4, 4, 2)]).toEqual([1, 1, 2, 2, 3, 3, 4, 4]);
	});

	it("the same array at the same size", () => {
		const pixels = new Uint8Array(6);
		expect(shrinkPixels(pixels, 3, 2, 3, 2)).toBe(pixels);
	});
});

describe("bytesToBase64", () => {
	it("encodes like btoa, also past a chunk boundary", () => {
		expect(bytesToBase64(Uint8Array.from([0x89, 0x50, 0x4e, 0x47]))).toBe("iVBORw==");
		const big = Uint8Array.from({ length: 0x8000 + 3 }, (_, i) => i & 0xff);
		expect(atob(bytesToBase64(big)).length).toBe(big.length);
	});
});
