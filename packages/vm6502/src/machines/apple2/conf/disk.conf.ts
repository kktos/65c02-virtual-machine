// The //e's disk: its formats, and the disk editor's viewers, its own (the BASIC listing, the HGR picture) and
// which of them a file fits, by its ProDOS type (DOS 3.3 and Pascal types map to it)

import { PRODOS_FILE_TYPE as T } from "@/lib/disk/formats/apple2/prodos";
import { HGR_SIZE } from "@/lib/disk/hgrImage.utils";
import type { DiskConfig } from "@/types/machine.interface";

/** A hi-res page: 8K ($1FF8 when the screen holes at the end aren't saved), loaded at page 1 or 2 */
const HGR_PAGES = [0x2000, 0x4000];
const HGR_SHORT_SIZE = 0x1ff8;

export const diskConfig: DiskConfig = {
	enabled: true,
	name: "SPDisk",
	formats: ["apple2"],
	viewers: [
		"hex",
		"text",
		{
			id: "applesoft",
			label: "BASIC",
			title: "Applesoft BASIC listing",
			path: "apple2/diskviewers/applesoft.viewer",
			fileOnly: true,
		},
		{
			id: "hgr",
			label: "HGR",
			title: "As an Apple II HGR picture (hi-res page, 8K)",
			path: "apple2/diskviewers/hgr.viewer",
			span: HGR_SIZE,
		},
		"disasm",
	],
	fileViewers: [
		{ types: [T.BAS], viewers: ["applesoft"] },
		{
			types: [T.BIN],
			addresses: HGR_PAGES,
			length: { min: HGR_SHORT_SIZE, max: HGR_SIZE },
			viewers: ["hgr", "disasm"],
		},
		{ types: [T.BIN], viewers: ["disasm", "hgr"] },
		{ types: [T.FOT], viewers: ["hgr"] },
		{ types: [T.SYS, T.REL], viewers: ["disasm"] },
		{ types: [T.TXT], viewers: ["text"] },
		// Pascal text (its 1K header, DLE indents), Integer BASIC, Applesoft variables: the hex dump only
		{ types: [T.PTX, T.INT, T.VAR], viewers: [] },
	],
};
