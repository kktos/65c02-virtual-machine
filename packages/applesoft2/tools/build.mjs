import { spawnSync } from "node:child_process";
import { existsSync, mkdirSync, readFileSync, renameSync, rmdirSync, writeFileSync } from "node:fs";
import { parseArgs } from "node:util";
import fastFormat from "../src/lib/fast-form/fast-format.json" with { type: "json" };

const { values } = parseArgs({ options: { hardware: { type: "boolean", default: false } } });
const { version } = fastFormat;
const project = new URL("../", import.meta.url);
const build = new URL("build/", project);
const lock = new URL(".version.lock", build);
const state = new URL(".version.json", build);
const pending = new URL(".version.tmp", build);
const vm = new URL("../vm6502/", project);
const publicSymbols = new URL("public/applesoft2/", vm);

const publishSymbols = () => {
	const manifest = { applesoft2: "applesoft2.sym", asoft2: "asoft2.sym", basic: "basic.sym" };
	const system = readFileSync(new URL(manifest.asoft2, build), "utf8");
	const basic = readFileSync(new URL(manifest.basic, build), "utf8");
	// Scope the overlapping language-card addresses for the VM's debugger.
	const sidecar = [
		system.replace(/^REGIONS:(?=\r?$)/m, "REGIONS [scope=lc_bank2]:"),
		basic
			.replace(/^RUNTIME:(?=\r?$)/m, "RUNTIME [scope=lc_bank1]:")
			.replace(/^LISTER:(?=\r?$)/m, "LISTER [scope=lc_bank2]:"),
	].join("\n");

	mkdirSync(publicSymbols, { recursive: true });
	for (const [name, text] of [
		[manifest.asoft2, system],
		[manifest.basic, basic],
		[manifest.applesoft2, sidecar],
		["symbols.json", `${JSON.stringify(manifest, null, 2)}\n`],
	]) {
		const staged = new URL(`${name}.tmp`, build);
		writeFileSync(staged, text);
		renameSync(staged, new URL(name, publicSymbols));
	}
};

mkdirSync(build, { recursive: true });
mkdirSync(lock);
try {
	const previous = existsSync(state) ? JSON.parse(readFileSync(state, "utf8")) : undefined;
	const subversion = previous?.version === version ? previous.subversion + 1 : 0;
	const defines = ["-D", `BUILD_SUBVERSION=${subversion}`, "-D", `VM_MEMORY_MAP=${values.hardware ? 0 : 1}`];
	const tsasm = (...args) => {
		const result = spawnSync("tsasm", args, { cwd: project, stdio: "inherit" });
		if (result.error) throw result.error;
		return result.status === 0;
	};
	const link = (...args) =>
		spawnSync("node", ["tools/basic-link.mjs", ...args], { cwd: project, stdio: "inherit" }).status === 0;
	// Disk commands import resident addresses from the system's symbol file.
	const ok =
		tsasm("src/system/asoft2.yaml", ...defines) &&
		link("imports", "build/asoft2.sym", "build/asoft2.imports.asm") &&
		tsasm("src/shell/commands/basic/basic.yaml", ...defines) &&
		link("imports", "build/asoft2.sym", "build/binload.imports.asm", "src/shell/commands/binload/binload.asm") &&
		tsasm("src/shell/commands/binload/binload.yaml") &&
		tsasm("src/shell/commands/binload/binload.yaml", "-D", "RUN_BINARY=1") &&
		tsasm("src/shell/commands/echo/echo.yaml") &&
		tsasm("src/shell/commands/catalog/catalog.yaml") &&
		tsasm("src/shell/commands/md/md.yaml") &&
		tsasm("src/shell/commands/cols/cols.yaml") &&
		tsasm("src/shell/commands/mem/mem.yaml") &&
		tsasm("src/shell/commands/type/type.yaml") &&
		tsasm("src/shell/commands/mon/mon.yaml") &&
		tsasm("src/shell/commands/edit/edit.yaml") &&
		link("imports", "build/asoft2.sym", "build/alias.imports.asm", "src/shell/commands/alias/alias.asm") &&
		tsasm("src/shell/commands/alias/alias.yaml");
	if (!ok) process.exitCode = 1;
	if (!process.exitCode) {
		writeFileSync(pending, JSON.stringify({ version, subversion }) + "\n");
		renameSync(pending, state);
		if (!values.hardware && existsSync(new URL("vite.config.ts", vm))) publishSymbols();
	}
} finally {
	rmdirSync(lock);
}
