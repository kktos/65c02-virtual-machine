// DOS 3.3, writing in place: a catalog entry's name, type and lock (the file's sectors untouched), a file deleted.
// Beneath Apple DOS, chapter 4: an entry is 35 bytes, the type byte at +2 (bit 7: locked), the name at +3
// (30 characters, high bit on, padded with spaces).

import type { DiskImage } from "./diskImage";
import { type Dos33Catalog, type Dos33File, readFile, VTOC } from "./dos33";

export const DOS33_MAX_NAME_LENGTH = 30;
const ENTRY_AT = 0x0b;
const ENTRY_LENGTH = 0x23;
const LOCKED = 0x80;

/** The types (the type byte's low 7 bits), as `readCatalog` names them: T I A B S R a b */
export const DOS33_TYPE_BYTES: Record<string, number> = {
	T: 0x00,
	I: 0x01,
	A: 0x02,
	B: 0x04,
	S: 0x08,
	R: 0x10,
	a: 0x20,
	b: 0x40,
};

/**
 * A DOS 3.3 name: upper case, 30 characters at most, no comma (it ends a name in a command), no control
 * characters, the spaces at its end dropped (the padding)
 */
export function dos33Name(name: string) {
	return (
		name
			.toUpperCase()
			// oxlint-disable-next-line no-control-regex -- control characters dropped
			.replace(/[,\x00-\x1f\x7f-￿]/g, "")
			.trim()
			.slice(0, DOS33_MAX_NAME_LENGTH)
			.trimEnd()
	);
}

const entryOffset = (file: Dos33File) => ENTRY_AT + file.entry.index * ENTRY_LENGTH;

const writeEntryByte = (image: DiskImage, file: Dos33File, at: number, bytes: ArrayLike<number>) => {
	const { track, sector } = file.entry;
	image.data.set(bytes, image.sectorOffset(track, sector) + entryOffset(file) + at);
};

/**
 * Renames a file of the catalog: the name it got (`dos33Name`). A name taken (by a file not deleted), a locked
 * file, a deleted one, a name not starting with a letter: an error, nothing written.
 */
export function renameDos33File(image: DiskImage, catalog: Dos33Catalog, file: Dos33File, newName: string) {
	const name = dos33Name(newName);
	if (!/^[A-Z]/.test(name)) throw new Error(`${newName}: a DOS 3.3 name starts with a letter`);
	if (file.deleted) throw new Error(`${file.name} is deleted`);
	if (name === file.name) return name;
	if (file.locked) throw new Error(`${file.name} is locked`);
	if (catalog.files.some((f) => f !== file && !f.deleted && f.name === name))
		throw new Error(`${name} is already in the catalog`);
	writeEntryByte(
		image,
		file,
		3,
		Array.from(name.padEnd(DOS33_MAX_NAME_LENGTH, " "), (c) => c.charCodeAt(0) | 0x80),
	);
	return name;
}

/** Sets a file's type (a value of `DOS33_TYPE_BYTES`) and lock: what is given. A deleted file: an error. */
export function setDos33FileInfo(image: DiskImage, file: Dos33File, change: { typeByte?: number; locked?: boolean }) {
	if (file.deleted) throw new Error(`${file.name} is deleted`);
	if (change.typeByte !== undefined && !Object.values(DOS33_TYPE_BYTES).includes(change.typeByte))
		throw new Error(`${file.name}: no type $${change.typeByte.toString(16)}`);
	const type = change.typeByte ?? file.typeByte & ~LOCKED;
	const locked = change.locked ?? file.locked;
	writeEntryByte(image, file, 2, [type | (locked ? LOCKED : 0)]);
}

/**
 * Deletes a file as DOS 3.3's DELETE does: its sectors (T/S lists and data) freed in the VTOC, its first T/S list
 * track moved to the name's last byte, $FF in its place (the entry stays: its id, its index, kept). A locked file,
 * a deleted one: an error, nothing written.
 */
export function deleteDos33File(image: DiskImage, file: Dos33File) {
	if (file.deleted) throw new Error(`${file.name} is deleted`);
	if (file.locked) throw new Error(`${file.name} is locked`);
	const content = readFile(image, file);
	if (content.error) throw new Error(`${file.name}: ${content.error}`);

	const vtoc = image.sectorOffset(VTOC.track, VTOC.sector);
	for (const ts of [...content.tsListSectors, ...content.dataSectors]) {
		if (!ts) continue;
		// 4 bytes a track: bits FEDCBA98 76543210 (1 = free)
		const at = vtoc + 0x38 + ts.track * 4 + (ts.sector < 8 ? 1 : 0);
		image.data[at] |= 1 << (ts.sector & 7);
	}
	const entry = image.sectorOffset(file.entry.track, file.entry.sector) + entryOffset(file);
	image.data[entry + 0x20] = image.data[entry];
	image.data[entry] = 0xff;
}

/**
 * Moves a file one place up (`delta` -1) or down (+1) in the catalog: its entry swaps places with its neighbour's
 * (deleted ones too: they show in the catalog). The file's id, its index, is the neighbour's then: returned. The
 * first or last one can't go further: an error, nothing written.
 */
export function reorderDos33File(image: DiskImage, catalog: Dos33Catalog, file: Dos33File, delta: -1 | 1) {
	const at = catalog.files.indexOf(file);
	const other = catalog.files[at + delta];
	if (!other) throw new Error(`${file.name} is already ${delta < 0 ? "first" : "last"}`);
	const place = (f: Dos33File) => image.sectorOffset(f.entry.track, f.entry.sector) + entryOffset(f);
	const a = place(file);
	const b = place(other);
	const bytes = image.data.slice(a, a + ENTRY_LENGTH);
	image.data.copyWithin(a, b, b + ENTRY_LENGTH);
	image.data.set(bytes, b);
	return at + delta;
}
