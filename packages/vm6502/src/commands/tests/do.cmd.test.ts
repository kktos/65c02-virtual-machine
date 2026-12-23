import "fake-indexeddb/auto";
import { useEventBus } from "@vueuse/core";
import { describe, expect, it, vi } from "vitest";
import type { VirtualMachine } from "@/virtualmachine/virtualmachine.class";

vi.stubGlobal("localStorage", { getItem: () => null, setItem: () => undefined });

// Load the registry first, as the app does: going through useCommands first trips its import cycle.
await import("@/commands");
const { useCommands } = await import("@/composables/useCommands");
const { useRoutines } = await import("@/composables/useRoutines");
const { useCmdConsole } = await import("@/composables/useCmdConsole");
const { useSymbols } = await import("@/composables/useSymbols");

const { runCommand } = useCommands();
const { setRoutine, getRoutine } = useRoutines();
const vm = {} as VirtualMachine;

describe("DO a script", () => {
	it("skips its own comments and blank lines but keeps those of a routine it defines", async () => {
		setRoutine(
			"script",
			[
				"; the script's comment",
				"",
				"routine inner @a",
				"  ; inner comment",
				"",
				"  print @a",
				"end",
				"  ; trailing script comment",
			].join("\n"),
		);

		const report = await runCommand("do script", vm, { standalone: true });

		expect(report.error).toBeUndefined();
		expect(report.ok).toBe(true);
		expect(getRoutine("inner")?.lines).toEqual(["  ; inner comment", "", "  print @a"]);
	});

	it("runs a routine whose body holds comments", async () => {
		const printed: string[] = [];
		const off = useEventBus<string>(useCmdConsole().BUS_KEY).on((event, payload) => {
			if (event === "print") printed.push((payload as [string, string])[1]);
		});
		setRoutine("commented", ["; header", "", "print 42", "  ; footer"].join("\n"));

		const report = await runCommand("do commented", vm, { standalone: true });
		off();

		expect(report.error).toBeUndefined();
		expect(printed).toEqual(["42"]);
	});

	it("defines and runs a routine of a namespace, called by its full name or through the scope path", async () => {
		const printed: string[] = [];
		const off = useEventBus<string>(useCmdConsole().BUS_KEY).on((event, payload) => {
			if (event === "print") printed.push((payload as [string, string])[1]);
		});
		setRoutine(
			"script_ns",
			["routine tools::hello @n", "  print @n", "end", "&tools::hello 1", "do tools::hello 2"].join("\n"),
		);

		const report = await runCommand("do script_ns", vm, { standalone: true });
		expect(report.error).toBeUndefined();
		expect(getRoutine("tools::hello")?.args).toEqual(["n"]);

		const unqualified = await runCommand("do hello 3", vm, { standalone: true });
		expect(unqualified.error).toContain("not found");

		useSymbols().setScopeSearchPath(["tools"]);
		const viaPath = await runCommand("do hello 4", vm, { standalone: true });
		off();
		useSymbols().setScopeSearchPath([]);

		expect(viaPath.error).toBeUndefined();
		expect(printed.filter((line) => /^\d+$/.test(line))).toEqual(["1", "2", "4"]);
	});

	it("keeps a routine defined inside a routine, typed in the console: only the last END closes", async () => {
		const report = await runCommand(
			["routine outer_c", "routine inner_c", "print 7", "end", "&inner_c", "end"].join("\n"),
			vm,
			{ standalone: true },
		);

		expect(report.error).toBeUndefined();
		expect(getRoutine("outer_c")?.lines).toEqual(["routine inner_c", "print 7", "end", "&inner_c"]);
		expect(getRoutine("inner_c")).toBeUndefined();
	});

	it("keeps a routine defined inside a routine, read from a running script", async () => {
		setRoutine(
			"script_nested",
			["routine outer_s", "routine inner_s", "print 8", "end", "&inner_s", "end", "print 9"].join("\n"),
		);

		const report = await runCommand("do script_nested", vm, { standalone: true });

		expect(report.error).toBeUndefined();
		expect(getRoutine("outer_s")?.lines).toEqual(["routine inner_s", "print 8", "end", "&inner_s"]);
	});
});
