import { beforeEach, describe, expect, it, vi } from "vitest";
import { DiskImage, FLOPPY_SIZE } from "@/lib/disk/formats/apple2/diskImage";
import { readDirectory, readFile } from "@/lib/disk/formats/apple2/prodos";
import { addFile, formatVolume } from "@/lib/disk/formats/apple2/prodos.write";
import type { MediaFile } from "@/types/bus.interface";
import type { CommandContext, CommandDef } from "@/types/command";
import { diskCommands } from "../commands/disk.commands";

/** The drive's disk (as the card gives it: a copy each time) and 64K of memory, paused or running */
let disk: MediaFile | null;
const memory = new Uint8Array(0x10000);
const vm = {
	isRunningOrStarting: false,
	pauseAndWait: vi.fn(async () => {
		vm.isRunningOrStarting = false;
	}),
	play: vi.fn(),
	syncBusState: vi.fn(),
	getDisk: vi.fn(async () => disk && { ...disk, data: disk.data.slice() }),
	setDisk: vi.fn(async (data: Uint8Array) => {
		if (!disk) return false;
		disk = { ...disk, data };
		return true;
	}),
	readPhysicalRange: (address: number, length: number) => memory.slice(address, address + length),
	// ROM from $D000: not written
	writePhysical: (address: number, value: number) => {
		if (address < 0xd000) memory[address] = value;
	},
};

const id = (text: string) => ({ text, value: undefined });
const run = (name: string, ...params: unknown[]) =>
	(diskCommands[name] as CommandDef).fn({ vm, params, opts: {} } as unknown as CommandContext);
const image = () => {
	if (!disk) throw new Error("no disk");
	return new DiskImage(disk.data.subarray(disk.start, disk.start + disk.length), disk.order);
};
const fileOf = (name: string) => {
	const entry = readDirectory(image()).entries.find((e) => e.name === name);
	return entry && { ...entry, data: readFile(image(), entry).data };
};

beforeEach(() => {
	vi.clearAllMocks();
	vm.isRunningOrStarting = false;
	memory.fill(0);
	disk = { data: formatVolume(280, "TEST"), start: 0, length: FLOPPY_SIZE, order: "prodos" };
});

describe("BSAVE", () => {
	it("saves memory to a BIN file, its aux type the start address", async () => {
		memory.set([0xde, 0xad, 0xbe, 0xef, 0x42], 0x300);
		expect(await run("BSAVE", id("vmtest"), { start: 0x300, end: 0x304 })).toBe(
			"Saved VMTEST on /TEST: $0300-$0304 (5 bytes)",
		);
		expect(fileOf("VMTEST")).toMatchObject({ fileType: 0x06, auxType: 0x300, eof: 5 });
		expect([...(fileOf("VMTEST")?.data ?? [])]).toEqual([0xde, 0xad, 0xbe, 0xef, 0x42]);
	});

	it("replaces a BIN file, not another type", async () => {
		await run("BSAVE", id("A"), { start: 0x300, end: 0x3ff });
		memory[0x2000] = 0x77;
		expect(await run("BSAVE", id("A"), { start: 0x2000, end: 0x2000 })).toMatch(/^Replaced A/);
		expect(fileOf("A")).toMatchObject({ auxType: 0x2000, eof: 1 });
		expect(readDirectory(image()).fileCount).toBe(1);

		addFile(image(), 2, { name: "TXT", data: new Uint8Array(1), fileType: 0x04, auxType: 0, locked: false });
		await expect(run("BSAVE", id("TXT"), { start: 0x300, end: 0x300 })).rejects.toThrow(/isn't a BIN file/);
	});

	it("pauses a running machine meanwhile, then runs it again", async () => {
		vm.isRunningOrStarting = true;
		await run("BSAVE", id("A"), { start: 0x300, end: 0x300 });
		expect(vm.pauseAndWait).toHaveBeenCalledOnce();
		expect(vm.play).toHaveBeenCalledOnce();
	});

	it("no disk, or not a ProDOS one: an error, nothing written", async () => {
		disk = { data: new Uint8Array(FLOPPY_SIZE), start: 0, length: FLOPPY_SIZE, order: "dos" };
		await expect(run("BSAVE", id("A"), { start: 0x300, end: 0x300 })).rejects.toThrow(/isn't a ProDOS volume/);
		disk = null;
		await expect(run("BSAVE", id("A"), { start: 0x300, end: 0x300 })).rejects.toThrow(/No disk/);
		expect(vm.setDisk).not.toHaveBeenCalled();
	});
});

describe("BLOAD", () => {
	beforeEach(async () => {
		memory.set([1, 2, 3], 0x300);
		await run("BSAVE", id("PROG"), { start: 0x300, end: 0x302 });
		memory.fill(0);
	});

	it("loads a BIN file at its aux type, or at the address given", async () => {
		expect(await run("BLOAD", id("PROG"))).toBe("Loaded PROG at $0300-$0302 (3 bytes)");
		expect([...memory.subarray(0x300, 0x303)]).toEqual([1, 2, 3]);
		await run("BLOAD", "/TEST/PROG", 0x2000);
		expect([...memory.subarray(0x2000, 0x2003)]).toEqual([1, 2, 3]);
	});

	it("says what didn't take (ROM)", async () => {
		expect(await run("BLOAD", id("PROG"), 0xcfff)).toMatch(/2 not written/);
	});

	it("a missing file, another volume: an error", async () => {
		await expect(run("BLOAD", id("NONE"))).rejects.toThrow(/no such file/);
		await expect(run("BLOAD", "/OTHER/PROG")).rejects.toThrow(/No volume \/OTHER/);
	});
});
