import { beforeEach, expect, it, vi } from "vitest";

vi.stubGlobal("localStorage", { getItem: () => null, setItem: () => undefined });

const vm = { ready: Promise.resolve() };
const runCommand = vi.fn();
vi.mock("@/composables/useMachine", () => ({ useMachine: () => ({ vm: { value: vm } }) }));
vi.mock("@/composables/useCommands", () => ({ useCommands: () => ({ runCommand }) }));
vi.mock("@/composables/useSymbols", () => ({ useSymbols: () => ({}) }));

const { findTool } = await import("@/lib/mcp/tools");
const call = (input: Record<string, unknown>) => findTool("exec_command")!.execute(input, {}) as Promise<string>;
const cursorFrom = (page: string) => page.match(/with cursor "([^"]+)"\.\]$/)?.[1];

beforeEach(() => runCommand.mockReset());

it("keeps ordinary console results as plain text", async () => {
	runCommand.mockResolvedValueOnce({ ok: true, output: [{ content: "ready" }, { content: "done" }] });
	expect(await call({ command: "help" })).toBe("ready\ndone");
	expect(runCommand).toHaveBeenCalledExactlyOnceWith("help", vm, { standalone: true, source: "mcp" });
});

it("reads Unicode-safe pages and retries a cursor without rerunning the command", async () => {
	runCommand.mockResolvedValueOnce({ ok: true, output: [{ content: "abcd🙂é!" }] });
	const first = await call({ command: "report", max_bytes: 4 });
	const second = await call({ cursor: cursorFrom(first), max_bytes: 4 });
	expect(first.split("\n")[0]).toBe("abcd");
	expect(second.split("\n")[0]).toBe("🙂");
	expect(await call({ cursor: cursorFrom(second), max_bytes: 4 })).toBe("é!");
	expect(await call({ cursor: cursorFrom(first), max_bytes: 4 })).toBe(second);
	expect(runCommand).toHaveBeenCalledTimes(1);
});

it("rejects replaced cursors and invalid input without executing a command", async () => {
	runCommand.mockResolvedValue({ ok: true, output: [{ content: "long output" }] });
	const first = await call({ command: "first", max_bytes: 4 });
	await call({ command: "second", max_bytes: 4 });
	await expect(call({ cursor: cursorFrom(first) })).rejects.toThrow("no longer available");
	await expect(call({ command: "oops", cursor: "1-2-3:4" })).rejects.toThrow("Give one of command or cursor");
	await expect(call({ command: "oops", max_bytes: 3 })).rejects.toThrow("max_bytes");
	expect(runCommand).toHaveBeenCalledTimes(2);
});
