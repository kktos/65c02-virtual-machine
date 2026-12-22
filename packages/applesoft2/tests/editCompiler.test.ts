// EDIT's on-machine compiler (src/shell/commands/edit/aux/compiler) against the host's: its routines run in aux RAM on
// a headless //e, as EDIT.AUX runs them, and give the bytes tools/applesoft-tokenizer.ts and applesoft-compiler.ts
// give. Needs `tsasm` on the PATH (skipped without it).
import { beforeAll, describe, expect, it } from "vitest";
import { REG_PC_OFFSET, REG_STATUS_OFFSET } from "@/virtualmachine/cpu/shared-memory";
import { compileApplesoft, FAST_KEYWORDS, TOKEN_BASE } from "../tools/applesoft-compiler";
import { TOKENS } from "../tools/applesoft.utils";
import { tokenizeApplesoft } from "../tools/applesoft-tokenizer";
import { boot, buildRuntime, editAux, editSymbols, hasTsasm, type Machine, pc, runUntil } from "./applesoft2.helpers";

const AUX_IMAGE = 0x0800;
const DRIVER = 0x0300; // in aux RAM: JSR to the catch, then spin
const SPIN = DRIVER + 3;
const CATCH = DRIVER + 6; // TSX, STX ERRSP, JMP to the routine: FAIL comes back to SPIN
const JSR = 0x20;
const JMP = 0x4c;
const TSX = 0xba;
const STX = 0x8e;
const CARRY = 0x01;
const CR = "\r";
// compiler.asm's CompileError
const COMPILE_ERROR = {
	Syntax: 1,
	TooLong: 2,
	BadLineNumber: 3,
	BadTarget: 4,
	BadHex: 5,
	BadDefint: 6,
	TooManyNames: 7,
	TooManyLines: 8,
	OutOfMemory: 9,
	Overflow: 10,
} as const;
const BASE = 0x0801; // LOADAT
const LIMIT = 0x8000;
const LINE_NUMBER = 10; // the oracle's: any number

const sym = () => editSymbols.COMPILER!;
const lo = (n: number) => n & 0xff;
const hi = (n: number) => n >> 8;

/** The machine with EDIT.AUX in aux RAM and the routines' driver; the CPU reads and writes aux, as in the editor. */
const auxMachine = (): Machine => {
	const m = boot();
	m.bus.ramWrAux = true;
	m.bus.ramRdAux = true;
	editAux.forEach((byte, i) => m.bus.write(AUX_IMAGE + i, byte));
	return m;
};

/** Runs `routine` in aux, through a catch that sets ERRSP; returns whether it failed (FAIL: ERRCODE, C set). */
const call = (m: Machine, routine: number): boolean => {
	const { ERRSP, ERRCODE } = sym();
	m.bus.write(ERRCODE!, 0);
	const driver = [JSR, lo(CATCH), hi(CATCH), JMP, lo(SPIN), hi(SPIN), TSX, STX, lo(ERRSP!), hi(ERRSP!)];
	[...driver, JMP, lo(routine), hi(routine)].forEach((byte, i) => m.bus.write(DRIVER + i, byte));
	m.regs.setUint16(REG_PC_OFFSET, DRIVER, true);
	runUntil(m, () => pc(m) === SPIN);
	const failed = m.bus.read(ERRCODE!) !== 0;
	if (failed) expect(m.regs.getUint8(REG_STATUS_OFFSET) & CARRY).toBe(CARRY);
	return failed;
};

const writeWord = (m: Machine, at: number, value: number) => {
	m.bus.write(at, lo(value));
	m.bus.write(at + 1, hi(value));
};
const readWord = (m: Machine, at: number) => m.bus.read(at) | (m.bus.read(at + 1) << 8);

/** The text in the buffer, rows ended by CR, the last CR the sentinel at TEXTEND. */
const putText = (m: Machine, rows: string[]): number => {
	const start = editSymbols.EDITOR!.BUF_START!;
	const text = rows.join(CR) + CR;
	[...text].forEach((c, i) => m.bus.write(start + i, c.charCodeAt(0)));
	writeWord(m, sym().TEXTEND!, start + text.length - 1);
	return start;
};

type Tokenized =
	| { failed: false; bytes: number[]; end: number; contRow: number | undefined }
	| { failed: true; error: number; at: number };

/** TOKENIZE on the first row's text (after its number) and the rows after it. */
const tokenize = (rows: string[]): Tokenized => {
	const m = auxMachine();
	const start = putText(m, rows);
	const { SRC, TOKENIZE, TOKLEN, LINEBUF, ERRCODE, ERRPTR, CONTROW } = sym();
	writeWord(m, SRC!, start);
	writeWord(m, ERRPTR!, 0);
	if (call(m, TOKENIZE!)) return { failed: true, error: m.bus.read(ERRCODE!), at: readWord(m, ERRPTR!) - start };
	const length = m.bus.read(TOKLEN!);
	const bytes = Array.from({ length }, (_, i) => m.bus.read(LINEBUF! + i));
	const contRow = hi(readWord(m, CONTROW!)) ? readWord(m, CONTROW!) - start : undefined;
	return { failed: false, bytes, end: readWord(m, SRC!) - start, contRow };
};

/** The host's tokens for the same rows, the ROM's tokens made fast ones (SHLOAD is SHELL). */
const oracle = (rows: string[]): number[] => {
	const std = tokenizeApplesoft([`${LINE_NUMBER} ${rows[0]}`, ...rows.slice(1)].join("\n"));
	const body = [...std.bytes.subarray(4, std.bytes.indexOf(0, 4))];
	return body.map((b) => {
		if (b < TOKEN_BASE) return b;
		const word = TOKENS[b - TOKEN_BASE] as string;
		return TOKEN_BASE + FAST_KEYWORDS.indexOf(word === "SHLOAD" ? "SHELL" : word);
	});
};

type Compiled = { failed: false; bytes: number[] } | { failed: true; error: number; at: number };

/** COMPILE on the rows, to BASE in main RAM; the bytes from BASE to its end. */
const compile = (rows: string[], limit = LIMIT): Compiled => {
	const m = auxMachine();
	const start = putText(m, rows);
	const { COMPILE, BASE: base, LIMIT: top, ENDAT, ERRCODE, ERRPTR } = sym();
	writeWord(m, base!, BASE);
	writeWord(m, top!, limit);
	if (call(m, COMPILE!)) return { failed: true, error: m.bus.read(ERRCODE!), at: readWord(m, ERRPTR!) - start };
	const end = readWord(m, ENDAT!);
	m.bus.ramRdAux = false;
	return { failed: false, bytes: Array.from({ length: end - BASE }, (_, i) => m.bus.read(BASE + i)) };
};

/** The host's fast form of the same rows. */
const hostCompile = (rows: string[]): number[] => [
	...compileApplesoft(tokenizeApplesoft(rows.join("\n")).bytes, undefined, BASE).bytes,
];

const LETTER_B = 0x42;

const PROGRAMS: Record<string, string[]> = {
	"one line": ["10 PRINT 1"],
	"no line": [],
	"lines out of order": ["30 END", "10 PRINT 1", "20 GOTO 10"],
	"a line replaced, one deleted": ["10 PRINT 1", "20 PRINT 2", "10 PRINT 3", "20", "30 END"],
	"blank rows": ["", "10 PRINT 1", "   ", "20 END", ""],
	targets: [
		"10 GOTO 30",
		"20 GOSUB 30:IF A THEN 10",
		"30 ON X GOTO 10,20,30:ON Y GOSUB 20,40",
		"40 RUN 10:GOTO 99999:GOTO 50:RUN",
		"50 IF A THEN PRINT:IF B GOTO 10",
	],
	integers: ["10 A=0:B=255:C=256:D=65535:E=007", "20 PRINT 1E:F=2"],
	names: [
		'10 A=1:AB=2:ABC=3:A$="x":A%=4:A(1)=5:A$(2)="y":A%(3)=6',
		"20 B=A+AB+A+A:PRINT B,B,B,B",
		"30 DEF FN F(X)=X*X:PRINT FN F(2)",
		"40 X1=1:X2=2:Z9=X1",
	],
	defint: ["10 A=1", "20 DEFINT A-C,X", '30 A=1:B$="s":C%=2:D=3:X(1)=4', "40 DEF FN Q(A)=A+B"],
	strings: ['10 PRINT "HELLO";"";"a:b"', '20 PRINT "unclosed'],
	rem: ["10 REM hello", "20 PRINT:REM lower : case", "30 REM first", "  second", "\tthird", "40 END"],
	data: [
		'10 DATA 1,+2, 007 , abc,"x y", ,  "q" z',
		"20 DATA 1e5,1..2,0001,,:PRINT",
		'30 READ A:DATA "a:b",255',
		"40 DATA",
	],
	hex: ["10 A=$FF:B=$C0DE:C=$0100", "20 POKE 768,$EA:PRINT A$$10"],
	ampersand: ["10 & PRINT A:PRINT B", '20 &"X":GOTO 10'],
	shell: ["10 SHELL", "20 SHELLX", "30 SHLOAD"],
	ties: ["10 Z=1:Y=2:Z=3:X=4:Y=5:W=6"],
	reals: [
		"10 A=1.5:B=.25:C=65536:D=1E10:E=1.5E-3:F=123456789012:G=1E+5",
		"20 PRINT 3.14159265358979:H=1E-40:I=.:J=.5.5:K=1E-123:L=0E999:M=1.7E38",
		`30 N=0.${"0".repeat(40)}1:O=1E-:P=2.E3`,
	],
	"a REM longer than a page": [
		`10 PRINT:REM ${"A".repeat(200)}`,
		...Array.from({ length: 4 }, (_, i) => `  ${String.fromCharCode(LETTER_B + i).repeat(150)}`),
		"20 END",
	],
	"reals in DATA": [
		"10 DATA 256,-1.5, +2.5E3 ,1E-3,-,.,+,1.2.3,1E,1E+,1E-",
		"20 DATA 1E99,1E100,-1E100,1E-100,1E-200,0E999,1E39,-0,3.4E38,1 2 3.5",
		`30 DATA 0.${"0".repeat(130)}1,1E99X,1E9X,- 1 . 5 E - 2,65536,1E-45`,
	],
};

const MANY_LINES = 300;
const LINE_STEP = 10;
const SLOT_LIMIT = 256; // the host's limit; the header's count is a byte, so EDIT stops at 255
const LETTER_A = 0x41;
const LETTERS = 26;
const NAMES_PER_LINE = 40;

const LINES = [
	"PRINT 1",
	'print a$;"Lower Kept"',
	"?A,B",
	"GO TO 100",
	"G O T O 100",
	"G\tOTO 100",
	"FOR I = 1 TO 10 STEP 2",
	"FOR I = A TO B",
	"IF A THEN 20",
	"DRAW 1 AT 2,3",
	"X = ATN(1) + AT",
	"A=$FF:B=$c0de",
	"A$=B$+C$",
	"PRINT $",
	"PRINT X$1",
	"POKE 768,$EA",
	"& $1234",
	"&:A=$10",
	'DATA 1, "a:b" , c:PRINT 2',
	"data  lower case, kept  ",
	"REM hello : world",
	"x = 1 : rem lower",
	'PRINT "unclosed',
	'PRINT CHR$(4);"CATALOG"',
	"HCOLOR= 3: HIMEM: 8192",
	"PRINT SCRN( 1,2)",
	"ONERR GOTO 100",
	"SHLOAD",
	"print fre(0)",
	"PRINT\tA",
	"TEXT:HOME:VTAB 12",
	"ON X GOSUB 10,20,30",
	"DEF FN F(X) = X*X",
	"PRINT 1E3, .5, 1.25E-2",
	"FORI=ATOB",
	"IFX=1THENPRINT",
	"PR#3:IN#0",
	"SPEED= 255:LOMEM:16384",
	"Q = A T N(1)",
	"REM",
	"REM   spaced  ",
	"DATA",
	"& REM x",
	"PRINT A$$10",
	"A=1:$C0",
];

describe.skipIf(!hasTsasm)("EDIT's compiler", () => {
	beforeAll(() => {
		buildRuntime();
	}, 600_000);

	describe("TOKENIZE", () => {
		it.each(LINES)("tokenizes %j as the host does", (line) => {
			const result = tokenize([line]);
			expect(result).toMatchObject({ failed: false, end: line.length });
			expect(result.failed || result.bytes).toEqual(oracle([line]));
		});

		it("continues a REM on the indented rows after it, left in the text, blank rows skipped", () => {
			const rows = ["REM first", "  second", "", "   ", "\tthird", "20 PRINT"];
			const result = tokenize(rows);
			expect(result.failed || result.bytes).toEqual(oracle(rows.slice(0, 1)));
			expect(result).toMatchObject({ end: rows.slice(0, 5).join(CR).length, contRow: rows[0]!.length + 1 });
			expect(tokenize(["REM alone", "20 END"])).toMatchObject({ contRow: undefined });
		});

		it("does not continue a REM with a numbered row, indented or not", () => {
			for (const rows of [
				["REM a", "  20 PRINT"],
				["REM a", "20 PRINT"],
			]) {
				expect(tokenize(rows)).toMatchObject({ failed: false, bytes: oracle(rows), end: rows[0]!.length });
			}
		});

		it("rejects an indented row after a line that does not end in a REM", () => {
			for (const rows of [
				["PRINT", "", "  more"],
				["& REM", "  more"],
			]) {
				const at = rows.slice(0, -1).join(CR).length + 1;
				expect(tokenize(rows)).toEqual({ failed: true, error: COMPILE_ERROR.Syntax, at });
				expect(() => oracle(rows)).toThrow(/no line number/);
			}
		});

		it("takes 239 bytes of tokens, not 240", () => {
			expect(tokenize(["A".repeat(239)])).toMatchObject({ failed: false });
			expect(tokenize(["A".repeat(240)])).toMatchObject({ failed: true, error: COMPILE_ERROR.TooLong });
			expect(() => oracle(["A".repeat(240)])).toThrow(/too long/);
		});
	});

	describe("COMPILE", () => {
		it.each(Object.entries(PROGRAMS))("compiles %s as the host does", (_, rows) => {
			const result = compile(rows);
			expect(result).toMatchObject({ failed: false });
			expect(result.failed || result.bytes).toEqual(hostCompile(rows));
		});

		it.each([
			["no line number", ["10 PRINT", "PRINT"], COMPILE_ERROR.Syntax, 9],
			["an indented row first", ["  PRINT", "10 END"], COMPILE_ERROR.Syntax, 0],
			["a stray continuation", ["10 PRINT", "  more"], COMPILE_ERROR.Syntax, 9],
			["a line over 63999", ["64000 PRINT"], COMPILE_ERROR.BadLineNumber, 0],
			["a hex target", ["10 GOTO $10"], COMPILE_ERROR.BadTarget, 2],
			["a lone $", ["10 PRINT $"], COMPILE_ERROR.BadHex, 2],
			["a hex over $FFFF", ["10 A=$10000"], COMPILE_ERROR.BadHex, 2],
			["a hex then a letter", ["10 A=$1G"], COMPILE_ERROR.BadHex, 2],
			["DEFINT on a digit", ["10 DEFINT 1"], COMPILE_ERROR.BadDefint, 2],
			["DEFINT backwards", ["10 DEFINT C-A"], COMPILE_ERROR.BadDefint, 2],
			["a real over the range", ["10 PRINT 1.5:A=1E39"], COMPILE_ERROR.Overflow, 2],
			["a real's exponent over the range", ["10 A=1E99"], COMPILE_ERROR.Overflow, 2],
			["a real just over the range", ["10 Q=3.4028236E38"], COMPILE_ERROR.Overflow, 2],
			["a real's digits over the range", [`10 A=${"9".repeat(40)}`], COMPILE_ERROR.Overflow, 2],
		] as const)("fails on %s", (_, rows, error, at) => {
			expect(compile([...rows])).toEqual({ failed: true, error, at });
		});

		it("sorts and links many lines typed backwards", () => {
			const rows = Array.from({ length: MANY_LINES }, (_, i) => {
				const n = (MANY_LINES - i) * LINE_STEP;
				return `${n} GOTO ${n + LINE_STEP}:GOSUB ${n - LINE_STEP}`;
			});
			expect(compile(rows)).toEqual({ failed: false, bytes: hostCompile(rows) });
		});

		it("takes 255 names of a class, not 256", () => {
			const names = Array.from(
				{ length: SLOT_LIMIT },
				(_, i) => `${String.fromCharCode(LETTER_A + (i % LETTERS))}${Math.floor(i / LETTERS)}`,
			);
			const rows = (count: number) => {
				const statements = names.slice(0, count).map((name) => `${name}=1`);
				return Array.from(
					{ length: Math.ceil(count / NAMES_PER_LINE) },
					(_, line) =>
						`${line + 1} ${statements.slice(line * NAMES_PER_LINE, (line + 1) * NAMES_PER_LINE).join(":")}`,
				);
			};
			expect(compile(rows(SLOT_LIMIT - 1))).toEqual({ failed: false, bytes: hostCompile(rows(SLOT_LIMIT - 1)) });
			expect(compile(rows(SLOT_LIMIT))).toMatchObject({ failed: true, error: COMPILE_ERROR.TooManyNames });
		});

		it("fails when the fast form ends past LIMIT", () => {
			const rows = ["10 PRINT 1"];
			const size = hostCompile(rows).length;
			expect(compile(rows, BASE + size)).toMatchObject({ failed: false });
			expect(compile(rows, BASE + size - 1)).toMatchObject({ failed: true, error: COMPILE_ERROR.OutOfMemory });
		});
	});
});
