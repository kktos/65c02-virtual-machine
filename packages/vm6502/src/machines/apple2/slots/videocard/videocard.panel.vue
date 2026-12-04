<template>
	<div class="flex flex-col gap-3 min-h-0 text-xs text-gray-300">
		<div v-if="error" class="text-red-400">{{ error }}</div>
		<div v-else-if="!loaded" class="text-gray-500">Waiting for the machine…</div>
		<div v-else-if="!info" class="text-gray-500">No video card there.</div>
		<template v-else>
			<div class="flex items-start gap-4">
				<div class="flex-1 grid grid-cols-[auto_1fr] gap-x-3 gap-y-0.5 font-mono">
					<span class="text-gray-500">Version</span>
					<span
						class="cursor-help"
						title="Its registers' and commands' version, in its ROM at $CnF2: what a program checks for"
						>{{ VIDEOCARD_VERSION }}</span
					>
					<span class="text-gray-500">Mode</span>
					<span>{{ isBitmap ? "320x200x8" : "//e" }}</span>
					<span class="text-gray-500">VRAM used</span>
					<span>
						<span
							class="cursor-help"
							:title="`${stats.bytes.toLocaleString()} / ${VRAM_SIZE.toLocaleString()} bytes`"
							>{{ kb(stats.bytes) }} / {{ kb(VRAM_SIZE) }} KB</span
						>
						({{ percent }}%), {{ stats.rows }} / {{ VRAM_ROWS }} rows
					</span>
					<span class="text-gray-500">Display</span>
					<span v-if="isBitmap">row {{ info.display.row }}, column {{ info.display.x }}</span>
					<span
						v-else
						class="cursor-help"
						title="In the //e's modes, DISPLAY scrolls the text the card draws: its 192 lines, wrapping"
						>text scroll: line {{ info.display.row % TEXT_LINES }}, column {{ info.display.x }}</span
					>
					<span class="text-gray-500">Sprites</span>
					<span>
						<span class="cursor-help" title="The table's entries with an image (a width and a height not 0)"
							>{{ setSprites }} / {{ SPRITE_COUNT }} with an image</span
						>,
						<span class="cursor-help" title="Those drawn: an image and the visible flag"
							>{{ visibleSprites }} shown</span
						>
					</span>
					<span class="text-gray-500">Font</span>
					<span v-if="info.font === undefined">ROM</span>
					<span v-else class="flex items-center gap-2">
						RAM{{ fontAt(info.font) === undefined ? "" : ` ${fontAt(info.font)}` }} at ${{
							hex(info.font, 5)
						}}
						<span class="flex rounded border border-gray-700 overflow-hidden font-sans">
							<button
								v-for="choice in FONT_CHOICES"
								:key="choice.label"
								class="px-1.5 leading-4"
								:class="
									info.romFontShown === choice.rom
										? 'bg-gray-700 text-gray-100'
										: 'text-gray-400 hover:text-gray-200'
								"
								:title="choice.title"
								@click="action('romFont', choice.rom)"
							>
								{{ choice.label }}
							</button>
						</span>
					</span>
					<span class="text-gray-500">Fonts</span>
					<span class="flex flex-wrap items-center gap-1 font-sans">
						<button
							v-for="font in fontChoices"
							:key="font.id"
							class="px-1.5 leading-4 rounded border"
							:class="[
								previewFont === font.id
									? 'bg-gray-700 text-gray-100'
									: 'text-gray-400 hover:text-gray-200',
								font.shown ? 'border-violet-400' : 'border-gray-700',
							]"
							:title="font.title"
							@click="previewFont = font.id"
							@dblclick="action('font', font.id === 'rom' ? FONT_ROM : font.id)"
						>
							{{ font.label }}
						</button>
						<span v-if="!info.fonts.length" class="text-gray-500">no RAM font defined</span>
					</span>
					<span class="text-gray-500">Colour planes</span>
					<span v-if="info.colours === undefined">none</span>
					<span v-else>
						<span title="80x24, a row every 320 bytes: a cell's foreground at row * 320 + col"
							>foreground ${{ hex(info.colours, 5) }}</span
						>,
						<span title="80x24, a row every 320 bytes: a cell's background at row * 320 + col"
							>background ${{ hex(info.colours + COLOUR_PLANE_BG, 5) }}</span
						>
						<span class="text-gray-400" title="The pen: what the console colours a character with">
							· pen {{ hex(info.console.fg, 1) }} on {{ hex(info.console.bg, 1) }}
						</span>
						<span
							v-if="info.console.tracking"
							class="text-gray-400"
							title="The text page watched: what is written there coloured (PR#n, COLOURS' TRACK)"
							>· tracking</span
						>
					</span>
				</div>
				<!-- The palette: its 256 entries, 16 by row -->
				<div class="shrink-0 flex flex-col gap-0.5">
					<span class="text-gray-500">Palette</span>
					<canvas
						ref="paletteCanvas"
						:width="PALETTE_SIDE"
						:height="PALETTE_SIDE"
						class="block border border-gray-700 [image-rendering:pixelated] cursor-crosshair"
						:style="{ width: `${PALETTE_SIDE * SWATCH}px`, height: `${PALETTE_SIDE * SWATCH}px` }"
						@mousemove="hoverPalette"
						@mouseleave="hoveredEntry = undefined"
					></canvas>
				</div>
			</div>

			<!-- The lower part: the VRAM, or the glyphs of the font picked in Fonts -->
			<div class="flex border-b border-gray-700">
				<button
					v-for="tab in TABS"
					:key="tab.id"
					class="px-3 py-0.5 -mb-px border-b-2"
					:class="
						lowerTab === tab.id
							? 'border-cyan-400 text-gray-100'
							: 'border-transparent text-gray-400 hover:text-gray-200'
					"
					:title="tab.title"
					@click="lowerTab = tab.id"
				>
					{{ tab.id === "glyphs" ? `Glyphs: ${previewTitle}` : tab.label }}
				</button>
			</div>

			<!-- The font picked in Fonts: its 320 glyphs, 40 a row, as numbered -->
			<div v-show="lowerTab === 'glyphs'" class="flex flex-col gap-0.5">
				<span class="text-gray-500"
					>320 glyphs, 40 a row: rows 0-5 the primary charset, 6-7 the alt's $40-$7F</span
				>
				<canvas
					ref="glyphCanvas"
					:width="GLYPHS_WIDTH"
					:height="GLYPHS_HEIGHT"
					class="block border border-gray-700 [image-rendering:pixelated] cursor-crosshair self-start"
					:style="{ width: `${GLYPHS_WIDTH * GLYPH_SCALE}px`, height: `${GLYPHS_HEIGHT * GLYPH_SCALE}px` }"
					@mousemove="hoverGlyph"
					@mouseleave="hoveredGlyph = undefined"
				></canvas>
			</div>

			<div v-show="lowerTab === 'vram'" class="flex flex-wrap items-center gap-x-3 gap-y-1">
				<div class="flex rounded border border-gray-700 overflow-hidden">
					<button
						v-for="choice in VIEWS"
						:key="choice.id"
						class="px-2 py-0.5"
						:class="view === choice.id ? 'bg-gray-700 text-gray-100' : 'text-gray-400 hover:text-gray-200'"
						:title="choice.title"
						@click="view = choice.id"
					>
						{{ choice.label }}
					</button>
				</div>
				<span v-if="isBitmap" class="flex items-center gap-1"
					><i class="legend border-cyan-400"></i>Display</span
				>
				<span
					v-else
					class="flex items-center gap-1 cursor-help"
					title="In the //e's modes the card shows the //e's text, not the VRAM: its first 200 rows are what is left there"
					><i class="legend border-gray-600 bg-gray-800"></i>Bitmap, not shown</span
				>
				<span class="flex items-center gap-1"><i class="legend border-amber-400"></i>Sprite</span>
				<span class="flex items-center gap-1"
					><i class="legend border-dashed border-gray-400"></i>Hidden sprite</span
				>
				<span class="flex items-center gap-1"><i class="legend border-violet-400"></i>Font shown</span>
				<span class="flex items-center gap-1"
					><i class="legend border-dashed border-violet-400"></i>Font, not shown</span
				>
				<span class="flex items-center gap-1"><i class="legend border-pink-400"></i>Colours</span>
			</div>

			<!-- The whole VRAM (VRAM_ROWS rows): the window's width, scrolled through -->
			<div v-show="lowerTab === 'vram'" class="flex-1 min-h-0 overflow-auto">
				<canvas
					ref="canvas"
					:width="CANVAS_WIDTH"
					:height="VRAM_ROWS"
					class="block w-full h-auto [image-rendering:pixelated] cursor-crosshair"
					:style="{ minWidth: `${CANVAS_WIDTH}px` }"
					@mousemove="hover"
					@mouseleave="hovered = undefined"
				></canvas>
			</div>

			<div class="h-4 shrink-0 font-mono text-gray-400">
				<template v-if="hoveredGlyph !== undefined">
					glyph {{ hoveredGlyph }} (${{ hex(hoveredGlyph, 3) }}) · {{ glyphName(hoveredGlyph) }}
				</template>
				<template v-else-if="hoveredEntry">
					palette ${{ hex(hoveredEntry.index, 2) }} ({{ hoveredEntry.index }}) = #{{ hoveredEntry.rgb }}
				</template>
				<template v-else-if="hovered">
					{{ hovered.x }},{{ hovered.y }} · ${{ hex(hovered.address, 5) }} = ${{ hex(hovered.value, 2) }}
					<span v-if="hovered.regions.length" class="text-gray-300">· {{ hovered.regions.join(", ") }}</span>
				</template>
			</div>
		</template>
	</div>
</template>

<script lang="ts" setup>
import { computed, ref, watch } from "vue";
import { useCardPanel } from "@/composables/useCardPanel";
import type { PanelProps } from "@/types/panel.interface";
import { VRAM_ROWS } from "./video.card.commands";
import { FONT_CELL, FONT_FROM_ROM, FONT_ROM, FONT_SIZE, fontAddress, fontAt } from "./video.card.font";
import type { VideoCardInfo } from "./video.card.info";
import { BITMAP_HEIGHT, BITMAP_WIDTH, VideoCardMode } from "./video.card.modes";
import { VRAM_SIZE } from "./video.card.regs";
import { VIDEOCARD_VERSION } from "./video.card.rom";
import { SPRITE_COUNT, SpriteFlag } from "./video.card.sprites";
import { COLOUR_PLANE_BG, COLOUR_PLANE_SIZE, TEXT_LINES, TEXT_ROWS } from "./video.card.text";

const props = defineProps<PanelProps>();
const { info, loaded, error, action } = useCardPanel<VideoCardInfo>(props.target);

/** The text shown in the RAM font or the ROM's: the debugger's view, the card's font unchanged */
const FONT_CHOICES = [
	{ label: "RAM", rom: false, title: "The text in the program's font" },
	{ label: "ROM", rom: true, title: "The text in the ROM's font (a view: the program's font stays set)" },
] as const;

const VIEWS = [
	{ id: "colours", label: "Colours", title: "The VRAM through the palette" },
	{ id: "used", label: "Used", title: "The bytes not 0, the background colour" },
] as const;
const view = ref<(typeof VIEWS)[number]["id"]>("colours");

/** The lower part's tabs: the VRAM, or a font's glyphs (on demand) */
const TABS = [
	{ id: "vram", label: "VRAM", title: "The whole VRAM, its regions outlined" },
	{ id: "glyphs", label: "Glyphs", title: "The glyphs of the font picked in Fonts" },
] as const;
const lowerTab = ref<(typeof TABS)[number]["id"]>("vram");

/** The VRAM, then a gap, then a strip marking its rows not all 0 */
const STRIP_X = BITMAP_WIDTH + 4;
/** The bitmap's rows, not shown (the //e's modes): their colours scaled down to this */
const DIM = 0.3;

const isBitmap = computed(() => info.value?.mode === VideoCardMode.BITMAP_320X200X8);
const CANVAS_WIDTH = STRIP_X + 6;
const USED_RGB = [0x4a, 0xde, 0x80];
const FREE_RGB = [0x1f, 0x29, 0x37];

/** Bytes in KB, a decimal unless whole (62.5, 256) */
const kb = (bytes: number) => {
	const value = bytes / 1024;
	return Number.isInteger(value) ? value.toString() : value.toFixed(1);
};
const hex = (value: number, width: number) => value.toString(16).toUpperCase().padStart(width, "0");

/** The bytes not 0, by row */
const rowUse = computed(() => {
	const counts = new Uint16Array(VRAM_ROWS);
	const vram = info.value?.vram;
	if (!vram) return counts;
	for (let row = 0; row < VRAM_ROWS; row++)
		for (let at = row * BITMAP_WIDTH, end = at + BITMAP_WIDTH; at < end; at++) if (vram[at]) counts[row]!++;
	return counts;
});
const stats = computed(() => {
	let bytes = 0;
	let rows = 0;
	for (const count of rowUse.value) {
		bytes += count;
		if (count) rows++;
	}
	return { bytes, rows };
});
const percent = computed(() => ((stats.value.bytes / VRAM_SIZE) * 100).toFixed(1));

/** A sprite's image is set: it has a size */
const sprites = computed(() =>
	(info.value?.sprites ?? []).map((sprite, id) => ({ ...sprite, id })).filter((sprite) => sprite.w && sprite.h),
);
const isVisible = (flags: number) => (flags & SpriteFlag.VISIBLE) !== 0;
const visibleSprites = computed(() => sprites.value.filter((sprite) => isVisible(sprite.flags)).length);
const setSprites = computed(() => sprites.value.length);

type Rect = { x: number; y: number; w: number; h: number };

/** The bitmap shown, in VRAM: from its display start, wrapping at the VRAM's rows and at 320 (up to 4 rects) */
const displayRects = computed<Rect[]>(() => {
	if (!info.value || !isBitmap.value) return [];
	const { row, x } = info.value.display;
	const rows = [{ y: row, h: Math.min(BITMAP_HEIGHT, VRAM_ROWS - row) }];
	if (rows[0]!.h < BITMAP_HEIGHT) rows.push({ y: 0, h: BITMAP_HEIGHT - rows[0]!.h });
	const columns = x
		? [
				{ x, w: BITMAP_WIDTH - x },
				{ x: 0, w: x },
			]
		: [{ x: 0, w: BITMAP_WIDTH }];
	return rows.flatMap((r) => columns.map((c) => ({ ...c, ...r })));
});

/** `length` bytes from `start` on the 320-wide surface: a part row, the full rows, a part row; or within a row */
const runRects = (start: number, length: number) => {
	const end = start + length;
	const startX = start % BITMAP_WIDTH;
	const endX = end % BITMAP_WIDTH;
	const firstRow = Math.ceil(start / BITMAP_WIDTH);
	const lastRow = Math.floor(end / BITMAP_WIDTH);
	if (lastRow < firstRow) return [{ x: startX, y: lastRow, w: length, h: 1 }];
	const rects: Rect[] = [];
	if (startX) rects.push({ x: startX, y: firstRow - 1, w: BITMAP_WIDTH - startX, h: 1 });
	if (lastRow > firstRow) rects.push({ x: 0, y: firstRow, w: BITMAP_WIDTH, h: lastRow - firstRow });
	if (endX) rects.push({ x: 0, y: lastRow, w: endX, h: 1 });
	return rects;
};

/** The RAM fonts defined, and the one shown (one at an address of its own, a save state's from before the numbers) */
const fontRegions = computed(() => {
	if (!info.value) return [];
	const { font: shown, fonts } = info.value;
	const regions = fonts.map((font) => ({
		label: `font ${font}`,
		shown: fontAddress(font) === shown,
		rects: runRects(fontAddress(font), FONT_SIZE),
	}));
	if (shown !== undefined && fontAt(shown) === undefined)
		regions.push({ label: "font", shown: true, rects: runRects(shown, FONT_SIZE) });
	return regions;
});

/** Fonts' buttons: the ROM's, then the RAM fonts defined; the one shown marked */
const fontChoices = computed(() => {
	if (!info.value) return [];
	const shown = info.value.font;
	return [
		{
			id: "rom" as const,
			label: "ROM",
			shown: shown === undefined,
			title: "The ROM's font ($FF). Click: its glyphs (the Glyphs tab); double-click: shown",
		},
		...info.value.fonts.map((font) => ({
			id: font,
			label: String(font),
			shown: fontAddress(font) === shown,
			title: `Font ${font}, at $${hex(fontAddress(font), 5)}${fontAddress(font) === shown ? ", shown" : ""}. Click: its glyphs (the Glyphs tab); double-click: shown`,
		})),
	];
});

/** The font previewed: the ROM's or a RAM one; the one shown at first, then the one clicked */
const previewFont = ref<"rom" | number>();
watch(
	() => [info.value?.font, info.value?.fonts.join()],
	() => {
		const current = previewFont.value;
		if (current === "rom" || (current !== undefined && info.value?.fonts.includes(current))) return;
		const shown = info.value?.font;
		previewFont.value = shown === undefined ? "rom" : (fontAt(shown) ?? "rom");
	},
	{ immediate: true },
);
const previewTitle = computed(() => (previewFont.value === "rom" ? "The ROM's font" : `Font ${previewFont.value}`));

const GLYPHS_PER_ROW = 40;
const GLYPH_COUNT = FONT_SIZE / FONT_CELL;
const GLYPHS_WIDTH = GLYPHS_PER_ROW * FONT_CELL;
const GLYPHS_HEIGHT = (GLYPH_COUNT / GLYPHS_PER_ROW) * FONT_CELL;
const GLYPH_SCALE = 2;
const glyphCanvas = ref<HTMLCanvasElement>();
let glyphImage: ImageData | undefined;

const drawGlyphs = () => {
	const ctx = glyphCanvas.value?.getContext("2d");
	if (!ctx || !info.value || previewFont.value === undefined) return;
	const rom = previewFont.value === "rom";
	const start = rom ? 0 : fontAddress(previewFont.value as number);
	const bytes = rom ? FONT_FROM_ROM : info.value.vram;
	glyphImage ??= ctx.createImageData(GLYPHS_WIDTH, GLYPHS_HEIGHT);
	const pixels = glyphImage.data;
	for (let glyph = 0; glyph < GLYPH_COUNT; glyph++) {
		const left = (glyph % GLYPHS_PER_ROW) * FONT_CELL;
		const top = Math.floor(glyph / GLYPHS_PER_ROW) * FONT_CELL;
		// A glyph's cell on a checkerboard of two greys, its dots white
		const cell = (glyph + Math.floor(glyph / GLYPHS_PER_ROW)) & 1 ? 0x1f : 0x37;
		for (let line = 0; line < FONT_CELL; line++) {
			const bits = bytes[start + glyph * FONT_CELL + line]!;
			for (let dot = 0; dot < FONT_CELL; dot++) {
				const out = ((top + line) * GLYPHS_WIDTH + left + dot) * 4;
				const grey = bits & (0x80 >> dot) ? 0xf3 : cell;
				pixels[out] = grey;
				pixels[out + 1] = grey;
				pixels[out + 2] = grey;
				pixels[out + 3] = 0xff;
			}
		}
	}
	ctx.putImageData(glyphImage, 0, 0);
};

watch([info, previewFont, glyphCanvas], drawGlyphs);

/** A glyph's code, as the //e shows it: `$C1 normal`, `alt charset $5B` */
const glyphName = (glyph: number) => {
	if (glyph >= 256) return `alt charset $${hex(glyph - 256 + 0x40, 2)}`;
	const kind = glyph < 0x40 ? "inverse" : glyph < 0x80 ? "flashing" : "normal";
	return `$${hex(glyph, 2)} ${kind}`;
};
const hoveredGlyph = ref<number>();
const hoverGlyph = (event: MouseEvent) => {
	const x = Math.floor(event.offsetX / GLYPH_SCALE / FONT_CELL);
	const y = Math.floor(event.offsetY / GLYPH_SCALE / FONT_CELL);
	const glyph = y * GLYPHS_PER_ROW + x;
	hoveredGlyph.value = x >= 0 && x < GLYPHS_PER_ROW && glyph >= 0 && glyph < GLYPH_COUNT ? glyph : undefined;
};

/**
 * The colour plane: its foregrounds' and its backgrounds' blocks, 80x24 side by side; its rows' runs when a row's
 * 160 bytes go over two of the surface's (its address past column 160)
 */
const colourRects = computed<Rect[]>(() => {
	const start = info.value?.colours;
	if (start === undefined) return [];
	const x = start % BITMAP_WIDTH;
	const y = Math.floor(start / BITMAP_WIDTH);
	const w = COLOUR_PLANE_BG;
	if (x + 2 * w <= BITMAP_WIDTH)
		return [
			{ x, y, w, h: TEXT_ROWS },
			{ x: x + w, y, w, h: TEXT_ROWS },
		];
	return Array.from({ length: TEXT_ROWS }, (_, row) => runRects(start + row * BITMAP_WIDTH, 2 * w)).flat();
});

/** The colour plane's cell a VRAM address holds: `colours row 3 · col 12 fg` */
const colourCell = (address: number) => {
	const start = info.value?.colours;
	if (start === undefined || address < start || address >= start + COLOUR_PLANE_SIZE) return [];
	const offset = address - start;
	const x = offset % BITMAP_WIDTH;
	if (x >= 2 * COLOUR_PLANE_BG) return [];
	const row = Math.floor(offset / BITMAP_WIDTH);
	const col = x % COLOUR_PLANE_BG;
	return [`colours row ${row} · col ${col} ${x < COLOUR_PLANE_BG ? "fg" : "bg"}`];
};

const inside = (rect: Rect, x: number, y: number) =>
	x >= rect.x && x < rect.x + rect.w && y >= rect.y && y < rect.y + rect.h;

const imageRect = (sprite: { imageX: number; imageY: number; w: number; h: number }): Rect => ({
	x: sprite.imageX,
	y: sprite.imageY,
	w: sprite.w,
	h: sprite.h,
});

const canvas = ref<HTMLCanvasElement>();
let image: ImageData | undefined;

const strokeRect = (ctx: CanvasRenderingContext2D, rect: Rect, colour: string, dashed = false) => {
	ctx.strokeStyle = colour;
	ctx.setLineDash(dashed ? [2, 2] : []);
	ctx.strokeRect(rect.x + 0.5, rect.y + 0.5, rect.w - 1, rect.h - 1);
};

const draw = () => {
	const ctx = canvas.value?.getContext("2d");
	if (!ctx || !info.value) return;
	const { vram, palette } = info.value;
	image ??= ctx.createImageData(CANVAS_WIDTH, VRAM_ROWS);
	const pixels = image.data;
	pixels.fill(0);
	const used = view.value === "used";
	for (let y = 0; y < VRAM_ROWS; y++) {
		const dim = !isBitmap.value && y < BITMAP_HEIGHT;
		for (let x = 0; x < BITMAP_WIDTH; x++) {
			const value = vram[y * BITMAP_WIDTH + x]!;
			const out = (y * CANVAS_WIDTH + x) * 4;
			if (used) pixels.set(value ? USED_RGB : FREE_RGB, out);
			else pixels.set(palette.subarray(value * 4, value * 4 + 3), out);
			if (dim) for (let c = 0; c < 3; c++) pixels[out + c] = pixels[out + c]! * DIM;
			pixels[out + 3] = 0xff;
		}
		const rgb = rowUse.value[y] ? USED_RGB : FREE_RGB;
		for (let x = STRIP_X; x < CANVAS_WIDTH; x++) {
			const out = (y * CANVAS_WIDTH + x) * 4;
			pixels.set(rgb, out);
			pixels[out + 3] = 0xff;
		}
	}
	ctx.putImageData(image, 0, 0);

	ctx.lineWidth = 1;
	for (const rect of displayRects.value) strokeRect(ctx, rect, "#22d3ee");
	for (const sprite of sprites.value)
		strokeRect(ctx, imageRect(sprite), isVisible(sprite.flags) ? "#fbbf24" : "#9ca3af", !isVisible(sprite.flags));
	for (const region of fontRegions.value)
		for (const rect of region.rects) strokeRect(ctx, rect, "#a78bfa", !region.shown);
	for (const rect of colourRects.value) strokeRect(ctx, rect, "#f472b6");
};

watch([info, view, canvas], draw);

/** The palette's grid: 16x16 entries, each a SWATCH-pixel square on screen */
const PALETTE_SIDE = 16;
const SWATCH = 10;
const paletteCanvas = ref<HTMLCanvasElement>();
let paletteImage: ImageData | undefined;

const drawPalette = () => {
	const ctx = paletteCanvas.value?.getContext("2d");
	if (!ctx || !info.value) return;
	paletteImage ??= ctx.createImageData(PALETTE_SIDE, PALETTE_SIDE);
	paletteImage.data.set(info.value.palette);
	// Opaque, whatever the entry's alpha
	for (let at = 3; at < paletteImage.data.length; at += 4) paletteImage.data[at] = 0xff;
	ctx.putImageData(paletteImage, 0, 0);
};

watch([info, paletteCanvas], drawPalette);

const hoveredEntry = ref<{ index: number; rgb: string }>();
const hoverPalette = (event: MouseEvent) => {
	const target = event.currentTarget as HTMLCanvasElement;
	const x = Math.floor((event.offsetX * PALETTE_SIDE) / target.clientWidth);
	const y = Math.floor((event.offsetY * PALETTE_SIDE) / target.clientHeight);
	if (!info.value || x < 0 || y < 0 || x >= PALETTE_SIDE || y >= PALETTE_SIDE) {
		hoveredEntry.value = undefined;
		return;
	}
	const index = y * PALETTE_SIDE + x;
	const rgb = Array.from(info.value.palette.subarray(index * 4, index * 4 + 3), (c) => hex(c, 2)).join("");
	hoveredEntry.value = { index, rgb };
};

const hovered = ref<{ x: number; y: number; address: number; value: number; regions: string[] }>();
const hover = (event: MouseEvent) => {
	// The canvas stretched to the panel's width: back to its pixels
	const target = event.currentTarget as HTMLCanvasElement;
	const x = Math.floor((event.offsetX * CANVAS_WIDTH) / target.clientWidth);
	const y = Math.floor((event.offsetY * VRAM_ROWS) / target.clientHeight);
	if (!info.value || x >= BITMAP_WIDTH || y >= VRAM_ROWS) {
		hovered.value = undefined;
		return;
	}
	const address = y * BITMAP_WIDTH + x;
	const regions = [
		...(displayRects.value.some((rect) => inside(rect, x, y)) ? ["display"] : []),
		...(!isBitmap.value && y < BITMAP_HEIGHT ? ["bitmap, not shown"] : []),
		...fontRegions.value
			.filter((region) => region.rects.some((rect) => inside(rect, x, y)))
			.map((region) => `${region.label}${region.shown ? " (shown)" : ""}`),
		...colourCell(address),
		...sprites.value
			.filter((sprite) => inside(imageRect(sprite), x, y))
			.map((sprite) => `sprite ${sprite.id}${isVisible(sprite.flags) ? "" : " (hidden)"}`),
	];
	hovered.value = { x, y, address, value: info.value.vram[address]!, regions };
};
</script>

<style scoped>
.legend {
	display: inline-block;
	width: 10px;
	height: 10px;
	border-width: 1px;
}
</style>
