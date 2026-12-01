// Apple Pascal's boot block, run from the SmartPort drive. Booted like a DOS 3.3 disk (it has the card's $Cn5C
// read physical sectors 0, 2, 4 of track 0 into $0800-$0AFF), it then loads the directory and SYSTEM.APPLE with
// its own Disk II code. Its sector read is found the same way as a DOS 3.3 RWTS (see smartport.rwts.ts): who called the
// code reading the data latch? Then the card reads the sector from the image.
// Once SYSTEM.APPLE runs, the card is no longer involved: its BIOS scans the slots, sees a ProDOS block device
// in slot 6 (type 7, $CnFF <> 0), and reads units 4/5 through its block entry ($Cn0A).

import type { IBus } from "@/types/bus.interface";
import { findCallOnStack, peek, physicalSectorOffset, type StackCall } from "./smartport.rwts";

/**
 * The boot block's ReadSector ($094E on RAMWerks 2.0b1): LDX #$60 / LDA $F0 / ASL /
 * ASL $0478 / JSR SEEK... Track $F0, physical sector $F1, into ($3E); returns C clear. The slot is an
 * immediate operand: the boot block refuses to run from another slot than 6 anyway.
 */
const READ_SECTOR_SIGNATURE = [0xa2, null, 0xa5, 0xf0, 0x0a, 0x0e, 0x78, 0x04];

/** Its parameters, in zero page */
export const PASCAL_BOOT = { TRACK: 0xf0, SECTOR: 0xf1, BUFFER: 0x3e } as const;

/** The boot block's ReadSector call in progress, from the stack. Null: not Apple Pascal's boot. */
export function findPascalBootCall(bus: IBus, sp: number): StackCall | null {
	return findCallOnStack(bus, sp, READ_SECTOR_SIGNATURE);
}

export type SectorResult = { ok: boolean; track: number; sector: number; buffer: number; offset: number };

/**
 * The boot block's ReadSector on `data` (an image in ProDOS order): physical sector $F1 of track $F0 into
 * ($3E). Not ok (no disk, a sector the image hasn't): the real one would search forever.
 */
export function servePascalSector(bus: IBus, data: Uint8Array | null): SectorResult {
	const track = peek(bus, PASCAL_BOOT.TRACK);
	const sector = peek(bus, PASCAL_BOOT.SECTOR);
	const buffer = peek(bus, PASCAL_BOOT.BUFFER) | (peek(bus, PASCAL_BOOT.BUFFER + 1) << 8);
	const offset = data ? physicalSectorOffset(data.length, track, sector) : -1;
	if (data && offset >= 0) for (let i = 0; i < 256; i++) bus.write((buffer + i) & 0xffff, data[offset + i] ?? 0);
	return { ok: offset >= 0, track, sector, buffer, offset };
}
