import { describe, expect, it } from "vitest";
import { debugMemoryConfig } from "@/machines/apple2/conf/debug.options/debug.memory.conf";
import { parseMemoryTarget, scopeChip, scopeOptionsAt, withoutScopeOptions } from "../memory-scope.lib";

const groups = [debugMemoryConfig];
const defaults = { bank: "AUTO", lcView: "AUTO", cxView: "AUTO" };
const ids = (address: number) => scopeOptionsAt(groups, address).map((o) => o.id);

describe("scopeOptionsAt", () => {
	it("offers only the choices that matter at the address", () => {
		expect(ids(0x2000)).toEqual(["bank"]);
		expect(ids(0xc300)).toEqual(["cxView"]);
		expect(ids(0xd000)).toEqual(["bank", "lcView"]);
		expect(ids(0xfffa)).toEqual(["bank", "lcView"]);
	});

	it("offers nothing on the soft switches", () => {
		expect(ids(0xc030)).toEqual([]);
	});

	it("offers the same choices for an address carrying its bank", () => {
		expect(ids(0x1_2000)).toEqual(["bank"]);
		expect(ids(0x2_d000)).toEqual(["bank", "lcView"]);
	});
});

describe("scopeChip", () => {
	const lc = scopeOptionsAt(groups, 0xd000);

	it("shows what the CPU maps while the views are on Auto", () => {
		expect(scopeChip(lc, defaults, defaults, "rom")).toEqual({ text: "Main · ROM", forced: false });
		expect(scopeChip(lc, defaults, defaults, "lc_bank2", 1)).toEqual({ text: "Aux · BANK2", forced: false });
	});

	it("shows the forced bank and view", () => {
		expect(scopeChip(lc, { ...defaults, lcView: "BANK2" }, defaults, "rom")).toEqual({
			text: "Main · BANK2",
			forced: true,
		});
		expect(scopeChip(lc, { ...defaults, bank: "AUX", lcView: "ROM" }, defaults, "lc_bank1")).toEqual({
			text: "Aux · ROM",
			forced: true,
		});
		expect(scopeChip(lc, { ...defaults, bank: "MAIN" }, defaults, "rom", 1)).toEqual({
			text: "Main · ROM",
			forced: true,
		});
	});

	it("shows RAM's bank as the CPU maps it, or as picked", () => {
		const ram = scopeOptionsAt(groups, 0x400);
		expect(scopeChip(ram, defaults, defaults, "main", 1)).toEqual({ text: "Aux", forced: false });
		expect(scopeChip(ram, { ...defaults, bank: "MAIN" }, defaults, "main", 1)).toEqual({
			text: "Main",
			forced: true,
		});
	});

	it("shows the bank an address carries as main or aux, not forced", () => {
		expect(scopeChip(lc, defaults, defaults, "rom", 0, 2)).toEqual({ text: "Aux · ROM", forced: false });
	});

	it("has no chip without options", () => {
		expect(scopeChip([], defaults, defaults, "main")).toBeUndefined();
	});
});

describe("withoutScopeOptions", () => {
	it("leaves the settings the options the chip doesn't handle", () => {
		expect(withoutScopeOptions(groups)).toEqual([]);
	});
});

describe("parseMemoryTarget", () => {
	const options = scopeOptionsAt(groups, 0xd000).concat(scopeOptionsAt(groups, 0xc300));
	const parse = (text: string) => parseMemoryTarget(text, options);

	it("reads the views typed before the address, with or without a bank", () => {
		expect(parse("2:bank2:D500")).toEqual({ address: 0x2_d500, views: { lcView: "BANK2" } });
		expect(parse("bank2:D500")).toEqual({ address: 0xd500, views: { lcView: "BANK2" } });
		expect(parse("$2:BANK1:$E000")).toEqual({ address: 0x2_e000, views: { lcView: "BANK1" } });
		expect(parse("aux:rom:E000")).toEqual({ address: 0xe000, views: { bank: "AUX", lcView: "ROM" } });
		expect(parse("internal:C300")).toEqual({ address: 0xc300, views: { cxView: "INT" } });
	});

	it("leaves a plain address, an unknown view and a repeated choice to the caller", () => {
		expect(parse("D500")).toBeUndefined();
		expect(parse("1:D000")).toEqual({ address: 0x1_d000, views: {} });
		expect(parse("foo:D500")).toBeUndefined();
		expect(parse("rom:bank2:D500")).toBeUndefined();
		expect(parse("bank2:12345")).toBeUndefined();
	});
});
