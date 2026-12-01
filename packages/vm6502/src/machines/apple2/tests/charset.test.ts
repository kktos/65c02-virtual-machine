import { describe, expect, it } from "vitest";
import { ALT_GLYPH_BASE, appleCharCodeToUnicode, GLYPH_MAPS, glyphChar } from "../video/charset";

const codePoint = (code: number, alt = false) => appleCharCodeToUnicode(code, alt).charCodeAt(0);

describe("charset", () => {
	it("font code points: alt $60-$7F inverse lowercase, primary $60-$7F inverse symbols", () => {
		expect(codePoint(0x61, true)).toBe(0xe161);
		expect(codePoint(0x61)).toBe(0xe121);
		expect(codePoint(0x41, true)).toBe(0xe081); // mouse text
		expect(codePoint(0x41)).toBe(0xe141);
	});

	it("flashing, phase off: $40-$5F show @A-Z, $60-$7F the symbols", () => {
		expect(GLYPH_MAPS.primaryNormal[0x41]).toBe(0xc1);
		expect(GLYPH_MAPS.primaryNormal[0x61]).toBe(0xa1);
		expect(GLYPH_MAPS.primaryInverse[0x61]).toBe(0x61);
	});

	it("alt charset: $40-$7F have glyphs of their own", () => {
		expect(GLYPH_MAPS.alt[0x41]).toBe(ALT_GLYPH_BASE + 0x01);
		expect(GLYPH_MAPS.alt[0x61]).toBe(ALT_GLYPH_BASE + 0x21);
		expect(glyphChar(ALT_GLYPH_BASE + 0x21).charCodeAt(0)).toBe(0xe161);
		expect(GLYPH_MAPS.alt[0x21]).toBe(0x21);
	});
});
