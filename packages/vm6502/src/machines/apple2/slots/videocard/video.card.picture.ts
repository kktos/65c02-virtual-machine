import type { Dict } from "@/types/dict.type";
import type { AppleFrame, ApplePicture, PictureContext } from "../../video/picture";
import { runVideoCardTest } from "./tester/video.card.tester";
import type { TestAnimation } from "./tester/video.card.tester.list";
import type { VideoCard } from "./video.card";
import { BITMAP_HEIGHT, BITMAP_WIDTH, VideoCardMode } from "./video.card.modes";
import { VRAM_ROWS } from "./video.card.commands";
import { displayedRow } from "./video.card.display";
import { drawSprites, placeSprites } from "./video.card.sprites";
import {
	drawTextPage,
	FLASH_FRAMES,
	TEXT_HEIGHT,
	TEXT_LINES,
	TEXT_ROWS,
	TEXT_TOP,
	TEXT_WIDTH,
	textAddress,
	textColumns,
	type TextCursor,
} from "./video.card.text";
import { INSERT_CURSOR_GLYPH, VideoCardCursor } from "./video.card.console";
import { FONT_CELL } from "./video.card.font";

/** Its debug options (videocard.debug.conf.ts) */
interface VideoCardOverrides {
	videoCardShowOutput?: boolean;
	videoCardTest?: string;
}

/** A bitmap pixel is 2x2 buffer pixels: 320x200 shows as 640x400, about the size of the //e's 560x384 */
const SCALE = 2;
const BITMAP_VIEW_WIDTH = BITMAP_WIDTH * SCALE;
const BITMAP_VIEW_HEIGHT = BITMAP_HEIGHT * SCALE;
const BITMAP_RESOLUTION = { width: BITMAP_WIDTH, height: BITMAP_HEIGHT };
const TEXT_RESOLUTION = { width: TEXT_WIDTH, height: TEXT_HEIGHT };

/**
 * The video card's output. The //e's modes: its full-screen text drawn by the card, in its 8x8 font, the ROM's or a
 * RAM one (TEXT320x200 in 40 columns, TEXT640x200 in 80), in the //e's colours or a cell's own (the colour plane);
 * the others (GR, HGR, mixed…) by the motherboard's picture. Or its own 320x200x8 (its VRAM). Its own drawings are
 * shown 640x400, through its palette.
 */
export class VideoCardPicture implements ApplePicture {
	private showOutput = true;
	// The test last asked for: a test runs once, when chosen (not again at every option change)
	private test = "";
	// An animated test's, at each frame while the card is in 320x200x8 (a program setting another mode stops it)
	private animation?: TestAnimation;
	// The text, 640x200, drawn there before it is scaled into the buffer (the VRAM keeps the bitmap)
	private readonly textPixels = new Uint8Array(TEXT_WIDTH * TEXT_HEIGHT);
	// A bitmap row as shown: from the display start's column
	private readonly bitmapRow = new Uint8Array(BITMAP_WIDTH);
	// The same, the sprites drawn in
	private readonly screenRow = new Uint8Array(BITMAP_WIDTH);
	private flashFrames = 0;
	private flashOn = false;
	// The console's cursor's blink: its frames, its phase, the address it was at (moved: shown at once)
	private cursorFrames = 0;
	private cursorOn = true;
	private cursorAt = -1;
	// The text page the last frame showed, for screenToAddress
	private textPage2 = false;
	private text80 = false;
	// The //e's in full-screen text: the card draws it (see setFrame)
	private appleText = false;

	constructor(
		private readonly card: VideoCard,
		private readonly motherboard: ApplePicture,
		private readonly context: PictureContext,
	) {}

	private get isBitmap() {
		return this.card.mode === VideoCardMode.BITMAP_320X200X8;
	}

	/** The //e's text, the card drawing it */
	private get isText() {
		return !this.isBitmap && this.appleText;
	}

	/** It draws (its palette, 640x400), not the motherboard */
	private get isOwnMode() {
		return this.isBitmap || this.appleText;
	}

	/** Its size and palette follow the //e's mode: text or not */
	setFrame(frame: AppleFrame) {
		this.appleText = frame.isText;
		if (frame.fgIdx !== undefined) this.card.appleColours = { fg: frame.fgIdx, bg: frame.bgIdx };
	}

	get width() {
		return this.isOwnMode ? BITMAP_VIEW_WIDTH : this.motherboard.width;
	}

	get height() {
		return this.isOwnMode ? BITMAP_VIEW_HEIGHT : this.motherboard.height;
	}

	/** Its bitmap 320x200, its text 640x200 (a row 2 buffer rows), the //e's modes the motherboard's */
	get resolution() {
		if (this.isBitmap) return BITMAP_RESOLUTION;
		if (this.isText) return TEXT_RESOLUTION;
		return this.motherboard.resolution;
	}

	/** In its own modes, its 256 colours are the monitor's */
	get palette() {
		return this.isOwnMode ? this.card.palette : undefined;
	}

	draw(frame: AppleFrame) {
		this.setFrame(frame);
		if (this.animation) {
			if (this.isBitmap) this.animation();
			else this.animation = undefined;
		}
		if (!this.isOwnMode) {
			this.motherboard.draw(frame);
			return;
		}
		if (this.card.paletteDirty) {
			this.card.paletteDirty = false;
			this.context.paletteChanged();
		}
		if (this.isText) {
			this.drawText(frame);
			this.drawText640(this.textPixels);
		} else this.drawBitmap();
	}

	private drawText(frame: AppleFrame) {
		if (++this.flashFrames >= FLASH_FRAMES) {
			this.flashFrames = 0;
			this.flashOn = !this.flashOn;
		}
		this.textPage2 = frame.isPage2;
		this.text80 = frame.is80Col;
		const { ramFont, colourPlane } = this.card;
		drawTextPage(this.textPixels, this.context.ram, frame, this.flashOn, ramFont, colourPlane, this.cursor(frame));
	}

	/**
	 * The console's cursor (40 columns): its glyph shown `cursorFrames` frames, then not as many (STEADY: always;
	 * HIDDEN: never, the character under it shown). Moved (a key typed), shown at once, its blink from there. In
	 * insert mode, the underscore over the character, as the flags blink or hide it.
	 */
	private cursor(frame: AppleFrame): TextCursor | undefined {
		const { cursor: address, cursorChar, cursorGlyph, cursorFlags, cursorFrames, insert } = this.card.console;
		if (address !== this.cursorAt) {
			this.cursorAt = address;
			this.cursorFrames = 0;
			this.cursorOn = true;
		} else if (++this.cursorFrames >= cursorFrames) {
			this.cursorFrames = 0;
			this.cursorOn = !this.cursorOn;
		}
		if (address < 0 || frame.is80Col) return undefined;
		const shown =
			!(cursorFlags & VideoCardCursor.HIDDEN) && (cursorFlags & VideoCardCursor.STEADY || this.cursorOn);
		return {
			address,
			char: cursorChar,
			glyph: shown ? (insert ? INSERT_CURSOR_GLYPH : cursorGlyph) : undefined,
			overlay: insert || (cursorFlags & VideoCardCursor.OVERLAY) !== 0,
		};
	}

	/**
	 * The VRAM's 320x200 from the display start (its rows and columns wrapping), the sprites over it; each byte, a
	 * palette index, a 2x2 block; the picture centred in the buffer
	 */
	private drawBitmap() {
		const { buffer, width, height } = this.context;
		const { vram, dispRow, dispX, sprites } = this.card;
		const bitmap = this.bitmapRow;
		const pixels = this.screenRow;
		const left = Math.floor((width - BITMAP_VIEW_WIDTH) / 2);
		const top = Math.floor((height - BITMAP_VIEW_HEIGHT) / 2);
		const placed = placeSprites(sprites, dispRow, dispX, VRAM_ROWS);
		for (let y = 0; y < BITMAP_HEIGHT; y++) {
			displayedRow(vram, y, dispRow, dispX, VRAM_ROWS, bitmap);
			drawSprites(vram, placed, y, bitmap, pixels);
			const dst = (top + y * SCALE) * width + left;
			for (let x = 0; x < BITMAP_WIDTH; x++) {
				const color = pixels[x]!;
				buffer[dst + x * SCALE] = color;
				buffer[dst + x * SCALE + 1] = color;
			}
			buffer.copyWithin(dst + width, dst, dst + BITMAP_VIEW_WIDTH);
		}
	}

	/**
	 * The text's scrolling, from the display start (DISPLAY): its 192 lines from the row's (wrapping at 192), each from
	 * the column's (wrapping at 320, a column two pixels of the 640: a 40-column dot, two 80-column ones). The lines
	 * above and below the text stay.
	 */
	private get textScroll() {
		return { line: this.card.dispRow % TEXT_LINES, x: this.card.dispX * 2 };
	}

	/** A line of the 640x200 shown at `y`: the text's scrolled by `line`, the background's above and below as they are */
	private static scrolledLine(y: number, line: number) {
		const inText = y >= TEXT_TOP && y < TEXT_TOP + TEXT_LINES;
		return inText ? TEXT_TOP + ((y - TEXT_TOP + line) % TEXT_LINES) : y;
	}

	/**
	 * Each byte of `pixels` (640x200), a palette index, is two lines; scrolled by the display start (textScroll), the
	 * picture centred in the buffer
	 */
	private drawText640(pixels: Uint8Array) {
		const { buffer, width, height } = this.context;
		const left = Math.floor((width - BITMAP_VIEW_WIDTH) / 2);
		const top = Math.floor((height - BITMAP_VIEW_HEIGHT) / 2);
		const scroll = this.textScroll;
		for (let y = 0; y < TEXT_HEIGHT; y++) {
			const dst = (top + y * SCALE) * width + left;
			const from = VideoCardPicture.scrolledLine(y, scroll.line) * TEXT_WIDTH;
			const x = y >= TEXT_TOP && y < TEXT_TOP + TEXT_LINES ? scroll.x : 0;
			buffer.set(pixels.subarray(from + x, from + TEXT_WIDTH), dst);
			buffer.set(pixels.subarray(from, from + x), dst + TEXT_WIDTH - x);
			buffer.copyWithin(dst + width, dst, dst + TEXT_WIDTH);
		}
	}

	/** The mode, the slot first: it tells which output the monitor shows */
	describe(frame: AppleFrame) {
		const mode = this.isText
			? frame.is80Col
				? "TEXT640x200"
				: `TEXT320x200 ${frame.isPage2 ? "P2" : "P1"}`
			: this.isOwnMode
				? `${BITMAP_WIDTH}x${BITMAP_HEIGHT}x8`
				: this.motherboard.describe(frame);
		return this.showOutput ? `S${this.card.slot} ${mode}` : mode;
	}

	/**
	 * The //e's memory in its modes and in the card's text (its text page); nothing yet in 320x200x8 (the VRAM is not in
	 * the 6502's address space)
	 */
	screenToAddress(x: number, y: number) {
		if (this.isText) return this.textToAddress(x, y);
		return this.isOwnMode ? undefined : this.motherboard.screenToAddress?.(x, y);
	}

	/** `x`, `y`: in the 640x400 shown, scrolled (textScroll) */
	private textToAddress(x: number, y: number) {
		if (x < 0 || x >= BITMAP_VIEW_WIDTH || y < 0) return undefined;
		const scroll = this.textScroll;
		const line = VideoCardPicture.scrolledLine(Math.floor(y / SCALE), scroll.line);
		const cols = textColumns(this.text80);
		const col = Math.floor(((x + scroll.x) % BITMAP_VIEW_WIDTH) / (BITMAP_VIEW_WIDTH / cols));
		const row = Math.floor((line - TEXT_TOP) / FONT_CELL);
		if (row < 0 || row >= TEXT_ROWS) return undefined;
		const address = textAddress(row, col, this.text80, this.textPage2);
		const label = this.text80
			? `TEXT80 row ${row} · col ${col}${col & 1 ? "" : " (aux)"}`
			: `TEXT${this.textPage2 ? 2 : 1} row ${row} · col ${col}`;
		return { address, length: 1, label };
	}

	setDebugOverrides(overrides: Dict) {
		const { videoCardShowOutput, videoCardTest } = overrides as VideoCardOverrides;
		this.showOutput = videoCardShowOutput ?? true;
		const test = videoCardTest ?? "";
		if (test === this.test) return;
		this.test = test;
		this.animation = test ? runVideoCardTest(this.card, this.context, test) : undefined;
	}
}
