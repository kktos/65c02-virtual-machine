import { beforeEach, describe, expect, it, vi } from "vitest";
import type { StoredSymbol } from "@/composables/useSymbols";

// localStorage
const storage = new Map<string, string>();
vi.stubGlobal("localStorage", {
	getItem: (k: string) => storage.get(k) ?? null,
	setItem: (k: string, v: string) => storage.set(k, v),
	removeItem: (k: string) => storage.delete(k),
});

// The library (IndexedDB)
type Rec = { type: "physical" | "url"; name: string; path: string; size: number; data?: ArrayBuffer };
const library = new Map<unknown, Rec>();
const symbolSources = new Map<unknown, string | undefined>();
/** Keys marked as used (the library's recent disks), in order */
const touched: unknown[] = [];
vi.mock("@/composables/useDiskStorage", () => ({
	useDiskStorage: () => ({
		loadDisk: async (key: unknown) => {
			const rec = library.get(key);
			return rec && { ...rec, key };
		},
		getAllDisks: async () => [...library].map(([key, { data: _data, ...rec }]) => ({ ...rec, key })),
		saveDisk: async (key: unknown, name: string, path: string, data: ArrayBuffer) =>
			library.set(key, { type: "physical", name, path, size: data.byteLength, data }),
		saveUrlDisk: async (key: unknown, name: string, path: string) =>
			library.set(key, { type: "url", name, path, size: 0 }),
		deleteDisk: async (key: unknown) => library.delete(key),
		touchDisk: async (key: unknown) => void touched.push(key),
		updateDiskData: async (key: unknown, data: ArrayBuffer) => {
			const rec = library.get(key);
			if (rec) Object.assign(rec, { data, size: data.byteLength });
		},
		getSymbolSourceUrl: async (key: unknown) => symbolSources.get(key),
		setSymbolSourceUrl: async (key: unknown, url?: string) => void symbolSources.set(key, url),
		renameDisk: async (key: unknown, name: string) => {
			const rec = library.get(key);
			if (rec) rec.name = name;
		},
	}),
}));

// Metadata: records the order of disk switches and symbol additions
const events: string[] = [];
const sourceImports: StoredSymbol[][] = [];
const setDiskKey = (what: string) => async (key: string) => void events.push(`${what}:${key}`);
vi.mock("@/composables/useSymbols", async (importOriginal) => ({
	...(await importOriginal<typeof import("@/composables/useSymbols")>()),
	useSymbols: () => ({
		setDiskKey: setDiskKey("symbols"),
		replaceDiskSourceSymbols: async (key: string, symbols: StoredSymbol[]) => {
			sourceImports.push(symbols);
			events.push(`source:${key}:${symbols.map((symbol) => symbol.label).join(",")}`);
		},
	}),
}));
vi.mock("@/composables/useDataFormattings", () => ({ useFormatting: () => ({ setDiskKey: setDiskKey("formats") }) }));
// The disk editor: told when a disk changed
const refreshDisk = vi.fn(async (_key: unknown) => {});
vi.mock("@/composables/useDiskEditor", () => ({ useDiskEditor: () => ({ refreshDisk }) }));
vi.mock("@/composables/useNotes", () => ({ useNotes: () => ({ setDiskKey: setDiskKey("notes") }) }));

const { diskExtensions, isDiskFor, useDiskDrive } = await import("@/composables/useDiskDrive");
const drive = useDiskDrive();

const vm = {
	insertDisk: vi.fn(),
	ejectDisk: vi.fn(),
	machineConfig: { name: "Apple //e", disk: { enabled: true, formats: ["apple2"] } },
};
const asVm = vm as unknown as Parameters<typeof drive.eject>[0];
/** Another machine with its own drive */
const pet = {
	insertDisk: vi.fn(),
	ejectDisk: vi.fn(),
	machineConfig: { name: "PET", disk: { enabled: true, formats: ["cbm"] } },
};
const asPet = pet as unknown as Parameters<typeof drive.eject>[0];
const APPLE_KEY = "vm6502_active_disk_name:Apple //e";
const APPLE_URL_KEY = "vm6502_active_disk_url:Apple //e";
const bytes = (n: number) => new Uint8Array(n).buffer;

describe("useDiskDrive", () => {
	beforeEach(async () => {
		storage.clear();
		library.clear();
		symbolSources.clear();
		touched.length = 0;
		await drive.eject(asVm);
		events.length = 0;
		sourceImports.length = 0;
		vm.insertDisk.mockClear();
		vm.ejectDisk.mockClear();
		pet.insertDisk.mockClear();
	});

	it("inserts a library disk: the file name for the drive, metadata follows, remembered for the machine", async () => {
		library.set("game.2mg", { type: "physical", name: "My game", path: "game.2mg", size: 1024, data: bytes(1024) });
		const disk = await drive.insertFromLibrary(asVm, "game.2mg");

		expect(disk).toEqual({ key: "game.2mg", name: "My game", size: 1024, type: "physical" });
		expect(drive.inserted.value).toEqual(disk);
		expect(vm.insertDisk).toHaveBeenCalledWith(expect.any(Uint8Array), {
			name: "game.2mg",
			key: expect.anything(),
		});
		expect(events).toEqual(expect.arrayContaining(["symbols:game.2mg", "formats:game.2mg", "notes:game.2mg"]));
		expect(storage.get(APPLE_KEY)).toBe("game.2mg");
		expect(touched).toEqual(["game.2mg"]); // up the library's recent disks
	});

	it("marks a URL disk as used once it is in the library", async () => {
		vi.stubGlobal(
			"fetch",
			vi.fn(async (url: string) =>
				url.endsWith(".sym") ? new Response("", { status: 404 }) : new Response(new Uint8Array(4)),
			),
		);
		await drive.insertUrl(asVm, "https://x.org/c.po");
		expect(library.has("https://x.org/c.po")).toBe(true);
		expect(touched).toEqual(["https://x.org/c.po"]);
	});

	it("ejects: empty drive, no disk at the next startup, metadata back to no disk", async () => {
		library.set("a.po", { type: "physical", name: "a.po", path: "a.po", size: 4, data: bytes(4) });
		await drive.insertFromLibrary(asVm, "a.po");
		events.length = 0;

		await drive.eject(asVm);
		expect(vm.ejectDisk).toHaveBeenCalledWith();
		expect(drive.inserted.value).toBeNull();
		expect(storage.size).toBe(0);
		expect(events).toEqual(expect.arrayContaining(["symbols:*", "formats:*", "notes:*"]));

		vm.insertDisk.mockClear();
		await drive.restoreLastDisk(asVm);
		expect(vm.insertDisk).not.toHaveBeenCalled();
		expect(drive.inserted.value).toBeNull();
	});

	it("puts the last disk back at startup", async () => {
		library.set("a.po", { type: "physical", name: "a.po", path: "a.po", size: 4, data: bytes(4) });
		storage.set(APPLE_KEY, "a.po");
		await drive.restoreLastDisk(asVm);
		expect(drive.inserted.value?.key).toBe("a.po");
	});

	it("takes the disk remembered before the machines had their own, if it's one for the machine", async () => {
		library.set("a.po", { type: "physical", name: "a.po", path: "a.po", size: 4, data: bytes(4) });
		storage.set("vm6502_active_disk_name", "a.po");
		await drive.restoreLastDisk(asPet);
		expect(drive.inserted.value).toBeNull(); // not the PET's
		expect(storage.get("vm6502_active_disk_name")).toBe("a.po");

		await drive.restoreLastDisk(asVm);
		expect(drive.inserted.value?.key).toBe("a.po");
		expect(storage.has("vm6502_active_disk_name")).toBe(false); // now the Apple's
		expect(storage.get(APPLE_KEY)).toBe("a.po");
	});

	it("each machine has its own drive: another machine starts empty, then gets its own disk back", async () => {
		library.set("a.po", { type: "physical", name: "a.po", path: "a.po", size: 4, data: bytes(4) });
		library.set("games.d64", { type: "physical", name: "games", path: "games.d64", size: 8, data: bytes(8) });
		await drive.insertFromLibrary(asVm, "a.po");
		events.length = 0;

		await drive.restoreLastDisk(asPet);
		expect(drive.inserted.value).toBeNull();
		expect(events).toEqual(expect.arrayContaining(["symbols:*"])); // not the Apple disk's labels
		await drive.insertFromLibrary(asPet, "games.d64");
		expect(pet.insertDisk).toHaveBeenCalledWith(expect.any(Uint8Array), {
			name: "games.d64",
			key: expect.anything(),
		});

		await drive.restoreLastDisk(asVm);
		expect(drive.inserted.value?.key).toBe("a.po");
		await drive.restoreLastDisk(asPet);
		expect(drive.inserted.value?.key).toBe("games.d64");
	});

	it("lists, and inserts, only the images the machine's drive takes", async () => {
		library.set("a.po", { type: "physical", name: "a.po", path: "a.po", size: 4, data: bytes(4) });
		library.set("games.d64", { type: "physical", name: "games", path: "games.d64", size: 8, data: bytes(8) });
		library.set("https://x.org/b.D64?raw=1", {
			type: "url",
			name: "b",
			path: "https://x.org/b.D64?raw=1",
			size: 0,
		});
		expect((await drive.listDisks(asVm)).map((d) => d.key)).toEqual(["a.po"]);
		expect((await drive.listDisks(asPet)).map((d) => d.key)).toEqual(["games.d64", "https://x.org/b.D64?raw=1"]);
		expect((await drive.listAllDisks()).length).toBe(3);

		await expect(drive.insertFromLibrary(asPet, "a.po")).rejects.toThrow("a.po isn't a disk for the PET (.d64)");
		await expect(drive.insertFile(asPet, "x.dsk", bytes(4))).rejects.toThrow("x.dsk isn't a disk for the PET");
		await expect(drive.insertUrl(asPet, "https://x.org/c.po")).rejects.toThrow("c.po isn't a disk for the PET");
		expect(pet.insertDisk).not.toHaveBeenCalled();
		expect(library.has("x.dsk")).toBe(false);
	});

	it("the drive takes the extensions of the machine's disk formats", () => {
		expect(diskExtensions(asVm)).toEqual([".po", ".2mg", ".dsk", ".do", ".hdv"]);
		expect(diskExtensions(asPet)).toEqual([".d64"]);
		expect(isDiskFor(asVm, "https://x.org/master.DO?raw=1")).toBe(true);
		expect(isDiskFor(asVm, "game.woz")).toBe(false);
		const noDrive = { machineConfig: { name: "KlausTest" } } as unknown as typeof asVm;
		expect(diskExtensions(noDrive)).toEqual([]);
	});

	it("adds a file to the library and inserts it", async () => {
		await drive.insertFile(asVm, "new.dsk", bytes(8));
		expect(library.get("new.dsk")).toMatchObject({ type: "physical", path: "new.dsk" });
		expect(drive.inserted.value).toMatchObject({ key: "new.dsk", size: 8 });
	});

	it("remembers a local disk's symbol source and reloads it when the disk is restored", async () => {
		const key = "local.po";
		const url = "https://example.com/vm/applesoft2/applesoft2.sym";
		await drive.insertFile(asVm, key, bytes(4));
		const fetchMock = vi.fn(async () => new Response("BASIC:\n  ENTRY: label number = $2000"));
		vi.stubGlobal("fetch", fetchMock);
		vi.stubGlobal("document", { baseURI: "https://example.com/vm/" });
		await drive.setSymbolSource(key, "applesoft2/applesoft2.sym");
		expect(symbolSources.get(key)).toBe(url);
		expect(events).toContain(`source:${key}:ENTRY`);

		fetchMock.mockResolvedValueOnce(new Response("<html>Index page</html>"));
		await expect(drive.setSymbolSource(key, "https://example.com/bad.sym")).rejects.toThrow("no readable labels");
		expect(symbolSources.get(key)).toBe(url);

		events.length = 0;
		await drive.restoreLastDisk(asVm);
		expect(fetchMock).toHaveBeenCalledTimes(3);
		expect(events).toContain(`source:${key}:ENTRY`);

		await drive.setSymbolSource(key, "");
		expect(symbolSources.get(key)).toBeUndefined();
		expect(events).toContain(`source:${key}:`);
		await drive.restoreLastDisk(asVm);
		expect(fetchMock).toHaveBeenCalledTimes(3);
	});

	it("loads a directory's listed builds together and keeps the previous import if any file fails", async () => {
		const key = "local.po";
		const base = "https://example.com/builds/";
		await drive.insertFile(asVm, key, bytes(4));
		let secondBuildAvailable = true;
		const fetchMock = vi.fn(async (url: string) => {
			if (url === `${base}symbols.json`)
				return Response.json({ build2: "two/labels.sym", build1: "one/labels.sym" });
			if (url === `${base}two/labels.sym` && secondBuildAvailable)
				return new Response("BASIC [scope=lc_bank1]:\n  ENTRY: label number = $D000");
			if (url === `${base}one/labels.sym`)
				return new Response("BASIC [scope=lc_bank1]:\n  ENTRY: label number = $D000");
			return new Response(null, { status: 404 });
		});
		vi.stubGlobal("fetch", fetchMock);
		await drive.setSymbolSource(key, base);
		expect(symbolSources.get(key)).toBe(base);
		expect(sourceImports).toEqual([
			[
				{ ns: "BUILD2__BASIC", scope: "lc_bank1", label: "ENTRY", addr: 0xd000, src: "" },
				{ ns: "BUILD1__BASIC", scope: "lc_bank1", label: "ENTRY", addr: 0xd000, src: "" },
			],
		]);

		await drive.restoreLastDisk(asVm);
		expect(sourceImports).toHaveLength(2);
		secondBuildAvailable = false;
		await expect(drive.setSymbolSource(key, base)).rejects.toThrow("/builds/two/labels.sym returned HTTP 404");
		expect(sourceImports).toHaveLength(2);
		expect(symbolSources.get(key)).toBe(base);
	});

	it("uses an explicit source in place of a URL disk's automatic sidecar", async () => {
		const disk = "https://example.com/game.po";
		const source = "https://example.com/applesoft2.sym";
		symbolSources.set(disk, source);
		const fetchMock = vi.fn(async (url: string) =>
			url === disk ? new Response(bytes(4)) : new Response("BASIC:\n  ENTRY: label number = $2000"),
		);
		vi.stubGlobal("fetch", fetchMock);
		await drive.insertUrl(asVm, disk);
		expect(fetchMock.mock.calls.map(([url]) => url)).toEqual([disk, source]);
		expect(events).toContain(`source:${disk}:ENTRY`);
	});

	it("URL disk: its .sym symbols go to that disk, not the previous one", async () => {
		const fetchMock = vi.fn(async (url: string) =>
			url.endsWith(".sym")
				? { ok: true, text: async () => "GAME:\n  ENTRY: label number = $2000" }
				: { ok: true, arrayBuffer: async () => bytes(16), statusText: "" },
		);
		vi.stubGlobal("fetch", fetchMock);
		await drive.insertUrl(asVm, "https://example.com/disks/game.po?x=1");

		expect(fetchMock).toHaveBeenCalledWith("https://example.com/disks/game.sym");
		const sourceIndex = events.indexOf("source:https://example.com/disks/game.po?x=1:ENTRY");
		expect(sourceIndex).toBeGreaterThan(events.indexOf("symbols:https://example.com/disks/game.po?x=1"));
		expect(vm.insertDisk).toHaveBeenCalledWith(expect.any(Uint8Array), { name: "game.po", key: expect.anything() });
		expect(library.get("https://example.com/disks/game.po?x=1")).toMatchObject({ type: "url" });
		expect(storage.get(APPLE_URL_KEY)).toBe("https://example.com/disks/game.po?x=1");
	});

	it("URL disk: its name is unescaped (%20 → space)", async () => {
		vi.stubGlobal(
			"fetch",
			vi.fn(async () => ({ ok: true, arrayBuffer: async () => bytes(16), statusText: "" })),
		);
		const url = "https://example.com/Apple%20DOS%203.3%20January%201983.dsk";
		await drive.insertUrl(asVm, url);

		expect(library.get(url)).toMatchObject({ type: "url", name: "Apple DOS 3.3 January 1983.dsk" });
		expect(drive.inserted.value).toMatchObject({ key: url, name: "Apple DOS 3.3 January 1983.dsk" });
	});

	it("URL disk: a malformed escape keeps the name as written", async () => {
		vi.stubGlobal(
			"fetch",
			vi.fn(async () => ({ ok: true, arrayBuffer: async () => bytes(16), statusText: "" })),
		);
		await drive.insertUrl(asVm, "https://example.com/100%.dsk");
		expect(drive.inserted.value).toMatchObject({ name: "100%.dsk" });
	});

	it("unknown library disk: error, drive unchanged", async () => {
		await expect(drive.insertFromLibrary(asVm, "nope")).rejects.toThrow(/No disk 'nope'/);
		expect(vm.insertDisk).not.toHaveBeenCalled();
	});

	it("renaming the inserted disk renames it in the drive too", async () => {
		library.set("a.po", { type: "physical", name: "a.po", path: "a.po", size: 4, data: bytes(4) });
		library.set("b.po", { type: "physical", name: "b.po", path: "b.po", size: 4, data: bytes(4) });
		await drive.insertFromLibrary(asVm, "a.po");

		await drive.rename("b.po", "Other");
		expect(drive.inserted.value?.name).toBe("a.po");

		await drive.rename("a.po", "My disk");
		expect(library.get("a.po")?.name).toBe("My disk");
		expect(drive.inserted.value).toMatchObject({ key: "a.po", name: "My disk" });
	});

	it("a renamed URL disk keeps its name when put back at startup", async () => {
		const url = "https://example.com/game.po";
		vi.stubGlobal("fetch", async (u: string) =>
			u.endsWith(".sym") ? { ok: false } : { ok: true, arrayBuffer: async () => bytes(16), statusText: "" },
		);
		library.set(url, { type: "url", name: "My game", path: url, size: 0 });
		storage.set(APPLE_URL_KEY, url);

		await drive.restoreLastDisk(asVm);
		expect(drive.inserted.value).toMatchObject({ key: url, name: "My game" });
		expect(vm.insertDisk).toHaveBeenCalledWith(expect.any(Uint8Array), { name: "game.po", key: expect.anything() });
	});

	it("the drive's writes go to the library, and the disk editor reads the disk again", async () => {
		library.set("a.po", { type: "physical", name: "a.po", path: "a.po", size: 4, data: bytes(4) });
		refreshDisk.mockClear();
		await drive.saveWrites("a.po", new Uint8Array([1, 2, 3, 4]));
		expect([...new Uint8Array(library.get("a.po")?.data as ArrayBuffer)]).toEqual([1, 2, 3, 4]);
		expect(refreshDisk).toHaveBeenCalledWith("a.po");
	});

	it("a URL disk's writes aren't saved: the editor isn't told", async () => {
		library.set("u", { type: "url", name: "u.po", path: "https://x.org/u.po", size: 0 });
		refreshDisk.mockClear();
		vi.spyOn(console, "warn").mockImplementation(() => {});
		await drive.saveWrites("u", new Uint8Array(4));
		expect(refreshDisk).not.toHaveBeenCalled();
	});
});
