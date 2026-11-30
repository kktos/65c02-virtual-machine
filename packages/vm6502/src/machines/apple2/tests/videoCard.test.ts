// The //e's monitor plugged into a video card: AppleVideo shows the card's picture (ISlotCard.createPicture),
// the card drawing the //e's modes with the motherboard's picture, the border around whatever size it has.
// And the video card itself (VideoCard): the motherboard's picture, its slot in the debug bar, its own
// 320x200x8 mode and palette, its video test.

import { beforeAll, describe, expect, it, vi } from "vitest";
import type { IBus } from "@/types/bus.interface";
import type { Dict } from "@/types/dict.type";
import { MEMORY_OFFSET, REG_BORDERCOLOR_OFFSET } from "@/virtualmachine/cpu/shared-memory";
import type { ISlotCard } from "../slots/slotcard.interface";
import { RAM_OFFSET } from "../shared-memory.consts";
import { BITMAP_WIDTH, VideoCard, VideoCardMode } from "../slots/videocard/video.card";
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
	const palettes = () => postMessage.mock.calls.filter(([m]) => m.type === "setPalette").length;
	return { video, screen, postMessage, viewRects, palettes, picture: () => picture!, context: () => context! };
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
		};
		return { card, context, picture: card.createPicture(motherboard, context) };
	}
	const at = (buffer: Uint8Array, x: number, y: number) => buffer[y * WIDTH + x];
	const vramAt = (card: VideoCard, x: number, y: number) => card.vram[y * BITMAP_WIDTH + x];

	it("shows the motherboard's picture", () => {
		const p = picture();
		p.draw(frame as AppleFrame);
		expect(motherboard.draw).toHaveBeenCalledWith(frame);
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

describe("AppleVideo with a VideoCard in 320x200x8", () => {
	function setupCard() {
		const postMessage = vi.fn();
		const registers = new DataView(new ArrayBuffer(MEMORY_OFFSET));
		registers.setUint8(REG_BORDERCOLOR_OFFSET, BORDER);
		const screen = new Uint8Array(WIDTH * HEIGHT);
		const card = new VideoCard(3);
		const video = new AppleVideo(
			{ postMessage } as unknown as Worker,
			screen,
			WIDTH,
			HEIGHT,
			registers,
			new Uint8Array(RAM_OFFSET + 0x20000),
			undefined,
			{ videoCards: [card] } as unknown as IBus,
		);
		video.setMonitor(3);
		const lastPalette = () =>
			postMessage.mock.calls.filter(([m]) => m.type === "setPalette").at(-1)?.[0].colors as Uint8Array;
		return { video, screen, card, lastPalette };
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
