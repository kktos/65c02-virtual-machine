import { beforeEach, describe, expect, it, vi } from "vitest";
import type { CommandContext, ParamList } from "@/types/command";

vi.stubGlobal("localStorage", { getItem: () => null, setItem: () => undefined });

// Load the registry first, as the app does: going through useCommands first trips its import cycle.
await import("@/commands");
const { regionCmd, regionsCmd, unregionCmd } = await import("../region.cmd");
const { useMemoryMap } = await import("@/composables/useMemoryMap");

const callWith = (cmd: { fn: unknown }, opts: Record<string, unknown>, ...params: ParamList) =>
	(cmd.fn as (c: CommandContext) => unknown)({ params, opts } as unknown as CommandContext);
const call = (cmd: { fn: unknown }, ...params: ParamList) => callWith(cmd, {}, ...params);
const name = (text: string) => ({ text, value: undefined });

describe("REGION / UNREGION / REGIONS", () => {
	beforeEach(() => useMemoryMap().clearRegions());

	it("adds a region, in bank 0 as the address says, then lists it", () => {
		expect(call(regionCmd, name("buf"), 0x2000, 0x100)).toBe("Added: buf $2000..$20FF (bank 0)");
		expect(call(regionsCmd)).toBe("buf $2000..$20FF (bank 0)");
	});

	it("without a size it is a marker, and setting it again moves it", () => {
		expect(call(regionCmd, name("himem"), 0x9600)).toBe("Added: himem $9600 (bank 0)");
		expect(call(regionCmd, name("himem"), 0x8000)).toBe("Marker moved: himem $8000 (bank 0)");
		expect(useMemoryMap().regions.value).toHaveLength(1);
	});

	it("an address with a bank puts it in that bank only", () => {
		expect(call(regionCmd, name("aux"), 0x10000 | 0x4000, 0x10)).toBe("Added: aux $4000..$400F (bank 1)");
	});

	it("--all shows it in every bank", () => {
		expect(callWith(regionCmd, { all: true }, name("himem"), 0x9600)).toBe("Added: himem $9600");
		expect(() => callWith(regionCmd, { all: true }, name("x"), 0x12000)).toThrow("give no bank");
	});

	it("refuses an address out of range", () => {
		expect(() => call(regionCmd, name("x"), -1)).toThrow("must be $0000-$FFFFFF");
		expect(() => call(regionCmd, name("x"), 0x1000000)).toThrow("must be $0000-$FFFFFF");
	});

	it("refuses a name already used by a region", () => {
		call(regionCmd, name("buf"), 0x2000, 0x100);
		expect(() => call(regionCmd, name("buf"), 0x3000, 0x10)).toThrow('"buf" already exists.');
	});

	it("UNREGION removes one, not a machine region, not an unknown one", () => {
		call(regionCmd, name("buf"), 0x2000, 0x100);
		expect(call(unregionCmd, name("buf"))).toBe("Removed: buf $2000..$20FF (bank 0)");
		expect(call(regionsCmd)).toBe("No regions.");
		expect(() => call(unregionCmd, name("buf"))).toThrow('No region named "buf".');
		useMemoryMap().addRegion({ name: "ROM", start: 0xd000, size: 0x3000, removable: false });
		expect(() => call(unregionCmd, name("ROM"))).toThrow("machine region");
	});
});
