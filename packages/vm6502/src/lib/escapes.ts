/**
 * The escapes of the console's strings and of the MCP's keys: \n Return (a line feed), \r, \t Tab, \e Esc,
 * \xNN the character of code NN (hex), \\ a backslash; another character after the backslash stands for itself.
 */

/** The escape whose letter is at `at` (after the backslash): the text it stands for, and where the input goes on. */
export function readEscape(input: string, at: number): { text: string; next: number } {
	const c = input[at];
	if (c === undefined) throw new Error(`Unterminated escape sequence at ${at}`);
	switch (c) {
		case "n":
			return { text: "\n", next: at + 1 };
		case "r":
			return { text: "\r", next: at + 1 };
		case "t":
			return { text: "\t", next: at + 1 };
		case "e":
			return { text: "\x1b", next: at + 1 };
		case "x": {
			const hex = input.slice(at + 1, at + 3);
			if (!/^[0-9a-fA-F]{2}$/.test(hex))
				throw new Error(`Invalid \\x escape at ${at - 1}: two hex digits expected`);
			return { text: String.fromCharCode(parseInt(hex, 16)), next: at + 3 };
		}
		default:
			return { text: c, next: at + 1 };
	}
}

/** The text with its escapes decoded; a backslash ending it stays a backslash. */
export function unescapeText(input: string): string {
	return decodeEscapes(input, false);
}

/**
 * Keys typed (the MCP's type_keys, hold_key): `\xNN` an exact key code, not a character the keyboard reads again:
 * `\x0a` is the //e's Down arrow, not a line feed taken for Return. Its character is `KEY_CODE_CHAR + NN` (a private
 * use one), turned back into NN by `keyCodeOf`; the other escapes as `unescapeText`.
 */
export function unescapeKeys(input: string): string {
	return decodeEscapes(input, true);
}

/** Where `unescapeKeys` puts a `\xNN` key code: U+E000 + NN, in the Unicode private use area. */
export const KEY_CODE_CHAR = 0xe000;

/** A key code from `unescapeKeys` (`\xNN`): NN; undefined for any other character. */
export function keyCodeOf(char: string): number | undefined {
	const code = char.codePointAt(0) as number;
	return code >= KEY_CODE_CHAR && code <= KEY_CODE_CHAR + 0xff ? code - KEY_CODE_CHAR : undefined;
}

/** The key codes from `unescapeKeys` back to their characters: for a keyboard reading characters (the PET's). */
export function keyCodesAsChars(text: string): string {
	return text.replace(/[\ue000-\ue0ff]/g, (char) => String.fromCharCode(char.charCodeAt(0) - KEY_CODE_CHAR));
}

function decodeEscapes(input: string, keys: boolean): string {
	let out = "";
	let i = 0;
	while (i < input.length) {
		const c = input[i] as string;
		if (c !== "\\" || i === input.length - 1) {
			out += c;
			i++;
			continue;
		}
		const { text, next } = readEscape(input, i + 1);
		out += keys && input[i + 1] === "x" ? String.fromCharCode(KEY_CODE_CHAR + text.charCodeAt(0)) : text;
		i = next;
	}
	return out;
}
