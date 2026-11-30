import { describe, expect, it, vi } from "vitest";
import { marked } from "marked";

vi.stubGlobal("localStorage", { getItem: () => null, setItem: () => undefined });

// Load the registry first, as the app does: going through useCommands first trips its import cycle.
await import("@/commands");
const { cmdHelp } = await import("../help.cmd");

/** Runs `HELP <word>` and returns its markdown. */
const help = async (word: string, opts: Record<string, unknown> = {}) => {
	const ctx = { params: [{ text: word, value: undefined }], opts } as unknown as Parameters<typeof cmdHelp.fn>[0];
	return ((await cmdHelp.fn(ctx)) as { content: string }).content;
};
const groupsShown = (md: string) => [...md.matchAll(/^## (.+)$/gm)].map((m) => m[1]);
const commandsShown = (md: string) =>
	[...md.matchAll(/^\| ([^|]+?) \|/gm)].map((m) => m[1]).filter((c) => c !== "Command(s)");

/** Renders `HELP <name>` the way the console does and returns the text of each cell of that command's row. */
const helpRowCells = async (name: string) => {
	const html = marked.parse(await help(name)) as string;
	const row = html.split("<tr>").find((r) => r.includes(`<td>${name}</td>`));
	if (!row) throw new Error(`No help row for ${name}`);
	return [...row.matchAll(/<td>(.*?)<\/td>/gs)].map((m) => m[1]!);
};

describe("HELP table", () => {
	it("keeps a paramHelp containing pipes in its own cell", async () => {
		const [, params, description] = await helpRowCells("LIST");
		expect(params).toBe("hooks|routines [name]|history|buffers|breakpoints [address|range]");
		expect(description).toContain("breakpoints");
	});

	it("does not let <placeholders> in paramHelp turn into HTML tags", async () => {
		const [, params] = await helpRowCells("HELP");
		expect(params).toBe("[command|group] | --group &lt;group&gt;");
	});

	it("still escapes the pipes of auto-generated param lists", async () => {
		const [, params] = await helpRowCells("BP");
		expect(params).toBe("range|address");
	});
});

describe("HELP <word>", () => {
	it("shows the whole group a word starts", async () => {
		const md = await help("mem");
		expect(groupsShown(md)).toEqual(["Memory"]);
		expect(commandsShown(md).length).toBeGreaterThan(1);
	});

	it("shows both the commands and the groups a word starts", async () => {
		const md = await help("br");
		expect(groupsShown(md)).toContain("Breakpoints");
		expect(commandsShown(md)).toContain("BREAK");
	});

	it("matches no group on a single letter: only the commands it starts", async () => {
		const md = await help("s");
		expect(commandsShown(md).every((c) => c.startsWith("S"))).toBe(true);
	});

	it("--group still shows groups only", async () => {
		const md = await help("br", { group: true });
		expect(groupsShown(md)).toEqual(["Breakpoints"]);
	});
});
