import { describe, expect, it } from "vitest";
import { buildProfileReport, type ProfileLabels } from "@/lib/profile.lib";
import type { ProfileSnapshot } from "@/virtualmachine/cpu/profiler";

const snapshot = (addresses: Record<number, number>, lines: Record<number, number> = {}): ProfileSnapshot => {
	const a = Object.entries(addresses).map(([k, v]) => [Number(k), v] as const);
	const l = Object.entries(lines).map(([k, v]) => [Number(k), v] as const);
	return {
		enabled: false,
		total: a.reduce((sum, [, c]) => sum + c, 0),
		lineAddress: 0x75,
		addresses: Uint32Array.from(a.map(([k]) => k)),
		addressCycles: Float64Array.from(a.map(([, v]) => v)),
		lines: Uint32Array.from(l.map(([k]) => k)),
		lineCycles: Float64Array.from(l.map(([, v]) => v)),
	};
};

const LABELS: Record<number, { label: string; size?: number }> = {
	0xdb3a: { label: "STROUT" },
	0xdb5c: { label: "OUTDO" },
	0x0200: { label: "INPUTBUF", size: 0x100 },
};
const labelOf: ProfileLabels = (address) => LABELS[address];

describe("the profile's report", () => {
	it("groups the addresses under the nearest label at or before them", () => {
		const report = buildProfileReport(snapshot({ 0xdb3a: 10, 0xdb40: 20, 0xdb5c: 5, 0xdb60: 65 }), labelOf);
		expect(report.routines).toEqual([
			{ name: "OUTDO", address: 0xdb5c, cycles: 70, share: 0.7 },
			{ name: "STROUT", address: 0xdb3a, cycles: 30, share: 0.3 },
		]);
		expect(report.addresses[0]).toEqual({ address: 0xdb60, cycles: 65, share: 0.65 });
		expect(report.addresses.find((a) => a.address === 0xdb5c)?.label).toBe("OUTDO");
	});

	it("a page without a label, or past a sized label's end, is grouped by its page", () => {
		const report = buildProfileReport(
			snapshot({ 0x2010: 1, 0x2020: 1, 0x0310: 1, 0x0210: 1, 0x1c310: 1 }),
			labelOf,
		);
		expect(report.routines.map((r) => r.name).sort()).toEqual(["$01:C3xx", "$03xx", "$20xx", "INPUTBUF"]);
	});

	it("lines, direct mode lumped together, the most cycles first, cut to the limit; the time at the clock", () => {
		const report = buildProfileReport(
			snapshot({ 0x300: 2_046_000 }, { 10: 46_000, 150: 1_000_000, 0xff00: 500_000, 0xff20: 500_000 }),
			labelOf,
			{ mhz: 1.023, limit: 2 },
		);
		expect(report.lines.map((l) => l.line)).toEqual([150, "direct"]);
		expect(report.lines[1]?.cycles).toBe(1_000_000);
		expect(report.seconds).toBeCloseTo(2);
	});

	it("sums the regions, the other banks as aux", () => {
		const regions = [
			{ name: "ram", start: 0x0200, end: 0xbfff },
			{ name: "rom", start: 0xd000, end: 0xffff },
		];
		const report = buildProfileReport(snapshot({ 0x300: 1, 0x400: 2, 0xd000: 5, 0xc300: 1, 0x10300: 1 }), labelOf, {
			regions,
		});
		expect(report.regions.map((r) => [r.name, r.cycles])).toEqual([
			["rom", 5],
			["ram", 3],
			["other", 1],
			["aux", 1],
		]);
		expect(buildProfileReport(snapshot({ 0x300: 1 }), labelOf).regions).toEqual([]);
	});
});
