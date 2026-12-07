// The video card's ROM, its $Cn00-$CnFF space: what identifies it (docs/apple2/VIDEOCARD.md, Identification), and the
// console's hook (docs/apple2/VIDEOCARD.md, The console), the card's output in front of the //e's own.
// - The Pascal 1.1 firmware protocol's signature (Apple II Technical Note Misc #8): $Cn05 = $38, $Cn07 = $18,
//   $Cn0B = $01 (the generic signature), $Cn0C its device signature: class $A (special purpose, none of the
//   others: not class $8, the 80-column cards, which software would print through), ID $1. Its entry points
//   ($Cn0D-$Cn10: init, read, write, status) return IORESULT 3 (illegal I/O request) in X.
// - Its own: "VC" and the version of its registers and commands at $CnF0-$CnF2, this card and no other of class $A.
// - $Cn00, where PR#n / IN#n send COUT / RDKEY. IN#n (KSW at it, $Cn00): KSW pointed at $Cn05, on to the input.
//   Any other call is PR#n's (CSW at it, or DOS 3.3's and BASIC.SYSTEM's own vectors, which then pick CSW and KSW
//   up): the console initialised (a write to INIT, the card's), CSW pointed at $Cn07, KSW at $Cn05 (the input too,
//   as PR#3 does), the character printed through $Cn07. KSW taken from a ROM routine only (KEYIN, $C305, $Cn05: at
//   $C000 and up), not from a hook in RAM: Applesoft's own PR# (lowercase `pr#1`, which DOS 3.3 doesn't take) calls
//   $Cn00 with DOS's hooks in place, DOS not wrapping the call; its input hook overwritten, DOS would be gone.
// - $Cn07, the output entry (the Pascal signature's CLC, as the 80-column firmware's $C307): the character written to
//   CHAR, the card's (it takes the colour codes); TAKEN read: bit 7 set, taken, done; clear, on to the //e's
//   firmware: $C307 while the 80-column firmware is active (MODE, $4FB: bits $D6 clear, as the //e's ROM tests it),
//   COUT1 otherwise.
// - $Cn05, the input entry: in 80 columns (80VID), on to KEYIN (the 80-column firmware's: its cursor, ESC editing).
//   In 40, the card's firmware (its $C800-$CFFF ROM, video.card.firmware.ts): the //e's 40-column KEYIN, its cursor
//   the card's (CURSOR_ON: the card draws it over the cell at BASL + CH, blinking at the frame's pace, not the
//   CPU's: the //e's own blink counts the 6502's cycles, 4 MHz, 4 times as fast), and GETLN's line edited (insert
//   mode, INSERT the card's).

import { FIRMWARE_ORIGIN, videoCardFirmware } from "./video.card.firmware";

/** The device signature at $Cn0C: class $A (special purpose), ID $1 */
export const VIDEOCARD_PASCAL_ID = 0xa1;
/** "VC" at $CnF0-$CnF1 */
export const VIDEOCARD_ID_OFFSET = 0xf0;
export const VIDEOCARD_ID = [0x56, 0x43];
/**
 * The version of its registers and commands, at $CnF2. 1: the commands $01-$09, 128K of VRAM. 2: FONT ($0A), 256K of
 * VRAM (ADDR_HI's bit 1). 3: COLOURS ($0B). 4: COLOURS' TRACK, the console (PR#n). 5: the fonts numbered (FONT takes
 * one), TEXT ($0C). 6: the console's input
 * (PR#n hooks KSW too, the card's cursor). 7: the cursor's shape (CURSOR, $0D; the console's Ctrl-C). 8: the line
 * input's firmware ($C800-$CFFF: insert mode, Open-Apple-E; INSERT at $CnFD)
 */
export const VIDEOCARD_VERSION_OFFSET = 0xf2;
export const VIDEOCARD_VERSION = 8;

const CSWL = 0x36;
const CSWH = 0x37;
const KSWL = 0x38;
const KSWH = 0x39;
const COUT1 = 0xfdf0;
const KEYIN = 0xfd1b;
const RD80VID = 0xc01f;

const MSLOT = 0x7f8;
const MODE = 0x4fb;
const MODE_INACTIVE = 0xd6;
const FIRMWARE_80COL_OUT = 0xc307;

/** Written: the console initialised (PR#n) */
export const VIDEOCARD_INIT_OFFSET = 0xf8;
/** Written: a character sent to the card's output */
export const VIDEOCARD_CHAR_OFFSET = 0xf9;
/** Read: bit 7 set, the last character taken by the card (a colour code); clear, for the //e's firmware */
export const VIDEOCARD_TAKEN_OFFSET = 0xfa;
/** Written: the cursor on, at BASL + CH (the card reads them); the value, the character under it */
export const VIDEOCARD_CURSOR_ON_OFFSET = 0xfb;
/** Written: the cursor off */
export const VIDEOCARD_CURSOR_OFF_OFFSET = 0xfc;

/** Read: bit 7 set, the line input in insert mode; written, the mode set from bit 7 (the firmware's Open-Apple-E) */
export const VIDEOCARD_INSERT_OFFSET = 0xfd;

const PASCAL_ERROR = 0x12;
const HOOK = 0x15;
const OUTPUT = 0x48;
const INPUT = 0x70;
/** The firmware's print (in `input`) */
const PRINT = INPUT + 0x15;

const lo = (word: number) => word & 0xff;
const hi = (word: number) => word >> 8;

/** Its $C800-$CFFF ROM for slot `slot`: the firmware, the line input */
export function writeVideoCardFirmware(rom: Uint8Array, slot: number) {
	const cn = 0xc000 + slot * 0x100;
	rom.set(
		videoCardFirmware(slot, {
			print: cn + PRINT,
			insert: cn + VIDEOCARD_INSERT_OFFSET,
			cursorOn: cn + VIDEOCARD_CURSOR_ON_OFFSET,
			cursorOff: cn + VIDEOCARD_CURSOR_OFF_OFFSET,
		}),
	);
}

/** Its ROM for slot `slot` (its code jumps within $Cn00-$CnFF), written into `rom` (256 bytes) */
export function writeVideoCardRom(rom: Uint8Array, slot: number) {
	const cn = 0xc0 + slot;
	rom.fill(0);

	// oxfmt-ignore
	const head = [
		0x4c, HOOK, cn,                 // $00: JMP hook
		0x00, 0x00,                     // $03
		0x38,                           // $05: SEC          the Pascal signature; the input entry, on at $08
		0x90,                           // $06: BCC (never: carry set), its offset the next byte
		0x18,                           // $07: CLC          the Pascal signature; the output entry
		0x4c, OUTPUT, cn,               // $08: JMP output   carry set: input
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
		0xa5, KSWL,                     // LDA KSWL
		0xd0, 0x0e,                     // BNE print
		0xa5, KSWH,                     // LDA KSWH
		0xc9, cn,                       // CMP #$Cn
		0xd0, 0x08,                     // BNE print       IN#n: KSW at $Cn00
		0xa9, 0x05, 0x85, KSWL,         // KSW = $Cn05
		0x68,                           // PLA
		0x4c, INPUT, cn,                // JMP input
		0x8d, VIDEOCARD_INIT_OFFSET, cn,// print: STA INIT     the console initialised
		0xa9, 0x07, 0x85, CSWL,         // CSW = $Cn07
		0xa9, cn, 0x85, CSWH,
		0xa5, KSWH,                     // LDA KSWH
		0xc9, 0xc0,                     // CMP #$C0
		0x90, 0x08,                     // BCC keep        a hook in RAM (DOS's): left alone
		0xa9, 0x05, 0x85, KSWL,         // KSW = $Cn05     the input too, as PR#3
		0xa9, cn, 0x85, KSWH,
		0x68,                           // keep: PLA
		0x4c, 0x07, cn,                 // JMP $Cn07       the character printed
	];

	// oxfmt-ignore
	const output = [
		0xb0, 0x19,                     // BCS input
		0x8d, VIDEOCARD_CHAR_OFFSET, cn,// STA CHAR        the card sees it
		0x2c, VIDEOCARD_TAKEN_OFFSET, cn,// BIT TAKEN
		0x30, 0x10,                     // BMI done        a colour code
		0x48,                           // PHA
		0xad, lo(MODE), hi(MODE),       // LDA MODE
		0x29, MODE_INACTIVE,            // AND #$D6
		0xd0, 0x04,                     // BNE cout1       the 80-column firmware inactive
		0x68,                           // PLA
		0x4c, lo(FIRMWARE_80COL_OUT), hi(FIRMWARE_80COL_OUT), // JMP $C307
		0x68,                           // cout1: PLA
		0x4c, lo(COUT1), hi(COUT1),     // JMP COUT1
		0x60,                           // done: RTS
		0x4c, INPUT, cn,                // input: JMP input
	];

	// RDKEY's: A the character under the cursor, the cell holding it flashing. 40 columns: the firmware's (MSLOT set,
	// $CFFF releasing any other $C800 ROM, this page's next fetch selecting the card's)
	// oxfmt-ignore
	const input = [
		0x2c, lo(RD80VID), hi(RD80VID), // BIT RD80VID
		0x30, 0x0d,                     // BMI keyin       80 columns: the firmware's
		0x48,                           // PHA
		0xa9, cn,                       // LDA #$Cn
		0x8d, lo(MSLOT), hi(MSLOT),     // STA MSLOT       an interrupt's handler gives the $C800 space back
		0x68,                           // PLA
		0x2c, 0xff, 0xcf,               // BIT $CFFF
		0x4c, lo(FIRMWARE_ORIGIN), hi(FIRMWARE_ORIGIN), // JMP $C800  the firmware
		0x4c, lo(KEYIN), hi(KEYIN),     // keyin: JMP KEYIN
		// print: the firmware's character out through the card's output, its $C800 space taken back after ($C307
		// selects the 80-column firmware's)
		0x20, 0x07, cn,                 // JSR $Cn07
		0x2c, 0xff, 0xcf,               // BIT $CFFF
		0x60,                           // RTS
	];

	rom.set(head, 0);
	rom.set(hook, HOOK);
	rom.set(output, OUTPUT);
	rom.set(input, INPUT);
	rom.set(VIDEOCARD_ID, VIDEOCARD_ID_OFFSET);
	rom[VIDEOCARD_INSERT_OFFSET] = 0;
	rom[VIDEOCARD_VERSION_OFFSET] = VIDEOCARD_VERSION;
}
