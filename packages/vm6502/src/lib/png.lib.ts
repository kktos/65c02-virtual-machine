// Minimal PNG encoder for the video output: an 8-bit indexed image (colour type 3), which is exactly
// what the video buffer is (palette indices + a 256-colour palette). No dependency: the zlib stream
// comes from CompressionStream("deflate"), available in browsers, workers and Node.

const PNG_SIGNATURE = [0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a];

const CRC_TABLE = (() => {
	const table = new Uint32Array(256);
	for (let n = 0; n < 256; n++) {
		let c = n;
		for (let k = 0; k < 8; k++) c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1;
		table[n] = c >>> 0;
	}
	return table;
})();

export function crc32(bytes: Uint8Array) {
	let c = 0xffffffff;
	for (const b of bytes) c = (CRC_TABLE[(c ^ b) & 0xff] as number) ^ (c >>> 8);
	return (c ^ 0xffffffff) >>> 0;
}

/** length + type + data + CRC (of type + data) */
function chunk(type: string, data: Uint8Array) {
	const out = new Uint8Array(12 + data.length);
	const view = new DataView(out.buffer);
	view.setUint32(0, data.length);
	for (let i = 0; i < 4; i++) out[4 + i] = type.charCodeAt(i);
	out.set(data, 8);
	view.setUint32(8 + data.length, crc32(out.subarray(4, 8 + data.length)));
	return out;
}

async function zlibDeflate(data: Uint8Array<ArrayBuffer>) {
	const stream = new Blob([data]).stream().pipeThrough(new CompressionStream("deflate"));
	return new Uint8Array(await new Response(stream).arrayBuffer());
}

/**
 * PNG of a `width` x `height` image of palette indices (row-major), with `palette` in RGBA
 * (4 bytes per entry, at most 256 entries; the alpha is ignored: the picture is opaque).
 */
export async function encodeIndexedPng(width: number, height: number, pixels: Uint8Array, palette: Uint8Array) {
	if (!Number.isInteger(width) || !Number.isInteger(height) || width < 1 || height < 1)
		throw new Error(`png: bad size ${width}x${height}`);
	if (pixels.length < width * height) throw new Error(`png: ${pixels.length} pixels for ${width}x${height}`);
	const colors = Math.min(256, Math.floor(palette.length / 4));
	if (colors < 1) throw new Error("png: empty palette");

	const ihdr = new Uint8Array(13);
	const ihdrView = new DataView(ihdr.buffer);
	ihdrView.setUint32(0, width);
	ihdrView.setUint32(4, height);
	ihdr.set([8, 3, 0, 0, 0], 8); // bit depth 8, indexed colour, deflate, adaptive filtering, no interlace

	const plte = new Uint8Array(colors * 3);
	for (let i = 0; i < colors; i++) plte.set(palette.subarray(i * 4, i * 4 + 3), i * 3);

	// Every row starts with its filter type: 0 (none); runs of equal pixels compress well as they are
	const raw = new Uint8Array(height * (width + 1));
	for (let row = 0; row < height; row++)
		raw.set(pixels.subarray(row * width, (row + 1) * width), row * (width + 1) + 1);

	const parts = [
		Uint8Array.from(PNG_SIGNATURE),
		chunk("IHDR", ihdr),
		chunk("PLTE", plte),
		chunk("IDAT", await zlibDeflate(raw)),
		chunk("IEND", new Uint8Array(0)),
	];
	const png = new Uint8Array(parts.reduce((n, p) => n + p.length, 0));
	let offset = 0;
	for (const p of parts) {
		png.set(p, offset);
		offset += p.length;
	}
	return png;
}

async function zlibInflate(data: Uint8Array<ArrayBuffer>) {
	const stream = new Blob([data]).stream().pipeThrough(new DecompressionStream("deflate"));
	return new Uint8Array(await new Response(stream).arrayBuffer());
}

/** An RGBA picture, 4 bytes a pixel, row after row */
export type RgbaImage = { width: number; height: number; rgba: Uint8Array };

const CHANNELS: Record<number, number> = { 0: 1, 2: 3, 3: 1, 4: 2, 6: 4 };

/**
 * A PNG's pixels in RGBA: any colour type (grey, RGB, indexed, with alpha), bit depths 1-16 (16 bits kept to their
 * high byte), tRNS's transparency. Not interlaced (Adam7): an error.
 */
export async function decodePng(png: Uint8Array): Promise<RgbaImage> {
	if (png.length < 8 || PNG_SIGNATURE.some((b, i) => png[i] !== b)) throw new Error("png: not a PNG");
	const view = new DataView(png.buffer, png.byteOffset, png.byteLength);
	let width = 0;
	let height = 0;
	let depth = 0;
	let type = 0;
	let palette: Uint8Array = new Uint8Array(0);
	let trns: Uint8Array | null = null;
	const idat: Uint8Array[] = [];
	for (let at = 8; at + 8 <= png.length;) {
		const length = view.getUint32(at);
		const name = String.fromCharCode(...png.subarray(at + 4, at + 8));
		const data = png.subarray(at + 8, at + 8 + length);
		if (name === "IHDR") {
			width = view.getUint32(at + 8);
			height = view.getUint32(at + 12);
			depth = data[8] as number;
			type = data[9] as number;
			if (data[12]) throw new Error("png: interlaced, not supported (save it without interlacing)");
			if (!(type in CHANNELS)) throw new Error(`png: unknown colour type ${type}`);
		} else if (name === "PLTE") palette = data;
		else if (name === "tRNS") trns = data;
		else if (name === "IDAT") idat.push(data);
		else if (name === "IEND") break;
		at += 12 + length;
	}
	if (!width || !height) throw new Error("png: no IHDR");

	const joined: Uint8Array<ArrayBuffer> = new Uint8Array(idat.reduce((n, d) => n + d.length, 0));
	let offset = 0;
	for (const d of idat) {
		joined.set(d, offset);
		offset += d.length;
	}
	const raw = await zlibInflate(joined);

	// Unfiltered: each row's filter undone against the row above, `bpp` bytes back for the left one
	const channels = CHANNELS[type] as number;
	const bitsPerPixel = channels * depth;
	const stride = Math.ceil((width * bitsPerPixel) / 8);
	const bpp = Math.max(1, bitsPerPixel >> 3);
	if (raw.length < height * (stride + 1)) throw new Error("png: truncated data");
	const rows = new Uint8Array(height * stride);
	for (let y = 0; y < height; y++) {
		const filter = raw[y * (stride + 1)];
		const src = raw.subarray(y * (stride + 1) + 1, (y + 1) * (stride + 1));
		const row = rows.subarray(y * stride, (y + 1) * stride);
		const up = y ? rows.subarray((y - 1) * stride, y * stride) : new Uint8Array(stride);
		for (let i = 0; i < stride; i++) {
			const a = i >= bpp ? (row[i - bpp] as number) : 0;
			const b = up[i] as number;
			const c = i >= bpp ? (up[i - bpp] as number) : 0;
			let pred = 0;
			if (filter === 1) pred = a;
			else if (filter === 2) pred = b;
			else if (filter === 3) pred = (a + b) >> 1;
			else if (filter === 4) {
				const p = a + b - c;
				const pa = Math.abs(p - a);
				const pb = Math.abs(p - b);
				const pc = Math.abs(p - c);
				pred = pa <= pb && pa <= pc ? a : pb <= pc ? b : c;
			} else if (filter !== 0) throw new Error(`png: bad filter ${filter}`);
			row[i] = ((src[i] as number) + pred) & 0xff;
		}
	}

	// A sample n of a row: 1-8 bits scaled to 0-255 (palette indexes kept), 16 bits its high byte
	const sample = (row: Uint8Array, n: number, scale: boolean) => {
		if (depth === 8) return row[n] as number;
		if (depth === 16) return row[n * 2] as number;
		const bit = n * depth;
		const v = ((row[bit >> 3] as number) >> (8 - depth - (bit & 7))) & ((1 << depth) - 1);
		return scale ? Math.round((v * 255) / ((1 << depth) - 1)) : v;
	};
	const rawSample = (row: Uint8Array, n: number) =>
		depth === 16 ? ((row[n * 2] as number) << 8) | (row[n * 2 + 1] as number) : sample(row, n, false);
	const trnsValue = (i: number) => (trns && trns.length >= i * 2 + 2 ? (trns[i * 2] << 8) | trns[i * 2 + 1] : -1);

	const rgba = new Uint8Array(width * height * 4);
	for (let y = 0; y < height; y++) {
		const row = rows.subarray(y * stride, (y + 1) * stride);
		for (let x = 0; x < width; x++) {
			const o = (y * width + x) * 4;
			if (type === 3) {
				const i = sample(row, x, false);
				rgba.set(palette.subarray(i * 3, i * 3 + 3), o);
				rgba[o + 3] = trns && i < trns.length ? (trns[i] as number) : 255;
			} else if (type === 0 || type === 4) {
				const g = sample(row, x * channels, true);
				rgba.set([g, g, g], o);
				rgba[o + 3] = type === 4 ? sample(row, x * 2 + 1, true) : rawSample(row, x) === trnsValue(0) ? 0 : 255;
			} else {
				for (let c = 0; c < 3; c++) rgba[o + c] = sample(row, x * channels + c, true);
				const opaque =
					type === 6
						? sample(row, x * 4 + 3, true)
						: rawSample(row, x * 3) === trnsValue(0) &&
							  rawSample(row, x * 3 + 1) === trnsValue(1) &&
							  rawSample(row, x * 3 + 2) === trnsValue(2)
							? 0
							: 255;
				rgba[o + 3] = opaque;
			}
		}
	}
	return { width, height, rgba };
}

export function bytesToBase64(bytes: Uint8Array) {
	let binary = "";
	for (let i = 0; i < bytes.length; i += 0x8000) binary += String.fromCharCode(...bytes.subarray(i, i + 0x8000));
	return btoa(binary);
}

export function base64ToBytes(base64: string) {
	const binary = atob(base64);
	const bytes = new Uint8Array(binary.length);
	for (let i = 0; i < binary.length; i++) bytes[i] = binary.charCodeAt(i);
	return bytes;
}
