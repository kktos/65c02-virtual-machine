import { beforeEach, describe, expect, it, vi } from "vitest";

vi.stubGlobal("localStorage", { getItem: () => null, setItem: () => undefined });
vi.mock("@/composables/useMachine", () => ({ useMachine: () => ({}) }));
vi.mock("@/composables/useCommands", () => ({ useCommands: () => ({}) }));
vi.mock("@/composables/useSymbols", () => ({ useSymbols: () => ({ getAddressForLabel: () => undefined }) }));

const { findTool } = await import("@/lib/mcp/tools");
const { useLogWindows } = await import("@/composables/useLogWindows");

const readLog = (input: Record<string, unknown> = {}) =>
	findTool("read_log")!
		.execute(input, {})
		.then((r) => JSON.parse(r as string));

// Log windows are module state: each test uses its own window names.
let n = 0;
let name: string;
const trace = (...lines: string[]) => lines.forEach((l) => useLogWindows().trace(name, l));

describe("read_log", () => {
	beforeEach(() => {
		name = `win${n++}`;
	});

	it("without a name, lists the windows", async () => {
		trace("a", "b");
		const { windows } = await readLog();
		expect(windows).toContainEqual({ name, lines: 2, visible: true });
	});

	it("a window that doesn't exist yet: no lines, not an error", async () => {
		expect(await readLog({ name: "hyper-not-yet" })).toMatchObject({
			lines: [],
			cursor: -1,
			note: expect.any(String),
		});
		expect(await readLog({ name: "hyper-not-yet", after: 7 })).toMatchObject({ cursor: 7 });
	});

	it("returns the lines and a cursor that gives only the new ones next time", async () => {
		trace("one", "two");
		const first = await readLog({ name });
		expect(first.lines).toEqual(["one", "two"]);

		expect(await readLog({ name, after: first.cursor })).toMatchObject({ lines: [], cursor: first.cursor });

		trace("three");
		const next = await readLog({ name, after: first.cursor });
		expect(next).toEqual({ name, lines: ["three"], cursor: first.cursor + 1 });
	});

	it("pages with `limit` and `more`", async () => {
		trace("1", "2", "3", "4", "5");
		const page1 = await readLog({ name, limit: 2 });
		expect(page1).toMatchObject({ lines: ["1", "2"], more: true });
		const page2 = await readLog({ name, limit: 2, after: page1.cursor });
		expect(page2).toMatchObject({ lines: ["3", "4"], more: true });
		const page3 = await readLog({ name, limit: 2, after: page2.cursor });
		expect(page3.lines).toEqual(["5"]);
		expect(page3.more).toBeUndefined();
	});

	it("leaves whole lines for the next page when the byte budget runs out", async () => {
		trace("éé", "four", "next");
		const first = await readLog({ name, max_bytes: 5 });
		expect(first).toEqual({ name, lines: ["éé"], cursor: 0, more: true });
		expect(await readLog({ name, after: first.cursor, max_bytes: 8 })).toEqual({
			name,
			lines: ["four", "next"],
			cursor: 2,
		});
	});

	it("resumes a split line without splitting or skipping a Unicode character", async () => {
		trace("a🙂éz", "x");
		const first = await readLog({ name, max_bytes: 4 });
		expect(first).toEqual({ name, lines: ["a"], cursor: -1, next_line_offset: 1, more: true });
		const second = await readLog({ name, max_bytes: 4, after: first.cursor, line_offset: first.next_line_offset });
		expect(second).toEqual({ name, lines: ["🙂"], cursor: -1, next_line_offset: 3, more: true });
		expect(
			await readLog({ name, max_bytes: 4, after: second.cursor, line_offset: second.next_line_offset }),
		).toEqual({
			name,
			lines: ["éz", "x"],
			cursor: 1,
		});
	});

	it("reports when a partially read line is cleared and resumes at the next retained line", async () => {
		trace("long line");
		const first = await readLog({ name, max_bytes: 4 });
		useLogWindows().clear(name);
		trace("new");
		expect(await readLog({ name, after: first.cursor, line_offset: first.next_line_offset })).toEqual({
			name,
			lines: ["new"],
			cursor: 1,
			dropped: true,
		});
	});

	it("says when lines after the cursor are gone (window cleared or overflowed)", async () => {
		trace("old");
		const { cursor } = await readLog({ name });
		trace("lost");
		useLogWindows().clear(name);
		trace("new");
		expect(await readLog({ name, after: cursor })).toMatchObject({ lines: ["new"], dropped: true });
	});

	it("rejects bad input", async () => {
		await expect(readLog({ name: 42 })).rejects.toThrow("name: string expected");
		await expect(readLog({ name, limit: 0 })).rejects.toThrow("limit: must be between 1 and 500");
		await expect(readLog({ name, after: -2 })).rejects.toThrow("after: must be between");
	});
});
