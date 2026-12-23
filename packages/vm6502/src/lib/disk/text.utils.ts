// A file's bytes as text, for the disk editor's text viewer: lines (CR, LF or CR LF ends one), in the disk's
// charset (Apple: ASCII, high bit or not; CBM: PETSCII). Nulls are left out (the padding of a ProDOS random-access
// text file's records), a tab goes to the next stop, any other control shows as a dot of its own.

import { petsciiChar } from "./formats/cbm/d64";

export type TextCharset = "apple" | "petscii";
export type TextPart = { kind: "text" | "ctrl"; text: string };
export type TextLine = { number: number; parts: TextPart[] };

const NUL = 0x00;
const TAB = 0x09;
const LF = 0x0a;
const CR = 0x0d;
const DEL = 0x7f;
const SPACE = 0x20;
const ASCII_MASK = 0x7f;
const PETSCII_SHIFTED_CR = 0x8d;
const PETSCII_PERIOD = 0x2e;
const TAB_STOP = 8;
/** What a control character shows as */
const CTRL_MARK = "·";

/** A byte as a character of the charset, null for a control */
const charOf = (byte: number, charset: TextCharset): string | null => {
	if (charset === "petscii") {
		const c = petsciiChar(byte);
		return c === "." && byte !== PETSCII_PERIOD ? null : c;
	}
	const c = byte & ASCII_MASK;
	return c >= SPACE && c < DEL ? String.fromCharCode(c) : null;
};

/** The control a byte is, the charset's line ends and tab as ASCII's */
const controlOf = (byte: number, charset: TextCharset) =>
	charset === "petscii" ? (byte === PETSCII_SHIFTED_CR ? CR : byte) : byte & ASCII_MASK;

/** The text's lines, `max` of them at most (`more`: there are others after) */
export function textLines(bytes: Uint8Array, charset: TextCharset, max = Number.POSITIVE_INFINITY) {
	const lines: TextLine[] = [];
	let parts: TextPart[] = [];
	let column = 0;
	const push = (kind: TextPart["kind"], text: string) => {
		const last = parts.at(-1);
		if (last?.kind === kind) last.text += text;
		else parts.push({ kind, text });
		column += text.length;
	};
	const endLine = () => {
		lines.push({ number: lines.length + 1, parts });
		parts = [];
		column = 0;
	};

	let i = 0;
	for (; i < bytes.length && lines.length < max; i++) {
		const byte = bytes[i] as number;
		const char = charOf(byte, charset);
		if (char !== null) {
			push("text", char);
			continue;
		}
		const ctrl = controlOf(byte, charset);
		if (ctrl === NUL) continue;
		if (ctrl === CR || ctrl === LF) {
			if (ctrl === CR && i + 1 < bytes.length && controlOf(bytes[i + 1] as number, charset) === LF) i++;
			endLine();
		} else if (ctrl === TAB) push("text", " ".repeat(TAB_STOP - (column % TAB_STOP)));
		else push("ctrl", CTRL_MARK);
	}
	const more = i < bytes.length;
	if (!more && parts.length) endLine();
	return { lines, more };
}
