import { describe, expect, it } from "vitest";
import { analyzeDisk } from "@/lib/disk/formats/apple2/analyzeDisk";
import { apple2Format } from "@/lib/disk/formats/apple2/apple2.format";
import { DiskImage, FLOPPY_SIZE } from "@/lib/disk/formats/apple2/diskImage";
import { readBitmap, readDirectory, readFile } from "@/lib/disk/formats/apple2/prodos";
import {
	addFile,
	deleteDirectory,
	deleteFile,
	fileBlocks,
	findPath,
	formatVolume,
	moveEntry,
	prodosName,
	renameEntry,
	renameVolume,
	setEntryInfo,
} from "@/lib/disk/formats/apple2/prodos.write";

const bytes = (length: number) => Uint8Array.from({ length }, (_, i) => (i * 7 + (i >> 9)) & 0xff);
const file = (name: string, length: number, fileType = 0x06, auxType = 0x2000) => ({
	name,
	data: bytes(length),
	fileType,
	auxType,
	locked: false,
});
const freeBlocks = (image: DiskImage) => readBitmap(image, readDirectory(image))?.freeBlocks;

/** A subdirectory SUB by hand: key block 7, an entry in the volume directory */
function addSubdirectory(image: DiskImage) {
	// A subdirectory by hand: key block 7, an entry in the volume directory
	const key = image.readBlock(7).slice();
	key.fill(0);
	key[4] = 0xe3;
	key.set(
		[..."SUB"].map((c) => c.charCodeAt(0)),
		5,
	);
	key[4 + 0x10] = 0x75;
	key.set([0x27, 0x0d], 4 + 0x1f);
	key.set([2, 0, 2, 0x27], 4 + 0x23); // parent block 2, entry 2 (the header is 1)
	image.writeBlock(7, key);
	const vol = image.readBlock(2).slice();
	vol.set(
		[0xd3, ..."SUB"].map((c) => (typeof c === "number" ? c : c.charCodeAt(0))),
		4 + 0x27,
	);
	vol.set([0x0f, 7, 0, 1, 0, 0, 2, 0], 4 + 0x27 + 0x10); // DIR, key 7, 1 block, EOF $200
	vol[4 + 0x21] = 1;
	image.writeBlock(2, vol);
	const bitmap = image.readBlock(6).slice();
	bitmap[0] &= ~0x01; // block 7 used
	image.writeBlock(6, bitmap);
}

describe("ProDOS names", () => {
	it("upper case, periods for the rest, a letter first, 15 at most", () => {
		expect(prodosName("hello world")).toBe("HELLO.WORLD");
		expect(prodosName("1984")).toBe("F1984");
		expect(prodosName("  -- MY GAME (SIDE A) --")).toBe("MY.GAME.SIDE.A");
		expect(prodosName("A VERY LONG FILE NAME")).toBe("A.VERY.LONG.FIL");
	});
});

describe("ProDOS volume", () => {
	it("a blank 140K volume: empty directory, blocks 0-6 used", () => {
		const image = new DiskImage(formatVolume(280, "new disk"), "prodos");
		const volume = readDirectory(image);
		expect(volume).toMatchObject({ name: "NEW.DISK", isVolume: true, totalBlocks: 280, bitmapPointer: 6 });
		expect(volume.blocks).toEqual([2, 3, 4, 5]);
		expect(volume.entries).toEqual([]);
		expect(freeBlocks(image)).toBe(280 - 7);
		const disk = apple2Format.open(image.data, "new.po", null);
		expect(disk?.badge.label).toBe("ProDOS");
	});

	it("a 32MB volume: a 16 block bitmap", () => {
		const image = new DiskImage(formatVolume(65535, "HD"), "prodos");
		expect(readBitmap(image, readDirectory(image))?.blocks).toHaveLength(16);
		expect(freeBlocks(image)).toBe(65535 - 6 - 16);
	});

	it("boot blocks copied", () => {
		const boot = bytes(1024);
		const data = formatVolume(280, "B", new Date(), boot);
		expect(data.subarray(0, 1024)).toEqual(boot);
	});
});

describe("ProDOS addFile", () => {
	it("seedling, sapling and tree files read back, blocks taken from the bitmap", () => {
		const image = new DiskImage(formatVolume(1600, "T"), "prodos");
		const sizes = [0, 100, 512, 513, 128 * 1024, 128 * 1024 + 1, 300 * 1024];
		sizes.forEach((size, i) => addFile(image, 2, file(`F${i}`, size)));
		const volume = readDirectory(image);
		expect(volume.fileCount).toBe(sizes.length);
		expect(volume.entries.map((e) => e.storageType)).toEqual([1, 1, 1, 2, 2, 3, 3]);
		volume.entries.forEach((entry, i) => {
			expect(entry).toMatchObject({ fileType: 0x06, auxType: 0x2000, eof: sizes[i], access: 0xe3 });
			expect(entry.blocksUsed).toBe(fileBlocks(sizes[i] as number).total);
			expect(readFile(image, entry).data).toEqual(bytes(sizes[i] as number));
		});
		const used = sizes.reduce((sum, size) => sum + fileBlocks(size).total, 0);
		expect(freeBlocks(image)).toBe(1600 - 7 - used);
	});

	it("writes through the sector order of a DOS-ordered floppy", () => {
		const prodosOrder = new DiskImage(formatVolume(280, "D"), "prodos");
		const dosOrder = new DiskImage(new Uint8Array(FLOPPY_SIZE), "dos");
		for (let b = 0; b < 280; b++) dosOrder.writeBlock(b, prodosOrder.readBlock(b));
		addFile(dosOrder, 2, file("CODE", 2000));
		const disk = analyzeDisk(dosOrder.data, "d.dsk");
		expect(disk.image.order).toBe("dos");
		expect(readFile(disk.image, disk.prodos!.entries[0]!).data).toEqual(bytes(2000));
	});

	it("refuses a name already there, a full disk, a full volume directory; writes nothing then", () => {
		const image = new DiskImage(formatVolume(280, "T"), "prodos");
		addFile(image, 2, file("A", 10));
		const before = image.data.slice();
		expect(() => addFile(image, 2, file("a", 10))).toThrow(/already/);
		expect(() => addFile(image, 2, file("BIG", 200 * 1024))).toThrow(/blocks needed/);
		expect(image.data).toEqual(before);
		for (let i = 1; i < 51; i++) addFile(image, 2, file(`F${i}`, 0));
		expect(() => addFile(image, 2, file("ONE.MORE", 0))).toThrow(/full/);
	});

	it("a full subdirectory grows a block, its entry in the parent updated", () => {
		const image = new DiskImage(formatVolume(280, "T"), "prodos");
		addSubdirectory(image);

		for (let i = 0; i < 13; i++) addFile(image, 7, file(`F${i}`, 0));
		const sub = readDirectory(image, 7);
		expect(sub.blocks).toHaveLength(2);
		expect(sub.entries).toHaveLength(13);
		expect(sub.fileCount).toBe(13);
		expect(readDirectory(image).entries[0]).toMatchObject({ name: "SUB", blocksUsed: 2, eof: 1024 });
	});
});

describe("apple2 format: new disks, copying", () => {
	it("creates a ProDOS volume with the boot blocks of another disk", () => {
		const boot = formatVolume(280, "SRC", new Date(), bytes(1024));
		const data = apple2Format.create!("prodos800k", "my disk", { file: boot, name: "src.po" });
		expect(data.length).toBe(1600 * 512);
		expect(data.subarray(0, 1024)).toEqual(bytes(1024));
		expect(apple2Format.volumeName!("my disk")).toBe("MY.DISK");
	});

	it("copies files from a ProDOS disk to another, in a directory the target lists", () => {
		const src = new DiskImage(formatVolume(280, "SRC"), "prodos");
		addFile(src, 2, { ...file("GAME", 3000, 0x06, 0x4000), locked: true });
		const from = apple2Format.open(src.data, "src.po", null)!;
		const copy = from.exportFile!("/SRC/GAME")!;
		expect(copy).toMatchObject({ name: "GAME", fileType: 0x06, auxType: 0x4000, locked: true });

		const dst = formatVolume(280, "DST");
		const to = apple2Format.open(dst, "dst.po", null)!;
		expect(to.target!.dirs()).toEqual([{ id: "/DST", label: "/DST" }]);
		expect(to.target!.addFiles("/DST", [copy, copy])).toEqual([
			{ from: "GAME", to: "/DST/GAME" },
			{ from: "GAME", error: "GAME is already in the directory" },
		]);
		const reopened = apple2Format.open(dst, "dst.po", null)!;
		expect(reopened.readFile("/DST/GAME")?.data).toEqual(bytes(3000));
	});

	it("takes files from the computer: a ProDOS name, a type by the extension, a text file's line ends", () => {
		const disk = formatVolume(280, "HD");
		const target = apple2Format.open(disk, "hd.po", null)!.target!;
		expect(target.fileName("space_debris.mod")).toBe("SPACE.DEBRIS");
		expect(target.fileName("song.mod")).toBe("SONG.MOD");
		expect(target.fileName("a_very_long_song_name")).toBe("A.VERY.LONG.SON");
		expect(target.typeFor("space_debris.mod")).toEqual({ fileType: 0x06, auxType: 0 });
		expect(target.typeFor("README.TXT")).toEqual({ fileType: 0x04, auxType: 0 });
		expect(target.typeFor("MODPLAY.SYSTEM")).toEqual({ fileType: 0xff, auxType: 0x2000 });
		expect(target.fileTypes).toContainEqual({ value: 0x06, label: "$06 BIN" });
		expect(target.fileTypes.some((t) => t.value === 0x0f)).toBe(false);

		const text = new TextEncoder().encode("A\r\nB\nC");
		expect([...target.importData(text, 0x04)]).toEqual([0x41, 0x0d, 0x42, 0x0d, 0x43]);
		expect(target.importData(text, 0x06)).toBe(text);

		const song = bytes(70_000);
		expect(
			target.addFiles("/HD", [{ name: "SONG.MOD", data: song, fileType: 0x06, auxType: 0, locked: false }]),
		).toEqual([{ from: "SONG.MOD", to: "/HD/SONG.MOD" }]);
		const entry = apple2Format.open(disk, "hd.po", null)!.readFile("/HD/SONG.MOD");
		expect(entry?.data).toEqual(song);
	});

	it("replaces a confirmed name only once in a batch", () => {
		const disk = formatVolume(280, "HD");
		const open = () => apple2Format.open(disk, "hd.po", null)!;
		const target = open().target!;
		target.addFiles("/HD", [file("GAME", 10)]);

		expect(target.addFiles("/HD", [file("game", 100), file("GAME", 200)], ["GAME"])).toEqual([
			{ from: "game", to: "/HD/GAME" },
			{ from: "GAME", error: "GAME is already in the directory" },
		]);
		expect(open().readFile("/HD/GAME")?.data).toEqual(bytes(100));
	});

	it("preserves the original image when a replacement fails", () => {
		const image = new DiskImage(formatVolume(280, "HD"), "prodos");
		addSubdirectory(image);
		addFile(image, 2, file("GAME", 10));
		addFile(image, 2, { ...file("LOCKED", 10), locked: true });
		const target = apple2Format.open(image.data, "hd.po", null)!.target!;
		const before = image.data.slice();

		expect(target.addFiles("/HD", [file("GAME", 200 * 1024)], ["GAME"])[0]?.error).toMatch(/blocks needed/);
		expect(target.addFiles("/HD", [file("LOCKED", 100)], ["LOCKED"])[0]?.error).toMatch(/locked/);
		expect(target.addFiles("/HD", [file("SUB", 100)], ["SUB"])[0]?.error).toMatch(/isn't a file/);
		expect(image.data).toEqual(before);
	});

	it("a DOS 3.3 disk is read only", () => {
		const blank = apple2Format.open(new Uint8Array(FLOPPY_SIZE), "x.dsk", null)!;
		expect(blank.target).toBeUndefined();
		expect(blank.readOnlyReason).toMatch(/No file system/);
	});
});

describe("ProDOS paths, deleting", () => {
	const volume = () => {
		const image = new DiskImage(formatVolume(280, "T"), "prodos");
		addSubdirectory(image);
		addFile(image, 2, file("TOP", 10));
		addFile(image, 7, file("INNER", 3000));
		return image;
	};

	it("a name, a relative or a full pathname: the directory and the entry, if any", () => {
		const image = volume();
		expect(findPath(image, "top")).toMatchObject({ keyBlock: 2, name: "TOP", entry: { name: "TOP" } });
		expect(findPath(image, "sub/inner")).toMatchObject({ keyBlock: 7, entry: { name: "INNER", eof: 3000 } });
		expect(findPath(image, "/T/SUB/NEW")).toMatchObject({ keyBlock: 7, name: "NEW", entry: undefined });
		expect(() => findPath(image, "/OTHER/TOP")).toThrow(/No volume \/OTHER/);
		expect(() => findPath(image, "TOP/X")).toThrow(/no directory TOP/);
	});

	it("deleting a file frees its blocks and its entry, the file count down", () => {
		const image = volume();
		const before = freeBlocks(image);
		deleteFile(image, 7, "INNER");
		expect(freeBlocks(image)).toBe((before ?? 0) + fileBlocks(3000).total);
		const sub = readDirectory(image, 7);
		expect(sub.entries).toEqual([]);
		expect(sub.fileCount).toBe(0);
		addFile(image, 7, file("INNER", 10));
		expect(readDirectory(image, 7).entries.map((e) => e.name)).toEqual(["INNER"]);
	});

	it("a locked file, a directory: not deleted", () => {
		const image = volume();
		addFile(image, 2, { ...file("LOCKED", 1), locked: true });
		expect(() => deleteFile(image, 2, "LOCKED")).toThrow(/locked/);
		expect(() => deleteFile(image, 2, "SUB")).toThrow(/isn't a file/);
		expect(() => deleteFile(image, 2, "NONE")).toThrow(/isn't in the directory/);
	});

	it("an empty subdirectory deleted, its blocks freed; one not empty, a file: not", () => {
		const image = volume();
		expect(() => deleteDirectory(image, 2, "SUB")).toThrow(/SUB is locked/);
		setEntryInfo(image, 2, "SUB", { locked: false });
		expect(() => deleteDirectory(image, 2, "SUB")).toThrow(/SUB isn't empty/);
		expect(() => deleteDirectory(image, 2, "TOP")).toThrow(/isn't a directory/);
		deleteFile(image, 7, "INNER");
		const before = freeBlocks(image);
		deleteDirectory(image, 2, "SUB");
		expect(freeBlocks(image)).toBe((before ?? 0) + 1);
		const vol = readDirectory(image);
		expect(vol.entries.map((e) => e.name)).toEqual(["TOP"]);
		expect(vol.fileCount).toBe(1);
	});

	it("with its contents: once nothing in it is locked, all its blocks freed", () => {
		const image = volume();
		setEntryInfo(image, 2, "SUB", { locked: false });
		addFile(image, 7, { ...file("SAFE", 1), locked: true });
		const before = image.data.slice();
		expect(() => deleteDirectory(image, 2, "SUB", true)).toThrow(/SUB\/SAFE is locked/);
		expect(image.data).toEqual(before);
		setEntryInfo(image, 7, "SAFE", { locked: false });
		const free = freeBlocks(image) ?? 0;
		deleteDirectory(image, 2, "SUB", true);
		expect(freeBlocks(image)).toBe(free + 1 + fileBlocks(3000).total + fileBlocks(1).total);
		expect(readDirectory(image).entries.map((e) => e.name)).toEqual(["TOP"]);
	});

	it("through the format: a file, a directory and all it holds, by id", () => {
		const image = volume();
		const edit = () => apple2Format.open(image.data, "t.po", null)!.edit!;
		expect(() => edit().remove("/T/SUB")).toThrow(/SUB is locked/);
		edit().setInfo("/T/SUB", { locked: false });
		edit().remove("/T/TOP");
		edit().remove("/T/SUB");
		expect(() => edit().remove("/T")).toThrow(/No \/T/);
		expect(readDirectory(image).entries).toEqual([]);
		expect(readDirectory(image).fileCount).toBe(0);
	});
});

describe("ProDOS renaming", () => {
	const volume = () => {
		const image = new DiskImage(formatVolume(280, "T"), "prodos");
		addSubdirectory(image);
		const vol = image.readBlock(2).slice();
		vol[4 + 0x27 + 0x1e] = 0xe3; // SUB: unlocked
		image.writeBlock(2, vol);
		addFile(image, 2, file("TOP", 10));
		addFile(image, 7, file("INNER", 3000));
		return image;
	};

	it("a file: its entry renamed, a ProDOS name made of what is given; its data the same", () => {
		const image = volume();
		expect(renameEntry(image, 7, "INNER", "my game")).toBe("MY.GAME");
		const entry = readDirectory(image, 7).entries[0]!;
		expect(entry).toMatchObject({ name: "MY.GAME", storageType: 2, eof: 3000 });
		expect(readFile(image, entry).data).toEqual(bytes(3000));
		expect(renameEntry(image, 7, "MY.GAME", "MY.GAME")).toBe("MY.GAME");
	});

	it("a directory: its entry and its header, the files in it still there", () => {
		const image = volume();
		expect(renameEntry(image, 2, "SUB", "games")).toBe("GAMES");
		expect(findPath(image, "/T/GAMES/INNER").entry?.eof).toBe(3000);
		expect(readDirectory(image, 7).name).toBe("GAMES");
	});

	it("a name taken, a locked entry, no such entry: an error, nothing written", () => {
		const image = volume();
		addFile(image, 2, { ...file("LOCKED", 1), locked: true });
		const before = image.data.slice();
		expect(() => renameEntry(image, 2, "TOP", "sub")).toThrow(/SUB is already in the directory/);
		expect(() => renameEntry(image, 2, "LOCKED", "FREE")).toThrow(/LOCKED is locked/);
		expect(() => renameEntry(image, 2, "NONE", "X")).toThrow(/isn't in the directory/);
		expect(image.data).toEqual(before);
	});

	it("GS/OS case bits cleared: the name is all upper case then", () => {
		const image = volume();
		const b = image.readBlock(2).slice();
		const top = readDirectory(image).entries.find((e) => e.name === "TOP")!;
		b.set([0x00, 0xc0], 4 + top.index * 0x27 + 0x1c);
		image.writeBlock(2, b);
		renameEntry(image, 2, "TOP", "NEW");
		const renamed = readDirectory(image).entries.find((e) => e.name === "NEW")!;
		expect([renamed.version, renamed.minVersion]).toEqual([0, 0]);
	});

	it("the volume", () => {
		const image = volume();
		expect(renameVolume(image, "work disk")).toBe("WORK.DISK");
		expect(readDirectory(image).name).toBe("WORK.DISK");
	});

	it("through the format: a file, a directory, the volume; the new id", () => {
		const image = volume();
		const edit = () => apple2Format.open(image.data, "t.po", null)!.edit!;
		expect(edit().renameName("my file")).toBe("MY.FILE");
		expect(edit().rename("/T/SUB/INNER", "song")).toBe("/T/SUB/SONG");
		expect(edit().rename("/T/SUB", "music")).toBe("/T/MUSIC");
		expect(edit().rename("/T", "hd")).toBe("/HD");
		expect(apple2Format.open(image.data, "t.po", null)!.readFile("/HD/MUSIC/SONG")?.data).toEqual(bytes(3000));
		expect(() => edit().rename("/HD/NONE/X", "Y")).toThrow(/No \/HD\/NONE\/X/);
	});
});

describe("ProDOS type, aux type, lock", () => {
	const volume = () => {
		const image = new DiskImage(formatVolume(280, "T"), "prodos");
		addSubdirectory(image);
		addFile(image, 2, file("TOP", 10));
		return image;
	};
	const top = (image: DiskImage) => readDirectory(image).entries.find((e) => e.name === "TOP")!;

	it("sets what is given, the rest as it was", () => {
		const image = volume();
		setEntryInfo(image, 2, "TOP", { fileType: 0x04, auxType: 0x0050 });
		expect(top(image)).toMatchObject({ fileType: 0x04, auxType: 0x0050, access: 0xe3, eof: 10 });
		setEntryInfo(image, 2, "TOP", { locked: true });
		expect(top(image)).toMatchObject({ fileType: 0x04, auxType: 0x0050, access: 0x21 });
		setEntryInfo(image, 2, "TOP", { locked: false });
		expect(top(image).access).toBe(0xe3);
	});

	it("a directory keeps its type; a file isn't made one; no such entry: an error", () => {
		const image = volume();
		expect(() => setEntryInfo(image, 2, "SUB", { fileType: 0x06 })).toThrow(/a directory's type/);
		expect(() => setEntryInfo(image, 2, "TOP", { fileType: 0x0f })).toThrow(/made a directory/);
		expect(() => setEntryInfo(image, 2, "NONE", { locked: true })).toThrow(/isn't in the directory/);
		setEntryInfo(image, 2, "SUB", { fileType: 0x0f, locked: false });
		expect(readDirectory(image).entries.find((e) => e.name === "SUB")).toMatchObject({ fileType: 0x0f });
	});

	it("through the format: an entry's info, set by its id; the volume has none", () => {
		const image = volume();
		const edit = () => apple2Format.open(image.data, "t.po", null)!.edit!;
		expect(edit().info("/T/TOP")).toEqual({
			name: "TOP",
			fileType: 0x06,
			auxType: 0x2000,
			locked: false,
			typeFixed: false,
		});
		expect(edit().info("/T/SUB")).toMatchObject({ fileType: 0x0f, typeFixed: true });
		expect(edit().info("/T")).toBeNull();
		edit().setInfo("/T/TOP", { fileType: 0xfc, auxType: 0x0801, locked: true });
		expect(edit().info("/T/TOP")).toMatchObject({ fileType: 0xfc, auxType: 0x0801, locked: true });
		expect(() => edit().setInfo("/T", { locked: true })).toThrow(/No \/T/);
	});
});

describe("ProDOS moving", () => {
	/** A subdirectory made in the directory `parentKey`: its key block */
	const makeDir = (image: DiskImage, parentKey: number, name: string) => {
		addFile(image, parentKey, { ...file(name, 512, 0x0f, 0), data: new Uint8Array(512) });
		const entry = readDirectory(image, parentKey).entries.find((e) => e.name === name)!;
		const b = image.readBlock(entry.block).slice();
		const at = 4 + entry.index * 0x27;
		b[at] = 0xd0 | name.length;
		image.writeBlock(entry.block, b);
		const key = new Uint8Array(512);
		key[4] = 0xe0 | name.length;
		key.set(
			[...name].map((c) => c.charCodeAt(0)),
			5,
		);
		key[4 + 0x10] = 0x75;
		key.set([0x27, 0x0d], 4 + 0x1f);
		key.set([entry.block & 0xff, entry.block >> 8, entry.index + 1, 0x27], 4 + 0x23);
		image.writeBlock(entry.keyPointer, key);
		return entry.keyPointer;
	};
	const volume = () => {
		const image = new DiskImage(formatVolume(280, "T"), "prodos");
		const a = makeDir(image, 2, "A");
		const b = makeDir(image, 2, "B");
		const inner = makeDir(image, a, "INNER");
		addFile(image, 2, file("TOP", 3000));
		addFile(image, inner, file("DEEP", 10));
		return { image, a, b, inner };
	};
	const names = (image: DiskImage, key: number) => readDirectory(image, key).entries.map((e) => e.name);

	it("a file: its entry moved, its data and blocks the same, the counts", () => {
		const { image, b } = volume();
		const free = freeBlocks(image);
		moveEntry(image, 2, "TOP", b);
		expect(names(image, 2)).toEqual(["A", "B"]);
		expect(readDirectory(image).fileCount).toBe(2);
		const sub = readDirectory(image, b);
		expect(sub.fileCount).toBe(1);
		expect(sub.entries[0]).toMatchObject({ name: "TOP", eof: 3000 });
		expect(readFile(image, sub.entries[0]!).data).toEqual(bytes(3000));
		expect(freeBlocks(image)).toBe(free);
		moveEntry(image, b, "TOP", 2);
		expect(names(image, 2)).toEqual(["A", "B", "TOP"]);
	});

	it("a directory and all it holds: its header points to its new parent", () => {
		const { image, a, b, inner } = volume();
		moveEntry(image, a, "INNER", b);
		expect(names(image, a)).toEqual([]);
		expect(names(image, b)).toEqual(["INNER"]);
		expect(names(image, inner)).toEqual(["DEEP"]);
		expect(findPath(image, "/T/B/INNER/DEEP").entry).toMatchObject({ eof: 10 });
		// Its header: renaming it (which reads its parent entry back through it) works
		setEntryInfo(image, b, "INNER", { locked: false });
		renameEntry(image, b, "INNER", "IN2");
		expect(names(image, b)).toEqual(["IN2"]);
		expect(readDirectory(image, inner).name).toBe("IN2");
	});

	it("into itself or one it holds, a name taken, locked, no such entry: an error, nothing written", () => {
		const { image, a, inner } = volume();
		addFile(image, a, file("TOP", 1));
		addFile(image, 2, { ...file("LOCKED", 1), locked: true });
		const before = image.data.slice();
		expect(() => moveEntry(image, 2, "A", inner)).toThrow(/A can't be moved into itself/);
		expect(() => moveEntry(image, 2, "A", a)).toThrow(/A can't be moved into itself/);
		expect(() => moveEntry(image, 2, "TOP", a)).toThrow(/TOP is already in A/);
		expect(() => moveEntry(image, 2, "LOCKED", a)).toThrow(/LOCKED is locked/);
		expect(() => moveEntry(image, 2, "NONE", a)).toThrow(/NONE isn't in the directory/);
		expect(image.data).toEqual(before);
	});

	it("a full directory grows a block; the full volume directory: an error", () => {
		const { image, a, b } = volume();
		for (let i = 0; i < 11; i++) addFile(image, a, file(`F${i}`, 1));
		const free = freeBlocks(image) ?? 0;
		moveEntry(image, 2, "TOP", a);
		expect(readDirectory(image, a).blocks).toHaveLength(2);
		expect(freeBlocks(image)).toBe(free - 1);
		expect(names(image, a)).toContain("TOP");
		for (let i = 0; i < 49; i++) addFile(image, 2, file(`V${i}`, 1));
		expect(() => moveEntry(image, a, "TOP", 2)).toThrow(/volume directory is full/);
		moveEntry(image, a, "TOP", b);
	});

	it("through the format: by id, the new id", () => {
		const { image } = volume();
		const edit = () => apple2Format.open(image.data, "t.po", null)!.edit!;
		expect(edit().move!("/T/TOP", "/T/A/INNER")).toBe("/T/A/INNER/TOP");
		expect(edit().move!("/T/A/INNER", "/T")).toBe("/T/INNER");
		expect(names(image, 2)).toEqual(["A", "B", "INNER"]);
		expect(() => edit().move!("/T", "/T/A")).toThrow(/No \/T/);
		expect(() => edit().move!("/T/B", "/T/NONE")).toThrow(/No directory \/T\/NONE/);
	});
});
