// A modern picture to what the //e's video card shows (docs/apple2/VIDEOCARD.md): a byte a pixel through its 256-colour
// palette. For its sprites, tiles and screens: `scripts/img2vc.mjs` is its command line.
//
// - The background: the transparent pixels, or else the most common colour of the picture's border; it becomes the
//   key colour (a sprite's pixels left out, COPY's transparent one).
// - The sprites: the blobs on the background, found (`findSprites`), or rects given; each resampled to its size.
// - Resampling: `majority` for pixel art (a cell takes the colour most of its pixels have: the art's edges stay
//   sharp, a JPEG's noise is voted out), `average` for photos (a cell's mean, then dithered or not).
// - The palette: the colours used, merged when close (`merge`), cut down to `colours` (median cut, by variance).
//
// No dependency, no DOM: the app can use it as well (a picture dropped on the emulator).

import type { RgbaImage } from "./png.lib.ts";

export type Rgb = [number, number, number];
export type Rect = { x: number; y: number; w: number; h: number };

/** The background: the colour of the key, or `null` for the transparent pixels */
export type Background = { rgb: Rgb | null };

/** A converted picture: palette indexes (the key: -1), row after row */
export type IndexedImage = { width: number; height: number; pixels: Int16Array; source: Rect };

export type ConvertOptions = {
	/** The sprites' rects in the picture; none: found on the background */
	rects?: Rect[];
	/** Each picture's size: exactly (`fit` false), or the largest within it keeping its aspect (centred, padded with the key) */
	width: number;
	height: number;
	fit?: boolean;
	/** The palette's size, the key apart (1-255) */
	colours: number;
	resample?: "majority" | "average";
	dither?: boolean;
	/** Two colours closer than this (the sum of their channels' differences) are one (majority: 60) */
	merge?: number;
	/** findSprites: blobs closer than this are one sprite (4); smaller than `minSize` both ways: dropped (a tenth of the largest) */
	gap?: number;
	minSize?: number;
	/** A pixel this close to the background's colour is background */
	bgTolerance?: number;
	/** No background: every pixel coloured but the transparent ones (a screen, a photo) */
	opaque?: boolean;
};

export type Conversion = { palette: Rgb[]; images: IndexedImage[]; background: Background };

const distance = (a: Rgb, b: Rgb) => Math.abs(a[0] - b[0]) + Math.abs(a[1] - b[1]) + Math.abs(a[2] - b[2]);

function pixelAt(img: RgbaImage, x: number, y: number): [Rgb, number] {
	const o = (y * img.width + x) * 4;
	const p = img.rgba;
	return [[p[o] as number, p[o + 1] as number, p[o + 2] as number], p[o + 3] as number];
}

/** The transparent pixels if there are any (alpha < 128), or else the most common colour of the border */
export function findBackground(img: RgbaImage): Background {
	const counts = new Map<number, number>();
	let transparent = 0;
	const visit = (x: number, y: number) => {
		const [rgb, alpha] = pixelAt(img, x, y);
		if (alpha < 128) transparent++;
		const key = (rgb[0] << 16) | (rgb[1] << 8) | rgb[2];
		counts.set(key, (counts.get(key) ?? 0) + 1);
	};
	for (let x = 0; x < img.width; x++) {
		visit(x, 0);
		visit(x, img.height - 1);
	}
	for (let y = 1; y < img.height - 1; y++) {
		visit(0, y);
		visit(img.width - 1, y);
	}
	if (transparent) return { rgb: null };
	let best = 0;
	let bestCount = -1;
	for (const [key, count] of counts)
		if (count > bestCount) {
			best = key;
			bestCount = count;
		}
	return { rgb: [best >> 16, (best >> 8) & 255, best & 255] };
}

function isBackground(img: RgbaImage, x: number, y: number, bg: Background, tolerance: number) {
	const [rgb, alpha] = pixelAt(img, x, y);
	if (alpha < 128) return true;
	return bg.rgb !== null && distance(rgb, bg.rgb) <= tolerance;
}

/**
 * The sprites on the background: its blobs (8-connected), those closer than `gap` merged (a ship's flame, an
 * explosion's sparks), those smaller than `minSize` both ways dropped (the stars; by default a tenth of the
 * largest blob's side). In reading order: rows (a blob
 * whose middle is within the row's height), each from left to right.
 */
export function findSprites(img: RgbaImage, bg: Background, gap = 4, minSize?: number, tolerance = 60): Rect[] {
	const { width, height } = img;
	const solid = new Uint8Array(width * height);
	for (let y = 0; y < height; y++)
		for (let x = 0; x < width; x++) solid[y * width + x] = isBackground(img, x, y, bg, tolerance) ? 0 : 1;

	const boxes: Rect[] = [];
	const stack: number[] = [];
	for (let start = 0; start < solid.length; start++) {
		if (solid[start] !== 1) continue;
		solid[start] = 2;
		stack.push(start);
		let x0 = width;
		let y0 = height;
		let x1 = -1;
		let y1 = -1;
		while (stack.length) {
			const at = stack.pop() as number;
			const x = at % width;
			const y = (at - x) / width;
			x0 = Math.min(x0, x);
			x1 = Math.max(x1, x);
			y0 = Math.min(y0, y);
			y1 = Math.max(y1, y);
			for (let dy = -1; dy <= 1; dy++)
				for (let dx = -1; dx <= 1; dx++) {
					const nx = x + dx;
					const ny = y + dy;
					if (nx < 0 || ny < 0 || nx >= width || ny >= height) continue;
					const n = ny * width + nx;
					if (solid[n] === 1) {
						solid[n] = 2;
						stack.push(n);
					}
				}
		}
		boxes.push({ x: x0, y: y0, w: x1 - x0 + 1, h: y1 - y0 + 1 });
	}

	// Merged until no two are within `gap` of each other
	const near = (a: Rect, b: Rect) =>
		Math.max(a.x, b.x) - Math.min(a.x + a.w, b.x + b.w) <= gap &&
		Math.max(a.y, b.y) - Math.min(a.y + a.h, b.y + b.h) <= gap;
	for (let merged = true; merged;) {
		merged = false;
		for (let i = 0; i < boxes.length && !merged; i++)
			for (let j = i + 1; j < boxes.length; j++) {
				const a = boxes[i] as Rect;
				const b = boxes[j] as Rect;
				if (!near(a, b)) continue;
				const x = Math.min(a.x, b.x);
				const y = Math.min(a.y, b.y);
				boxes[i] = { x, y, w: Math.max(a.x + a.w, b.x + b.w) - x, h: Math.max(a.y + a.h, b.y + b.h) - y };
				boxes.splice(j, 1);
				merged = true;
				break;
			}
	}

	const largest = Math.max(0, ...boxes.map((b) => Math.max(b.w, b.h)));
	const min = minSize ?? Math.max(2, Math.round(largest / 10));
	const kept = boxes.filter((b) => b.w >= min || b.h >= min).sort((a, b) => a.y - b.y);
	const rows: Rect[][] = [];
	for (const box of kept) {
		const row = rows.at(-1);
		const top = row ? Math.min(...row.map((r) => r.y)) : 0;
		const bottom = row ? Math.max(...row.map((r) => r.y + r.h)) : 0;
		const middle = box.y + box.h / 2;
		if (row && middle >= top && middle < bottom) row.push(box);
		else rows.push([box]);
	}
	return rows.flatMap((row) => row.sort((a, b) => a.x - b.x));
}

/** The size a rect is resampled to: exactly w x h, or (fit) the largest within it keeping the rect's aspect */
export function targetSize(rect: Rect, w: number, h: number, fit: boolean) {
	if (!fit) return { w, h };
	const scale = Math.min(w / rect.w, h / rect.h);
	return {
		w: Math.max(1, Math.min(w, Math.round(rect.w * scale))),
		h: Math.max(1, Math.min(h, Math.round(rect.h * scale))),
	};
}

/** A cell's colour, or null (background): its pixels' clusters voted, or their mean */
type Cell = Rgb | null;

/**
 * The rect resampled to w x h cells. majority: the colours of a cell's middle (its outer 20% left out: the art's
 * edges) grouped by `clusters` (a colour within `merge` of a cluster's mean joins it), the most common wins; the
 * background wins only against less than 40% of colour (thin lines kept). average: the mean of its opaque pixels,
 * background if most are.
 */
function resampleRect(
	img: RgbaImage,
	rect: Rect,
	w: number,
	h: number,
	bg: Background,
	opts: { mode: "majority" | "average"; merge: number; tolerance: number },
	clusters: { sum: Rgb; count: number }[],
): Cell[] {
	const clusterOf = (rgb: Rgb) => {
		for (let i = 0; i < clusters.length; i++) {
			const c = clusters[i] as { sum: Rgb; count: number };
			const mean: Rgb = [c.sum[0] / c.count, c.sum[1] / c.count, c.sum[2] / c.count];
			if (distance(rgb, mean) < opts.merge) {
				c.sum[0] += rgb[0];
				c.sum[1] += rgb[1];
				c.sum[2] += rgb[2];
				c.count++;
				return i;
			}
		}
		clusters.push({ sum: [...rgb], count: 1 });
		return clusters.length - 1;
	};

	const sx = rect.w / w;
	const sy = rect.h / h;
	const cells: Cell[] = [];
	for (let j = 0; j < h; j++)
		for (let i = 0; i < w; i++) {
			const margin = opts.mode === "majority" ? 0.2 : 0;
			const x0 = Math.floor(rect.x + (i + margin) * sx);
			const x1 = Math.max(x0 + 1, Math.ceil(rect.x + (i + 1 - margin) * sx));
			const y0 = Math.floor(rect.y + (j + margin) * sy);
			const y1 = Math.max(y0 + 1, Math.ceil(rect.y + (j + 1 - margin) * sy));
			let total = 0;
			let empty = 0;
			const votes = new Map<number, number>();
			const sum: Rgb = [0, 0, 0];
			for (let y = y0; y < Math.min(y1, img.height); y++)
				for (let x = x0; x < Math.min(x1, img.width); x++) {
					total++;
					if (isBackground(img, x, y, bg, opts.tolerance)) {
						empty++;
						continue;
					}
					const [rgb] = pixelAt(img, x, y);
					if (opts.mode === "average") {
						sum[0] += rgb[0];
						sum[1] += rgb[1];
						sum[2] += rgb[2];
					} else {
						const c = clusterOf(rgb);
						votes.set(c, (votes.get(c) ?? 0) + 1);
					}
				}
			const opaque = total - empty;
			if (opts.mode === "average") {
				cells.push(opaque * 2 > total ? [sum[0] / opaque, sum[1] / opaque, sum[2] / opaque] : null);
				continue;
			}
			let best = -1;
			let bestVotes = 0;
			for (const [c, n] of votes)
				if (n > bestVotes) {
					best = c;
					bestVotes = n;
				}
			if (best < 0 || (empty > bestVotes && bestVotes < 0.4 * total)) cells.push(null);
			else {
				// The cluster as it ends up: its mean once every picture is resampled (see convert)
				cells.push([-1 - best, 0, 0]);
			}
		}
	return cells;
}

type Weighted = { rgb: Rgb; weight: number };

/**
 * A box's best split: along each channel, the colours sorted, the cut leaving the least error (the weighted sum of
 * squares on that channel, from prefix sums); the channel whose cut removes the most error
 */
function bestSplit(box: Weighted[]) {
	let best = { gain: 0, parts: [box] as Weighted[][] };
	for (let c = 0; c < 3; c++) {
		const sorted = box.toSorted((a, b) => (a.rgb[c] as number) - (b.rgb[c] as number));
		const n = sorted.length;
		const w = new Float64Array(n + 1);
		const sum = new Float64Array(n + 1);
		const sq = new Float64Array(n + 1);
		sorted.forEach((v, i) => {
			const x = v.rgb[c] as number;
			w[i + 1] = (w[i] as number) + v.weight;
			sum[i + 1] = (sum[i] as number) + x * v.weight;
			sq[i + 1] = (sq[i] as number) + x * x * v.weight;
		});
		const error = (from: number, to: number) => {
			const weight = (w[to] as number) - (w[from] as number);
			const s = (sum[to] as number) - (sum[from] as number);
			return weight ? (sq[to] as number) - (sq[from] as number) - (s * s) / weight : 0;
		};
		const whole = error(0, n);
		for (let cut = 1; cut < n; cut++) {
			const gain = whole - error(0, cut) - error(cut, n);
			if (gain > best.gain) best = { gain, parts: [sorted.slice(0, cut), sorted.slice(cut)] };
		}
	}
	return best;
}

/**
 * Median cut, by variance: the box whose best split removes the most error split, until `n` boxes (or none can
 * be); a box's colour its weighted mean
 */
export function medianCut(colours: Weighted[], n: number): Rgb[] {
	if (!colours.length) return [];
	const boxes = [{ box: colours, split: bestSplit(colours) }];
	while (boxes.length < n) {
		let pick = 0;
		boxes.forEach((b, i) => {
			if (b.split.gain > (boxes[pick] as (typeof boxes)[number]).split.gain) pick = i;
		});
		const { split } = boxes[pick] as (typeof boxes)[number];
		if (split.gain <= 0) break;
		boxes.splice(pick, 1, ...split.parts.map((box) => ({ box, split: bestSplit(box) })));
	}
	return boxes.map(({ box }) => {
		const weight = box.reduce((s, v) => s + v.weight, 0);
		const mean = [0, 1, 2].map((c) =>
			Math.round(box.reduce((s, v) => s + (v.rgb[c] as number) * v.weight, 0) / weight),
		);
		return mean as Rgb;
	});
}

function nearest(palette: Rgb[], rgb: Rgb) {
	let best = 0;
	let bestD = Infinity;
	palette.forEach((p, i) => {
		const d = (p[0] - rgb[0]) ** 2 + (p[1] - rgb[1]) ** 2 + (p[2] - rgb[2]) ** 2;
		if (d < bestD) {
			bestD = d;
			best = i;
		}
	});
	return best;
}

/** The picture's sprites (or the rects given) converted: one palette for them all, the key apart */
export function convert(img: RgbaImage, opts: ConvertOptions): Conversion {
	const mode = opts.resample ?? "majority";
	const merge = opts.merge ?? (mode === "majority" ? 60 : 0);
	const tolerance = opts.bgTolerance ?? 60;
	const background: Background = opts.opaque ? { rgb: null } : findBackground(img);
	const rects = opts.rects ?? findSprites(img, background, opts.gap, opts.minSize, tolerance);
	if (!rects.length) throw new Error("no sprite found on the background");
	if (opts.colours < 1 || opts.colours > 255) throw new Error("colours: 1-255");

	const clusters: { sum: Rgb; count: number }[] = [];
	const resampled = rects.map((rect) => {
		const size = targetSize(rect, opts.width, opts.height, opts.fit ?? false);
		const cells = resampleRect(img, rect, size.w, size.h, background, { mode, merge, tolerance }, clusters);
		return { rect, size, cells };
	});
	// majority: a cell holds its cluster (-1 - index), its colour the cluster's mean
	const clusterRgb = clusters.map((c) => c.sum.map((v) => Math.round(v / c.count)) as Rgb);
	const colourOf = (cell: Rgb) => (cell[0] < 0 ? (clusterRgb[-1 - cell[0]] as Rgb) : cell);

	// The colours used, weighted by their cells; exact when there are few enough
	const used = new Map<string, { rgb: Rgb; weight: number }>();
	for (const { cells } of resampled)
		for (const cell of cells) {
			if (!cell) continue;
			const rgb = colourOf(cell).map(Math.round) as Rgb;
			const key = rgb.join(",");
			const entry = used.get(key);
			if (entry) entry.weight++;
			else used.set(key, { rgb, weight: 1 });
		}
	// Close ones merged (majority: the clusters drift as they grow, two may end up alike), the most used absorbing
	const colours: { rgb: Rgb; weight: number }[] = [];
	for (const c of [...used.values()].sort((a, b) => b.weight - a.weight)) {
		const into = colours.find((k) => distance(k.rgb, c.rgb) < merge);
		if (!into) colours.push({ ...c });
		else {
			const total = into.weight + c.weight;
			into.rgb = into.rgb.map((v, i) =>
				Math.round((v * into.weight + (c.rgb[i] as number) * c.weight) / total),
			) as Rgb;
			into.weight = total;
		}
	}
	const palette = (colours.length <= opts.colours ? colours.map((c) => c.rgb) : medianCut(colours, opts.colours))
		// The most used first: its letters, its entries
		.map((rgb) => ({ rgb, weight: 0 }));
	for (const c of colours)
		(
			palette[
				nearest(
					palette.map((p) => p.rgb),
					c.rgb,
				)
			] as { weight: number }
		).weight += c.weight;
	const sorted = palette
		.filter((p) => p.weight > 0)
		.sort((a, b) => b.weight - a.weight)
		.map((p) => p.rgb);

	const images = resampled.map(({ rect, size, cells }) => {
		const width = opts.fit ? opts.width : size.w;
		const height = opts.fit ? opts.height : size.h;
		const left = Math.floor((width - size.w) / 2);
		const top = Math.floor((height - size.h) / 2);
		const pixels = new Int16Array(width * height).fill(-1);
		// Floyd-Steinberg: each cell's error to its right and lower neighbours
		const error = opts.dither ? new Float32Array(size.w * size.h * 3) : null;
		for (let j = 0; j < size.h; j++)
			for (let i = 0; i < size.w; i++) {
				const cell = cells[j * size.w + i];
				if (!cell) continue;
				const rgb = [...colourOf(cell)] as Rgb;
				if (error)
					for (let c = 0; c < 3; c++)
						rgb[c] = Math.max(0, Math.min(255, rgb[c] + (error[(j * size.w + i) * 3 + c] as number)));
				const index = nearest(sorted, rgb);
				pixels[(top + j) * width + left + i] = index;
				if (!error) continue;
				const got = sorted[index] as Rgb;
				const spread = (di: number, dj: number, k: number) => {
					const x = i + di;
					const y = j + dj;
					if (x < 0 || x >= size.w || y >= size.h || !cells[y * size.w + x]) return;
					for (let c = 0; c < 3; c++) error[(y * size.w + x) * 3 + c] += ((rgb[c] - got[c]) * k) / 16;
				};
				spread(1, 0, 7);
				spread(-1, 1, 3);
				spread(0, 1, 5);
				spread(1, 1, 1);
			}
		return { width, height, pixels, source: rect };
	});
	return { palette: sorted, images, background };
}

/** The ASCII art's letters: a colour each, its code the palette entry; '.' the key */
export const ART_LETTERS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789";
export const ART_KEY = ".";

const hex = (n: number) => `$${n.toString(16).toUpperCase().padStart(2, "0")}`;

export type AsmOptions = {
	/** The labels' base: `:NAME_PAL`, `:NAME0`, `:NAME1`... */
	label: string;
	/** ascii: a .STR a row, a letter a colour (its code the entry), '.' the key; hex: .DB rows, entries from `first`, the key `key` */
	format: "ascii" | "hex";
	first?: number;
	key?: number;
	/** Where the images go off screen (UPLOAD's suggested commands): side by side from x 0 at row `vramY` */
	vramY?: number;
	/** false: the palette only (the images as raw bytes elsewhere: toBytes) */
	images?: boolean;
};

/** The palette entry of a palette index, as the format numbers them */
export function entryOf(index: number, opts: AsmOptions) {
	if (index < 0) return opts.format === "ascii" ? ART_KEY.charCodeAt(0) : (opts.key ?? 0);
	return opts.format === "ascii" ? ART_LETTERS.charCodeAt(index) : (opts.first ?? 1) + index;
}

/** The conversion as a mini-assembler (and tsAsm) listing's lines: the palette table, the images, UPLOAD commands */
export function toAsm(conv: Conversion, opts: AsmOptions): string[] {
	const { palette, images, background } = conv;
	if (opts.format === "ascii" && palette.length > ART_LETTERS.length)
		throw new Error(`ascii: ${palette.length} colours, ${ART_LETTERS.length} letters at most (hex has 255)`);
	if (opts.format === "hex" && (opts.first ?? 1) + palette.length > 256)
		throw new Error(`hex: ${palette.length} colours from entry ${opts.first ?? 1} pass 255`);
	const name = opts.label.toUpperCase();
	const out: string[] = [];
	// The labels' column: the longest (:NAME_PAL, :NAMEn) and a space
	const column = Math.max(8, name.length + 6, name.length + 2 + String(images.length - 1).length);
	const key = entryOf(-1, opts);
	const bg = background.rgb;
	out.push(
		`; ${images.length} image(s), ${palette.length} colours; the key colour ${hex(key)}, ${bg ? "the background's" : "the transparent pixels"}`,
	);
	out.push(`:${name}_NPAL EQU ${palette.length + (bg ? 1 : 0)}`);
	out.push("; The palette: an entry, its red, green, blue (PAL_INDEX, then PAL_DATA 3 times)");
	// The key's entry the background's colour: the bitmap's pixels of it show it (a sprite's never show)
	if (bg)
		out.push(`${`:${name}_PAL`.padEnd(column)} .DB ${[key, ...bg].map(hex).join(", ")} ; the key: the background`);
	palette.forEach((rgb, i) => {
		const label = i === 0 && !bg ? `:${name}_PAL` : "";
		const what = opts.format === "ascii" ? ` ; '${ART_LETTERS[i]}'` : "";
		out.push(`${label.padEnd(column)} .DB ${[entryOf(i, opts), ...rgb].map(hex).join(", ")}${what}`);
	});

	// Side by side, a new row of them when the next passes x 320
	let vx = 0;
	let vy = opts.vramY ?? 200;
	let rowHeight = 0;
	const uploads: string[] = [];
	images.forEach((img, n) => {
		const { x, y, w, h } = img.source;
		out.push(`; ${n}: ${img.width}x${img.height}, from the picture's (${x}, ${y}) ${w}x${h}`);
		for (let row = 0; opts.images !== false && row < img.height; row++) {
			const label = row === 0 ? `:${name}${n}` : "";
			const values = Array.from(img.pixels.subarray(row * img.width, (row + 1) * img.width), (p) =>
				entryOf(p, opts),
			);
			const text =
				opts.format === "ascii"
					? `.STR "${String.fromCharCode(...values)}"`
					: `.DB ${values.map(hex).join(",")}`;
			out.push(`${label.padEnd(column)} ${text}`);
		}
		if (vx + img.width > 320) {
			vx = 0;
			vy += rowHeight;
			rowHeight = 0;
		}
		uploads.push(
			`;       .DB 6`,
			`;       .DW ${vx}, ${vy}, ${img.width}, ${img.height}, :${name}${n}, ${img.width}`,
		);
		vx += img.width;
		rowHeight = Math.max(rowHeight, img.height);
	});
	out.push("; UPLOAD: the images off screen, side by side (the list's commands)");
	out.push(...uploads);
	return out;
}

/** The images' bytes one after the other (a row after the other), as `entryOf` numbers them */
export function toBytes(conv: Conversion, opts: AsmOptions) {
	const total = conv.images.reduce((n, img) => n + img.pixels.length, 0);
	const bytes = new Uint8Array(total);
	let at = 0;
	for (const img of conv.images) for (const p of img.pixels) bytes[at++] = entryOf(p, opts);
	return bytes;
}

/** A preview: the images side by side on the key colour (the background's, or black), `zoom` times */
export function preview(conv: Conversion, zoom = 4) {
	const gap = 2;
	const width = conv.images.reduce((n, img) => n + img.width + gap, gap) * zoom;
	const height = (Math.max(...conv.images.map((img) => img.height)) + gap * 2) * zoom;
	// Entry 0 the key, then the palette
	const palette = new Uint8Array(256 * 4);
	palette.set([...(conv.background.rgb ?? [0, 0, 0]), 255], 0);
	conv.palette.forEach((rgb, i) => palette.set([...rgb, 255], (i + 1) * 4));
	const pixels = new Uint8Array(width * height);
	let left = gap;
	for (const img of conv.images) {
		for (let y = 0; y < img.height; y++)
			for (let x = 0; x < img.width; x++) {
				const v = (img.pixels[y * img.width + x] as number) + 1;
				for (let dy = 0; dy < zoom; dy++)
					pixels.fill(
						v,
						((gap + y) * zoom + dy) * width + (left + x) * zoom,
						((gap + y) * zoom + dy) * width + (left + x + 1) * zoom,
					);
			}
		left += img.width + gap;
	}
	return { width, height, pixels, palette };
}
