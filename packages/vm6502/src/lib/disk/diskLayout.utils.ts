// Track / sector helpers on a disk's raw layout (`DiskLayout`): a sector's label, a link to it, the sectors
// numbered one after the other.

import { toHex } from "@/lib/hex.utils";
import type { DiskEditorView, DiskLayout, DiskLink, TrackSector } from "./diskFormat.type";

export const tsLabel = (layout: DiskLayout, track: number, sector: number) =>
	layout.tracks?.hex ? `T${toHex(track)} S${toHex(sector, 1)}` : `T${track} S${sector}`;

export const tsLink = (layout: DiskLayout, ts: TrackSector | null): DiskLink =>
	ts
		? { label: tsLabel(layout, ts.track, ts.sector), view: { kind: "sector", ...ts } }
		: { label: "hole", view: null };

/** The sectors one after the other: track `first` sector 0 is 0 */
export function sectorIndex(layout: DiskLayout) {
	const tracks = layout.tracks;
	const starts: number[] = [];
	let count = 0;
	if (tracks)
		for (let t = 0; t < tracks.count; t++) {
			starts.push(count);
			count += tracks.sectors(tracks.first + t);
		}
	return {
		count,
		toIndex: (track: number, sector: number) => (starts[track - (tracks?.first ?? 0)] ?? 0) + sector,
		fromIndex(index: number): TrackSector {
			let t = starts.length - 1;
			while (t > 0 && (starts[t] as number) > index) t--;
			return { track: t + (tracks?.first ?? 0), sector: index - (starts[t] ?? 0) };
		},
	};
}

/** Links that follow each other on the disk, made one: a run of blocks / sectors, or of holes */
export type DiskLinkRun = {
	label: string;
	/** Where its first one is; null: a run of holes */
	view: DiskLink["view"];
	/** Its first link's index in the list */
	start: number;
	count: number;
};

/**
 * A file's links in runs: blocks one after the other (17, 18, 19), sectors one after the other on the disk, up
 * or down (DOS 3.3 fills a track from its last sector: T11 SF, SE, SD), holes one after the other.
 */
export function linkRuns(layout: DiskLayout, links: DiskLink[]): DiskLinkRun[] {
	const sectors = sectorIndex(layout);
	const position = (link: DiskLink) => {
		const v = link.view;
		if (v?.kind === "block") return v.block;
		if (v?.kind === "sector") return sectors.toIndex(v.track, v.sector);
		return null;
	};
	const runs: DiskLinkRun[] = [];
	let i = 0;
	while (i < links.length) {
		const first = links[i] as DiskLink;
		const at = position(first);
		let count = 1;
		if (at === null) while (i + count < links.length && position(links[i + count] as DiskLink) === null) count++;
		else {
			const next = links[i + 1] ? position(links[i + 1] as DiskLink) : null;
			const dir = next === at + 1 ? 1 : next === at - 1 ? -1 : 0;
			if (dir)
				while (i + count < links.length && position(links[i + count] as DiskLink) === at + dir * count) count++;
		}
		const last = links[i + count - 1] as DiskLink;
		runs.push({ label: runLabel(first, last, count), view: first.view, start: i, count });
		i += count;
	}
	return runs;
}

/** "17", "17–42", "T11 SF–S0" (the track said once), "sparse ×3" */
function runLabel(first: DiskLink, last: DiskLink, count: number) {
	if (!first.view) return count > 1 ? `${first.label} ×${count}` : first.label;
	if (count === 1) return first.label;
	const [a, b] = [first.label.split(" "), last.label.split(" ")];
	const end = a.length === 2 && b.length === 2 && a[0] === b[0] ? b[1] : last.label;
	return `${first.label}–${end}`;
}

/** The same sector / block (a file's or a directory's view never is) */
export const sameRawView = (a: DiskEditorView | null, b: DiskEditorView) =>
	!!a &&
	((a.kind === "block" && b.kind === "block" && a.block === b.block) ||
		(a.kind === "sector" && b.kind === "sector" && a.track === b.track && a.sector === b.sector));
