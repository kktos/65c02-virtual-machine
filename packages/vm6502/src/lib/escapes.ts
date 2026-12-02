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
		out += text;
		i = next;
	}
	return out;
}
