import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";

const windows = { open: vi.fn(), close: vi.fn() };
let release: (() => void) | undefined;
/** Disks written (a rename): their bytes, read back by loadDisk */
const stored = new Map<string, ArrayBuffer>();
const loadDisk = vi.fn(async (key: string) => {
	if (key === "slow.po") await new Promise<void>((resolve) => (release = resolve));
	return { type: "physical", name: key, path: key, data: stored.get(key) ?? new ArrayBuffer(143360) };
});
const updateDiskData = vi.fn(async (key: string, data: ArrayBuffer) => {
	stored.set(key, data);
});

vi.mock("@/composables/useFloatingWindows", () => ({ useFloatingWindows: () => windows }));
vi.mock("@/composables/useDiskStorage", () => ({ useDiskStorage: () => ({ loadDisk, updateDiskData }) }));
/** The machine and the disk in its drive: none, unless a test puts them there */
const machine: { vm: { value: unknown } } = { vm: { value: null } };
const drive: { inserted: { value: { key: string } | null } } = { inserted: { value: null } };
vi.mock("@/composables/useMachine", () => ({ useMachine: () => machine }));
vi.mock("@/composables/useDiskDrive", () => ({ useDiskDrive: () => drive }));

const { DISK_EDITOR_ID, useDiskEditor } = await import("@/composables/useDiskEditor");
const { formatVolume } = await import("@/lib/disk/formats/apple2/prodos.write");
const { apple2Format } = await import("@/lib/disk/formats/apple2/apple2.format");

const apple = {
	name: "Apple //e",
	disk: { enabled: true, formats: ["apple2"], viewers: ["hgr"] },
};
const pet = { name: "PET", disk: { enabled: true, formats: ["cbm"], viewers: ["disasm"] } };

describe("useDiskEditor: closeDisk", () => {
	const editor = useDiskEditor();

	beforeEach(() => {
		editor.setMachine(apple);
		editor.closeDisk();
		vi.clearAllMocks();
	});

	it("closes the window and forgets the disk", async () => {
		await editor.openDisk("conan.po");
		editor.viewer.value = "hgr";
		editor.expanded.add("/CONAN");
		expect(editor.source.value?.key).toBe("conan.po");

		editor.closeDisk();
		expect(windows.close).toHaveBeenCalledWith(DISK_EDITOR_ID);
		expect(editor.source.value).toBeNull();
		expect(editor.analysis.value).toBeNull();
		expect(editor.viewer.value).toBe("hex");
		expect(editor.expanded.size).toBe(0);
	});

	it("the same disk opened again is loaded again", async () => {
		await editor.openDisk("conan.po");
		editor.closeDisk();
		await editor.openDisk("conan.po");
		expect(loadDisk).toHaveBeenCalledTimes(2);
		expect(editor.source.value?.key).toBe("conan.po");
	});

	it("a load in flight when it closes is dropped", async () => {
		const opening = editor.openDisk("slow.po");
		await vi.waitFor(() => expect(release).toBeDefined());
		editor.closeDisk();
		release?.();
		await opening;
		expect(editor.source.value).toBeNull();
		expect(editor.loading.value).toBe(false);
	});
});

describe("useDiskEditor: the machine's formats and viewers", () => {
	const editor = useDiskEditor();

	beforeEach(() => {
		editor.setMachine(apple);
		editor.closeDisk();
		vi.clearAllMocks();
	});

	it("opens a disk with the machine's format, at its home", async () => {
		await editor.openDisk("blank.po");
		expect(editor.analysis.value?.badge.label).toBe("Unknown format");
		expect(editor.view.value).toEqual({ kind: "sector", track: 0, sector: 0 });
		expect(editor.viewers.value).toEqual(["hgr"]);
	});

	it("says why when none of the machine's formats takes the disk", async () => {
		editor.setMachine(pet);
		await editor.openDisk("blank.po");
		expect(editor.analysis.value).toBeNull();
		expect(editor.formatError.value).toMatch(/not a disk the editor reads as Commodore/);
	});

	it("another machine closes the disk; the same one again keeps it", async () => {
		await editor.openDisk("blank.po");
		editor.setMachine({ ...apple });
		expect(editor.source.value?.key).toBe("blank.po");
		editor.setMachine(pet);
		expect(editor.source.value).toBeNull();
		expect(editor.viewers.value).toEqual(["disasm"]);
	});
});

describe("useDiskEditor: renaming", () => {
	const editor = useDiskEditor();

	beforeEach(() => {
		editor.setMachine(apple);
		editor.closeDisk();
		vi.clearAllMocks();
		const disk = formatVolume(280, "HD");
		const opened = apple2Format.open(disk, "hd.po", null)!;
		opened.target!.addFiles("/HD", [
			{ name: "SONG", data: new Uint8Array(10), fileType: 6, auxType: 0, locked: false },
		]);
		stored.set("hd.po", disk.buffer);
	});

	it("saves the disk, the editor where it was under the new name", async () => {
		await editor.openDisk("hd.po");
		editor.view.value = { kind: "file", id: "/HD/SONG" };
		editor.selected.add("/HD/SONG");
		expect(await editor.renameEntry("/HD/SONG", "tune")).toBe("/HD/TUNE");
		expect(updateDiskData).toHaveBeenCalledOnce();
		expect(editor.view.value).toEqual({ kind: "file", id: "/HD/TUNE" });
		expect([...editor.selected]).toEqual(["/HD/TUNE"]);
		expect(editor.analysis.value?.readFile("/HD/TUNE")).not.toBeNull();
	});

	it("the volume: every id moves", async () => {
		await editor.openDisk("hd.po");
		editor.expanded.add("/HD");
		editor.fileTrail.value = { fileId: "/HD/SONG", group: "Data", kind: "data", items: [] };
		expect(await editor.renameEntry("/HD", "work")).toBe("/WORK");
		expect(editor.fileTrail.value?.fileId).toBe("/WORK/SONG");
		expect(editor.view.value).toEqual({ kind: "dir", id: "/WORK" });
		expect([...editor.expanded]).toEqual(["/WORK"]);
	});

	it("the same name, no such entry: nothing saved", async () => {
		await editor.openDisk("hd.po");
		await expect(editor.renameEntry("/HD/SONG", "song")).resolves.toBe("/HD/SONG");
		await expect(editor.renameEntry("/HD/NONE", "x")).rejects.toThrow(/isn't in the directory/);
		expect(updateDiskData).not.toHaveBeenCalled();
	});
});

describe("useDiskEditor: editing an entry", () => {
	const editor = useDiskEditor();

	beforeEach(() => {
		editor.setMachine(apple);
		editor.closeDisk();
		vi.clearAllMocks();
		const disk = formatVolume(280, "HD");
		apple2Format
			.open(disk, "hd.po", null)!
			.target!.addFiles("/HD", [
				{ name: "SONG", data: new Uint8Array(10), fileType: 6, auxType: 0, locked: true },
			]);
		stored.set("hd.po", disk.buffer);
	});

	it("unlocked and renamed at once (unlocked first), saved once", async () => {
		await editor.openDisk("hd.po");
		expect(await editor.editEntry("/HD/SONG", { name: "tune", locked: false, fileType: 4 })).toBe("/HD/TUNE");
		expect(updateDiskData).toHaveBeenCalledOnce();
		expect(editor.analysis.value?.edit?.info("/HD/TUNE")).toMatchObject({ fileType: 4, locked: false });
	});

	it("renamed and locked at once (locked after); a locked one not renamed, nothing saved", async () => {
		await editor.openDisk("hd.po");
		await expect(editor.editEntry("/HD/SONG", { name: "tune" })).rejects.toThrow(/SONG is locked/);
		expect(updateDiskData).not.toHaveBeenCalled();
		await editor.editEntry("/HD/SONG", { locked: false });
		expect(await editor.editEntry("/HD/SONG", { name: "tune", locked: true, auxType: 0x4000 })).toBe("/HD/TUNE");
		expect(editor.analysis.value?.edit?.info("/HD/TUNE")).toMatchObject({ auxType: 0x4000, locked: true });
	});
});

describe("useDiskEditor: deleting files", () => {
	const editor = useDiskEditor();

	beforeEach(() => {
		editor.setMachine(apple);
		editor.closeDisk();
		vi.clearAllMocks();
		const disk = formatVolume(280, "HD");
		const file = (name: string, locked: boolean) => ({
			name,
			data: new Uint8Array(10),
			fileType: 6,
			auxType: 0,
			locked,
		});
		apple2Format
			.open(disk, "hd.po", null)!
			.target!.addFiles("/HD", [file("SONG", false), file("TUNE", false), file("KEPT", true)]);
		stored.set("hd.po", disk.buffer);
	});

	it("those that can be, saved once; a locked one says why; the editor back on its directory", async () => {
		await editor.openDisk("hd.po");
		editor.view.value = { kind: "file", id: "/HD/SONG" };
		for (const id of ["/HD/SONG", "/HD/TUNE", "/HD/KEPT"]) editor.selected.add(id);
		expect(await editor.deleteEntries([...editor.selected], "/HD")).toEqual([
			{ id: "/HD/SONG" },
			{ id: "/HD/TUNE" },
			{ id: "/HD/KEPT", error: "KEPT is locked" },
		]);
		expect(updateDiskData).toHaveBeenCalledOnce();
		expect(editor.view.value).toEqual({ kind: "dir", id: "/HD" });
		expect([...editor.selected]).toEqual(["/HD/KEPT"]);
		expect(editor.analysis.value?.readDir("/HD").entries.map((e) => e.name)).toEqual(["KEPT"]);
	});

	it("none deleted: nothing saved", async () => {
		await editor.openDisk("hd.po");
		expect(await editor.deleteEntries(["/HD/KEPT"], "/HD")).toEqual([{ id: "/HD/KEPT", error: "KEPT is locked" }]);
		expect(updateDiskData).not.toHaveBeenCalled();
	});
});

describe("useDiskEditor: moving files", () => {
	const editor = useDiskEditor();

	beforeEach(async () => {
		editor.setMachine(apple);
		editor.closeDisk();
		vi.clearAllMocks();
		const { DiskImage } = await import("@/lib/disk/formats/apple2/diskImage");
		const { addFile } = await import("@/lib/disk/formats/apple2/prodos.write");
		const { readDirectory } = await import("@/lib/disk/formats/apple2/prodos");
		const disk = formatVolume(280, "HD");
		const image = new DiskImage(disk, "prodos");
		const file = (name: string, locked = false) => ({
			name,
			data: new Uint8Array(10),
			fileType: 6,
			auxType: 0,
			locked,
		});
		// A subdirectory SUB: a file made one (its entry's storage type, its key block a header)
		addFile(image, 2, { ...file("SUB"), data: new Uint8Array(512), fileType: 0x0f });
		const entry = readDirectory(image).entries[0]!;
		const b = image.readBlock(2).slice();
		b[4 + entry.index * 0x27] = 0xd3;
		image.writeBlock(2, b);
		const key = new Uint8Array(512);
		key.set([0xe3, 0x53, 0x55, 0x42], 4);
		key[4 + 0x10] = 0x75;
		key.set([0x27, 0x0d, 0, 0, 2, 0, entry.index + 1, 0x27], 4 + 0x1f);
		image.writeBlock(entry.keyPointer, key);
		addFile(image, 2, file("SONG"));
		addFile(image, 2, file("KEPT", true));
		stored.set("hd.po", disk.buffer);
	});

	it("only to a directory the entries dragged aren't in, nor are", async () => {
		await editor.openDisk("hd.po");
		editor.dragging.value = ["/HD/SONG", "/HD/SUB"];
		expect(editor.canMoveTo("/HD")).toBe(false);
		expect(editor.canMoveTo("/HD/SUB")).toBe(false);
		editor.dragging.value = ["/HD/SONG"];
		expect(editor.canMoveTo("/HD/SUB")).toBe(true);
		editor.dragging.value = null;
		expect(editor.canMoveTo("/HD/SUB")).toBe(false);
	});

	it("those that can be, saved once; a locked one says why; the editor follows them", async () => {
		await editor.openDisk("hd.po");
		editor.view.value = { kind: "dir", id: "/HD" };
		editor.selected.add("/HD/SONG");
		editor.selected.add("/HD/KEPT");
		expect(await editor.moveEntries(["/HD/SONG", "/HD/KEPT"], "/HD/SUB")).toEqual([
			{ id: "/HD/SONG", to: "/HD/SUB/SONG" },
			{ id: "/HD/KEPT", error: "KEPT is locked" },
		]);
		expect(updateDiskData).toHaveBeenCalledOnce();
		expect(editor.moveErrors.value).toEqual(["KEPT is locked"]);
		expect([...editor.selected]).toEqual(["/HD/KEPT"]);
		expect(editor.expanded.has("/HD/SUB")).toBe(true);
		expect(editor.analysis.value?.readDir("/HD/SUB").entries.map((e) => e.name)).toEqual(["SONG"]);
		expect(editor.analysis.value?.readDir("/HD").entries.map((e) => e.name)).toEqual(["SUB", "KEPT"]);
	});

	it("reordered one place up or down, a subdirectory still found by its entry; the ends refuse", async () => {
		await editor.openDisk("hd.po");
		const names = () => editor.analysis.value?.readDir("/HD").entries.map((e) => e.name);
		expect(names()).toEqual(["SUB", "SONG", "KEPT"]);
		expect(await editor.reorderEntry("/HD/SONG", -1)).toBe("/HD/SONG");
		expect(names()).toEqual(["SONG", "SUB", "KEPT"]);
		await editor.reorderEntry("/HD/SUB", 1);
		expect(names()).toEqual(["SONG", "KEPT", "SUB"]);
		await expect(editor.reorderEntry("/HD/SUB", 1)).rejects.toThrow(/already last/);
		await expect(editor.reorderEntry("/HD/SONG", -1)).rejects.toThrow(/already first/);
		// SUB's header points to its new place: a file moved into it is still counted
		editor.dragging.value = ["/HD/SONG"];
		expect(editor.canMoveTo("/HD/SUB")).toBe(true);
		await editor.moveEntries(["/HD/SONG"], "/HD/SUB");
		expect(editor.analysis.value?.readDir("/HD/SUB").entries.map((e) => e.name)).toEqual(["SONG"]);
	});
});

describe("useDiskEditor: the disk in the drive", () => {
	const editor = useDiskEditor();
	/** The drive's bytes: the library's, with a write of the machine's not saved yet */
	let driveBytes: Uint8Array;
	const vm = {
		isRunningOrStarting: true,
		pauseAndWait: vi.fn(async () => {}),
		play: vi.fn(),
		getDisk: vi.fn(async () => ({
			data: driveBytes.slice(),
			start: 0,
			length: driveBytes.length,
			order: "prodos",
		})),
		setDisk: vi.fn(async (_data: Uint8Array) => true),
		insertDisk: vi.fn(),
	};

	beforeEach(() => {
		editor.setMachine(apple);
		editor.closeDisk();
		vi.clearAllMocks();
		const disk = formatVolume(280, "HD");
		const file = (name: string) => ({ name, data: new Uint8Array(10), fileType: 6, auxType: 0, locked: false });
		apple2Format.open(disk, "hd.po", null)!.target!.addFiles("/HD", [file("SONG")]);
		stored.set("hd.po", disk.buffer.slice(0));
		driveBytes = disk.slice();
		apple2Format.open(driveBytes, "hd.po", null)!.target!.addFiles("/HD", [file("SAVED")]);
		machine.vm.value = vm;
		drive.inserted.value = { key: "hd.po" };
	});

	afterEach(() => {
		machine.vm.value = null;
		drive.inserted.value = null;
	});

	it("is changed on the drive's bytes, the machine paused meanwhile, and goes to the drive and the library", async () => {
		await editor.openDisk("hd.po");
		expect(await editor.renameEntry("/HD/SONG", "tune")).toBe("/HD/TUNE");
		expect(vm.pauseAndWait).toHaveBeenCalledOnce();
		expect(vm.play).toHaveBeenCalledOnce();
		const sent = vm.setDisk.mock.calls[0][0];
		const files = apple2Format.open(sent, "hd.po", null)!;
		expect(files.readFile("/HD/TUNE")).not.toBeNull();
		expect(files.readFile("/HD/SAVED")).not.toBeNull();
		expect(new Uint8Array(stored.get("hd.po")!)).toEqual(sent);
		expect(editor.analysis.value?.readFile("/HD/SAVED")).not.toBeNull();
		expect(vm.insertDisk).not.toHaveBeenCalled();
	});

	it("nothing changed: nothing sent, the machine running again", async () => {
		await editor.openDisk("hd.po");
		await editor.renameEntry("/HD/SONG", "song");
		expect(vm.setDisk).not.toHaveBeenCalled();
		expect(updateDiskData).not.toHaveBeenCalled();
		expect(vm.play).toHaveBeenCalledOnce();
	});

	it("a drive that doesn't hand out its disk gets it inserted again", async () => {
		vm.getDisk.mockResolvedValueOnce(null as never);
		await editor.openDisk("hd.po");
		await editor.renameEntry("/HD/SONG", "tune");
		expect(vm.insertDisk).toHaveBeenCalledWith(expect.any(Uint8Array), { name: "hd.po", key: "hd.po" });
		expect(apple2Format.open(vm.insertDisk.mock.calls[0][0], "hd.po", null)!.readFile("/HD/TUNE")).not.toBeNull();
	});

	it("another disk in the drive: the library's bytes, the machine left alone", async () => {
		drive.inserted.value = { key: "other.po" };
		await editor.openDisk("hd.po");
		await editor.renameEntry("/HD/SONG", "tune");
		expect(vm.pauseAndWait).not.toHaveBeenCalled();
		expect(vm.getDisk).not.toHaveBeenCalled();
		expect(
			apple2Format.open(new Uint8Array(stored.get("hd.po")!), "hd.po", null)!.readFile("/HD/SAVED"),
		).toBeNull();
	});
});
