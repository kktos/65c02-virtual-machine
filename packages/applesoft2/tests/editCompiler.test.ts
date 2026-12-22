// EDIT's on-machine compiler (src/shell/commands/edit/aux/compiler) against the host's: its routines run in aux RAM on
// a headless //e, as EDIT.AUX runs them, and give the bytes tools/applesoft-tokenizer.ts and applesoft-compiler.ts
// give. Needs `tsasm` on the PATH (skipped without it).
import { beforeAll, describe, expect, it } from "vitest";
import { REG_PC_OFFSET, REG_STATUS_OFFSET } from "@/virtualmachine/cpu/shared-memory";
import { FAST_KEYWORDS, TOKEN_BASE } from "../tools/applesoft-compiler";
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
const COMPILE_ERROR = { Syntax: 1, TooLong: 2 } as const; // compiler.asm's CompileError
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

type Tokenized = { failed: false; bytes: number[]; end: number } | { failed: true; error: number; at: number };

/** TOKENIZE on the first row's text (after its number) and the rows after it. */
const tokenize = (rows: string[]): Tokenized => {
	const m = auxMachine();
	const start = putText(m, rows);
	const { SRC, TOKENIZE, TOKLEN, LINEBUF, ERRCODE, ERRPTR } = sym();
	writeWord(m, SRC!, start);
	writeWord(m, ERRPTR!, 0);
	if (call(m, TOKENIZE!)) return { failed: true, error: m.bus.read(ERRCODE!), at: readWord(m, ERRPTR!) - start };
	const length = m.bus.read(TOKLEN!);
	const bytes = Array.from({ length }, (_, i) => m.bus.read(LINEBUF! + i));
	return { failed: false, bytes, end: readWord(m, SRC!) - start };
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

		it("continues a REM on the indented rows after it, blank rows skipped", () => {
			const rows = ["REM first", "  second", "", "   ", "\tthird", "20 PRINT"];
			const result = tokenize(rows);
			expect(result.failed || result.bytes).toEqual(oracle(rows));
			expect(result).toMatchObject({ end: rows.slice(0, 5).join(CR).length });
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
});
