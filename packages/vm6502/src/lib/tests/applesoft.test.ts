import { describe, expect, it } from "vitest";
import { lineText, listApplesoft } from "@/lib/disk/applesoft.utils";

/** A program's bytes from lines of [number, bytes]: links from $0801, as Applesoft writes them */
function program(lines: [number, (number | string)[]][]): Uint8Array {
	const out: number[] = [];
	for (const [number, content] of lines) {
		const bytes = content.flatMap((c) => (typeof c === "string" ? [...c].map((ch) => ch.charCodeAt(0)) : [c]));
		const next = 0x0801 + out.length + 4 + bytes.length + 1;
		out.push(next & 0xff, next >> 8, number & 0xff, number >> 8, ...bytes, 0);
	}
	out.push(0, 0);
	return Uint8Array.from(out);
}

const PRINT = 0xba;
const GOTO = 0xab;
const FOR = 0x81;
const TO = 0xc1;
const EQ = 0xd0;
const REM = 0xb2;
const IF = 0xad;
const THEN = 0xc4;
const ON = 0xb4;
const PEEK = 0xe2;
const HOME = 0x97;
const DATA = 0x83;

describe("listApplesoft", () => {
	it("lists the lines, keywords spaced as words", () => {
		const { lines, error } = listApplesoft(
			program([
				[10, [HOME, ":", PRINT, '"HELLO"']],
				[20, [FOR, "I", EQ, "1", TO, "10"]],
				[30, ["X", EQ, PEEK, "(49152)"]],
				[40, [REM, " A COMMENT: ", PRINT]],
				[50, [DATA, "1,2,", '"A:B"', ":", PRINT]],
			]),
		);
		expect(error).toBeUndefined();
		expect(lines.map(lineText)).toEqual([
			'10 HOME : PRINT "HELLO"',
			"20 FOR I=1 TO 10",
			"30 X=PEEK(49152)",
			// A REM's bytes as they are: a byte with the high bit isn't a keyword there ($BA: ':')
			"40 REM A COMMENT: :",
			'50 DATA 1,2,"A:B" : PRINT',
		]);
	});

	it("makes the lines a GOTO / THEN / ON... GOTO goes to references", () => {
		const { lines } = listApplesoft(
			program([
				[10, [IF, "A", THEN, "100"]],
				[20, [ON, "X", GOTO, "100,200, 300"]],
			]),
		);
		const refs = lines.map((l) => l.parts.filter((p) => p.kind === "ref").map((p) => p.line));
		expect(refs).toEqual([[100], [100, 200, 300]]);
		expect(lines.map(lineText)).toEqual(["10 IF A THEN 100", "20 ON X GOTO 100,200, 300"]);
	});

	it("shows a control character in a string as its picture", () => {
		const { lines } = listApplesoft(program([[10, [PRINT, '"', 4, 'CATALOG"']]]));
		expect(lineText(lines[0]!)).toBe('10 PRINT "␄CATALOG"');
	});

	it("says where the bytes stop making lines", () => {
		const bytes = program([[10, [PRINT]]]).subarray(0, 5);
		expect(listApplesoft(bytes).error).toMatch(/no end/);
		expect(listApplesoft(new Uint8Array(1)).error).toMatch(/too short/);
	});
});
