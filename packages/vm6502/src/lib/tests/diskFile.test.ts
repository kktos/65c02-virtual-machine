import { describe, expect, it } from "vitest";
import { parseCiderName, resolveDiskPath, writeDiskFile } from "@/lib/disk/diskFile.lib";
import { apple2Format } from "@/lib/disk/formats/apple2/apple2.format";
import { DiskImage, FLOPPY_SIZE } from "@/lib/disk/formats/apple2/diskImage";
import { readDirectory, readFile } from "@/lib/disk/formats/apple2/prodos";
import { findPath, formatVolume } from "@/lib/disk/formats/apple2/prodos.write";

const volume = () => formatVolume(FLOPPY_SIZE / 512, "VOL");
/** A subdirectory SUB by hand (as diskWrite.test.ts): key block 7, an entry in the volume directory */
function addSubdirectory(image: DiskImage) {
	const key = image.readBlock(7).slice();
	key.fill(0);
	key[4] = 0xe3;
	key.set(
		[..."SUB"].map((c) => c.charCodeAt(0)),
		5,
	);
	key[4 + 0x10] = 0x75;
	key.set([0x27, 0x0d], 4 + 0x1f);
	key.set([2, 0, 2, 0x27], 4 + 0x23);
	image.writeBlock(7, key);
	const vol = image.readBlock(2).slice();
	vol.set(
		[0xd3, ..."SUB"].map((c) => (typeof c === "number" ? c : c.charCodeAt(0))),
		4 + 0x27,
	);
	vol.set([0x0f, 7, 0, 1, 0, 0, 2, 0], 4 + 0x27 + 0x10);
	vol[4 + 0x21] = 1;
	image.writeBlock(2, vol);
	const bitmap = image.readBlock(6).slice();
	bitmap[0] &= ~0x01;
	image.writeBlock(6, bitmap);
}
const open = (data: Uint8Array) => () => apple2Format.open(data, "test.po", null);
const program = Uint8Array.from([1, 8, 10, 0, 0xba, 0, 0, 0]);

describe("parseCiderName", () => {
	it("reads a name#TTAAAA, an extension after it dropped", () => {
		expect(parseCiderName("DEMO#fc0801")).toEqual({ name: "DEMO", fileType: 0xfc, auxType: 0x0801 });
		expect(parseCiderName("PROG#060800.bin")).toEqual({ name: "PROG", fileType: 6, auxType: 0x800 });
		expect(parseCiderName("plain.bas")).toBeNull();
	});
});

describe("resolveDiskPath", () => {
	const dirs = [{ id: "/VOL" }, { id: "/VOL/EXAMPLES" }];
	it("none: the root, the host's name", () => {
		expect(resolveDiskPath(dirs, "/VOL", undefined, "DEMO")).toEqual({ dirId: "/VOL", name: "DEMO" });
	});
	it("absolute, relative, a directory keeping the host's name, case ignored", () => {
		expect(resolveDiskPath(dirs, "/VOL", "/VOL/EXAMPLES/X", "DEMO")).toEqual({ dirId: "/VOL/EXAMPLES", name: "X" });
		expect(resolveDiskPath(dirs, "/VOL", "/examples/x", "DEMO")).toEqual({ dirId: "/VOL/EXAMPLES", name: "x" });
		expect(resolveDiskPath(dirs, "/VOL", "EXAMPLES/", "DEMO")).toEqual({ dirId: "/VOL/EXAMPLES", name: "DEMO" });
		expect(resolveDiskPath(dirs, "/VOL", "/VOL/NEW", "DEMO")).toEqual({ dirId: "/VOL", name: "NEW" });
	});
	it("no such directory: says which there are", () => {
		expect(() => resolveDiskPath(dirs, "/VOL", "NOPE/X", "DEMO")).toThrow(/No directory.*\/VOL\/EXAMPLES/);
	});
});

describe("writeDiskFile (ProDOS)", () => {
	it("writes a BAS file at the root, its type and aux from the CiderPress name", () => {
		const data = volume();
		const r = writeDiskFile(open(data), { data: program, hostName: "demo#fc0801" });
		expect(r).toMatchObject({ to: "/VOL/DEMO", fileType: 0xfc, auxType: 0x0801, replaced: false });
		const image = new DiskImage(data, "prodos");
		const entry = readDirectory(image).entries.find((e) => e.name === "DEMO");
		expect(entry?.fileType).toBe(0xfc);
		expect(entry?.auxType).toBe(0x0801);
		expect([...readFile(image, entry!).data]).toEqual([...program]);
	});

	it("`to`, `type` and `aux` win over the host name", () => {
		const data = volume();
		const r = writeDiskFile(open(data), {
			data: program,
			hostName: "x#060800",
			to: "/VOL/PROG",
			fileType: 0xfc,
			auxType: 0x0801,
		});
		expect(r).toMatchObject({ to: "/VOL/PROG", fileType: 0xfc, auxType: 0x0801 });
	});

	it("a name taken is an error, `replace` replaces", () => {
		const data = volume();
		writeDiskFile(open(data), { data: program, hostName: "demo#fc0801" });
		expect(() => writeDiskFile(open(data), { data: program, hostName: "demo#fc0801" })).toThrow(/already/);
		const next = Uint8Array.from([1, 8, 20, 0, 0x80, 0, 0, 0]);
		const r = writeDiskFile(open(data), { data: next, hostName: "demo#fc0801", replace: true });
		expect(r.replaced).toBe(true);
		const image = new DiskImage(data, "prodos");
		const entries = readDirectory(image).entries.filter((e) => e.name === "DEMO");
		expect(entries).toHaveLength(1);
		expect([...readFile(image, entries[0]!).data]).toEqual([...next]);
	});

	it("into a subdirectory", () => {
		const data = volume();
		addSubdirectory(new DiskImage(data, "prodos"));
		const r = writeDiskFile(open(data), { data: program, hostName: "demo#fc0801", to: "SUB/" });
		expect(r.to).toBe("/VOL/SUB/DEMO");
		expect(findPath(new DiskImage(data, "prodos"), "/VOL/SUB/DEMO")).toBeTruthy();
	});

	it("a disk no format reads, or none writes, says why", () => {
		expect(() => writeDiskFile(() => null, { data: program, hostName: "a" })).toThrow(/Not a disk/);
		expect(() =>
			writeDiskFile(() => ({ readOnlyReason: "DOS 3.3 isn't written" }) as never, {
				data: program,
				hostName: "a",
			}),
		).toThrow(/DOS 3.3 isn't written/);
	});
});
