import {
	DATA_RECORD,
	FAST,
	FAST_KEYWORDS,
	fastToken,
	HEADER_SIZE,
	MAGIC,
	TOKEN_BASE,
	VarClass,
} from "./applesoft-compiler.ts";
const DATA = fastToken("DATA");
const GOTO = fastToken("GOTO");
const GOSUB = fastToken("GOSUB");
const ON = fastToken("ON");
const RUN = fastToken("RUN");
const AMPERSAND = fastToken("&");
const REM = fastToken("REM");
const COLON = 0x3a;
const COMMA = 0x2c;
const QUOTE = 0x22;
const CLASS_NAMES = ["REAL", "INT", "STR", "REAL array", "INT array", "STR array", "FN"];
const NAME_SUFFIXES = ["", "%", "$", "", "%", "$", ""];
const DECLARATION_END = 0xff;

const hex = (n: number, width = 4) => n.toString(16).toUpperCase().padStart(width, "0");
const address = (n: number) => `$${hex(n)}`;
const word = (bytes: Uint8Array, at: number) => bytes[at] | (bytes[at + 1] << 8);
const byteText = (bytes: Uint8Array) => String.fromCharCode(...bytes);
const literal = (bytes: Uint8Array) =>
	JSON.stringify(byteText(bytes)).replace(/[\x7f-\x9f]/g, (c) => `\\x${hex(c.charCodeAt(0), 2)}`);

function code(text: string): string {
	const fence = "`".repeat(1 + Math.max(0, ...Array.from(text.matchAll(/`+/g), (match) => match[0].length)));
	return `${fence} ${text.replaceAll("|", "\\|")} ${fence}`;
}

function table(columns: string[], rows: string[][]): string {
	return [columns, columns.map(() => "---"), ...rows].map((row) => `| ${row.join(" | ")} |`).join("\n");
}

function requireFormat(valid: boolean, message: string): asserts valid {
	if (!valid) throw new Error(message);
}

function unpackReal(bytes: Uint8Array, at: number): number {
	const exponent = bytes[at];
	if (exponent === 0) return 0;
	const sign = bytes[at + 1] & 0x80 ? -1 : 1;
	const fraction = (bytes[at + 1] & 0x7f) * 0x1000000 + bytes[at + 2] * 0x10000 + bytes[at + 3] * 0x100 + bytes[at + 4];
	return sign * (1 + fraction / 0x80000000) * 2 ** (exponent - 0x81);
}

type Line = { at: number; end: number; next: number; number: number };
type DataStatement = { line: number; token: number };

export function inspectApplesoft2(bytes: Uint8Array, loadAddress?: number): string {
	requireFormat(bytes.length >= HEADER_SIZE, "truncated Applesoft2 header");
	requireFormat(
		bytes[0] === MAGIC[0] && bytes[1] === MAGIC[1],
		`expected Applesoft2 fast-form magic/version ${MAGIC.map((byte) => hex(byte, 2)).join(" ")}`,
	);
	const endAddress = word(bytes, 15);
	const base = loadAddress ?? endAddress - bytes.length;
	requireFormat(
		Number.isInteger(base) && base >= 0 && base + bytes.length === endAddress,
		"program end does not match file size and load address",
	);

	const firstLine = word(bytes, 2);
	const dataAt = word(bytes, 4) - base;
	const namesAt = word(bytes, 6) - base;
	const linesAt = firstLine === 0 ? bytes.length : firstLine - base;
	requireFormat(
		namesAt === HEADER_SIZE && dataAt > namesAt && linesAt >= dataAt + 2 && linesAt <= bytes.length,
		"invalid section addresses in header",
	);

	const location = (at: number) => [code(address(at)), code(address(base + at))];
	const raw = (at: number, end: number) => code(Array.from(bytes.subarray(at, end), (byte) => hex(byte, 2)).join(" "));
	const fieldColumns = ["File offset", "Address", "Bytes", "Field", "Value"];
	const row = (at: number, size: number, field: string, value: string) => [
		...location(at),
		raw(at, at + size),
		field,
		value,
	];
	const variables = new Map<string, string>();
	const classCounts = CLASS_NAMES.map(() => 0);
	const declarations: string[][] = [];
	for (let at = namesAt; at < dataAt; at += 4) {
		const cls = bytes[at];
		if (cls === DECLARATION_END) {
			requireFormat(at + 1 === dataAt, "unexpected bytes after variable declaration terminator");
			declarations.push(row(at, 1, "Terminator", code("$FF")));
			break;
		}
		requireFormat(at + 4 < dataAt && cls < CLASS_NAMES.length, `invalid variable declaration at ${address(base + at)}`);
		const name = byteText(bytes.subarray(at + 1, at + (bytes[at + 2] === 0 ? 2 : 3))) + NAME_SUFFIXES[cls];
		const slot = bytes[at + 3];
		variables.set(`${cls}:${slot}`, name);
		classCounts[cls]++;
		declarations.push(row(at, 4, CLASS_NAMES[cls], `${code(name)}, slot ${slot}`));
	}

	const header = [
		row(0, 2, "Magic / version", `${code(`$${hex(bytes[0], 2)}`)} / ${bytes[1]}`),
		row(2, 2, "First line", code(address(firstLine))),
		row(4, 2, "DATA table", code(address(base + dataAt))),
		row(6, 2, "Variable declaration table", code(address(base + namesAt))),
		...CLASS_NAMES.map((name, i) => {
			const count = bytes[8 + i];
			const value = count === 0 && classCounts[i] === 256 ? "0 (256 declarations)" : String(count);
			return row(8 + i, 1, `${name} slots`, value);
		}),
		row(15, 2, "Program end (exclusive)", code(address(endAddress))),
	];

	const lines: Line[] = [];
	for (let at = linesAt; at < bytes.length;) {
		requireFormat(at + 5 <= bytes.length, `truncated line at ${address(base + at)}`);
		const next = word(bytes, at);
		const end = next === 0 ? bytes.length : next - base;
		const number = word(bytes, at + 2);
		requireFormat(
			end >= at + 5 && end <= bytes.length && (next === 0 || end < bytes.length),
			`invalid next-line link on line ${number}`,
		);
		requireFormat(bytes[end - 1] === 0, `missing terminator on line ${number}`);
		lines.push({ at, end, next, number });
		at = end;
	}
	requireFormat(firstLine === 0 || lines.length > 0, "missing first line");

	const lineNumbers = new Map(lines.map(({ at, number }) => [base + at, number]));
	const dataStatements = new Map<number, DataStatement>();
	const variable = (cls: number, slot: number) => {
		const name = variables.get(`${cls}:${slot}`);
		return `${CLASS_NAMES[cls] ?? `class ${cls}`} slot ${slot}${name === undefined ? "" : ` (${code(name)})`}`;
	};
	const lineSections = lines.map(({ at, end, next, number }) => {
		const rows = [
			row(at, 2, "Next line", next === 0 ? `${code("$0000")} (last line)` : code(address(next))),
			row(at + 2, 2, "Line number", String(number)),
		];
		const limit = end - 1;
		let cursor = at + 4;
		let onList = false;
		const take = (size: number) => {
			const start = cursor;
			cursor += size;
			requireFormat(cursor <= limit, `truncated token on line ${number} at ${address(base + start)}`);
			return start;
		};
		const readTarget = () => {
			const start = take(4);
			const destination = word(bytes, start);
			const target = word(bytes, start + 2);
			rows.push(
				row(
					start,
					4,
					"Line target",
					`Line ${target} → ${code(address(destination))}${destination === 0 ? " (unresolved)" : ""}`,
				),
			);
		};
		if (bytes[cursor] === 0 && bytes[cursor + 1] === REM)
			rows.push(row(take(1), 1, "Comment line (the runtime skips it)", code("$00")));
		while (cursor < limit) {
			const start = take(1);
			const marker = bytes[start];
			const keyword = FAST_KEYWORDS[marker - TOKEN_BASE];
			if (marker === DATA) {
				const end = word(bytes, take(2)) - base;
				requireFormat(end > cursor && end <= limit, `invalid DATA end on line ${number}`);
				dataStatements.set(base + cursor, { line: number, token: base + start });
				rows.push(row(start, 3, "DATA", `Ends at ${code(address(base + end))}`));
				for (;;) {
					requireFormat(cursor < end, `missing DATA terminator on line ${number}`);
					const item = take(1);
					const kind = bytes[item];
					if (kind === DATA_RECORD.END) {
						requireFormat(cursor === end, `unexpected bytes after DATA on line ${number}`);
						rows.push(row(item, 1, "DATA terminator", code("$00")));
						break;
					}
					let value: string;
					switch (kind) {
						case DATA_RECORD.EMPTY:
							value = "Empty field";
							break;
						case DATA_RECORD.BYTE:
							value = String(bytes[take(1)]);
							break;
						case DATA_RECORD.REAL:
							value = String(unpackReal(bytes, take(6)));
							break;
						case DATA_RECORD.TEXT:
						case DATA_RECORD.STRING:
						case DATA_RECORD.OVERFLOW:
						case DATA_RECORD.INVALID: {
							const length = bytes[take(1)];
							const payload = take(length);
							const text = code(literal(bytes.subarray(payload, cursor)));
							value =
								kind === DATA_RECORD.OVERFLOW
									? `Numeric overflow, ${text}`
									: kind === DATA_RECORD.INVALID
										? `Invalid field, ${text}`
										: text;
							break;
						}
						default:
							throw new Error(`invalid DATA item type on line ${number}`);
					}
					requireFormat(cursor < end, `missing DATA terminator on line ${number}`);
					rows.push(row(item, cursor - item, "DATA item", value));
				}
			} else if (marker === FAST.STRING) {
				const length = bytes[take(1)];
				const payload = take(length);
				const value = literal(bytes.subarray(payload, cursor));
				rows.push(row(start, cursor - start, "String literal", `${length} bytes, ${code(value)}`));
			} else if (marker === FAST.INT8 || marker === FAST.HEX8) {
				const value = bytes[take(1)];
				rows.push(row(start, 2, "8-bit integer", marker === FAST.HEX8 ? code(`$${hex(value, 1)}`) : String(value)));
			} else if (marker === FAST.INT16 || marker === FAST.HEX16) {
				const value = word(bytes, take(2));
				rows.push(row(start, 3, "16-bit integer", marker === FAST.HEX16 ? code(`$${hex(value, 1)}`) : String(value)));
			} else if (marker === FAST.REAL) {
				const value = unpackReal(bytes, take(5));
				rows.push(row(start, 6, "Applesoft real", String(value)));
			} else if (marker >= FAST.VAR[0] && marker <= FAST.ARRAY[2]) {
				rows.push(row(start, 2, "Variable reference", variable(marker - FAST.VAR[0], bytes[take(1)])));
			} else if (marker === FAST.FN || marker === FAST.ESCAPE) {
				const cls = marker === FAST.FN ? VarClass.Fn : bytes[take(1)];
				const slot = marker === FAST.FN ? bytes[take(1)] : word(bytes, take(2));
				rows.push(
					row(
						start,
						cursor - start,
						marker === FAST.FN ? "Function reference" : "Extended slot reference",
						variable(cls, slot),
					),
				);
			} else if (keyword !== undefined) {
				rows.push(row(start, 1, "Keyword", code(keyword)));
				if (marker === ON) onList = true;
				if (marker === GOTO || marker === GOSUB) {
					readTarget();
					while (onList && cursor < limit && bytes[cursor] === COMMA) {
						rows.push(row(take(1), 1, "Separator", code(",")));
						readTarget();
					}
				} else if (marker === RUN && cursor + 4 <= limit) {
					// RUN has no operand marker. A resolved address or a zero word distinguishes its target from a colon.
					const destination = word(bytes, cursor);
					if (bytes[cursor] !== COLON || lineNumbers.get(destination) === word(bytes, cursor + 2)) readTarget();
				} else if (marker === REM) {
					const text = cursor;
					cursor = limit;
					if (cursor > text)
						rows.push(row(text, cursor - text, "Comment text", code(literal(bytes.subarray(text, cursor)))));
				} else if (marker === AMPERSAND) {
					const payload = cursor;
					let quoted = false;
					while (cursor < limit && (bytes[cursor] !== COLON || quoted)) {
						if (bytes[cursor] === QUOTE) quoted = !quoted;
						cursor++;
					}
					if (cursor > payload)
						rows.push(row(payload, cursor - payload, "Ampersand arguments (original tokens)", "See bytes"));
				}
			} else if (marker === COLON) {
				onList = false;
				rows.push(row(start, 1, "Statement separator", code(":")));
			} else {
				requireFormat(marker !== 0, `unexpected terminator on line ${number} at ${address(base + start)}`);
				rows.push(
					row(
						start,
						1,
						marker < TOKEN_BASE ? "Character" : "Unknown token",
						code(literal(bytes.subarray(start, cursor))),
					),
				);
			}
		}
		rows.push(row(limit, 1, "Line terminator", code("$00")));
		return `### Line ${number}\n\n${table(fieldColumns, rows)}`;
	});

	const dataRows: string[][] = [];
	const entrySize = 4;
	for (let at = dataAt; ; at += entrySize) {
		requireFormat(at + 2 <= linesAt, "truncated DATA table entry");
		const pointer = word(bytes, at);
		if (pointer === 0) {
			requireFormat(at + 2 === linesAt, "unexpected bytes after DATA table terminator");
			requireFormat(dataRows.length === dataStatements.size, "missing DATA table entry");
			dataRows.push(row(at, 2, "Terminator", code("$0000")));
			break;
		}
		requireFormat(at + entrySize < linesAt, "missing DATA table terminator");
		const statement = dataStatements.get(pointer);
		const line = word(bytes, at + 2);
		requireFormat(
			statement !== undefined && statement.line === line,
			`invalid DATA table entry at ${address(base + at)}`,
		);
		dataRows.push(
			row(
				at,
				entrySize,
				"DATA pointer",
				`${code(address(pointer))} (file offset ${code(address(pointer - base))}), line ${line}, token at ${code(address(statement.token))}`,
			),
		);
	}

	return (
		[
			"# Applesoft2 fast-form program",
			`Load address ${code(address(base))} · ${bytes.length} bytes · ${lines.length} lines · ${dataStatements.size} DATA statements`,
			"## Header",
			table(fieldColumns, header),
			"## Variable declarations",
			table(fieldColumns, declarations),
			"## DATA table",
			table(fieldColumns, dataRows),
			"## Lines",
			...(lineSections.length ? lineSections : ["No program lines."]),
		].join("\n\n") + "\n"
	);
}
