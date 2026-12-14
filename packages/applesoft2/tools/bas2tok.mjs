#!/usr/bin/env node
// An Applesoft listing (.bas) to the tokenized program the //e holds in memory, to put on a disk or into memory
// without typing it at the prompt (the tokenizer is applesoft-tokenizer.ts).
//
//   pnpm bas2tok <file.bas> [--out FILE] [--address ADDR] [--fast [--fast-address ADDR]]
//
//   --out FILE      the bytes (default: <name>#fc0801 beside the listing: CiderPress's name, ProDOS type $FC BAS, load $0801)
//   --address ADDR  where the program sits (default $0801, TXTTAB: the lines' links depend on it)
//   --fast          also the Applesoft2 fast form (docs/APPLESOFT2.md) into <name>.fast#06<addr> (ProDOS type $06
//                   BIN, aux type = its address: what ASOFT2.SYSTEM's `RUN "NAME.FAST"` loads, between $0801 and $7FFF),
//                   from the standard form's bytes: the reference output for the runtime's tests
//   --fast-address ADDR  where the fast form sits (default: the standard form's end, VARTAB)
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
const address = opt.address ? Number(opt.address.replace(/^\$/, "0x")) : 0x0801;
if (!Number.isInteger(address) || address < 0 || address > 0xffff) fail(`bad address ${opt.address}`);

let program;
try {
	program = tokenizeApplesoft(readFileSync(input, "utf8"), address);
} catch (e) {
	if (e instanceof ApplesoftSyntaxError) fail(`${input}: ${e.message}`);
	throw e;
}

const hex = (n) => `$${n.toString(16).toUpperCase().padStart(4, "0")}`;
const base = path.basename(input).replace(/\.[^.]*$/, "");
const out = opt.out ?? path.join(path.dirname(input), `${base}#fc${address.toString(16).padStart(4, "0")}`);
writeFileSync(out, program.bytes);
console.log(`${out}: ${program.lines} lines, ${program.bytes.length} bytes, ${hex(address)}-${hex(program.end - 1)}`);
console.log(`pointers: TXTTAB ${hex(address)}, VARTAB = ARYTAB = STREND = PRGEND = ${hex(program.end)}`);

if (opt.fast) {
	const fastAddress = opt["fast-address"] ? Number(opt["fast-address"].replace(/^\$/, "0x")) : program.end;
	if (!Number.isInteger(fastAddress) || fastAddress < 0 || fastAddress > 0xffff)
		fail(`bad address ${opt["fast-address"]}`);
	let fast;
	try {
		fast = compileApplesoft(program.bytes, address, fastAddress);
	} catch (e) {
		if (e instanceof CompileError) fail(`${input}: ${e.message}`);
		throw e;
	}
	const fastOut = path.join(path.dirname(input), `${base}.fast#06${fastAddress.toString(16).padStart(4, "0")}`);
	writeFileSync(fastOut, fast.bytes);
	console.log(
		`${fastOut}: ${fast.bytes.length} bytes, ${hex(fastAddress)}-${hex(fastAddress + fast.bytes.length - 1)}`,
	);
	const [real, int, str, aReal, aInt, aStr, fn] = fast.slots;
	console.log(
		`slots: REAL ${real}, INT ${int}, STR ${str}, arrays ${aReal}/${aInt}/${aStr}, FN ${fn}; ${fast.dataItems} DATA`,
	);
}
