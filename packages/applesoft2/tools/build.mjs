import { spawnSync } from "node:child_process";
import { existsSync, mkdirSync, readFileSync, renameSync, rmdirSync, writeFileSync } from "node:fs";
import { parseArgs } from "node:util";
import fastFormat from "../fast-format.json" with { type: "json" };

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
	for (const args of [
		["asoft2.yaml", ...defines],
		["shell-basic.yaml", ...defines],
		["shell-echo.yaml"],
		["shell-catalog.yaml"],
	]) {
		const result = spawnSync("tsasm", args, { cwd: project, stdio: "inherit" });
		if (result.error) throw result.error;
		if (result.status !== 0) {
			process.exitCode = result.status ?? 1;
			break;
		}
	}
	if (!process.exitCode) {
		writeFileSync(pending, JSON.stringify({ version, subversion }) + "\n");
		renameSync(pending, state);
	}
} finally {
	rmdirSync(lock);
}
