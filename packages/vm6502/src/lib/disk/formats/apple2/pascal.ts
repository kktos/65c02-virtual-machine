// Apple Pascal (UCSD p-System): the volume directory (blocks 2-5, flat: no subdirectories) and its files, each a
// run of contiguous blocks. Apple Pascal 1.3 Operating System Reference Manual / UCSD p-System: DIRECTORY,
// SEGMENT DICTIONARY. Blocks are ProDOS's: 512 bytes, the same interleave on a floppy.

import { BLOCK_SIZE, type DiskImage } from "./diskImage";

export const PASCAL_DIR_BLOCK = 2;
const ENTRY_SIZE = 26;
const MAX_FILES = 77;
/** The directory: 4 blocks at most (2-5) */
const MAX_DIR_END = PASCAL_DIR_BLOCK + 4;

/** dfkind, bits 0-3 */
export const PASCAL_KINDS: Record<number, { short: string; name: string }> = {
	0: { short: "UNTYP", name: "Untyped" },
	1: { short: "BAD", name: "Bad blocks" },
	2: { short: "CODE", name: "Code" },
	3: { short: "TEXT", name: "Text" },
	4: { short: "INFO", name: "Info" },
	5: { short: "DATA", name: "Data" },
	6: { short: "GRAF", name: "Graf" },
	7: { short: "FOTO", name: "Foto" },
	8: { short: "SDIR", name: "Secure directory" },
};

export const PASCAL_CODE = 2;
export const PASCAL_TEXT = 3;
export const PASCAL_DATA = 5;
export const PASCAL_FOTO = 7;

export type PascalEntry = {
	name: string;
	kind: number;
	firstBlock: number;
	/** The block after the file's last one */
	nextBlock: number;
	/** Bytes used in the last block, 1-512 */
	lastBytes: number;
	date: string | null;
	/** Its index in the directory, from 1 (0 is the volume header) */
	index: number;
};

export type PascalVolume = {
	name: string;
	/** The block after the directory's last one (6) */
	dirEnd: number;
	/** Blocks on the volume */
	totalBlocks: number;
	fileCount: number;
	date: string | null;
	entries: PascalEntry[];
	error?: string;
};

export type PascalSegment = {
	index: number;
	name: string;
	/** Its first block, from the file's first block */
	block: number;
	length: number;
	kind: string;
	machine: string;
	version: number;
};

const word = (b: Uint8Array, at: number) => (b[at] ?? 0) | ((b[at + 1] ?? 0) << 8);
const text = (b: Uint8Array, at: number, length: number) =>
	Array.from(b.subarray(at, at + length), (c) => String.fromCharCode(c & 0x7f)).join("");

const MONTHS = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];

/** yyyyyyyd ddddmmmm -> "3-Sep-85", as the Filer shows it; no date (0) or no month: null */
export function pascalDate(date: number): string | null {
	const month = date & 0x0f;
	if (!date || month < 1 || month > 12) return null;
	const day = (date >> 4) & 0x1f;
	const year = date >> 9;
	return `${day}-${MONTHS[month - 1]}-${String(year % 100).padStart(2, "0")}`;
}

/** The directory, read as one run of blocks (2 to the end it says, 4 at most) */
function readDirBlocks(image: DiskImage, dirEnd: number) {
	const blocks = Math.max(1, Math.min(dirEnd, MAX_DIR_END, image.blockCount) - PASCAL_DIR_BLOCK);
	const dir = new Uint8Array(blocks * BLOCK_SIZE);
	for (let i = 0; i < blocks; i++) dir.set(image.readBlock(PASCAL_DIR_BLOCK + i), i * BLOCK_SIZE);
	return dir;
}

const validName = (b: Uint8Array, at: number, max: number) => {
	const length = b[at] ?? 0;
	if (length < 1 || length > max) return false;
	return b.subarray(at + 1, at + 1 + length).every((c) => c > 0x20 && c < 0x7f);
};

/** Block 2 looks like a volume header: first block 0, the directory's end, a volume name, the file count. */
export function isPascalVolume(image: DiskImage): boolean {
	if (image.blockCount < MAX_DIR_END) return false;
	const b = image.readBlock(PASCAL_DIR_BLOCK);
	const dirEnd = word(b, 2);
	const totalBlocks = word(b, 14);
	return (
		word(b, 0) === 0 &&
		dirEnd > PASCAL_DIR_BLOCK &&
		dirEnd <= MAX_DIR_END &&
		(word(b, 4) & 0x0f) === 0 &&
		validName(b, 6, 7) &&
		totalBlocks >= dirEnd &&
		totalBlocks <= image.blockCount &&
		word(b, 16) <= MAX_FILES
	);
}

export function readPascalVolume(image: DiskImage): PascalVolume {
	const header = image.readBlock(PASCAL_DIR_BLOCK);
	const dirEnd = word(header, 2);
	const volume: PascalVolume = {
		name: text(header, 7, Math.min(header[6] ?? 0, 7)),
		dirEnd,
		totalBlocks: word(header, 14),
		fileCount: word(header, 16),
		date: pascalDate(word(header, 20)),
		entries: [],
	};
	const dir = readDirBlocks(image, dirEnd);
	const count = Math.min(volume.fileCount, MAX_FILES, Math.floor(dir.length / ENTRY_SIZE) - 1);
	let previousEnd = dirEnd;
	for (let index = 1; index <= count; index++) {
		const e = dir.subarray(index * ENTRY_SIZE, (index + 1) * ENTRY_SIZE);
		const entry: PascalEntry = {
			name: text(e, 7, Math.min(e[6] ?? 0, 15)),
			kind: word(e, 4) & 0x0f,
			firstBlock: word(e, 0),
			nextBlock: word(e, 2),
			lastBytes: word(e, 22),
			date: pascalDate(word(e, 24)),
			index,
		};
		// The Filer keeps the entries sorted by first block, files never overlap
		if (
			!validName(e, 6, 15) ||
			entry.firstBlock < previousEnd ||
			entry.nextBlock < entry.firstBlock ||
			entry.nextBlock > volume.totalBlocks
		) {
			volume.error = `Directory entry ${index}: not a file entry`;
			break;
		}
		previousEnd = entry.nextBlock;
		volume.entries.push(entry);
	}
	return volume;
}

export const fileBlocks = (entry: PascalEntry) =>
	Array.from({ length: entry.nextBlock - entry.firstBlock }, (_, i) => entry.firstBlock + i);

/** Its size: the blocks but the last, then the bytes used in the last one */
export function fileSize(entry: PascalEntry) {
	const blocks = entry.nextBlock - entry.firstBlock;
	if (!blocks) return 0;
	const last = entry.lastBytes >= 1 && entry.lastBytes <= BLOCK_SIZE ? entry.lastBytes : BLOCK_SIZE;
	return (blocks - 1) * BLOCK_SIZE + last;
}

export function readPascalFile(image: DiskImage, entry: PascalEntry): { data: Uint8Array; error?: string } {
	const size = fileSize(entry);
	const data = new Uint8Array(size);
	let error: string | undefined;
	for (const [i, block] of fileBlocks(entry).entries()) {
		if (block >= image.blockCount) {
			error = `Block ${block} is past the end of the image`;
			break;
		}
		data.set(image.readBlock(block).subarray(0, Math.min(BLOCK_SIZE, size - i * BLOCK_SIZE)), i * BLOCK_SIZE);
	}
	return { data, error };
}

const SEGMENT_KINDS = ["Linked", "Host", "Segment proc", "Unit", "Separate", "Unlinked intrinsic", "Intrinsic", "Data"];
const MACHINES = ["", "P-code (MSB)", "P-code", "PDP-11", "8080", "Z80", "GA 440", "6502", "6800", "TI 9900"];

/**
 * A code file's segment dictionary (its first block): 16 slots of block / length (+0), name (+64), kind (+192),
 * interface text block (+224), info (+256: number, machine type, version), and a comment (+432, length first).
 */
export function readSegments(block: Uint8Array): { segments: PascalSegment[]; comment: string } {
	const segments: PascalSegment[] = [];
	for (let index = 0; index < 16; index++) {
		const length = word(block, index * 4 + 2);
		// Spaces pad a name, an unused slot is NULs
		const name = text(block, 64 + index * 8, 8)
			.replace(/\0/g, "")
			.trim();
		if (!length && !name) continue;
		const info = word(block, 256 + index * 2);
		const kind = word(block, 192 + index * 2);
		segments.push({
			index,
			name,
			block: word(block, index * 4),
			length,
			kind: SEGMENT_KINDS[kind] ?? `kind ${kind}`,
			machine: MACHINES[(info >> 8) & 0x0f] ?? "",
			version: info >> 13,
		});
	}
	const commentLength = Math.min(block[432] ?? 0, 79);
	return { segments, comment: text(block, 433, commentLength).trim() };
}

/** What each block holds: "Boot", "Directory", a file's name */
export function pascalBlockOwners(volume: PascalVolume): Map<number, string> {
	const owners = new Map<number, string>([
		[0, "Boot"],
		[1, "Boot"],
	]);
	for (let block = PASCAL_DIR_BLOCK; block < Math.min(volume.dirEnd, MAX_DIR_END); block++)
		owners.set(block, "Directory");
	for (const entry of volume.entries) for (const block of fileBlocks(entry)) owners.set(block, entry.name);
	return owners;
}
