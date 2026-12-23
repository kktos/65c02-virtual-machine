// Apple II disks (.dsk / .do / .po / .2mg / .hdv): a 5.25" floppy (35 tracks x 16 sectors, in DOS or ProDOS
// order) or a bigger image (blocks only), with DOS 3.3, ProDOS, Apple Pascal or no file system found (a custom
// DOS: raw sectors only). `analyzeDisk` finds out which; this shows it to the editor.

import { toHex } from "@/lib/hex.utils";
import type {
	DiskCopyResult,
	DiskDirectory,
	DiskEditing,
	DiskEditorView,
	DiskEntry,
	DiskEntryInfo,
	DiskFile,
	DiskFileCopy,
	DiskFormat,
	DiskLayout,
	DiskLink,
	DiskVolume,
	OpenedDisk,
} from "../../diskFormat.type";
import { tsLink } from "../../diskLayout.utils";
import { analyzeDisk, type DiskAnalysis, openDisk } from "./analyzeDisk";
import { BLOCK_SIZE, type DiskImage, type SectorOrder, SECTORS_PER_TRACK, TRACKS } from "./diskImage";
import {
	DOS33_TYPE_NAMES,
	type Dos33Catalog,
	readFile as readDosFile,
	sectorOwners,
	toProdosFile,
	VTOC,
} from "./dos33";
import {
	DOS33_TYPE_BYTES,
	deleteDos33File,
	dos33Name,
	renameDos33File,
	reorderDos33File,
	setDos33FileInfo,
} from "./dos33.write";
import {
	fileBlocks,
	fileSize,
	PASCAL_CODE,
	PASCAL_DATA,
	PASCAL_DIR_BLOCK,
	PASCAL_FOTO,
	PASCAL_KINDS,
	PASCAL_TEXT,
	type PascalVolume,
	pascalBlockOwners,
	readPascalFile,
	readSegments,
} from "./pascal";
import {
	blockOwners,
	FILE_TYPES,
	DOS33_TO_PRODOS,
	fileTypeName,
	isDirectory,
	PRODOS_FILE_TYPE,
	type ProdosDirectory,
	type ProdosEntry,
	readBitmap,
	readDirectory,
	readFile as readProdosFile,
	STORAGE_TYPES,
} from "./prodos";
import {
	addFile,
	deleteDirectory,
	deleteFile,
	moveEntry,
	formatVolume,
	MAX_NAME_LENGTH,
	prodosName,
	replaceFile,
	renameEntry,
	renameVolume,
	reorderEntry,
	setEntryInfo,
} from "./prodos.write";

const CATALOG_ID = "catalog";
const MAX_DEPTH = 16;

const orderName = (order: SectorOrder) => (order === "dos" ? "DOS order" : "ProDOS order");

const blockLink = (block: number): DiskLink =>
	block ? { label: String(block), view: { kind: "block", block } } : { label: "sparse", view: null };

function layoutOf(image: DiskImage): DiskLayout {
	return {
		tracks: image.hasTracks
			? {
					first: 0,
					count: TRACKS,
					sectors: () => SECTORS_PER_TRACK,
					hex: true,
					title: "DOS 3.3 sectors: 35 tracks x 16 sectors x 256 bytes",
				}
			: undefined,
		blocks: { count: image.blockCount, size: BLOCK_SIZE, title: "ProDOS blocks: 512 bytes" },
		readSector: (track, sector) => image.readSector(track, sector),
		sectorOffset: (track, sector) => image.sectorOffset(track, sector),
		readBlock: (block) => image.readBlock(block),
		blockOffset: (block) => {
			if (image.order === "prodos" || !image.hasTracks) return block * BLOCK_SIZE;
			const [first] = image.blockSectors(block);
			return image.sectorOffset(first.track, first.sector);
		},
		sectorBlock: image.hasTracks ? (track, sector) => image.sectorBlock(track, sector) : undefined,
		blockSectors: image.hasTracks ? (block) => image.blockSectors(block) : undefined,
	};
}

/** DOS 3.3: the catalog (the root, flat), files by catalog index */
function dos33(image: DiskImage, catalog: Dos33Catalog, layout: DiskLayout) {
	const owners = (() => {
		let map: Map<number, string> | undefined;
		return () => {
			map ??= sectorOwners(image, catalog);
			return map;
		};
	})();
	const ownerOfSector = (track: number, sector: number) => owners().get(track * SECTORS_PER_TRACK + sector);

	const readDir = (): DiskDirectory => ({
		title: `Catalog · ${catalog.files.filter((f) => !f.deleted).length} files`,
		where: { label: "sectors", links: catalog.sectors.map((ts) => tsLink(layout, ts)) },
		error: catalog.error,
		columns: [
			{ label: "", cls: "w-4 text-amber-400" },
			{ label: "Type", cls: "w-6 font-mono" },
			{ label: "Sectors", cls: "w-12 text-right tabular-nums" },
			{ label: "Name", cls: "font-mono text-gray-100 whitespace-pre" },
			{ label: "T/S list", cls: "w-20 font-mono text-gray-500" },
		],
		entries: catalog.files.map((file, index): DiskEntry => ({
			id: String(index),
			isDir: false,
			name: file.name,
			type: file.type,
			title: file.deleted ? "Deleted" : DOS33_TYPE_NAMES[file.type],
			locked: file.locked,
			deleted: file.deleted,
			cells: [
				file.locked ? "*" : "",
				file.type,
				String(file.sectorCount),
				file.name,
				tsLink(layout, file.tsList).label,
			],
		})),
	});

	const readFile = (id: string): DiskFile | null => {
		const f = catalog.files[Number(id)];
		if (!f) return null;
		const c = readDosFile(image, f);
		const fields: [string, string][] = [
			["Catalog", `T${toHex(f.entry.track)} S${toHex(f.entry.sector, 1)} #${f.entry.index}`],
			["Sectors", String(f.sectorCount)],
		];
		if (c.address !== undefined) fields.push(["Address", `$${toHex(c.address, 4)}`]);
		if (c.length !== undefined) fields.push(["Length", `$${toHex(c.length, 4)} (${c.length})`]);
		const isBinary = f.type.toUpperCase() === "B" && c.address !== undefined && c.length !== undefined;
		const isApplesoft = f.type === "A" && c.length !== undefined;
		const prodosType = DOS33_TO_PRODOS[f.type];
		return {
			name: f.name,
			typeLabel: `${f.type} · ${DOS33_TYPE_NAMES[f.type] ?? `$${toHex(f.typeByte)}`}`,
			locked: f.locked,
			deleted: f.deleted,
			fields,
			error: c.error,
			data: c.data,
			// B: 4 bytes of address and length, then the bytes loaded there; A: its length, then the program ($0801)
			loaded: isBinary
				? { address: c.address!, bytes: c.data.subarray(4, 4 + c.length!) }
				: isApplesoft
					? { address: 0x0801, bytes: c.data.subarray(2, 2 + c.length!) }
					: null,
			groups: [
				{ label: "T/S list", kind: "index", items: c.tsListSectors.map((ts) => tsLink(layout, ts)) },
				{ label: "Data", kind: "data", items: c.dataSectors.map((ts) => tsLink(layout, ts)) },
			],
			type:
				prodosType === undefined
					? undefined
					: { code: prodosType, address: c.address ?? 0, length: c.length ?? c.data.length },
		};
	};

	const vtoc = catalog.vtoc;
	const readVolume = (): DiskVolume => ({
		title: "VTOC",
		titleLink: tsLink(layout, VTOC),
		fields: [
			{ label: "Catalog", links: [tsLink(layout, vtoc.catalog)] },
			{ label: "DOS release", value: String(vtoc.dosVersion) },
			{ label: "Volume", value: `${vtoc.volume} ($${toHex(vtoc.volume)})` },
			{ label: "T/S pairs a list", value: String(vtoc.maxTsPairs) },
			{
				label: "Last track allocated",
				value: `$${toHex(vtoc.lastTrackAllocated)} (${vtoc.direction > 0 ? "+1" : vtoc.direction})`,
			},
			{
				label: "Geometry",
				value: `${vtoc.tracks} tracks x ${vtoc.sectorsPerTrack} sectors x ${vtoc.bytesPerSector} bytes`,
			},
			{
				label: "Free",
				value: `${vtoc.freeSectors} sectors (${((vtoc.freeSectors * 256) / 1024).toFixed(1)} KB)`,
			},
		],
		map: { kind: "tracks", free: (track, sector) => vtoc.free[track]?.[sector] ?? false },
	});

	const exportFile = (id: string): DiskFileCopy | null => {
		const f = catalog.files[Number(id)];
		return f && !f.deleted ? { name: f.name, locked: f.locked, ...toProdosFile(image, f) } : null;
	};

	/** A file of the catalog, not deleted: its name, type, lock changed in place (its id, its index, kept) */
	const fileOf = (id: string) => {
		const f = catalog.files[Number(id)];
		if (!f || f.deleted) throw new Error(`No file ${id} in the catalog`);
		return f;
	};
	const edit: DiskEditing = {
		rename: (id, name) => {
			renameDos33File(image, catalog, fileOf(id), name);
			return id;
		},
		renameName: dos33Name,
		fileTypes: Object.entries(DOS33_TYPE_BYTES).map(([letter, value]) => ({
			value,
			label: `${letter} ${DOS33_TYPE_NAMES[letter]}`,
		})),
		info: (id): DiskEntryInfo | null => {
			const f = catalog.files[Number(id)];
			return f && !f.deleted
				? { name: f.name, fileType: f.typeByte & 0x7f, auxType: null, locked: f.locked }
				: null;
		},
		setInfo: (id, change) =>
			setDos33FileInfo(image, fileOf(id), { typeByte: change.fileType, locked: change.locked }),
		remove: (id) => deleteDos33File(image, fileOf(id)),
		reorder: (id, delta) => String(reorderDos33File(image, catalog, fileOf(id), delta)),
	};

	return {
		root: { id: CATALOG_ID, label: "Catalog" },
		volume: { label: "VTOC · sector map", read: readVolume },
		home: { kind: "dir", id: CATALOG_ID } as DiskEditorView,
		readDir,
		readFile,
		ownerOfSector,
		ownerOfBlock: (block: number) => {
			const names = image.blockSectors(block).map(({ track, sector }) => ownerOfSector(track, sector) ?? "free");
			return names[0] === names[1] ? names[0] : names.join(" / ");
		},
		exportFile,
		readOnlyReason: "Files aren't added to a DOS 3.3 disk: copy to a ProDOS volume",
		edit,
	};
}

/** ProDOS: directories and files by path ("/VOLUME/DIR/FILE") */
function prodos(image: DiskImage, volume: ProdosDirectory) {
	const rootId = `/${volume.name}`;
	const owners = (() => {
		let map: Map<number, string> | undefined;
		return () => {
			map ??= blockOwners(image, volume);
			return map;
		};
	})();
	const ownerOfBlock = (block: number) => owners().get(block);

	const readDirAt = (keyBlock: number): ProdosDirectory => {
		if (keyBlock === volume.keyBlock) return volume;
		try {
			return readDirectory(image, keyBlock);
		} catch (e) {
			return { ...volume, isVolume: false, keyBlock, blocks: [], entries: [], error: (e as Error).message };
		}
	};

	/** The directory a path names, walking down from the volume directory; null: no such directory */
	const findDir = (path: string): ProdosDirectory | null => {
		if (path === rootId) return volume;
		const names = path.slice(rootId.length + 1).split("/");
		if (!path.startsWith(`${rootId}/`) || names.length > MAX_DEPTH) return null;
		let dir = volume;
		for (const name of names) {
			const entry = dir.entries.find((e) => e.name === name && isDirectory(e));
			if (!entry) return null;
			dir = readDirAt(entry.keyPointer);
		}
		return dir;
	};

	const findEntry = (path: string): ProdosEntry | null => {
		const at = path.lastIndexOf("/");
		const dir = at > 0 ? findDir(path.slice(0, at)) : null;
		return dir?.entries.find((e) => e.name === path.slice(at + 1)) ?? null;
	};

	/** Files show their type as an extension (NAME.BIN), directories only their name: the type has no column */
	const prodosDisplayName = (entry: ProdosEntry) =>
		isDirectory(entry) ? entry.name : `${entry.name}.${fileTypeName(entry.fileType)}`;

	const readDir = (id: string): DiskDirectory => {
		const dir = findDir(id);
		const columns = [
			{ label: "", cls: "w-4 text-amber-400" },
			{ label: "Name", cls: "font-mono text-gray-100" },
			{ label: "Aux", cls: "w-14 font-mono text-gray-400" },
			{ label: "Storage", cls: "w-20 text-gray-400" },
			{ label: "Blocks", cls: "w-12 text-right tabular-nums" },
			{ label: "EOF", cls: "w-16 text-right tabular-nums" },
			{ label: "Modified", cls: "w-28 text-gray-400 tabular-nums whitespace-nowrap" },
			{ label: "Key", cls: "w-12 text-right tabular-nums text-gray-500" },
		];
		if (!dir)
			return { title: id, where: { label: "", links: [] }, error: "No such directory", columns, entries: [] };
		return {
			title: id,
			where: { label: `${dir.entries.length} entries · blocks`, links: dir.blocks.map(blockLink) },
			error: dir.error,
			columns,
			entries: dir.entries.map((entry) => ({
				id: `${id}/${entry.name}`,
				isDir: isDirectory(entry),
				name: entry.name,
				displayName: prodosDisplayName(entry),
				type: fileTypeName(entry.fileType),
				title: `${fileTypeName(entry.fileType)} · ${entry.eof.toLocaleString()} bytes`,
				locked: (entry.access & 0xc2) !== 0xc2,
				cells: [
					(entry.access & 0xc2) !== 0xc2 ? "*" : "",
					isDirectory(entry) ? `${entry.name}/` : prodosDisplayName(entry),
					`$${toHex(entry.auxType, 4)}`,
					STORAGE_TYPES[entry.storageType] ?? String(entry.storageType),
					String(entry.blocksUsed),
					entry.eof.toLocaleString(),
					entry.modified ?? "-",
					String(entry.keyPointer),
				],
			})),
		};
	};

	const readFile = (id: string): DiskFile | null => {
		const e = findEntry(id);
		if (!e || isDirectory(e)) return null;
		const c = readProdosFile(image, e);
		const groups: DiskFile["groups"] = [
			{ label: "Index", kind: "index", items: c.indexBlocks.map(blockLink) },
			{ label: "Data", kind: "data", items: c.dataBlocks.map(blockLink) },
		];
		if (c.resourceBlocks)
			groups.push({ label: "Resource fork", kind: "index", items: c.resourceBlocks.map(blockLink) });
		// BIN and BAS: the aux type is the load address; SYS: $2000
		const loadAddress =
			e.fileType === 0x06
				? e.auxType
				: e.fileType === 0xfc
					? e.auxType || 0x0801
					: e.fileType === 0xff
						? 0x2000
						: null;
		return {
			name: id,
			typeLabel: `${fileTypeName(e.fileType)} · ${STORAGE_TYPES[e.storageType] ?? e.storageType}`,
			locked: (e.access & 0xc2) !== 0xc2,
			deleted: false,
			fields: [
				["Aux", `$${toHex(e.auxType, 4)}`],
				["EOF", `$${toHex(e.eof, 4)} (${e.eof})`],
				["Blocks", String(e.blocksUsed)],
				["Key", String(e.keyPointer)],
				["Access", `$${toHex(e.access)}`],
				["Created", e.created ?? "-"],
				["Modified", e.modified ?? "-"],
			],
			error: c.error,
			data: c.data,
			loaded: loadAddress !== null ? { address: loadAddress, bytes: c.data } : null,
			groups: groups.filter((g) => g.items.length),
			type: { code: e.fileType, address: e.auxType, length: e.eof },
		};
	};

	const readVolume = (): DiskVolume => {
		const bitmap = readBitmap(image, volume);
		const total = volume.totalBlocks ?? 0;
		return {
			title: `Volume /${volume.name}`,
			titleLink: { label: `block ${volume.keyBlock}`, view: { kind: "block", block: volume.keyBlock } },
			fields: [
				{ label: "Created", value: volume.created ?? "-" },
				{ label: "Files", value: `${volume.fileCount} in the volume directory` },
				{ label: "Blocks", value: `${total} (${(total / 2).toFixed(0)} KB)` },
				{
					label: "Bitmap",
					links: (bitmap?.blocks ?? []).map((b) => ({
						label: `block ${b}`,
						view: { kind: "block", block: b },
					})),
				},
				{
					label: "Free",
					value: bitmap
						? `${bitmap.freeBlocks} blocks (${(bitmap.freeBlocks / 2).toFixed(1)} KB)`
						: "no bitmap",
				},
			],
			// A 5.25" floppy: a row a track (8 blocks) is too narrow, 2 tracks a row
			map: bitmap
				? {
						kind: "blocks",
						count: bitmap.free.length,
						columns: bitmap.free.length <= 280 ? 16 : 32,
						free: (block) => bitmap.free[block] ?? false,
					}
				: null,
		};
	};

	const exportFile = (id: string): DiskFileCopy | null => {
		const e = findEntry(id);
		if (!e || isDirectory(e) || e.storageType > 5) return null;
		return {
			name: e.name,
			data: readProdosFile(image, e).data.slice(),
			fileType: e.fileType,
			auxType: e.auxType,
			locked: (e.access & 0xc2) !== 0xc2,
		};
	};

	/** The directories, the volume's first, each followed by its subdirectories */
	const dirs = () => {
		const list: { id: string; label: string }[] = [];
		const walk = (dir: ProdosDirectory, id: string, depth: number) => {
			list.push({ id, label: id });
			if (depth >= MAX_DEPTH) return;
			for (const e of dir.entries)
				if (isDirectory(e) && e.keyPointer > 0 && e.keyPointer < image.blockCount)
					walk(readDirAt(e.keyPointer), `${id}/${e.name}`, depth + 1);
		};
		walk(volume, rootId, 0);
		return list;
	};

	const addFiles = (dirId: string, files: DiskFileCopy[], replaceNames: readonly string[] = []): DiskCopyResult[] => {
		const dir = findDir(dirId);
		const now = new Date();
		const replacements = new Set(replaceNames);
		return files.map((file) => {
			if (!dir) return { from: file.name, error: `No directory ${dirId}` };
			try {
				const write = replacements.delete(prodosName(file.name)) ? replaceFile : addFile;
				return { from: file.name, to: `${dirId}/${write(image, dir.keyBlock, file, now)}` };
			} catch (e) {
				return { from: file.name, error: (e as Error).message };
			}
		});
	};

	/** The root renames the volume (every id changes); anything else, its entry in its directory */
	const rename = (id: string, name: string) => {
		if (id === rootId) return `/${renameVolume(image, name)}`;
		const at = id.lastIndexOf("/");
		const dir = at > 0 ? findDir(id.slice(0, at)) : null;
		if (!dir) throw new Error(`No ${id}`);
		return `${id.slice(0, at)}/${renameEntry(image, dir.keyBlock, id.slice(at + 1), name)}`;
	};

	const edit: DiskEditing = {
		rename,
		renameName: prodosName,
		fileTypes: PRODOS_IMPORT.fileTypes,
		info: (id): DiskEntryInfo | null => {
			const e = id === rootId ? null : findEntry(id);
			if (!e) return null;
			return {
				name: e.name,
				fileType: e.fileType,
				auxType: e.auxType,
				locked: (e.access & 0xc2) !== 0xc2,
				typeFixed: isDirectory(e),
			};
		},
		setInfo: (id, change) => {
			const at = id.lastIndexOf("/");
			const dir = id !== rootId && at > 0 ? findDir(id.slice(0, at)) : null;
			if (!dir) throw new Error(`No ${id}`);
			setEntryInfo(image, dir.keyBlock, id.slice(at + 1), change);
		},
		remove: (id) => {
			const at = id.lastIndexOf("/");
			const dir = id !== rootId && at > 0 ? findDir(id.slice(0, at)) : null;
			const entry = dir && findEntry(id);
			if (!dir || !entry) throw new Error(`No ${id}`);
			if (isDirectory(entry)) deleteDirectory(image, dir.keyBlock, entry.name, true);
			else deleteFile(image, dir.keyBlock, entry.name);
		},
		move: (id, dirId) => {
			const at = id.lastIndexOf("/");
			const from = id !== rootId && at > 0 ? findDir(id.slice(0, at)) : null;
			if (!from) throw new Error(`No ${id}`);
			const to = findDir(dirId);
			if (!to) throw new Error(`No directory ${dirId}`);
			const name = id.slice(at + 1);
			moveEntry(image, from.keyBlock, name, to.keyBlock);
			return `${dirId}/${name}`;
		},
		reorder: (id, delta) => {
			const at = id.lastIndexOf("/");
			const dir = id !== rootId && at > 0 ? findDir(id.slice(0, at)) : null;
			if (!dir) throw new Error(`No ${id}`);
			reorderEntry(image, dir.keyBlock, id.slice(at + 1), delta);
			return id;
		},
	};

	return {
		root: { id: rootId, label: rootId },
		volume: { label: "Volume · block map", read: readVolume },
		home: { kind: "dir", id: rootId } as DiskEditorView,
		readDir,
		readFile,
		ownerOfBlock,
		ownerOfSector: (track: number, sector: number) => ownerOfBlock(image.sectorBlock(track, sector).block),
		exportFile,
		target: { dirs, addFiles, ...PRODOS_IMPORT },
		edit,
	};
}

/** A file from the computer, by its extension: its ProDOS type and aux type (SYS: loaded at $2000) */
const IMPORT_TYPES: Record<string, { fileType: number; auxType: number }> = {
	txt: { fileType: 0x04, auxType: 0 },
	sys: { fileType: 0xff, auxType: 0x2000 },
	system: { fileType: 0xff, auxType: 0x2000 },
};
/** Anything else: BIN, aux type 0 (data: a MOD, a picture...; a program's load address set by hand) */
const IMPORT_DEFAULT = { fileType: 0x06, auxType: 0 };
const TXT = 0x04;
const hex2 = (value: number) => `$${value.toString(16).toUpperCase().padStart(2, "0")}`;

/**
 * A computer's file name as a ProDOS one: its extension dropped when the name is too long with it (the type says
 * what it is), rather than cut in the middle (space_debris.mod: SPACE.DEBRIS, not SPACE.DEBRIS.MO)
 */
const importName = (name: string) => {
	const stem = /^(.+)\.[^./\\]+$/.exec(name)?.[1];
	const full = name.toUpperCase().replace(/[^A-Z0-9.]+/g, ".");
	return stem && full.length > MAX_NAME_LENGTH ? prodosName(stem) : prodosName(name);
};

/** Importing files from the computer to a ProDOS disk: `DiskTarget`'s */
const PRODOS_IMPORT = {
	fileName: importName,
	fileTypes: Object.entries(FILE_TYPES)
		.map(([value, name]) => ({ value: Number(value), label: `${hex2(Number(value))} ${name}` }))
		.filter(({ value }) => value !== 0x0f),
	typeFor: (name: string) => {
		const ext = /\.([^./\\]+)$/.exec(name)?.[1]?.toLowerCase() ?? "";
		return IMPORT_TYPES[ext] ?? IMPORT_DEFAULT;
	},
	/** A text file's line ends as ProDOS's: CR (a computer's LF or CR LF) */
	importData: (data: Uint8Array, fileType: number) => {
		if (fileType !== TXT) return data;
		const out: number[] = [];
		data.forEach((byte, index) => {
			if (byte === 0x0a && data[index - 1] === 0x0d) return;
			out.push(byte === 0x0a ? 0x0d : byte);
		});
		return Uint8Array.from(out);
	},
};

/** Pascal kinds as ProDOS types (PCD, PTX, PDA, FOT): the bytes as they are, as Pascal 1.3 on ProDOS reads them */
const PASCAL_TO_PRODOS: Record<number, number> = {
	[PASCAL_CODE]: 0x02,
	[PASCAL_TEXT]: 0x03,
	[PASCAL_DATA]: 0x05,
	[PASCAL_FOTO]: 0x08,
};

/** Apple Pascal: one flat directory, files by directory index; each file a run of contiguous blocks */
function pascal(image: DiskImage, volume: PascalVolume) {
	const rootId = `${volume.name}:`;
	const owners = pascalBlockOwners(volume);
	const ownerOfBlock = (block: number) => owners.get(block);
	const entryOf = (id: string) => volume.entries.find((e) => String(e.index) === id) ?? null;
	const kindOf = (kind: number) => PASCAL_KINDS[kind] ?? { short: `$${toHex(kind, 1)}`, name: `Kind ${kind}` };
	const dirBlocks = Array.from(
		{ length: Math.max(0, Math.min(volume.dirEnd, image.blockCount) - PASCAL_DIR_BLOCK) },
		(_, i) => PASCAL_DIR_BLOCK + i,
	);

	const readDir = (): DiskDirectory => ({
		title: `${rootId} · ${volume.entries.length} files`,
		where: { label: "blocks", links: dirBlocks.map(blockLink) },
		error: volume.error,
		columns: [
			{ label: "Name", cls: "font-mono text-gray-100" },
			{ label: "Kind", cls: "w-12 font-mono" },
			{ label: "Blocks", cls: "w-12 text-right tabular-nums" },
			{ label: "Bytes", cls: "w-16 text-right tabular-nums" },
			{ label: "Date", cls: "w-20 text-gray-400 tabular-nums whitespace-nowrap" },
			{ label: "Start", cls: "w-12 text-right tabular-nums text-gray-500" },
		],
		entries: volume.entries.map((e) => ({
			id: String(e.index),
			isDir: false,
			name: e.name,
			type: kindOf(e.kind).short,
			title: `${kindOf(e.kind).name} · ${fileSize(e).toLocaleString()} bytes`,
			cells: [
				e.name,
				kindOf(e.kind).short,
				String(e.nextBlock - e.firstBlock),
				fileSize(e).toLocaleString(),
				e.date ?? "-",
				String(e.firstBlock),
			],
		})),
	});

	const readFile = (id: string): DiskFile | null => {
		const e = entryOf(id);
		if (!e) return null;
		const { data, error } = readPascalFile(image, e);
		const fields: [string, string][] = [
			["Blocks", `${e.nextBlock - e.firstBlock} (${e.firstBlock}-${e.nextBlock - 1})`],
			["Bytes in last block", String(e.lastBytes)],
			["Date", e.date ?? "-"],
		];
		if (e.kind === PASCAL_CODE && e.nextBlock > e.firstBlock) {
			const { segments, comment } = readSegments(image.readBlock(e.firstBlock));
			for (const s of segments)
				fields.push([
					`Segment ${s.index}`,
					[s.name || "(no name)", s.kind, s.machine, `block +${s.block}`, `${s.length} bytes`]
						.filter(Boolean)
						.join(" · "),
				]);
			if (comment) fields.push(["Comment", comment]);
		}
		return {
			name: e.name,
			typeLabel: kindOf(e.kind).name,
			locked: false,
			deleted: false,
			fields,
			error,
			data,
			loaded: null,
			groups: [{ label: "Blocks", kind: "data", items: fileBlocks(e).map(blockLink) }],
			type: { code: PASCAL_TO_PRODOS[e.kind] ?? PRODOS_FILE_TYPE.UNK, address: 0, length: data.length },
		};
	};

	const readVolume = (): DiskVolume => {
		const total = Math.min(volume.totalBlocks, image.blockCount);
		const free = (block: number) => block < total && !owners.has(block);
		let freeBlocks = 0;
		let largest = 0;
		let run = 0;
		for (let block = 0; block < total; block++) {
			run = free(block) ? run + 1 : 0;
			if (run) freeBlocks++;
			largest = Math.max(largest, run);
		}
		return {
			title: `Volume ${rootId}`,
			titleLink: { label: `block ${PASCAL_DIR_BLOCK}`, view: { kind: "block", block: PASCAL_DIR_BLOCK } },
			fields: [
				{ label: "Date", value: volume.date ?? "-" },
				{ label: "Files", value: String(volume.entries.length) },
				{ label: "Blocks", value: `${volume.totalBlocks} (${(volume.totalBlocks / 2).toFixed(0)} KB)` },
				{
					label: "Directory",
					links: dirBlocks.map((b) => ({ label: `block ${b}`, view: { kind: "block", block: b } })),
				},
				// Files are contiguous: the largest free area is the biggest file that still fits
				{ label: "Free", value: `${freeBlocks} blocks, ${largest} in the largest area` },
			],
			map: { kind: "blocks", count: total, columns: total <= 280 ? 16 : 32, free },
		};
	};

	const exportFile = (id: string): DiskFileCopy | null => {
		const e = entryOf(id);
		if (!e) return null;
		return {
			name: e.name,
			data: readPascalFile(image, e).data,
			fileType: PASCAL_TO_PRODOS[e.kind] ?? 0x00,
			auxType: 0,
			locked: false,
		};
	};

	return {
		root: { id: rootId, label: rootId },
		volume: { label: "Volume · block map", read: readVolume },
		home: { kind: "dir", id: rootId } as DiskEditorView,
		readDir,
		readFile,
		ownerOfBlock,
		ownerOfSector: (track: number, sector: number) => ownerOfBlock(image.sectorBlock(track, sector).block),
		exportFile,
		readOnlyReason: "Apple Pascal disks aren't written to: copy to a ProDOS volume",
	};
}

const BADGES: Record<DiskAnalysis["format"], OpenedDisk["badge"]> = {
	dos33: { label: "DOS 3.3", tone: "green" },
	prodos: { label: "ProDOS", tone: "blue" },
	pascal: { label: "Apple Pascal", tone: "amber" },
	unknown: { label: "Unknown format", tone: "gray" },
};

/** The blank ProDOS volumes, by kind: their size in blocks */
const NEW_DISK_BLOCKS: Record<string, number> = { prodos140k: 280, prodos800k: 1600, prodos32m: 65535 };

export const apple2Format: DiskFormat = {
	id: "apple2",
	name: "Apple II",
	// The order of a floppy: by its extension (orderFromExtension) when its content doesn't tell
	extensions: [".po", ".2mg", ".dsk", ".do", ".hdv"],
	open(file, name, reading) {
		const order = reading === "dos" || reading === "prodos" ? reading : undefined;
		const disk = analyzeDisk(file, name, order);
		const { image } = disk;
		const layout = layoutOf(image);

		const fileSystem = disk.dos33
			? dos33(image, disk.dos33, layout)
			: disk.prodos
				? prodos(image, disk.prodos)
				: disk.pascal
					? pascal(image, disk.pascal)
					: null;

		const raw = {
			home: (image.hasTracks
				? { kind: "sector", track: 0, sector: 0 }
				: { kind: "block", block: 0 }) as DiskEditorView,
			readDir: (id: string): DiskDirectory => ({
				title: id,
				where: { label: "", links: [] },
				error: "No file system",
				columns: [],
				entries: [],
			}),
			readFile: () => null,
			ownerOfSector: () => undefined,
			ownerOfBlock: () => undefined,
			readOnlyReason: "No file system found: nothing to copy files into",
		};

		return {
			badge: BADGES[disk.format],
			size: image.hasTracks
				? "35 tracks x 16 sectors · 280 blocks"
				: `${image.blockCount.toLocaleString()} blocks (${(image.data.length / 1024).toLocaleString()} KB)`,
			warnings: disk.warnings,
			reading: image.hasTracks
				? {
						title: "Sector order of the image: .dsk / .do are usually DOS order, .po ProDOS order",
						autoLabel: order ? "Auto" : `Auto: ${orderName(image.order)} (${disk.orderSource})`,
						choices: [
							{ value: "dos", label: "DOS order (.do)" },
							{ value: "prodos", label: "ProDOS order (.po)" },
						],
					}
				: undefined,
			charset: "apple",
			layout,
			...(fileSystem ?? raw),
			/** Track 0 sector 0 / block 0: the boot code, loaded at $0800 (its first byte: how many sectors to load) */
			bootCode: (v) =>
				(v.kind === "sector" && v.track === 0 && v.sector === 0) || (v.kind === "block" && v.block === 0)
					? { base: 0x800, skip: 1 }
					: null,
		};
	},
	newDisks: [
		{ id: "prodos140k", label: 'ProDOS 5.25" floppy · 140K', extension: ".po" },
		{ id: "prodos800k", label: 'ProDOS 3.5" disk · 800K', extension: ".po" },
		{ id: "prodos32m", label: "ProDOS hard disk · 32MB", extension: ".hdv" },
	],
	/** `boot`: its blocks 0-1, the ProDOS boot loader (that loads the PRODOS file of the volume) */
	create(kind, volume, boot) {
		const blocks = NEW_DISK_BLOCKS[kind];
		if (!blocks) throw new Error(`No new disk '${kind}'`);
		let bootBlocks: Uint8Array | undefined;
		if (boot) {
			const { image } = openDisk(boot.file, boot.name);
			if (image.blockCount < 2) throw new Error(`${boot.name}: no boot blocks`);
			bootBlocks = new Uint8Array(2 * BLOCK_SIZE);
			bootBlocks.set(image.readBlock(0), 0);
			bootBlocks.set(image.readBlock(1), BLOCK_SIZE);
		}
		return formatVolume(blocks, volume, new Date(), bootBlocks);
	},
	volumeName: prodosName,
};
