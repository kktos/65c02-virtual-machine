import { describe, expect, it } from "vitest";
import type { DiskLayout, DiskLink } from "@/lib/disk/diskFormat.type";
import { linkRuns } from "@/lib/disk/diskLayout.utils";

const layout = {
	tracks: { first: 0, count: 35, sectors: () => 16, hex: true, title: "" },
} as unknown as DiskLayout;

const block = (n: number): DiskLink =>
	n ? { label: String(n), view: { kind: "block", block: n } } : { label: "sparse", view: null };
const sector = (track: number, s: number): DiskLink => ({
	label: `T${track.toString(16).toUpperCase().padStart(2, "0")} S${s.toString(16).toUpperCase()}`,
	view: { kind: "sector", track, sector: s },
});

describe("linkRuns", () => {
	it("makes one run of blocks one after the other", () => {
		const runs = linkRuns(layout, [7, 8, 9, 10, 20, 30, 31].map(block));
		expect(runs.map((r) => [r.label, r.start, r.count])).toEqual([
			["7–10", 0, 4],
			["20", 4, 1],
			["30–31", 5, 2],
		]);
		expect(runs[0]?.view).toEqual({ kind: "block", block: 7 });
	});

	it("puts holes one after the other in a run, with no view", () => {
		const runs = linkRuns(layout, [5, 0, 0, 0, 6].map(block));
		expect(runs.map((r) => [r.label, r.count, r.view])).toEqual([
			["5", 1, { kind: "block", block: 5 }],
			["sparse ×3", 3, null],
			["6", 1, { kind: "block", block: 6 }],
		]);
	});

	it("follows sectors down a track, and across tracks", () => {
		const runs = linkRuns(layout, [
			sector(0x12, 0xf),
			sector(0x12, 0xe),
			sector(0x12, 0xd),
			sector(0x11, 0xf),
			sector(0x12, 0x0),
		]);
		expect(runs.map((r) => r.label)).toEqual(["T12 SF–SD", "T11 SF–T12 S0"]);
	});

	it("an empty list has no runs", () => {
		expect(linkRuns(layout, [])).toEqual([]);
	});
});

describe("linkRuns on a ProDOS disk", () => {
	it("an 820-block file is a few runs, every block in one", async () => {
		const { formatVolume } = await import("@/lib/disk/formats/apple2/prodos.write");
		const { apple2Format } = await import("@/lib/disk/formats/apple2/apple2.format");
		const disk = formatVolume(1600, "HD");
		const opened = apple2Format.open(disk, "hd.po", null);
		const data = Uint8Array.from({ length: 820 * 512 }, (_, i) => i & 0xff);
		opened?.target?.addFiles("/HD", [{ name: "BIG", data, fileType: 6, auxType: 0, locked: false }]);
		const big = apple2Format.open(disk, "hd.po", null)?.readFile("/HD/BIG");
		const dataGroup = big?.groups.find((g) => g.label === "Data");
		expect(dataGroup?.items.length).toBe(820);
		const runs = linkRuns(apple2Format.open(disk, "hd.po", null)!.layout, dataGroup!.items);
		expect(runs.length).toBeLessThanOrEqual(4);
		expect(runs.reduce((n, r) => n + r.count, 0)).toBe(820);
	});
});
