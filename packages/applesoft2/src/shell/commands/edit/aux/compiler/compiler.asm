/*
 * EDIT's compiler (PLAN.md, Compile): the text in the gap buffer to the fast form, in EDIT.AUX with the editor. Its
 * parts: the line tokenizer (tokenizer.asm), then (phase 3b-3d) the index, the passes, and the commit.
 * An error goes to FAIL, which returns from the compiler's entry (the one that set ERRSP) with C set, ERRCODE and
 * ERRPTR (where to put the cursor) set.
 */
				.include	"../../../../../lib/fast-form/fast-markers.asm"
				.include	"../../../../../lib/fast-form/tokens.asm"

				.segment	EDITAUX
				.namespace	compiler

/* The zero page (main's, after the editor's, saved by BIN/EDIT): pointers only. */
SRC				.equ	EDIT_ZP+10		; the text being read
ROW				.equ	EDIT_ZP+12		; a row's start, looking ahead
KWPTR			.equ	EDIT_ZP+14		; the keyword table's entry
				.assert	KWPTR+2 <= EDIT_ZP+EDIT_ZP_SIZE, "the compiler's zero page outgrows the save area"

/* Aux RAM: the scratch area. */
LINEBUF			.equ	AUX_SCRATCH		; a line's tokens
LINEBUF_MAX		.equ	PAGE_SIZE-1		; with a REM's continuation rows; LINE_MAX before them

/* Characters */
CR				.equ	$0D
TAB				.equ	$09
SPACE			.equ	' '
ASCII_MASK		.equ	$7F
CASE_MASK		.equ	$DF				; lower case to upper
FLAG_ON			.equ	$80

LINE_MAX		.equ	239				; the ROM's longest line, in tokens
KWTABLE_END		.equ	0
TOK_PRINT		.equ	fastToken("PRINT")
TOK_ATN			.equ	fastToken("ATN")
AT_NEXT			.equ	2				; the character after AT
ATN_LEN			.equ	3

				.enum	RowKind { Blank = 0, Continuation, Line }	; Blank 0: tested by Z
				.enum	CompileError { Syntax = 1, TooLong }

/* incw, copyw: the editor's macros (macros are global). */

/**
 * Stops the compile: back to the caller of the entry that set ERRSP, with C set.
 * @in A - The CompileError.
 * @in ERRPTR - Where in the text.
 */
FAIL:
				sta		ERRCODE
				ldx		ERRSP
				txs
				sec
				rts

				.end	namespace

				.include	"tokenizer.asm"

				.segment	EDITAUX
				.namespace	compiler

/* The compiler's state */
TEXTEND:		.dw		0				; the CR after the text's last character (a sentinel)
ERRSP:			.db		0				; the stack pointer FAIL returns with: set by the entry
ERRCODE:		.db		0				; the CompileError
ERRPTR:			.dw		0				; where it is in the text
TOKLEN:			.db		0				; the tokens in LINEBUF
KWLEN:			.db		0				; the keyword's length in the text
CHAR:			.db		0				; the text's character being matched
AMPERSAND:		.db		0				; FLAG_ON after `&` in the statement: no hex literal, no REM continuation
QUOTED:			.db		0				; FLAG_ON inside quotes in DATA

				.end	namespace
