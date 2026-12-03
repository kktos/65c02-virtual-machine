// A picture to the //e's video card (docs/apple2/VIDEOCARD.md): its sprites, tiles or a screen, a byte a pixel through
// one palette, as a listing for the mini-assembler (and tsAsm) or as raw bytes. The work is src/lib/image-convert.lib.ts.
//
//   pnpm img2vc <picture> [options]
//
// The picture: a PNG; another format (JPEG, GIF...) is converted to PNG first by macOS's sips (elsewhere: convert it).
//
//   --list               the sprites found, numbered, nothing converted
//   --only 1,3-5         those found sprites only (--list's numbers)
//   --rect x,y,w,h       a rect of the picture instead (repeatable); --whole: the whole picture
//   --opaque             no background: every pixel coloured but the transparent ones (default with --whole;
//                        --no-opaque: the background's pixels the key colour)
//   --size WxH           each image's size (default 16x16); --fit: the largest within it keeping the aspect,
//                        centred on the key colour (default for found sprites; --stretch: exactly WxH)
//   --colours N          the palette's colours, the key apart (default 16; ascii at most 62, hex 255)
//   --average            a cell's mean colour (photos), not its majority's (pixel art); --dither: Floyd-Steinberg
//   --merge N            pixel art: colours closer than N (the sum of their channels' differences) are one (60)
//   --gap N, --min N     finding sprites: blobs within N pixels are one (4); smaller than N both ways dropped
//                        (default: a tenth of the largest blob's side: the stars, the dust)
//   --format ascii|hex|bin   ascii (default): a .STR a row, a letter a colour, its code the palette entry, '.' the key;
//                        hex: .DB rows, the entries from --first (1), the key --key (0); bin: the bytes, as hex numbers them
//   --label NAME         the labels' base (default: the file's name): :NAME_PAL, :NAME0, :NAME1...
//   --org ADDR           a listing to drop on the emulator: "asm ADDR" first, "." last (the console's ASM)
//   --vram-y N         the suggested UPLOADs' row in VRAM (200: just off screen)
//   --out FILE           the listing (default: the console); bin: the bytes, the palette's listing beside it (.pal.asm)
//   --preview FILE.png   the images side by side, 4 times their size (--zoom N)
//
// Examples
//   pnpm img2vc sheet.jpg --list
//   pnpm img2vc sheet.jpg --only 2,9,12 --size 16x16 --out aliens.asm --preview aliens.png
//   pnpm img2vc sheet.jpg --only 16,22 --org $6000 --out aliens.asm      (dropped on the emulator: assembled)
//   pnpm img2vc photo.png --whole --size 320x200 --average --dither --colours 255 --format bin --out photo.bin
import { spawnSync } from "node:child_process";
import { mkdtempSync, readFileSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import path from "node:path";
import { parseArgs } from "node:util";
import { convert, findBackground, findSprites, preview, toAsm, toBytes } from "../src/lib/image-convert.lib.ts";
import { decodePng, encodeIndexedPng } from "../src/lib/png.lib.ts";

const { values: opt, positionals } = parseArgs({
	allowPositionals: true,
	allowNegative: true,
	options: {
		list: { type: "boolean" },
		only: { type: "string" },
		rect: { type: "string", multiple: true },
		whole: { type: "boolean" },
		opaque: { type: "boolean" },
		size: { type: "string", default: "16x16" },
		fit: { type: "boolean" },
		stretch: { type: "boolean" },
		colours: { type: "string", default: "16" },
		average: { type: "boolean" },
		dither: { type: "boolean" },
		merge: { type: "string" },
		gap: { type: "string", default: "4" },
		min: { type: "string" },
		format: { type: "string", default: "ascii" },
		first: { type: "string", default: "1" },
		key: { type: "string", default: "0" },
		label: { type: "string" },
		org: { type: "string" },
		"vram-y": { type: "string", default: "200" },
		out: { type: "string" },
		preview: { type: "string" },
		zoom: { type: "string", default: "4" },
		help: { type: "boolean", short: "h" },
	},
});

const fail = (message) => {
	console.error(`img2vc: ${message}`);
	process.exit(1);
};

if (opt.help || positionals.length !== 1) {
	const text = readFileSync(import.meta.filename, "utf8");
	console.log(
		text
			.split("\n")
			.filter((l) => l.startsWith("//"))
			.map((l) => l.slice(3))
			.join("\n"),
	);
	process.exit(opt.help ? 0 : 1);
}

// pnpm runs the script from the package: the paths given are the caller's
const cwd = process.env.INIT_CWD ?? process.cwd();
const file = path.resolve(cwd, positionals[0]);
const outPath = (p) => (p ? path.resolve(cwd, p) : undefined);

/** The picture's PNG bytes: as it is, or converted by sips */
function readPng(file) {
	const bytes = readFileSync(file);
	if (bytes[0] === 0x89 && bytes[1] === 0x50) return new Uint8Array(bytes);
	const png = path.join(mkdtempSync(path.join(tmpdir(), "img2vc-")), "picture.png");
	const { status } = spawnSync("sips", ["-s", "format", "png", file, "--out", png], { stdio: "ignore" });
	if (status !== 0)
		fail(`${path.basename(file)}: not a PNG, and sips (macOS) could not convert it: convert it to PNG`);
	return new Uint8Array(readFileSync(png));
}

const int = (name, value, min, max) => {
	const n = Number(value);
	if (!Number.isInteger(n) || n < min || n > max) fail(`--${name}: ${value}, a number ${min}-${max}`);
	return n;
};

/** "1,3-5" as [1, 3, 4, 5] */
const numbers = (text) =>
	text.split(",").flatMap((part) => {
		const [a, b = a] = part.split("-").map((v) => int("only", v, 0, 9999));
		return Array.from({ length: b - a + 1 }, (_, i) => a + i);
	});

const image = await decodePng(readPng(file));
const gap = int("gap", opt.gap, 0, 1000);
const minSize = opt.min === undefined ? undefined : int("min", opt.min, 1, 10000);

let rects;
if (opt.whole) rects = [{ x: 0, y: 0, w: image.width, h: image.height }];
else if (opt.rect)
	rects = opt.rect.map((r) => {
		const [x, y, w, h] = r.split(",").map((v) => int("rect", v, 0, 100000));
		if (h === undefined || !w || !h) fail(`--rect ${r}: x,y,w,h`);
		return { x, y, w, h };
	});
else {
	const found = findSprites(image, findBackground(image), gap, minSize);
	if (opt.list) {
		console.log(`${path.basename(file)}: ${image.width}x${image.height}, ${found.length} sprite(s)`);
		found.forEach((r, i) => console.log(`${String(i).padStart(4)}: ${r.x},${r.y},${r.w},${r.h}`));
		process.exit(0);
	}
	rects = opt.only
		? numbers(opt.only).map((i) => found[i] ?? fail(`--only ${i}: ${found.length} sprites found (--list)`))
		: found;
}

const [width, height] = opt.size.split("x").map((v) => int("size", v, 1, 320));
if (height === undefined) fail(`--size ${opt.size}: WxH`);
const format = opt.format;
if (!["ascii", "hex", "bin"].includes(format)) fail(`--format ${format}: ascii, hex or bin`);
const label = (opt.label ?? path.basename(file, path.extname(file)))
	.replace(/[^A-Za-z0-9_]/g, "_")
	.replace(/^\d/, "_$&");

let conversion;
try {
	conversion = convert(image, {
		rects,
		width,
		height,
		fit: opt.stretch ? false : (opt.fit ?? !opt.whole),
		colours: int("colours", opt.colours, 1, format === "ascii" ? 62 : 255),
		resample: opt.average ? "average" : "majority",
		opaque: opt.opaque ?? opt.whole,
		dither: opt.dither,
		merge: opt.merge === undefined ? undefined : int("merge", opt.merge, 0, 765),
	});
} catch (e) {
	fail(e.message);
}

const asmOpts = {
	label,
	format: format === "bin" ? "hex" : format,
	first: int("first", opt.first, 0, 255),
	key: int("key", opt.key, 0, 255),
	vramY: int("vram-y", opt["vram-y"], 0, 818),
};
let lines;
try {
	lines = toAsm(conversion, asmOpts);
} catch (e) {
	fail(e.message);
}

if (opt.org !== undefined) {
	const org = int("org", opt.org.replace(/^\$/, "0x"), 0, 0xffff);
	lines = [`asm $${org.toString(16).toUpperCase()}`, ...lines, "."];
}

const out = outPath(opt.out);
if (format === "bin") {
	if (!out) fail("--format bin: --out FILE");
	writeFileSync(out, toBytes(conversion, asmOpts));
	// The palette's listing: the images are the file
	const pal = `${out.replace(/\.[^.]*$/, "")}.pal.asm`;
	writeFileSync(pal, `${toAsm(conversion, { ...asmOpts, images: false }).join("\n")}\n`);
	console.error(`${out}: ${conversion.images.length} image(s), ${toBytes(conversion, asmOpts).length} bytes; ${pal}`);
} else if (out) {
	writeFileSync(out, `${lines.join("\n")}\n`);
	console.error(`${out}: ${conversion.images.length} image(s), ${conversion.palette.length} colours`);
} else console.log(lines.join("\n"));

if (opt.preview) {
	const p = preview(conversion, int("zoom", opt.zoom, 1, 32));
	writeFileSync(outPath(opt.preview), await encodeIndexedPng(p.width, p.height, p.pixels, p.palette));
}
