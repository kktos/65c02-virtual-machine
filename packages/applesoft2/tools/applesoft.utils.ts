// An Applesoft BASIC program as LIST shows it, from its bytes as they are in memory (from $0801, a DOS 3.3 A
// file's length taken out): lines one after the other, each [link to the next (2)] [line number (2)] [its
// tokens and characters] [$00], a link of 0 its end. The links are addresses where the program was: not followed,
// a line is the bytes up to its $00.

/** The keywords, by token from $80 */
// oxfmt-ignore
export const TOKENS = [
	"END", "FOR", "NEXT", "DATA", "INPUT", "DEL", "DIM", "READ", "GR", "TEXT", "PR#", "IN#", "CALL", "PLOT", "HLIN", "VLIN",
	"HGR2", "HGR", "HCOLOR=", "HPLOT", "DRAW", "XDRAW", "HTAB", "HOME", "ROT=", "SCALE=", "SHLOAD", "TRACE", "NOTRACE", "NORMAL", "INVERSE", "FLASH",
	"COLOR=", "POP", "VTAB", "HIMEM:", "LOMEM:", "ONERR", "RESUME", "RECALL", "STORE", "SPEED=", "LET", "GOTO", "RUN", "IF", "RESTORE", "&",
	"GOSUB", "RETURN", "REM", "STOP", "ON", "WAIT", "LOAD", "SAVE", "DEF", "POKE", "PRINT", "CONT", "LIST", "CLEAR", "GET", "NEW",
	"TAB(", "TO", "FN", "SPC(", "THEN", "AT", "NOT", "STEP", "+", "-", "*", "/", "^", "AND", "OR", ">",
	"=", "<", "SGN", "INT", "ABS", "USR", "FRE", "SCRN(", "PDL", "POS", "SQR", "RND", "LOG", "EXP", "COS", "SIN",
	"TAN", "ATN", "PEEK", "LEN", "STR$", "VAL", "ASC", "CHR$", "LEFT$", "RIGHT$", "MID$",
];

const FIRST_TOKEN = 0x80;
const DATA = 0x83;
const REM = 0xb2;
const GOTO = 0xab;
const GOSUB = 0xb0;
const THEN = 0xc4;
/** + - * / ^ AND OR > = <: no space around the operators but AND / OR */
const isOperator = (token: number) => token >= 0xc8 && token <= 0xd1 && token !== 0xcd && token !== 0xce;
/** SGN... MID$, TAB( SPC( FN: a function, its argument right after it */
const isFunction = (token: number) => token >= 0xd2 || token === 0xc0 || token === 0xc2 || token === 0xc3;

/**
 * A piece of a line. kw: a keyword; str: a string (quotes in); rem: a REM's or a DATA's text; ref: a line
 * number a GOTO / GOSUB / THEN goes to; text: the rest (names, numbers, punctuation)
 */
export type ApplesoftPart = { kind: "kw" | "str" | "rem" | "ref" | "text"; text: string; line?: number };
export type ApplesoftLine = { offset: number; number: number; parts: ApplesoftPart[] };
export type ApplesoftListing = { lines: ApplesoftLine[]; error?: string };

/** A character as shown: a control one as its picture (an embedded ^D: ␄), the high bit dropped */
const char = (byte: number) => {
	const c = byte & 0x7f;
	if (c < 0x20) return String.fromCharCode(0x2400 + c);
	return c === 0x7f ? "␡" : String.fromCharCode(c);
};

const isDigit = (byte: number) => byte >= 0x30 && byte <= 0x39;

/** A line's bytes (between its number and its $00) as parts */
function lineParts(bytes: Uint8Array): ApplesoftPart[] {
	const parts: ApplesoftPart[] = [];
	const push = (kind: ApplesoftPart["kind"], text: string, line?: number) => {
		const last = parts[parts.length - 1];
		if (last && last.kind === kind && kind !== "ref" && kind !== "kw") last.text += text;
		else parts.push(line === undefined ? { kind, text } : { kind, text, line });
	};
	/** After GOTO / GOSUB / THEN: line numbers, an ON... GOTO's list of them */
	let refs = false;
	let i = 0;
	while (i < bytes.length) {
		const byte = bytes[i] as number;
		if (byte >= FIRST_TOKEN) {
			const token = byte;
			const word = TOKENS[token - FIRST_TOKEN] ?? `{$${token.toString(16).toUpperCase()}}`;
			const spaced = isOperator(token) ? word : isFunction(token) ? ` ${word}` : ` ${word} `;
			push("kw", spaced);
			i++;
			refs = token === GOTO || token === GOSUB || token === THEN;
			if (token === REM) {
				let text = "";
				for (; i < bytes.length; i++) text += char(bytes[i] as number);
				push("rem", text);
			} else if (token === DATA) {
				// To the next ':' outside a string
				let text = "";
				let quoted = false;
				for (; i < bytes.length; i++) {
					const c = bytes[i] as number;
					if (c === 0x3a && !quoted) break;
					if (c === 0x22) quoted = !quoted;
					text += char(c);
				}
				push("rem", text);
			}
			continue;
		}
		if (byte === 0x22) {
			let text = '"';
			for (i++; i < bytes.length; i++) {
				const c = bytes[i] as number;
				text += char(c);
				if (c === 0x22) {
					i++;
					break;
				}
			}
			push("str", text);
			refs = false;
			continue;
		}
		if (refs && isDigit(byte)) {
			let digits = "";
			for (; i < bytes.length && isDigit(bytes[i] as number); i++) digits += char(bytes[i] as number);
			push("ref", digits, Number(digits));
			continue;
		}
		if (byte !== 0x2c && byte !== 0x20) refs = false;
		// A colon between statements: spaced
		push("text", byte === 0x3a ? " : " : char(byte));
		i++;
	}
	return tidySpaces(parts);
}

/** Ends a word: a keyword's space after it keeps them apart */
const WORD_END = /[A-Za-z0-9$%)"]$/;
/** Punctuation (or a space, a REM's) a keyword needs no space before */
const PUNCTUATION = /^[:;,) ]/;

/** The keywords' spaces: one between a keyword and a word, none at the line's start or end, nor by punctuation */
function tidySpaces(parts: ApplesoftPart[]): ApplesoftPart[] {
	for (let i = 0; i < parts.length; i++) {
		const part = parts[i] as ApplesoftPart;
		if (part.kind !== "kw") continue;
		const prev = parts[i - 1];
		const next = parts[i + 1];
		if (!prev || !WORD_END.test(prev.text)) part.text = part.text.trimStart();
		if (!next || PUNCTUATION.test(next.text)) part.text = part.text.trimEnd();
	}
	const first = parts[0];
	const last = parts[parts.length - 1];
	if (first) first.text = first.text.trimStart();
	if (last) last.text = last.text.trimEnd();
	return parts.filter((p) => p.text.length);
}

const MAX_LINES = 65536;

/** The program's lines, up to its end (a link of 0), or where its bytes stop making lines */
export function listApplesoft(bytes: Uint8Array): ApplesoftListing {
	const lines: ApplesoftLine[] = [];
	const word = (at: number) => (bytes[at] as number) | ((bytes[at + 1] as number) << 8);
	let at = 0;
	while (lines.length < MAX_LINES) {
		if (at + 2 > bytes.length) return { lines, error: lines.length ? undefined : "No program: too short" };
		if (word(at) === 0) return { lines };
		if (at + 4 > bytes.length) return { lines, error: `Cut short at offset $${at.toString(16)}` };
		const end = bytes.indexOf(0, at + 4);
		if (end < 0) return { lines, error: `A line at offset $${at.toString(16)} has no end` };
		lines.push({ offset: at, number: word(at + 2), parts: lineParts(bytes.subarray(at + 4, end)) });
		at = end + 1;
	}
	return { lines, error: `More than ${MAX_LINES} lines: not a program?` };
}

/** A line as LIST shows it, without colours: its number, its parts */
export const lineText = (line: ApplesoftLine) => `${line.number} ${line.parts.map((p) => p.text).join("")}`;
