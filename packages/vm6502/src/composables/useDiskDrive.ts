// The disk drive of the machine: what is inserted (from the library, a file or a URL), ejecting, and the disk put
// back at startup. Shared by the toolbar's DiskDriveControl and the MCP tools. The machine's config says which
// formats of its disks (`disk.formats`), whose extensions are the images its drive takes: the library is shared by
// the machines, each sees its own disks.

import { shallowReadonly, shallowRef } from "vue";
import { useFormatting } from "@/composables/useDataFormattings";
import { useDiskEditor } from "@/composables/useDiskEditor";
import { type StoredDisk, useDiskStorage } from "@/composables/useDiskStorage";
import { formatExtensions } from "@/lib/disk/formats";
import { useNotes } from "@/composables/useNotes";
import { parseSymbolsText, useSymbols } from "@/composables/useSymbols";
import type { VirtualMachine } from "@/virtualmachine/virtualmachine.class";

// What is put back at startup, per machine (the key + ":" + the machine's name): a URL disk, else a library disk;
// neither = empty drive. The keys without a machine are the Apple's, from before there were others.
const ACTIVE_DISK_KEY = "vm6502_active_disk_name";
const ACTIVE_DISK_URL_KEY = "vm6502_active_disk_url";
/** Metadata disk key with an empty drive: the system set, as at startup before any disk. */
const NO_DISK = "*";

export type InsertedDisk = {
	key: IDBValidKey;
	name: string;
	size: number;
	type: StoredDisk["type"];
	symbolSourceUrl?: string;
};

const inserted = shallowRef<InsertedDisk | null>(null);

/** The image files the machine's drive takes (".d64"…); none without a drive. */
export const diskExtensions = (vm: VirtualMachine) => formatExtensions(vm.machineConfig.disk?.formats ?? []);

/** The file (a name, a path or a URL) is an image for the machine's drive: by its extension. */
export const isDiskFor = (vm: VirtualMachine, file: string) => {
	const name = file.split(/[?#]/)[0]?.toLowerCase() ?? "";
	return diskExtensions(vm).some((ext) => name.endsWith(ext.toLowerCase()));
};

const notADisk = (vm: VirtualMachine, file: string) => {
	const exts = diskExtensions(vm);
	return new Error(
		exts.length
			? `${file} isn't a disk for the ${vm.machineConfig.name} (${exts.join(", ")})`
			: `The ${vm.machineConfig.name} has no disk drive`,
	);
};

const storageKeys = (vm: VirtualMachine) => {
	const machine = vm.machineConfig.name;
	return { key: `${ACTIVE_DISK_KEY}:${machine}`, url: `${ACTIVE_DISK_URL_KEY}:${machine}` };
};

const remember = (vm: VirtualMachine, disk: { type: "physical" | "url"; key: IDBValidKey } | null) => {
	const keys = storageKeys(vm);
	try {
		localStorage.removeItem(keys.key);
		localStorage.removeItem(keys.url);
		if (disk?.type === "physical") localStorage.setItem(keys.key, String(disk.key));
		if (disk?.type === "url") localStorage.setItem(keys.url, String(disk.key));
	} catch {
		// storage unavailable: the disk just won't come back at startup
	}
};

const recalled = (vm: VirtualMachine) => {
	const keys = storageKeys(vm);
	try {
		const url = localStorage.getItem(keys.url);
		const key = localStorage.getItem(keys.key);
		if (url || key) return { url, key };
		// Legacy: one drive for all, before the machines had their own. Taken by the machine whose disk it is.
		const legacy = { url: localStorage.getItem(ACTIVE_DISK_URL_KEY), key: localStorage.getItem(ACTIVE_DISK_KEY) };
		const file = legacy.url ?? legacy.key;
		if (!file || !isDiskFor(vm, file)) return { url: null, key: null };
		localStorage.removeItem(ACTIVE_DISK_URL_KEY);
		localStorage.removeItem(ACTIVE_DISK_KEY);
		if (legacy.url) localStorage.setItem(keys.url, legacy.url);
		else if (legacy.key) localStorage.setItem(keys.key, legacy.key);
		return legacy;
	} catch {
		return { url: null, key: null };
	}
};

/** File name from a URL: last path segment, without the query or fragment, percent-decoded ("%20" → " "). */
const urlFileName = (url: string) => {
	const raw = url.split(/[?#]/)[0].split("/").pop() ?? "";
	let name = raw;
	try {
		name = decodeURIComponent(raw);
	} catch {
		// malformed escape (a lone "%"): keep the name as written
	}
	if (!name.trim()) throw new Error("Invalid disk name");
	return name;
};

/** A directory source lists build aliases and relative .sym paths in symbols.json. */
const fetchSourceSymbols = async (url: URL) => {
	const signal = AbortSignal.timeout(5000);
	const fetchAsset = async (asset: URL) => {
		const response = await fetch(asset.href, { cache: "no-cache", signal });
		if (!response.ok) throw new Error(`${asset.pathname} returned HTTP ${response.status}`);
		return response;
	};
	const readSymbols = async (asset: URL) => {
		const response = await fetchAsset(asset);
		const symbols = parseSymbolsText(await response.text());
		if (!symbols.length) throw new Error(`${asset.pathname} contains no readable labels`);
		return symbols;
	};
	if (!url.pathname.endsWith("/")) return readSymbols(url);

	const response = await fetchAsset(new URL("symbols.json", url));
	const manifest: unknown = await response.json().catch(() => {
		throw new Error("symbols.json must be a JSON object mapping build aliases to .sym paths");
	});
	if (!manifest || typeof manifest !== "object" || Array.isArray(manifest) || Object.keys(manifest).length === 0)
		throw new Error("symbols.json must be a non-empty object mapping build aliases to .sym paths");

	const aliases = new Set<string>();
	const files = Object.entries(manifest).map(([alias, path]) => {
		const prefix = alias.toUpperCase();
		if (!/^[a-z][a-z0-9]*(?:_[a-z0-9]+)*$/i.test(alias) || aliases.has(prefix))
			throw new Error(`Invalid or duplicate build alias "${alias}" in symbols.json`);
		aliases.add(prefix);
		if (typeof path !== "string") throw new Error(`Expected a .sym path for "${alias}" in symbols.json`);
		const asset = new URL(path, url);
		if (asset.origin !== url.origin || !asset.pathname.startsWith(url.pathname) || !/\.sym$/i.test(asset.pathname))
			throw new Error(`Expected a .sym file under the source directory for "${alias}"`);
		return { prefix, asset };
	});
	const groups = await Promise.all(
		files.map(async ({ prefix, asset }) =>
			(await readSymbols(asset)).map((symbol) => ({ ...symbol, ns: `${prefix}__${symbol.ns}` })),
		),
	);
	return groups.flat();
};

export function useDiskDrive() {
	const {
		saveDisk,
		saveUrlDisk,
		loadDisk,
		getAllDisks,
		deleteDisk,
		renameDisk,
		touchDisk,
		updateDiskData,
		getSymbolSourceUrl,
		setSymbolSourceUrl,
	} = useDiskStorage();
	const { replaceDiskSourceSymbols, setDiskKey: symbolsSetDiskKey } = useSymbols();
	const { setDiskKey: formattingsSetDiskKey } = useFormatting();
	const { setDiskKey: notesSetDiskKey } = useNotes();

	/** Labels, data formats and notes follow the disk. */
	const setMetadataDisk = async (key: string) => {
		await Promise.all([symbolsSetDiskKey(key), formattingsSetDiskKey(key), notesSetDiskKey(key)]);
	};

	const loadUrlSidecar = async (disk: InsertedDisk, url: string) => {
		const path = url.split(/[?#]/)[0]!;
		const dot = path.lastIndexOf(".");
		const symUrl = `${dot > path.lastIndexOf("/") ? path.slice(0, dot) : path}.sym`;
		try {
			const response = await fetch(symUrl);
			if (!response.ok) return;
			const symbols = parseSymbolsText(await response.text());
			if (symbols.length && inserted.value === disk) await replaceDiskSourceSymbols(String(disk.key), symbols);
		} catch (e) {
			console.warn(`Could not load symbols from ${symUrl}`, e);
		}
	};

	const setSymbolSource = async (key: IDBValidKey, source: string) => {
		const disk = inserted.value;
		if (!disk || disk.key !== key) throw new Error("Insert the disk before setting its symbol source");
		const url = source.trim() ? new URL(source.trim(), globalThis.document?.baseURI) : undefined;
		if (url && url.protocol !== "http:" && url.protocol !== "https:")
			throw new Error("Use an HTTP(S) URL or a path relative to the app");
		const symbols = url ? await fetchSourceSymbols(url) : [];
		await setSymbolSourceUrl(key, url?.href);
		if (inserted.value !== disk) return;
		const updated = { ...disk, symbolSourceUrl: url?.href };
		inserted.value = updated;
		await replaceDiskSourceSymbols(String(key), symbols);
		if (!url && disk.type === "url") await loadUrlSidecar(updated, String(key));
	};

	/**
	 * `mediaName` is the file name: the drive looks at its extension (`.2mg` has a header). The key comes back
	 * with the drive's writes (`saveWrites`).
	 */
	const insert = async (vm: VirtualMachine, disk: InsertedDisk, data: ArrayBuffer, mediaName: string) => {
		const url = await getSymbolSourceUrl(disk.key);
		if (url) disk.symbolSourceUrl = url;
		vm.insertDisk(new Uint8Array(data), { name: mediaName, key: disk.key });
		inserted.value = disk;
		await setMetadataDisk(String(disk.key));
		if (url) {
			try {
				const symbols = await fetchSourceSymbols(new URL(url));
				if (inserted.value === disk) await replaceDiskSourceSymbols(String(disk.key), symbols);
			} catch (e) {
				console.warn(`Could not refresh symbols from ${url}`, e);
			}
		}
		return disk;
	};

	/** The library's recent disks: a failure there doesn't fail the insertion. */
	const markUsed = async (key: IDBValidKey) => {
		try {
			await touchDisk(key);
		} catch (e) {
			console.warn(`Disk library: couldn't mark ${String(key)} as used`, e);
		}
	};

	/** Fetches a URL disk and its `.sym` file if there is one (its symbols go to that disk). */
	const insertFromUrl = async (vm: VirtualMachine, url: string, name = urlFileName(url)) => {
		if (!isDiskFor(vm, urlFileName(url))) throw notADisk(vm, urlFileName(url));
		const response = await fetch(url);
		if (!response.ok) throw new Error(`Failed to load disk: ${response.statusText}`);
		const buffer = await response.arrayBuffer();
		const disk = await insert(
			vm,
			{ key: url, name, size: buffer.byteLength, type: "url" },
			buffer,
			urlFileName(url),
		);
		if (!disk.symbolSourceUrl && inserted.value === disk) await loadUrlSidecar(disk, url);
	};

	/** Inserts a library disk (by key); it comes back at the next startup. */
	const insertFromLibrary = async (vm: VirtualMachine, key: IDBValidKey) => {
		const disk = await loadDisk(key);
		if (!disk) throw new Error(`No disk '${String(key)}' in the library`);
		if (!isDiskFor(vm, disk.path)) throw notADisk(vm, disk.name);
		if (disk.type === "url") await insertFromUrl(vm, disk.path, disk.name);
		else if (disk.type === "physical" && "data" in disk)
			await insert(
				vm,
				{ key, name: disk.name, size: disk.data.byteLength, type: disk.type },
				disk.data,
				disk.path,
			);
		remember(vm, { type: disk.type, key });
		await markUsed(key);
		return inserted.value as InsertedDisk;
	};

	/** Adds a file to the library and inserts it. */
	const insertFile = async (vm: VirtualMachine, fileName: string, data: ArrayBuffer) => {
		if (!isDiskFor(vm, fileName)) throw notADisk(vm, fileName);
		await saveDisk(fileName, fileName, fileName, data);
		return insertFromLibrary(vm, fileName);
	};

	/** Loads a URL disk, then adds it to the library (only if it loaded). */
	const insertUrl = async (vm: VirtualMachine, url: string) => {
		await insertFromUrl(vm, url);
		await saveUrlDisk(url, urlFileName(url), url);
		remember(vm, { type: "url", key: url });
		await markUsed(url);
		return inserted.value as InsertedDisk;
	};

	/** Empties the drive; the next startup has no disk either. */
	const eject = async (vm: VirtualMachine) => {
		vm.ejectDisk();
		inserted.value = null;
		remember(vm, null);
		await setMetadataDisk(NO_DISK);
	};

	/** Renames a library disk; the drive shows the new name if it is the one inserted. */
	const rename = async (key: IDBValidKey, name: string) => {
		await renameDisk(key, name);
		if (inserted.value?.key !== key) return;
		inserted.value = { ...inserted.value, name };
	};

	/**
	 * At startup, or another machine: its drive starts empty, then gets back the last disk inserted in it, unless
	 * it was ejected.
	 */
	const restoreLastDisk = async (vm: VirtualMachine) => {
		if (inserted.value) {
			inserted.value = null;
			await setMetadataDisk(NO_DISK);
		}
		if (!vm.machineConfig.disk) return;
		const last = recalled(vm);
		if (last.url) return insertFromUrl(vm, last.url, (await loadDisk(last.url))?.name);
		if (last.key) {
			const saved = await loadDisk(last.key);
			if (saved?.type === "physical") await insertFromLibrary(vm, last.key);
			return;
		}
		// Legacy: the Apple's disk was stored under key 5 (the slot); migrate it to the library.
		const legacy = await loadDisk(5);
		if (legacy?.type === "physical" && "data" in legacy && isDiskFor(vm, legacy.name)) {
			await deleteDisk(5);
			await saveDisk(legacy.name, legacy.name, legacy.name, legacy.data);
			await insertFromLibrary(vm, legacy.name);
		}
	};

	/**
	 * The drive wrote to its disk (`mediaChanged` from the worker): the new bytes go to the library, under the key
	 * it was inserted with (still that disk's, even if another was inserted since), and to the disk editor if it
	 * shows that disk. A URL disk isn't in the library: its writes last until it is ejected.
	 */
	const saveWrites = async (key: IDBValidKey | undefined, data: Uint8Array) => {
		const disk = key === undefined ? undefined : await loadDisk(key);
		if (disk?.type !== "physical") {
			console.warn(`Disk drive: ${String(key ?? "the disk")} isn't a library disk, its writes aren't saved`);
			return;
		}
		await updateDiskData(key as IDBValidKey, data.slice().buffer);
		// The disk editor looking at it reads it again (a BSAVE, a SAVE: a new file in its catalog)
		await useDiskEditor().refreshDisk(key as IDBValidKey);
	};

	/** The library disks the machine's drive takes. */
	const listDisks = async (vm: VirtualMachine) => (await getAllDisks()).filter((disk) => isDiskFor(vm, disk.path));

	return {
		inserted: shallowReadonly(inserted),
		listDisks,
		/** The whole library, every machine's disks */
		listAllDisks: getAllDisks,
		insertFromLibrary,
		insertFile,
		insertUrl,
		setSymbolSource,
		eject,
		rename,
		restoreLastDisk,
		saveWrites,
	};
}
