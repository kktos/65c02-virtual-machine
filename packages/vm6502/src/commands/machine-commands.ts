// The machine's own console commands (MachineConfig.commands): the Apple //e's TEXT, HGR…, there only while that
// machine is loaded. A built-in command always wins: a machine command with its name is left out (and the
// machine-commands test fails on it), so a script runs the same on every machine.

import type { Command } from "@/types/command";
import { buildCommandList, type CommandDefs } from "@/lib/command-list.lib";
import { COMMAND_LIST } from ".";

let machineDefs: CommandDefs = {};
let machineList: Record<string, Command> = {};

/** The names `defs` has that a built-in command or alias already has */
export function builtinClashes(defs: CommandDefs = {}): string[] {
	return Object.keys(defs).filter((name) => Object.hasOwn(COMMAND_LIST, name));
}

/**
 * The commands of the machine just loaded, in place of the previous machine's. Returns the names left out: a
 * built-in command has them.
 */
export function setMachineCommands(defs: CommandDefs = {}): string[] {
	const clashes = builtinClashes(defs);
	machineDefs = Object.fromEntries(Object.entries(defs).filter(([name]) => !clashes.includes(name)));
	machineList = buildCommandList(machineDefs);
	return clashes;
}

/** The machine's commands and aliases, as defined (for HELP) */
export function machineCommandDefs(): CommandDefs {
	return machineDefs;
}

/** The command of that name (upper case): a built-in one, or the machine's */
export function findCommand(name: string): Command | undefined {
	if (Object.hasOwn(COMMAND_LIST, name)) return COMMAND_LIST[name];
	return Object.hasOwn(machineList, name) ? machineList[name] : undefined;
}
