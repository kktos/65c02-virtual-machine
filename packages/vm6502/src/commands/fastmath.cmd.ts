import { defineCommand } from "@/composables/useCommands";
import type { CommandContext, ParamListItemIdentifier } from "@/types/command";

export const fastmathCmd = defineCommand({
	description:
		"Applesoft's float routines (the arithmetic, the moves, FLOAT, INT, FCOMP...) in JS instead of on the 6502: the same\n" +
		"results, bit for bit, in 6 cycles a call instead of dozens to thousands. Off by default: the timing is no longer the //e's,\n" +
		"and breakpoints or the trace inside those routines don't see them. Only while the ROM is mapped (not the language card).",
	paramDef: ["name?"],
	paramHelp: "[ON|OFF]",
	group: "Execution",
	fn: async ({ vm, params }: CommandContext) => {
		const action = (params[0] as ParamListItemIdentifier | undefined)?.text.toUpperCase();
		if (action !== undefined && action !== "ON" && action !== "OFF")
			throw new Error(`FASTMATH: ON or OFF, not ${action}`);
		const sets = await vm.setNativeTraps(action === undefined ? undefined : "applesoft", action === "ON");
		const on = sets.find((s) => s.name === "applesoft")?.on;
		if (on === undefined) throw new Error("FASTMATH: this machine has no Applesoft");
		return `Fast math ${on ? "on" : "off"}`;
	},
});
