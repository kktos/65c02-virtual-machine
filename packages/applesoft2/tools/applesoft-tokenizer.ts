// An Applesoft BASIC listing (text) to the tokenized program the //e holds in memory, as its own tokenizer makes it
// (the ROM's PARSE): keywords to tokens, the spaces outside strings dropped, the letters upper-cased outside strings,
// a REM's text and a DATA's kept as typed. The inverse of applesoft.utils.ts (listApplesoft).
//
// The result is what sits from TXTTAB ($0801): [link (2)] [line number (2)] [tokens] [$00] per line, then $00 $00.
// No DOM, no Node, no `@/` import: the CLI (tools/bas2tok.mjs) imports it as it is.
import { TOKENS } from "./applesoft.utils.ts";

export const TXTTAB = 0x0801;
const FIRST_TOKEN = 0x80;
const REM = 0xb2;
const DATA = 0x83;
const PRINT = 0xba;
const AT = 0xc5;
const ATN = 0xe1;
const AMPERSAND = 0xaf;
const CR = 0x0d;
const MAX_LINE_BYTES = 239;
const MAX_ADDRESS = 0xffff;

/** Keywords by name, tried in token order: as the ROM does, the first one that matches wins */
const KEYWORDS = TOKENS.map((word, i) => ({ word, token: FIRST_TOKEN + i }));

export type TokenizedProgram = {
	/** The bytes, from `address` */
	bytes: Uint8Array;
	address: number;
	/** The address after the last line's $00 $00: VARTAB, ARYTAB, STREND and PRGEND (no variables yet) */
	end: number;
	lines: number;
};

export class ApplesoftSyntaxError extends Error {
	line: number;
	constructor(message: string, line: number) {
		super(`line ${line}: ${message}`);
		this.line = line;
	}
}

/** The first `n` non-space characters of `text`, spaces dropped, and how many characters they took */
function squeeze(text: string, n: number): { text: string; length: number } {
	let out = "";
	let length = 0;
	for (const c of text) {
		length++;
		if (c === " ") continue;
		out += c;
		if (out.length === n) break;
	}
	return { text: out, length };
}

/** The keyword `rest` starts with, spaces inside it allowed ("GO TO"): the ROM drops the spaces before matching */
function matchKeyword(rest: string): { token: number; length: number } | undefined {
	for (const k of KEYWORDS) {
		if (rest.startsWith(k.word)) return { token: k.token, length: k.word.length };
		if (k.word.length > 1 && rest[0] === k.word[0] && rest.slice(0, k.word.length + 3).includes(" ")) {
			const s = squeeze(rest, k.word.length);
			if (s.text === k.word) return { token: k.token, length: s.length };
		}
	}
	return undefined;
}

/** The bytes of a line's text (after its number): keywords tokenized */
function tokenizeText(text: string): { bytes: number[]; rem: boolean } {
	const out: number[] = [];
	let i = 0;
	let ampersand = false;
	while (i < text.length) {
		const ch = text[i] as string;
		if (ch === " " || ch === "\t") {
			i++;
			continue;
		}
		if (ch === '"') {
			// a string: to the closing quote (or the line's end), as typed
			const close = text.indexOf('"', i + 1);
			const stop = close < 0 ? text.length : close + 1;
			for (; i < stop; i++) out.push(text.charCodeAt(i));
			continue;
		}
		if (ch === "?") {
			out.push(PRINT);
			i++;
			continue;
		}
		const rest = text.slice(i).toUpperCase();
		if (ch === ":") ampersand = false;
		if (ch === "$" && !ampersand) {
			// A dollar sign after a variable name is its string suffix.
			const previous = String.fromCharCode(out.at(-1) ?? 0);
			const hex = /[A-Z0-9]/.test(previous) ? undefined : /^\$[0-9A-F]+/.exec(rest)?.[0];
			if (hex) {
				for (const c of hex) out.push(c.charCodeAt(0));
				i += hex.length;
				continue;
			}
		}
		const found = matchKeyword(rest);
		if (!found) {
			out.push(rest.charCodeAt(0));
			i++;
			continue;
		}
		let { token, length } = found;
		if (token === AT) {
			// The ROM's quirks: AT then N is ATN; "ATO" is A then TO
			if (rest[2] === "N") {
				token = ATN;
				length = 3;
			} else if (rest[2] === "O") {
				out.push(0x41);
				i++;
				continue;
			}
		}
		out.push(token);
		i += length;
		if (token === AMPERSAND) ampersand = true;
		if (token === REM) {
			for (; i < text.length; i++) out.push(text.charCodeAt(i));
			return { bytes: out, rem: !ampersand };
		} else if (token === DATA) {
			// To the next ':' outside a string, spaces and case kept
			let quoted = false;
			for (; i < text.length; i++) {
				const c = text[i] as string;
				if (c === ":" && !quoted) break;
				if (c === '"') quoted = !quoted;
				out.push(text.charCodeAt(i));
			}
		}
	}
	return { bytes: out, rem: false };
}

/** Add a carriage return and the continuation row's text to an open REM. */
function appendRem(body: number[], text: string) {
	body.push(CR);
	for (let i = 0; i < text.length; i++) body.push(text.charCodeAt(i));
}

/**
 * A listing to its tokenized program. Lines: `<number> <statements>`, numbers 0-63999; a number again replaces the
 * line, as typing it would (a number alone deletes it); the lines go in order of number. Blank lines and lines
 * starting with `//` or `#!` (comments of the host file) are skipped. Indented, unnumbered rows after a REM
 * continue its text with a carriage return. A literal CR in a REM is also kept.
 */
export function tokenizeApplesoft(source: string, address = TXTTAB): TokenizedProgram {
	const byNumber = new Map<number, number[]>();
	let openRem: number[] | undefined;
	source.split(/\r?\n/).forEach((raw, index) => {
		const line = raw.trimStart();
		if (line === "" || line.startsWith("//") || line.startsWith("#!")) return;
		if (openRem && /^[ \t]/.test(raw) && !/^\d/.test(line)) {
			appendRem(openRem, raw);
			return;
		}
		const cr = line.indexOf("\r");
		const first = cr < 0 ? line : line.slice(0, cr);
		const match = /^(\d+)\s?(.*)$/.exec(first);
		if (!match) throw new ApplesoftSyntaxError("no line number", index + 1);
		const number = Number(match[1]);
		if (number > 63999) throw new ApplesoftSyntaxError(`line number ${number} over 63999`, index + 1);
		const { bytes: body, rem } = tokenizeText(match[2] as string);
		if (body.length > MAX_LINE_BYTES) {
			throw new ApplesoftSyntaxError(`line too long (over ${MAX_LINE_BYTES} bytes)`, index + 1);
		}
		if (cr >= 0) {
			if (!rem) throw new ApplesoftSyntaxError("carriage return outside REM", index + 1);
			appendRem(body, line.slice(cr + 1));
		}
		openRem = rem ? body : undefined;
		if (body.length === 0) byNumber.delete(number);
		else byNumber.set(number, body);
	});
	const out: number[] = [];
	for (const number of [...byNumber.keys()].sort((a, b) => a - b)) {
		const body = byNumber.get(number) as number[];
		const next = address + out.length + 4 + body.length + 1;
		if (next + 2 > MAX_ADDRESS) throw new ApplesoftSyntaxError("program exceeds the 16-bit address space", number);
		out.push(next & 0xff, next >> 8, number & 0xff, number >> 8, ...body, 0);
	}
	out.push(0, 0);
	return { bytes: Uint8Array.from(out), address, end: address + out.length, lines: byNumber.size };
}
