import { defineCommand } from "@/composables/useCommands";
import {
	buildProfileReport,
	formatAddress,
	machineReportOptions,
	type ProfileReport,
	profileLabels,
} from "@/lib/profile.lib";
import type { CommandContext, ParamListItemIdentifier } from "@/types/command";

const percent = (share: number) => `${(share * 100).toFixed(1)}%`;
const cyclesText = (cycles: number) => cycles.toLocaleString("en-US");

export function formatProfileReport(report: ProfileReport, mhz: number): string {
	const out = [
		`**${cyclesText(report.cycles)} cycles**, ${(report.seconds * 1000).toFixed(1)} ms at ${mhz} MHz` +
			(report.recording ? " (recording)" : ""),
	];
	if (report.regions.length) {
		out.push("", "| Region | Cycles | % |", "|---|--:|--:|");
		for (const r of report.regions) out.push(`| ${r.name} | ${cyclesText(r.cycles)} | ${percent(r.share)} |`);
	}
	if (report.lines.length) {
		out.push("", "| Line | Cycles | % |", "|--:|--:|--:|");
		for (const l of report.lines) out.push(`| ${l.line} | ${cyclesText(l.cycles)} | ${percent(l.share)} |`);
	}
	out.push("", "| Routine | Address | Cycles | % |", "|---|---|--:|--:|");
	for (const r of report.routines)
		out.push(`| ${r.name} | $${formatAddress(r.address)} | ${cyclesText(r.cycles)} | ${percent(r.share)} |`);
	out.push("", "| Address | Label | Cycles | % |", "|---|---|--:|--:|");
	for (const a of report.addresses)
		out.push(`| $${formatAddress(a.address)} | ${a.label ?? ""} | ${cyclesText(a.cycles)} | ${percent(a.share)} |`);
	return out.join("\n");
}

export const profileCmd = defineCommand({
	description:
		"The profiler: where the cycles go. `PROFILE ON` starts recording (cleared), `OFF` stops (kept), `CLEAR`;\n" +
		"`PROFILE [count]` shows the cycles by region of memory, then the most by BASIC line (Applesoft's), by\n" +
		"routine (the nearest label at or before an address) and by address, `count` of each (15). It costs a little speed while on.\n" +
		"CYCLES, in expressions, is the cycles run: `CYCLES = 0`, run, `PRINT CYCLES`.",
	paramDef: ["name?|number"],
	paramHelp: "[ON|OFF|CLEAR|count]",
	group: "Execution",
	fn: async ({ vm, params }: CommandContext) => {
		const param = params[0] as ParamListItemIdentifier | number | undefined;
		const action = typeof param === "object" && param && "text" in param ? param.text.toUpperCase() : undefined;
		switch (action) {
			case "ON":
				await vm.setProfiler(true);
				return "Profiler on (cleared)";
			case "OFF":
				await vm.setProfiler(false);
				return "Profiler off (its profile kept: PROFILE)";
			case "CLEAR":
				await vm.clearProfile();
				return "Profile cleared";
			case undefined:
				break;
			default:
				throw new Error(`PROFILE: ON, OFF, CLEAR or a count, not ${action}`);
		}
		const limit = typeof param === "number" ? Math.max(1, Math.trunc(param)) : 15;
		const snapshot = await vm.getProfile();
		if (!snapshot.total)
			return snapshot.enabled
				? "Nothing recorded yet: run the machine"
				: "Nothing recorded: PROFILE ON, then run";
		const options = machineReportOptions(vm);
		const report = buildProfileReport(snapshot, profileLabels(vm), { ...options, limit });
		return { content: formatProfileReport(report, options.mhz), format: "markdown" };
	},
});
