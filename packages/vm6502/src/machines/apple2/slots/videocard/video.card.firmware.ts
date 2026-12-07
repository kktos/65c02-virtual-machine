// The video card's firmware, its $C800-$CFFF ROM (docs/apple2/VIDEOCARD.md, The line input): the console's 40-column
// input, which $Cn05 hands over to (video.card.rom.ts), MSLOT set and the $C800 space the card's. A 65C02 listing,
// assembled for the card's slot by the mini-assembler.
//
// - A key read: the card's cursor on (CURSOR_ON) while it is waited for, RNDL / RNDH counting as KEYIN does.
// - Read for GETLN (RDCHAR's return address $FD37, then GETLN's $FD77, on the stack: under DOS 3.3 or BASIC.SYSTEM
//   their input hook's frame first), the line edited, GETLN doing the rest: X is its index in its buffer ($200),
//   the line's characters there and on screen. The firmware keeps the line's end (END) and edits the buffer
//   beyond X, which GETLN doesn't look at, the screen with it:
//   - Open-Apple-E: insert / replace (INSERT, the card's: the cursor's look). In insert mode, a character typed
//     inside the line moves the rest right (in the buffer; on screen at the next read, once GETLN has printed it).
//   - ← at the line's start: nothing (GETLN would start a new line). Else on to GETLN, the character it overwrites
//     with ← ($200,X) put back at the next read.
//   - In insert mode, DELETE (the host's Backspace): the character left of the cursor taken out: ← sent, then at
//     the next read the character there out. Ctrl-D (the host's Delete): the character under the cursor out, the
//     rest moved left. In replace mode, DELETE is a ←, Ctrl-D nothing.
//   - Return inside the line: → sent until its end (GETLN takes the characters from the screen), then Return.
//   - Esc (the //e's escape editing moves the cursor anywhere), Ctrl-X: the line's end forgotten.
//   A new line: X at 0 elsewhere than where the line started. Its state in the slot's screen holes.
// - Any other read (GET, a program's RDKEY, the escape editing's): the key, as KEYIN gives it.
// Back to the caller: A the key, X kept, Y = CH; the cell under the cursor as it was (RDKEY made it flash).

import { assembleListing } from "@/lib/mini-assembler/listing";

/** The firmware's place, $C800-$CFFF */
export const FIRMWARE_ORIGIN = 0xc800;
export const FIRMWARE_SIZE = 0x800;

/** The ROM's routines it uses (video.card.rom.ts) */
export interface FirmwareLinks {
	/** $CnXX: a character printed through the card's output ($Cn07), the $C800 space taken back */
	print: number;
	/** $CnXX: read, bit 7 the insert mode; written, set from bit 7 */
	insert: number;
	cursorOn: number;
	cursorOff: number;
}

// oxfmt-ignore
const LISTING = `
EDITOR:	LDY CH			; RDKEY made the cell flash: the character put back
	PHA
	LDA (BASL),Y		; read first: the console keeps its colours
	PLA
	STA (BASL),Y
	JSR ISLINE
	BCS LINE
	JMP GETKEY		; another read: the key

; Carry set when GETLN reads: RDCHAR's return address, then GETLN's, on the stack (X kept)
ISLINE:	STX TEMP
	TSX
:NEXT	INX
	BEQ :NO
	LDA $100,X
	CMP #$37
	BNE :NEXT
	LDA $101,X
	CMP #$FD
	BNE :NEXT
	LDA $102,X
	CMP #$77
	BNE :NEXT
	LDA $103,X
	CMP #$FD
	BNE :NEXT
	LDX TEMP
	SEC
	RTS
:NO	LDX TEMP
	CLC
	RTS

; A key: the card's cursor on the character under it while waited for. A the key, the strobe cleared, Y = CH
GETKEY:	LDY CH
	LDA (BASL),Y
	STA CURSORON
:WAIT	INC RNDL
	BNE :KEY
	INC RNDH
:KEY	LDA KBD
	BPL :WAIT
	STA CURSOROFF
	BIT KBDSTRB
	LDY CH
	RTS

; GETLN's read, X its index
LINE:	STX TEMP
	TXA			; a new line: X at 0, not where the line started
	BNE :SAME
	LDA BASL
	CMP STARTL
	BNE :NEW
	LDA BASH
	CMP STARTH
	BNE :NEW
	LDA CH
	CMP STARTCH
	BEQ :SAME
:NEW	LDA BASL
	STA STARTL
	LDA BASH
	STA STARTH
	LDA CH
	STA STARTCH
	LDA #0
	STA END
	STA FLAGS
:SAME	BIT FLAGS		; ← sent: the character GETLN overwrote with it put back
	BPL :KEPT
	LDA SAVED
	STA $201,X
	LDA FLAGS
	AND #$7F
	STA FLAGS
:KEPT	CPX END			; past the end (typed, →): the end there
	BCC :INSIDE
	STX END
:INSIDE	BIT FLAGS		; a character inserted: the rest printed again, after it
	BVC :DRAWN
	LDA FLAGS
	AND #$BF
	STA FLAGS
	CLC
	JSR TAIL
:DRAWN	LDA FLAGS		; DELETE: ← sent, now the character there out
	AND #$10
	BEQ :FINISH
	LDA FLAGS
	AND #$EF
	STA FLAGS
	JMP :DEL
:FINISH	LDA FLAGS		; Return inside the line: → to its end, then Return
	AND #$20
	BEQ :READ
	CPX END
	BCC :RIGHT
	JMP :CR
:RIGHT	LDA #$95
	LDY CH
	RTS

:READ	JSR GETKEY
	BIT OPENAPPLE		; Open-Apple-E: insert / replace
	BPL :PLAIN
	PHA
	AND #$DF
	CMP #$C5
	BEQ :TOGGLE
	PLA
:PLAIN	CMP #$FF
	BEQ :BACK
	CMP #$84
	BEQ :FWD
	CMP #$88
	BEQ :LEFT
	CMP #$8D
	BEQ :RETURN
	CMP #$98
	BEQ :FORGET
	CMP #$9B
	BEQ :FORGET
	CMP #$95
	BEQ :DONE
	JMP :CHAR
:DONE	LDY CH
	RTS

:TOGGLE	PLA
	LDA INSERT
	EOR #$80
	STA INSERT
	BRA :READ

:FWD	BIT INSERT		; Ctrl-D, insert mode only (replace: nothing)
	BPL :READ
	JMP :DEL

:BACK	BIT INSERT		; DELETE, insert mode only (replace: a ←)
	BPL :LEFT
	CPX #0			; ←, then the character out (at the start: nothing)
	BEQ :READ
	LDA FLAGS
	ORA #$10
	STA FLAGS
:LEFT	CPX #0			; at the start: nothing
	BEQ :READ
	LDA $200,X
	STA SAVED
	LDA FLAGS
	ORA #$80
	STA FLAGS
	LDA #$88
	BRA :DONE

:RETURN	CPX END
	BCS :CR
	LDA FLAGS
	ORA #$20
	STA FLAGS
	LDA #$95
	BRA :DONE
:CR	LDA #$FF		; the line done: the next one new
	STA STARTCH
	LDA #0
	STA END
	STA FLAGS
	LDA #$8D
	BRA :DONE

:FORGET	STX END			; Esc, Ctrl-X: the line's end forgotten
	PHA
	LDA #0
	STA FLAGS
	PLA
	BRA :DONE

:DEL	CPX END			; Ctrl-D: the character under the cursor out
	BCC :DELETE
	JMP :READ
:DELETE	TXA
	TAY
:MOVE	INY
	CPY END
	BEQ :MOVED
	LDA $200,Y
	STA $1FF,Y
	BRA :MOVE
:MOVED	DEC END
	SEC
	JSR TAIL
	JMP :READ

:CHAR	BIT INSERT		; a character: in insert mode, inside the line, the rest moved right
	BPL :OUT
	CPX END
	BCS :OUT
	LDY END
	CPY #$F7		; the buffer full: typed over
	BCS :OUT
	PHA
:SHIFT	CPY TEMP
	BEQ :SHIFTED
	LDA $1FF,Y
	STA $200,Y
	DEY
	BRA :SHIFT
:SHIFTED INC END
	LDA FLAGS
	ORA #$40
	STA FLAGS
	PLA
:OUT	LDY CH
	RTS

; The line from X to its end printed, then a space (carry set: a character taken out), the cursor back
TAIL:	PHP
	LDY TEMP
:CHAR	CPY END
	BCS :END
	LDA $200,Y
	JSR PUT
	INY
	BRA :CHAR
:END	PLP
	BCC :BACK
	LDA #$A0
	JSR PUT
	INY
:BACK	CPY TEMP
	BEQ :BACKED
	LDA #$88
	JSR PUT
	DEY
	BRA :BACK
:BACKED	RTS

PUT:	PHX
	PHY
	JSR PRINT
	PLY
	PLX
	RTS
`;

const cache = new Map<number, Uint8Array>();

/** The firmware for slot `slot`, `links` its ROM's routines: 2K, the space after the code 0 */
export function videoCardFirmware(slot: number, links: FirmwareLinks): Uint8Array {
	let rom = cache.get(slot);
	if (rom) return rom;
	// The slot's screen holes: $0478 + slot, $04F8 + slot... ($07F8 + slot left alone)
	const hole = (index: number) => 0x478 + index * 0x80 + slot;
	const code = assembleListing(FIRMWARE_ORIGIN, LISTING.replace(/\t/g, " "), {
		CH: 0x24,
		BASL: 0x28,
		BASH: 0x29,
		RNDL: 0x4e,
		RNDH: 0x4f,
		KBD: 0xc000,
		KBDSTRB: 0xc010,
		OPENAPPLE: 0xc061,
		PRINT: links.print,
		INSERT: links.insert,
		CURSORON: links.cursorOn,
		CURSOROFF: links.cursorOff,
		END: hole(0),
		SAVED: hole(1),
		FLAGS: hole(2),
		STARTL: hole(3),
		STARTH: hole(4),
		STARTCH: hole(5),
		TEMP: hole(6),
	});
	rom = new Uint8Array(FIRMWARE_SIZE);
	rom.set(code);
	cache.set(slot, rom);
	return rom;
}
