#!/usr/bin/env node
import { readFileSync, writeFileSync } from "node:fs";
import { basename, dirname, extname, join, resolve } from "node:path";
import { parseArgs } from "node:util";
import { compileApplesoft } from "./applesoft-compiler.ts";
import { inspectApplesoft2 } from "./applesoft-inspector.ts";
import { tokenizeApplesoft } from "./applesoft-tokenizer.ts";

const usage =
	"Usage: bas2md <program.bas>\nWrite standard BASIC, fast-form BASIC, and a Markdown report beside the source.";

try {
	const { values, positionals } = parseArgs({
		allowPositionals: true,
		options: { help: { type: "boolean", short: "h" } },
	});
	if (values.help) {
		console.log(usage);
	} else {
		const [input] = positionals;
		if (positionals.length !== 1 || extname(input).toLowerCase() !== ".bas") throw new Error(usage);

		const source = resolve(process.env.INIT_CWD ?? process.cwd(), input);
		const program = tokenizeApplesoft(readFileSync(source, "utf8"));
		const fast = compileApplesoft(program.bytes, program.address);
		const report = inspectApplesoft2(fast.bytes, fast.address);
		const stem = join(dirname(source), basename(source, extname(source)));
		const hex = (address) => address.toString(16).padStart(4, "0");
		const outputs = [
			[`${stem}#fc${hex(program.address)}`, program.bytes],
			[`${stem}.fast#f1${hex(fast.address)}`, fast.bytes],
			[`${stem}.fast.md`, report],
		];
		for (const [file, contents] of outputs) {
			writeFileSync(file, contents);
			console.log(file);
		}
	}
} catch (error) {
	console.error(`bas2md: ${error.message}`);
	process.exitCode = 1;
}
