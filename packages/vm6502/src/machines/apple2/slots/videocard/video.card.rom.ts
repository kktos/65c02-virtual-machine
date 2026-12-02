// The video card's ROM, its $Cn00-$CnFF space: no firmware, only what identifies it (docs/VIDEOCARD.md,
// Identification) and what keeps a call to it harmless.
// - The Pascal 1.1 firmware protocol's signature (Apple II Technical Note Misc #8): $Cn05 = $38, $Cn07 = $18,
//   $Cn0B = $01 (the generic signature), $Cn0C its device signature: class $A (special purpose, none of the
//   others: not class $8, the 80-column cards, which software would print through), ID $1. Its entry points
//   ($Cn0D-$Cn10: init, read, write, status) return IORESULT 3 (illegal I/O request) in X.
// - Its own: "VC" and the version of its registers and commands at $CnF0-$CnF2, this card and no other of class $A.
// - $Cn00, where PR#n / IN#n send COUT / RDKEY: the hook pointing at the card is given back to the screen
//   (CSW = COUT1) or the keyboard (KSW = KEYIN), which then serves the call. When neither points at it (DOS 3.3 or
//   BASIC.SYSTEM keep the card's address in their own vectors), the screen's: the character is printed.

/** The device signature at $Cn0C: class $A (special purpose), ID $1 */
export const VIDEOCARD_PASCAL_ID = 0xa1;
/** "VC" at $CnF0-$CnF1 */
export const VIDEOCARD_ID_OFFSET = 0xf0;
export const VIDEOCARD_ID = [0x56, 0x43];
/**
 * The version of its registers and commands, at $CnF2. 1: the commands $01-$09, 128K of VRAM. 2: FONT ($0A), 256K of
 * VRAM (ADDR_HI's bit 1). 3: COLOURS ($0B)
 */
export const VIDEOCARD_VERSION_OFFSET = 0xf2;
export const VIDEOCARD_VERSION = 3;

const CSWL = 0x36;
const CSWH = 0x37;
const KSWL = 0x38;
const KSWH = 0x39;
const COUT1 = 0xfdf0;
const KEYIN = 0xfd1b;

const PASCAL_ERROR = 0x12;
const HOOK = 0x15;

const lo = (word: number) => word & 0xff;
const hi = (word: number) => word >> 8;

/** Its ROM for slot `slot` (its code jumps within $Cn00-$CnFF), written into `rom` (256 bytes) */
export function writeVideoCardRom(rom: Uint8Array, slot: number) {
	const cn = 0xc0 + slot;
	rom.fill(0);

	// oxfmt-ignore
	const head = [
		0x4c, HOOK, cn,                 // $00: JMP hook
		0x00, 0x00,                     // $03
		0x38,                           // $05: SEC          the Pascal signature; called, it goes on at $08
		0x90,                           // $06: BCC (never: carry set), its offset the next byte
		0x18,                           // $07: CLC          the Pascal signature
		0x4c, PASCAL_ERROR, cn,         // $08: JMP error
		0x01,                           // $0B: the generic signature
		VIDEOCARD_PASCAL_ID,            // $0C: the device signature
		PASCAL_ERROR, PASCAL_ERROR,     // $0D: init, read
		PASCAL_ERROR, PASCAL_ERROR,     // $0F: write, status
		0xff,                           // $11: not 0: no optional entry points
		0xa2, 0x03,                     // $12: error: LDX #3     IORESULT: illegal I/O request
		0x60,                           //      RTS
	];

	// oxfmt-ignore
	const hook = [
		0x48,                           // PHA
		0xa5, CSWH,                     // LDA CSWH
		0xc9, cn,                       // CMP #$Cn
		0xd0, 0x0c,                     // BNE notOutput
		0xa9, lo(COUT1), 0x85, CSWL,    // CSW = COUT1
		0xa9, hi(COUT1), 0x85, CSWH,
		0x68,                           // PLA
		0x4c, lo(COUT1), hi(COUT1),     // JMP COUT1
		0xa5, KSWH,                     // notOutput: LDA KSWH
		0xc9, cn,                       // CMP #$Cn
		0xd0, 0x0c,                     // BNE neither
		0xa9, lo(KEYIN), 0x85, KSWL,    // KSW = KEYIN
		0xa9, hi(KEYIN), 0x85, KSWH,
		0x68,                           // PLA
		0x4c, lo(KEYIN), hi(KEYIN),     // JMP KEYIN
		0x68,                           // neither: PLA
		0x4c, lo(COUT1), hi(COUT1),     // JMP COUT1
	];

	rom.set(head, 0);
	rom.set(hook, HOOK);
	rom.set(VIDEOCARD_ID, VIDEOCARD_ID_OFFSET);
	rom[VIDEOCARD_VERSION_OFFSET] = VIDEOCARD_VERSION;
}
