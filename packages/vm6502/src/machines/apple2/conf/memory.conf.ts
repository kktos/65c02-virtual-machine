/** biome-ignore-all lint/complexity/useSimpleNumberKeys: Firmware addr in hex */
import type { MachineConfig } from "@/types/machine.interface";
import { C1_C7_INTROM, C8_CF_INTROM, LG_CARD_ROM } from "../rom/C1_FF";
import { RAM_OFFSET } from "../shared-memory.consts";

const BANKS = 4; // main + 3 aux banks (BANKSEL)

export const memoryConfig: MachineConfig["memory"] = {
	size: RAM_OFFSET + BANKS * 0x10000, // LC bank2 main/aux + ROM, then 64K per bank
	banks: BANKS,
	chunks: [
		{
			bank: 1,
			addr: 0xc100,
			data: C1_C7_INTROM + C8_CF_INTROM,
			tag: "int.rom.cx",
		},
		// romSlot1,
		// romSlot2,
		// romSlot3: a copy of the internal $C3 page, which the reset took for an 80-column card in slot 3
		// romSlot6,
		{
			bank: 0,
			addr: 0xd000,
			data: LG_CARD_ROM,
			tag: "lgcard.rom",
		},
	],
};
