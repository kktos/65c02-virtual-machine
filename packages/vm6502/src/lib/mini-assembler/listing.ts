// A listing assembled without the VM (the console's ASM needs it for its expressions): firmware written as source,
// a card's ROM. The expressions: numbers ($hex, %binary, decimal), symbols (the given ones, the listing's labels and
// EQUs, `:local` ones in their scope), the byte operators `<` `>` in front, `+` and `-` between.

import { assemble } from "./mini-assembler";

const byteOf = (value: number, shift: number) => (Number.isNaN(value) ? NaN : (value >> shift) & 0xff);

/** An expression's value, NaN for a symbol not defined yet (pass 1) */
function evaluate(expr: string, lookup: (name: string) => number | undefined): number {
	const tokens = expr.match(/\$[0-9a-f]+|%[01]+|\d+|:?[a-z_][a-z0-9_]*|[-+<>]/gi) ?? [];
	if (tokens.join("") !== expr.replace(/\s+/g, "")) throw new Error(`Bad expression: ${expr}`);
	let i = 0;
	const term = (): number => {
		const token = tokens[i++];
		if (token === undefined) throw new Error(`Bad expression: ${expr}`);
		// NaN kept: `& 0xff` would make it 0
		if (token === "<") return byteOf(term(), 0);
		if (token === ">") return byteOf(term(), 8);
		if (token.startsWith("$")) return parseInt(token.slice(1), 16);
		if (token.startsWith("%")) return parseInt(token.slice(1), 2);
		if (/^\d/.test(token)) return parseInt(token, 10);
		return lookup(token.toUpperCase()) ?? NaN;
	};
	let value = term();
	while (i < tokens.length) {
		const op = tokens[i++];
		const right = term();
		if (op === "+") value += right;
		else if (op === "-") value -= right;
		else throw new Error(`Bad expression: ${expr}`);
	}
	return value;
}

/**
 * `text` assembled at `origin`, `symbols` known from the start: its bytes, from `origin` to the last one written. An
 * error throws, its line said.
 */
export function assembleListing(origin: number, text: string, symbols: Record<string, number> = {}): Uint8Array {
	const globals = new Map(Object.entries(symbols).map(([name, value]) => [name.toUpperCase(), value]));
	const locals = new Map<string, number>();
	const result = assemble(origin, text, {
		parseExpressions: (expr, scope) =>
			expr
				.split(",")
				.map((item) =>
					evaluate(item.trim(), (name) =>
						name.startsWith(":") ? locals.get(`${scope.toUpperCase()}${name}`) : globals.get(name),
					),
				),
		defineSymbol: (name, value, isLocal, scope) => {
			if (isLocal) locals.set(`${scope.toUpperCase()}${name.toUpperCase()}`, value);
			else globals.set(name.toUpperCase(), value);
		},
	});
	if (typeof result === "string") throw new Error(result);
	const end = Math.max(origin, ...result.segments.map(({ address, bytes }) => address + bytes.length));
	const out = new Uint8Array(end - origin);
	for (const { address, bytes } of result.segments) out.set(bytes, address - origin);
	return out;
}
