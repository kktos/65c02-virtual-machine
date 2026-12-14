#!/usr/bin/env node
import { readFileSync, writeFileSync } from "node:fs";
import { parseArgs } from "node:util";
import { inspectApplesoft2 } from "./applesoft-inspector.ts";

const usage = `Usage: tok2md <program.fast> [--address ADDR] [--out FILE]

Inspect an Applesoft2 fast-form binary and write a Markdown report.
--address ADDR  Load address in decimal, 0x hex, or $ hex. Defaults to the address inferred from the header and file size.
--out FILE      Write to a file. Defaults to standard output.`;

try {
	const { values, positionals } = parseArgs({
		allowPositionals: true,
		options: {
			address: { type: "string" },
			out: { type: "string" },
			help: { type: "boolean", short: "h" },
		},
	});
	if (values.help) {
		console.log(usage);
	} else {
		if (positionals.length !== 1) throw new Error(usage);
		const supplied = values.address;
		const address = supplied === undefined ? undefined : Number(supplied.replace(/^\$/, "0x"));
		if (
			address !== undefined &&
			(!supplied.trim() || !Number.isInteger(address) || address < 0 || address > 0xffff)
		) {
			throw new Error(`invalid load address ${supplied}`);
		}
		const output = inspectApplesoft2(readFileSync(positionals[0]), address);
		if (values.out === undefined) process.stdout.write(output);
		else writeFileSync(values.out, output);
	}
} catch (error) {
	console.error(`tok2md: ${error.message}`);
	process.exitCode = 1;
}
