import { describe, expect, it, vi } from "vitest";
import type { SlotsConfig } from "@/types/machine.interface";
import { slotContents } from "@/lib/slots.lib";

vi.stubGlobal("localStorage", { getItem: () => null, setItem: () => undefined });

// Load the registry first, as the app does: going through useCommands first trips its import cycle.
await import("@/commands");
const { slotsCmd } = await import("../slots.cmd");
const { useBreakpoints } = await import("@/composables/useBreakpoints");
const { ExpressionParser } = await import("@/lib/expressionParser/expressionParser");

const config: SlotsConfig = {
	count: 4,
	default: { 1: "videocard", 4: "mouse" },
	builtin: { 3: "80-column card" },
	cards: [
		{ id: "videocard", label: "Video card" },
		{ id: "mouse", label: "AppleMouse" },
	],
} as unknown as SlotsConfig;

const vmWith = (slots: ReturnType<typeof slotContents>) => ({ slots, machineConfig: { name: "Apple //e" } }) as never;
const vm = vmWith(slotContents(config, undefined));
const evaluate = (source: string) => new ExpressionParser(source, vm).parse().value;

describe("SLOTS", () => {
	it("lists each slot: its number, its card's id and name, or what the machine has there", () => {
		const out = slotsCmd.fn({ vm, params: [], opts: {} } as never) as { content: string; format: string };
		expect(out.format).toBe("markdown");
		expect(out.content.split("\n")).toEqual([
			"| Slot | Card | Name |",
			"|--:|---|---|",
			"| 1 | `videocard` | Video card |",
			"| 2 |  |  |",
			"| 3 |  | (80-column card) |",
			"| 4 | `mouse` | AppleMouse |",
		]);
	});

	it("says so on a machine without slots", () => {
		const out = slotsCmd.fn({ vm: vmWith([]), params: [], opts: {} } as never);
		expect(out).toBe("Apple //e has no slots");
	});
});

describe("SLOT() and CARD()", () => {
	it("SLOT: a card's slot, its id in any case; 0 when it isn't in one", () => {
		expect(evaluate('slot("videocard")')).toBe(1);
		expect(evaluate('SLOT("Mouse")')).toBe(4);
		expect(evaluate('slot("mockingboard")')).toBe(0);
	});

	it("CARD: the card's id in a slot; empty when there is none", () => {
		expect(evaluate("card(4)")).toBe("mouse");
		expect(evaluate("card(2)")).toBe("");
		expect(evaluate("card(9)")).toBe("");
	});

	it("checks their arguments", () => {
		expect(() => evaluate("slot(1)")).toThrow(/SLOT expects a card id/);
		expect(() => evaluate('card("mouse")')).toThrow(/CARD expects a slot number/);
	});
});

describe("HOOK()", () => {
	it("0: no hook there, 1: a hook, on, 2: a hook, off; a plain breakpoint isn't one", () => {
		const { addBreakpoint, setBreakpointEnabled } = useBreakpoints();
		expect(evaluate('hook("pc", $FE93)')).toBe(0);

		addBreakpoint({ type: "pc", address: 0xfe93, command: "&init::vc_setvid;run" });
		expect(evaluate('hook("PC", $FE93)')).toBe(1);
		expect(evaluate('hook("read", $FE93)')).toBe(0);

		setBreakpointEnabled({ type: "pc", address: 0xfe93 }, false);
		expect(evaluate('hook("pc", $FE93)')).toBe(2);

		addBreakpoint({ type: "read", address: 0xbe10 });
		expect(evaluate('hook("read", $BE10)')).toBe(0);
	});

	it("checks its arguments", () => {
		expect(() => evaluate('hook("exec", $FE93)')).toThrow(/HOOK expects a type/);
		expect(() => evaluate('hook("pc", "x")')).toThrow(/HOOK expects an address/);
	});
});
