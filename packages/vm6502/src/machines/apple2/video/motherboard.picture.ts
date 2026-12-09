import type { ScreenLocation } from "@/types/video.interface";
import { NATIVE_VIEW_HEIGHT, NATIVE_VIEW_WIDTH } from "./constants";
import { LowGrRenderer } from "./gr";
import { HGRRenderer } from "./hgr";
import type { AppleFrame, ApplePicture } from "./picture";
import { type AppleDisplayMode, appleScreenToAddress } from "./screen.locate";
import { TextRenderer } from "./text";

// Weight of the latest frame in the text render time shown in the debug bar (moving average)
const TEXT_TIME_SMOOTHING = 0.05;

export type TextRendererKind = "BITMAP" | "FONT";

/** The //e's own video output: TEXT 40/80, GR, DGR, HGR, DHGR, mixed or not. 560x384. */
export class MotherboardPicture implements ApplePicture {
	public readonly width = NATIVE_VIEW_WIDTH;
	public readonly height = NATIVE_VIEW_HEIGHT;
	/** A line is 2 buffer rows: 560x192 (40 columns, GR, HGR are 280 wide, their pixels doubled) */
	public readonly resolution = { width: NATIVE_VIEW_WIDTH, height: NATIVE_VIEW_HEIGHT / 2 };

	private textRenderer: TextRenderer;
	private lowGrRenderer: LowGrRenderer;
	private hgrRenderer: HGRRenderer;

	// The mode the last frame was drawn in, for screenToAddress
	private frameMode: AppleDisplayMode | null = null;

	private renderText40!: (
		startRow: number,
		isPage2: boolean,
		bgIdx: number,
		fgIdx: number,
		isAltCharset: boolean,
	) => void;
	private renderText80!: (startRow: number, bgIdx: number, fgIdx: number, isAltCharset: boolean) => void;

	// Time spent drawing the text (ms per frame, moving average), shown in the debug bar to compare
	// the text renderers. Reset when the renderer changes.
	private textRenderMs = 0;
	private textRendererTag = "";

	/** `ram`: from $0000 of main memory (aux at $10000); `buffer`: `bufferWidth` x `bufferHeight`, the picture centred in it. */
	constructor(ram: Uint8Array, buffer: Uint8Array, bufferWidth: number, bufferHeight: number, payload?: unknown) {
		this.textRenderer = new TextRenderer(ram, buffer, bufferWidth, bufferHeight, payload);
		this.lowGrRenderer = new LowGrRenderer(ram, buffer, bufferWidth, bufferHeight);
		this.hgrRenderer = new HGRRenderer(ram, buffer, bufferWidth, bufferHeight);
		this.setTextRenderer("BITMAP");
	}

	/** The worker's fonts are in: the FONT text renderer can draw (see TextRenderer.setFontsReady). */
	public setFontsReady() {
		this.textRenderer.setFontsReady();
	}

	public resize(width: number, height: number) {
		this.textRenderer.resize(width, height);
		this.lowGrRenderer.resize(width, height);
	}

	public setTextRenderer(kind: TextRendererKind) {
		const tag = kind === "FONT" ? "FNT" : "BMP";
		if (tag === this.textRendererTag) return;
		this.textRendererTag = tag;
		this.textRenderMs = 0;

		const text = this.textRenderer;
		if (kind === "FONT") {
			this.renderText40 = text.render40WithFont.bind(text);
			this.renderText80 = text.render80WithFont.bind(text);
		} else {
			this.renderText40 = text.render40Bitmap.bind(text);
			this.renderText80 = text.render80Bitmap.bind(text);
		}
	}

	private drawText(startRow: number, frame: AppleFrame) {
		const { is80Col, isPage2, bgIdx, fgIdx, isAltCharset } = frame;
		const start = performance.now();
		if (is80Col) this.renderText80(startRow, bgIdx, fgIdx, isAltCharset);
		else this.renderText40(startRow, isPage2, bgIdx, fgIdx, isAltCharset);
		const elapsed = performance.now() - start;
		this.textRenderMs =
			this.textRenderMs === 0 ? elapsed : this.textRenderMs + (elapsed - this.textRenderMs) * TEXT_TIME_SMOOTHING;
	}

	public draw(frame: AppleFrame) {
		this.textRenderer.tick();

		const { isText, isHgr, isMixed, is80Col, isPage2, isDblRes } = frame;
		this.frameMode = { isText, isHgr, isMixed, is80Col, isPage2, isDblRes };

		if (isText) {
			this.drawText(0, frame);
			return;
		}
		if (isHgr)
			this.hgrRenderer.render(isMixed, isPage2, isDblRes && is80Col, frame.isMonochrome, frame.video7Register);
		else this.lowGrRenderer.render(isMixed, isPage2, isDblRes, frame.isMonochrome);
		if (isMixed) this.drawText(20, frame);
	}

	public describe(frame: AppleFrame) {
		const { isText, isHgr, isMixed, is80Col, isPage2, isDblRes } = frame;
		// With some text on screen: the text renderer and its time per frame
		const textTime =
			isText || isMixed ? ` ${this.textRendererTag} ${this.textRenderMs.toFixed(2).padStart(5)}` : "";
		return `${isText ? "TEXT" : isHgr ? " HGR" : "  GR"} ${is80Col ? "80" : "40"} ${isMixed ? "MIXED" : " FULL"} ${isPage2 ? "P2" : "P1"}${isDblRes ? " DBL" : ""}${textTime}`;
	}

	public screenToAddress(x: number, y: number): ScreenLocation | undefined {
		return this.frameMode ? appleScreenToAddress(this.frameMode, x, y) : undefined;
	}
}
