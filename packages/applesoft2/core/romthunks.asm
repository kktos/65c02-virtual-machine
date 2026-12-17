/*
 * The stub in main RAM (stub/stub.asm, the STUB segment of asoft2.asm) and its entries. The runtime sits in the
 * AUX language card (bank 1, from LC_ORG: ProDOS keeps its MLI in the main one), with the aux zero page and stack
 * (ALTZP): the stub switches them in and out. In the card the ROM is not mapped: a ROM routine is reached through a
 * thunk that maps the ROM, calls it, and maps the card back (ALTZP stays on). A, X, Y and the carry go through
 * both ways (only N, V, Z are lost).
 * The thunks' order here is the stub's (it asserts the addresses).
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

THUNKLEN		.equ	9				; BIT io::ROMON / JSR routine / JMP LCBACK
T_FIRST			.equ	STUB+$70		; the first thunk (after LCENTER, ROMGET and LCBACK)
T_HGR1			.equ	T_FIRST+0*THUNKLEN
T_HGR2			.equ	T_FIRST+1*THUNKLEN
T_HPOSN			.equ	T_FIRST+2*THUNKLEN
T_HPLOT0		.equ	T_FIRST+3*THUNKLEN
T_HGLIN			.equ	T_FIRST+4*THUNKLEN
T_DRAW0			.equ	T_FIRST+5*THUNKLEN
T_XDRAW0		.equ	T_FIRST+6*THUNKLEN
ROMGET			.equ	STUB+$58		; A = the ROM's byte at (SA),y
LCBACK			.equ	STUB+$5D		; maps the card back and returns (the thunks jump here)
WORKSPACEADDR	.equ	STUB+$64		; extension entry: Y selects a workspace field
T_LOG			.equ	T_FIRST+7*THUNKLEN
T_SQR			.equ	T_FIRST+8*THUNKLEN
T_EXP			.equ	T_FIRST+9*THUNKLEN
T_RND			.equ	T_FIRST+10*THUNKLEN
T_COS			.equ	T_FIRST+11*THUNKLEN
T_SIN			.equ	T_FIRST+12*THUNKLEN
T_TAN			.equ	T_FIRST+13*THUNKLEN
T_ATN			.equ	T_FIRST+14*THUNKLEN
T_FOUT			.equ	T_FIRST+15*THUNKLEN
FOUT			.equ	T_FOUT			; the FAC as text at $0100, ended by 0; A = 0, Y = 1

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
