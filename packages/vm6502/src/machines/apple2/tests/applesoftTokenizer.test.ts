import { describe, expect, it } from "vitest";
import demoIntro from "../../../../examples/demo-intro.bas?raw";
import { lineText, listApplesoft } from "@/lib/disk/applesoft.utils";
import { tokenizeApplesoft } from "../tools/applesoft-tokenizer";

const bytesOf = (source: string) => [...tokenizeApplesoft(source).bytes];

describe("Applesoft tokenizer", () => {
	it("makes the lines with their links, ending on $00 $00", () => {
		// 10 PRINT: link $0808 (4 header + 1 token + $00), number 10
		expect(bytesOf("10 PRINT")).toEqual([0x07, 0x08, 10, 0, 0xba, 0, 0, 0]);
	});

	it("drops the spaces outside strings, upper-cases, keeps strings", () => {
		expect(bytesOf('10 print "Hi There"')).toEqual(bytesOf('10PRINT"Hi There"'));
		const s = bytesOf('10 print "Hi There"');
		expect(s.slice(4, 5)).toEqual([0xba]);
		expect(String.fromCharCode(...s.slice(5, 15))).toBe('"Hi There"');
	});

	it("keeps a REM's and a DATA's text as typed", () => {
		const rem = bytesOf("10 REM  a b");
		expect(rem.slice(4, 5)).toEqual([0xb2]);
		expect(String.fromCharCode(...rem.slice(5, 10))).toBe("  a b");
		const data = bytesOf("10 DATA 1, x :PRINT");
		expect(String.fromCharCode(...data.slice(5, 11))).toBe(" 1, x ");
		expect(data[11]).toBe(0x3a);
		expect(data[12]).toBe(0xba);
	});

	it("takes ? for PRINT, GO TO as GOTO, and the AT / ATN / TO quirks", () => {
		expect(bytesOf("10 ?")).toEqual(bytesOf("10 PRINT"));
		expect(bytesOf("10 GO TO 20")).toEqual(bytesOf("10 GOTO 20"));
		expect(bytesOf("10 X=ATN(1)")[6]).toBe(0xe1);
		// "ATO": the letter A then TO (FOR A=1 TO 2 typed FOR A=1ATO2)
		expect(bytesOf("10 ATO").slice(4, 6)).toEqual([0x41, 0xc1]);
	});

	it("orders the lines, a repeated number replaces, a bare number deletes", () => {
		const t = tokenizeApplesoft("20 END\n10 PRINT\n20 STOP\n10\n");
		expect(t.lines).toBe(1);
		expect([...t.bytes].slice(2, 4)).toEqual([20, 0]);
	});

	it("round-trips through the lister, on a real example", () => {
		const listed = listApplesoft(tokenizeApplesoft(demoIntro).bytes);
		expect(listed.error).toBeUndefined();
		// tokenizing the listing again gives the same bytes
		const again = listed.lines.map(lineText).join("\n");
		expect([...tokenizeApplesoft(again).bytes]).toEqual([...tokenizeApplesoft(demoIntro).bytes]);
	});
});
