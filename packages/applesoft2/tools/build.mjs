import { spawnSync } from "node:child_process";
import { existsSync, mkdirSync, readFileSync, renameSync, rmdirSync, writeFileSync } from "node:fs";
import { parseArgs } from "node:util";
import fastFormat from "../src/shell/commands/basic/runtime/core/fast-format.json" with { type: "json" };

const { values } = parseArgs({ options: { hardware: { type: "boolean", default: false } } });
const { version } = fastFormat;
const project = new URL("../", import.meta.url);
const build = new URL("build/", project);
const lock = new URL(".version.lock", build);
const state = new URL(".version.json", build);
const pending = new URL(".version.tmp", build);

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
	// ASOFT2.SYSTEM and the BASIC command are assembled apart and take each other's addresses from symbol files
	// (tools/basic-link.mjs). Moving an address does not move code, so ASOFT2.SYSTEM is built again only if BASIC's moved.
	const exports = "build/basic.exports.asm";
	const exported = () => (existsSync(new URL(exports, project)) ? readFileSync(new URL(exports, project), "utf8") : "");
	const ok =
		(existsSync(new URL(exports, project)) || link("placeholder", "-", exports)) &&
		tsasm("src/system/asoft2.yaml", ...defines) &&
		link("imports", "build/asoft2.sym", "build/asoft2.imports.asm") &&
		tsasm("src/shell/commands/basic/basic.yaml", ...defines) &&
		(() => {
			const before = exported();
			return (
				link("exports", "build/basic.sym", exports) &&
				(before === exported() || tsasm("src/system/asoft2.yaml", ...defines))
			);
		})() &&
		link("imports", "build/asoft2.sym", "build/binload.imports.asm", "src/shell/commands/binload/binload.asm") &&
		tsasm("src/shell/commands/binload/binload.yaml") &&
		tsasm("src/shell/commands/binload/binload.yaml", "-D", "RUN_BINARY=1") &&
		tsasm("src/shell/commands/echo/echo.yaml") &&
		tsasm("src/shell/commands/catalog/catalog.yaml") &&
		tsasm("src/shell/commands/md/md.yaml") &&
		link("imports", "build/asoft2.sym", "build/alias.imports.asm", "src/shell/commands/alias/alias.asm") &&
		tsasm("src/shell/commands/alias/alias.yaml");
	if (!ok) process.exitCode = 1;
	if (!process.exitCode) {
		writeFileSync(pending, JSON.stringify({ version, subversion }) + "\n");
		renameSync(pending, state);
	}
} finally {
	rmdirSync(lock);
}
