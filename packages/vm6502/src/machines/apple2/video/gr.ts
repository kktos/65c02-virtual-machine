import { NATIVE_VIEW_HEIGHT, NATIVE_VIEW_WIDTH, textScreenLineOffsets } from "./constants";
import { drawDotLine } from "./hgr";

const GR_WIDTH = 40;
const GR_LINES = 48;
const GR_MIXED_LINES = 40;
const AUX_BANK_OFFSET = 0x10000;

export class LowGrRenderer {
	public offsetX = 0;
	public offsetY = 0;
	private scaleX = 1;
	private scaleY = 1;
	private bufferWidth: number;
	private bufferHeight: number;

	constructor(
		private ram: Uint8Array,
		private buffer: Uint8Array,
		targetWidth: number,
		targetHeight: number,
	) {
		this.bufferWidth = targetWidth;
		this.bufferHeight = targetHeight;
		this.resize(targetWidth, targetHeight);
	}

	public resize(_width: number, _height: number) {
		this.scaleX = NATIVE_VIEW_WIDTH / GR_WIDTH;
		this.scaleY = NATIVE_VIEW_HEIGHT / GR_LINES;
		this.offsetX = Math.floor((this.bufferWidth - NATIVE_VIEW_WIDTH) / 2);
		this.offsetY = Math.floor((this.bufferHeight - NATIVE_VIEW_HEIGHT) / 2);
	}

	public render(isMixed: boolean, isPage2: boolean, isDblRes: boolean, isMonochrome = false): void {
		const pageOffset = isPage2 ? 0x400 : 0;
		const endLine = isMixed ? GR_MIXED_LINES : GR_LINES;
		if (isMonochrome) {
			this.renderMono(endLine, pageOffset, isDblRes);
			return;
		}

		for (let y = 0; y < endLine; y++) {
			const textRow = y >> 1;
			const isBottom = (y & 1) !== 0;
			const lineBase = (textScreenLineOffsets[textRow] ?? 0) + pageOffset;

			const startY = Math.floor(this.offsetY + y * this.scaleY);
			const endY = Math.floor(this.offsetY + (y + 1) * this.scaleY);

			if (isDblRes) {
				const blockWidth = this.scaleX / 2;
				for (let i = 0; i < GR_WIDTH; i++) {
					// Double GR: Even cols from Aux, Odd cols from Main
					// Aux (Even column i*2)
					const valAux = this.ram[AUX_BANK_OFFSET + lineBase + i] ?? 0;
					const colorAux = isBottom ? valAux >> 4 : valAux & 0x0f;
					this.drawBlock(i * 2, startY, endY, blockWidth, colorAux);

					// Main (Odd column i*2 + 1)
					const valMain = this.ram[lineBase + i] ?? 0;
					const colorMain = isBottom ? valMain >> 4 : valMain & 0x0f;
					this.drawBlock(i * 2 + 1, startY, endY, blockWidth, colorMain);
				}
			} else {
				const blockWidth = this.scaleX;
				for (let i = 0; i < GR_WIDTH; i++) {
					// Standard GR
					const val = this.ram[lineBase + i] ?? 0;
					const color = isBottom ? val >> 4 : val & 0x0f;
					this.drawBlock(i, startY, endY, blockWidth, color);
				}
			}
		}
	}

	// A line's dots
	private dots = new Uint8Array(560);

	/**
	 * GR on a monochrome monitor: a block shows its colour's 4 bits over and over, a bit per dot, as a colour monitor
	 * turns them into its colour (the bit of dot x is x mod 4, so a colour is the same pattern in every column). DGR:
	 * 7 dots per block, aux then main.
	 */
	private renderMono(endLine: number, pageOffset: number, isDblRes: boolean) {
		const dots = this.dots;
		const blockDots = isDblRes ? 7 : 14;
		for (let y = 0; y < endLine; y++) {
			const shift = y & 1 ? 4 : 0;
			const lineBase = (textScreenLineOffsets[y >> 1] ?? 0) + pageOffset;
			for (let block = 0; block < dots.length / blockDots; block++) {
				const col = isDblRes ? block >> 1 : block;
				const isAux = isDblRes && (block & 1) === 0;
				const color = ((this.ram[(isAux ? AUX_BANK_OFFSET : 0) + lineBase + col] ?? 0) >> shift) & 0x0f;
				const start = block * blockDots;
				for (let x = start; x < start + blockDots; x++) dots[x] = (color >> (x & 3)) & 1;
			}
			drawDotLine(this.buffer, this.bufferWidth, this.offsetX, this.offsetY, y, this.scaleY, dots);
		}
	}

	private drawBlock(colIndex: number, startY: number, endY: number, width: number, colorIdx: number) {
		const startX = Math.floor(this.offsetX + colIndex * width);
		const endX = Math.floor(this.offsetX + (colIndex + 1) * width);

		for (let dy = startY; dy < endY; dy++) {
			const rowOffset = dy * this.bufferWidth;
			for (let dx = startX; dx < endX; dx++) this.buffer[rowOffset + dx] = colorIdx;
		}
	}
}
