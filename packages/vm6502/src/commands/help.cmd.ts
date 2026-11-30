import { defineCommand, isParamListItemIdentifier } from "@/composables/useCommands";
import type { Command, CommandDef } from "@/types/command";
import { COMMANDDEF_LIST } from ".";
import { machineCommandDefs } from "./machine-commands";

function typedKeys<T extends object>(obj: T): (keyof T)[] {
	return Object.keys(obj) as (keyof T)[];
}

export const cmdHelp = defineCommand({
	description:
		"Lists all available commands.\n" +
		"Can search for a command (HELP search).\n" +
		"A word of 2+ letters also shows the groups it starts (HELP mem).\n" +
		"Can be filtered by group name only (HELP --group cons).",
	paramDef: ["name?|string?"],
	paramHelp: "[command|group] | --group <group>",
	options: [{ name: "group" }] as const,
	group: "Console",
	fn: ({ params, opts }) => {
		const groups: Record<string, { key: string; cmd: Command | CommandDef; aliases: string[] }[]> = {};
		const commandAliases: Record<string, string[]> = {};

		let groupFilter: string | undefined;
		let cmdFilter: string | undefined;
		let output = "";

		const parm = (
			isParamListItemIdentifier(params[0]) ? params[0].text : ((params[0] ?? "") as string)
		).toUpperCase();

		if (opts.group) {
			groupFilter = parm;
		} else cmdFilter = parm;

		// The built-in commands, and the machine's (in a group of their own: the machine's name)
		const defs = { ...machineCommandDefs(), ...COMMANDDEF_LIST };

		// First pass: find all aliases and the commands they refer to.
		typedKeys(defs).forEach((key) => {
			const cmdOrAlias = defs[key];
			if (typeof cmdOrAlias === "string") {
				if (!commandAliases[cmdOrAlias]) commandAliases[cmdOrAlias] = [];
				commandAliases[cmdOrAlias]!.push(key);
			}
		});

		typedKeys(defs)
			.sort()
			.forEach((key) => {
				const cmd = defs[key];
				// Skip aliases, they will be handled with their main command.
				if (typeof cmd === "string") return;

				const groupName = cmd.group ?? "General";
				if (!groups[groupName]) groups[groupName] = [];

				// Sort aliases alphabetically
				const aliases = commandAliases[key]?.sort() || [];
				groups[groupName]!.push({ key, cmd, aliases });
			});

		let sortedGroupNames = Object.keys(groups).sort();
		if (groupFilter)
			sortedGroupNames = sortedGroupNames.filter((name) => name.toUpperCase().startsWith(groupFilter));

		for (const groupName of sortedGroupNames) {
			let commandsInGroup = groups[groupName]!;
			commandsInGroup.sort((a, b) => a.key.localeCompare(b.key));
			// A word of 2+ letters starting a group's name shows that whole group, besides the commands it starts.
			// One letter is too short: HELP S would bring Scripting, Streams and Symbols along with STEP, SET…
			const groupMatched = cmdFilter && cmdFilter.length >= 2 && groupName.toUpperCase().startsWith(cmdFilter);
			if (cmdFilter && !groupMatched)
				commandsInGroup = commandsInGroup.filter((cmd) => cmd.key.toUpperCase().startsWith(cmdFilter));

			if (commandsInGroup.length === 0) continue;

			output += `\n## ${groupName}\n\n| Command(s) | Parameters | Description |\n|---|---|---|\n`;
			const commandHelp = commandsInGroup
				.map(({ key, cmd, aliases }) => {
					const allNames = [key, ...aliases].sort().join(", ");
					// Use paramHelp if available, otherwise fall back to parsed params.
					// Escaped either way: a bare "|" splits the markdown table cell, and "<group>" would be
					// taken as an HTML tag (then stripped by the sanitizer).
					const paramDisplay = (
						"paramHelp" in cmd && cmd.paramHelp
							? cmd.paramHelp
							: (("params" in cmd ? cmd.params : cmd.paramDef) as string[])?.join(" ") || ""
					)
						.replaceAll("|", "\\|")
						.replaceAll("<", "&lt;");
					const description = cmd.description?.replaceAll("|", "\\|").replace(/\n/g, "<br/>") || "";
					return `| ${allNames} | ${paramDisplay} | ${description} |`;
				})
				.join("\n");
			output += commandHelp;
		}

		return { content: output, format: "markdown" };
	},
});
