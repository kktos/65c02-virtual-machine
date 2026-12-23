import { StreamLanguage, type StreamParser } from "@codemirror/language";
import { COMMANDDEF_LIST } from "@/commands";

/* Words that are part of the scripting syntax but not commands of their own */
const SYNTAX_KEYWORDS = ["THEN"];

/* Plain-word command names (skips monitor forms like "`addr`:" or "A=") */
const COMMAND_NAME = /^[A-Za-z_][A-Za-z0-9_]*$/;

const commandNames = new Set(
	[...Object.keys(COMMANDDEF_LIST), ...SYNTAX_KEYWORDS]
		.filter((name) => COMMAND_NAME.test(name))
		.map((name) => name.toLowerCase()),
);
const registers = /^(a|x|y|pc|sp|p)$/i;

const routineParser: StreamParser<unknown> = {
	token(stream) {
		// Eat whitespace
		if (stream.eatSpace()) return null;

		// Comments
		if (stream.peek() === ";") {
			stream.skipToEnd();
			return "comment";
		}

		// RegExp //...//
		if (stream.match(/^\/\/.*?(\/\/|$)/)) {
			return "regexp";
		}

		// Strings "..."
		if (stream.match(/^"([^"]|\\")*"?/)) {
			return "string";
		}

		// Strings '...'
		if (stream.match(/^'([^']|\\')*'?/)) {
			return "string";
		}

		// Hex numbers ($1234)
		if (stream.match(/^\$[0-9a-fA-F]+/)) {
			return "number";
		}

		// Decimal numbers (#12)
		if (stream.match(/^#[0-9]+/)) {
			return "number";
		}

		// Directives / Pipes
		if (stream.match(/^\|>/)) {
			return "operator";
		}

		// Words
		if (stream.match(/^[a-zA-Z_.&][a-zA-Z0-9_.]*/)) {
			const word = stream.current();
			if (word === "&" || commandNames.has(word.toLowerCase())) return "keyword";
			if (registers.test(word)) return "variableName";
			return "variable";
		}

		// Operators / Punctuation
		stream.next();
		return "punctuation";
	},
};

export function shellRoutine() {
	return StreamLanguage.define(routineParser);
}
