import type { IBus } from "@/types/bus.interface";
import type { Dict } from "@/types/dict.type";
import type { ScreenLocation, Video } from "@/types/video.interface";
import {
	MACHINE_STATE_OFFSET1,
	MACHINE_STATE_OFFSET2,
	MACHINE_STATE_OFFSET3,
	REG_BORDERCOLOR_OFFSET,
	REG_TBCOLOR_OFFSET,
} from "@/virtualmachine/cpu/shared-memory";
import type { AppleBus } from "../apple.bus";
import { RAM_OFFSET } from "../shared-memory.consts";
import { DHGRPaletteRGB, IIgsPaletteRGB } from "./constants";
import { DebugText } from "./debug/debug.text";
import { HGR_COLORS } from "./hgr";
import { MotherboardPicture } from "./motherboard.picture";
import type { AppleFrame, ApplePicture, PictureContext } from "./picture";
import { VideoTester } from "./tester/video.tester";

// Byte at MACHINE_STATE_OFFSET1
const APPLE_STORE80_MASK = 0b0000_1000;
// Machine State Flags (Byte 2 at MACHINE_STATE_OFFSET + 1)
const APPLE_80COL_MASK = 0b0000_0010;
const APPLE_ALTCHAR_MASK = 0b0000_0100;
const APPLE_TEXT_MASK = 0b0000_1000;
const APPLE_MIXED_MASK = 0b0001_0000;
const APPLE_PAGE2_MASK = 0b0010_0000;
const APPLE_HIRES_MASK = 0b0100_0000;
// Byte at MACHINE_STATE_OFFSET3
const APPLE_DBLRES_MASK = 0b0000_0001;
const APPLE_VIDEO7_REG_MASK = 0b0000_0110; // bits 1,2
const APPLE_VIDEO7_REG_SHIFT = 1;

// Palette indices 128-255 hold "colour i seen through the debug bar background" at 128 + i.
// The renderers only use indices below 128 (IIgs 0-15, HGR 17-24, DHGR 32-47).
const BLEND_BASE = 128;

// Space above and below the text in the debug bar (buffer pixels; a multiple of 2 keeps it on the Apple pixel grid)
const DEBUG_BAR_PADDING = 2;

type MonitorType = "COLOR" | "WHITE" | "GREEN" | "AMBER";

// A monochrome monitor's phosphor at full brightness: every colour is shown as its luminance in it
const PHOSPHORS: Record<Exclude<MonitorType, "COLOR">, [number, number, number]> = {
	WHITE: [0xff, 0xff, 0xff],
	GREEN: [0x33, 0xff, 0x66],
	AMBER: [0xff, 0xb0, 0x00],
};

/** The palette as a monochrome monitor shows it: each entry's luminance (Rec. 601) in the phosphor's colour */
function phosphorPalette(palette: Uint8Array, phosphor: [number, number, number]) {
	const out = new Uint8Array(palette.length);
	for (let i = 0; i < palette.length; i += 4) {
		const luma = (palette[i]! * 0.299 + palette[i + 1]! * 0.587 + palette[i + 2]! * 0.114) / 255;
		out[i] = Math.round(phosphor[0] * luma);
		out[i + 1] = Math.round(phosphor[1] * luma);
		out[i + 2] = Math.round(phosphor[2] * luma);
		out[i + 3] = palette[i + 3]!;
	}
	return out;
}

interface AppleVideoOverrides {
	videoMode?: "AUTO" | "TEXT" | "GR" | "HGR" | "DHGR";
	videoPage?: "AUTO" | "PAGE1" | "PAGE2";
	videoMixed?: "AUTO" | "MIXED" | "FULL";
	textRenderer?: "BITMAP" | "FONT";
	borderColor: number;
	textFgColor: number;
	textBgColor: number;
	mouseChars?: "AUTO" | "ON" | "OFF";
	runTest?: string;
	monitor?: MonitorType;
	wannaShowDebug?: boolean;
	dbgTextFgColor?: number;
	dbgTextBgColor?: number;
	dbgBgOpacity?: number;
	dbgFontSize?: "X1" | "X2";
	borderWidth?: number;
	borderHeight?: number;
}

/** The part of the video buffer that is shown, in buffer pixels */
export interface ViewRect {
	x: number;
	y: number;
	width: number;
	height: number;
}

/** The picture's place in the buffer, and its mode's own resolution (ApplePicture.resolution) */
export interface PictureRect extends ViewRect {
	resolution: { width: number; height: number };
}

/**
 * Loads a font in the worker's own font set (the page's @font-face rules don't reach a worker).
 * Same root-absolute `/fonts/` path as `fonts.css`, resolved against the worker's own location so
 * it works over http and https alike (a path relative to the worker would land next to its script).
 */
function loadFont(name: string): Promise<void> {
	return Promise.resolve()
		.then(() => new FontFace(name, `url(${new URL(`/fonts/${name}.ttf`, self.location.href).href})`).load())
		.then((loaded) => {
			self.fonts.add(loaded);
			console.log("AppleVideo: Loaded font", loaded.family);
		})
		.catch((e) => console.warn("Failed to load font in worker:", e));
}

function hexToRgb(hex: string): [number, number, number] {
	const r = parseInt(hex.slice(1, 3), 16);
	const g = parseInt(hex.slice(3, 5), 16);
	const b = parseInt(hex.slice(5, 7), 16);
	return [r, g, b];
}

/**
 * The //e's monitor: the border, the debug bar, the palette, the frame copied to the main thread. Inside the border,
 * the picture of the output it is plugged into (`setMonitor`): the motherboard's, or a video card's (its
 * `createPicture`, given the motherboard's picture to draw the //e's own modes with).
 */
export class AppleVideo implements Video {
	private parent: Worker;
	// Double buffering: every renderer draws into `buffer` (private), and the finished frame is
	// copied in one go into `screen`, the buffer shared with the main thread. The main thread reads
	// `screen` at its own pace, so it never sees a half-drawn frame (e.g. the picture drawn over the
	// debug bar before the bar is drawn again).
	private buffer: Uint8Array;
	private screen: Uint8Array;
	private registers: DataView;
	private ram: Uint8Array;

	private targetWidth: number;
	private targetHeight: number;

	private overrides: AppleVideoOverrides = {
		borderColor: -1,
		textFgColor: -1,
		textBgColor: -1,
	};

	/** The //e's own output */
	private motherboard: MotherboardPicture;
	/** The outputs the monitor can be plugged into: 0 the motherboard's, n the video card's in slot n */
	private outputs = new Map<number, ApplePicture>();
	/** What the monitor shows: the picture of the output it is plugged into */
	private picture: ApplePicture;
	// The picture's size as last drawn: the border is around it
	private pictureWidth: number;
	private pictureHeight: number;

	private debugText: DebugText;
	private wannaShowDebug = false;

	private palette: Uint8Array;
	private blendKey = "";
	/** The palette last sent to the main thread: the monitor's own, or the picture's (ApplePicture.palette) */
	private sentPalette: Uint8Array | undefined;
	/** The phosphor it was sent for (a monochrome monitor) */
	private sentPhosphor: [number, number, number] | undefined;

	// Visible part of the buffer. The picture is centered in the buffer, and the border options
	// can only shrink the border, so this is the picture plus the chosen border on each side.
	private viewRect: ViewRect = { x: 0, y: 0, width: 0, height: 0 };
	/** The picture's place in the buffer, as last sent with the view */
	private sentPicture: PictureRect | undefined;

	private get debugBarHeight() {
		return this.debugText.charSize + DEBUG_BAR_PADDING * 2;
	}

	private tester: VideoTester | undefined;

	// -1: none, the machine's own (as the option's default)
	private borderOverrideColorIdx = -1;
	private borderOverrideColorLatch = false;
	private borderColorIdx = 2;
	// Colour the border was last painted with: a transparent debug bar repaints it under its text
	private paintedBorderColor = 0;

	constructor(
		parent: Worker,
		mem: Uint8Array,
		width: number,
		height: number,
		registers: DataView,
		ram: Uint8Array,
		payload?: unknown,
		bus?: IBus,
	) {
		this.parent = parent;
		this.screen = mem;
		this.buffer = new Uint8Array(mem.length);
		this.registers = registers;
		this.ram = ram.subarray(RAM_OFFSET);

		this.targetWidth = width;
		this.targetHeight = height;
		this.viewRect = { x: 0, y: 0, width: width, height: height };

		// The FONT text renderer must not draw before its fonts are in: a canvas context resolves a font
		// once and keeps it, so text drawn while the font is loading would use the fallback (missing
		// glyph boxes) for good. Once they are in, redraw: the machine may be paused at reset.
		Promise.all([loadFont("PrintChar21"), loadFont("PRNumber3")]).then(() => {
			this.motherboard.setFontsReady();
			this.tick();
		});

		console.log("AppleVideo", `view w${width}h${height}`);

		this.palette = this.buildBasePalette();

		this.debugText = new DebugText(this.buffer, this.targetWidth, this.targetHeight);
		this.motherboard = new MotherboardPicture(this.ram, this.buffer, this.targetWidth, this.targetHeight, payload);

		const context: PictureContext = {
			buffer: this.buffer,
			width: this.targetWidth,
			height: this.targetHeight,
			palette: this.palette,
			paletteChanged: () => {
				this.blendKey = "";
				this.sendPalette();
			},
			ram: this.ram,
			runTest: (test) => this.tester?.run(test),
		};
		this.outputs.set(0, this.motherboard);
		for (const card of (bus as AppleBus | undefined)?.videoCards ?? []) {
			const picture = card.createPicture?.(this.motherboard, context);
			if (picture) this.outputs.set(card.slot, picture);
		}
		// Until setMonitor: the motherboard's
		this.picture = this.motherboard;
		this.pictureWidth = this.picture.width;
		this.pictureHeight = this.picture.height;
		this.sendPalette();
	}

	/** Plugs the monitor into the output of the card in slot `output` (0, or no video card there: the motherboard's) */
	public setMonitor(output: number) {
		this.picture = this.outputs.get(output) ?? this.motherboard;
		// tick() sees the size change, if any; the debug bar names the new picture's mode
		this.borderOverrideColorLatch = true;
	}

	/** The palette the monitor shows with: the picture's own, if it has one (an 8-bit mode) */
	private get shownPalette() {
		return this.picture.palette ?? this.palette;
	}

	/** The phosphor of a monochrome monitor; undefined: a colour one */
	private get phosphor() {
		const monitor = this.overrides.monitor;
		return monitor && monitor !== "COLOR" ? PHOSPHORS[monitor] : undefined;
	}

	private sendPalette() {
		this.sentPalette = this.shownPalette;
		this.sentPhosphor = this.phosphor;
		// postMessage sends a copy, so the palette can keep being updated here
		const colors = this.sentPhosphor ? phosphorPalette(this.sentPalette, this.sentPhosphor) : this.sentPalette;
		this.parent.postMessage({ type: "setPalette", colors });
	}

	/**
	 * Fills the blend range: entry BLEND_BASE + i is base colour i mixed with the debug bar background
	 * at the given opacity (0-1). Sent to the main thread only when the mix changes.
	 */
	private updateBlendPalette(bgIdx: number, opacity: number) {
		const key = `${bgIdx}:${opacity}`;
		if (key === this.blendKey) return;
		this.blendKey = key;

		const p = this.palette;
		const bgR = p[bgIdx * 4]!;
		const bgG = p[bgIdx * 4 + 1]!;
		const bgB = p[bgIdx * 4 + 2]!;
		for (let i = 0; i < BLEND_BASE; i++) {
			const src = i * 4;
			const dst = (BLEND_BASE + i) * 4;
			p[dst] = Math.round(p[src]! * (1 - opacity) + bgR * opacity);
			p[dst + 1] = Math.round(p[src + 1]! * (1 - opacity) + bgG * opacity);
			p[dst + 2] = Math.round(p[src + 2]! * (1 - opacity) + bgB * opacity);
			p[dst + 3] = 0xff;
		}
		this.sendPalette();
	}

	private buildBasePalette() {
		const palette = new Uint8Array(256 * 4);
		// IIgs 16-color palette
		for (let i = 0; i < 16; i++) {
			palette[i * 4 + 0] = IIgsPaletteRGB[i]![0];
			palette[i * 4 + 1] = IIgsPaletteRGB[i]![1];
			palette[i * 4 + 2] = IIgsPaletteRGB[i]![2];
			palette[i * 4 + 3] = 0xff;
		}

		// HGR color palette
		for (let i = 17; i < 17 + 8; i++) {
			palette[i * 4 + 0] = HGR_COLORS[i - 17]![0];
			palette[i * 4 + 1] = HGR_COLORS[i - 17]![1];
			palette[i * 4 + 2] = HGR_COLORS[i - 17]![2];
			palette[i * 4 + 3] = 0xff;
		}

		// DHGR color palette (Indices 32-47)
		for (let i = 0; i < 16; i++) {
			const rgb = hexToRgb(DHGRPaletteRGB[i]!);
			const idx = 32 + i;
			palette[idx * 4 + 0] = rgb[0];
			palette[idx * 4 + 1] = rgb[1];
			palette[idx * 4 + 2] = rgb[2];
			palette[idx * 4 + 3] = 0xff;
		}
		return palette;
	}

	public setupTests(bus: AppleBus) {
		this.tester = new VideoTester(bus, this);
	}

	public setDebugOverrides(overrides: Dict) {
		this.overrides = overrides as unknown as AppleVideoOverrides;

		if (this.borderOverrideColorIdx !== this.overrides.borderColor) {
			this.borderOverrideColorIdx = this.overrides.borderColor;
			this.borderOverrideColorLatch = true;
		}

		if (this.overrides.wannaShowDebug !== this.wannaShowDebug) {
			this.wannaShowDebug = !!this.overrides.wannaShowDebug;
			this.borderOverrideColorLatch = true;
		}

		this.motherboard.setTextRenderer(this.overrides.textRenderer === "FONT" ? "FONT" : "BITMAP");
		this.updateViewRect();

		// x2 (default) keeps the text on the Apple pixel grid; x1 is smaller but uneven when stretched
		const fontScale = this.overrides.dbgFontSize === "X1" ? 1 : 2;
		if (fontScale !== this.debugText.fontScale) {
			this.debugText.setScale(fontScale);
			// The bar changes height: repaint the border over the old one
			this.borderOverrideColorLatch = true;
		}

		const dbgBg = this.overrides.dbgTextBgColor ?? -1;
		if (dbgBg >= 0 && this.dbgBgOpacity < 1) this.updateBlendPalette(dbgBg, this.dbgBgOpacity);
		// Another monitor: its phosphor
		if (this.phosphor !== this.sentPhosphor) this.sendPalette();

		// The video cards' own options (SlotCardType.debug) are in the same category
		for (const picture of this.outputs.values())
			if (picture !== this.motherboard) picture.setDebugOverrides?.(overrides);

		if (this.overrides.runTest && this.tester) {
			console.log("runTest", this.overrides.runTest);
			this.tester.run(this.overrides.runTest);
			return;
		}
		// Seen at once, the machine paused or not (a video card's test, a colour…)
		this.tick();
	}

	/** Debug bar background opacity, 0-1 (the option is a percentage; unset means opaque) */
	private get dbgBgOpacity() {
		const pct = this.overrides.dbgBgOpacity;
		if (pct === undefined || !Number.isFinite(pct)) return 1;
		return Math.min(100, Math.max(0, Math.round(pct))) / 100;
	}

	/** Remaps the pixels of a rectangle to their "seen through the debug bar background" entries */
	private blendRect(x: number, y: number, w: number, h: number) {
		const buf = this.buffer;
		const y1 = Math.min(this.targetHeight, y + h);
		const x1 = Math.min(this.targetWidth, x + w);
		for (let row = Math.max(0, y); row < y1; row++) {
			const offset = row * this.targetWidth;
			for (let col = Math.max(0, x); col < x1; col++) {
				const v = buf[offset + col]!;
				// Already blended pixels are left alone, so a pixel can never be blended twice
				if (v < BLEND_BASE) buf[offset + col] = BLEND_BASE + v;
			}
		}
	}

	/** The picture's top-left corner in the buffer: it is centred */
	private get pictureLeft() {
		return Math.floor((this.targetWidth - this.pictureWidth) / 2);
	}

	private get pictureTop() {
		return Math.floor((this.targetHeight - this.pictureHeight) / 2);
	}

	/** Paints the border (everything around the picture) between rows fromY and toY */
	private paintBorder(color: number, fromY: number, toY: number) {
		this.paintedBorderColor = color;
		const picLeft = this.pictureLeft;
		const picTop = this.pictureTop;
		const picRight = picLeft + this.pictureWidth;
		const picBottom = picTop + this.pictureHeight;
		const y0 = Math.max(0, fromY);
		const y1 = Math.min(this.targetHeight, toY);
		if (y1 <= y0) return;

		// Rows above and below the picture: full width
		const aboveEnd = Math.min(y1, picTop);
		if (aboveEnd > y0) this.debugText.drawRect(0, y0, this.targetWidth, aboveEnd - y0, color);
		const belowStart = Math.max(y0, picBottom);
		if (y1 > belowStart) this.debugText.drawRect(0, belowStart, this.targetWidth, y1 - belowStart, color);
		// Rows beside the picture: left and right strips only
		const sideStart = Math.max(y0, picTop);
		const sideEnd = Math.min(y1, picBottom);
		if (sideEnd > sideStart) {
			this.debugText.drawRect(0, sideStart, picLeft, sideEnd - sideStart, color);
			this.debugText.drawRect(picRight, sideStart, this.targetWidth - picRight, sideEnd - sideStart, color);
		}
	}

	private updateViewRect() {
		const maxBorderX = Math.max(0, this.pictureLeft);
		const maxBorderY = Math.max(0, this.pictureTop);
		// The inputs don't enforce min/max when typing, so clamp here; unset means the full border
		const clamp = (value: number | undefined, max: number) =>
			value === undefined || !Number.isFinite(value) ? max : Math.min(max, Math.max(0, Math.round(value)));
		const borderX = clamp(this.overrides.borderWidth, maxBorderX);
		const borderY = clamp(this.overrides.borderHeight, maxBorderY);

		const rect: ViewRect = {
			x: maxBorderX - borderX,
			y: maxBorderY - borderY,
			width: this.targetWidth - (maxBorderX - borderX) * 2,
			height: this.targetHeight - (maxBorderY - borderY) * 2,
		};
		// The picture in the buffer (the view without its border): where the hover mouse maps its window
		const resolution = this.picture.resolution ?? { width: this.pictureWidth, height: this.pictureHeight };
		const picture: PictureRect = {
			x: this.pictureLeft,
			y: this.pictureTop,
			width: this.pictureWidth,
			height: this.pictureHeight,
			resolution: { width: resolution.width, height: resolution.height },
		};
		const prev = this.viewRect;
		const sameRect =
			rect.x === prev.x && rect.y === prev.y && rect.width === prev.width && rect.height === prev.height;
		const prevPicture = this.sentPicture;
		const samePicture =
			prevPicture !== undefined &&
			picture.x === prevPicture.x &&
			picture.y === prevPicture.y &&
			picture.width === prevPicture.width &&
			picture.height === prevPicture.height &&
			picture.resolution.width === prevPicture.resolution.width &&
			picture.resolution.height === prevPicture.resolution.height;
		if (sameRect && samePicture) return;

		this.viewRect = rect;
		this.sentPicture = picture;
		// The debug bar follows the top of the view: repaint the border over where it used to be
		if (!sameRect) this.borderOverrideColorLatch = true;
		this.parent.postMessage({ type: "setViewRect", rect, picture });
	}

	public screenToAddress(x: number, y: number): ScreenLocation | undefined {
		return this.picture.screenToAddress?.(x - this.pictureLeft, y - this.pictureTop);
	}

	/** The //e's video state, the debug overrides applied */
	private readFrame(): AppleFrame {
		const tbColor = this.registers.getUint8(REG_TBCOLOR_OFFSET);
		const bgIdx = this.overrides.textBgColor >= 0 ? this.overrides.textBgColor : tbColor & 0x0f;
		const fgIdx = this.overrides.textFgColor >= 0 ? this.overrides.textFgColor : tbColor >> 4;

		const stateByte2 = this.registers.getUint8(MACHINE_STATE_OFFSET2);
		let isText = (stateByte2 & APPLE_TEXT_MASK) !== 0;
		let isHgr = (stateByte2 & APPLE_HIRES_MASK) !== 0;
		let isMixed = (stateByte2 & APPLE_MIXED_MASK) !== 0;
		let is80Col = (stateByte2 & APPLE_80COL_MASK) !== 0;
		// With 80STORE, PAGE2 selects main / aux memory for the display pages: the page shown stays page 1
		const isStore80 = (this.registers.getUint8(MACHINE_STATE_OFFSET1) & APPLE_STORE80_MASK) !== 0;
		let isPage2 = (stateByte2 & APPLE_PAGE2_MASK) !== 0 && !isStore80;

		const stateByte3 = this.registers.getUint8(MACHINE_STATE_OFFSET3);
		let isDblRes = (stateByte3 & APPLE_DBLRES_MASK) !== 0;
		const video7Register = (stateByte3 & APPLE_VIDEO7_REG_MASK) >> APPLE_VIDEO7_REG_SHIFT;

		// What is shown, not the //e's switches (the VIEW command, the Video panel's Mode)
		switch (this.overrides.videoMode) {
			case "TEXT":
				isText = true;
				break;
			case "GR":
			case "HGR":
				isText = false;
				isHgr = this.overrides.videoMode === "HGR";
				isDblRes = false;
				break;
			case "DHGR":
				isText = false;
				isHgr = true;
				isDblRes = true;
				is80Col = true;
				break;
		}

		if (this.overrides.videoPage === "PAGE1") isPage2 = false;
		else if (this.overrides.videoPage === "PAGE2") isPage2 = true;

		if (this.overrides.videoMixed === "MIXED") isMixed = true;
		else if (this.overrides.videoMixed === "FULL") isMixed = false;

		const isAltCharset =
			this.overrides.mouseChars === "ON" ||
			(this.overrides.mouseChars === "OFF" ? false : (stateByte2 & APPLE_ALTCHAR_MASK) !== 0);

		return {
			isText,
			isHgr,
			isMixed,
			is80Col,
			isPage2,
			isDblRes,
			isAltCharset,
			bgIdx,
			fgIdx,
			isMonochrome: this.phosphor !== undefined,
			video7Register,
		};
	}

	public tick(_meta?: unknown) {
		const frame = this.readFrame();
		this.picture.setFrame?.(frame);
		// The picture changed size (a card's mode, the //e's text drawn by a card): the border is around it, the view
		// follows
		const { width: pictureWidth, height: pictureHeight } = this.picture;
		if (pictureWidth !== this.pictureWidth || pictureHeight !== this.pictureHeight) {
			this.pictureWidth = pictureWidth;
			this.pictureHeight = pictureHeight;
			this.borderOverrideColorLatch = true;
			this.updateViewRect();
		} else {
			// Same size, another resolution (the card's text and bitmap are both 640x400): the screenshot's size
			const resolution = this.picture.resolution;
			const sent = this.sentPicture?.resolution;
			if (resolution && sent && (resolution.width !== sent.width || resolution.height !== sent.height))
				this.updateViewRect();
		}

		let newBorderColor = -1;
		const borderIdx = this.registers.getUint8(REG_BORDERCOLOR_OFFSET) & 0x0f;

		if (this.borderColorIdx !== borderIdx) {
			newBorderColor = borderIdx;
			this.borderColorIdx = borderIdx;
		}

		if (this.borderOverrideColorLatch) {
			this.borderOverrideColorLatch = false;
			// Forced repaint (option change, debug bar toggled, view resized): without an override,
			// repaint with the machine's own border colour
			newBorderColor = this.borderOverrideColorIdx >= 0 ? this.borderOverrideColorIdx : borderIdx;
			this.borderColorIdx = borderIdx;
		}

		// The debug bar is drawn after the picture on every tick, so the border can be painted in full
		if (newBorderColor >= 0) this.paintBorder(newBorderColor, 0, this.targetHeight);

		this.picture.draw(frame);
		// The picture went to or from a palette of its own (a mode change, another output)
		if (this.shownPalette !== this.sentPalette) this.sendPalette();

		// Drawn last, at the top of the visible area: with a thin border it sits over the picture
		if (this.overrides.wannaShowDebug) {
			const top = this.viewRect.y;
			const dbgBg = this.overrides.dbgTextBgColor ?? -1;
			const dbgFg = this.overrides.dbgTextFgColor ?? -1;
			const isTransparent = dbgBg < 0;
			// The blend entries (128-255) are the monitor's palette's: none with the picture's own
			const opacity = this.picture.palette ? 1 : this.dbgBgOpacity;
			if (!isTransparent && opacity >= 1) {
				this.debugText.drawRect(0, top, this.targetWidth, this.debugBarHeight, dbgBg);
			} else {
				// Text over the border / picture. The picture is redrawn every tick but the border isn't,
				// so repaint the border part to wipe the previous text (and the previous blend).
				this.paintBorder(this.paintedBorderColor, top, top + this.debugBarHeight);
				// Translucent background: show what's under the bar through the background colour
				if (!isTransparent) this.blendRect(0, top, this.targetWidth, this.debugBarHeight);
			}
			// Unset text colour: white over a transparent bar, black over a coloured one
			const fg = dbgFg >= 0 ? dbgFg : isTransparent ? 15 : 0;
			this.debugText.drawCenteredString(top + DEBUG_BAR_PADDING, this.picture.describe(frame), fg);
		}

		this.screen.set(this.buffer);

		// if ((globalThis as any).DEBUG_VIDEO) this.handleDebugVideo();
	}
	/*
	private handleDebugVideo() {
		(globalThis as any).DEBUG_VIDEO = false;
		this.offscreenCanvas.convertToBlob().then((blob) => {
			const reader = new FileReader();
			reader.onload = () => {
				const url = reader.result as string;
				console.log("AppleVideo Canvas Snapshot:", this.offscreenCanvas.width, this.offscreenCanvas.height);
				console.log(
					"%c  ",
					`font-size: 1px; padding: ${this.offscreenCanvas.height / 2}px ${this.offscreenCanvas.width / 2}px; background: url(${url}) no-repeat; background-size: contain;`,
				);
			};
			reader.readAsDataURL(blob);
		});

		// Reconstruct image from the buffer to verify the copy process
		const width = this.targetWidth;
		const height = this.targetHeight;
		const debugCanvas = new OffscreenCanvas(width, height);
		const debugCtx = debugCanvas.getContext("2d");
		if (debugCtx) {
			const imgData = debugCtx.createImageData(width, height);
			for (let i = 0; i < width * height; i++) {
				const colorIdx = this.buffer[i];
				const rgb = IIgsPaletteRGB[colorIdx & 0x0f] || [0, 0, 0];
				imgData.data[i * 4 + 0] = rgb[0];
				imgData.data[i * 4 + 1] = rgb[1];
				imgData.data[i * 4 + 2] = rgb[2];
				imgData.data[i * 4 + 3] = 255;
			}
			debugCtx.putImageData(imgData, 0, 0);
			debugCanvas.convertToBlob().then((blob) => {
				const reader = new FileReader();
				reader.onload = () => {
					const url = reader.result as string;
					console.log("AppleVideo Buffer Snapshot:", width, height);
					console.log(
						"%c  ",
						`font-size: 1px; padding: ${height / 2}px ${width / 2}px; background: url(${url}) no-repeat; background-size: contain;`,
					);
				};
				reader.readAsDataURL(blob);
			});
		}

		// Lorem Ipsum Debug
		const padding = 2;
		const cellWidth = this.charWidth + padding * 2;
		const cellHeight = this.charHeight + padding * 2;
		const loremWidth = 40 * cellWidth;
		const loremHeight = 24 * cellHeight;

		const loremCanvas = new OffscreenCanvas(loremWidth, loremHeight);
		const loremCtx = loremCanvas.getContext("2d");

		if (loremCtx && this.charmap40 && this.metrics40) {
			// loremCtx.imageSmoothingEnabled = false;
			loremCtx.fillStyle = "black";
			loremCtx.fillRect(0, 0, loremWidth, loremHeight);

			// const text =
			// 	"Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat. Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur. Excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia deserunt mollit anim id est laborum.";

			let charIndex = 0;
			for (let y = 0; y < 24; y++) {
				for (let x = 0; x < 40; x++) {
					const charCode = (charIndex % 255) | 0x80; //text.charCodeAt(charIndex % text.length) | 0x80;
					charIndex++;

					const destX = x * cellWidth + padding;
					const destY = y * cellHeight + padding;

					const m = this.metrics40;
					const srcX = (charCode % m.cols) * m.charWidth;
					const srcY = Math.floor(charCode / m.rows) * m.charHeight;

					if (charIndex === 56)
						loremCtx.drawImage(
							this.charmap40,
							srcX,
							srcY,
							m.charWidth,
							m.charHeight,
							destX,
							destY,
							this.charWidth,
							this.charHeight,
						);
				}
			}

			loremCanvas.convertToBlob().then((blob) => {
				const reader = new FileReader();
				reader.onload = () => {
					const url = reader.result as string;
					console.log("AppleVideo Lorem Ipsum Snapshot:", loremWidth, loremHeight);
					console.log(
						"%c  ",
						`font-size: 1px; padding: ${loremHeight / 2}px ${loremWidth / 2}px; background: url(${url}) no-repeat; background-size: contain;`,
					);
				};
				reader.readAsDataURL(blob);
			});
		}
	}
*/
	public reset() {
		this.buffer.fill(0);
		this.screen.fill(0);
		// if (this.ctx) this.ctx.clearRect(0, 0, this.offscreenCanvas.width, this.offscreenCanvas.height);
	}
}
