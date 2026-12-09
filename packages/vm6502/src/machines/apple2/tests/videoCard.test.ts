// The //e's monitor plugged into a video card: AppleVideo shows the card's picture (ISlotCard.createPicture),
// the card drawing the //e's modes with the motherboard's picture, the border around whatever size it has.
// And the video card itself (VideoCard): the motherboard's picture, its slot in the debug bar, its own
// 320x200 modes (320x200x8, the //e's text in its 8x8 font) and palette, its video tests.
// Its registers: the 6502 driving it (mode, VRAM address and step, data, palette). Its command lists, its display,
// its sprites, its RAM font, its colour plane, its console.

import { beforeAll, describe, expect, it, vi } from "vitest";
import type { IBus } from "@/types/bus.interface";
import type { Dict } from "@/types/dict.type";
import {
	MACHINE_STATE_OFFSET1,
	MACHINE_STATE_OFFSET2,
	MEMORY_OFFSET,
	REG_BORDERCOLOR_OFFSET,
} from "@/virtualmachine/cpu/shared-memory";
import type { AppleBus } from "../apple.bus";
import type { ISlotCard } from "../slots/slotcard.interface";
import {
	APPLE_80COL_MASK,
	APPLE_HIRES_MASK,
	APPLE_PAGE2_MASK,
	APPLE_STORE80_MASK,
	APPLE_TEXT_MASK,
	RAM_OFFSET,
} from "../shared-memory.consts";
import {
	BACKGROUND_COLOR,
	BITMAP_WIDTH,
	COLL_BYTES,
	COLL_IRQ_ENABLED,
	COLL_IRQ_PENDING,
	CYCLE_BACKWARD,
	CYCLES_PER_FRAME,
	STATUS_ERROR,
	VBL_ACTIVE,
	VBL_IRQ_ENABLED,
	VBL_IRQ_PENDING,
	SPRITE_COUNT,
	SPRITE_ENTRY_SIZE,
	type Sprite,
	SpriteFlag,
	VBL_START,
	VideoCard,
	VideoCardCmd,
	VideoCardError,
	VideoCardFont,
	VideoCardText,
	VideoCardMode,
	VideoCardReg,
	VideoCardRop,
	VRAM_ROWS,
	VRAM_SIZE,
	FONT_FROM_ROM,
	FONT_SIZE,
	COLOUR_PLANE_BG,
	COLOUR_PLANE_SIZE,
	CONSOLE_CURSOR,
	CONSOLE_FG,
	CONSOLE_PLANE,
	VIDEOCARD_CURSOR_OFF_OFFSET,
	VIDEOCARD_CURSOR_ON_OFFSET,
	VIDEOCARD_INSERT_OFFSET,
	VideoCardCursor,
	VideoCardColours,
} from "../slots/videocard/video.card";
import { consoleChar, initialConsole } from "../slots/videocard/video.card.console";
import { FONT_8X8, FONT_COUNT, FONT_ROM, FONT_ROWS, FONTS_ROW, fontAddress } from "../slots/videocard/video.card.font";
import { videoCardDebugConf } from "../slots/videocard/videocard.debug.conf";
import { GLYPH_COUNT } from "../video/charset";
import { AppleVideo } from "../video/apple.video";
import type { AppleFrame, ApplePicture, PictureContext } from "../video/picture";

const WIDTH = 640;
const HEIGHT = 480;
const CARD_COLOR = 50;
const BORDER = 5;

beforeAll(() => {
	// The text renderer's canvas: drawing does nothing here
	const noop = () => ({ data: new Uint8ClampedArray(4) });
	vi.stubGlobal(
		"OffscreenCanvas",
		class {
			getContext() {
				return new Proxy({}, { get: () => noop, set: () => true });
			}
		},
	);
});

/** A card with a 640x400 mode of its own; off, it shows the //e's modes (560x384) */
class FakeCardPicture implements ApplePicture {
	public ownMode = true;
	/** Its own mode's: 320x200 (a pixel 2x2), or 640x200 (a row 2 buffer rows) */
	public ownResolution = { width: 320, height: 200 };
	public frames: AppleFrame[] = [];
	public overrides: Dict | undefined;

	constructor(
		private motherboard: ApplePicture,
		private context: PictureContext,
	) {}

	get width() {
		return this.ownMode ? 640 : this.motherboard.width;
	}
	get height() {
		return this.ownMode ? 400 : this.motherboard.height;
	}
	get resolution() {
		return this.ownMode ? this.ownResolution : this.motherboard.resolution;
	}

	draw(frame: AppleFrame) {
		this.frames.push(frame);
		if (!this.ownMode) return this.motherboard.draw(frame);
		const top = (this.context.height - 400) / 2;
		this.context.buffer.fill(CARD_COLOR, top * this.context.width, (top + 400) * this.context.width);
	}

	describe(frame: AppleFrame) {
		return this.ownMode ? "CARD" : this.motherboard.describe(frame);
	}

	screenToAddress(x: number, y: number) {
		return this.ownMode ? { address: x, length: 1, label: `line ${y}` } : this.motherboard.screenToAddress?.(x, y);
	}

	setDebugOverrides(overrides: Dict) {
		this.overrides = overrides;
	}
}

const NO_OVERRIDES = { borderColor: -1, textFgColor: -1, textBgColor: -1 };

/** `monitor`: plugged into the card in slot 3 (the default), or the motherboard (0) */
function setup(withCard: boolean, monitor = 3) {
	const postMessage = vi.fn();
	const registers = new DataView(new ArrayBuffer(MEMORY_OFFSET));
	registers.setUint8(REG_BORDERCOLOR_OFFSET, BORDER);
	const screen = new Uint8Array(WIDTH * HEIGHT);
	let picture: FakeCardPicture | undefined;
	let context: PictureContext | undefined;
	const card = {
		slot: 3,
		createPicture: (motherboard: ApplePicture, ctx: PictureContext) => {
			context = ctx;
			picture = new FakeCardPicture(motherboard, ctx);
			return picture;
		},
	} as unknown as ISlotCard;
	const bus = (withCard ? { videoCards: [card] } : {}) as unknown as IBus;
	const video = new AppleVideo(
		{ postMessage } as unknown as Worker,
		screen,
		WIDTH,
		HEIGHT,
		registers,
		new Uint8Array(RAM_OFFSET + 0x20000),
		undefined,
		bus,
	);
	if (withCard) video.setMonitor(monitor);
	const viewRects = () => postMessage.mock.calls.filter(([m]) => m.type === "setViewRect").map(([m]) => m.rect);
	const pictures = () => postMessage.mock.calls.filter(([m]) => m.type === "setViewRect").map(([m]) => m.picture);
	const palettes = () => postMessage.mock.calls.filter(([m]) => m.type === "setPalette").length;
	return {
		video,
		screen,
		registers,
		postMessage,
		viewRects,
		pictures,
		palettes,
		picture: () => picture!,
		context: () => context!,
	};
}

const pixel = (screen: Uint8Array, x: number, y: number) => screen[y * WIDTH + x];

describe("AppleVideo with a video card", () => {
	it("without one: the motherboard's picture", () => {
		const { video, screen } = setup(false);
		video.tick();
		// GR page 1 (the power-on switches), the 560x384 picture centred: (40, 48)
		expect(video.screenToAddress(40, 48)?.address).toBe(0x400);
		expect(pixel(screen, 0, 0)).toBe(BORDER);
		expect(pixel(screen, 39, 100)).toBe(BORDER);
	});

	it("with 80STORE, PAGE2 doesn't show page 2: it selects main / aux memory", () => {
		const { video, picture, registers } = setup(true);
		const lastFrame = () => picture().frames.at(-1)!;
		registers.setUint8(MACHINE_STATE_OFFSET2, APPLE_PAGE2_MASK);
		video.tick();
		expect(lastFrame().isPage2).toBe(true);
		registers.setUint8(MACHINE_STATE_OFFSET1, APPLE_STORE80_MASK);
		video.tick();
		expect(lastFrame().isPage2).toBe(false);
		// The VIEW command / the Video panel still shows it
		video.setDebugOverrides({ ...NO_OVERRIDES, videoPage: "PAGE2" });
		expect(lastFrame().isPage2).toBe(true);
	});

	it("the Video panel's Mode: what is shown, whatever the switches", () => {
		const { video, picture, registers } = setup(true);
		const lastFrame = () => picture().frames.at(-1)!;
		registers.setUint8(MACHINE_STATE_OFFSET2, APPLE_TEXT_MASK | APPLE_HIRES_MASK);
		video.setDebugOverrides({ ...NO_OVERRIDES, videoMode: "GR", videoMixed: "MIXED" });
		expect(lastFrame()).toMatchObject({ isText: false, isHgr: false, isDblRes: false, isMixed: true });
		video.setDebugOverrides({ ...NO_OVERRIDES, videoMode: "DHGR", videoMixed: "FULL" });
		expect(lastFrame()).toMatchObject({
			isText: false,
			isHgr: true,
			isDblRes: true,
			is80Col: true,
			isMixed: false,
		});
	});

	it("gives the card the motherboard's picture and the buffer", () => {
		const { picture, context } = setup(true);
		expect(context()).toMatchObject({ width: WIDTH, height: HEIGHT });
		expect(context().buffer).toHaveLength(WIDTH * HEIGHT);
		picture().ownMode = false;
		expect(picture().width).toBe(560);
		expect(picture().height).toBe(384);
	});

	it("shows the card's picture, the border around its size", () => {
		const { video, screen, picture } = setup(true);
		video.tick();
		expect(picture().frames[0]).toMatchObject({ isText: false, isHgr: false, isPage2: false });
		// 640x400 centred: 40 lines of border above and below
		expect(pixel(screen, 0, 39)).toBe(BORDER);
		expect(pixel(screen, 0, 40)).toBe(CARD_COLOR);
		expect(pixel(screen, 639, 439)).toBe(CARD_COLOR);
		expect(pixel(screen, 0, 440)).toBe(BORDER);
		// From the picture's corner
		expect(video.screenToAddress(10, 45)).toMatchObject({ address: 10, label: "line 5" });
	});

	it("follows the picture when its size changes: border, view", () => {
		const { video, screen, picture, viewRects } = setup(true);
		// No border shown: the view is the picture
		video.setDebugOverrides({ ...NO_OVERRIDES, borderWidth: 0, borderHeight: 0 });
		video.tick();
		expect(viewRects().at(-1)).toEqual({ x: 0, y: 40, width: 640, height: 400 });

		picture().ownMode = false;
		video.tick();
		expect(viewRects().at(-1)).toEqual({ x: 40, y: 48, width: 560, height: 384 });
		// The border painted again around the smaller picture
		expect(pixel(screen, 0, 100)).toBe(BORDER);
		expect(pixel(screen, 0, 44)).toBe(BORDER);
		expect(video.screenToAddress(40, 48)?.address).toBe(0x400);
	});

	it("sends the picture's resolution with its place, again when only the resolution changes", () => {
		const { video, picture, pictures } = setup(true);
		video.tick();
		expect(pictures().at(-1)).toEqual({
			x: 0,
			y: 40,
			width: 640,
			height: 400,
			resolution: { width: 320, height: 200 },
		});

		// Same size (the card's text): sent again
		picture().ownResolution = { width: 640, height: 200 };
		video.tick();
		expect(pictures().at(-1)?.resolution).toEqual({ width: 640, height: 200 });
		const sent = pictures().length;
		video.tick();
		expect(pictures().length).toBe(sent);

		// The //e's modes: 560x192
		picture().ownMode = false;
		video.tick();
		expect(pictures().at(-1)).toEqual({
			x: 40,
			y: 48,
			width: 560,
			height: 384,
			resolution: { width: 560, height: 192 },
		});
	});

	it("sends the palette the card changed", () => {
		const { palettes, context } = setup(true);
		const before = palettes();
		context().palette.set([255, 0, 128, 255], 60 * 4);
		context().paletteChanged();
		expect(palettes()).toBe(before + 1);
	});

	it("switches outputs live: the motherboard's, the card's, the motherboard's for a slot without a card", () => {
		const { video, screen } = setup(true, 0);
		video.tick();
		expect(pixel(screen, 0, 40)).toBe(BORDER); // 560x384 picture: border down to line 47
		video.setMonitor(3);
		video.tick();
		expect(pixel(screen, 0, 40)).toBe(CARD_COLOR);
		video.setMonitor(5);
		video.tick();
		expect(pixel(screen, 0, 40)).toBe(BORDER);
		expect(video.screenToAddress(40, 48)?.address).toBe(0x400);
	});

	it("the border option, even with a repaint pending (the monitor just plugged in)", () => {
		const { video, screen } = setup(true);
		video.setDebugOverrides({ ...NO_OVERRIDES, borderColor: 1 });
		video.tick();
		expect(pixel(screen, 0, 0)).toBe(1);
	});

	it("gives the card's picture the video debug options, plugged in or not", () => {
		const { video, picture } = setup(true, 0);
		video.setDebugOverrides({ ...NO_OVERRIDES, cardOption: true });
		expect(picture().overrides).toMatchObject({ cardOption: true });
	});
});

describe("VideoCard", () => {
	const frame = { isText: true, isHgr: false, isMixed: false, is80Col: false, isPage2: false, isDblRes: false };
	const motherboard: ApplePicture = {
		width: 560,
		height: 384,
		draw: vi.fn(),
		describe: () => "TEXT 40",
		screenToAddress: (x, y) => ({ address: x + y, length: 1, label: "" }),
	};
	const picture = () => new VideoCard(4).createPicture(motherboard, {} as PictureContext);

	/** A card in 320x200x8 or not, its picture drawing into a WIDTH x HEIGHT buffer */
	function bitmapSetup(bitmap = true) {
		const card = new VideoCard(4);
		if (bitmap) card.setMode(VideoCardMode.BITMAP_320X200X8);
		const context = {
			buffer: new Uint8Array(WIDTH * HEIGHT),
			width: WIDTH,
			height: HEIGHT,
			palette: new Uint8Array(256 * 4),
			paletteChanged: vi.fn(),
			ram: new Uint8Array(0x20000),
			runTest: vi.fn(),
		};
		return { card, context, picture: card.createPicture(motherboard, context) };
	}
	const at = (buffer: Uint8Array, x: number, y: number) => buffer[y * WIDTH + x];
	const vramAt = (card: VideoCard, x: number, y: number) => card.vram[y * BITMAP_WIDTH + x];

	it("shows the motherboard's picture, but for the //e's text", () => {
		const p = picture();
		const gr = { ...frame, isText: false };
		p.draw(gr as AppleFrame);
		expect(motherboard.draw).toHaveBeenCalledWith(gr);
		expect([p.width, p.height]).toEqual([560, 384]);
		expect(p.screenToAddress?.(1, 2)?.address).toBe(3);
	});

	it("its slot in the debug bar, unless its option says no", () => {
		const p = picture();
		expect(p.describe(frame as AppleFrame)).toBe("S4 TEXT 40");
		p.setDebugOverrides?.({ videoCardShowOutput: false });
		expect(p.describe(frame as AppleFrame)).toBe("TEXT 40");
	});

	it("320x200x8: 640x400, each VRAM byte a 2x2 block of its colour, centred", () => {
		const { card, context, picture: p } = bitmapSetup();
		card.vram[0] = 7;
		card.vram[BITMAP_WIDTH + 1] = 9; // (1, 1)
		card.vram[BITMAP_WIDTH * 200 - 1] = 11; // (319, 199)
		p.draw(frame as AppleFrame);
		expect([p.width, p.height]).toEqual([640, 400]);
		expect(motherboard.draw).not.toHaveBeenCalledWith(expect.anything());
		// 40 lines above, none on the sides
		for (const [x, y] of [
			[0, 40],
			[1, 40],
			[0, 41],
			[1, 41],
		])
			expect(at(context.buffer, x!, y!)).toBe(7);
		expect(at(context.buffer, 2, 42)).toBe(9);
		expect(at(context.buffer, 3, 43)).toBe(9);
		expect(at(context.buffer, 639, 439)).toBe(11);
		expect(at(context.buffer, 0, 39)).toBe(0);
		expect(p.describe(frame as AppleFrame)).toBe("S4 320x200x8");
		expect(p.screenToAddress?.(0, 0)).toBeUndefined();
	});

	it("its palette is the monitor's in 320x200x8 only", () => {
		const { card, picture: p } = bitmapSetup(false);
		expect(p.palette).toBeUndefined();
		card.setMode(VideoCardMode.BITMAP_320X200X8);
		expect(p.palette).toBe(card.palette);
		// The IIgs colours first: the border's and the debug bar's
		expect([...card.palette.subarray(15 * 4, 16 * 4)]).toEqual([0xff, 0xff, 0xff, 0xff]);
	});

	it("a palette change goes to the monitor once, when drawn", () => {
		const { card, context, picture: p } = bitmapSetup();
		card.setColor(200, 1, 2, 3);
		expect([...card.palette.subarray(800, 804)]).toEqual([1, 2, 3, 0xff]);
		p.draw(frame as AppleFrame);
		p.draw(frame as AppleFrame);
		expect(context.paletteChanged).toHaveBeenCalledTimes(1);
	});

	it("RESET: back to the //e's modes", () => {
		const { card, picture: p } = bitmapSetup();
		card.reset();
		expect(card.mode).toBe(VideoCardMode.APPLE);
		expect([p.width, p.height]).toEqual([560, 384]);
	});

	it("a save state: its mode, VRAM and palette", () => {
		const { card } = bitmapSetup();
		card.vram[5] = 42;
		card.setColor(3, 4, 5, 6);
		const state = card.snapshot();
		card.vram[5] = 0;
		card.setColor(3, 0, 0, 0);
		card.reset();
		card.paletteDirty = false;
		card.restoreSnapshot(state);
		expect(card.mode).toBe(VideoCardMode.BITMAP_320X200X8);
		expect(card.vram[5]).toBe(42);
		expect([...card.palette.subarray(12, 15)]).toEqual([4, 5, 6]);
		expect(card.paletteDirty).toBe(true);
	});

	it("the 320x200x8 test: a white frame on the edges, the 256 colours in a grid", () => {
		const { card, picture: p } = bitmapSetup(false);
		card.setColor(15, 0, 0, 0);
		p.setDebugOverrides?.({ videoCardTest: "BITMAP320" });
		expect(card.mode).toBe(VideoCardMode.BITMAP_320X200X8);
		expect([...card.palette.subarray(60, 64)]).toEqual([0xff, 0xff, 0xff, 0xff]); // the default palette back
		for (const [x, y] of [
			[0, 0],
			[319, 0],
			[0, 199],
			[319, 199],
			[160, 0],
			[0, 100],
		])
			expect(vramAt(card, x!, y!)).toBe(15);
		expect(vramAt(card, 1, 1)).toBe(0);
		// Row 3, column 5: colour 53, 18x11 cells from (16, 12), a 1-pixel gap after each
		expect(vramAt(card, 16 + 5 * 18, 12 + 3 * 11)).toBe(53);
		expect(vramAt(card, 16 + 5 * 18 + 16, 12 + 3 * 11 + 9)).toBe(53);
		expect(vramAt(card, 16 + 5 * 18 + 17, 12 + 3 * 11)).toBe(0);
		expect(vramAt(card, 16 + 15 * 18, 12 + 15 * 11)).toBe(255);
	});

	it("a test runs when chosen, not again at every option change", () => {
		const { card, picture: p } = bitmapSetup(false);
		p.setDebugOverrides?.({ videoCardTest: "BITMAP320" });
		card.vram[0] = 1;
		p.setDebugOverrides?.({ videoCardTest: "BITMAP320", videoCardShowOutput: false });
		expect(card.vram[0]).toBe(1);
		p.setDebugOverrides?.({ videoCardTest: "" });
		p.setDebugOverrides?.({ videoCardTest: "BITMAP320" });
		expect(card.vram[0]).toBe(15);
	});
});

describe("VideoCard: the //e's text in 320x200", () => {
	const motherboard = { width: 560, height: 384, draw: vi.fn(), describe: () => "TEXT 40" } as ApplePicture;
	const BG = 2;
	const FG = 13;
	const textFrame = {
		isText: true,
		isHgr: false,
		isMixed: false,
		is80Col: false,
		isPage2: false,
		isDblRes: false,
		isAltCharset: false,
		bgIdx: BG,
		fgIdx: FG,
	} as AppleFrame;
	// The normal A ($C1): ..#.... .#.#... #...#.. #...#.. #####.. #...#.. #...#.. (a dot to the left)
	const A = [0x10, 0x28, 0x44, 0x44, 0x7c, 0x44, 0x44, 0x00];

	function setup() {
		const card = new VideoCard(4);
		card.setMode(VideoCardMode.APPLE);
		const context = {
			buffer: new Uint8Array(WIDTH * HEIGHT),
			width: WIDTH,
			height: HEIGHT,
			palette: new Uint8Array(256 * 4),
			paletteChanged: vi.fn(),
			ram: new Uint8Array(0x20000),
			runTest: vi.fn(),
		};
		return { card, context, picture: card.createPicture(motherboard, context) };
	}
	/** The 8x8 cell (col, row) as drawn: a byte a line, bit 7 the left (each dot 2x2 in the buffer, 40 + 4 lines above) */
	function cell(buffer: Uint8Array, col: number, row: number, fg = FG) {
		const lines: number[] = [];
		for (let line = 0; line < 8; line++) {
			const y = 40 + (4 + row * 8 + line) * 2;
			let bits = 0;
			for (let x = 0; x < 8; x++) if (buffer[y * WIDTH + (col * 8 + x) * 2] === fg) bits |= 0x80 >> x;
			lines.push(bits);
		}
		return lines;
	}

	it("the font: the //e's glyphs, 8x8; the inverse ones lit up to the 8th column", () => {
		expect(FONT_8X8.length).toBe(GLYPH_COUNT * 8);
		expect([...FONT_8X8.subarray(0xc1 * 8, 0xc2 * 8)]).toEqual(A);
		expect([...FONT_8X8.subarray(0x01 * 8, 0x02 * 8)]).toEqual(A.map((bits) => bits ^ 0xff));
		// The underscore joins the next one; the right edge of mouse text $5A does not go on
		expect(FONT_8X8[0xdf * 8 + 7]).toBe(0xff);
		expect(FONT_8X8[(256 + 0x1a) * 8]).toBe(0x02);
	});

	it("40x24 cells of 8x8, 4 lines of background above and below, the //e's text colours", () => {
		const { card, context, picture: p } = setup();
		context.ram[0x400] = 0xc1; // row 0, col 0
		context.ram[0x7d0 + 39] = 0x01; // row 23, col 39: inverse A
		p.draw(textFrame);
		expect([p.width, p.height]).toEqual([640, 400]);
		expect(cell(context.buffer, 0, 0)).toEqual(A);
		expect(cell(context.buffer, 39, 23)).toEqual(A.map((bits) => bits ^ 0xff));
		// $00 in the rest of the page: an inverse @
		expect(cell(context.buffer, 1, 0)).toEqual([...FONT_8X8.subarray(0, 8)]);
		const at = (x: number, y: number) => context.buffer[y * WIDTH + x];
		expect(at(0, 40)).toBe(BG);
		expect(at(639, 47)).toBe(BG);
		expect(at(0, 439)).toBe(BG);
		expect(at(0, 39)).toBe(0); // the buffer around, the monitor's border
		expect(p.palette).toBe(card.palette);
	});

	it("its size and palette follow the //e's mode: the card's with text, the motherboard's otherwise", () => {
		const { card, picture: p } = setup();
		p.setFrame?.(textFrame);
		expect([p.width, p.height]).toEqual([640, 400]);
		expect(p.palette).toBe(card.palette);
		p.setFrame?.({ ...textFrame, isText: false });
		expect([p.width, p.height]).toEqual([560, 384]);
		expect(p.palette).toBeUndefined();
		// 320x200x8 shows, text or not
		card.setMode(VideoCardMode.BITMAP_320X200X8);
		p.setFrame?.(textFrame);
		expect(p.describe(textFrame)).toBe("S4 320x200x8");
	});

	it("page 2, the alt charset", () => {
		const { context, picture: p } = setup();
		context.ram[0x400] = 0xc1;
		context.ram[0x800] = 0x5b; // mouse text with the alt charset, a flashing [ without
		p.draw({ ...textFrame, isPage2: true, isAltCharset: true });
		expect(cell(context.buffer, 0, 0)).toEqual([...FONT_8X8.subarray((256 + 0x1b) * 8, (256 + 0x1c) * 8)]);
		expect(p.describe(textFrame)).toBe("S4 TEXT320x200 P1");
		expect(p.describe({ ...textFrame, isPage2: true })).toBe("S4 TEXT320x200 P2");
		expect(p.describe({ ...textFrame, is80Col: true })).toBe("S4 TEXT640x200");
	});

	it("the alt charset's $60-$7F: inverse lowercase, not flashing", () => {
		const { context, picture: p } = setup();
		context.ram[0x400] = 0x61; // inverse a
		const lowerA = [...FONT_8X8.subarray(0xe1 * 8, 0xe2 * 8)];
		for (let i = 0; i < 16; i++) p.draw({ ...textFrame, isAltCharset: true });
		expect(cell(context.buffer, 0, 0)).toEqual(lowerA.map((bits) => bits ^ 0xff));
	});

	it("the primary charset's flashing $60-$7F: symbols, not lowercase", () => {
		const { context, picture: p } = setup();
		context.ram[0x400] = 0x61; // a flashing !
		p.draw(textFrame);
		expect(cell(context.buffer, 0, 0)).toEqual([...FONT_8X8.subarray(0xa1 * 8, 0xa2 * 8)]);
		for (let i = 0; i < 16; i++) p.draw(textFrame);
		expect(cell(context.buffer, 0, 0)).toEqual([...FONT_8X8.subarray(0x21 * 8, 0x22 * 8)]);
	});

	it("the flashing characters: normal, inverse after 16 frames, normal again after 16 more", () => {
		const { context, picture: p } = setup();
		context.ram[0x400] = 0x41; // a flashing A
		const shown = () => cell(context.buffer, 0, 0);
		for (let i = 0; i < 15; i++) p.draw(textFrame);
		expect(shown()).toEqual(A);
		p.draw(textFrame);
		expect(shown()).toEqual(A.map((bits) => bits ^ 0xff));
		for (let i = 0; i < 16; i++) p.draw(textFrame);
		expect(shown()).toEqual(A);
	});

	describe("the console's cursor", () => {
		const CHECKERBOARD = [...FONT_8X8.subarray(0xff * 8, 0x100 * 8)];
		const UNDERSCORE = [...FONT_8X8.subarray(0xdf * 8, 0xe0 * 8)];
		const LOWER_A = [...FONT_8X8.subarray(0xe1 * 8, 0xe2 * 8)];
		/** The underscore XORed over the lowercase a: OVERLAY's, insert mode's */
		const UNDERLINED = LOWER_A.map((bits, line) => bits ^ UNDERSCORE[line]!);
		/** The cursor on at row 0, col 5, over a lowercase a (the text page holding RDKEY's flashing A) */
		const cursorOn = () => {
			const s = setup();
			s.context.ram[0x405] = 0x41;
			s.card.writeRom(VIDEOCARD_CURSOR_ON_OFFSET, 0xe1);
			s.card.console.cursor = 0x405; // no bus to read BASL / CH from (the ROM's tests: videoCardRom.test.ts)
			return { ...s, shown: () => cell(s.context.buffer, 5, 0) };
		};
		const draw = (p: ApplePicture, frames: number) => {
			for (let i = 0; i < frames; i++) p.draw(textFrame);
		};

		it("the checkerboard at once (replace mode), 16 frames; then the character under it, as it was before RDKEY, 16", () => {
			const { card, picture: p, shown } = cursorOn();
			draw(p, 1);
			expect(shown()).toEqual(CHECKERBOARD);
			draw(p, 15);
			expect(shown()).toEqual(CHECKERBOARD);
			draw(p, 1);
			expect(shown()).toEqual(LOWER_A);
			draw(p, 16);
			expect(shown()).toEqual(CHECKERBOARD);
			card.writeRom(VIDEOCARD_CURSOR_OFF_OFFSET, 0);
			draw(p, 16);
			expect(shown()).toEqual(A.map((bits) => bits ^ 0xff)); // the text page's flashing A
		});

		it("moved (a key typed): shown at once, its blink from there", () => {
			const { card, context, picture: p } = cursorOn();
			draw(p, 20);
			expect(cell(context.buffer, 5, 0)).toEqual(LOWER_A);
			card.console.cursor = 0x406;
			draw(p, 1);
			expect(cell(context.buffer, 6, 0)).toEqual(CHECKERBOARD);
		});

		it("OVERLAY: its glyph XORed over the character; STEADY: not blinking; HIDDEN: the character only", () => {
			const { card, picture: p, shown } = cursorOn();
			card.setCursor(0xdf, VideoCardCursor.OVERLAY, 4);
			draw(p, 4);
			expect(shown()).toEqual(UNDERLINED);
			draw(p, 1);
			expect(shown()).toEqual(LOWER_A);
			card.setCursor(0xdf, VideoCardCursor.OVERLAY | VideoCardCursor.STEADY, 0);
			draw(p, 40);
			expect(shown()).toEqual(UNDERLINED);
			expect(card.console.cursorFrames).toBe(4);
			card.setCursor(0xdf, VideoCardCursor.HIDDEN, 0);
			draw(p, 40);
			expect(shown()).toEqual(LOWER_A);
		});

		it("not in 80 columns", () => {
			const { context, picture: p } = cursorOn();
			p.draw({ ...textFrame, is80Col: true });
			// 80 columns: col 11 is $405 (main, the odd columns), 4 dots wide; not the cursor
			expect(context.buffer.some((v) => v !== 0)).toBe(true);
			expect(cell(context.buffer, 5, 0)).not.toEqual(CHECKERBOARD);
		});

		it("insert mode (INSERT, the firmware's Open-Apple-E): the underscore over the character, blinking as set", () => {
			const { card, picture: p, shown } = cursorOn();
			card.writeRom(VIDEOCARD_INSERT_OFFSET, 0x80);
			expect(card.readRom(VIDEOCARD_INSERT_OFFSET)).toBe(0x80);
			draw(p, 1);
			expect(shown()).toEqual(UNDERLINED);
			draw(p, 16);
			expect(shown()).toEqual(LOWER_A);
			card.setCursor(0xff, VideoCardCursor.HIDDEN, 0);
			draw(p, 16);
			expect(shown()).toEqual(LOWER_A);
			card.setCursor(0xff, 0, 0);
			card.writeRom(VIDEOCARD_INSERT_OFFSET, 0);
			expect(card.readRom(VIDEOCARD_INSERT_OFFSET)).toBe(0);
			card.console.cursor = -1; // off, then on: shown at once
			draw(p, 1);
			card.console.cursor = 0x405;
			draw(p, 1);
			expect(shown()).toEqual(CHECKERBOARD);
			card.writeRom(VIDEOCARD_INSERT_OFFSET, 0x80);
			card.reset();
			expect(card.console.insert).toBe(false);
		});
	});

	it("the memory behind a point: the text page's", () => {
		const { picture: p } = setup();
		p.draw({ ...textFrame, isPage2: true });
		// (x 16, y 8): col 1; y / 2 - 4 = 0: row 0
		expect(p.screenToAddress?.(16, 8)).toEqual({ address: 0x801, length: 1, label: "TEXT2 row 0 · col 1" });
		expect(p.screenToAddress?.(639, 8 + 23 * 16 + 15)?.address).toBe(0xbd0 + 39);
		expect(p.screenToAddress?.(0, 7)).toBeUndefined();
		expect(p.screenToAddress?.(0, 8 + 24 * 16)).toBeUndefined();
	});

	it("80 columns: 640x200, a dot a pixel wide, aux then main, page 1 only", () => {
		const { context, picture: p } = setup();
		context.ram[0x10400] = 0xc1; // col 0: aux
		context.ram[0x400] = 0x01; // col 1: main, an inverse A
		context.ram[0x10400 + 39] = 0xc1; // col 78
		context.ram[0x800] = 0xc1; // page 2: not shown
		p.draw({ ...textFrame, is80Col: true, isPage2: true });
		/** The 80-column cell (col, row): a buffer pixel a dot, two lines */
		const cell80 = (col: number, row: number) =>
			[0, 1, 2, 3, 4, 5, 6, 7].map((line) => {
				const y = 40 + (4 + row * 8 + line) * 2;
				let bits = 0;
				for (let x = 0; x < 8; x++) if (context.buffer[y * WIDTH + col * 8 + x] === FG) bits |= 0x80 >> x;
				expect(context.buffer[(y + 1) * WIDTH + col * 8]).toBe(context.buffer[y * WIDTH + col * 8]);
				return bits;
			});
		expect(cell80(0, 0)).toEqual(A);
		expect(cell80(1, 0)).toEqual(A.map((bits) => bits ^ 0xff));
		expect(cell80(78, 0)).toEqual(A);
		// The memory behind a point: an 8-pixel cell
		expect(p.screenToAddress?.(0, 8)).toEqual({ address: 0x10400, length: 1, label: "TEXT80 row 0 · col 0 (aux)" });
		expect(p.screenToAddress?.(8, 8)?.address).toBe(0x400);
		expect(p.screenToAddress?.(639, 8)?.address).toBe(0x400 + 39);
	});

	it("DISPLAY scrolls the text: its 192 lines from the row (wrapping at 192), from the column (at 320)", () => {
		const { card, context, picture: p } = setup();
		context.ram[0x400] = 0xc1; // row 0, col 0
		context.ram[0x480 + 2] = 0xc1; // row 1, col 2
		card.setDisplay(8 + 192 * 2, 16); // a text row down (192 lines wrap: 392 is 8), 2 cells right
		card.tick(card.nextEvent());
		p.draw(textFrame);
		// Row 1, col 2 at the top left; row 0, col 0 wrapped to the bottom right
		expect(cell(context.buffer, 0, 0)).toEqual(A);
		expect(cell(context.buffer, 38, 23)).toEqual(A);
		// The 4 lines above and below the text stay the background
		expect(context.buffer[40 * WIDTH]).toBe(BG);
		expect(context.buffer[439 * WIDTH + 639]).toBe(BG);
		// The memory behind a point: the cell scrolled there
		expect(p.screenToAddress?.(0, 8)?.address).toBe(0x480 + 2);
		expect(p.screenToAddress?.(38 * 16, 8 + 23 * 16)?.address).toBe(0x400);
		expect(p.screenToAddress?.(0, 7)).toBeUndefined();

		// 80 columns: a column two dots, so 16 is 4 cells of 8
		context.ram.fill(0xa0, 0x400, 0x800);
		context.ram[0x480 + 2] = 0xc1; // row 1, col 5 (main: odd)
		p.draw({ ...textFrame, is80Col: true });
		const line = 40 + 4 * 2; // the text's first line, scrolled: row 1's first
		let bits = 0;
		for (let x = 0; x < 8; x++) if (context.buffer[line * WIDTH + 8 + x] === FG) bits |= 0x80 >> x;
		expect(bits).toBe(A[0]); // col 5 - 4 = the 2nd cell
	});

	it("its tests: the //e's modes, the default palette, the //e's TEXT40 / TEXT80 test", () => {
		const { card, context, picture: p } = setup();
		card.setMode(VideoCardMode.BITMAP_320X200X8);
		card.setColor(15, 0, 0, 0);
		p.setDebugOverrides?.({ videoCardTest: "TEXT320" });
		expect(card.mode).toBe(VideoCardMode.APPLE);
		expect([...card.palette.subarray(60, 64)]).toEqual([0xff, 0xff, 0xff, 0xff]);
		expect(context.runTest).toHaveBeenCalledWith("TEXT40");
		p.setDebugOverrides?.({ videoCardTest: "TEXT640" });
		expect(context.runTest).toHaveBeenLastCalledWith("TEXT80");
	});
});

/**
 * What the //e's video tester uses of the bus: with 80STORE, PAGE2 banks aux in at $400-$7FF; 80COL goes to the
 * registers the monitor reads
 */
function testBus(ram: Uint8Array, registers: DataView) {
	const bus = {
		store80: false,
		page2: false,
		col80: false,
		text: false,
		write(address: number, value: number) {
			const aux = bus.store80 && bus.page2 && address >= 0x400 && address < 0x800;
			ram[RAM_OFFSET + (aux ? 0x10000 : 0) + address] = value;
		},
		syncState() {
			registers.setUint8(
				MACHINE_STATE_OFFSET2,
				(bus.col80 ? APPLE_80COL_MASK : 0) | (bus.text ? APPLE_TEXT_MASK : 0),
			);
		},
	};
	return bus as unknown as AppleBus;
}

describe("AppleVideo with a VideoCard in 320x200x8", () => {
	function setupCard() {
		const postMessage = vi.fn();
		const registers = new DataView(new ArrayBuffer(MEMORY_OFFSET));
		registers.setUint8(REG_BORDERCOLOR_OFFSET, BORDER);
		const screen = new Uint8Array(WIDTH * HEIGHT);
		const card = new VideoCard(3);
		const ram = new Uint8Array(RAM_OFFSET + 0x20000);
		const video = new AppleVideo(
			{ postMessage } as unknown as Worker,
			screen,
			WIDTH,
			HEIGHT,
			registers,
			ram,
			undefined,
			{ videoCards: [card] } as unknown as IBus,
		);
		video.setMonitor(3);
		const lastPalette = () =>
			postMessage.mock.calls.filter(([m]) => m.type === "setPalette").at(-1)?.[0].colors as Uint8Array;
		return { video, screen, card, ram, registers, lastPalette };
	}

	it("the test shows at once, with the card's palette; the monitor's back with the //e's modes", () => {
		const { video, screen, card, lastPalette } = setupCard();
		const own = lastPalette();
		video.setDebugOverrides({ ...NO_OVERRIDES, videoCardTest: "BITMAP320" });
		expect(pixel(screen, 0, 40)).toBe(15);
		expect(pixel(screen, 0, 39)).toBe(BORDER);
		expect(lastPalette()).toBe(card.palette);

		card.reset();
		video.tick();
		expect(lastPalette()).toBe(own);
	});

	it("the text test: the //e's TEXT40 page in the 8x8 font", () => {
		vi.useFakeTimers();
		const { video, screen, ram, registers } = setupCard();
		// What the //e's video tester uses of the bus
		video.setupTests(testBus(ram, registers));
		video.setDebugOverrides({ ...NO_OVERRIDES, textFgColor: 15, textBgColor: 0, videoCardTest: "TEXT320" });
		video.tick();
		// Row 0, col 0: the frame's corner, a normal + (..#.... on its 3rd line); the picture 40 lines down, 4 more
		const line = (row: number, col: number, l: number) => {
			let bits = 0;
			for (let x = 0; x < 8; x++)
				if (pixel(screen, (col * 8 + x) * 2, 40 + (4 + row * 8 + l) * 2) === 15) bits |= 0x80 >> x;
			return bits;
		};
		expect([0, 1, 2, 3, 4, 5, 6, 7].map((l) => line(0, 0, l))).toEqual([...FONT_8X8.subarray(0xab * 8, 0xac * 8)]);
		// "INVERSE TEXT", row 12 from col 14: an inverse I
		expect(line(12, 14, 0)).toBe(FONT_8X8[0x09 * 8]);
		vi.useRealTimers();
	});

	it("the 80-column text test: the //e's TEXT80 page in the 8x8 font, 640x200", () => {
		vi.useFakeTimers();
		const { video, screen, ram, registers } = setupCard();
		video.setupTests(testBus(ram, registers));
		video.setDebugOverrides({ ...NO_OVERRIDES, textFgColor: 15, textBgColor: 0, videoCardTest: "TEXT640" });
		video.tick();
		// An 80-column cell: a buffer pixel a dot
		const line = (row: number, col: number, l: number) => {
			let bits = 0;
			for (let x = 0; x < 8; x++)
				if (pixel(screen, col * 8 + x, 40 + (4 + row * 8 + l) * 2) === 15) bits |= 0x80 >> x;
			return bits;
		};
		// The frame's corners: col 0 in aux, col 79 in main
		const plus = [...FONT_8X8.subarray(0xab * 8, 0xac * 8)];
		expect([0, 1, 2, 3, 4, 5, 6, 7].map((l) => line(0, 0, l))).toEqual(plus);
		expect([0, 1, 2, 3, 4, 5, 6, 7].map((l) => line(23, 79, l))).toEqual(plus);
		vi.useRealTimers();
	});

	it("the monitor plugged back into the motherboard: its own palette", () => {
		const { video, card, lastPalette } = setupCard();
		card.setMode(VideoCardMode.BITMAP_320X200X8);
		video.tick();
		expect(lastPalette()).toBe(card.palette);
		video.setMonitor(0);
		video.tick();
		expect(lastPalette()).not.toBe(card.palette);
	});
});

describe("VideoCard: its registers", () => {
	const write = (card: VideoCard, ...pairs: [number, number][]) => {
		for (const [reg, value] of pairs) card.writeIo(reg, value);
	};
	const setAddress = (card: VideoCard, address: number) =>
		write(
			card,
			[VideoCardReg.ADDR_LO, address & 0xff],
			[VideoCardReg.ADDR_MID, (address >> 8) & 0xff],
			[VideoCardReg.ADDR_HI, address >> 16],
		);

	it("MODE: the mode, read back; an unknown one ignored", () => {
		const card = new VideoCard(4);
		write(card, [VideoCardReg.MODE, VideoCardMode.BITMAP_320X200X8]);
		expect(card.mode).toBe(VideoCardMode.BITMAP_320X200X8);
		write(card, [VideoCardReg.MODE, 0x42]);
		expect(card.readIo(VideoCardReg.MODE)).toBe(VideoCardMode.BITMAP_320X200X8);
		write(card, [VideoCardReg.MODE, VideoCardMode.APPLE]);
		expect(card.mode).toBe(VideoCardMode.APPLE);
	});

	it("a //e mode switch (TEXT, GR, HIRES): back to the //e's modes", () => {
		const card = new VideoCard(4);
		write(card, [VideoCardReg.MODE, VideoCardMode.BITMAP_320X200X8]);
		card.videoSwitch();
		expect(card.mode).toBe(VideoCardMode.APPLE);
	});

	it("256K of VRAM; the address, 18 bits, read back", () => {
		const card = new VideoCard(4);
		expect(card.vram.length).toBe(0x40000);
		expect(VRAM_ROWS).toBe(819);
		setAddress(card, 0x3abcd);
		expect(card.address).toBe(0x3abcd);
		expect([1, 2, 3].map((reg) => card.readIo(reg))).toEqual([0xcd, 0xab, 0x03]);
		write(card, [VideoCardReg.ADDR_HI, 0xfd]);
		expect(card.address).toBe(0x1abcd);
		write(card, [VideoCardReg.ADDR_HI, 0x00], [VideoCardReg.ADDR_LO, 0x11]);
		expect(card.address).toBe(0x0ab11);
	});

	it("DATA: writes then moves by 1 at power on", () => {
		const card = new VideoCard(4);
		setAddress(card, BITMAP_WIDTH);
		for (const value of [1, 2, 3]) write(card, [VideoCardReg.DATA, value]);
		expect([...card.vram.subarray(BITMAP_WIDTH, BITMAP_WIDTH + 3)]).toEqual([1, 2, 3]);
		expect(card.address).toBe(BITMAP_WIDTH + 3);
	});

	it("DATA: reads then moves by the step", () => {
		const card = new VideoCard(4);
		card.vram.set([10, 0, 20, 0, 30], 100);
		setAddress(card, 100);
		write(card, [VideoCardReg.STEP_LO, 2]);
		expect([0, 1, 2].map(() => card.readIo(VideoCardReg.DATA))).toEqual([10, 20, 30]);
		expect(card.address).toBe(106);
	});

	it("STEP: signed 16 bits, a column with BITMAP_WIDTH, up with -BITMAP_WIDTH", () => {
		const card = new VideoCard(4);
		write(card, [VideoCardReg.STEP_LO, BITMAP_WIDTH & 0xff], [VideoCardReg.STEP_HI, BITMAP_WIDTH >> 8]);
		expect(card.step).toBe(BITMAP_WIDTH);
		setAddress(card, 5);
		for (let y = 0; y < 3; y++) write(card, [VideoCardReg.DATA, 9]);
		expect([0, 1, 2].map((y) => card.vram[y * BITMAP_WIDTH + 5])).toEqual([9, 9, 9]);

		const up = -BITMAP_WIDTH & 0xffff;
		write(card, [VideoCardReg.STEP_LO, up & 0xff], [VideoCardReg.STEP_HI, up >> 8]);
		expect(card.step).toBe(-BITMAP_WIDTH);
		expect([card.readIo(VideoCardReg.STEP_LO), card.readIo(VideoCardReg.STEP_HI)]).toEqual([up & 0xff, up >> 8]);
		write(card, [VideoCardReg.DATA, 1]);
		expect(card.address).toBe(2 * BITMAP_WIDTH + 5);
	});

	it("the address wraps around the 256K", () => {
		const card = new VideoCard(4);
		setAddress(card, VRAM_SIZE - 1);
		write(card, [VideoCardReg.DATA, 7], [VideoCardReg.DATA, 8]);
		expect([card.vram[VRAM_SIZE - 1], card.vram[0]]).toEqual([7, 8]);
		write(card, [VideoCardReg.STEP_LO, 0xff], [VideoCardReg.STEP_HI, 0xff]); // -1
		write(card, [VideoCardReg.DATA, 9], [VideoCardReg.DATA, 6]);
		expect([card.vram[1], card.vram[0], card.address]).toEqual([9, 6, VRAM_SIZE - 1]);
	});

	it("the palette: red, green, blue in turn, then the next entry; read back the same way", () => {
		const card = new VideoCard(4);
		card.paletteDirty = false;
		write(card, [VideoCardReg.PAL_INDEX, 255]);
		for (const value of [1, 2, 3, 4, 5, 6]) write(card, [VideoCardReg.PAL_DATA, value]);
		expect([...card.palette.subarray(255 * 4, 256 * 4)]).toEqual([1, 2, 3, 0xff]);
		expect([...card.palette.subarray(0, 4)]).toEqual([4, 5, 6, 0xff]);
		expect(card.paletteDirty).toBe(true);
		expect(card.readIo(VideoCardReg.PAL_INDEX)).toBe(1);

		write(card, [VideoCardReg.PAL_INDEX, 255], [VideoCardReg.PAL_DATA, 0x10]);
		write(card, [VideoCardReg.PAL_INDEX, 255]); // back to its red
		expect([0, 1, 2, 3].map(() => card.readIo(VideoCardReg.PAL_DATA))).toEqual([0x10, 2, 3, 4]);
	});

	it("RESET: the registers back to their power-on values, the VRAM kept", () => {
		const card = new VideoCard(4);
		setAddress(card, 0x10000);
		write(card, [VideoCardReg.STEP_LO, 4], [VideoCardReg.DATA, 3], [VideoCardReg.PAL_INDEX, 9]);
		card.reset();
		expect([card.address, card.step, card.readIo(VideoCardReg.PAL_INDEX)]).toEqual([0, 1, 0]);
		expect(card.vram[0x10000]).toBe(3);
	});

	it("a save state: the registers; one from before them (64000 bytes of VRAM), their power-on values", () => {
		const card = new VideoCard(4);
		setAddress(card, 0x12345);
		write(card, [VideoCardReg.STEP_LO, 0xff], [VideoCardReg.STEP_HI, 0xff], [VideoCardReg.PAL_INDEX, 7]);
		write(card, [VideoCardReg.PAL_DATA, 1]);
		const state = card.snapshot();
		card.reset();
		card.restoreSnapshot(state);
		expect([card.address, card.step]).toEqual([0x12345, -1]);
		write(card, [VideoCardReg.PAL_DATA, 2]);
		expect(card.palette[7 * 4 + 1]).toBe(2);

		const { regs: _, ...old } = state;
		card.vram[0x10000] = 5;
		card.restoreSnapshot({ ...old, vram: old.vram.subarray(0, 64000) });
		expect([card.address, card.step, card.vram[0x10000]]).toEqual([0, 1, 0]);
	});
});

describe("VideoCard: its command lists", () => {
	const LIST = 0x6000;
	const w16 = (value: number) => [value & 0xff, value >> 8];
	const rect = (x: number, y: number, w: number, h: number) => [...w16(x), ...w16(y), ...w16(w), ...w16(h)];

	/** A card in slot 4, its bus the //e's memory with `list` at LIST */
	function setup(list: number[]) {
		const ram = new Uint8Array(0x10000);
		ram.set(list, LIST);
		const bus = { read: vi.fn((address: number) => ram[address]!), tick: vi.fn(), updateIrq: vi.fn() };
		const card = new VideoCard(4, bus);
		const go = (at = LIST) => {
			card.writeIo(VideoCardReg.CMD_LO, at & 0xff);
			card.writeIo(VideoCardReg.CMD_HI, at >> 8);
			card.writeIo(VideoCardReg.GO, 0);
		};
		return { card, bus, ram, go };
	}
	const vramAt = (card: VideoCard, x: number, y: number) => card.vram[y * BITMAP_WIDTH + x];
	const row = (card: VideoCard, x: number, y: number, length: number) => [
		...card.vram.subarray(y * BITMAP_WIDTH + x, y * BITMAP_WIDTH + x + length),
	];

	it("CMD: the list's address, read back; GO read: the status", () => {
		const { card, go } = setup([VideoCardCmd.END]);
		go(0x1234);
		expect([card.readIo(VideoCardReg.CMD_LO), card.readIo(VideoCardReg.CMD_HI)]).toEqual([0x34, 0x12]);
		expect(card.readIo(VideoCardReg.GO)).toBe(0);
	});

	it("FILL: a rect in a colour, the rest untouched", () => {
		const { card, go } = setup([VideoCardCmd.FILL, ...rect(10, 20, 3, 2), 42, VideoCardCmd.END]);
		go();
		expect(row(card, 9, 20, 5)).toEqual([0, 42, 42, 42, 0]);
		expect(row(card, 9, 21, 5)).toEqual([0, 42, 42, 42, 0]);
		expect([vramAt(card, 10, 19), vramAt(card, 10, 22)]).toEqual([0, 0]);
	});

	it("the list runs to END: commands one after the other, a cycle taken from the 6502 per byte read", () => {
		const list = [
			VideoCardCmd.FILL,
			...rect(0, 0, 4, 1),
			1,
			VideoCardCmd.FILL,
			...rect(2, 0, 4, 1),
			2,
			VideoCardCmd.END,
		];
		const { card, bus, go } = setup(list);
		go();
		expect(row(card, 0, 0, 7)).toEqual([1, 1, 2, 2, 2, 2, 0]);
		expect(bus.tick).toHaveBeenCalledWith(list.length);
		expect(bus.read).toHaveBeenCalledTimes(list.length);
	});

	it("the same list again: the pointer stays", () => {
		const { card, ram, go } = setup([VideoCardCmd.FILL, ...rect(0, 0, 1, 1), 5, VideoCardCmd.END]);
		go();
		ram[LIST + 9] = 6;
		card.writeIo(VideoCardReg.GO, 0);
		expect(vramAt(card, 0, 0)).toBe(6);
	});

	it("a rect clipped to the 320-wide VRAM, off screen rows included; one outside does nothing", () => {
		// oxfmt-ignore
		const { card, go } = setup([
			VideoCardCmd.FILL, ...rect(318, 0, 10, 1), 7,
			VideoCardCmd.FILL, ...rect(0, VRAM_ROWS - 1, 2, 5), 8,
			VideoCardCmd.FILL, ...rect(320, 0, 4, 4), 9,
			VideoCardCmd.END,
		]);
		go();
		expect(row(card, 317, 0, 3)).toEqual([0, 7, 7]);
		expect(vramAt(card, 0, 1)).toBe(0); // not wrapped onto the next row
		expect(row(card, 0, VRAM_ROWS - 1, 3)).toEqual([8, 8, 0]);
		expect([...card.vram.subarray(VRAM_ROWS * BITMAP_WIDTH)].every((b) => b === 0)).toBe(true);
		expect(card.readIo(VideoCardReg.GO)).toBe(0);
	});

	it("TILE: a VRAM tile repeated, anchored to the VRAM's 0, 0", () => {
		const { card, go } = setup([
			VideoCardCmd.TILE,
			...rect(5, 3, 6, 3),
			...w16(0),
			...w16(300),
			2,
			2,
			VideoCardCmd.END,
		]);
		// The tile, off screen at (0, 300): 1 2 / 3 4
		card.vram.set([1, 2], 300 * BITMAP_WIDTH);
		card.vram.set([3, 4], 301 * BITMAP_WIDTH);
		go();
		expect(row(card, 5, 3, 6)).toEqual([4, 3, 4, 3, 4, 3]); // odd row, odd column first
		expect(row(card, 5, 4, 6)).toEqual([2, 1, 2, 1, 2, 1]);
		expect(row(card, 5, 5, 6)).toEqual([4, 3, 4, 3, 4, 3]);
	});

	it("TILE: a solid colour is a 1x1 tile; a tile over its own rect is read first", () => {
		const { card, go } = setup([
			VideoCardCmd.TILE,
			...rect(0, 0, 4, 2),
			...w16(1),
			...w16(0),
			2,
			1,
			VideoCardCmd.END,
		]);
		card.vram.set([0, 5, 6]);
		go();
		// The tile (5, 6) at column 1: anchored, column 0 is col % 2 = 0, the tile's first pixel
		expect(row(card, 0, 0, 4)).toEqual([5, 6, 5, 6]);
		expect(row(card, 0, 1, 4)).toEqual([5, 6, 5, 6]);
	});

	it("PAT8: an 8x8 1bpp pattern, bit 7 on the left, foreground and background, anchored", () => {
		const pattern = [0x80, 0x40, 0x20, 0x10, 0x08, 0x04, 0x02, 0x01]; // a diagonal
		const { card, go } = setup([VideoCardCmd.PAT8, ...rect(4, 0, 12, 9), ...pattern, 15, 1, VideoCardCmd.END]);
		go();
		expect(row(card, 4, 0, 12)).toEqual([1, 1, 1, 1, 15, 1, 1, 1, 1, 1, 1, 1]); // x = 8
		expect(vramAt(card, 7, 7)).toBe(15);
		expect(vramAt(card, 15, 7)).toBe(15);
		expect(vramAt(card, 8, 8)).toBe(15); // row 8 is row 0 again
		expect(vramAt(card, 3, 0)).toBe(0);
	});

	it("a bad command stops the list: STATUS_ERROR and why, CMD at it, until a list runs fine", () => {
		// oxfmt-ignore
		const { card, ram, go } = setup([
			VideoCardCmd.FILL, ...rect(0, 0, 1, 1), 3,
			0x7f,
			VideoCardCmd.FILL, ...rect(1, 0, 1, 1), 3,
			VideoCardCmd.END,
		]);
		go();
		expect(row(card, 0, 0, 2)).toEqual([3, 0]);
		expect(card.readIo(VideoCardReg.GO)).toBe(STATUS_ERROR | VideoCardError.OPCODE);
		expect([card.readIo(VideoCardReg.CMD_LO), card.readIo(VideoCardReg.CMD_HI)]).toEqual(w16(LIST + 10));

		ram.set([VideoCardCmd.TILE, ...rect(0, 0, 1, 1), ...w16(0), ...w16(0), 0, 1, VideoCardCmd.END], LIST);
		go();
		expect(card.status).toBe(STATUS_ERROR | VideoCardError.TILE.EMPTY); // a 0-wide tile
		expect(card.cmdPtr).toBe(LIST);
		ram[LIST + 13] = 1; // a 1x1 tile at (0, 409)
		ram.set(w16(VRAM_ROWS), LIST + 11);
		go();
		expect(card.status).toBe(STATUS_ERROR | VideoCardError.TILE.OFF_SURFACE);
		ram[LIST] = VideoCardCmd.END;
		go();
		expect(card.status).toBe(0);
		ram.fill(VideoCardCmd.FILL); // FILLs, no END
		go();
		expect([card.status, card.cmdPtr]).toEqual([STATUS_ERROR | VideoCardError.NO_END, LIST]);
	});

	it("without a bus: GO does nothing", () => {
		const card = new VideoCard(4);
		card.writeIo(VideoCardReg.GO, 0);
		expect(card.status).toBe(0);
	});

	const copy = (dst: number[], sx: number, sy: number, rop: number, key = 0) => [
		VideoCardCmd.COPY,
		...dst,
		...w16(sx),
		...w16(sy),
		rop,
		key,
	];

	it("COPY: a rect from another, off screen to screen", () => {
		const { card, go } = setup([...copy(rect(100, 10, 3, 2), 0, 300, VideoCardRop.COPY), VideoCardCmd.END]);
		card.vram.set([1, 2, 3, 4], 300 * BITMAP_WIDTH);
		card.vram.set([5, 6, 7, 8], 301 * BITMAP_WIDTH);
		go();
		expect(row(card, 99, 10, 5)).toEqual([0, 1, 2, 3, 0]);
		expect(row(card, 99, 11, 5)).toEqual([0, 5, 6, 7, 0]);
		expect(card.status).toBe(0);
	});

	it("COPY: overlapping, the source read first: a scroll up, a scroll down", () => {
		const { card, ram, go } = setup([...copy(rect(0, 0, 2, 3), 0, 1, VideoCardRop.COPY), VideoCardCmd.END]);
		for (let y = 0; y < 4; y++) card.vram.fill(y + 1, y * BITMAP_WIDTH, y * BITMAP_WIDTH + 2);
		go();
		expect([0, 1, 2, 3].map((y) => vramAt(card, 1, y))).toEqual([2, 3, 4, 4]);

		ram.set(copy(rect(0, 1, 2, 3), 0, 0, VideoCardRop.COPY), LIST);
		go();
		expect([0, 1, 2, 3].map((y) => vramAt(card, 1, y))).toEqual([2, 2, 3, 4]);
	});

	it("COPY: the transparent colour left out (a sprite over a background)", () => {
		const { card, go } = setup([
			...copy(rect(10, 0, 4, 1), 0, 300, VideoCardRop.COPY | VideoCardRop.TRANSPARENT, 9),
			VideoCardCmd.END,
		]);
		card.vram.fill(5, 10, 14);
		card.vram.set([9, 1, 9, 2], 300 * BITMAP_WIDTH);
		go();
		expect(row(card, 10, 0, 4)).toEqual([5, 1, 5, 2]);
	});

	it("COPY: XOR (twice is nothing: a cursor), OR, AND", () => {
		const { card, ram, go } = setup([...copy(rect(0, 0, 2, 1), 0, 300, VideoCardRop.XOR), VideoCardCmd.END]);
		card.vram.set([0b1100, 0b1010]);
		card.vram.set([0b0110, 0b0110], 300 * BITMAP_WIDTH);
		go();
		expect(row(card, 0, 0, 2)).toEqual([0b1010, 0b1100]);
		go();
		expect(row(card, 0, 0, 2)).toEqual([0b1100, 0b1010]);
		ram[LIST + 13] = VideoCardRop.OR;
		go();
		expect(row(card, 0, 0, 2)).toEqual([0b1110, 0b1110]);
		ram[LIST + 13] = VideoCardRop.AND;
		card.vram.set([0b1100, 0b1010]);
		go();
		expect(row(card, 0, 0, 2)).toEqual([0b0100, 0b0010]);
	});

	it("COPY: clipped by its source too; an unknown op is an error", () => {
		const { card, ram, go } = setup([...copy(rect(0, 0, 10, 1), 317, 0, VideoCardRop.COPY), VideoCardCmd.END]);
		card.vram.set([7, 8, 9], 317);
		card.vram[3] = 4;
		go();
		expect(row(card, 0, 0, 4)).toEqual([7, 8, 9, 4]);
		ram[LIST + 13] = 0x04;
		go();
		expect(card.status).toBe(STATUS_ERROR | VideoCardError.COPY.OP);
	});

	const DATA = 0x7000;
	const expand = (dst: number[], pitch: number, fg: number, bg: number, flags = 0) => [
		VideoCardCmd.EXPAND,
		...dst,
		...w16(DATA),
		...w16(pitch),
		fg,
		bg,
		flags,
	];

	it("EXPAND: 1bpp from the //e's memory, bit 7 on the left, fg and bg; a cycle per byte read, list and data", () => {
		const list = [...expand(rect(4, 2, 10, 2), 2, 15, 1), VideoCardCmd.END];
		const { card, bus, ram, go } = setup(list);
		ram.set([0b10100000, 0b01000000, 0xff, 0x00], DATA);
		go();
		expect(row(card, 3, 2, 12)).toEqual([0, 15, 1, 15, 1, 1, 1, 1, 1, 1, 15, 0]);
		expect(row(card, 3, 3, 12)).toEqual([0, 15, 15, 15, 15, 15, 15, 15, 15, 1, 1, 0]);
		expect(bus.tick).toHaveBeenCalledWith(list.length + 4);
	});

	it("EXPAND: TRANSPARENT leaves the bg pixels out (text over a picture); other flags are an error", () => {
		const { card, ram, go } = setup([
			...expand(rect(0, 0, 8, 1), 1, 15, 1, VideoCardRop.TRANSPARENT),
			VideoCardCmd.END,
		]);
		card.vram.fill(5, 0, 8);
		ram[DATA] = 0b11000011;
		go();
		expect(row(card, 0, 0, 8)).toEqual([15, 15, 5, 5, 5, 5, 15, 15]);
		ram[LIST + 15] = 0x01;
		go();
		expect(card.status).toBe(STATUS_ERROR | VideoCardError.EXPAND.FLAGS);
	});

	it("EXPAND: clipped, only the bytes it draws read", () => {
		const list = [...expand(rect(312, VRAM_ROWS - 1, 24, 3), 3, 15, 1), VideoCardCmd.END];
		const { card, bus, ram, go } = setup(list);
		ram.set([0xff, 0xff, 0xff], DATA);
		go();
		expect(row(card, 312, VRAM_ROWS - 1, 8)).toEqual(Array(8).fill(15));
		expect(bus.tick).toHaveBeenCalledWith(list.length + 1);
	});

	it("UPLOAD: bytes from the //e's memory, a row every pitch bytes", () => {
		const list = [VideoCardCmd.UPLOAD, ...rect(10, 300, 3, 2), ...w16(DATA), ...w16(4), VideoCardCmd.END];
		const { card, bus, ram, go } = setup(list);
		ram.set([1, 2, 3, 99, 4, 5, 6, 99], DATA);
		go();
		expect(row(card, 9, 300, 5)).toEqual([0, 1, 2, 3, 0]);
		expect(row(card, 9, 301, 5)).toEqual([0, 4, 5, 6, 0]);
		expect(bus.tick).toHaveBeenCalledWith(list.length + 6);
	});

	it("UPLOAD: the //e's addresses wrap at $FFFF", () => {
		const { card, ram, go } = setup([
			VideoCardCmd.UPLOAD,
			...rect(0, 0, 2, 1),
			...w16(0xffff),
			...w16(2),
			VideoCardCmd.END,
		]);
		ram[0xffff] = 7;
		ram[0] = 8;
		go();
		expect(row(card, 0, 0, 2)).toEqual([7, 8]);
	});

	const STR = 0x7100;
	/** TEXT at x, y: the string at STR, its length, font, advance, fg, bg, flags */
	const text = (x: number, y: number, length: number, font = FONT_ROM, advance = 8, fg = 15, bg = 1, flags = 0) => [
		VideoCardCmd.TEXT,
		...w16(x),
		...w16(y),
		...w16(STR),
		length,
		font,
		advance,
		fg,
		bg,
		flags,
	];
	/** A glyph's 8 rows, from a font's bytes */
	const glyphOf = (font: Uint8Array, glyph: number) => [...font.subarray(glyph * 8, glyph * 8 + 8)];
	/** The rows drawn at x, y, `w` dots: a byte a row, bit 7 the left, set where fg (15) */
	const drawn = (card: VideoCard, x: number, y: number, w = 8) =>
		Array.from({ length: 8 }, (_, line) =>
			row(card, x, y + line, w).reduce((bits, pixel, col) => (pixel === 15 ? bits | (0x80 >> col) : bits), 0),
		);

	it("TEXT: a string in the ROM's font, ASCII its normal glyphs (bit 7 ignored); a cycle per character read", () => {
		const list = [...text(4, 2, 3), VideoCardCmd.END];
		const { card, bus, ram, go } = setup(list);
		ram.set([0x41, 0xc1, 0x61], STR); // A, A, a
		go();
		expect(card.status).toBe(0);
		expect(drawn(card, 4, 2)).toEqual(glyphOf(FONT_FROM_ROM, 0xc1));
		expect(drawn(card, 12, 2)).toEqual(glyphOf(FONT_FROM_ROM, 0xc1));
		expect(drawn(card, 20, 2)).toEqual(glyphOf(FONT_FROM_ROM, 0xe1));
		expect(vramAt(card, 4, 2)).toBe(1); // the bg
		expect([vramAt(card, 3, 2), vramAt(card, 28, 2), vramAt(card, 4, 10)]).toEqual([0, 0, 0]);
		expect(bus.tick).toHaveBeenCalledWith(list.length + 3);
	});

	it("TEXT: the advance, a cell's width: the glyph's 8th dot left out below 8, bg past it above", () => {
		const { card, ram, go } = setup([
			...text(0, 0, 2, FONT_ROM, 6),
			...text(0, 10, 1, FONT_ROM, 10),
			VideoCardCmd.END,
		]);
		ram.set([0xdf, 0xdf], STR); // _ _: a line 7 dots wide, the 8th repeated
		go();
		expect(row(card, 0, 7, 13)).toEqual([...Array(12).fill(15), 0]);
		expect(row(card, 0, 17, 11)).toEqual([...Array(8).fill(15), 1, 1, 0]);
	});

	it("TEXT: length 0, up to a 0 byte", () => {
		const list = [...text(0, 0, 0), VideoCardCmd.END];
		const { card, bus, ram, go } = setup(list);
		ram.set([0x48, 0x49, 0, 0x4a], STR); // H I
		go();
		expect(drawn(card, 8, 0)).toEqual(glyphOf(FONT_FROM_ROM, 0xc9));
		expect(vramAt(card, 16, 0)).toBe(0);
		expect(bus.tick).toHaveBeenCalledWith(list.length + 3);
	});

	it("TEXT: RAW, screen codes (inverse); with ALT, the alt charset's (mouse text)", () => {
		const { card, ram, go } = setup([
			...text(0, 0, 1, FONT_ROM, 8, 15, 1, VideoCardText.RAW),
			...text(0, 8, 1, FONT_ROM, 8, 15, 1, VideoCardText.RAW | VideoCardText.ALT),
			...text(0, 16, 1, FONT_ROM, 8, 15, 1, VideoCardText.RAW | VideoCardText.ALT),
			VideoCardCmd.END,
		]);
		ram[STR] = 0x01;
		go();
		expect(drawn(card, 0, 0)).toEqual(glyphOf(FONT_FROM_ROM, 0x01));
		ram[STR] = 0x41;
		go();
		expect(drawn(card, 0, 8)).toEqual(glyphOf(FONT_FROM_ROM, 256 + 0x01));
		ram[STR] = 0xc1; // the alt charset's other codes: the primary's
		go();
		expect(drawn(card, 0, 16)).toEqual(glyphOf(FONT_FROM_ROM, 0xc1));
	});

	it("TEXT: a RAM font's glyphs, read from the VRAM; TRANSPARENT leaves the bg out", () => {
		const SMILE = [0x3c, 0x42, 0xa5, 0x81, 0xa5, 0x99, 0x42, 0x3c];
		const { card, ram, go } = setup([...text(0, 0, 1, 2, 8, 15, 1, VideoCardText.TRANSPARENT), VideoCardCmd.END]);
		card.vram.set(SMILE, fontAddress(2) + 0xc1 * 8);
		card.vram.fill(5, 0, 8);
		ram[STR] = 0x41;
		go();
		expect(drawn(card, 0, 0)).toEqual(SMILE);
		expect(row(card, 0, 0, 8)).toEqual([5, 5, 15, 15, 15, 15, 5, 5]);
	});

	it("TEXT: clipped, the characters past the surface's right edge not read, none off its bottom", () => {
		const list = [...text(312, VRAM_ROWS - 2, 4, FONT_ROM, 6), VideoCardCmd.END];
		const { card, bus, ram, go } = setup(list);
		ram.set([0xdf, 0xdf, 0xdf, 0xdf], STR);
		go();
		expect(row(card, 312, VRAM_ROWS - 2, 8)).toEqual(Array(8).fill(1));
		expect(bus.tick).toHaveBeenCalledWith(list.length + 2);
		ram.set([...text(0, VRAM_ROWS, 4), VideoCardCmd.END], LIST);
		go();
		expect(bus.tick).toHaveBeenLastCalledWith(list.length);
	});

	it("TEXT: unknown flags, ALT without RAW, no such font, an advance of 0 are errors", () => {
		const { card, ram, go } = setup([]);
		for (const [list, error] of [
			[text(0, 0, 1, FONT_ROM, 8, 15, 1, 0x04), VideoCardError.TEXT.FLAGS],
			[text(0, 0, 1, FONT_ROM, 8, 15, 1, VideoCardText.ALT), VideoCardError.TEXT.FLAGS],
			[text(0, 0, 1, FONT_COUNT), VideoCardError.TEXT.FONT],
			[text(0, 0, 1, FONT_ROM, 0), VideoCardError.TEXT.ADVANCE],
			[text(0, 0, 1, FONT_COUNT - 1), 0],
		] as const) {
			ram.set([...list, VideoCardCmd.END], LIST);
			go();
			expect(card.status).toBe(error ? STATUS_ERROR | error : 0);
		}
	});

	it("RESET and the save state: the list's address and the status", () => {
		const { card, go } = setup([0x7f]);
		go(LIST);
		const state = card.snapshot();
		card.reset();
		expect([card.cmdPtr, card.status]).toEqual([0, 0]);
		card.restoreSnapshot(state);
		expect([card.cmdPtr, card.status]).toEqual([LIST, STATUS_ERROR | VideoCardError.OPCODE]);
	});
});

describe("VideoCard: its display", () => {
	const LIST = 0x6000;
	const w16 = (value: number) => [value & 0xff, value >> 8];

	function setup(list: number[] = [VideoCardCmd.END]) {
		const ram = new Uint8Array(0x10000);
		ram.set(list, LIST);
		const bus = { read: (address: number) => ram[address]!, tick: vi.fn(), updateIrq: vi.fn() };
		const card = new VideoCard(4, bus);
		const go = () => {
			card.writeIo(VideoCardReg.CMD_LO, LIST & 0xff);
			card.writeIo(VideoCardReg.CMD_HI, LIST >> 8);
			card.writeIo(VideoCardReg.GO, 0);
		};
		return { card, bus, ram, go };
	}
	const vbl = (card: VideoCard) => card.readIo(VideoCardReg.VBL);
	/** To the next VBL's start */
	const nextVbl = (card: VideoCard) => card.tick(card.nextEvent());
	const color = (card: VideoCard, index: number) => [...card.palette.subarray(index * 4, index * 4 + 3)];

	it("its frame: 262 lines of 65 cycles, the VBL from line 200; the next event, the VBL's start", () => {
		const { card } = setup();
		expect(CYCLES_PER_FRAME).toBe(17030);
		expect(card.nextEvent()).toBe(VBL_START);
		card.tick(VBL_START - 1);
		expect(vbl(card)).toBe(0);
		card.tick(1);
		expect(vbl(card)).toBe(VBL_IRQ_PENDING | VBL_ACTIVE);
		expect(card.nextEvent()).toBe(CYCLES_PER_FRAME);
		card.tick(CYCLES_PER_FRAME - VBL_START);
		expect(vbl(card) & VBL_ACTIVE).toBe(0);
		expect(card.nextEvent()).toBe(VBL_START);
	});

	it("the VBL interrupt: pending at each VBL, on the IRQ line once enabled, until cleared", () => {
		const { card, bus } = setup();
		nextVbl(card);
		expect(card.irq).toBe(false);
		expect(bus.updateIrq).not.toHaveBeenCalled();
		card.writeIo(VideoCardReg.VBL, VBL_IRQ_ENABLED);
		expect(card.irq).toBe(true);
		expect(bus.updateIrq).toHaveBeenCalledTimes(1);
		card.writeIo(VideoCardReg.VBL, VBL_IRQ_PENDING | VBL_IRQ_ENABLED);
		expect(card.irq).toBe(false);
		expect(vbl(card)).toBe(VBL_IRQ_ENABLED | VBL_ACTIVE);
		expect(bus.updateIrq).toHaveBeenCalledTimes(2);
		nextVbl(card);
		expect(card.irq).toBe(true);
		expect(bus.updateIrq).toHaveBeenCalledTimes(3);
		card.writeIo(VideoCardReg.VBL, 0);
		expect([card.irq, card.irqPending]).toEqual([false, true]);
	});

	it("a tick over several frames: a VBL in each", () => {
		const { card, ram, go } = setup();
		ram.set([VideoCardCmd.CYCLE, 0, 10, 12, 1, 0, VideoCardCmd.END], LIST);
		card.palette.set([1, 1, 1, 255, 2, 2, 2, 255, 3, 3, 3, 255], 40);
		go();
		card.tick(VBL_START + CYCLES_PER_FRAME); // two VBLs: two steps up
		expect([10, 11, 12].map((i) => color(card, i)[0])).toEqual([2, 3, 1]);
	});

	it("DISPLAY: the start shown from the next VBL; a row or a column off the VRAM is an error", () => {
		const { card, ram, go } = setup([VideoCardCmd.DISPLAY, ...w16(200), ...w16(8), VideoCardCmd.END]);
		go();
		expect([card.dispRow, card.dispX]).toEqual([0, 0]);
		nextVbl(card);
		expect([card.dispRow, card.dispX]).toEqual([200, 8]);
		ram.set([VideoCardCmd.DISPLAY, ...w16(VRAM_ROWS), ...w16(0), VideoCardCmd.END], LIST);
		go();
		expect(card.status).toBe(STATUS_ERROR | VideoCardError.DISPLAY.ROW);
		ram.set([VideoCardCmd.DISPLAY, ...w16(0), ...w16(BITMAP_WIDTH), VideoCardCmd.END], LIST);
		go();
		expect(card.status).toBe(STATUS_ERROR | VideoCardError.DISPLAY.COLUMN);
	});

	it("the picture from the display start, its rows and columns wrapping", () => {
		const { card, ram, go } = setup([
			VideoCardCmd.DISPLAY,
			...w16(VRAM_ROWS - 1),
			...w16(BITMAP_WIDTH - 1),
			VideoCardCmd.END,
		]);
		card.setMode(VideoCardMode.BITMAP_320X200X8);
		card.vram[(VRAM_ROWS - 1) * BITMAP_WIDTH + BITMAP_WIDTH - 1] = 7; // the last row's last pixel: shown at (0, 0)
		card.vram[(VRAM_ROWS - 1) * BITMAP_WIDTH] = 8; // its first: at (1, 0)
		card.vram[0] = 9; // the VRAM's first row: the second shown, at (1, 1)
		go();
		nextVbl(card);
		const context = {
			buffer: new Uint8Array(WIDTH * HEIGHT),
			width: WIDTH,
			height: HEIGHT,
			palette: new Uint8Array(256 * 4),
			paletteChanged: vi.fn(),
			ram,
			runTest: vi.fn(),
		};
		const picture = card.createPicture({} as ApplePicture, context);
		picture.draw({ isText: false } as AppleFrame);
		const at = (x: number, y: number) => context.buffer[(40 + y * 2) * WIDTH + x * 2];
		expect([at(0, 0), at(1, 0), at(1, 1), at(0, 1)]).toEqual([7, 8, 9, 0]);
	});

	it("CYCLE: a range turning a step every n frames, up or backward; 0 stops it", () => {
		const { card, ram, go } = setup([VideoCardCmd.CYCLE, 1, 20, 22, 2, 0, VideoCardCmd.END]);
		card.palette.set([1, 0, 0, 255, 2, 0, 0, 255, 3, 0, 0, 255], 20 * 4);
		go();
		nextVbl(card);
		expect([20, 21, 22].map((i) => color(card, i)[0])).toEqual([1, 2, 3]);
		card.paletteDirty = false;
		nextVbl(card);
		expect([20, 21, 22].map((i) => color(card, i)[0])).toEqual([3, 1, 2]); // up: each gets the one before's
		expect(card.paletteDirty).toBe(true);
		expect(card.palette[21 * 4 + 3]).toBe(255);

		ram.set([VideoCardCmd.CYCLE, 1, 20, 22, 1, CYCLE_BACKWARD, VideoCardCmd.END], LIST);
		go();
		nextVbl(card);
		expect([20, 21, 22].map((i) => color(card, i)[0])).toEqual([1, 2, 3]);

		ram[LIST + 4] = 0;
		go();
		nextVbl(card);
		expect([20, 21, 22].map((i) => color(card, i)[0])).toEqual([1, 2, 3]);
	});

	it("CYCLE: a bad range, an empty one, unknown flags are errors", () => {
		const { card, ram, go } = setup();
		for (const [params, error] of [
			[[4, 0, 5, 1, 0], VideoCardError.CYCLE.RANGE],
			[[0, 5, 5, 1, 0], VideoCardError.CYCLE.ENTRIES],
			[[0, 0, 5, 1, 2], VideoCardError.CYCLE.FLAGS],
		] as const) {
			ram.set([VideoCardCmd.CYCLE, ...params, VideoCardCmd.END], LIST);
			go();
			expect(card.status).toBe(STATUS_ERROR | error);
		}
	});

	it("RESET: the interrupt off, the display start at 0, the cycling stopped", () => {
		const { card, go } = setup([
			VideoCardCmd.DISPLAY,
			...w16(5),
			...w16(5),
			VideoCardCmd.CYCLE,
			0,
			1,
			2,
			1,
			0,
			VideoCardCmd.END,
		]);
		card.writeIo(VideoCardReg.VBL, VBL_IRQ_ENABLED);
		go();
		nextVbl(card);
		card.reset();
		expect([card.irq, card.irqEnabled, card.dispRow, card.dispX, card.cycles[0]!.frames]).toEqual([
			false,
			false,
			0,
			0,
			0,
		]);
		nextVbl(card);
		expect(card.dispRow).toBe(0);
	});

	it("a save state: the frame, the interrupt, the display start, the cycling", () => {
		const { card, go } = setup([
			VideoCardCmd.DISPLAY,
			...w16(5),
			...w16(6),
			VideoCardCmd.CYCLE,
			3,
			1,
			2,
			7,
			1,
			VideoCardCmd.END,
		]);
		card.writeIo(VideoCardReg.VBL, VBL_IRQ_ENABLED);
		go();
		nextVbl(card);
		card.tick(100);
		card.setDisplay(9, 9);
		const state = card.snapshot();
		card.reset();
		card.restoreSnapshot(state);
		expect([card.frameCycle, card.irq, card.dispRow, card.dispX]).toEqual([VBL_START + 100, true, 5, 6]);
		expect(card.cycles[3]).toEqual({ first: 1, last: 2, frames: 7, backward: true, count: 1 });
		nextVbl(card);
		expect(card.dispRow).toBe(9);

		const { display: _, ...old } = state;
		card.restoreSnapshot(old);
		expect([card.irq, card.dispRow]).toEqual([false, 0]);
	});
});

describe("VideoCard: its sprites", () => {
	const LIST = 0x6000;
	const TABLE = 0x7000;
	const w16 = (value: number) => [value & 0xff, value >> 8];
	/** An entry: shown unless flags say otherwise */
	const entry = (
		x: number,
		y: number,
		imageX: number,
		imageY: number,
		w: number,
		h: number,
		key = 0,
		flags = 0x80,
	) => [...w16(x & 0xffff), ...w16(y & 0xffff), ...w16(imageX), ...w16(imageY), w, h, key, flags];
	const sprites = (first: number, count: number, at = TABLE) => [VideoCardCmd.SPRITES, first, count, ...w16(at)];

	function setup(table: number[][] = []) {
		const ram = new Uint8Array(0x10000);
		ram.set(table.flat(), TABLE);
		const bus = { read: (address: number) => ram[address]!, tick: vi.fn(), updateIrq: vi.fn() };
		const card = new VideoCard(4, bus);
		card.setMode(VideoCardMode.BITMAP_320X200X8);
		const go = (list: number[]) => {
			ram.set([...list, VideoCardCmd.END], LIST);
			card.writeIo(VideoCardReg.CMD_LO, LIST & 0xff);
			card.writeIo(VideoCardReg.CMD_HI, LIST >> 8);
			card.writeIo(VideoCardReg.GO, 0);
		};
		const context = {
			buffer: new Uint8Array(WIDTH * HEIGHT),
			width: WIDTH,
			height: HEIGHT,
			palette: new Uint8Array(256 * 4),
			paletteChanged: vi.fn(),
			ram,
			runTest: vi.fn(),
		};
		const picture = card.createPicture({} as ApplePicture, context);
		/** The screen's pixels (x, y) to (x + length, y), as drawn */
		const shown = (x: number, y: number, length: number) => {
			picture.draw({ isText: false } as AppleFrame);
			return Array.from({ length }, (_, i) => context.buffer[(40 + y * 2) * WIDTH + (x + i) * 2]);
		};
		return { card, bus, ram, go, shown };
	}
	const nextVbl = (card: VideoCard) => card.tick(card.nextEvent());
	/** An image at (x, y) in VRAM: its rows */
	const image = (card: VideoCard, x: number, y: number, rows: number[][]) =>
		rows.forEach((pixels, row) => card.vram.set(pixels, (y + row) * BITMAP_WIDTH + x));

	it("SPRITES: the table read by DMA (a cycle a byte), shown from the next VBL", () => {
		const { card, bus, go } = setup([entry(10, 20, 0, 300, 2, 1), entry(-5, -6, 4, 300, 8, 8, 3)]);
		expect(SPRITE_ENTRY_SIZE).toBe(12);
		go(sprites(30, 2));
		expect(bus.tick).toHaveBeenCalledWith(5 + 1 + 2 * SPRITE_ENTRY_SIZE);
		expect(card.status).toBe(0);
		expect(card.sprites[30]!.flags).toBe(0);
		nextVbl(card);
		expect(card.sprites[30]).toEqual({ x: 10, y: 20, imageX: 0, imageY: 300, w: 2, h: 1, key: 0, flags: 0x80 });
		expect(card.sprites[31]).toMatchObject({ x: -5, y: -6, key: 3 });
		expect(card.sprites[29]!.flags).toBe(0);
	});

	it("SPRITES: past the 64th, unknown flags, a shown one's empty image or off the surface: errors, none set", () => {
		const ok = entry(0, 0, 0, 0, 1, 1);
		const { COUNT, FLAGS, EMPTY, OFF_SURFACE } = VideoCardError.SPRITES;
		const bad: [number[], number[][], number][] = [
			[sprites(SPRITE_COUNT - 1, 2), [ok, ok], COUNT],
			[sprites(0, 2), [ok, entry(0, 0, 0, 0, 1, 1, 0, SpriteFlag.VISIBLE | 0x10)], FLAGS],
			[sprites(0, 2), [ok, entry(0, 0, 0, 0, 0, 1)], EMPTY],
			[sprites(0, 2), [ok, entry(0, 0, 0, 0, 1, 0)], EMPTY],
			[sprites(0, 1), [entry(0, 0, BITMAP_WIDTH - 1, 0, 2, 1)], OFF_SURFACE],
			[sprites(0, 1), [entry(0, 0, 0, VRAM_ROWS - 1, 1, 2)], OFF_SURFACE],
		];
		for (const [list, table, error] of bad) {
			const { card, go } = setup(table);
			go(list);
			nextVbl(card);
			expect(card.status).toBe(STATUS_ERROR | error);
			expect(card.sprites.every((sprite) => sprite.flags === 0)).toBe(true);
		}
		const { card, go } = setup();
		go(sprites(0, 0));
		expect(card.status).toBe(0);
	});

	it("SPRITES: a hidden entry is not checked (a table of zeros hides them all)", () => {
		const { card, go } = setup([entry(1, 1, 0, 0, 1, 1)]);
		go(sprites(0, 1));
		nextVbl(card);
		expect(card.sprites[0]!.flags).toBe(SpriteFlag.VISIBLE);
		go(sprites(0, SPRITE_COUNT, 0x8000));
		expect(card.status).toBe(0);
		nextVbl(card);
		expect(card.sprites[0]!.flags).toBe(0);
	});

	it("drawn over the bitmap at its position, its key colour left out", () => {
		const { card, go, shown } = setup([entry(10, 5, 0, 300, 4, 2, 9)]);
		image(card, 0, 300, [
			[1, 9, 2, 3],
			[4, 5, 9, 6],
		]);
		card.vram.fill(7, 5 * BITMAP_WIDTH, 7 * BITMAP_WIDTH);
		go(sprites(0, 1));
		expect(shown(9, 5, 6)).toEqual([7, 7, 7, 7, 7, 7]);
		nextVbl(card);
		expect(shown(9, 5, 6)).toEqual([7, 1, 7, 2, 3, 7]);
		expect(shown(9, 6, 6)).toEqual([7, 4, 5, 7, 6, 7]);
		expect(shown(9, 7, 6)).toEqual([0, 0, 0, 0, 0, 0]);
	});

	it("a lower id on top; hidden ones not drawn", () => {
		const { card, go, shown } = setup([
			entry(0, 0, 0, 300, 2, 1),
			entry(1, 0, 0, 301, 2, 1),
			entry(0, 0, 0, 302, 4, 1, 0, 0),
		]);
		image(card, 0, 300, [
			[1, 1],
			[2, 2],
			[3, 3, 3, 3],
		]);
		go(sprites(0, 3));
		nextVbl(card);
		expect(shown(0, 0, 4)).toEqual([1, 1, 2, 0]);
	});

	it("clipped at the screen's edges (signed positions); the display start does not move them", () => {
		const { card, go, shown } = setup([entry(-1, -1, 0, 300, 2, 2), entry(BITMAP_WIDTH - 1, 199, 0, 300, 2, 2)]);
		image(card, 0, 300, [
			[1, 2],
			[3, 4],
		]);
		card.vram.fill(5, 200 * BITMAP_WIDTH, 201 * BITMAP_WIDTH); // VRAM row 200, shown at 0 from the display start
		go([...sprites(0, 2), VideoCardCmd.DISPLAY, ...w16(200), ...w16(0)]);
		nextVbl(card);
		expect(shown(0, 0, 2)).toEqual([4, 5]);
		expect(shown(BITMAP_WIDTH - 2, 199, 2)).toEqual([0, 1]);
		// Off the screen's bottom: nothing past the picture
		expect(shown(BITMAP_WIDTH - 1, 200, 1)).toEqual([0]);
	});

	it("flipped: mirrored, upside down, both", () => {
		const { VISIBLE, FLIP_H, FLIP_V } = SpriteFlag;
		const { card, go, shown } = setup([
			entry(0, 0, 0, 300, 3, 2, 0, VISIBLE | FLIP_H),
			entry(10, 0, 0, 300, 3, 2, 0, VISIBLE | FLIP_V),
			entry(20, 0, 0, 300, 3, 2, 0, VISIBLE | FLIP_H | FLIP_V),
		]);
		image(card, 0, 300, [
			[1, 2, 3],
			[4, 5, 6],
		]);
		go(sprites(0, 3));
		nextVbl(card);
		expect([shown(0, 0, 3), shown(0, 1, 3)]).toEqual([
			[3, 2, 1],
			[6, 5, 4],
		]);
		expect([shown(10, 0, 3), shown(10, 1, 3)]).toEqual([
			[4, 5, 6],
			[1, 2, 3],
		]);
		expect([shown(20, 0, 3), shown(20, 1, 3)]).toEqual([
			[6, 5, 4],
			[3, 2, 1],
		]);
	});

	it("flipped and clipped: the image's other side shows", () => {
		const { card, go, shown } = setup([entry(-1, 0, 0, 300, 3, 1, 0, SpriteFlag.VISIBLE | SpriteFlag.FLIP_H)]);
		image(card, 0, 300, [[1, 2, 3]]);
		go(sprites(0, 1));
		nextVbl(card);
		expect(shown(0, 0, 3)).toEqual([2, 1, 0]);
	});

	it("behind the bitmap: shown only over its background colour (0)", () => {
		const { card, go, shown } = setup([entry(0, 0, 0, 300, 4, 1, 9, SpriteFlag.VISIBLE | SpriteFlag.BEHIND)]);
		expect(BACKGROUND_COLOR).toBe(0);
		image(card, 0, 300, [[1, 9, 2, 3]]);
		card.vram.set([0, 0, 7, 0], 0);
		go(sprites(0, 1));
		nextVbl(card);
		expect(shown(0, 0, 4)).toEqual([1, 0, 7, 3]);
	});

	it("layers: those behind under the bitmap, under those in front whatever their ids; a lower id on top in each", () => {
		const { VISIBLE, BEHIND } = SpriteFlag;
		const { card, go, shown } = setup([
			entry(0, 0, 0, 300, 4, 1, 0, VISIBLE | BEHIND),
			entry(1, 0, 0, 301, 4, 1, 0, VISIBLE | BEHIND),
			entry(2, 0, 0, 302, 4, 1),
		]);
		image(card, 0, 300, [
			[1, 1, 1, 1],
			[2, 2, 2, 2],
			[3, 3, 3, 3],
		]);
		card.vram.set([0, 0, 0, 7, 0, 0], 0);
		go(sprites(0, 3));
		nextVbl(card);
		// 0 behind on top of 1 behind; the bitmap's 7 over them; 2 in front over all (not hidden by 0: no NES quirk)
		expect(shown(0, 0, 7)).toEqual([1, 1, 3, 3, 3, 3, 0]);
		// Sprite 2's image with a hole at x 2-3: the bitmap's 7 there, sprite 0 where it is 0
		card.vram.set([0, 0, 7, 0], 0);
		card.vram.set([0, 0], 302 * BITMAP_WIDTH);
		expect(shown(0, 0, 6)).toEqual([1, 1, 7, 1, 3, 3]);
	});

	it("SCROLLS: its position the VRAM's, moved by the display start (the others stay put)", () => {
		const { VISIBLE, SCROLLS } = SpriteFlag;
		const { card, go, shown } = setup([
			entry(100, 210, 0, 300, 2, 1, 0, VISIBLE | SCROLLS),
			entry(100, 210, 0, 301, 2, 1, 0, VISIBLE),
		]);
		image(card, 0, 300, [
			[1, 2],
			[3, 4],
		]);
		go([...sprites(0, 2), VideoCardCmd.DISPLAY, ...w16(200), ...w16(90)]);
		nextVbl(card);
		expect(shown(10, 10, 2)).toEqual([1, 2]);
		expect(shown(100, 210 - 200, 2)).toEqual([0, 0]);
		// The display start moves: so does it, not the other (off the screen at 210)
		go([VideoCardCmd.DISPLAY, ...w16(205), ...w16(95)]);
		nextVbl(card);
		expect(shown(5, 5, 2)).toEqual([1, 2]);
	});

	it("SCROLLS: wrapping as the bitmap does, across its seams on both sides (at 320, at the VRAM's last row)", () => {
		const { VISIBLE, SCROLLS } = SpriteFlag;
		const { card, go, shown } = setup([entry(BITMAP_WIDTH - 1, VRAM_ROWS - 2, 0, 300, 2, 2, 0, VISIBLE | SCROLLS)]);
		image(card, 0, 300, [
			[1, 2],
			[3, 4],
		]);
		// From the VRAM's last row, column 0: the sprite at (319, 817) shows its bottom row on screen row 0, split at
		// the column seam
		go([...sprites(0, 1), VideoCardCmd.DISPLAY, ...w16(VRAM_ROWS - 1), ...w16(0)]);
		nextVbl(card);
		expect([shown(0, 0, 1), shown(BITMAP_WIDTH - 1, 0, 1), shown(0, 1, 1)]).toEqual([[4], [3], [0]]);
		// From column 319: the sprite at the screen's left edge
		go([VideoCardCmd.DISPLAY, ...w16(VRAM_ROWS - 2), ...w16(BITMAP_WIDTH - 1)]);
		nextVbl(card);
		expect([shown(0, 0, 3), shown(0, 1, 3)]).toEqual([
			[1, 2, 0],
			[3, 4, 0],
		]);
	});

	/** The collision masks, COLL_DATA's 16 bytes from 0 (reading clears them) */
	const collisions = (card: VideoCard) => {
		card.writeIo(VideoCardReg.COLL_INDEX, 0);
		return Array.from({ length: COLL_BYTES }, () => card.readIo(VideoCardReg.COLL_DATA));
	};
	/** The table shown from a VBL, its frame's collisions found at the next */
	const showFrame = (card: VideoCard) => {
		nextVbl(card);
		nextVbl(card);
	};

	it("collisions, sprite with sprite: a bit each, found at the VBL after the frame; reading clears them", () => {
		const table = Array.from({ length: SPRITE_COUNT }, (_, id) => entry(id * 20, 100, 0, 300, 4, 4));
		table[31] = entry(2, 102, 0, 300, 4, 4); // over sprite 0
		table[9] = entry(41, 100, 0, 300, 4, 4); // over sprite 2
		const { card, go } = setup(table);
		card.vram.fill(1, 300 * BITMAP_WIDTH, 304 * BITMAP_WIDTH);
		go(sprites(0, SPRITE_COUNT));
		nextVbl(card);
		expect(collisions(card)).toEqual([0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]);
		nextVbl(card);
		expect(collisions(card)).toEqual([0b101, 0b10, 0, 0x80, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]);
		expect(collisions(card)).toEqual([0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]);
	});

	it("collisions of sprites 32-63: bytes 8-11 with a sprite, 12-15 with the bitmap; 0-7 as with 32", () => {
		const table = Array.from({ length: SPRITE_COUNT }, () => entry(0, 0, 0, 0, 0, 0, 0, 0)); // hidden
		table[1] = entry(10, 100, 0, 300, 4, 4); // over sprite 40
		table[40] = entry(12, 100, 0, 300, 4, 4);
		table[63] = entry(200, 50, 0, 300, 4, 4); // over the bitmap
		const { card, go } = setup(table);
		card.vram.fill(1, 300 * BITMAP_WIDTH, 304 * BITMAP_WIDTH);
		card.vram.fill(2, 50 * BITMAP_WIDTH, 51 * BITMAP_WIDTH);
		go(sprites(0, SPRITE_COUNT));
		showFrame(card);
		expect(collisions(card)).toEqual([0b10, 0, 0, 0, 0, 0, 0, 0, 0, 0b1, 0, 0, 0, 0, 0, 0x80]);
	});

	it("collisions of a SCROLLS sprite: where it shows, from the display start", () => {
		const { VISIBLE, SCROLLS } = SpriteFlag;
		const { card, go } = setup([
			entry(50, 250, 0, 300, 4, 4, 0, VISIBLE | SCROLLS), // a block of the level, at VRAM (50, 250)
			entry(10, 10, 0, 300, 4, 4), // the player, at the screen's (10, 10)
		]);
		card.vram.fill(1, 300 * BITMAP_WIDTH, 304 * BITMAP_WIDTH);
		go([...sprites(0, 2), VideoCardCmd.DISPLAY, ...w16(240), ...w16(0)]);
		showFrame(card);
		expect(collisions(card)[0]).toBe(0);
		go([VideoCardCmd.DISPLAY, ...w16(240), ...w16(40)]); // scrolled: the block now at the screen's (10, 10)
		showFrame(card);
		expect(collisions(card)[0]).toBe(0b11);
	});

	it("collisions: only the pixels shown (not of the key colour, on the screen, of the visible sprites)", () => {
		const { card, go } = setup([
			entry(0, 10, 0, 300, 4, 1, 9),
			entry(2, 10, 0, 300, 4, 1, 9), // their overlap, x 2-3: sprite 0's key colour
			entry(-4, 20, 0, 300, 2, 1),
			entry(-3, 20, 0, 300, 2, 1), // their overlap, x -3: off the screen
			entry(0, 30, 0, 300, 2, 1),
			entry(0, 30, 0, 300, 2, 1, 0, 0), // hidden
		]);
		card.vram.set([1, 1, 9, 9], 300 * BITMAP_WIDTH);
		go(sprites(0, 6));
		showFrame(card);
		expect(collisions(card)).toEqual([0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]);
	});

	it("collisions with the bitmap: over its pixels not of the background colour, behind it too", () => {
		const { card, go } = setup([
			entry(0, 0, 0, 300, 2, 1),
			entry(10, 0, 0, 300, 2, 1, 0, SpriteFlag.VISIBLE | SpriteFlag.BEHIND),
			entry(20, 0, 0, 300, 2, 1),
		]);
		card.vram.fill(1, 300 * BITMAP_WIDTH, 300 * BITMAP_WIDTH + 2);
		card.vram[1] = 5;
		card.vram[10] = 5;
		go(sprites(0, 3));
		showFrame(card);
		expect(collisions(card)).toEqual([0, 0, 0, 0, 0b11, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]);
	});

	it("collisions with the bitmap as shown: from the display start", () => {
		const { card, go } = setup([entry(0, 0, 0, 300, 1, 1)]);
		card.vram[300 * BITMAP_WIDTH] = 1;
		card.vram[200 * BITMAP_WIDTH + 8] = 5; // shown at (0, 0)
		go([...sprites(0, 1), VideoCardCmd.DISPLAY, ...w16(200), ...w16(8)]);
		showFrame(card);
		expect(collisions(card)[4]).toBe(1);
	});

	it("collisions add up until read; COLL_INDEX read back, COLL_DATA moving on, wrapping", () => {
		const { card, go } = setup([entry(0, 0, 0, 300, 1, 1), entry(0, 0, 0, 300, 1, 1)]);
		card.vram[300 * BITMAP_WIDTH] = 1;
		go(sprites(0, 2));
		showFrame(card);
		go(sprites(0, 1, TABLE + 2 * SPRITE_ENTRY_SIZE)); // sprite 0 hidden: no more collisions
		nextVbl(card);
		nextVbl(card);
		card.writeIo(VideoCardReg.COLL_INDEX, 15);
		expect(card.readIo(VideoCardReg.COLL_INDEX)).toBe(15);
		expect(card.readIo(VideoCardReg.COLL_DATA)).toBe(0);
		expect(card.readIo(VideoCardReg.COLL_INDEX)).toBe(0);
		expect(card.readIo(VideoCardReg.COLL_DATA)).toBe(0b11);
		expect(card.readIo(VideoCardReg.COLL_INDEX)).toBe(1);
	});

	it("COLL: its interrupt pending after a frame with collisions, on the IRQ line once enabled, until cleared", () => {
		const { card, bus, go } = setup([entry(0, 0, 0, 300, 1, 1), entry(0, 0, 0, 300, 1, 1)]);
		card.vram[300 * BITMAP_WIDTH] = 1;
		card.writeIo(VideoCardReg.COLL, COLL_IRQ_ENABLED);
		go(sprites(0, 2));
		nextVbl(card);
		expect(card.readIo(VideoCardReg.COLL)).toBe(COLL_IRQ_ENABLED);
		expect([card.irq, bus.updateIrq.mock.calls.length]).toEqual([false, 0]);
		nextVbl(card);
		expect(card.readIo(VideoCardReg.COLL)).toBe(COLL_IRQ_PENDING | COLL_IRQ_ENABLED);
		expect([card.irq, bus.updateIrq.mock.calls.length]).toEqual([true, 1]);
		card.writeIo(VideoCardReg.COLL, COLL_IRQ_PENDING | COLL_IRQ_ENABLED);
		expect([card.irq, bus.updateIrq.mock.calls.length]).toEqual([false, 2]);
		// The VBL's interrupt, on the same line
		card.writeIo(VideoCardReg.VBL, VBL_IRQ_PENDING | VBL_IRQ_ENABLED);
		nextVbl(card);
		expect(card.irq).toBe(true);
		card.writeIo(VideoCardReg.VBL, VBL_IRQ_PENDING | VBL_IRQ_ENABLED);
		expect(card.irq).toBe(true); // the collisions' still pending
		card.writeIo(VideoCardReg.COLL, COLL_IRQ_PENDING);
		expect(card.irq).toBe(false);
	});

	it("collisions: none found in the //e's modes (no sprites shown there)", () => {
		const { card, go } = setup([entry(0, 0, 0, 300, 1, 1), entry(0, 0, 0, 300, 1, 1)]);
		card.vram[300 * BITMAP_WIDTH] = 1;
		card.setMode(VideoCardMode.APPLE);
		go(sprites(0, 2));
		showFrame(card);
		expect([card.collIrqPending, ...collisions(card)]).toEqual([false, ...Array(COLL_BYTES).fill(0)]);
	});

	it("RESET hides them, the pending ones too", () => {
		const { card, go } = setup([entry(0, 0, 0, 0, 1, 1)]);
		go(sprites(0, 1));
		nextVbl(card);
		go(sprites(1, 1));
		card.reset();
		nextVbl(card);
		expect(card.sprites.every((sprite) => sprite.flags === 0)).toBe(true);
	});

	it("RESET: the collisions cleared, their interrupt off", () => {
		const { card, go } = setup([entry(0, 0, 0, 300, 1, 1), entry(0, 0, 0, 300, 1, 1)]);
		card.vram[300 * BITMAP_WIDTH] = 1;
		card.writeIo(VideoCardReg.COLL, COLL_IRQ_ENABLED);
		go(sprites(0, 2));
		showFrame(card);
		card.writeIo(VideoCardReg.COLL_INDEX, 3);
		card.reset();
		expect([card.irq, card.readIo(VideoCardReg.COLL), card.collIndex, ...card.collisions]).toEqual([
			false,
			0,
			0,
			...Array(COLL_BYTES).fill(0),
		]);
	});

	it("a save state: the sprites shown and the pending ones; one from before: hidden", () => {
		const { card, go } = setup([entry(3, 4, 0, 0, 1, 1)]);
		go(sprites(0, 1));
		nextVbl(card);
		go(sprites(5, 1));
		const state = card.snapshot();
		card.reset();
		card.restoreSnapshot(state);
		expect(card.sprites[0]).toMatchObject({ x: 3, y: 4, flags: SpriteFlag.VISIBLE });
		expect(card.sprites[5]!.flags).toBe(0);
		nextVbl(card);
		expect(card.sprites[5]).toMatchObject({ x: 3, y: 4, flags: SpriteFlag.VISIBLE });

		const { sprites: _, ...old } = state;
		card.restoreSnapshot(old);
		expect(card.sprites[0]!.flags).toBe(0);
	});

	it("a save state from 32 sprites: the others hidden, 8 bytes of masks", () => {
		const { card, go } = setup([entry(3, 4, 0, 0, 1, 1)]);
		go(sprites(40, 1));
		nextVbl(card);
		card.collisions.fill(0xff);
		const state = card.snapshot() as unknown as {
			sprites: { shown: Sprite[]; next: Sprite[] };
			collisions: { masks: Uint8Array };
		};
		state.sprites.shown = state.sprites.shown.slice(0, 32);
		state.sprites.next = state.sprites.next.slice(0, 32);
		state.collisions.masks = new Uint8Array(8).fill(1);
		card.restoreSnapshot(state);
		expect([card.sprites.length, card.sprites[40]!.flags]).toEqual([SPRITE_COUNT, 0]);
		expect([...card.collisions]).toEqual([...Array(8).fill(1), ...Array(8).fill(0)]);
		go(sprites(40, 1));
		nextVbl(card);
		expect(card.sprites[40]).toMatchObject({ x: 3, y: 4 });
	});

	it("a save state: the collisions, their index, their interrupt; one from before: none", () => {
		const { card, go } = setup([entry(0, 0, 0, 300, 1, 1), entry(0, 0, 0, 300, 1, 1)]);
		card.vram[300 * BITMAP_WIDTH] = 1;
		card.writeIo(VideoCardReg.COLL, COLL_IRQ_ENABLED);
		go(sprites(0, 2));
		showFrame(card);
		card.writeIo(VideoCardReg.COLL_INDEX, 2);
		const state = card.snapshot();
		card.reset();
		card.restoreSnapshot(state);
		expect([card.irq, card.collIndex, ...card.collisions]).toEqual([
			true,
			2,
			0b11,
			...Array(COLL_BYTES - 1).fill(0),
		]);

		const { collisions: _, ...old } = state;
		card.restoreSnapshot(old);
		expect([card.irq, card.collisions[0]]).toEqual([false, 0]);
	});
});

describe("VideoCard: its video tests", () => {
	const motherboard = { width: 560, height: 384, draw: vi.fn(), describe: () => "HGR" } as ApplePicture;
	const frame = { isText: false, isHgr: true, isMixed: false, is80Col: false, isPage2: false } as AppleFrame;
	const nextVbl = (card: VideoCard) => card.tick(card.nextEvent());
	const vramAt = (card: VideoCard, x: number, y: number) => card.vram[y * BITMAP_WIDTH + x];
	const color = (card: VideoCard, index: number) => [...card.palette.subarray(index * 4, index * 4 + 3)];

	/** The card, its picture; `run` chooses a test as its option does */
	function setup() {
		const card = new VideoCard(4);
		const context = {
			buffer: new Uint8Array(WIDTH * HEIGHT),
			width: WIDTH,
			height: HEIGHT,
			palette: new Uint8Array(256 * 4),
			paletteChanged: vi.fn(),
			ram: new Uint8Array(0x20000),
			runTest: vi.fn(),
		};
		const picture = card.createPicture(motherboard, context);
		const run = (test: string) => picture.setDebugOverrides?.({ videoCardTest: test });
		/** A frame drawn (an animated test's step), then the card's VBL */
		const showFrame = () => {
			picture.draw(frame);
			nextVbl(card);
		};
		return { card, context, picture, run, showFrame };
	}

	const option = videoCardDebugConf.rows[1]![0]! as { options: { value: string }[] };
	const tests = option.options.map(({ value }) => value).filter(Boolean);

	it.each(tests)("%s: its lists run without a bad command", (test) => {
		const error = vi.spyOn(console, "error").mockImplementation(() => {});
		const { run, showFrame } = setup();
		run(test);
		for (let i = 0; i < 3; i++) showFrame();
		expect(error).not.toHaveBeenCalled();
		error.mockRestore();
	});

	it("a test undoes the one before: the VRAM cleared, the display start back, no cycling, no sprites", () => {
		const { card, run, showFrame } = setup();
		run("SCROLL");
		showFrame();
		expect([card.dispRow, card.dispX]).toEqual([1, 1]);
		expect(vramAt(card, 0, 300)).not.toBe(0);
		run("SPRITES");
		showFrame();
		expect([card.dispRow, card.dispX]).toEqual([0, 0]);
		expect(vramAt(card, 0, 300)).toBe(0);
		expect(card.sprites[0]!.flags).toBe(SpriteFlag.VISIBLE);
		run("CYCLE");
		showFrame();
		expect(card.sprites.every(({ flags }) => flags === 0)).toBe(true);
		expect(card.cycles[0]!.frames).toBe(2);
		run("BITMAP320");
		nextVbl(card);
		expect(card.cycles.every(({ frames }) => frames === 0)).toBe(true);
		// Its palette back to the default: the cycled entries too
		expect(color(card, 160)).toEqual([0x99, 0x99, 0x66]);
	});

	it("FILL, TILE, PAT8: nested rects, a tile repeated, patterns", () => {
		const { card, run } = setup();
		run("DRAW");
		expect(card.mode).toBe(VideoCardMode.BITMAP_320X200X8);
		expect(vramAt(card, 8, 100)).toBe(1); // the outer rect, deep red
		expect(vramAt(card, 56, 112)).toBe(6); // the inner one, medium blue
		for (const [x, y] of [
			[0, 0],
			[5, 3],
			[11, 13],
		])
			expect(vramAt(card, 112 + x!, 64 + y!)).toBe(vramAt(card, 112 + x!, 32 + y!));
		// The checkerboard: white on dark blue, anchored to the VRAM's 0, 0
		expect([vramAt(card, 216, 32), vramAt(card, 217, 32)]).toEqual([15, 2]);
	});

	it("COPY: each op over the stripes", () => {
		const { card, run } = setup();
		run("COPY");
		const stripe = (x: number) => ((x & 7) < 4 ? 6 : 12);
		// The cells' corners, the ball's black around it: COPY black; KEY 0, XOR, XOR X2, OR the stripes; AND black
		const corners = [24, 128, 232, 24, 128, 232].map((x, i) => vramAt(card, x + 8, (i < 3 ? 20 : 108) + 8));
		expect(corners).toEqual([0, stripe(32), stripe(136), stripe(240), stripe(32), 0]);
		// The ball's middle: white; XOR twice, the stripes back
		expect(vramAt(card, 24 + 32, 20 + 32)).toBe(15);
		expect(vramAt(card, 128 + 32, 20 + 32)).toBe(15);
		expect(vramAt(card, 24 + 32, 108 + 32)).toBe(stripe(56));
	});

	it("EXPAND, UPLOAD: the font, opaque and transparent; an image, its middle through its pitch", () => {
		const { card, run } = setup();
		run("EXPAND");
		// The space, the first character: its background
		expect(vramAt(card, 32, 28)).toBe(2);
		// Between the transparent text's letters: the bar
		expect(vramAt(card, 0, 80)).toBe(16);
		// The middle 64x64: the image's from column 32
		for (const [x, y] of [
			[0, 0],
			[10, 20],
			[63, 63],
		])
			expect(vramAt(card, 176 + x!, 116 + y!)).toBe(vramAt(card, 16 + 32 + x!, 116 + y!));
	});

	it("CYCLE: four ranges of their own entries, turning at their pace", () => {
		const { card, run } = setup();
		run("CYCLE");
		expect(card.cycles.map(({ first, last, frames, backward }) => [first, last, frames, backward])).toEqual([
			[160, 191, 2, false],
			[192, 207, 4, true],
			[208, 223, 3, false],
			[224, 239, 1, false],
		]);
		expect(vramAt(card, 0, 24)).toBe(160);
		expect(vramAt(card, 315, 24)).toBe(191);
		const last = color(card, 239);
		nextVbl(card);
		expect(color(card, 224)).toEqual(last);
	});

	it("DISPLAY: the display start moves a pixel each way a frame, from the next VBL, wrapping", () => {
		const { card, run, showFrame } = setup();
		run("SCROLL");
		expect(vramAt(card, 0, 0)).toBe(1); // the first cell, red
		expect(vramAt(card, 0, VRAM_ROWS - 1)).not.toBe(0);
		showFrame();
		expect([card.dispRow, card.dispX]).toEqual([1, 1]);
		showFrame();
		expect([card.dispRow, card.dispX]).toEqual([2, 2]);
		for (let i = 0; i < BITMAP_WIDTH; i++) showFrame();
		expect([card.dispRow, card.dispX]).toEqual([BITMAP_WIDTH + 2, 2]);
	});

	it("DISPLAY: the animation stops once a program sets another mode", () => {
		const { card, run, showFrame } = setup();
		run("SCROLL");
		showFrame();
		card.writeIo(VideoCardReg.MODE, VideoCardMode.APPLE);
		showFrame();
		card.writeIo(VideoCardReg.MODE, VideoCardMode.BITMAP_320X200X8);
		showFrame();
		showFrame();
		expect([card.dispRow, card.dispX]).toEqual([1, 1]);
	});

	it("FONT: a bold font in the VRAM's last 8 rows, from the next VBL; the next test, the ROM's again", () => {
		const { card, context, run } = setup();
		run("FONT");
		expect(context.runTest).toHaveBeenCalledWith("TEXT40");
		nextVbl(card);
		const address = (VRAM_ROWS - 8) * BITMAP_WIDTH;
		expect(card.fontAddress).toBe(address);
		// The A ($C1), its dots doubled to the right; the inverse A ($01), its dark ones
		const A = [...FONT_FROM_ROM.subarray(0xc1 * 8, 0xc2 * 8)];
		expect([...card.vram.subarray(address + 0xc1 * 8, address + 0xc2 * 8)]).toEqual(A.map((b) => b | (b >> 1)));
		expect([...card.vram.subarray(address + 0x01 * 8, address + 0x02 * 8)]).toEqual(
			A.map((b) => ~(b | (b >> 1)) & 0xff),
		);
		run("TEXT320");
		nextVbl(card);
		expect(card.fontAddress).toBeUndefined();
	});

	it("COLOURS: the TEXT40 test through a colour plane, by FILL; the next test, the //e's colours again", () => {
		const { card, context, run } = setup();
		run("COLOURS");
		expect(context.runTest).toHaveBeenCalledWith("TEXT40");
		nextVbl(card);
		const address = (FONTS_ROW - 24) * BITMAP_WIDTH;
		expect(card.coloursAddress).toBe(address);
		// Row 0's foreground 1, row 14's 15, row 15's 1 again; the box's background, its corners
		expect([0, 14, 15].map((row) => card.vram[address + row * BITMAP_WIDTH + 39])).toEqual([1, 15, 1]);
		const bg = (row: number, col: number) => card.vram[address + row * BITMAP_WIDTH + COLOUR_PLANE_BG + col];
		expect([bg(8, 10), bg(15, 29), bg(7, 10), bg(8, 30)]).toEqual([2, 2, 0, 0]);
		run("TEXT320");
		nextVbl(card);
		expect(card.coloursAddress).toBeUndefined();
	});

	it("sprites: flipped, in front and behind, overlapping, keyed, clipped", () => {
		const { card, run } = setup();
		run("SPRITES");
		nextVbl(card);
		const { sprites } = card;
		const V = SpriteFlag.VISIBLE;
		expect(sprites.slice(0, 4).map(({ flags }) => flags)).toEqual([
			V,
			V | SpriteFlag.FLIP_H,
			V | SpriteFlag.FLIP_V,
			V | SpriteFlag.FLIP_H | SpriteFlag.FLIP_V,
		]);
		expect(sprites[8]!.flags).toBe(V | SpriteFlag.BEHIND);
		expect(sprites[10]!.key).toBe(0xff);
		expect(sprites[11]!.x).toBe(-16);
		expect(sprites[14]!.flags).toBe(0);
		// The F's image, off screen: its red corner
		expect(vramAt(card, 31, 231)).toBe(1);
	});

	it("collisions: the balls hit each other and the blocks, their images and the panel show it", () => {
		const { card, run, showFrame } = setup();
		run("COLLISIONS");
		let hitSprite = false;
		let hitBitmap = false;
		for (let i = 0; i < 300 && !(hitSprite && hitBitmap); i++) {
			showFrame();
			const images = card.sprites.slice(0, 8).map(({ imageX }) => imageX / 16);
			hitSprite ||= images.includes(8);
			hitBitmap ||= images.includes(9);
		}
		expect([hitSprite, hitBitmap]).toEqual([true, true]);
		expect(card.sprites.slice(0, 8).every(({ flags, y }) => flags === SpriteFlag.VISIBLE && y >= 28)).toBe(true);
	});
});

describe("VideoCard: its RAM font", () => {
	const LIST = 0x6000;
	const BG = 2;
	const FG = 13;
	const FONT = fontAddress(0);
	const motherboard = { width: 560, height: 384, draw: vi.fn(), describe: () => "TEXT 40" } as ApplePicture;
	const textFrame = {
		isText: true,
		isHgr: false,
		isMixed: false,
		is80Col: false,
		isPage2: false,
		isDblRes: false,
		isAltCharset: false,
		bgIdx: BG,
		fgIdx: FG,
	} as AppleFrame;
	/** FONT: its flags, the font's number */
	const font = (flags: number, number = 0) => [VideoCardCmd.FONT, flags, number];
	const A = [0x10, 0x28, 0x44, 0x44, 0x7c, 0x44, 0x44, 0x00];
	const SMILE = [0x3c, 0x42, 0xa5, 0x81, 0xa5, 0x99, 0x42, 0x3c];

	/** A card in slot 4 and its picture; the bus's memory with `list` at LIST; the //e's text in `context.ram` */
	function setup(list: number[] = [VideoCardCmd.END]) {
		const memory = new Uint8Array(0x10000);
		memory.set(list, LIST);
		const bus = { read: vi.fn((address: number) => memory[address]!), tick: vi.fn(), updateIrq: vi.fn() };
		const card = new VideoCard(4, bus);
		const context = {
			buffer: new Uint8Array(WIDTH * HEIGHT),
			width: WIDTH,
			height: HEIGHT,
			palette: new Uint8Array(256 * 4),
			paletteChanged: vi.fn(),
			ram: new Uint8Array(0x20000),
			runTest: vi.fn(),
		};
		const go = () => {
			card.writeIo(VideoCardReg.CMD_LO, LIST & 0xff);
			card.writeIo(VideoCardReg.CMD_HI, LIST >> 8);
			card.writeIo(VideoCardReg.GO, 0);
		};
		const nextVbl = () => card.tick(card.nextEvent());
		return { card, bus, memory, context, go, nextVbl, picture: card.createPicture(motherboard, context) };
	}
	/** The 8x8 cell (col, row) as drawn, 40 columns: a byte a line, bit 7 the left */
	function cell(buffer: Uint8Array, col: number, row: number) {
		const lines: number[] = [];
		for (let line = 0; line < 8; line++) {
			const y = 40 + (4 + row * 8 + line) * 2;
			let bits = 0;
			for (let x = 0; x < 8; x++) if (buffer[y * WIDTH + (col * 8 + x) * 2] === FG) bits |= 0x80 >> x;
			lines.push(bits);
		}
		return lines;
	}
	const glyphAt = (card: VideoCard, glyph: number, rows: number[]) => card.vram.set(rows, FONT + glyph * 8);

	it("the ROM's glyphs laid out as a RAM font: the codes as the //e's hardware sees them", () => {
		expect(FONT_SIZE).toBe(320 * 8);
		const glyph = (index: number) => [...FONT_FROM_ROM.subarray(index * 8, index * 8 + 8)];
		expect(glyph(0xc1)).toEqual(A);
		expect(glyph(0x01)).toEqual(A.map((bits) => bits ^ 0xff));
		// The flashing A: the normal A (the card inverts it); the flashing !: the normal !, not lowercase
		expect(glyph(0x41)).toEqual(A);
		expect(glyph(0x61)).toEqual(glyph(0xa1));
		// The alt charset's $40-$7F from 256: mouse text, inverse lowercase
		expect(glyph(256 + 0x1b)).toEqual([...FONT_8X8.subarray((256 + 0x1b) * 8, (256 + 0x1c) * 8)]);
		expect(glyph(256 + 0x21)).toEqual([...FONT_8X8.subarray((256 + 0x21) * 8, (256 + 0x22) * 8)]);
	});

	it("the fonts' places: 8 of 8 rows, font 0 the VRAM's last full rows, the others down from it", () => {
		expect([FONT_COUNT, FONT_ROWS, FONTS_ROW]).toEqual([8, 8, 755]);
		expect(fontAddress(0)).toBe(811 * BITMAP_WIDTH);
		expect(fontAddress(1)).toBe(803 * BITMAP_WIDTH);
		expect(fontAddress(7)).toBe(755 * BITMAP_WIDTH);
		expect(fontAddress(0) + FONT_SIZE).toBeLessThanOrEqual(VRAM_SIZE);
	});

	it("its panel: the RAM fonts defined, their bytes not all 0", () => {
		const { card, go } = setup([
			...font(VideoCardFont.LOAD_ROM, 2),
			...font(VideoCardFont.LOAD_ROM, 0),
			VideoCardCmd.END,
		]);
		expect(card.info().fonts).toEqual([]);
		go();
		expect(card.info().fonts).toEqual([0, 2]);
		card.vram[fontAddress(7) + FONT_SIZE - 1] = 1;
		expect(card.info().fonts).toEqual([0, 2, 7]);
	});

	it("FONT n: from the next VBL; FONT_ROM: the ROM's again; a cycle per byte read", () => {
		const { card, bus, memory, go, nextVbl } = setup([...font(0, 3), VideoCardCmd.END]);
		go();
		expect([card.status, bus.tick.mock.calls[0]![0]]).toEqual([0, 4]);
		expect(card.fontAddress).toBeUndefined();
		nextVbl();
		expect(card.fontAddress).toBe(fontAddress(3));
		expect(card.ramFont).toEqual(card.vram.subarray(fontAddress(3), fontAddress(3) + FONT_SIZE));
		memory.set([...font(0, FONT_ROM), VideoCardCmd.END], LIST);
		go();
		nextVbl();
		expect([card.status, card.fontAddress, card.ramFont]).toEqual([0, undefined, undefined]);
	});

	it("FONT LOAD_ROM: the ROM's glyphs written in the font at once, shown from the next VBL", () => {
		const { card, go, nextVbl } = setup([...font(VideoCardFont.LOAD_ROM), VideoCardCmd.END]);
		go();
		expect(card.vram.subarray(FONT, FONT + FONT_SIZE)).toEqual(FONT_FROM_ROM);
		expect(card.vram[FONT - 1]).toBe(0);
		expect(card.vram[FONT + FONT_SIZE]).toBe(0);
		expect(card.fontAddress).toBeUndefined();
		nextVbl();
		expect(card.fontAddress).toBe(FONT);
	});

	it("FONT: unknown flags, LOAD_ROM with the ROM's font, no such font are errors", () => {
		const { card, memory, go } = setup([...font(0x01), VideoCardCmd.END]);
		go();
		expect(card.status).toBe(STATUS_ERROR | VideoCardError.FONT.FLAGS);
		memory.set([...font(VideoCardFont.LOAD_ROM, FONT_ROM), VideoCardCmd.END], LIST);
		go();
		expect(card.status).toBe(STATUS_ERROR | VideoCardError.FONT.FLAGS);
		for (const number of [FONT_COUNT, 0xfe]) {
			memory.set([...font(0, number), VideoCardCmd.END], LIST);
			go();
			expect(card.status).toBe(STATUS_ERROR | VideoCardError.FONT.FONT);
		}
		memory.set([...font(VideoCardFont.LOAD_ROM, FONT_COUNT - 1), VideoCardCmd.END], LIST);
		go();
		expect(card.status).toBe(0);
		expect(card.vram.subarray(fontAddress(FONT_COUNT - 1), fontAddress(FONT_COUNT - 2))).toEqual(FONT_FROM_ROM);
	});

	it("the text in it: a code its glyph, read from the VRAM at each frame", () => {
		const { card, context, picture: p, go, nextVbl } = setup([...font(0), VideoCardCmd.END]);
		go();
		nextVbl();
		glyphAt(card, 0xc1, SMILE);
		context.ram[0x400] = 0xc1;
		context.ram[0x401] = 0x01;
		p.draw(textFrame);
		expect(cell(context.buffer, 0, 0)).toEqual(SMILE);
		expect(cell(context.buffer, 1, 0)).toEqual(Array(8).fill(0)); // glyph $01: not set
		glyphAt(card, 0xc1, A);
		p.draw(textFrame);
		expect(cell(context.buffer, 0, 0)).toEqual(A);
	});

	it("the primary charset's $40-$7F flash, the glyph's dots inverted; the alt charset's from glyph 256, steady", () => {
		const { card, context, picture: p, go, nextVbl } = setup([...font(0), VideoCardCmd.END]);
		go();
		nextVbl();
		glyphAt(card, 0x41, SMILE);
		glyphAt(card, 256 + 0x01, A);
		context.ram[0x400] = 0x41;
		const shown = () => cell(context.buffer, 0, 0);
		p.draw(textFrame);
		expect(shown()).toEqual(SMILE);
		for (let i = 0; i < 15; i++) p.draw(textFrame);
		expect(shown()).toEqual(SMILE.map((bits) => bits ^ 0xff));
		p.draw({ ...textFrame, isAltCharset: true });
		expect(shown()).toEqual(A);
		for (let i = 0; i < 16; i++) p.draw({ ...textFrame, isAltCharset: true });
		expect(shown()).toEqual(A);
	});

	it("the ROM's glyphs loaded (LOAD_ROM): every code drawn as with the ROM's, both charsets", () => {
		const { card, context, picture: p, go, nextVbl } = setup([...font(VideoCardFont.LOAD_ROM), VideoCardCmd.END]);
		// The 256 codes over rows 0-7 of page 1 (the //e's interleaved rows: 40 a row)
		for (let code = 0; code < 256; code++) {
			const row = Math.floor(code / 40);
			context.ram[0x400 + (row & 7) * 0x80 + (row >> 3) * 40 + (code % 40)] = code;
		}
		const draw = (alt: boolean) => {
			p.draw({ ...textFrame, isAltCharset: alt });
			return context.buffer.slice();
		};
		const rom = [draw(false), draw(true)];
		go();
		nextVbl();
		expect(card.fontAddress).toBe(FONT);
		expect(draw(false)).toEqual(rom[0]);
		expect(draw(true)).toEqual(rom[1]);
	});

	it("80 columns: the RAM font too", () => {
		const { card, context, picture: p, go, nextVbl } = setup([...font(0), VideoCardCmd.END]);
		go();
		nextVbl();
		glyphAt(card, 0xc1, SMILE);
		context.ram[0x10400] = 0xc1; // col 0: aux
		p.draw({ ...textFrame, is80Col: true });
		const line = (y: number) => {
			let bits = 0;
			for (let x = 0; x < 8; x++) if (context.buffer[(40 + (4 + y) * 2) * WIDTH + x] === FG) bits |= 0x80 >> x;
			return bits;
		};
		expect([0, 1, 2, 3, 4, 5, 6, 7].map(line)).toEqual(SMILE);
	});

	it("RESET: the ROM's font; a save state: the font shown and the one set; one from before: the ROM's", () => {
		const { card, go, nextVbl } = setup([...font(0), VideoCardCmd.END]);
		go();
		nextVbl();
		card.setFont(0x100);
		const state = card.snapshot();
		card.reset();
		expect(card.fontAddress).toBeUndefined();
		nextVbl();
		expect(card.fontAddress).toBeUndefined();
		card.restoreSnapshot(state);
		expect(card.fontAddress).toBe(FONT);
		nextVbl();
		expect(card.fontAddress).toBe(0x100);

		const { font: _, ...old } = state;
		card.restoreSnapshot({ ...old, vram: old.vram.subarray(0, 0x20000) });
		expect(card.fontAddress).toBeUndefined();
		expect(card.vram[0x3ffff]).toBe(0);
	});
});

describe("VideoCard: its colour plane", () => {
	const LIST = 0x6000;
	const BG = 2;
	const FG = 13;
	const PLANE = 787 * BITMAP_WIDTH;
	const motherboard = { width: 560, height: 384, draw: vi.fn(), describe: () => "TEXT 40" } as ApplePicture;
	const textFrame = {
		isText: true,
		isHgr: false,
		isMixed: false,
		is80Col: false,
		isPage2: false,
		isDblRes: false,
		isAltCharset: false,
		bgIdx: BG,
		fgIdx: FG,
	} as AppleFrame;
	/** COLOURS: its flags, its 18-bit address */
	const colours = (flags: number, address = PLANE) => [
		VideoCardCmd.COLOURS,
		flags,
		address & 0xff,
		(address >> 8) & 0xff,
		address >> 16,
	];
	const A = [0x10, 0x28, 0x44, 0x44, 0x7c, 0x44, 0x44, 0x00];

	/** A card in slot 4 and its picture; the bus's memory with `list` at LIST; the //e's text in `context.ram` */
	function setup(list: number[] = [VideoCardCmd.END]) {
		const memory = new Uint8Array(0x10000);
		memory.set(list, LIST);
		const bus = { read: vi.fn((address: number) => memory[address]!), tick: vi.fn(), updateIrq: vi.fn() };
		const card = new VideoCard(4, bus);
		const context = {
			buffer: new Uint8Array(WIDTH * HEIGHT),
			width: WIDTH,
			height: HEIGHT,
			palette: new Uint8Array(256 * 4),
			paletteChanged: vi.fn(),
			ram: new Uint8Array(0x20000),
			runTest: vi.fn(),
		};
		const go = () => {
			card.writeIo(VideoCardReg.CMD_LO, LIST & 0xff);
			card.writeIo(VideoCardReg.CMD_HI, LIST >> 8);
			card.writeIo(VideoCardReg.GO, 0);
		};
		const nextVbl = () => card.tick(card.nextEvent());
		return { card, bus, memory, context, go, nextVbl, picture: card.createPicture(motherboard, context) };
	}
	/** The cell (row, col)'s foreground and background in the plane */
	const paint = (card: VideoCard, row: number, col: number, fg: number, bg: number) => {
		card.vram[PLANE + row * BITMAP_WIDTH + col] = fg;
		card.vram[PLANE + row * BITMAP_WIDTH + COLOUR_PLANE_BG + col] = bg;
	};
	/** The 8x8 cell (col, row) as drawn, 40 columns (`cols`: 80), its 8 lines' 8 dots' colours */
	function cell(buffer: Uint8Array, col: number, row: number, cols = 40) {
		const dot = 640 / (cols * 8);
		return Array.from({ length: 8 }, (_, line) => {
			const y = 40 + (4 + row * 8 + line) * 2;
			return Array.from({ length: 8 }, (_, x) => buffer[y * WIDTH + (col * 8 + x) * dot]!);
		});
	}
	/** `glyph`'s dots (a byte a line) in `fg` on `bg` */
	const dots = (glyph: number[], fg: number, bg: number) =>
		glyph.map((bits) => Array.from({ length: 8 }, (_, x) => (bits & (0x80 >> x) ? fg : bg)));

	it("its size: 24 rows of 320, the last one's 160 (80 foregrounds, 80 backgrounds)", () => {
		expect(COLOUR_PLANE_SIZE).toBe(23 * 320 + 160);
	});

	it("COLOURS ON: from the next VBL; flags 0: the //e's colours again; a cycle per byte read", () => {
		const { card, bus, memory, go, nextVbl } = setup([...colours(VideoCardColours.ON), VideoCardCmd.END]);
		go();
		expect([card.status, bus.tick.mock.calls[0]![0]]).toEqual([0, 6]);
		expect(card.coloursAddress).toBeUndefined();
		nextVbl();
		expect(card.coloursAddress).toBe(PLANE);
		expect(card.colourPlane).toEqual(card.vram.subarray(PLANE, PLANE + COLOUR_PLANE_SIZE));
		memory.set([...colours(0, 0x3ffff), VideoCardCmd.END], LIST); // the address unused: not checked
		go();
		nextVbl();
		expect([card.status, card.coloursAddress, card.colourPlane]).toEqual([0, undefined, undefined]);
	});

	it("COLOURS: unknown flags, a plane past the VRAM's end are errors", () => {
		const { card, memory, go } = setup([...colours(0x80), VideoCardCmd.END]);
		go();
		expect(card.status).toBe(STATUS_ERROR | VideoCardError.COLOURS.FLAGS);
		memory.set([...colours(VideoCardColours.ON, VRAM_SIZE - COLOUR_PLANE_SIZE + 1), VideoCardCmd.END], LIST);
		go();
		expect(card.status).toBe(STATUS_ERROR | VideoCardError.COLOURS.ADDRESS);
		memory.set([...colours(VideoCardColours.ON, VRAM_SIZE - COLOUR_PLANE_SIZE), VideoCardCmd.END], LIST);
		go();
		expect(card.status).toBe(0);
	});

	it("the text in it: a cell's own colours, read at each frame; above and below the rows, the //e's background", () => {
		const { card, context, picture: p, go, nextVbl } = setup([...colours(VideoCardColours.ON), VideoCardCmd.END]);
		go();
		nextVbl();
		paint(card, 0, 0, 9, 6);
		paint(card, 23, 39, 15, 1);
		context.ram[0x400] = 0xc1;
		context.ram[0x7d0 + 39] = 0x01; // row 23, its last column: the inverse A
		p.draw(textFrame);
		expect(cell(context.buffer, 0, 0)).toEqual(dots(A, 9, 6));
		expect(cell(context.buffer, 39, 23)).toEqual(dots(A, 1, 15));
		// An unpainted cell: the plane's 0 and 0, all black whatever its glyph
		expect(cell(context.buffer, 1, 0)).toEqual(dots(Array(8).fill(0), 0, 0));
		expect(context.buffer[40 * WIDTH]).toBe(BG);
		expect(context.buffer[(40 + 199 * 2) * WIDTH]).toBe(BG);
		paint(card, 0, 0, 12, 2);
		p.draw(textFrame);
		expect(cell(context.buffer, 0, 0)).toEqual(dots(A, 12, 2));
	});

	it("FILL colours a block of text: the plane a rect of the surface", () => {
		const fill = (x: number, w: number, colour: number) => [
			VideoCardCmd.FILL,
			...[x, 787 + 2, w, 3].flatMap((v) => [v & 0xff, v >> 8]),
			colour,
		];
		const {
			context,
			picture: p,
			go,
			nextVbl,
		} = setup([
			...fill(5, 10, 14),
			...fill(COLOUR_PLANE_BG + 5, 10, 3),
			...colours(VideoCardColours.ON),
			VideoCardCmd.END,
		]);
		go();
		nextVbl();
		context.ram[0x500 + 5] = 0xc1; // row 2, col 5
		context.ram[0x500 + 15] = 0xc1; // col 15: past the block
		p.draw(textFrame);
		expect(cell(context.buffer, 5, 2)).toEqual(dots(A, 14, 3));
		expect(cell(context.buffer, 15, 2)).toEqual(dots(A, 0, 0));
	});

	it("80 columns: a cell's colours at its column, 0-79", () => {
		const { card, context, picture: p, go, nextVbl } = setup([...colours(VideoCardColours.ON), VideoCardCmd.END]);
		go();
		nextVbl();
		paint(card, 0, 0, 9, 6);
		paint(card, 0, 79, 12, 2);
		context.ram[0x10400] = 0xc1; // col 0: aux
		context.ram[0x400 + 39] = 0xc1; // col 79: main
		p.draw({ ...textFrame, is80Col: true });
		expect(cell(context.buffer, 0, 0, 80)).toEqual(dots(A, 9, 6));
		expect(cell(context.buffer, 79, 0, 80)).toEqual(dots(A, 12, 2));
	});

	it("RESET: the //e's colours; a save state: the plane shown and the one set; one from before: the //e's", () => {
		const { card, go, nextVbl } = setup([...colours(VideoCardColours.ON), VideoCardCmd.END]);
		go();
		nextVbl();
		card.setColours(0x100);
		const state = card.snapshot();
		card.reset();
		expect(card.coloursAddress).toBeUndefined();
		nextVbl();
		expect(card.coloursAddress).toBeUndefined();
		card.restoreSnapshot(state);
		expect(card.coloursAddress).toBe(PLANE);
		nextVbl();
		expect(card.coloursAddress).toBe(0x100);

		const { colours: _, ...old } = state;
		card.restoreSnapshot(old);
		expect(card.coloursAddress).toBeUndefined();
	});

	it("its panel: the plane's address", () => {
		const { card, go, nextVbl } = setup([...colours(VideoCardColours.ON), VideoCardCmd.END]);
		expect(card.info().colours).toBeUndefined();
		go();
		nextVbl();
		expect(card.info().colours).toBe(PLANE);
	});
});

describe("VideoCard: its console", () => {
	const LIST = 0x6000;
	const PLANE = CONSOLE_PLANE;
	function setup(list: number[] = [VideoCardCmd.END]) {
		const memory = new Uint8Array(0x10000);
		memory.set(list, LIST);
		const bus = {
			read: vi.fn((address: number) => memory[address]!),
			tick: vi.fn(),
			updateIrq: vi.fn(),
			col80: false,
		};
		const card = new VideoCard(4, bus);
		const go = () => {
			card.writeIo(VideoCardReg.CMD_LO, LIST & 0xff);
			card.writeIo(VideoCardReg.CMD_HI, LIST >> 8);
			card.writeIo(VideoCardReg.GO, 0);
		};
		return { card, bus, memory, go };
	}
	const colours = (flags: number, address = PLANE) => [
		VideoCardCmd.COLOURS,
		flags,
		address & 0xff,
		(address >> 8) & 0xff,
		address >> 16,
		VideoCardCmd.END,
	];
	const cellAt = (card: VideoCard, row: number, col: number) => {
		const at = PLANE + row * BITMAP_WIDTH + col;
		return [card.vram[at], card.vram[at + COLOUR_PLANE_BG]];
	};
	/** The CPU's access to a text page byte, as the bus reports it */
	const read = (card: VideoCard, address: number, value: number, aux = false) =>
		card.textAccess(address, value, aux, false);
	const write = (card: VideoCard, address: number, value: number, aux = false) =>
		card.textAccess(address, value, aux, true);

	it("its plane: the 24 rows just above the fonts' 64, the VRAM's last", () => {
		expect(PLANE).toBe(731 * 320);
	});

	it("the colour codes: Ctrl-F / Ctrl-B, then a hex digit (either case, bit 7 or not); another character dropped", () => {
		const state = initialConsole();
		const send = (...chars: number[]) => chars.map((char) => consoleChar(state, char));
		expect(send(CONSOLE_FG, 0x61, 0x82, 0xb7)).toEqual([true, true, true, true]); // a, 7
		expect([state.fg, state.bg]).toEqual([10, 7]);
		expect(send(0x86, 0xc7, 0xc1)).toEqual([true, false, false]); // G: not a digit, printed
		expect([state.fg, state.pending]).toEqual([10, 0]);
		expect(send(0x8d, 0xa0)).toEqual([false, false]);
	});

	it("the cursor code: Ctrl-C, its flags (a hex digit, 0-7), its glyph (any character); else dropped", () => {
		const state = initialConsole();
		const send = (...chars: number[]) => chars.map((char) => consoleChar(state, char));
		expect(send(CONSOLE_CURSOR | 0x80, 0xb1, 0xdf)).toEqual([true, true, true]); // 1, _
		expect([state.cursorFlags, state.cursorGlyph, state.pending]).toEqual([VideoCardCursor.OVERLAY, 0xdf, 0]);
		expect(send(CONSOLE_CURSOR, 0x30, CONSOLE_FG)).toEqual([true, true, true]); // its glyph, even a code
		expect([state.cursorFlags, state.cursorGlyph]).toEqual([0, CONSOLE_FG]);
		expect(send(CONSOLE_CURSOR, 0xb8, 0xc1)).toEqual([true, false, false]); // 8: not a flag, printed
		expect(send(CONSOLE_CURSOR, 0xc7)).toEqual([true, false]);
		expect([state.cursorFlags, state.cursorGlyph, state.pending]).toEqual([0, CONSOLE_FG, 0]);
	});

	it("CURSOR: its glyph, flags and frames, at once; unknown flags, no frames blinking are errors", () => {
		const { card, memory, go } = setup();
		const cursor = (glyph: number, flags: number, frames: number) =>
			memory.set([VideoCardCmd.CURSOR, glyph, flags, frames, VideoCardCmd.END], LIST);
		cursor(0xdf, VideoCardCursor.STEADY, 8); // not the power on's: checkerboard, in place, 16
		go();
		expect(card.status).toBe(0);
		expect(card.console).toMatchObject({
			cursorGlyph: 0xdf,
			cursorFlags: VideoCardCursor.STEADY,
			cursorFrames: 8,
		});
		for (const [flags, frames, error] of [
			[0x08, 8, VideoCardError.CURSOR.FLAGS],
			[0, 0, VideoCardError.CURSOR.FRAMES],
			[VideoCardCursor.STEADY, 0, 0],
			[VideoCardCursor.HIDDEN, 0, 0],
		] as const) {
			cursor(0xff, flags, frames);
			go();
			expect(card.status).toBe(error ? STATUS_ERROR | error : 0);
		}
		expect(card.console.cursorFrames).toBe(8);
	});

	it("COLOURS TRACK: the text page watched at once (the plane set, not yet shown); without ON, not", () => {
		const { card, memory, go } = setup(colours(VideoCardColours.ON | VideoCardColours.TRACK));
		go();
		expect([card.status, card.watchingText, card.coloursAddress]).toEqual([0, true, undefined]);
		memory.set(colours(VideoCardColours.ON), LIST);
		go();
		expect(card.watchingText).toBe(false);
		memory.set(colours(VideoCardColours.TRACK), LIST);
		go();
		expect([card.status, card.watchingText]).toEqual([0, false]);
		memory.set(colours(0x04), LIST);
		go();
		expect(card.status).toBe(STATUS_ERROR | VideoCardError.COLOURS.FLAGS);
	});

	it("a write takes the pen's colours; a screen hole is no cell", () => {
		const { card } = setup();
		card.setColours(PLANE, true);
		Object.assign(card.console, { fg: 9, bg: 6 });
		write(card, 0x400, 0xc1);
		write(card, 0x7d0 + 39, 0xc1); // row 23, col 39
		write(card, 0x478, 0xc1); // a hole
		expect([cellAt(card, 0, 0), cellAt(card, 23, 39)]).toEqual([
			[9, 6],
			[9, 6],
		]);
	});

	it("a write of the character just read from another cell copies its colours (a scroll); a different one, the pen's", () => {
		const { card } = setup();
		card.setColours(PLANE, true);
		Object.assign(card.console, { fg: 9, bg: 6 });
		write(card, 0x480, 0xc1); // row 1
		Object.assign(card.console, { fg: 15, bg: 0 });
		read(card, 0x480, 0xc1);
		write(card, 0x47b, 0xc1); // a hole between: no cell, the read kept
		write(card, 0x400, 0xc1); // row 0: copied
		expect(cellAt(card, 0, 0)).toEqual([9, 6]);
		read(card, 0x480, 0xc1);
		write(card, 0x401, 0xc2); // another character: the pen's
		expect(cellAt(card, 0, 1)).toEqual([15, 0]);
		write(card, 0x402, 0xc1); // nothing read just before: the pen's
		expect(cellAt(card, 0, 2)).toEqual([15, 0]);
	});

	it("a write to the cell just read keeps its colours (the cursor's blink, a character picked and printed back)", () => {
		const { card } = setup();
		card.setColours(PLANE, true);
		Object.assign(card.console, { fg: 9, bg: 6 });
		write(card, 0x400, 0xc1);
		Object.assign(card.console, { fg: 15, bg: 0 });
		read(card, 0x400, 0xc1);
		write(card, 0x400, 0x01); // inverted
		expect(cellAt(card, 0, 0)).toEqual([9, 6]);
	});

	it("CURSOR_ON forgets the read: the firmware's, of the cell under the cursor, is no character copied", () => {
		const { card } = setup();
		card.setColours(PLANE, true);
		Object.assign(card.console, { fg: 15, bg: 6 });
		write(card, 0x400, 0xa0); // the cursor's cell, a space on blue
		Object.assign(card.console, { fg: 13, bg: 0 });
		read(card, 0x400, 0xa0); // LDA (BASL),Y
		card.writeRom(VIDEOCARD_CURSOR_ON_OFFSET, 0xa0);
		write(card, 0x480, 0xa0); // a key later, a space printed elsewhere: the pen's
		write(card, 0x400, 0xa0); // or in that cell
		expect([cellAt(card, 1, 0), cellAt(card, 0, 0)]).toEqual([
			[13, 0],
			[13, 0],
		]);
	});

	it("80 columns: aux the even columns, main the odd ones; 40, aux not shown", () => {
		const { card, bus } = setup();
		card.setColours(PLANE, true);
		card.console.fg = 4;
		write(card, 0x400, 0xc1, true);
		expect(cellAt(card, 0, 0)[0]).toBe(0);
		bus.col80 = true;
		write(card, 0x401, 0xc1, true);
		card.console.fg = 5;
		write(card, 0x401, 0xc1, false);
		expect([cellAt(card, 0, 2)[0], cellAt(card, 0, 3)[0]]).toEqual([4, 5]);
	});

	it("RESET: not watched, the pen back; a save state: the console", () => {
		const { card } = setup();
		card.setColours(PLANE, true);
		Object.assign(card.console, { fg: 9, bg: 6, pending: CONSOLE_FG, cursor: 0x405, cursorGlyph: 0xdf });
		const state = card.snapshot();
		card.reset();
		expect(card.console).toEqual(initialConsole());
		expect(card.watchingText).toBe(false);
		card.restoreSnapshot(state);
		expect(card.console).toMatchObject({ fg: 9, bg: 6, pending: CONSOLE_FG, tracking: true, cursor: 0x405 });
		expect(card.console.cursorGlyph).toBe(0xdf);
		const { console: _, ...old } = state;
		card.restoreSnapshot(old);
		expect(card.console.tracking).toBe(false);
	});

	it("its panel: the pen, tracking", () => {
		const { card } = setup();
		card.setColours(PLANE, true);
		card.console.fg = 3;
		expect(card.info().console).toMatchObject({ fg: 3, tracking: true });
	});
});
