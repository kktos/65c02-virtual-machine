// The disk editor's state: the library disk looked at (not the one in the drive: nothing is booted), what it is
// (opened by one of the machine's disk formats), and what the window shows. A change written to the disk in the
// drive goes to the drive too: the machine sees it at once (`writeLibraryDisk`). The machine's config says which
// formats its disks are in and which viewers make sense (`disk.formats`, `disk.viewers`): nothing here knows
// of a DOS or a machine.

import { computed, reactive, ref, shallowRef } from "vue";
import { useDiskDrive } from "@/composables/useDiskDrive";
import { useDiskStorage } from "@/composables/useDiskStorage";
import { useFloatingWindows } from "@/composables/useFloatingWindows";
import { useMachine } from "@/composables/useMachine";
import type {
	DiskEditing,
	DiskEditorView,
	DiskEntryChange,
	DiskFormat,
	DiskLink,
	OpenedDisk,
} from "@/lib/disk/diskFormat.type";
import { sameRawView } from "@/lib/disk/diskLayout.utils";
import { fileViewers as viewersOfType } from "@/lib/disk/diskViewers.utils";
import { DISK_FORMATS } from "@/lib/disk/formats";
import type { HgrMode } from "@/lib/disk/hgrImage.utils";
import type { MachineConfig } from "@/types/machine.interface";

export type { DiskEditorView };

export const DISK_EDITOR_ID = "disk_editor";

const HEX = "hex";

/** The machine whose disks are looked at */
const machine = shallowRef<Pick<MachineConfig, "name" | "disk"> | null>(null);
const source = shallowRef<{ key: IDBValidKey; name: string; path: string } | null>(null);
const fileData = shallowRef<Uint8Array | null>(null);
/** How the image is read, a choice of `OpenedDisk.reading` (an Apple floppy's sector order); null: auto */
const reading = ref<string | null>(null);
const view = ref<DiskEditorView>({ kind: "sector", track: 0, sector: 0 });
const loading = ref(false);
const error = ref<string | null>(null);
/**
 * The viewer picked, and the one the file shown preferred then (`viewerOver`): the pick holds while the files
 * shown prefer that same one (`lib/disk/diskViewers.utils.ts`). Back to the hex dump for another disk.
 */
const viewer = ref<string>(HEX);
const viewerOver = ref<string>(HEX);
const hgrMode = ref<HgrMode>("color");
const disasmLabels = ref(true);
/** The directories shown open in the tree, by id */
const expanded = reactive(new Set<string>());
/** The files ticked in the directory shown, by id: to copy */
const selected = reactive(new Set<string>());
/**
 * A panel over the editor: making a blank disk, copying files (by id) to another disk, adding files from the
 * computer to a directory of this one (`files`: the ones dropped on it, else picked in the panel)
 */
export type DiskEditorPanel =
	| { kind: "new" }
	| { kind: "copy"; ids: string[] }
	| { kind: "import"; dirId: string; files: File[] };
const panel = shallowRef<DiskEditorPanel | null>(null);
/**
 * The file a block / sector was opened from (its Data, Index... chips): the raw view steps through the group's
 * blocks in the file's order while it shows one of them
 */
export type DiskFileTrail = { fileId: string; group: string; kind: "index" | "data"; items: DiskLink[] };
const fileTrail = shallowRef<DiskFileTrail | null>(null);
/** The entries dragged from the directory shown (by id), to be moved to another directory: dropped on it */
const dragging = shallowRef<string[] | null>(null);
/** The directory the entries dragged are over, by id: it takes them */
const dropTarget = ref<string | null>(null);
/** What a move couldn't move, and why */
const moveErrors = ref<string[]>([]);

/** The machine's viewers, as its config lists them (the editor's own by id, its own as objects) */
const viewers = computed(() => machine.value?.disk?.viewers ?? []);

/** The machine's formats, as its config names them */
const machineFormats = (): DiskFormat[] =>
	(machine.value?.disk?.formats ?? []).flatMap((id) => {
		const format = DISK_FORMATS[id];
		if (!format) console.warn(`Disk editor: no disk format '${id}'`);
		return format ? [format] : [];
	});

/** A disk opened by the first of the machine's formats that takes it; else why none does */
const openWithFormats = (
	data: Uint8Array,
	src: { name: string; path: string },
	how: string | null = null,
): { disk: OpenedDisk | null; error: string | null } => {
	const formats = machineFormats();
	for (const format of formats) {
		const disk = format.open(data, src.path || src.name, how);
		if (disk) return { disk, error: null };
	}
	return {
		disk: null,
		error: formats.length
			? `${src.name}: not a disk the editor reads as ${formats.map((f) => f.name).join(" / ")}`
			: `The ${machine.value?.name ?? "machine"} has no disk format the editor reads`,
	};
};

const opened = computed((): { disk: OpenedDisk | null; error: string | null } => {
	const data = fileData.value;
	const src = source.value;
	if (!data || !src) return { disk: null, error: null };
	return openWithFormats(data, src, reading.value);
});

const analysis = computed(() => opened.value.disk);

/**
 * The viewers the file shown fits, best first (its type, by the machine's `disk.fileViewers`): the file's view, or
 * one of its blocks / sectors stepped through from it. null: no file, or one whose type says nothing: any of the
 * machine's.
 */
const fileViewers = computed((): string[] | null => {
	const disk = analysis.value;
	const v = view.value;
	const trail = fileTrail.value;
	if (!disk) return null;
	const id = v.kind === "file" ? v.id : trail?.items.some((item) => sameRawView(item.view, v)) ? trail.fileId : null;
	if (id === null) return null;
	return viewersOfType(machine.value?.disk?.fileViewers ?? [], disk.readFile(id)?.type);
});
const formatError = computed(() => opened.value.error);

const ownerOfSector = (track: number, sector: number) => analysis.value?.ownerOfSector(track, sector);
const ownerOfBlock = (block: number) => analysis.value?.ownerOfBlock(block);

/** Where a disk opens: its catalog / root directory, else its first sector (or block) */
const homeView = (): DiskEditorView => analysis.value?.home ?? { kind: "sector", track: 0, sector: 0 };

const setReading = (value: string | null) => {
	reading.value = value;
	fileTrail.value = null;
	expanded.clear();
	selected.clear();
	view.value = homeView();
};

/** A library disk's bytes: stored, or fetched for a URL disk */
const fetchDiskData = async (key: IDBValidKey) => {
	const { loadDisk } = useDiskStorage();
	const disk = await loadDisk(key);
	if (!disk) throw new Error(`No disk '${String(key)}' in the library`);
	if (disk.type === "physical") return { disk, data: new Uint8Array(disk.data) };
	const response = await fetch(disk.path);
	if (!response.ok) throw new Error(`Failed to load ${disk.path}: ${response.statusText}`);
	return { disk, data: new Uint8Array(await response.arrayBuffer()) };
};

/** Bumped by closeDisk: a load still in flight then drops what it gets */
let generation = 0;

/** Loads a library disk into the editor (and opens its window unless `show` is false). */
const openDisk = async (key: IDBValidKey, show = true) => {
	if (show) useFloatingWindows().open(DISK_EDITOR_ID);
	if (source.value?.key === key && fileData.value) return;
	const loadGeneration = generation;
	loading.value = true;
	error.value = null;
	try {
		const { disk, data } = await fetchDiskData(key);
		if (loadGeneration !== generation) return;
		source.value = { key, name: disk.name, path: disk.path };
		fileData.value = data;
		reading.value = null;
		expanded.clear();
		selected.clear();
		panel.value = null;
		fileTrail.value = null;
		moveErrors.value = [];
		view.value = homeView();
		viewer.value = HEX;
		viewerOver.value = HEX;
	} catch (e) {
		if (loadGeneration !== generation) return;
		console.error(e);
		error.value = (e as Error)?.message || "Failed to load the disk";
	} finally {
		if (loadGeneration === generation) loading.value = false;
	}
};

/** The disk looked at changed in the library (files copied to it): read again, staying where the editor is */
const refreshDisk = async (key: IDBValidKey) => {
	if (source.value?.key !== key) return;
	const { data } = await fetchDiskData(key);
	if (source.value?.key === key) fileData.value = data;
};

/** An id moved by a rename: the renamed entry itself, or one inside it (a renamed directory, the volume) */
const movedId = (id: string, from: string, to: string) =>
	id === from ? to : id.startsWith(`${from}/`) ? `${to}${id.slice(from.length)}` : id;

/**
 * Changes a file or a directory of the disk looked at (the root: the volume, renamed only): its name, type, aux
 * type, lock, what `change` gives (`writeDisk`). The editor stays where it was, under the new name.
 * Its new id; throws why it can't be changed.
 */
const editEntry = async (id: string, change: DiskEntryChange) => {
	let to = id;
	const saved = await writeDisk((edit) => {
		const { name, ...info } = change;
		const hasInfo = Object.values(info).some((v) => v !== undefined);
		// A locked entry isn't renamed: unlocked first, locked after
		if (hasInfo && info.locked === false) edit().setInfo(id, info);
		if (name !== undefined) to = edit().rename(id, name);
		if (hasInfo && info.locked !== false) edit().setInfo(to, info);
	});
	if (!saved) return to;

	const v = view.value;
	if (v.kind === "dir" || v.kind === "file") view.value = { ...v, id: movedId(v.id, id, to) };
	const trail = fileTrail.value;
	if (trail) fileTrail.value = { ...trail, fileId: movedId(trail.fileId, id, to) };
	for (const set of [expanded, selected]) {
		const ids = [...set];
		set.clear();
		for (const each of ids) set.add(movedId(each, id, to));
	}
	return to;
};

/**
 * Deletes files (empty directories) of the disk looked at, saved once as `editEntry` saves: those that can be, the
 * others say why (locked...). The editor on one deleted (its view, its trail of sectors) goes back to `dirId`.
 */
const deleteEntries = async (ids: string[], dirId: string) => {
	const results: { id: string; error?: string }[] = [];
	await writeDisk((edit) => {
		for (const id of ids)
			try {
				edit().remove(id);
				results.push({ id });
			} catch (e) {
				results.push({ id, error: (e as Error).message });
			}
	});
	const gone = (id: string) => results.some((r) => !r.error && (id === r.id || id.startsWith(`${r.id}/`)));
	const v = view.value;
	if ((v.kind === "dir" || v.kind === "file") && gone(v.id)) view.value = { kind: "dir", id: dirId };
	if (fileTrail.value && gone(fileTrail.value.fileId)) fileTrail.value = null;
	for (const set of [selected, expanded]) for (const id of set) if (gone(id)) set.delete(id);
	return results;
};

/**
 * Moves a file or a directory one place up (`delta` -1) or down (+1) in its directory, saved as `editEntry` saves
 * (the first system file of a ProDOS disk is the one it starts). Its new id, the editor following it; throws why
 * it can't be moved. A format whose ids are places (DOS 3.3's) swaps them with the neighbour's.
 */
const reorderEntry = async (id: string, delta: -1 | 1) => {
	let to = id;
	await writeDisk((edit) => {
		const reorder = edit().reorder;
		if (!reorder) throw new Error("This disk's entries can't be reordered");
		to = reorder(id, delta);
	});
	if (to === id) return to;
	const swap = (each: string) => (each === id ? to : each === to ? id : each);
	const v = view.value;
	if (v.kind === "dir" || v.kind === "file") view.value = { ...v, id: swap(v.id) };
	const trail = fileTrail.value;
	if (trail) fileTrail.value = { ...trail, fileId: swap(trail.fileId) };
	for (const set of [expanded, selected]) {
		const ids = [...set];
		set.clear();
		for (const each of ids) set.add(swap(each));
	}
	return to;
};

const parentOf = (id: string) => id.slice(0, id.lastIndexOf("/"));

/**
 * The entries dragged can go to the directory `dirId`: the disk's format moves entries, and it is neither the
 * directory they are in nor one of them (or inside one: a directory into itself)
 */
const canMoveTo = (dirId: string) => {
	const ids = dragging.value;
	if (!ids?.length || !analysis.value?.edit?.move) return false;
	return ids.every((id) => parentOf(id) !== dirId && dirId !== id && !dirId.startsWith(`${id}/`));
};

/**
 * Moves files and directories (with all they hold) of the disk looked at to the directory `dirId`, saved once as
 * `editEntry` saves: those that can be, the others say why (`moveErrors`: the name taken there, locked...). The
 * editor follows them: its view, its trail, the directories open, under their new ids; the ticks dropped.
 */
const moveEntries = async (ids: string[], dirId: string) => {
	const results: { id: string; to?: string; error?: string }[] = [];
	moveErrors.value = [];
	try {
		await writeDisk((edit) => {
			for (const id of ids)
				try {
					results.push({ id, to: edit().move!(id, dirId) });
				} catch (e) {
					results.push({ id, error: (e as Error).message });
				}
		});
	} catch (e) {
		moveErrors.value = [(e as Error).message];
		return results;
	}
	moveErrors.value = results.flatMap((r) => (r.error ? [r.error] : []));
	const moved = (id: string) => {
		const r = results.find((r) => r.to && (id === r.id || id.startsWith(`${r.id}/`)));
		return r ? movedId(id, r.id, r.to!) : id;
	};
	const v = view.value;
	if (v.kind === "dir" || v.kind === "file") view.value = { ...v, id: moved(v.id) };
	const trail = fileTrail.value;
	if (trail) fileTrail.value = { ...trail, fileId: moved(trail.fileId) };
	for (const r of results) if (r.to) selected.delete(r.id);
	const open = [...expanded];
	expanded.clear();
	for (const id of open) expanded.add(moved(id));
	expanded.add(dirId);
	return results;
};

/**
 * Changes a library disk (`change` writes in the bytes it gets, the whole file), saved once, all of it or nothing.
 * The bytes are the latest: the library's (what the editor shows may be older); the drive's if the disk is in it
 * (its writes not saved yet in), the machine paused meanwhile. Then, in the drive, the new bytes replace its disk's,
 * as if the drive had written them: the machine reads them at once (a program with a file open on that disk may
 * write over them, as with a floppy swapped). A machine whose drive doesn't hand out its disk (the PET's, read only)
 * gets it inserted again. Whether anything changed (and was saved).
 */
const writeLibraryDisk = async (
	key: IDBValidKey,
	change: (data: Uint8Array, disk: { name: string; path: string }) => void,
) => {
	const vm = useMachine().vm.value;
	const inDrive = vm !== null && useDiskDrive().inserted.value?.key === key;
	const running = inDrive && vm.isRunningOrStarting;
	if (running) await vm.pauseAndWait();
	try {
		const { disk, data: stored } = await fetchDiskData(key);
		if (disk.type === "url") throw new Error("A URL disk is fetched each time it's used: nothing to write to.");
		const media = inDrive ? await vm.getDisk() : null;
		const data = media?.data ?? stored;
		const before = data.slice();
		change(data, disk);
		if (data.every((byte, i) => byte === before[i])) return false;
		if (inDrive && !(media && (await vm.setDisk(data.slice()))))
			vm.insertDisk(data.slice(), { name: disk.path, key });
		await useDiskStorage().updateDiskData(
			key,
			data.buffer.slice(data.byteOffset, data.byteOffset + data.byteLength) as ArrayBuffer,
		);
		await refreshDisk(key);
		return true;
	} finally {
		if (running) vm.play();
	}
};

/**
 * Changes the disk looked at (`writeLibraryDisk`) through its format's `DiskEditing` (opened again for each step:
 * a format reads its directories when it opens). Whether anything changed (and was saved).
 */
const writeDisk = async (change: (edit: () => DiskEditing) => void) => {
	const src = source.value;
	if (!src) throw new Error("No disk");
	return writeLibraryDisk(src.key, (data, disk) =>
		change(() => {
			const opened = openWithFormats(data, disk).disk?.edit;
			if (!opened) throw new Error(analysis.value?.readOnlyReason ?? "Nothing can be changed on this disk");
			return opened;
		}),
	);
};

/** Renames a file or a directory (the root: the volume): `editEntry` */
const renameEntry = (id: string, name: string) => editEntry(id, { name });

/**
 * Closes the window and forgets the disk: another machine came, whose disks, file systems and viewers aren't
 * this one's. Opened again, the editor starts from the new machine's drive.
 */
const closeDisk = () => {
	generation++;
	useFloatingWindows().close(DISK_EDITOR_ID);
	source.value = null;
	fileData.value = null;
	reading.value = null;
	expanded.clear();
	selected.clear();
	panel.value = null;
	fileTrail.value = null;
	moveErrors.value = [];
	view.value = { kind: "sector", track: 0, sector: 0 };
	viewer.value = HEX;
	viewerOver.value = HEX;
	loading.value = false;
	error.value = null;
};

/** The machine started: its formats and viewers. Another machine than the one before closes the disk. */
const setMachine = (config: Pick<MachineConfig, "name" | "disk">) => {
	if (machine.value && machine.value.name !== config.name) closeDisk();
	machine.value = config;
};

export function useDiskEditor() {
	return {
		machine,
		source,
		analysis,
		formatError,
		view,
		loading,
		error,
		expanded,
		selected,
		panel,
		fileTrail,
		viewer,
		viewerOver,
		viewers,
		fileViewers,
		hgrMode,
		disasmLabels,
		reading,
		openDisk,
		refreshDisk,
		writeLibraryDisk,
		renameEntry,
		editEntry,
		deleteEntries,
		moveEntries,
		reorderEntry,
		dragging,
		dropTarget,
		moveErrors,
		canMoveTo,
		fetchDiskData,
		openWithFormats,
		machineFormats,
		closeDisk,
		setMachine,
		setReading,
		homeView,
		ownerOfSector,
		ownerOfBlock,
	};
}
