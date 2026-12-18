/*
 * Fixed entry addresses and selectors for the main-RAM stub.
 * The banked services use the runtime's aux zero page and stack.
 */
				.once
STUBBASE		.equ	$BC00			; the stub's first page: its service table (dispatch-table.asm)
STUB			.equ	STUBBASE+$100	; the stub's code: the second of three pages below ProDOS' global page $BF00
STUBPAGES		.equ	3				; the pages it takes: table, code, then its variables (ASOFT2.SYSTEM marks them in the BITMAP)
STUBVARS		.equ	STUB+$100		; the variables (stub.asm): not in the file, main RAM
LISTER			.equ	$D000			; the lister's origin in aux language card bank 2
DIRECT			.equ	STUBVARS+$40	; the caller sets the mode before calling LCENTERADDR: 0 for RUN
MODE_LIST		.equ	1
MODE_DIRECT		.equ	2
DIRECT_FIRST	.equ	DIRECT+1		; the command line's LIST range: two 16-bit line numbers
DIRECT_LAST		.equ	DIRECT_FIRST+2
STACKTOP		.equ	$FF				; the aux stack's start
LC_ORG			.equ	$D000			; the runtime's origin (START)
LC_SHARED		.equ	$E000			; both banks share RAM from here on

DISPATCHADDR	.equ	STUB			; JSR followed by a one-byte selector
LCENTERADDR		.equ	STUB+3			; JSR with A/X holding the fast program address

; Y selectors for Service::Workspace. Keep their order in the address table in resident/resident.asm.
				.enum	WorkspaceField { Banks = 0, Header, IntegerBank, StringBank, ArrayBank }

/* Call the runtime with the program address in A/X, optionally loaded from a 16-bit pointer. */
				.macro	callstub ...pointer
					.assert	.len(pointer) <= 1, "callstub takes at most one program pointer"
					.if		.len(pointer) == 1
						lda		pointer[0]
						ldx		pointer[0]+1
					.end
					jsr		LCENTERADDR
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

; Machine-code extensions use $12 for workspace lookup.
				.enum	Service {
					HGR1 = 0, HGR2, HPOSN, HPLOT0, HGLIN, DRAW0, XDRAW0,
					LOG, SQR, EXP, RND, COS, SIN, TAN, ATN, FOUT,
					ListFout, List, Workspace = $12, RomGet
				}

				.macro	dispatch selector
					jsr		DISPATCHADDR
					.db		selector
				.end
