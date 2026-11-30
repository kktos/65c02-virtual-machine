import type { Dict } from "@/types/dict.type";
import type { AppleFrame, ApplePicture } from "../../video/picture";

/** Its debug options (videocard.debug.conf.ts) */
interface VideoCardOverrides {
	videoCardShowOutput?: boolean;
}

/** The video card's output: the //e's modes, drawn by the motherboard's picture. */
export class VideoCardPicture implements ApplePicture {
	private showOutput = true;

	constructor(
		private readonly slot: number,
		private readonly motherboard: ApplePicture,
	) {}

	get width() {
		return this.motherboard.width;
	}

	get height() {
		return this.motherboard.height;
	}

	draw(frame: AppleFrame) {
		this.motherboard.draw(frame);
	}

	/** The motherboard's, the slot first: the same picture, so it tells which output the monitor shows */
	describe(frame: AppleFrame) {
		const mode = this.motherboard.describe(frame);
		return this.showOutput ? `S${this.slot} ${mode}` : mode;
	}

	screenToAddress(x: number, y: number) {
		return this.motherboard.screenToAddress?.(x, y);
	}

	setDebugOverrides(overrides: Dict) {
		this.showOutput = (overrides as VideoCardOverrides).videoCardShowOutput ?? true;
	}
}
