import { describe, expect, it } from "vitest";
import { textLines } from "@/lib/disk/text.utils";

const HIGH_BIT = 0x80;
const apple = (s: string, high = true) => Uint8Array.from(s, (c) => c.charCodeAt(0) | (high ? HIGH_BIT : 0));
const texts = (bytes: Uint8Array, charset: "apple" | "petscii" = "apple") =>
	textLines(bytes, charset).lines.map((l) => l.parts.map((p) => p.text).join(""));

describe("textLines", () => {
	it("Apple text, high bit or not: lines on CR, LF or CR LF", () => {
		expect(texts(apple("HELLO\rWORLD\r"))).toEqual(["HELLO", "WORLD"]);
		expect(texts(apple("a\r\nb\nc", false))).toEqual(["a", "b", "c"]);
		expect(texts(apple("\r\r"))).toEqual(["", ""]);
	});

	it("nulls left out, tabs to the next stop, other controls a dot of their own", () => {
		expect(texts(Uint8Array.of(0xc1, 0, 0, 0xc2))).toEqual(["AB"]);
		expect(texts(apple("A\tB", false))).toEqual(["A       B"]);
		const { lines } = textLines(Uint8Array.of(0xc1, 0x87, 0xc2), "apple");
		expect(lines[0]?.parts).toEqual([
			{ kind: "text", text: "A" },
			{ kind: "ctrl", text: "·" },
			{ kind: "text", text: "B" },
		]);
	});

	it("PETSCII: its lower case, its shifted CR a line end too", () => {
		expect(texts(Uint8Array.of(0x48, 0xc9, 0x0d, 0x41, 0x8d, 0x42), "petscii")).toEqual(["Hi", "A", "B"]);
	});

	it("at most `max` lines, `more` when others follow", () => {
		const { lines, more } = textLines(apple("1\r2\r3\r"), "apple", 2);
		expect(lines.length).toBe(2);
		expect(more).toBe(true);
		expect(textLines(apple("1\r2\r"), "apple", 2).more).toBe(false);
	});
});
