import { describe, expect, it } from "vitest";
import { isAsmFileName, isAsmListing } from "../asm-listing.utils";

describe("asm listings", () => {
	it("names: .asm, whatever its case", () => {
		expect(isAsmFileName("videocard-expand.asm")).toBe(true);
		expect(isAsmFileName("HELLO.ASM")).toBe(true);
		expect(isAsmFileName("hello.s")).toBe(false);
		expect(isAsmFileName("asm.dsk")).toBe(false);
	});

	it("starts with ASM and an address", () => {
		expect(isAsmListing("asm $6000\n LDA #1\n.\n6000G")).toBe(true);
		expect(isAsmListing("ASM 300\r\n RTS\r\n.")).toBe(true);
		expect(isAsmListing("   asm   $300\n RTS\n.")).toBe(true);
	});

	it("skips blank lines and comments before it", () => {
		expect(isAsmListing("\n; an example\n  ; more\n\nasm $300\n RTS\n.")).toBe(true);
	});

	it("refuses another first command, ASM without an address, or nothing", () => {
		expect(isAsmListing("d $300\nasm $300\n RTS\n.")).toBe(false);
		expect(isAsmListing("asm\n RTS\n.")).toBe(false);
		expect(isAsmListing("asmx $300")).toBe(false);
		expect(isAsmListing(" LDA #1\n RTS")).toBe(false);
		expect(isAsmListing("; only a comment\n\n")).toBe(false);
		expect(isAsmListing("")).toBe(false);
	});
});
