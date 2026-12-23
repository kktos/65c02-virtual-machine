import { describe, expect, it } from "vitest";
import { currentViewer, fileViewers, shownViewers } from "@/lib/disk/diskViewers.utils";
import { cbmTypeCode } from "@/lib/disk/formats/cbm/d64";
import { diskConfig } from "@/machines/apple2/conf/disk.conf";
import { pet3032 } from "@/machines/pet/pet.machine";

const machine = [{ id: "hex" }, { id: "applesoft", fileOnly: true }, { id: "hgr" }, { id: "disasm" }];
const ids = (list: { id: string }[]) => list.map((v) => v.id);

describe("shownViewers", () => {
	it("shows the machine's the file fits, the hex dump always, the one it fits best preferred", () => {
		const { list, preferred } = shownViewers(machine, ["applesoft"], false);
		expect(ids(list)).toEqual(["hex", "applesoft"]);
		expect(preferred.id).toBe("applesoft");
	});

	it("a type that says nothing: all of them, the hex dump preferred", () => {
		const { list, preferred } = shownViewers(machine, null, false);
		expect(ids(list)).toEqual(["hex", "applesoft", "hgr", "disasm"]);
		expect(preferred.id).toBe("hex");
	});

	it("keeps the machine's order, prefers the file's first the machine has", () => {
		const { list, preferred } = shownViewers([{ id: "hex" }, { id: "disasm" }], ["hgr", "disasm"], false);
		expect(ids(list)).toEqual(["hex", "disasm"]);
		expect(preferred.id).toBe("disasm");
	});

	it("raw sectors / blocks: no viewer of a file's bytes only", () => {
		expect(ids(shownViewers(machine, null, true).list)).toEqual(["hex", "hgr", "disasm"]);
		expect(shownViewers(machine, ["applesoft"], true).preferred.id).toBe("hex");
	});
});

describe("currentViewer", () => {
	const { list, preferred } = shownViewers(machine, ["applesoft"], false);

	it("the one picked while the files prefer the same one as when it was picked", () => {
		expect(currentViewer(list, preferred, { id: "hex", over: "applesoft" }).id).toBe("hex");
	});

	it("the preferred one for a file that prefers another one", () => {
		expect(currentViewer(list, preferred, { id: "hex", over: "hex" }).id).toBe("applesoft");
		expect(currentViewer(list, preferred, { id: "hgr", over: "applesoft" }).id).toBe("applesoft");
	});
});

describe("fileViewers: the //e's rules", () => {
	const rules = diskConfig.fileViewers ?? [];
	const appleFileViewers = (code: number, address: number, length: number) =>
		fileViewers(rules, { code, address, length });

	it("a BASIC program: its listing only", () => {
		expect(appleFileViewers(0xfc, 0x0801, 300)).toEqual(["applesoft"]);
	});

	it("a binary: a picture first when it's an 8K page at $2000 / $4000", () => {
		expect(appleFileViewers(0x06, 0x2000, 0x1ff8)).toEqual(["hgr", "disasm"]);
		expect(appleFileViewers(0x06, 0x4000, 0x2000)).toEqual(["hgr", "disasm"]);
		expect(appleFileViewers(0x06, 0x0300, 0x100)).toEqual(["disasm", "hgr"]);
	});

	it("text: as text; Integer BASIC: the hex dump only; an unknown type, or none: all", () => {
		expect(appleFileViewers(0x04, 0, 10)).toEqual(["text"]);
		expect(appleFileViewers(0xfa, 0, 10)).toEqual([]);
		expect(appleFileViewers(0x00, 0, 10)).toBeNull();
		expect(fileViewers(rules, undefined)).toBeNull();
	});
});

describe("fileViewers: the PET's rules", () => {
	const rules = pet3032.disk?.fileViewers ?? [];

	it("a PRG: its code; a SEQ: text; any other type: the hex dump only", () => {
		expect(fileViewers(rules, { code: cbmTypeCode("PRG"), address: 0x0401, length: 100 })).toEqual(["disasm"]);
		expect(fileViewers(rules, { code: cbmTypeCode("SEQ"), address: 0, length: 100 })).toEqual(["text"]);
		expect(fileViewers(rules, { code: cbmTypeCode("USR"), address: 0, length: 100 })).toEqual([]);
	});
});

describe("the viewers a ProDOS file fits", () => {
	it("a BAS file: its listing, the program as loaded at its aux type", async () => {
		const { formatVolume } = await import("@/lib/disk/formats/apple2/prodos.write");
		const { apple2Format } = await import("@/lib/disk/formats/apple2/apple2.format");
		const disk = formatVolume(280, "WORK");
		const files = [
			{ name: "HELLO", data: Uint8Array.of(0, 0), fileType: 0xfc, auxType: 0x0801, locked: false },
			{ name: "PIC", data: new Uint8Array(0x2000), fileType: 0x06, auxType: 0x2000, locked: false },
		];
		apple2Format.open(disk, "work.po", null)?.target?.addFiles("/WORK", files);
		const opened = apple2Format.open(disk, "work.po", null);
		const hello = opened?.readFile("/WORK/HELLO");
		expect(hello?.type).toEqual({ code: 0xfc, address: 0x0801, length: 2 });
		expect(fileViewers(diskConfig.fileViewers ?? [], hello?.type)).toEqual(["applesoft"]);
		expect(hello?.loaded?.address).toBe(0x0801);
		expect(fileViewers(diskConfig.fileViewers ?? [], opened?.readFile("/WORK/PIC")?.type)).toEqual([
			"hgr",
			"disasm",
		]);
	});
});
