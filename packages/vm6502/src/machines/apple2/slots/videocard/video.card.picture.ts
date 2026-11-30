import type { Dict } from "@/types/dict.type";
import type { AppleFrame, ApplePicture, PictureContext } from "../../video/picture";
import { runVideoCardTest } from "./video.card.tester";
import type { VideoCard } from "./video.card";
import { BITMAP_HEIGHT, BITMAP_WIDTH, VideoCardMode } from "./video.card.modes";

/** Its debug options (videocard.debug.conf.ts) */
interface VideoCardOverrides {
	videoCardShowOutput?: boolean;
	videoCardTest?: string;
}

/** A bitmap pixel is 2x2 buffer pixels: 320x200 shows as 640x400, about the size of the //e's 560x384 */
const SCALE = 2;
const BITMAP_VIEW_WIDTH = BITMAP_WIDTH * SCALE;
const BITMAP_VIEW_HEIGHT = BITMAP_HEIGHT * SCALE;

/** The video card's output: the //e's modes, drawn by the motherboard's picture, or its own 320x200x8. */
export class VideoCardPicture implements ApplePicture {
	private showOutput = true;
	// The test last asked for: a test runs once, when chosen (not again at every option change)
	private test = "";

	constructor(
		private readonly card: VideoCard,
		private readonly motherboard: ApplePicture,
		private readonly context: PictureContext,
	) {}

	private get isBitmap() {
		return this.card.mode === VideoCardMode.BITMAP_320X200X8;
	}

	get width() {
		return this.isBitmap ? BITMAP_VIEW_WIDTH : this.motherboard.width;
	}

	get height() {
		return this.isBitmap ? BITMAP_VIEW_HEIGHT : this.motherboard.height;
	}

	/** In 320x200x8, its 256 colours are the monitor's */
	get palette() {
		return this.isBitmap ? this.card.palette : undefined;
	}

	draw(frame: AppleFrame) {
		if (!this.isBitmap) {
			this.motherboard.draw(frame);
			return;
		}
		if (this.card.paletteDirty) {
			this.card.paletteDirty = false;
			this.context.paletteChanged();
		}
		this.drawBitmap();
	}

	/** Each VRAM byte, a palette index, is a 2x2 block; the picture centred in the buffer */
	private drawBitmap() {
		const { buffer, width, height } = this.context;
		const vram = this.card.vram;
		const left = Math.floor((width - BITMAP_VIEW_WIDTH) / 2);
		const top = Math.floor((height - BITMAP_VIEW_HEIGHT) / 2);
		for (let y = 0; y < BITMAP_HEIGHT; y++) {
			const src = y * BITMAP_WIDTH;
			const dst = (top + y * SCALE) * width + left;
			for (let x = 0; x < BITMAP_WIDTH; x++) {
				const color = vram[src + x]!;
				buffer[dst + x * SCALE] = color;
				buffer[dst + x * SCALE + 1] = color;
			}
			buffer.copyWithin(dst + width, dst, dst + BITMAP_VIEW_WIDTH);
		}
	}

	/** The mode, the slot first: it tells which output the monitor shows */
	describe(frame: AppleFrame) {
		const mode = this.isBitmap ? `${BITMAP_WIDTH}x${BITMAP_HEIGHT}x8` : this.motherboard.describe(frame);
		return this.showOutput ? `S${this.card.slot} ${mode}` : mode;
	}

	/** The //e's memory in its modes; nothing yet in 320x200x8 (the VRAM is not in the 6502's address space) */
	screenToAddress(x: number, y: number) {
		return this.isBitmap ? undefined : this.motherboard.screenToAddress?.(x, y);
	}

	setDebugOverrides(overrides: Dict) {
		const { videoCardShowOutput, videoCardTest } = overrides as VideoCardOverrides;
		this.showOutput = videoCardShowOutput ?? true;
		const test = videoCardTest ?? "";
		if (test === this.test) return;
		this.test = test;
		if (test) runVideoCardTest(this.card, test);
	}
}
