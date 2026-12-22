// The standard tokenized program to Applesoft2's "fast form" (docs/APPLESOFT2.md, "The fast form"): numbers in
// binary, variables in slots, GOTO/GOSUB targets resolved. The host's reference compiler; the 65C02 one must give the
// same bytes.
//
// It reads the token stream the ROM's tokenizer made (tools/applesoft-tokenizer.ts, or a program DOS loaded), never
// source text. What is not in the spec's text and is decided here:
//   - REM: its token, then its text as typed up to the line's end, bit 7 clear (the runtime never reads it). At the
//     line's start, a $00 comes first: the runtime sees an empty line and goes to the next one, no dispatch.
//   - DATA: typed items in the line, indexed by the DATA table.
//   - THEN n: THEN, GOTO, the target (the runtime cannot tell an address from a statement)
//   - DEFINT: the standard DEF and INT tokens become a single fast-form token. A name without a suffix whose first
//     letter is in the ranges is an integer variable from there on in the source. A DEF FN parameter stays real.
//   - '&': the rest of the statement is left as the tokenizer made it (the machine code parses it with CHRGET).
//   - a class holds 256 slots at most (the open question's "error" side): more is a CompileError.
//   - a line number above 63999 as a target keeps address $0000 (the ROM's ?SYNTAX ERROR when it runs is the runtime's).
// No DOM, no `@/` import: the CLI imports it as it is.
import fastKeywords from "../src/shell/commands/basic/runtime/core/fast-keywords.json" with { type: "json" };
import fastFormat from "../src/shell/commands/basic/runtime/core/fast-format.json" with { type: "json" };
import { TOKENS } from "./applesoft.utils.ts";
import { FloatOverflowError, packApplesoftFloat, readDataFloat } from "./applesoft-float.ts";
import { TXTTAB } from "./applesoft-tokenizer.ts";

export const FAST_KEYWORDS: readonly string[] = fastKeywords;
export const TOKEN_BASE = 0x80;
export const fastToken = (word: string) => TOKEN_BASE + FAST_KEYWORDS.indexOf(word);

const tokenOf = (word: string) => TOKEN_BASE + TOKENS.indexOf(word);
const romToFast = TOKENS.map((word) => fastToken(word === "SHLOAD" ? "SHELL" : word)); // the tape's SHLOAD slot is SHELL's
const translate = (byte: number) => romToFast[byte - TOKEN_BASE] ?? byte;
const DATA = tokenOf("DATA");
const REM = tokenOf("REM");
const GOTO = tokenOf("GOTO");
const GOSUB = tokenOf("GOSUB");
const THEN = tokenOf("THEN");
const RUN = tokenOf("RUN");
const ON = tokenOf("ON");
const FN = tokenOf("FN");
const DEF = tokenOf("DEF");
const INT = tokenOf("INT");
const PLUS = tokenOf("+");
const MINUS = tokenOf("-");
const AMPERSAND = tokenOf("&");
const COLON = 0x3a;
const COMMA = 0x2c;
const QUOTE = 0x22;
const LPAREN = 0x28;
const DOT = 0x2e;
const EXPONENT_E = 0x45;
const DOLLAR = 0x24; // a string variable's suffix or a hexadecimal literal's prefix
const PERCENT = 0x25; // an integer variable's suffix
const ASCII_PLUS = 0x2b; // a sign typed in an exponent, where the tokenizer did not make it a token
const ASCII_MINUS = 0x2d;
const CHAR_0 = 0x30;
const CHAR_9 = 0x39;
const CHAR_A = 0x41;
const CHAR_F = 0x46;
const CHAR_Z = 0x5a;
const TABLE_END = 0xff;
const LINE_END = 0x00;
const ASCII_MASK = 0x7f; // a REM's text is kept with bit 7 clear
const MAX_BYTE = 0xff;
const MAX_WORD = 0xffff;

export const MAGIC = [0xa2, fastFormat.version];
export const HEADER_SIZE = 17;
const END_OFFSET = 15; // in the header: the address of the fast form's end (the runtime's LOMEM: never goes below it)

/** The fast form's marker tokens */
export const FAST = {
	INT8: 0xec,
	HEX8: 0xed,
	INT16: 0xee,
	HEX16: 0xef,
	REAL: 0xf0,
	STRING: 0xf1,
	VAR: [0xf2, 0xf3, 0xf4],
	ARRAY: [0xf5, 0xf6, 0xf7],
	FN: 0xf8,
	ESCAPE: 0xf9,
	DEFINT: fastToken("DEFINT"),
} as const;
export const DATA_RECORD = {
	END: 0,
	EMPTY: 1,
	TEXT: 2,
	OVERFLOW: 3,
	INVALID: 4,
	BYTE: 0xeb,
	REAL: 0xed,
	STRING: 0xf5,
} as const;

/** Variable classes: simple REAL, INT, STR, then the arrays of each, then the FN names */
export const VarClass = { Real: 0, Int: 1, Str: 2, ArrayReal: 3, ArrayInt: 4, ArrayStr: 5, Fn: 6 } as const;
export type VarClass = number;
const CLASSES = 7;

export class CompileError extends Error {
	line: number;
	constructor(message: string, line: number) {
		super(`line ${line}: ${message}`);
		this.line = line;
	}
}

export type FastProgram = {
	bytes: Uint8Array;
	/** Where the fast form is meant to sit (the addresses in it depend on it) */
	address: number;
	lines: number;
	/** Slots per class, in VarClass order */
	slots: number[];
	dataItems: number;
};

type Item =
	| number
	| { kind: "var"; cls: VarClass; key: string }
	| { kind: "target"; number: number }
	| { kind: "data"; records: number[] };

type SourceLine = { number: number; items: Item[] };

const isDigit = (b: number | undefined) => b !== undefined && b >= CHAR_0 && b <= CHAR_9;
const isLetter = (b: number | undefined) => b !== undefined && b >= CHAR_A && b <= CHAR_Z;

/** The standard program's lines (links followed from `address`) */
function readLines(program: Uint8Array, address: number): { number: number; body: number[] }[] {
	const lines: { number: number; body: number[] }[] = [];
	let at = 0;
	for (;;) {
		const link = (program[at] as number) | ((program[at + 1] as number) << 8);
		if (link === 0 || at + 4 > program.length) break;
		const number = (program[at + 2] as number) | ((program[at + 3] as number) << 8);
		const end = link - address;
		if (end <= at + 4 || end > program.length) throw new CompileError("bad link", number);
		lines.push({ number, body: [...program.subarray(at + 4, end - 1)] });
		at = end;
	}
	return lines;
}

/** One line's body to items (variables and targets still symbolic) */
function scanLine(
	number: number,
	body: number[],
	uses: Map<string, number>,
	key: (cls: VarClass, name: string) => void,
	defint: boolean[],
): Item[] {
	const items: Item[] = [];
	let i = 0;
	let realName = ""; // the parameter of the DEF FN being scanned: real, whatever DEFINT says
	let onList = false;
	const target = (): boolean => {
		if (body[i] === DOLLAR) throw new CompileError("line targets must be decimal", number);
		if (!isDigit(body[i])) return false;
		let n = 0;
		for (; isDigit(body[i]); i++) n = n * 10 + (body[i] as number) - CHAR_0;
		items.push({ kind: "target", number: n });
		return true;
	};
	/** The index of the ':' ending the statement (outside quotes) or of the line's end */
	const statementEnd = (from: number): number => {
		let end = from;
		for (let quoted = false; end < body.length; end++) {
			if (body[end] === COLON && !quoted) break;
			if (body[end] === QUOTE) quoted = !quoted;
		}
		return end;
	};
	scan: while (i < body.length) {
		const b = body[i] as number;
		switch (b) {
			case COLON:
				onList = false;
				realName = "";
				items.push(b);
				i++;
				break;
			case QUOTE: {
				let close = body.indexOf(QUOTE, i + 1);
				if (close < 0) close = body.length;
				items.push(FAST.STRING, close - i - 1, ...body.slice(i + 1, close));
				i = close + 1;
				break;
			}
			case REM:
				if (items.length === 0) items.push(LINE_END); // the runtime's empty line; LIST skips it
				items.push(fastToken("REM"), ...body.slice(i + 1).map((c) => c & ASCII_MASK));
				break scan;
			case DATA: {
				const end = statementEnd(i + 1);
				const text = body.slice(i + 1, end);
				if (text.length > MAX_BYTE) throw new CompileError("DATA text too long", number);
				items.push({ kind: "data", records: compileData(String.fromCharCode(...text)) });
				i = end;
				break;
			}
			case AMPERSAND: {
				// the machine code's: from here to the statement's end as it is
				const end = statementEnd(i);
				items.push(fastToken("&"), ...body.slice(i + 1, end));
				i = end;
				break;
			}
			case DEF:
				if (body[i + 1] === INT) {
					const end = statementEnd(i);
					const ranges = body.slice(i + 2, end);
					scanDefint(number, ranges, defint);
					items.push(FAST.DEFINT, ...ranges.map(translate));
					i = end;
				} else {
					items.push(translate(b));
					i++;
					if (body[i] === FN) realName = fnParameter(body, i + 1);
				}
				break;
			case DOLLAR:
				i = scanHex(number, body, i, items);
				break;
			case ON:
				onList = true;
				items.push(translate(b));
				i++;
				break;
			case THEN:
				// THEN n is GOTO n: the runtime cannot tell an address from a statement by its first byte
				items.push(translate(b));
				i++;
				if (isDigit(body[i])) items.push(fastToken("GOTO"));
				target();
				break;
			case GOTO:
			case GOSUB:
			case RUN:
				items.push(translate(b));
				i++;
				if (target() && onList && (b === GOTO || b === GOSUB)) {
					while (body[i] === COMMA) {
						items.push(COMMA);
						i++;
						target();
					}
				}
				break;
			default:
				if (isDigit(b) || b === DOT) i = scanNumber(number, body, i, items);
				else if (isLetter(b)) i = scanName(body, i, uses, key, items, defint, realName);
				else {
					items.push(translate(b));
					i++;
				}
		}
	}
	return items;
}

function scanHex(line: number, body: number[], start: number, items: Item[]): number {
	let end = start + 1;
	let value = 0;
	for (; end < body.length; end++) {
		const byte = body[end] as number;
		const decimal = isDigit(byte);
		if (!decimal && (byte < CHAR_A || byte > CHAR_F)) break;
		const digit = decimal ? byte - CHAR_0 : byte - CHAR_A + 10;
		value = value * 16 + digit;
		if (value > MAX_WORD) throw new CompileError("hexadecimal literal exceeds $FFFF", line);
	}
	if (end === start + 1 || isLetter(body[end]) || body[end] === DOT)
		throw new CompileError("invalid hexadecimal literal", line);
	if (value <= MAX_BYTE) items.push(FAST.HEX8, value);
	else items.push(FAST.HEX16, value & MAX_BYTE, value >> 8);
	return end;
}

function compileData(text: string): number[] {
	const records: number[] = [];
	const appendText = (kind: number, start: number, end: number) => {
		records.push(kind, end - start);
		for (let i = start; i < end; i++) records.push(text.charCodeAt(i));
	};
	let at = 0;
	for (;;) {
		while (text[at] === " ") at++;
		if (text[at] === '"') {
			const start = at + 1;
			const close = text.indexOf('"', start);
			const end = close < 0 ? text.length : close;
			at = close < 0 ? end : end + 1;
			while (text[at] === " ") at++;
			if (at < text.length && text[at] !== ",") {
				appendText(DATA_RECORD.INVALID, start - 1, text.length);
				break;
			}
			appendText(DATA_RECORD.STRING, start, end);
		} else {
			const start = at;
			while (at < text.length && text[at] !== ",") at++;
			const numeric = text
				.slice(start, at)
				.replaceAll(" ", "")
				.replaceAll(String.fromCharCode(EXPONENT_E, PLUS), "E+")
				.replaceAll(String.fromCharCode(EXPONENT_E, MINUS), "E-");
			const small = /^\+?0*\d{1,3}$/.test(numeric) ? Number(numeric) : Infinity;
			if (!numeric) {
				records.push(DATA_RECORD.EMPTY);
			} else if (small <= MAX_BYTE) {
				records.push(DATA_RECORD.BYTE, small);
			} else {
				try {
					const value = readDataFloat(numeric);
					if (value) records.push(DATA_RECORD.REAL, ...value);
					else appendText(DATA_RECORD.TEXT, start, at);
				} catch (e) {
					if (!(e instanceof FloatOverflowError)) throw e;
					appendText(DATA_RECORD.OVERFLOW, start, at);
				}
			}
		}
		if (at === text.length) break;
		at++; // A comma starts another field, even at the end of DATA.
	}
	records.push(DATA_RECORD.END);
	return records;
}

/** The letters of a DEFINT's ranges (`A-Z`, `I,K-N`): their flags set */
function scanDefint(line: number, text: number[], defint: boolean[]) {
	let at = 0;
	const letter = (): number => {
		const b = text[at++];
		if (!isLetter(b)) throw new CompileError("DEFINT wants letters", line);
		return (b as number) - CHAR_A;
	};
	for (;;) {
		const from = letter();
		let to = from;
		if (text[at] === MINUS) {
			at++;
			to = letter();
		}
		if (to < from) throw new CompileError("DEFINT: the range is backwards", line);
		for (let c = from; c <= to; c++) defint[c] = true;
		if (at >= text.length) return;
		if (text[at++] !== COMMA) throw new CompileError("DEFINT wants letters", line);
	}
}

/** The name of the parameter of `DEF FN name(param)`, `at` the name's first letter ("" if there is none) */
function fnParameter(body: number[], at: number): string {
	let j = at;
	while (isLetter(body[j]) || isDigit(body[j])) j++;
	if (body[j] !== LPAREN || !isLetter(body[j + 1])) return "";
	let k = j + 2;
	while (isLetter(body[k]) || isDigit(body[k])) k++;
	return String.fromCharCode(...body.slice(j + 1, k)).slice(0, 2);
}

const SHELL_WORD = "SHELL";

/** A variable, array or FN name at `i`: counted, and an item for its slot; returns the index after it */
function scanName(
	body: number[],
	i: number,
	uses: Map<string, number>,
	key: (cls: VarClass, name: string) => void,
	items: Item[],
	defint: boolean[],
	realName: string,
): number {
	let j = i + 1;
	while (isLetter(body[j]) || isDigit(body[j])) j++;
	if (String.fromCharCode(...body.slice(i, j)).startsWith(SHELL_WORD)) {
		items.push(fastToken("SHELL")); // the ROM does not know SHELL (nor does it keep spaces): a name starting with it is the keyword, as PRINTA is
		return i + SHELL_WORD.length;
	}
	const name = String.fromCharCode(...body.slice(i, j)).slice(0, 2);
	let cls: number = VarClass.Real;
	if (body[i - 1] === FN) cls = VarClass.Fn;
	else if (body[j] === DOLLAR) {
		cls = VarClass.Str;
		j++;
	} else if (body[j] === PERCENT) {
		cls = VarClass.Int;
		j++;
	}
	if (cls === VarClass.Real && defint[(body[i] as number) - CHAR_A] && name !== realName) cls = VarClass.Int;
	if (cls !== VarClass.Fn && body[j] === LPAREN) cls += 3;
	const k = `${cls}:${name}`;
	uses.set(k, (uses.get(k) ?? 0) + 1);
	key(cls, name);
	items.push({ kind: "var", cls, key: k });
	return j;
}

/** A numeric literal at `i`: an integer marker, or the ROM's float; returns the index after it */
function scanNumber(line: number, body: number[], start: number, items: Item[]): number {
	let i = start;
	let text = "";
	let integer = true;
	for (; isDigit(body[i]); i++) text += String.fromCharCode(body[i] as number);
	if (body[i] === DOT) {
		integer = false;
		text += ".";
		for (i++; isDigit(body[i]); i++) text += String.fromCharCode(body[i] as number);
	}
	if (body[i] === EXPONENT_E) {
		let j = i + 1;
		let sign = "";
		if (body[j] === MINUS || body[j] === ASCII_MINUS) {
			sign = "-";
			j++;
		} else if (body[j] === PLUS || body[j] === ASCII_PLUS) {
			sign = "+";
			j++;
		}
		if (isDigit(body[j])) {
			integer = false;
			text += `E${sign}`;
			for (; isDigit(body[j]); j++) text += String.fromCharCode(body[j] as number);
			i = j;
		}
	}
	const value = integer ? Number(text) : -1;
	if (integer && value <= MAX_BYTE) items.push(FAST.INT8, value);
	else if (integer && value <= MAX_WORD) items.push(FAST.INT16, value & 0xff, value >> 8);
	else {
		try {
			items.push(FAST.REAL, ...packApplesoftFloat(text));
		} catch (e) {
			if (e instanceof FloatOverflowError) throw new CompileError(`${text} overflows`, line);
			throw e;
		}
	}
	return i;
}

/**
 * The fast form of a standard tokenized program (`program`, loaded at `address`), to sit at `base` (default: $0801).
 */
export function compileApplesoft(program: Uint8Array, address = TXTTAB, base = TXTTAB): FastProgram {
	const uses = new Map<string, number>();
	const names = new Map<string, { cls: VarClass; name: string }>();
	const defint: boolean[] = Array.from({ length: 26 }, () => false);
	const source: SourceLine[] = readLines(program, address).map((l) => ({
		number: l.number,
		items: scanLine(l.number, l.body, uses, (cls, name) => names.set(`${cls}:${name}`, { cls, name }), defint),
	}));

	// Slots: by decreasing use, in each class; a tie keeps the order of first appearance
	const slotOf = new Map<string, number>();
	const slots: number[] = Array.from({ length: CLASSES }, () => 0);
	const table: { cls: VarClass; name: string; slot: number }[] = [];
	for (let cls = 0; cls < CLASSES; cls++) {
		const ofClass = [...names].filter(([, v]) => v.cls === cls);
		const ranked = ofClass
			.map(([k, v], order) => ({ k, v, order }))
			.sort((a, b) => (uses.get(b.k) as number) - (uses.get(a.k) as number) || a.order - b.order);
		if (ranked.length > 256)
			throw new CompileError(`${ranked.length} names of one class (256 at most)`, source[0]?.number ?? 0);
		ranked.forEach(({ k, v }, slot) => {
			slotOf.set(k, slot);
			table.push({ cls: v.cls, name: v.name, slot });
		});
		slots[cls] = ranked.length;
	}

	// Layout: header, declarations, the DATA table, then the lines.
	const tableSize = table.length * 4 + 1;
	let dataItems = 0;
	const sizes = source.map((l) => {
		let size = 5; // next (2), number (2), $00
		for (const it of l.items) {
			if (typeof it === "number") size++;
			else if (it.kind === "var") size += 2;
			else if (it.kind === "target") size += 4;
			else {
				dataItems++;
				size += 3 + it.records.length; // DATA, address after the items (2), items
			}
		}
		return size;
	});
	const tableAt = base + HEADER_SIZE;
	const dataAt = tableAt + tableSize;
	const linesAt = dataAt + dataItems * 4 + 2;
	const lineAt: number[] = [];
	let at = linesAt;
	for (const [i, size] of sizes.entries()) {
		lineAt.push(at);
		at += size;
		if (at > MAX_WORD) throw new CompileError("fast program exceeds the 16-bit address space", source[i]!.number);
	}
	const addressOf = new Map(source.map((l, i) => [l.number, lineAt[i] as number]));

	const out: number[] = [];
	const word = (n: number) => out.push(n & 0xff, (n >> 8) & 0xff);
	out.push(...MAGIC);
	word(source.length ? linesAt : 0);
	word(dataAt);
	word(tableAt);
	out.push(...slots);
	word(0); // the end: known once the body is in
	for (const t of table) out.push(t.cls, t.name.charCodeAt(0), t.name.charCodeAt(1) || 0, t.slot);
	out.push(TABLE_END);
	const body: number[] = [];
	source.forEach((l, n) => {
		const next = n + 1 < source.length ? (lineAt[n + 1] as number) : 0;
		body.push(next & 0xff, next >> 8, l.number & 0xff, l.number >> 8);
		for (const it of l.items) {
			if (typeof it === "number") body.push(it);
			else if (it.kind === "var") {
				const cls = it.cls;
				const marker: number =
					cls === VarClass.Fn
						? FAST.FN
						: cls < 3
							? (FAST.VAR as readonly number[])[cls]
							: (FAST.ARRAY as readonly number[])[cls - 3];
				body.push(marker, slotOf.get(it.key) as number);
			} else if (it.kind === "target") {
				const to = it.number <= 63999 ? (addressOf.get(it.number) ?? 0) : 0;
				body.push(to & 0xff, to >> 8, it.number & 0xff, (it.number >> 8) & 0xff);
			} else {
				const start = linesAt + body.length + 3;
				const end = start + it.records.length;
				word(start);
				word(l.number);
				body.push(fastToken("DATA"), end & MAX_BYTE, end >> 8, ...it.records);
			}
		}
		body.push(0);
	});
	word(0);
	out.push(...body);
	const end = base + out.length;
	out[END_OFFSET] = end & 0xff;
	out[END_OFFSET + 1] = (end >> 8) & 0xff;
	return { bytes: Uint8Array.from(out), address: base, lines: source.length, slots, dataItems };
}
