import type { Command, CommandDef } from "@/types/command";
import { parseParamList } from "./param-compiler.lib";

/** Console commands by name: a command, or an alias (the name of another command of the same list) */
export type CommandDefs = Record<string, Command | CommandDef | string>;

/** The commands of `defs`, their params parsed; an alias is the command it names */
export function buildCommandList(defs: CommandDefs): Record<string, Command> {
	const list: Record<string, Command> = {};

	for (const [k, v] of Object.entries(defs)) {
		if (typeof v !== "object") continue;
		// Already parsed (defineCommand)
		if ("paramDef" in v && v.paramDef && typeof v.paramDef[0] !== "string") {
			list[k] = v as Command;
			continue;
		}
		try {
			const allParams = (v as CommandDef).paramDef ?? [];
			list[k] = { ...(v as CommandDef), paramDef: parseParamList(allParams), params: allParams };
		} catch (e) {
			throw new Error(`Parsing parameters for command '${k}' failed: ${e}`);
		}
	}
	for (const [k, v] of Object.entries(defs)) {
		if (typeof v !== "string") continue;
		if (typeof list[v] !== "object" || !list[v]) throw new Error(`No command found for alias '${v}'.`);
		list[k] = list[v];
	}

	return list;
}
