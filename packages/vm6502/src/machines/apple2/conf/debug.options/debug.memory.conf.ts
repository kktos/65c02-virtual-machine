import type { DebugGroup } from "@/types/machine.interface";

/** $C100-$CFFF: internal or slot ROM */
const CX_ROM_AREA = [{ start: 0xc100, end: 0xcfff }];
/** $D000-$FFFF: the language card (ROM, RAM bank 1 / 2) */
const LC_AREA = [{ start: 0xd000, end: 0xffff }];
/** The RAM of a linear bank: main (0) or aux (1, the RamWorks bank BR selects), $0000-$BFFF and the language card's */
const BANKED_AREAS = [{ start: 0x0000, end: 0xbfff }, ...LC_AREA];

export const debugMemoryConfig: DebugGroup = {
	label: "General",
	category: "memory",
	rows: [
		[
			{
				id: "bank",
				forAddress: BANKED_AREAS,
				label: "Bank",
				type: "select",
				options: [
					{ label: "Auto", value: "AUTO" },
					{ label: "Main", value: "MAIN" },
					{ label: "Aux", value: "AUX" },
				],
			},
		],
		[
			{
				id: "lcView",
				forAddress: LC_AREA,
				label: "Language Card",
				type: "select",
				options: [
					{ label: "Auto", value: "AUTO" },
					{ label: "ROM", value: "ROM" },
					{ label: "BANK1", value: "BANK1" },
					{ label: "BANK2", value: "BANK2" },
				],
			},
		],
		[
			{
				id: "cxView",
				forAddress: CX_ROM_AREA,
				label: "Cx ROM",
				type: "select",
				options: [
					{ label: "Auto", value: "AUTO" },
					{ label: "Internal", value: "INT" },
					{ label: "Slots", value: "SLOT" },
				],
			},
		],
	],
};
