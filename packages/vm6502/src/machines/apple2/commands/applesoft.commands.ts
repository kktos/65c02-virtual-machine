// The //e's console commands (MachineConfig.commands) for its Applesoft ROM:
// - FASTMATH: its float routines in JS (the native traps "applesoft", MachineConfig.nativeTraps).
// No import of the debugger's composables: the machine config is loaded by the tests and the benches too.

import type { CommandContext, CommandDef } from "@/types/command";

const GROUP = "Apple //e";
const TRAPS = "applesoft";

const fastmathCmd: CommandDef = {
	description:
		"Applesoft's float routines (the arithmetic, the moves, FLOAT, INT, FCOMP...) in JS instead of on the 6502: the same\n" +
		"results, bit for bit, in 6 cycles a call instead of dozens to thousands. Off by default: the timing is no longer the //e's,\n" +
		"and breakpoints or the trace inside those routines don't see them. Only while the ROM is mapped (not the language card).\n" +
		"Without a parameter, whether it is on.",
	paramDef: ["name?"],
	paramHelp: "[on|off]",
	group: GROUP,
	fn: async ({ vm, params }: CommandContext) => {
		const param = params[0];
		const word =
			param && typeof param === "object" && "text" in param ? String(param.text).toUpperCase() : undefined;
		if (word !== undefined && word !== "ON" && word !== "OFF") throw new Error("Expected `on` or `off`.");
		const sets = await vm.setNativeTraps(word === undefined ? undefined : TRAPS, word === "ON");
		const on = sets.find((s) => s.name === TRAPS)?.on;
		if (on === undefined) throw new Error("Applesoft's native traps didn't load (see the console).");
		return `Fast math ${on ? "on" : "off"}`;
	},
};

export const applesoftCommands: Record<string, CommandDef> = {
	FASTMATH: fastmathCmd,
};
