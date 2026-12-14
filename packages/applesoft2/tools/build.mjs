import { spawnSync } from "node:child_process";
import { existsSync, mkdirSync, readFileSync, renameSync, rmdirSync, writeFileSync } from "node:fs";
import fastFormat from "../fast-format.json" with { type: "json" };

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
	const result = spawnSync("tsasm", ["asoft2.yaml", "-D", `BUILD_SUBVERSION=${subversion}`], {
		cwd: project,
		stdio: "inherit",
	});

	if (result.error) throw result.error;
	if (result.status === 0) {
		writeFileSync(pending, JSON.stringify({ version, subversion }) + "\n");
		renameSync(pending, state);
	} else {
		process.exitCode = result.status ?? 1;
	}
} finally {
	rmdirSync(lock);
}
