import { describe, expect, it } from "vitest";
import { acceptedExtensions, extensionOf, routeFile, typedFileText } from "../file-handlers.lib";
import type { CardFileHandler, FileHandlerConfig } from "@/types/machine.interface";

const basic: FileHandlerConfig = {
	extensions: ["bas"],
	label: "Applesoft BASIC program",
	action: { kind: "type", before: "NEW\n", after: "RUN\n" },
};
const disks = [".po", ".2mg"];

describe("file handlers", () => {
	it("extensionOf: lower case, without the dot", () => {
		expect(extensionOf("HELLO.BAS")).toBe("bas");
		expect(extensionOf("dir.v2/prog")).toBe("");
		expect(extensionOf("noext")).toBe("");
	});

	it("routes the machine's files first, then .asm, then the drive's images", () => {
		expect(routeFile("Hello.BAS", [basic], disks)).toEqual({ kind: "machine", handler: basic });
		expect(routeFile("demo.asm", [basic], disks)).toEqual({ kind: "asm" });
		expect(routeFile("conan.PO", [basic], disks)).toEqual({ kind: "disk" });
		expect(routeFile("notes.txt", [basic], disks)).toBeUndefined();
		// No handler, no drive
		expect(routeFile("hello.bas")).toBeUndefined();
		expect(routeFile("conan.po")).toBeUndefined();
	});

	it("routes a card's files to its slot, after the machine's own", () => {
		const mod: CardFileHandler = { extensions: ["MOD"], label: "MOD", action: "load" };
		const cards = [{ slot: 4, handler: mod }];
		expect(routeFile("song.mod", [basic], disks, cards)).toEqual({ kind: "card", slot: 4, handler: mod });
		expect(routeFile("song.mod", [{ ...basic, extensions: ["mod"] }], disks, cards)).toMatchObject({
			kind: "machine",
		});
		expect(routeFile("song.mod", [basic], disks)).toBeUndefined();
		expect(acceptedExtensions([basic], disks, cards)).toEqual([".bas", ".mod", ".asm", ".po", ".2mg"]);
	});

	it("a machine's handler may take an app's extension", () => {
		const own: FileHandlerConfig = { ...basic, extensions: ["ASM"] };
		expect(routeFile("demo.asm", [own], disks)).toEqual({ kind: "machine", handler: own });
	});

	it("acceptedExtensions: the machine's, .asm, the drive's, once each", () => {
		expect(acceptedExtensions([basic, { ...basic, extensions: ["BAS", "po"] }], disks)).toEqual([
			".bas",
			".po",
			".asm",
			".2mg",
		]);
		expect(acceptedExtensions()).toEqual([".asm"]);
	});

	it("typedFileText: before, the lines ending in one new line, after", () => {
		expect(typedFileText(basic.action, '﻿10 PRINT "HI"\r\n20 END\r\n\r\n')).toBe(
			'NEW\n10 PRINT "HI"\n20 END\nRUN\n',
		);
		expect(typedFileText({ kind: "type" }, "10 GOTO 10\r20 END")).toBe("10 GOTO 10\n20 END\n");
		expect(typedFileText(basic.action, "")).toBe("NEW\nRUN\n");
	});
});
