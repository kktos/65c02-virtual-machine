/*
 * Fixed entry addresses and selectors for the main-RAM stub.
 * The banked services use the runtime's aux zero page and stack.
 */
				.once
STUB			.equ	$BD00			; the stub: LCENTER first, 2 pages just under ProDOS' global page $BF00 (this constant and the tests' STUB move it)
STUBPAGES		.equ	2				; the pages it takes, code then its variables (ASOFT2.SYSTEM marks them in the BITMAP)
STUBVARS		.equ	STUB+$100		; the variables (stub.asm): not in the file, main RAM
LISTER			.equ	$D000			; the lister's origin in aux language card bank 2
DIRECT			.equ	STUBVARS+$40	; the caller sets the mode before JSR STUB: 0 for RUN
MODE_LIST		.equ	1
MODE_DIRECT		.equ	2
DIRECT_FIRST	.equ	DIRECT+1		; the command line's LIST range: two 16-bit line numbers
DIRECT_LAST		.equ	DIRECT_FIRST+2
STACKTOP		.equ	$FF				; the aux stack's start
LC_ORG			.equ	$D000			; the runtime's origin (START)
LC_SHARED		.equ	$E000			; both banks share RAM from here on

ROMGET			.equ	STUB+$58		; A = the ROM's byte at (SA),y
LCBACK			.equ	STUB+$5D		; restore bank 1
WORKSPACEADDR	.equ	STUB+$64		; extension entry: Y selects a workspace field
DISPATCHADDR	.equ	STUB+$67		; JSR followed by a one-byte selector

; Public selectors for WORKSPACEADDR. Keep their order in the address table in cli/cli.asm.
				.enum	WorkspaceField { Banks = 0, Header, IntegerBank, StringBank, ArrayBank, Count }

/* Call the runtime with the program address in A/X, optionally loaded from a 16-bit pointer. */
				.macro	callstub ...pointer
					.assert	.len(pointer) <= 1, "callstub takes at most one program pointer"
					.if		.len(pointer) == 1
						lda		pointer[0]
						ldx		pointer[0]+1
					.end
					jsr		stub::LCENTER
				.end

				.struct	ServiceEntry {
Target			.word
Flags			.byte
				}

MAP_RAM			.equ	%0000_0000
MAP_ROM			.equ	%1000_0000
MAP_LC1			.equ	%0100_0000
MAP_LC2			.equ	%1100_0000
RETURN_LC2		.equ	%0000_0010

				.enum	Service {
					HGR1 = 0, HGR2, HPOSN, HPLOT0, HGLIN, DRAW0, XDRAW0,
					LOG, SQR, EXP, RND, COS, SIN, TAN, ATN, FOUT,
					ListFout, List, Workspace
				}

				.macro	dispatch selector
					jsr		stub::DISPATCH
					.db		selector
				.end
