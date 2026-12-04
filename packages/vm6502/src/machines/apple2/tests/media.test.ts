// Inserting / ejecting a disk in the SmartPort card (slot 5) through the bus, as the worker does.
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { DiskImage, FLOPPY_SIZE, type SectorOrder } from "@/lib/disk/formats/apple2/diskImage";
import { AppleBus } from "../apple.bus";
import { apple2e } from "../apple.machine";

type Card = {
	diskData: Uint8Array | null;
	handleRead(paramAddr: number): number;
	handleWrite(paramAddr: number): number;
	snapshot(): unknown;
	restoreSnapshot(state: unknown): void;
};

/** A 140K ProDOS volume in `order`: a volume header in block 2 (the boot block looks for it), `fill` in block 5. */
function prodosFloppy(order: SectorOrder, fill = 0x5a) {
	const image = new DiskImage(new Uint8Array(FLOPPY_SIZE), order);
	const writeBlock = (block: number, bytes: Uint8Array) => {
		const [lo, hi] = image.blockSectors(block);
		image.data.set(bytes.subarray(0, 256), image.sectorOffset(lo.track, lo.sector));
		image.data.set(bytes.subarray(256), image.sectorOffset(hi.track, hi.sector));
	};
	const volume = new Uint8Array(512);
	volume.set([0xf4, ...Array.from("TEST", (c) => c.charCodeAt(0))], 4); // storage $F, name length 4
	volume.set([0x27, 0x0d, 0, 0, 6, 0, 0x18, 0x01], 4 + 0x1f); // entry length/count, bitmap at 6, 280 blocks
	volume[511] = 0xee; // last byte: the 2nd sector of the block
	writeBlock(2, volume);
	writeBlock(5, new Uint8Array(512).fill(fill));
	return image.data;
}

describe("AppleBus media", () => {
	let bus: AppleBus;
	let card: Card;

	beforeEach(() => {
		vi.stubGlobal("self", { postMessage: () => undefined });
		vi.stubGlobal("performance", { now: () => 0 });
		bus = new AppleBus(new Uint8Array(apple2e.memory.size));
		card = (bus as unknown as { slots: Card[] }).slots[5]!;
	});

	/** READ block `block` to $2000 through the card, as ProDOS calls it (params at $42). */
	const readBlock = (block: number) => {
		[0x01, 0x50, 0x00, 0x20, block & 0xff, block >> 8].forEach((byte, i) => bus.write(0x42 + i, byte));
		expect(card.handleRead(0x42)).toBe(0);
		return Array.from({ length: 512 }, (_, i) => bus.read(0x2000 + i));
	};

	/** WRITE 512 bytes of `fill` from $3000 to block `block`, as ProDOS calls it. */
	const writeBlock = (block: number, fill: number) => {
		for (let i = 0; i < 512; i++) bus.write(0x3000 + i, fill);
		[0x02, 0x50, 0x00, 0x30, block & 0xff, block >> 8].forEach((byte, i) => bus.write(0x42 + i, byte));
		return card.handleWrite(0x42);
	};

	it("ejectMedia empties the drive inserted with insertMedia", () => {
		bus.insertMedia(new Uint8Array(512), { slot: 5, name: "a.po" });
		expect(card.diskData).toHaveLength(512);
		bus.ejectMedia({ slot: 5 });
		expect(card.diskData).toBeNull();
	});

	it.each([
		["vol.dsk", "dos"],
		["vol.po", "prodos"],
		["vol.dsk", "prodos"], // a .dsk holding a ProDOS-ordered image: found where the volume is
	] as const)("reads the blocks of %s in %s order", (name, order) => {
		bus.insertMedia(prodosFloppy(order), { slot: 5, name });
		const block2 = readBlock(2);
		expect(block2.slice(4, 9)).toEqual([0xf4, 0x54, 0x45, 0x53, 0x54]); // $F4 "TEST"
		expect(block2[511]).toBe(0xee);
		expect(readBlock(5).every((b) => b === 0x5a)).toBe(true);
	});

	it("skips a .2mg header to the data offset it gives", () => {
		const data = prodosFloppy("dos");
		const file = new Uint8Array(80 + FLOPPY_SIZE);
		file.set(Array.from("2IMGTEST", (c) => c.charCodeAt(0)));
		file.set([80, 0, 1, 0, 0, 0, 0, 0], 0x08); // header 80 bytes, version 1, DOS order
		file.set([80, 0, 0, 0, 0x00, 0x30, 0x02, 0x00], 0x18); // data at 80, 143360 bytes
		file.set(data, 80);
		bus.insertMedia(file, { slot: 5, name: "vol.2mg" });
		expect(card.diskData).toHaveLength(FLOPPY_SIZE);
		expect(readBlock(2)[511]).toBe(0xee);
	});

	describe("writes", () => {
		const posted = vi.fn();
		beforeEach(() => {
			posted.mockReset();
			vi.useFakeTimers();
			vi.stubGlobal("postMessage", posted);
		});
		afterEach(() => vi.useRealTimers());

		it("a block written is read back, and goes where it is in a DOS-order file", () => {
			bus.insertMedia(prodosFloppy("dos"), { slot: 5, name: "vol.dsk", key: "vol.dsk" });
			expect(writeBlock(7, 0xa5)).toBe(0);
			expect(readBlock(7).every((b) => b === 0xa5)).toBe(true);

			vi.advanceTimersByTime(1000);
			expect(posted).toHaveBeenCalledOnce();
			const { type, key, data } = posted.mock.calls[0]![0];
			expect([type, key]).toEqual(["mediaChanged", "vol.dsk"]);
			const block = new DiskImage(data, "dos").readBlock(7);
			expect(block.every((b) => b === 0xa5)).toBe(true);
		});

		it("the writes are sent once the drive is idle, and before an eject", () => {
			bus.insertMedia(prodosFloppy("prodos"), { slot: 5, name: "vol.po", key: 1 });
			writeBlock(7, 1);
			writeBlock(8, 2);
			expect(posted).not.toHaveBeenCalled();
			bus.ejectMedia({ slot: 5 });
			expect(posted).toHaveBeenCalledOnce();
			expect(posted.mock.calls[0]![0].data[8 * 512]).toBe(2);
		});

		it("a .2mg keeps its header: the block is written after it", () => {
			const file = new Uint8Array(80 + FLOPPY_SIZE);
			file.set(Array.from("2IMGTEST", (c) => c.charCodeAt(0)));
			file.set([80, 0, 1, 0, 1, 0, 0, 0], 0x08); // header 80 bytes, version 1, ProDOS order
			file.set([80, 0, 0, 0, 0x00, 0x30, 0x02, 0x00], 0x18);
			file.set(prodosFloppy("prodos"), 80);
			bus.insertMedia(file, { slot: 5, name: "vol.2mg" });
			writeBlock(3, 0x77);
			vi.advanceTimersByTime(1000);
			const data: Uint8Array = posted.mock.calls[0]![0].data;
			expect(data).toHaveLength(80 + FLOPPY_SIZE);
			expect([data[80 + 3 * 512 - 1], data[80 + 3 * 512], data[80 + 4 * 512 - 1]]).toEqual([0xee, 0x77, 0x77]); // block 2 untouched;
		});

		it("a block past the disk's end: I/O error ($27)", () => {
			bus.insertMedia(prodosFloppy("prodos"), { slot: 5, name: "vol.po" });
			expect(writeBlock(280, 1)).toBe(0x27);
		});

		it("getMedia / setMedia: the live file and its layout; new bytes read, then sent as writes", () => {
			const file = new Uint8Array(80 + FLOPPY_SIZE);
			file.set(Array.from("2IMGTEST", (c) => c.charCodeAt(0)));
			file.set([80, 0, 1, 0, 0, 0, 0, 0], 0x08); // DOS order
			file.set([80, 0, 0, 0, 0x00, 0x30, 0x02, 0x00], 0x18);
			file.set(prodosFloppy("dos"), 80);
			bus.insertMedia(file, { slot: 5, name: "vol.2mg", key: "k" });
			const media = bus.getMedia({ slot: 5 });
			expect(media).toMatchObject({ start: 80, length: FLOPPY_SIZE, order: "dos" });
			const data = media!.data.slice();
			new DiskImage(data.subarray(80), "dos").writeBlock(9, new Uint8Array(512).fill(0x33));
			expect(bus.setMedia(data, { slot: 5 })).toBe(true);
			expect(readBlock(9)[0]).toBe(0x33);
			vi.advanceTimersByTime(1000);
			expect(posted.mock.calls[0]![0]).toMatchObject({ type: "mediaChanged", key: "k", data });
			expect(bus.setMedia(new Uint8Array(10), { slot: 5 })).toBe(false);
		});

		it("a snapshot keeps the disk as it was", () => {
			bus.insertMedia(prodosFloppy("dos"), { slot: 5, name: "vol.dsk" });
			const state = card.snapshot();
			writeBlock(5, 0x11);
			expect(readBlock(5)[0]).toBe(0x11);
			card.restoreSnapshot(state);
			expect(readBlock(5)[0]).toBe(0x5a);
			writeBlock(5, 0x22);
			card.restoreSnapshot(state);
			expect(readBlock(5)[0]).toBe(0x5a);
		});
	});
});
