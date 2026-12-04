import { NATIVE_VIEW_HEIGHT, NATIVE_VIEW_WIDTH } from "./constants";

const HGR_WIDTH = 280;
const HGR_LINES = 192;
const HGR_MIXED_LINES = 160;
const AUX_BANK_OFFSET = 0x10000;
// The dots in a line, as a monochrome monitor shows them (14 MHz, the width of the picture)
const DOTS_PER_LINE = 560;
// DHGR's white and black, the dots of a monochrome picture (a monochrome monitor shows them in its phosphor)
export const MONO_DOT_ON = 47;
export const MONO_DOT_OFF = 32;

// Pre-calculated line base addresses for HGR screen memory
export const HGR_LINE_ADDRS: ReadonlyArray<number> = Object.freeze([
	// Block 1: Lines 0-63
	0x2000, 0x2400, 0x2800, 0x2c00, 0x3000, 0x3400, 0x3800, 0x3c00, 0x2080, 0x2480, 0x2880, 0x2c80, 0x3080, 0x3480,
	0x3880, 0x3c80, 0x2100, 0x2500, 0x2900, 0x2d00, 0x3100, 0x3500, 0x3900, 0x3d00, 0x2180, 0x2580, 0x2980, 0x2d80,
	0x3180, 0x3580, 0x3980, 0x3d80, 0x2200, 0x2600, 0x2a00, 0x2e00, 0x3200, 0x3600, 0x3a00, 0x3e00, 0x2280, 0x2680,
	0x2a80, 0x2e80, 0x3280, 0x3680, 0x3a80, 0x3e80, 0x2300, 0x2700, 0x2b00, 0x2f00, 0x3300, 0x3700, 0x3b00, 0x3f00,
	0x2380, 0x2780, 0x2b80, 0x2f80, 0x3380, 0x3780, 0x3b80, 0x3f80,

	// Block 2: Lines 64-127
	0x2028, 0x2428, 0x2828, 0x2c28, 0x3028, 0x3428, 0x3828, 0x3c28, 0x20a8, 0x24a8, 0x28a8, 0x2ca8, 0x30a8, 0x34a8,
	0x38a8, 0x3ca8, 0x2128, 0x2528, 0x2928, 0x2d28, 0x3128, 0x3528, 0x3928, 0x3d28, 0x21a8, 0x25a8, 0x29a8, 0x2da8,
	0x31a8, 0x35a8, 0x39a8, 0x3da8, 0x2228, 0x2628, 0x2a28, 0x2e28, 0x3228, 0x3628, 0x3a28, 0x3e28, 0x22a8, 0x26a8,
	0x2aa8, 0x2ea8, 0x32a8, 0x36a8, 0x3aa8, 0x3ea8, 0x2328, 0x2728, 0x2b28, 0x2f28, 0x3328, 0x3728, 0x3b28, 0x3f28,
	0x23a8, 0x27a8, 0x2ba8, 0x2fa8, 0x33a8, 0x37a8, 0x3ba8, 0x3fa8,

	// Block 3: Lines 128-191
	0x2050, 0x2450, 0x2850, 0x2c50, 0x3050, 0x3450, 0x3850, 0x3c50, 0x20d0, 0x24d0, 0x28d0, 0x2cd0, 0x30d0, 0x34d0,
	0x38d0, 0x3cd0, 0x2150, 0x2550, 0x2950, 0x2d50, 0x3150, 0x3550, 0x3950, 0x3d50, 0x21d0, 0x25d0, 0x29d0, 0x2dd0,
	0x31d0, 0x35d0, 0x39d0, 0x3dd0, 0x2250, 0x2650, 0x2a50, 0x2e50, 0x3250, 0x3650, 0x3a50, 0x3e50, 0x22d0, 0x26d0,
	0x2ad0, 0x2ed0, 0x32d0, 0x36d0, 0x3ad0, 0x3ed0, 0x2350, 0x2750, 0x2b50, 0x2f50, 0x3350, 0x3750, 0x3b50, 0x3f50,
	0x23d0, 0x27d0, 0x2bd0, 0x2fd0, 0x33d0, 0x37d0, 0x3bd0, 0x3fd0,
]);

// HGR color palette (RGBA)
// Bit 7 controls color palette shift, bits 0-6 are pixel data
export const HGR_COLORS = [
	[0, 0, 0, 255], // Black
	[20, 245, 60, 255], // Green
	[255, 68, 253, 255], // Magenta/Purple
	[255, 255, 255, 255], // White
	[0, 0, 0, 255], // Black
	[255, 106, 60, 255], // Orange
	[20, 207, 253, 255], // Blue
	[255, 255, 255, 255], // White
];

const baseScaleX = NATIVE_VIEW_WIDTH / HGR_WIDTH;
const baseScaleY = NATIVE_VIEW_HEIGHT / HGR_LINES;

export class HGRRenderer {
	private destOffsetX: number;
	private destOffsetY: number;

	constructor(
		private ram: Uint8Array,
		private buffer: Uint8Array,
		private targetWidth: number,
		targetHeight: number,
	) {
		this.destOffsetX = (targetWidth - NATIVE_VIEW_WIDTH) / 2;
		this.destOffsetY = (targetHeight - NATIVE_VIEW_HEIGHT) / 2;
	}

	public render(
		isMixed: boolean,
		isPage2: boolean,
		isDblRes: boolean,
		isMonochromeOverride = false,
		video7Register = 0b10,
	): void {
		const baseAddr = isPage2 ? 0x2000 : 0;
		const endLine = isMixed ? HGR_MIXED_LINES : HGR_LINES;

		if (isDblRes) {
			if (isMonochromeOverride) {
				this.renderDblHGRMono(endLine, baseAddr);
				return;
			}

			switch (video7Register) {
				case 0b00: // 140x192 colours (Video-7 mode, ignores mono bit)
					this.renderDblHGR(endLine);
					break;
				case 0b01: // 160x192 colours - Not implemented, fallback to standard color
					this.renderDblHGR(endLine);
					break;
				case 0b10: // mixed 140x192 colours / 560x192 b&w (Standard Apple IIe DHGR)
					this.renderDblHGRCombined(endLine);
					break;
				case 0b11: // 560x192 b&w
					this.renderDblHGRMono(endLine);
					break;
			}
		} else if (isMonochromeOverride) {
			this.renderHGRMono(endLine, baseAddr);
		} else {
			this.renderHGR(endLine, baseAddr);
		}
	}

	// A line's dots (one over: the last dot of a delayed byte, cut at the edge)
	private dots = new Uint8Array(DOTS_PER_LINE + 1);

	/**
	 * HGR on a monochrome monitor: each bit is 2 dots, half a dot (1 dot) later when the byte's bit 7 is set, with no
	 * colour and so no fringe. Before a delayed byte, the //e holds the previous byte's last bit for that dot.
	 */
	private renderHGRMono(endLine: number, baseAddr: number) {
		const dots = this.dots;
		for (let y = 0; y < endLine; y++) {
			const lineBase = baseAddr + (HGR_LINE_ADDRS[y] ?? 0);
			let prevBit6 = 0;
			for (let byteX = 0; byteX < 40; byteX++) {
				const value = this.ram[lineBase + byteX] ?? 0;
				let dot = byteX * 14;
				if (value & 0x80) dots[dot++] = prevBit6;
				for (let bit = 0; bit < 7; bit++) {
					const isSet = (value >> bit) & 1;
					dots[dot++] = isSet;
					dots[dot++] = isSet;
				}
				prevBit6 = (value >> 6) & 1;
			}
			drawDotLine(this.buffer, this.targetWidth, this.destOffsetX, this.destOffsetY, y, baseScaleY, dots);
		}
	}

	private renderHGR(endLine: number, baseAddr: number) {
		for (let y = 0; y < endLine; y++) {
			const lineBase = baseAddr + (HGR_LINE_ADDRS[y] ?? 0);
			const startY = Math.floor(this.destOffsetY + y * baseScaleY);
			const endY = Math.floor(this.destOffsetY + (y + 1) * baseScaleY);

			for (let byteX = 0; byteX < 40; byteX++) {
				const address = lineBase + byteX;
				const value = this.ram[address] ?? 0;
				const prevValue = byteX > 0 ? (this.ram[address - 1] ?? 0) : 0;
				const nextValue = byteX < 39 ? (this.ram[address + 1] ?? 0) : 0;

				const isShifted = (value & 0x80) !== 0;

				for (let bit = 0; bit < 7; bit++) {
					const dotX = byteX * 7 + bit;
					const isSet = (value & (1 << bit)) !== 0;

					let prevSet = false;
					if (bit > 0) prevSet = (value & (1 << (bit - 1))) !== 0;
					else prevSet = (prevValue & (1 << 6)) !== 0;

					let nextSet = false;
					if (bit < 6) nextSet = (value & (1 << (bit + 1))) !== 0;
					else nextSet = (nextValue & 1) !== 0;

					let colorIndex = 0; // Default Black

					// Determine the "Natural" color for this pixel position
					// Even: Violet (2) or Blue (6)
					// Odd:  Green (1) or Orange (5)
					const isEven = dotX % 2 === 0;
					let naturalColor = 0;
					let oppositeColor = 0;

					if (!isShifted) {
						naturalColor = isEven ? 2 : 1; // Violet : Green
						oppositeColor = isEven ? 1 : 2; // Green : Violet
					} else {
						naturalColor = isEven ? 6 : 5; // Blue : Orange
						oppositeColor = isEven ? 5 : 6; // Orange : Blue
					}

					if (isSet) {
						if (prevSet || nextSet) {
							colorIndex = 3; // White (adjacent bits are on)
						} else {
							colorIndex = naturalColor;
						}
					} else {
						// Gap filling: If we have a 101 pattern, fill the 0 with the color
						// implied by the surrounding 1s.
						if (prevSet && nextSet) {
							// The neighbors are ON. Since x-1 and x+1 have the same parity,
							// they imply the same color (e.g. Green).
							// We want to fill this pixel with that same color.
							// Since 'naturalColor' is for the current parity (which is opposite),
							// we use 'oppositeColor'.
							colorIndex = oppositeColor;
						} else {
							colorIndex = 0; // Black
						}
					}

					// Draw Scaled Pixel
					const startX = Math.floor(this.destOffsetX + dotX * baseScaleX);
					const endX = Math.floor(this.destOffsetX + (dotX + 1) * baseScaleX);
					const paletteIdx = 17 + colorIndex;

					for (let dy = startY; dy < endY; dy++) {
						const rowOffset = dy * this.targetWidth;
						for (let dx = startX; dx < endX; dx++) {
							this.buffer[rowOffset + dx] = paletteIdx;
						}
					}
				}
			}
		}
	}

	private renderDblHGRCombined(endLine: number, baseAddr = 0): void {
		const colorPixelWidth = 4;
		const monoPixelWidth = 1;

		for (let y = 0; y < endLine; y++) {
			const lineBase = baseAddr + (HGR_LINE_ADDRS[y] ?? 0);
			const startY = Math.floor(this.destOffsetY + y * baseScaleY);
			const endY = Math.floor(this.destOffsetY + (y + 1) * baseScaleY);

			let dot = 0;
			while (dot < 560) {
				const col = Math.floor(dot / 14);
				const auxVal = this.ram[AUX_BANK_OFFSET + lineBase + col] ?? 0;
				const isMono = (auxVal & 0x80) !== 0;

				if (isMono) {
					// This dot is in a mono segment. Render it as a single mono pixel.
					const mainVal = this.ram[lineBase + col] ?? 0;
					const bitInCol = dot % 14;
					const isSet =
						bitInCol < 7 ? (auxVal & (1 << bitInCol)) !== 0 : (mainVal & (1 << (bitInCol - 7))) !== 0;

					const startX = Math.floor(this.destOffsetX + dot * monoPixelWidth);
					const endX = Math.floor(this.destOffsetX + (dot + 1) * monoPixelWidth);
					const paletteIdx = isSet ? MONO_DOT_ON : MONO_DOT_OFF;

					for (let dy = startY; dy < endY; dy++) {
						const rowOffset = dy * this.targetWidth;
						for (let dx = startX; dx < endX; dx++) {
							this.buffer[rowOffset + dx] = paletteIdx;
						}
					}
					dot++;
				} else {
					// This dot is in a color segment. We must check if the whole 4-dot group is in a color area.
					const p = Math.floor(dot / 4);
					let isContaminated = false;
					for (let i = 0; i < 4; i++) {
						const currentDot = p * 4 + i;
						if (currentDot >= 560) break;
						const currentDotCol = Math.floor(currentDot / 14);
						const currentAuxVal = this.ram[AUX_BANK_OFFSET + lineBase + currentDotCol] ?? 0;
						if ((currentAuxVal & 0x80) !== 0) {
							isContaminated = true;
							break;
						}
					}

					if (isContaminated) {
						// The group is on a boundary. Render as a single mono dot and continue.
						const mainVal = this.ram[lineBase + col] ?? 0;
						const bitInCol = dot % 14;
						const isSet =
							bitInCol < 7 ? (auxVal & (1 << bitInCol)) !== 0 : (mainVal & (1 << (bitInCol - 7))) !== 0;

						const startX = Math.floor(this.destOffsetX + dot * monoPixelWidth);
						const endX = Math.floor(this.destOffsetX + (dot + 1) * monoPixelWidth);
						const paletteIdx = isSet ? MONO_DOT_ON : MONO_DOT_OFF;

						for (let dy = startY; dy < endY; dy++) {
							const rowOffset = dy * this.targetWidth;
							for (let dx = startX; dx < endX; dx++) {
								this.buffer[rowOffset + dx] = paletteIdx;
							}
						}
						dot++;
					} else {
						// The group is purely color. Render a 4-dot color pixel.
						let colorIdx = 0;
						for (let i = 0; i < 4; i++) {
							const currentDot = p * 4 + i;
							const currentDotCol = Math.floor(currentDot / 14);
							const currentDotBitInCol = currentDot % 14;

							const currentAuxVal = this.ram[AUX_BANK_OFFSET + lineBase + currentDotCol] ?? 0;
							const currentMainVal = this.ram[lineBase + currentDotCol] ?? 0;

							const isSet =
								currentDotBitInCol < 7
									? (currentAuxVal & (1 << currentDotBitInCol)) !== 0
									: (currentMainVal & (1 << (currentDotBitInCol - 7))) !== 0;

							if (isSet) colorIdx |= 1 << i;
						}

						const startX = Math.floor(this.destOffsetX + p * colorPixelWidth);
						const endX = Math.floor(this.destOffsetX + (p + 1) * colorPixelWidth);
						const paletteIdx = 32 + colorIdx;

						for (let dy = startY; dy < endY; dy++) {
							const rowOffset = dy * this.targetWidth;
							for (let dx = startX; dx < endX; dx++) {
								this.buffer[rowOffset + dx] = paletteIdx;
							}
						}
						dot += 4;
					}
				}
			}
		}
	}

	private renderDblHGR(endLine: number, baseAddr = 0) {
		// DHGR has 140 pixels per line, each 4 units wide (relative to 560 width)
		const pixelWidth = 4;

		for (let y = 0; y < endLine; y++) {
			const lineBase = baseAddr + (HGR_LINE_ADDRS[y] ?? 0);
			const startY = Math.floor(this.destOffsetY + y * baseScaleY);
			const endY = Math.floor(this.destOffsetY + (y + 1) * baseScaleY);

			for (let p = 0; p < 140; p++) {
				let colorIdx = 0;
				const startDot = p * 4;

				for (let i = 0; i < 4; i++) {
					const dot = startDot + i;
					const col = Math.floor(dot / 14); // 14 dots per column pair (Aux+Main)
					const bit = dot % 14;

					let byteVal = 0;
					let bitPos = 0;

					if (bit < 7) {
						// Aux
						byteVal = this.ram[AUX_BANK_OFFSET + lineBase + col] ?? 0;
						bitPos = bit;
					} else {
						// Main
						byteVal = this.ram[lineBase + col] ?? 0;
						bitPos = bit - 7;
					}

					if ((byteVal >> bitPos) & 1) {
						colorIdx |= 1 << i;
					}
				}

				// Draw pixel p
				const startX = Math.floor(this.destOffsetX + p * pixelWidth);
				const endX = Math.floor(this.destOffsetX + (p + 1) * pixelWidth);
				const paletteIdx = 32 + colorIdx;

				for (let dy = startY; dy < endY; dy++) {
					const rowOffset = dy * this.targetWidth;
					for (let dx = startX; dx < endX; dx++) {
						this.buffer[rowOffset + dx] = paletteIdx;
					}
				}
			}
		}
	}

	private renderDblHGRMono(endLine: number, baseAddr = 0) {
		// DHGR Mono has 560 pixels per line
		const pixelWidth = 1;

		for (let y = 0; y < endLine; y++) {
			const lineBase = baseAddr + (HGR_LINE_ADDRS[y] ?? 0);
			const startY = Math.floor(this.destOffsetY + y * baseScaleY);
			const endY = Math.floor(this.destOffsetY + (y + 1) * baseScaleY);

			for (let col = 0; col < 40; col++) {
				const auxVal = this.ram[AUX_BANK_OFFSET + lineBase + col] ?? 0;
				const mainVal = this.ram[lineBase + col] ?? 0;

				for (let i = 0; i < 14; i++) {
					const isSet = i < 7 ? (auxVal & (1 << i)) !== 0 : (mainVal & (1 << (i - 7))) !== 0;

					const dotX = col * 14 + i;
					const startX = Math.floor(this.destOffsetX + dotX * pixelWidth);
					const endX = Math.floor(this.destOffsetX + (dotX + 1) * pixelWidth);
					const paletteIdx = isSet ? MONO_DOT_ON : MONO_DOT_OFF;

					for (let dy = startY; dy < endY; dy++) {
						const rowOffset = dy * this.targetWidth;
						for (let dx = startX; dx < endX; dx++) {
							this.buffer[rowOffset + dx] = paletteIdx;
						}
					}
				}
			}
		}
	}
}

/** Draws a line of `DOTS_PER_LINE` dots (1: on), each one buffer pixel wide, `scaleY` pixels high */
export function drawDotLine(
	buffer: Uint8Array,
	bufferWidth: number,
	offsetX: number,
	offsetY: number,
	y: number,
	scaleY: number,
	dots: Uint8Array,
) {
	const startY = Math.floor(offsetY + y * scaleY);
	const endY = Math.floor(offsetY + (y + 1) * scaleY);
	const left = Math.floor(offsetX);
	for (let dy = startY; dy < endY; dy++) {
		const rowOffset = dy * bufferWidth + left;
		for (let x = 0; x < DOTS_PER_LINE; x++) buffer[rowOffset + x] = dots[x] ? MONO_DOT_ON : MONO_DOT_OFF;
	}
}
