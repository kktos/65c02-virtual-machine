#!/usr/bin/env node
// An Applesoft listing (.bas) to the tokenized program the //e holds in memory, to put on a disk or into memory
// without typing it at the prompt (the tokenizer is applesoft-tokenizer.ts).
//
//   pnpm bas2tok <file.bas> [--out FILE] [--address ADDR] [--fast [--fast-address ADDR]]
//
// Both formats default to $0801. Addresses accept decimal, 0x hex, or $ hex.
//   --out FILE           standard tokenized BASIC (default: <name>#fc<addr> beside the listing, ProDOS type $FC BAS)
//   --address ADDR       load address for standard tokenized BASIC
//   --fast               also write <name>.fast#f1<addr> (ProDOS type $F1), for ASOFT2.SYSTEM's `RUN "NAME.FAST"`
//   --fast-address ADDR  load address for the fast form
//
// Indented, unnumbered rows after REM continue the comment. The tokenizer stores a CR before each continuation.
// Use the Applesoft2 fast form for comments that extend a numbered line beyond the ROM line length limit.
//
// Into the running emulator (MCP load_binary at the address), then set the pointers it prints: TXTTAB $67,
// VARTAB $69, ARYTAB $6B, STREND $6D, PRGEND $AF (little-endian words): RUN / LIST / SAVE then work.
import { readFileSync, writeFileSync } from "node:fs";
import path from "node:path";
import { parseArgs } from "node:util";
import { CompileError, compileApplesoft } from "./applesoft-compiler.ts";
import { ApplesoftSyntaxError, tokenizeApplesoft } from "./applesoft-tokenizer.ts";

const { values: opt, positionals } = parseArgs({
	allowPositionals: true,
	options: {
		out: { type: "string" },
		address: { type: "string" },
		fast: { type: "boolean" },
		"fast-address": { type: "string" },
		help: { type: "boolean", short: "h" },
	},
});

const fail = (message) => {
	console.error(`bas2tok: ${message}`);
	process.exit(1);
};

if (opt.help || positionals.length !== 1) {
	const text = readFileSync(import.meta.filename, "utf8");
	console.log(
		text
			.split("\n")
			.filter((l) => l.startsWith("//"))
			.map((l) => l.slice(3))
			.join("\n"),
	);
	process.exit(opt.help ? 0 : 1);
}

const input = positionals[0];
const parseAddress = (value) => {
	if (value === undefined) return undefined;
	const address = Number(value.replace(/^\$/, "0x"));
	if (!value.trim() || !Number.isInteger(address) || address < 0 || address > 0xffff) fail(`bad address ${value}`);
	return address;
};

const standardAddress = parseAddress(opt.address);
const fastAddress = opt.fast ? parseAddress(opt["fast-address"]) : undefined;
let program;
try {
	program = tokenizeApplesoft(readFileSync(input, "utf8"), standardAddress);
} catch (e) {
	if (e instanceof ApplesoftSyntaxError) fail(`${input}: ${e.message}`);
	throw e;
}

const addressSuffix = (n) => n.toString(16).padStart(4, "0");
const hex = (n) => `$${addressSuffix(n).toUpperCase()}`;
const base = path.basename(input).replace(/\.[^.]*$/, "");
const { address } = program;
const out = opt.out ?? path.join(path.dirname(input), `${base}#fc${addressSuffix(address)}`);
writeFileSync(out, program.bytes);
console.log(`${out}: ${program.lines} lines, ${program.bytes.length} bytes, ${hex(address)}-${hex(program.end - 1)}`);
console.log(`pointers: TXTTAB ${hex(address)}, VARTAB = ARYTAB = STREND = PRGEND = ${hex(program.end)}`);

if (opt.fast) {
	let fast;
	try {
		fast = compileApplesoft(program.bytes, address, fastAddress);
	} catch (e) {
		if (e instanceof CompileError) fail(`${input}: ${e.message}`);
		throw e;
	}
	const fastOut = path.join(path.dirname(input), `${base}.fast#f1${addressSuffix(fast.address)}`);
	writeFileSync(fastOut, fast.bytes);
	console.log(
		`${fastOut}: ${fast.bytes.length} bytes, ${hex(fast.address)}-${hex(fast.address + fast.bytes.length - 1)}`,
	);
	const [real, int, str, aReal, aInt, aStr, fn] = fast.slots;
	console.log(
		`slots: REAL ${real}, INT ${int}, STR ${str}, arrays ${aReal}/${aInt}/${aStr}, FN ${fn}; ${fast.dataItems} DATA`,
	);
}
