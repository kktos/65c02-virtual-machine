/*
 * EDIT's compiler (PLAN.md, Compile): the text in the gap buffer to the fast form, in EDIT.AUX with the editor.
 *   - tokenizer.asm: a line's text to tokens (ROM rules, fast token numbers);
 *   - index.asm: the lines' numbers and texts, sorted;
 *   - scan.asm and data.asm: a line's tokens to its fast form, counted (pass 1) or written to main RAM (pass 2);
 *   - names.asm: the variables' uses, then their slots;
 *   - passes.asm: COMPILE, the passes, the layout and the header.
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
OUT				.equ	EDIT_ZP+16		; main RAM: where the fast form's next byte goes
DOUT			.equ	EDIT_ZP+18		; main RAM: the DATA table's next entry
ENTRY			.equ	EDIT_ZP+20		; an index entry
NAME			.equ	EDIT_ZP+22		; a name table entry
CURSOR			.equ	EDIT_ZP+24		; a second index or name entry
				.assert	CURSOR+2 <= EDIT_ZP+EDIT_ZP_SIZE, "the compiler's zero page outgrows the save area"

/* An index entry: the line's number, its text (after the number), then its size (pass 1) or address (layout). */
				.enum	IndexEntry { Number = 0, Text = 2, Address = 4, Size = 6 }
INDEX_ENTRY		.equ	IndexEntry::Size
/* A name entry: its class (RANKED once it has its slot), its two characters (the second 0 if none), uses, slot. */
				.enum	NameEntry { Class = 0, Char1, Char2, Uses, Slot = 5, Size }
NAME_ENTRY		.equ	NameEntry::Size
RANKED			.equ	$80
CLASS_MASK		.equ	$7F

/* Aux RAM: the scratch area, from AUX_SCRATCH to the stub's pages. */
LINEBUF			.equ	AUX_SCRATCH		; a line's tokens, then a 0 (the scanner's sentinel)
LINEBUF_MAX		.equ	PAGE_SIZE-1		; over LINE_MAX: a long row fails at its end, not past LINEBUF
INDEX			.equ	LINEBUF+PAGE_SIZE	; the lines, sorted by number
INDEX_MAX		.equ	1024
INDEX_END		.equ	INDEX+INDEX_MAX*INDEX_ENTRY
NAMES			.equ	INDEX_END		; the names, in order of first appearance
NAMES_END		.equ	STUB_FIRST_PAGE
				.assert	NAMES+NAME_ENTRY <= NAMES_END, "no room for the name table"

/* The variable classes, in the fast form's order: the slot markers are FastMarker::RealVar plus the class. */
				.enum	VarClass { Real = 0, Int, Str, RealArray, IntArray, StrArray, Fn, Count }
ARRAY_CLASS		.equ	VarClass::RealArray-VarClass::Real
				.assert	FastMarker::RealVar+VarClass::Fn == FastMarker::FnName, "FnName follows the slot markers"

/* The fast form */
HEADER_SLOTS	.equ	8				; the header: magic (2), lines, DATA table, name table (2 each), slots, end (2)
HEADER_SIZE		.equ	HEADER_SLOTS+VarClass::Count+2
TABLE_ENTRY		.equ	4				; class, two characters, slot
TABLE_END		.equ	$FF
DATA_ENTRY		.equ	4				; the item's records' address, the line's number
DATA_TABLE_END	.equ	2				; a word 0
DATA_ADDRESS	.equ	2				; after DATA: the address after its records
LINE_OVERHEAD	.equ	5				; next (2), number (2), the $00 at the end
LINE_END		.equ	0
MAX_LINE		.equ	63999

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
TOK_INT			.equ	fastToken("INT")
TOK_RUN			.equ	fastToken("RUN")
TOK_DEFINT		.equ	fastToken("DEFINT")
AT_NEXT			.equ	2				; the character after AT
ATN_LEN			.equ	3
LETTERS			.equ	26

				.enum	RowKind { Blank = 0, Continuation, Line }	; Blank 0: tested by Z
				.enum	CompileError
					Syntax = 1			; no line number, or an indented row that no REM continues
					TooLong				; a line over LINE_MAX bytes of tokens
					BadLineNumber		; over MAX_LINE
					BadTarget			; a GOTO, GOSUB, RUN or THEN to a hex number
					BadHex				; a hex literal: no digit, over $FFFF, or a letter or `.` after it
					BadDefint			; DEFINT's ranges
					TooManyNames		; 256 names in a class, or the name table full
					TooManyLines		; over INDEX_MAX lines
					OutOfMemory			; the fast form ends past LIMIT
					Overflow			; a real over the float's range
				.end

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
				.include	"index.asm"
				.include	"scan.asm"
				.include	"data.asm"
				.include	"real.asm"
				.include	"names.asm"
				.include	"passes.asm"

				.segment	EDITAUX
				.namespace	compiler

/* The compiler's input */
BASE:			.dw		0				; main RAM: where the fast form goes (LOADAT)
LIMIT:			.dw		0				; main RAM: the fast form ends at or below it
TEXTEND:		.dw		0				; the CR after the text's last character (a sentinel)

/* The compiler's state */
ERRSP:			.db		0				; the stack pointer FAIL returns with: set by the entry
ERRCODE:		.db		0				; the CompileError
ERRPTR:			.dw		0				; where it is in the text
TOKLEN:			.db		0				; the tokens in LINEBUF
KWLEN:			.db		0				; the keyword's length in the text
CHAR:			.db		0				; the text's character being matched
AMPERSAND:		.db		0				; FLAG_ON after `&` in the statement: no hex literal, no REM continuation
QUOTED:			.db		0				; FLAG_ON inside quotes
CONTROW:		.dw		0				; the line's REM's first continuation row, in the text (its high byte 0 if none)

MODE:			.db		0				; FLAG_ON: the scanner writes to main RAM; 0: it counts (LINESIZE)
LINESIZE:		.dw		0				; the line's bytes so far, from its first item
LINESAVE:		.dw		0				; LINESIZE while a DATA item's records are measured
INDEXTOP:		.dw		0				; the index's end
LINECOUNT:		.dw		0				; the lines in the index, deleted ones gone (pass 1)
SEEN:			.db		0				; FLAG_ON once a line is indexed: an indented row after it is not an error
NUMBER:			.ds		3				; a decimal or hex number; its third byte DIGIT10's overflow
OVER:			.db		0				; FLAG_ON when NUMBER overflowed
TMP:			.dw		0
ADDR:			.dw		0				; LOOKUP's result, a DATA item's address
BLO:			.dw		0				; LOOKUP's bounds, in entries
BHI:			.dw		0
MID:			.dw		0

NAMETOP:		.dw		0				; the name table's end
NAMECOUNT:		.dw		0
CLASSCOUNT:		.ds		VarClass::Count	; the names of each class: the header's slots
NCLASS:			.db		0				; a name's class
CHAR1:			.db		0				; a name's characters
CHAR2:			.db		0
REAL1:			.db		0				; the parameter of the DEF FN being scanned (REAL1 0 if none): real
REAL2:			.db		0
DEFINTS:		.ds		LETTERS			; FLAG_ON for the letters DEFINT made integer, from there on in the source
ONLIST:			.db		0				; FLAG_ON after ON in the statement: GOTO and GOSUB take a list
JUMP:			.db		0				; the GOTO, GOSUB or RUN being scanned
POS:			.db		0				; an index in LINEBUF
STOP:			.db		0				; the index of a statement's end
SLOT:			.db		0
BESTUSES:		.dw		0

DATACOUNT:		.dw		0				; the DATA items
DATAEND:		.db		0				; the index of the DATA text's end
FIELD:			.db		0				; a DATA field's first character
FIELDEND:		.db		0				; its end (a comma or DATAEND)
OPENQUOTE:		.db		0				; a quoted field's opening quote
TEXTSTART:		.db		0				; EMITTEXT's bounds
TEXTSTOP:		.db		0
SIGNIFICANT:	.db		0				; a byte field's digits, leading zeros not counted
DOTSEEN:		.db		0				; FLAG_ON after a real's `.`
REALMODE:		.db		0				; FLAG_ON: DATA's rules (READREAL)
REALSP:			.db		0				; the stack pointer float::FLOAT_OVERFLOW returns with
REALPOS:		.db		0				; READREAL's next character in LINEBUF
REALSTOP:		.db		0				; the character READREAL stopped at, 0 at the field's end
DECIMALS:		.db		0				; the digits after the `.`
EXPONENT:		.db		0				; the `E`'s value, 100 at most
EXPNEG:			.db		0				; FLAG_ON: the `E` is negative
NEGATIVE:		.db		0				; FLAG_ON: DATA's `-`
DIGIT:			.db		0
SCALE:			.dw		0				; the powers of ten to apply: MUL10 above 0, DIV10 below
REALBUF:		.ds		float::REAL_SIZE	; MOVMF's packed real
RECLEN:			.dw		0				; a DATA item's records' length

TABLEAT:		.dw		0				; the layout
DATAAT:			.dw		0
LINESAT:		.dw		0
ENDAT:			.dw		0

				.end	namespace
