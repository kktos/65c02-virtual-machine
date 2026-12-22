import { describe, expect, it } from "vitest";
import { compileApplesoft, DATA_RECORD, FAST, fastToken, HEADER_SIZE } from "../tools/applesoft-compiler";
import { packApplesoftFloat } from "../tools/applesoft-float";
import { tokenizeApplesoft } from "../tools/applesoft-tokenizer";

const compile = (source: string, base = 0x1000) => {
	const std = tokenizeApplesoft(source);
	const fast = compileApplesoft(std.bytes, std.address, base);
	const b = fast.bytes;
	const w = (at: number) => (b[at] as number) | ((b[at + 1] as number) << 8);
	/** The lines: [number, statements' bytes] */
	const lines: { at: number; next: number; number: number; body: number[] }[] = [];
	for (let at = w(2) - base; at >= 0 && at < b.length;) {
		const next = w(at);
		const end = next ? next - base : b.length;
		lines.push({ at: at + base, next, number: w(at + 2), body: [...b.subarray(at + 4, end - 1)] });
		at = end;
		if (!next) break;
	}
	return { fast, b, w, lines };
};

describe("Applesoft float constants", () => {
	it("packs as the ROM's FIN does", () => {
		expect([...packApplesoftFloat("1")]).toEqual([0x81, 0, 0, 0, 0]);
		expect([...packApplesoftFloat("0.5")]).toEqual([0x80, 0, 0, 0, 0]);
		expect([...packApplesoftFloat(".1")]).toEqual([0x7d, 0x4c, 0xcc, 0xcc, 0xcd]); // the ROM's 0.1
		expect([...packApplesoftFloat("100000")]).toEqual([0x91, 0x43, 0x50, 0, 0]);
		expect([...packApplesoftFloat("1E2")]).toEqual([...packApplesoftFloat("100")]);
	});
});

describe("Applesoft2 compiler", () => {
	it("defaults to $0801 even when the standard program was tokenized elsewhere", () => {
		const std = tokenizeApplesoft("10 GOTO 20\n20 DATA 1", 0x2000);
		const fast = compileApplesoft(std.bytes, std.address);
		expect(fast.address).toBe(0x0801);
		expect(new DataView(fast.bytes.buffer, fast.bytes.byteOffset).getUint16(15, true)).toBe(
			0x0801 + fast.bytes.length,
		);
	});

	it("makes the header: magic, addresses, counts", () => {
		const { fast, b, w } = compile('10 A=1:B%=2:C$="x":DIM D(3):DEF FN F(X)=X');
		expect([b[0], b[1]]).toEqual([0xa2, 0x08]);
		expect(w(6)).toBe(0x1000 + HEADER_SIZE);
		expect(fast.slots).toEqual([2, 1, 1, 1, 0, 0, 1]); // A and X; B%; C$; D(; -; -; F
		expect([...b.subarray(8, 15)]).toEqual(fast.slots);
		expect(w(15)).toBe(0x1000 + fast.bytes.length); // the end of the fast form
	});

	it("puts constants in binary", () => {
		const { lines } = compile("10 PRINT 7:PRINT 300:PRINT 70000:PRINT .5");
		expect(lines[0]?.body).toEqual([
			fastToken("PRINT"),
			FAST.INT8,
			7,
			0x3a,
			fastToken("PRINT"),
			FAST.INT16,
			44,
			1,
			0x3a,
			fastToken("PRINT"),
			FAST.REAL,
			...packApplesoftFloat("70000"),
			0x3a,
			fastToken("PRINT"),
			FAST.REAL,
			...packApplesoftFloat(".5"),
		]);
	});

	it("reads a signed exponent (the tokenizer made + and - tokens)", () => {
		const { lines } = compile("10 PRINT 1E-2");
		expect(lines[0]?.body).toEqual([fastToken("PRINT"), FAST.REAL, ...packApplesoftFloat("1E-2")]);
	});

	it("keeps the radix of byte and word hex literals, including digits that spell a ROM keyword", () => {
		const { lines } = compile("10 PRINT $0000;$ff;$100;$dEf;$ffff;255");
		expect(lines[0]?.body).toEqual([
			fastToken("PRINT"),
			FAST.HEX8,
			0,
			0x3b,
			FAST.HEX8,
			0xff,
			0x3b,
			FAST.HEX16,
			0,
			1,
			0x3b,
			FAST.HEX16,
			0xef,
			0x0d,
			0x3b,
			FAST.HEX16,
			0xff,
			0xff,
			0x3b,
			FAST.INT8,
			255,
		]);
	});

	it.each(["$", "$G", "$1G", "$1.5", "$10000"])("rejects malformed or out-of-range hex %s", (source) => {
		expect(() => compile(`10 PRINT ${source}`)).toThrow(
			/line 10: hexadecimal literal exceeds|line 10: invalid hexadecimal literal/,
		);
	});

	it.each(["GOTO $20", "IF 1 THEN $20", "ON 1 GOSUB 20,$30"])("keeps line targets decimal in %s", (source) => {
		expect(() => compile(`10 ${source}`)).toThrow("line 10: line targets must be decimal");
	});

	it("gives a slot per name, the most used first, two letters significant", () => {
		const { lines, fast } = compile("10 AB=1:C=2:C=3:ABC=4:C%=5");
		expect(fast.slots.slice(0, 2)).toEqual([2, 1]);
		// C used 2 times, AB (= ABC) 2 times too: AB came first
		const v = (i: number) => lines[0]?.body.slice(i, i + 2);
		expect(v(0)).toEqual([FAST.VAR[0], 0]); // AB
		expect(lines[0]?.body.filter((x) => x === FAST.VAR[1])).toHaveLength(1);
	});

	it("tells the arrays from the simple variables, and strings from literals", () => {
		const { lines } = compile('10 A(1)=A:B$(2)="hi"');
		const body = lines[0]?.body as number[];
		expect(body[0]).toBe(FAST.ARRAY[0]);
		expect(body).toContain(FAST.VAR[0]);
		const s = body.indexOf(FAST.STRING);
		expect(body.slice(s, s + 4)).toEqual([FAST.STRING, 2, 0x68, 0x69]);
	});

	it("resolves GOTO, GOSUB, THEN and ON..GOTO to address + number", () => {
		const { lines } = compile("10 GOTO 30\n20 ON A GOTO 10,30,99\n30 IF B THEN 10");
		const [l10, l20, l30] = lines;
		const t = (at: number, n: number) => [at & 0xff, at >> 8, n, 0];
		expect(l10?.body).toEqual([fastToken("GOTO"), ...t(l30?.at as number, 30)]);
		expect(l20?.body).toEqual([
			fastToken("ON"),
			FAST.VAR[0],
			0,
			fastToken("GOTO"),
			...t(l10?.at as number, 10),
			0x2c,
			...t(l30?.at as number, 30),
			0x2c,
			...t(0, 99),
		]);
		expect(l30?.body.slice(-5)).toEqual([fastToken("GOTO"), ...t(l10?.at as number, 10)]); // THEN n: THEN, GOTO, target
	});

	it("keeps THEN's statement as a statement", () => {
		const { lines } = compile("10 IF B THEN PRINT 1");
		expect(lines[0]?.body.slice(-3)).toEqual([fastToken("PRINT"), FAST.INT8, 1]);
	});

	it("links the lines by absolute address, the last to 0", () => {
		const { lines } = compile("10 END\n20 END\n30 END");
		expect(lines[0]?.next).toBe(lines[1]?.at);
		expect(lines[1]?.next).toBe(lines[2]?.at);
		expect(lines[2]?.next).toBe(0);
	});

	it("keeps a REM and its text as typed, wherever it is; at a line's start, after a $00", () => {
		const text = (s: string) => [...s].map((c) => c.charCodeAt(0));
		const { lines } = compile('10 REM hello\n20 A=1:REM x: "y\n30 IF B THEN REM y\n40 REM');
		expect(lines[0]?.body).toEqual([0, fastToken("REM"), ...text(" hello")]);
		expect(lines[1]?.body).toEqual([
			...[FAST.VAR[0], 0, fastToken("="), FAST.INT8, 1],
			...text(":"),
			fastToken("REM"),
			...text(' x: "y'),
		]);
		expect(lines[2]?.body.slice(-3)).toEqual([fastToken("REM"), ...text(" y")]);
		expect(lines[3]?.body).toEqual([0, fastToken("REM")]);
	});

	it("compiles REM continuations with carriage returns, including comments longer than 239 bytes", () => {
		const comment = "text".repeat(80);
		const { lines } = compile(`10 REM\r\n\t${comment}\r\n  more\rtext\r\n  20 PRINT 1\r\n`);
		expect(lines).toHaveLength(2);
		expect(lines[0]?.body).toEqual([0, fastToken("REM"), ...Buffer.from(`\r\t${comment}\r  more\rtext`)]);
		expect(() => compile('10 PRINT "REM"\n  stray')).toThrow("line 2: no line number");
		expect(() => compile("10 DATA REM\rstray")).toThrow("carriage return outside REM");
	});

	it("stores DATA values once, inline in their binary or string form", () => {
		const { lines, b, w } = compile('10 DATA 0012, "A:B" :PRINT\n20 DATA x,1E999');
		const dataAt = w(4) - 0x1000;
		const first = w(dataAt) - 0x1000;
		const second = w(dataAt + 4) - 0x1000;
		const end = (record: number) => w(record - 2) - 0x1000;
		expect(w(dataAt + 2)).toBe(10);
		expect(w(dataAt + 6)).toBe(20);
		expect(w(dataAt + 8)).toBe(0);
		expect(b[first - 3]).toBe(fastToken("DATA"));
		expect(b[second - 3]).toBe(fastToken("DATA"));
		expect([...b.subarray(first, end(first))]).toEqual([
			DATA_RECORD.BYTE,
			12,
			DATA_RECORD.STRING,
			3,
			0x41,
			0x3a,
			0x42,
			DATA_RECORD.END,
		]);
		expect([...b.subarray(second, end(second))]).toEqual([
			DATA_RECORD.TEXT,
			1,
			0x78,
			DATA_RECORD.OVERFLOW,
			5,
			0x31,
			0x45,
			0x39,
			0x39,
			0x39,
			DATA_RECORD.END,
		]);
		expect(lines[0]?.body.at(-1)).toBe(fastToken("PRINT"));
	});

	it("gives FN names their own slots and DEF FN's parameter a REAL slot", () => {
		const { lines, fast } = compile("10 DEF FN A(X)=X*2\n20 Y=FN A(3)");
		expect(fast.slots[6]).toBe(1);
		const def = lines[0]?.body as number[];
		expect(def.slice(0, 3)).toEqual([fastToken("DEF"), fastToken("FN"), FAST.FN]);
		expect(lines[1]?.body.filter((x) => x === FAST.FN)).toHaveLength(1);
	});

	it("DEFINT makes the names of its letters integer, from there on, and stays in the program", () => {
		const { lines, fast } = compile('10 A=1: DEFINT A-C,X: B=2: D=3: X$="": E%=4\n20 DEFINT D: A=5: D=6');
		expect(fast.slots.slice(0, 3)).toEqual([2, 4, 1]); // real: the first A and D (before their DEFINT); integer: A, B, E%, D; string: X$
		const body = lines[0]?.body as number[];
		const at = body.indexOf(FAST.DEFINT);
		expect(at).toBeGreaterThan(0);
		expect(body.slice(at, at + 7)).toEqual([FAST.DEFINT, 0x41, fastToken("-"), 0x43, 0x2c, 0x58, 0x3a]);
		expect(lines[1]?.body.slice(0, 3)).toEqual([FAST.DEFINT, 0x44, 0x3a]);
	});

	it("DEFINT leaves a DEF FN's parameter real, and a bad range is an error", () => {
		const { fast } = compile("10 DEFINT A-Z: DEF FN F(X)=X*2: Y=FN F(2)");
		expect(fast.slots.slice(0, 3)).toEqual([1, 1, 0]); // X real, Y integer
		expect(() => compile("10 DEFINT Z-A")).toThrow(/backwards/);
		expect(() => compile("10 DEFINT 5")).toThrow(/letters/);
	});

	it("translates & and preserves the ROM tokens in its arguments", () => {
		const { lines } = compile('10 &A,1-2;"X":PRINT 1');
		expect(lines[0]?.body.slice(0, 7)).toEqual([fastToken("&"), 0x41, 0x2c, 0x31, 0xc9, 0x32, 0x3b]);
		expect(lines[0]?.body.at(-3)).toBe(fastToken("PRINT"));
	});

	it("is empty for no program", () => {
		const { fast, b } = compile("");
		expect(fast.lines).toBe(0);
		expect(b[2]).toBe(0);
	});
});
