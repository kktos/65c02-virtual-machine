// A video card: its own output, which the monitor can be plugged into (the monitor selector, see AppleVideo).
// For now it shows what the motherboard shows; its own modes come later. No I/O, no ROM yet.

import type { ApplePicture, PictureContext } from "../../video/picture";
import type { ISlotCard } from "../slotcard.interface";
import { VideoCardPicture } from "./video.card.picture";

export class VideoCard implements ISlotCard {
	constructor(public slot: number) {}

	readRom(_offset: number): number {
		return 0;
	}

	readIo(_offset: number): number {
		return 0;
	}

	writeIo(_offset: number, _value: number): void {}

	readExpansion(_offset: number): number {
		return 0;
	}

	createPicture(motherboard: ApplePicture, _context: PictureContext): ApplePicture {
		return new VideoCardPicture(this.slot, motherboard);
	}
}
