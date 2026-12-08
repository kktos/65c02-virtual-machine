import { defineCommand } from "@/composables/useCommands";
import type { CommandContext, ParamListItemIdentifier } from "@/types/command";

export const fastmathCmd = defineCommand({
	description:
		"Applesoft's float arithmetic (FADD, FSUB, FMULT, FDIV) in JS instead of on the 6502: the same results, bit\n" +
		"for bit, in a few cycles instead of hundreds or thousands. Off by default: the timing is no longer the //e's,\n" +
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
