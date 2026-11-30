import { afterEach, describe, expect, it, vi } from "vitest";
import type { CommandContext } from "@/types/command";

vi.stubGlobal("localStorage", { getItem: () => null, setItem: () => undefined });

// Load the registry first, as the app does: going through useCommands first trips its import cycle.
const { COMMAND_LIST } = await import("@/commands");
const { builtinClashes, findCommand, setMachineCommands } = await import("../machine-commands");
const { cmdHelp } = await import("../help.cmd");
const { availableMachines } = await import("@/machines");
const { buildCommandList } = await import("@/lib/command-list.lib");
const { parseUserCommand } = await import("@/lib/cli-commands.lib");
const { ExpressionParser } = await import("@/lib/expressionParser/expressionParser");

const fooCmd = { description: "The foo", group: "Test machine", paramDef: ["number?"], fn: () => "foo" };

const help = async (...params: unknown[]) => {
	const res = await cmdHelp.fn({ params, opts: {} } as unknown as Parameters<typeof cmdHelp.fn>[0]);
	return (res as { content: string }).content;
};

afterEach(() => setMachineCommands());

describe("machine commands", () => {
	it("are found once the machine sets them, gone with the next machine", async () => {
		expect(findCommand("FOO")).toBeUndefined();
		setMachineCommands({ FOO: fooCmd, F: "FOO" });
		expect(await findCommand("FOO")?.fn({} as CommandContext)).toBe("foo");
		expect(findCommand("F")).toBe(findCommand("FOO"));
		expect(findCommand("FOO")?.paramDef).toEqual([{ type: "number", qty: "?" }]);

		setMachineCommands(undefined);
		expect(findCommand("FOO")).toBeUndefined();
	});

	it("leave out a built-in command's name: the built-in one stays", () => {
		expect(setMachineCommands({ FOO: fooCmd, HELP: fooCmd })).toEqual(["HELP"]);
		expect(findCommand("HELP")).toBe(COMMAND_LIST.HELP);
		expect(findCommand("FOO")).toBeDefined();
	});

	it("are not found by an Object.prototype name", () => {
		expect(findCommand("constructor")).toBeUndefined();
		expect(findCommand("toString")).toBeUndefined();
	});

	it("are commands to the console's parser", () => {
		const parse = (input: string) => parseUserCommand(new ExpressionParser(input, undefined as never));
		expect(parse("foo 1").isValidCmd).toBe(false);
		setMachineCommands({ FOO: fooCmd });
		expect(parse("foo 1")).toMatchObject({ cmd: "FOO", isValidCmd: true });
	});

	it("are listed by HELP, in the machine's group", async () => {
		setMachineCommands({ FOO: fooCmd, F: "FOO" });
		const all = await help();
		expect(all).toContain("## Test machine");
		expect(all).toContain("| F, FOO | number? | The foo |");
		expect(await help("FO")).toContain("| F, FOO |");
	});
});

describe.each(availableMachines.map((m) => [m.name, m] as const))("%s's commands", (_, machine) => {
	const defs = machine.commands ?? {};

	it("have no built-in command's name", () => {
		expect(builtinClashes(defs)).toEqual([]);
	});

	it("have upper case names, and their aliases a command of the machine", () => {
		for (const name of Object.keys(defs)) expect(name).toBe(name.toUpperCase());
		expect(() => buildCommandList(defs)).not.toThrow();
	});
});
