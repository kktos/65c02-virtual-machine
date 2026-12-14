// ProDOS, writing: a blank volume, a file added to a directory (seedling / sapling / tree, a full subdirectory
// growing a block). Beneath Apple ProDOS, chapter 4 / ProDOS 8 Technical Reference Manual, appendix B.
// Blocks are read with `.slice()` before being changed: `readBlock` gives a view of the image or a copy,
// depending on the sector order, and `writeBlock` puts them back either way.

import { BLOCK_SIZE, DiskImage } from "./diskImage";
import {
	isDirectory,
	type ProdosDirectory,
	type ProdosEntry,
	readBitmap,
	readDirectory,
	readFile,
	VOLUME_DIR_BLOCK,
} from "./prodos";

const VOLUME_DIR_BLOCKS = 4;
const BITMAP_BLOCK = VOLUME_DIR_BLOCK + VOLUME_DIR_BLOCKS;
const ENTRY_LENGTH = 0x27;
const ENTRIES_PER_BLOCK = 0x0d;
const BLOCKS_PER_BITMAP = BLOCK_SIZE * 8;
export const MAX_NAME_LENGTH = 15;
/** The largest file: the EOF has 3 bytes */
export const MAX_EOF = 0xffffff;
/** Access: destroy, rename, backup, write, read / read only (and backup) */
const ACCESS_UNLOCKED = 0xe3;
const ACCESS_LOCKED = 0x21;

const STORAGE_SEEDLING = 1;
const STORAGE_SAPLING = 2;
const STORAGE_TREE = 3;

/** A file to write: its bytes, its ProDOS type and aux type */
export type ProdosNewFile = { name: string; data: Uint8Array; fileType: number; auxType: number; locked: boolean };

/**
 * A ProDOS name: a letter, then letters, digits and periods, 15 at most, upper case. What else is in a name
 * (spaces, punctuation: DOS 3.3 names) becomes a period; one not starting with a letter gets an "F" in front.
 */
export function prodosName(name: string) {
	let n = name
		.toUpperCase()
		.replace(/[^A-Z0-9.]+/g, ".")
		.replace(/^\.+/, "");
	if (!/^[A-Z]/.test(n)) n = `F${n}`;
	return n.slice(0, MAX_NAME_LENGTH).replace(/\.+$/, "");
}

/** yyyyyyym mmmddddd 000hhhhh 00mmmmmm: what `prodosDate` reads */
export function prodosDateBytes(d: Date) {
	const date = ((d.getFullYear() % 100) << 9) | ((d.getMonth() + 1) << 5) | d.getDate();
	return [date & 0xff, date >> 8, d.getMinutes(), d.getHours()];
}

const setWord = (b: Uint8Array, at: number, value: number) => {
	b[at] = value & 0xff;
	b[at + 1] = (value >> 8) & 0xff;
};
const word = (b: Uint8Array, at: number) => b[at] | (b[at + 1] << 8);

const setName = (b: Uint8Array, at: number, storageType: number, name: string) => {
	b[at] = (storageType << 4) | name.length;
	for (let i = 0; i < MAX_NAME_LENGTH; i++) b[at + 1 + i] = i < name.length ? name.charCodeAt(i) : 0;
};

/**
 * A blank volume of `totalBlocks` blocks, in ProDOS order: boot blocks 0-1 (`bootBlocks`, 1024 bytes, else zeros:
 * it doesn't boot), the volume directory in blocks 2-5, the bitmap from block 6.
 */
export function formatVolume(totalBlocks: number, volumeName: string, now = new Date(), bootBlocks?: Uint8Array) {
	const name = prodosName(volumeName);
	const data = new Uint8Array(totalBlocks * BLOCK_SIZE);
	if (bootBlocks) data.set(bootBlocks.subarray(0, 2 * BLOCK_SIZE));

	for (let i = 0; i < VOLUME_DIR_BLOCKS; i++) {
		const block = data.subarray((VOLUME_DIR_BLOCK + i) * BLOCK_SIZE, (VOLUME_DIR_BLOCK + i + 1) * BLOCK_SIZE);
		setWord(block, 0, i ? VOLUME_DIR_BLOCK + i - 1 : 0);
		setWord(block, 2, i < VOLUME_DIR_BLOCKS - 1 ? VOLUME_DIR_BLOCK + i + 1 : 0);
	}
	const header = data.subarray(VOLUME_DIR_BLOCK * BLOCK_SIZE + 4);
	setName(header, 0, 0xf, name);
	header.set(prodosDateBytes(now), 0x18);
	header[0x1e] = 0xc3;
	header[0x1f] = ENTRY_LENGTH;
	header[0x20] = ENTRIES_PER_BLOCK;
	setWord(header, 0x23, BITMAP_BLOCK);
	setWord(header, 0x25, totalBlocks);

	// 1 = free, MSB first; the boot blocks, the directory and the bitmap itself are used
	const bitmap = data.subarray(BITMAP_BLOCK * BLOCK_SIZE);
	const firstFree = BITMAP_BLOCK + Math.ceil(totalBlocks / BLOCKS_PER_BITMAP);
	for (let block = firstFree; block < totalBlocks; block++) bitmap[block >> 3] |= 0x80 >> (block & 7);
	return data;
}

/** The blocks a file of `eof` bytes takes: its data blocks, its index blocks (none for a seedling) */
export function fileBlocks(eof: number) {
	const data = Math.max(1, Math.ceil(eof / BLOCK_SIZE));
	const index = data === 1 ? 0 : data <= 256 ? 1 : 1 + Math.ceil(data / 256);
	return { data, index, total: data + index };
}

/** The volume's free blocks, taken one after the other, written back by `commit` */
function allocator(image: DiskImage) {
	const volume = readDirectory(image);
	const bitmap = readBitmap(image, volume);
	if (!bitmap) throw new Error("No volume bitmap");
	const free = bitmap.free;
	let left = bitmap.freeBlocks;
	let next = 0;
	return {
		get left() {
			return left;
		},
		take() {
			while (next < free.length && !free[next]) next++;
			if (next >= free.length) throw new Error("Disk full");
			free[next] = false;
			left--;
			return next++;
		},
		commit() {
			bitmap.blocks.forEach((block, n) => {
				const b = new Uint8Array(BLOCK_SIZE);
				for (let i = 0; i < BLOCKS_PER_BITMAP; i++)
					if (free[n * BLOCKS_PER_BITMAP + i]) b[i >> 3] |= 0x80 >> (i & 7);
				image.writeBlock(block, b);
			});
		},
	};
}

type Slot = { block: number; index: number };

/** A free entry of the directory; none: null, and where a new block would link from (its last block) */
function freeSlot(image: DiskImage, keyBlock: number) {
	const dir = readDirectory(image, keyBlock);
	if (dir.error) throw new Error(dir.error);
	for (const block of dir.blocks) {
		const b = image.readBlock(block);
		for (let index = block === keyBlock ? 1 : 0; index < ENTRIES_PER_BLOCK; index++)
			if (b[4 + index * ENTRY_LENGTH] >> 4 === 0) return { dir, slot: { block, index } as Slot | null };
	}
	return { dir, slot: null };
}

/** Where a subdirectory's own entry is in its parent: from its header, checked against the key pointer */
function parentEntry(image: DiskImage, keyBlock: number): Slot {
	const header = image.readBlock(keyBlock).subarray(4);
	const parent = word(header, 0x23);
	const number = header[0x25];
	if (parent <= 0 || parent >= image.blockCount) throw new Error(`Subdirectory ${keyBlock}: bad parent block`);
	const b = image.readBlock(parent);
	const keyOf = (index: number) => word(b, 4 + index * ENTRY_LENGTH + 0x11);
	// The entry number counts from 1 (the header of a key block is entry 1)
	if (number >= 1 && number <= ENTRIES_PER_BLOCK && keyOf(number - 1) === keyBlock)
		return { block: parent, index: number - 1 };
	for (let index = 0; index < ENTRIES_PER_BLOCK; index++)
		if (keyOf(index) === keyBlock) return { block: parent, index };
	throw new Error(`Subdirectory ${keyBlock}: its entry isn't in its parent`);
}

/** A subdirectory with no free entry: one more block, linked after its last, its entry in the parent updated */
function growDirectory(image: DiskImage, keyBlock: number, lastBlock: number, take: () => number): Slot {
	const block = take();
	const fresh = new Uint8Array(BLOCK_SIZE);
	setWord(fresh, 0, lastBlock);
	image.writeBlock(block, fresh);
	const last = image.readBlock(lastBlock).slice();
	setWord(last, 2, block);
	image.writeBlock(lastBlock, last);

	const at = parentEntry(image, keyBlock);
	const parent = image.readBlock(at.block).slice();
	const entry = parent.subarray(4 + at.index * ENTRY_LENGTH);
	setWord(entry, 0x13, word(entry, 0x13) + 1);
	const eof = entry[0x15] | (entry[0x16] << 8) | (entry[0x17] << 16);
	const grown = eof + BLOCK_SIZE;
	entry[0x15] = grown & 0xff;
	entry[0x16] = (grown >> 8) & 0xff;
	entry[0x17] = (grown >> 16) & 0xff;
	image.writeBlock(at.block, parent);
	return { block, index: 0 };
}

/** The file's bytes in data blocks, under an index (sapling) or a master index (tree): its key block, storage */
function writeData(image: DiskImage, data: Uint8Array, take: () => number) {
	const { data: count } = fileBlocks(data.length);
	const blocks: number[] = [];
	for (let i = 0; i < count; i++) {
		const block = take();
		image.writeBlock(block, data.subarray(i * BLOCK_SIZE, (i + 1) * BLOCK_SIZE));
		blocks.push(block);
	}
	const writeIndex = (pointers: number[]) => {
		const block = take();
		const b = new Uint8Array(BLOCK_SIZE);
		pointers.forEach((p, i) => {
			b[i] = p & 0xff;
			b[i + 256] = p >> 8;
		});
		image.writeBlock(block, b);
		return block;
	};
	if (count === 1) return { key: blocks[0] as number, storage: STORAGE_SEEDLING };
	if (count <= 256) return { key: writeIndex(blocks), storage: STORAGE_SAPLING };
	const indexes: number[] = [];
	for (let i = 0; i < count; i += 256) indexes.push(writeIndex(blocks.slice(i, i + 256)));
	return { key: writeIndex(indexes), storage: STORAGE_TREE };
}

/**
 * Adds a file to the directory whose key block is `keyBlock`; the name it got (`prodosName`). Nothing is written
 * when it can't be (the name taken, not enough room, a full volume directory): an error says why.
 */
export function addFile(image: DiskImage, keyBlock: number, file: ProdosNewFile, now = new Date()) {
	const name = prodosName(file.name);
	if (file.data.length > MAX_EOF) throw new Error(`${name}: too big for ProDOS (${file.data.length} bytes)`);
	const { dir, slot: found } = freeSlot(image, keyBlock);
	if (dir.entries.some((e) => e.name === name)) throw new Error(`${name} is already in the directory`);
	if (!found && dir.isVolume) throw new Error("The volume directory is full (51 entries)");

	const blocks = allocator(image);
	const needed = fileBlocks(file.data.length).total + (found ? 0 : 1);
	if (needed > blocks.left) throw new Error(`${name}: ${needed} blocks needed, ${blocks.left} free`);
	const take = () => blocks.take();

	const slot = found ?? growDirectory(image, keyBlock, dir.blocks[dir.blocks.length - 1] as number, take);
	const { key, storage } = writeData(image, file.data, take);

	const b = image.readBlock(slot.block).slice();
	const e = b.subarray(4 + slot.index * ENTRY_LENGTH, 4 + (slot.index + 1) * ENTRY_LENGTH);
	e.fill(0);
	setName(e, 0, storage, name);
	e[0x10] = file.fileType & 0xff;
	setWord(e, 0x11, key);
	setWord(e, 0x13, fileBlocks(file.data.length).total);
	e[0x15] = file.data.length & 0xff;
	e[0x16] = (file.data.length >> 8) & 0xff;
	e[0x17] = (file.data.length >> 16) & 0xff;
	const date = prodosDateBytes(now);
	e.set(date, 0x18);
	e[0x1e] = file.locked ? ACCESS_LOCKED : ACCESS_UNLOCKED;
	setWord(e, 0x1f, file.auxType);
	e.set(date, 0x21);
	setWord(e, 0x25, keyBlock);
	image.writeBlock(slot.block, b);

	const keyBlockBytes = image.readBlock(keyBlock).slice();
	setWord(keyBlockBytes, 4 + 0x21, word(keyBlockBytes, 4 + 0x21) + 1);
	image.writeBlock(keyBlock, keyBlockBytes);

	blocks.commit();
	return name;
}

/** Storage types a file's entry can have: seedling, sapling, tree, extended (a data and a resource fork) */
const FILE_STORAGE = [STORAGE_SEEDLING, STORAGE_SAPLING, STORAGE_TREE, 5];
/** Access: may be destroyed */
const ACCESS_DESTROY = 0x80;

/**
 * Where a pathname leads: the directory it is in (its key block) and the name in it, with its entry if there is
 * one. `/VOLUME/DIR/NAME` (the volume's name checked) or `DIR/NAME` from the volume directory; any case.
 */
export function findPath(image: DiskImage, path: string) {
	const parts = path.toUpperCase().split("/");
	const volume = readDirectory(image);
	if (path.startsWith("/")) {
		parts.shift();
		const name = parts.shift();
		if (name !== volume.name) throw new Error(`No volume /${name ?? ""} in the drive: it is /${volume.name}`);
	}
	const name = parts.pop();
	if (!name) throw new Error(`${path}: no file name`);
	let dir = volume;
	for (const part of parts) {
		const entry = dir.entries.find((e) => e.name === part);
		if (!entry || !isDirectory(entry)) throw new Error(`${path}: no directory ${part}`);
		dir = readDirectory(image, entry.keyPointer);
		if (dir.error) throw new Error(`${path}: ${dir.error}`);
	}
	return { keyBlock: dir.keyBlock, name, entry: dir.entries.find((e) => e.name === name) };
}

/**
 * Deletes a file (not a directory) of the directory whose key block is `keyBlock`: its blocks freed, its entry
 * emptied, the directory's file count down by one. A locked file (no destroy access): an error.
 */
export function deleteFile(image: DiskImage, keyBlock: number, name: string) {
	const dir = readDirectory(image, keyBlock);
	if (dir.error) throw new Error(dir.error);
	const entry = dir.entries.find((e) => e.name === name);
	if (!entry) throw new Error(`${name} isn't in the directory`);
	if (!FILE_STORAGE.includes(entry.storageType)) throw new Error(`${name} isn't a file`);
	if (!(entry.access & ACCESS_DESTROY)) throw new Error(`${name} is locked`);

	const content = readFile(image, entry);
	if (content.error) throw new Error(`${name}: ${content.error}`);
	removeEntry(image, keyBlock, entry, [
		...content.indexBlocks,
		...content.dataBlocks,
		...(content.resourceBlocks ?? []),
	]);
}

/** Reclaim the old file's blocks, committing the replacement only if it can be written. */
export function replaceFile(image: DiskImage, keyBlock: number, file: ProdosNewFile, now: Date) {
	const draft = new DiskImage(image.data.slice(), image.order);
	deleteFile(draft, keyBlock, prodosName(file.name));
	const name = addFile(draft, keyBlock, file, now);
	image.data.set(draft.data);
	return name;
}

/**
 * Deletes a subdirectory of the directory whose key block is `keyBlock` (ProDOS's DESTROY): its blocks freed, its
 * entry emptied. `withContents`: what it holds deleted first, once nothing in it is found locked (or unreadable):
 * then nothing is written. Else one not empty: an error.
 */
export function deleteDirectory(image: DiskImage, keyBlock: number, name: string, withContents = false) {
	const dir = readDirectory(image, keyBlock);
	if (dir.error) throw new Error(dir.error);
	const entry = dir.entries.find((e) => e.name === name);
	if (!entry) throw new Error(`${name} isn't in the directory`);
	if (!isDirectory(entry)) throw new Error(`${name} isn't a directory`);
	if (!(entry.access & ACCESS_DESTROY)) throw new Error(`${name} is locked`);
	const sub = readDirectory(image, entry.keyPointer);
	if (sub.error) throw new Error(`${name}: ${sub.error}`);
	if (sub.entries.length) {
		if (!withContents) throw new Error(`${name} isn't empty`);
		checkDeletable(image, sub, name);
		for (const e of sub.entries)
			if (isDirectory(e)) deleteDirectory(image, sub.keyBlock, e.name, true);
			else deleteFile(image, sub.keyBlock, e.name);
	}
	removeEntry(image, keyBlock, entry, sub.blocks);
}

/** Everything a directory holds, all the way down, can be deleted: else an error, its path and why */
function checkDeletable(image: DiskImage, dir: ProdosDirectory, path: string) {
	for (const e of dir.entries) {
		const at = `${path}/${e.name}`;
		if (!(e.access & ACCESS_DESTROY)) throw new Error(`${at} is locked`);
		if (isDirectory(e)) {
			const sub = readDirectory(image, e.keyPointer);
			if (sub.error) throw new Error(`${at}: ${sub.error}`);
			checkDeletable(image, sub, at);
		} else if (!FILE_STORAGE.includes(e.storageType)) throw new Error(`${at} isn't a file`);
		else {
			const content = readFile(image, e);
			if (content.error) throw new Error(`${at}: ${content.error}`);
		}
	}
}

/** An entry of the directory whose key block is `keyBlock` taken out: its blocks freed, the file count down */
function removeEntry(image: DiskImage, keyBlock: number, entry: { block: number; index: number }, blocks: number[]) {
	const volume = readDirectory(image);
	const bitmap = readBitmap(image, volume);
	if (!bitmap) throw new Error("No volume bitmap");
	for (const block of blocks) if (block > 0 && block < bitmap.free.length) bitmap.free[block] = true;
	bitmap.blocks.forEach((block, n) => {
		const b = new Uint8Array(BLOCK_SIZE);
		for (let i = 0; i < BLOCKS_PER_BITMAP; i++)
			if (bitmap.free[n * BLOCKS_PER_BITMAP + i]) b[i >> 3] |= 0x80 >> (i & 7);
		image.writeBlock(block, b);
	});

	const b = image.readBlock(entry.block).slice();
	b[4 + entry.index * ENTRY_LENGTH] = 0;
	image.writeBlock(entry.block, b);
	const keyBlockBytes = image.readBlock(keyBlock).slice();
	setWord(keyBlockBytes, 4 + 0x21, word(keyBlockBytes, 4 + 0x21) - 1);
	image.writeBlock(keyBlock, keyBlockBytes);
}

/** Access: may be renamed */
const ACCESS_RENAME = 0x40;
/** A strict ProDOS name: what `prodosName` makes */
const isProdosName = (name: string) => /^[A-Z][A-Z0-9.]{0,14}$/.test(name);

/**
 * GS/OS keeps a name's lower case letters in a word (bit 15 on: the case bits): stale after a rename, cleared,
 * the name all upper case then
 */
const clearCaseBits = (b: Uint8Array, at: number) => {
	if (b[at + 1] & 0x80) b.fill(0, at, at + 2);
};

/**
 * Renames an entry of the directory whose key block is `keyBlock`: a file, or a subdirectory (its header too);
 * the name it got (`prodosName`). A name taken, a locked entry (no rename access): an error, nothing written.
 */
export function renameEntry(image: DiskImage, keyBlock: number, oldName: string, newName: string) {
	const name = prodosName(newName);
	if (!isProdosName(name)) throw new Error(`${newName}: not a ProDOS name`);
	const dir = readDirectory(image, keyBlock);
	if (dir.error) throw new Error(dir.error);
	const entry = dir.entries.find((e) => e.name === oldName);
	if (!entry) throw new Error(`${oldName} isn't in the directory`);
	if (name === oldName) return name;
	if (dir.entries.some((e) => e.name === name)) throw new Error(`${name} is already in the directory`);
	if (!(entry.access & ACCESS_RENAME)) throw new Error(`${oldName} is locked`);

	if (isDirectory(entry)) {
		if (entry.keyPointer <= 0 || entry.keyPointer >= image.blockCount)
			throw new Error(`${oldName}: bad key block ${entry.keyPointer}`);
		const key = image.readBlock(entry.keyPointer).slice();
		if (key[4] >> 4 !== 0xe) throw new Error(`${oldName}: block ${entry.keyPointer} isn't its header`);
		setName(key, 4, 0xe, name);
		clearCaseBits(key, 4 + 0x1c);
		image.writeBlock(entry.keyPointer, key);
	}
	const b = image.readBlock(entry.block).slice();
	const at = 4 + entry.index * ENTRY_LENGTH;
	setName(b, at, entry.storageType, name);
	clearCaseBits(b, at + 0x1c);
	image.writeBlock(entry.block, b);
	return name;
}

/** Renames the volume: its directory's header; the name it got (`prodosName`) */
export function renameVolume(image: DiskImage, newName: string) {
	const name = prodosName(newName);
	if (!isProdosName(name)) throw new Error(`${newName}: not a ProDOS name`);
	const b = image.readBlock(VOLUME_DIR_BLOCK).slice();
	if (b[4] >> 4 !== 0xf) throw new Error("No volume directory header");
	setName(b, 4, 0xf, name);
	clearCaseBits(b, 4 + 0x1a);
	image.writeBlock(VOLUME_DIR_BLOCK, b);
	return name;
}

/** Access: destroy, rename, write: what a locked entry hasn't */
const ACCESS_UNLOCK_BITS = 0xc2;
const FILE_TYPE_DIR = 0x0f;

/**
 * Sets an entry's file type, aux type, lock (access: destroy, rename, write off / on, read and backup kept), in the
 * directory whose key block is `keyBlock`: what `change` gives. A directory keeps its type (DIR). ProDOS's
 * SET_FILE_INFO: a locked entry can be changed.
 */
export function setEntryInfo(
	image: DiskImage,
	keyBlock: number,
	name: string,
	change: { fileType?: number; auxType?: number; locked?: boolean },
) {
	const dir = readDirectory(image, keyBlock);
	if (dir.error) throw new Error(dir.error);
	const entry = dir.entries.find((e) => e.name === name);
	if (!entry) throw new Error(`${name} isn't in the directory`);
	if (change.fileType !== undefined && change.fileType !== entry.fileType) {
		if (isDirectory(entry)) throw new Error(`${name}: a directory's type can't be changed`);
		if (change.fileType === FILE_TYPE_DIR) throw new Error(`${name}: a file can't be made a directory`);
		if (change.fileType < 0 || change.fileType > 0xff) throw new Error(`${name}: no type ${change.fileType}`);
	}
	if (change.auxType !== undefined && (change.auxType < 0 || change.auxType > 0xffff))
		throw new Error(`${name}: no aux type ${change.auxType}`);

	const b = image.readBlock(entry.block).slice();
	const at = 4 + entry.index * ENTRY_LENGTH;
	if (change.fileType !== undefined && !isDirectory(entry)) b[at + 0x10] = change.fileType;
	if (change.auxType !== undefined) setWord(b, at + 0x1f, change.auxType);
	if (change.locked !== undefined)
		b[at + 0x1e] = change.locked ? b[at + 0x1e] & ~ACCESS_UNLOCK_BITS : b[at + 0x1e] | ACCESS_UNLOCK_BITS;
	image.writeBlock(entry.block, b);
}

/** The key blocks of a directory and of all the directories it holds, all the way down */
function directoryTree(image: DiskImage, keyBlock: number, found = new Set<number>()) {
	if (found.has(keyBlock)) return found;
	found.add(keyBlock);
	const dir = readDirectory(image, keyBlock);
	if (dir.error) throw new Error(dir.error);
	for (const e of dir.entries) if (isDirectory(e)) directoryTree(image, e.keyPointer, found);
	return found;
}

/**
 * Moves an entry (a file, or a subdirectory and all it holds) of the directory whose key block is `fromKey` to the
 * one whose key block is `toKey`: its entry moved, no data block; a subdirectory's header points to its new parent.
 * The name taken there, a locked entry (no rename access), a directory into itself or one it holds, a full volume
 * directory: an error, nothing written.
 */
export function moveEntry(image: DiskImage, fromKey: number, name: string, toKey: number) {
	const from = readDirectory(image, fromKey);
	if (from.error) throw new Error(from.error);
	const entry = from.entries.find((e) => e.name === name);
	if (!entry) throw new Error(`${name} isn't in the directory`);
	if (fromKey === toKey) return;
	if (!(entry.access & ACCESS_RENAME)) throw new Error(`${name} is locked`);
	if (isDirectory(entry) && directoryTree(image, entry.keyPointer).has(toKey))
		throw new Error(`${name} can't be moved into itself`);

	const { dir: to, slot: found } = freeSlot(image, toKey);
	if (to.entries.some((e) => e.name === name)) throw new Error(`${name} is already in ${to.name}`);
	if (!found && to.isVolume) throw new Error("The volume directory is full (51 entries)");
	const bytes = image
		.readBlock(entry.block)
		.slice(4 + entry.index * ENTRY_LENGTH, 4 + (entry.index + 1) * ENTRY_LENGTH);

	let slot = found;
	if (!slot) {
		const blocks = allocator(image);
		if (blocks.left < 1) throw new Error(`${to.name} is full and the disk too`);
		slot = growDirectory(image, toKey, to.blocks[to.blocks.length - 1] as number, () => blocks.take());
		blocks.commit();
	}

	setWord(bytes, 0x25, toKey);
	const b = image.readBlock(slot.block).slice();
	b.set(bytes, 4 + slot.index * ENTRY_LENGTH);
	image.writeBlock(slot.block, b);
	const toKeyBytes = image.readBlock(toKey).slice();
	setWord(toKeyBytes, 4 + 0x21, word(toKeyBytes, 4 + 0x21) + 1);
	image.writeBlock(toKey, toKeyBytes);

	if (isDirectory(entry)) {
		const header = image.readBlock(entry.keyPointer).slice();
		setWord(header, 4 + 0x23, slot.block);
		header[4 + 0x25] = slot.index + 1;
		image.writeBlock(entry.keyPointer, header);
	}

	// Read again: growing the target may have changed the block the entry was in (the target's own entry)
	const old = image.readBlock(entry.block).slice();
	old.fill(0, 4 + entry.index * ENTRY_LENGTH, 4 + (entry.index + 1) * ENTRY_LENGTH);
	image.writeBlock(entry.block, old);
	const fromKeyBytes = image.readBlock(fromKey).slice();
	setWord(fromKeyBytes, 4 + 0x21, word(fromKeyBytes, 4 + 0x21) - 1);
	image.writeBlock(fromKey, fromKeyBytes);
}

/**
 * Moves an entry one place up (`delta` -1) or down (+1) among the entries of the directory whose key block is
 * `keyBlock`: it swaps places with its neighbour (the empty slots between are skipped), as ProDOS looks for a
 * file in the order of the slots. A subdirectory's header points to its entry in the parent: updated. The first
 * or last one can't go further: an error, nothing written.
 */
export function reorderEntry(image: DiskImage, keyBlock: number, name: string, delta: -1 | 1) {
	const dir = readDirectory(image, keyBlock);
	if (dir.error) throw new Error(dir.error);
	const at = dir.entries.findIndex((e) => e.name === name);
	if (at < 0) throw new Error(`${name} isn't in the directory`);
	const a = dir.entries[at] as ProdosEntry;
	const other = dir.entries[at + delta];
	if (!other) throw new Error(`${name} is already ${delta < 0 ? "first" : "last"}`);

	const blocks = new Map<number, Uint8Array>();
	const blockOf = (block: number) => {
		let b = blocks.get(block);
		if (!b) blocks.set(block, (b = image.readBlock(block).slice()));
		return b;
	};
	const offset = (e: ProdosEntry) => 4 + e.index * ENTRY_LENGTH;
	const bytesA = blockOf(a.block).slice(offset(a), offset(a) + ENTRY_LENGTH);
	const bytesB = blockOf(other.block).slice(offset(other), offset(other) + ENTRY_LENGTH);
	blockOf(a.block).set(bytesB, offset(a));
	blockOf(other.block).set(bytesA, offset(other));
	for (const [block, b] of blocks) image.writeBlock(block, b);

	// A subdirectory knows where its entry is (the entry number counts from 1)
	for (const [e, to] of [
		[a, other],
		[other, a],
	] as const)
		if (isDirectory(e)) {
			const header = image.readBlock(e.keyPointer).slice();
			setWord(header, 4 + 0x23, to.block);
			header[4 + 0x25] = to.index + 1;
			image.writeBlock(e.keyPointer, header);
		}
}
