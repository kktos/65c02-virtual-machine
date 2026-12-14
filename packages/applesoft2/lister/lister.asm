/*
 * Applesoft2's lister: LIST, from the fast form (docs/APPLESOFT2.md). The keywords come from its own table, the
 * variables from the header's declaration table, and the numbers from their binary values. What the fast form dropped
 * stays dropped: a REM's text, a variable's characters past the second, how a number was typed (1.5E3 is 1500), and THEN GOTO n
 * lists as THEN n.
 *
 * It lives in main RAM, at LISTER (the LISTER segment of asoft2.asm, installed beside the command line by the loader):
 * the runtime's card is full. The runtime's LIST statement and the command line's LIST call it with the aux zero page in
 * place (ALTZP: the stub's), so it reads the runtime's own: HDR (the program), LSTART and LEND (the range of lines).
 * Lines start with a space, the number, and a space. Keywords are spaced except at a function's opening parenthesis
 * and to the left of an assignment's '='. A line wraps at column LIST_WRAP, indented by LIST_INDENT.
 */

LIST_WRAP		.equ	33
LIST_INDENT		.equ	5
TK_FOR			.equ	$81
TK_DATA			.equ	$83
TK_LET			.equ	$AA
TK_DEF			.equ	$B8
FM_INT8			.equ	$EB				; the fast form's markers
FM_INT16		.equ	$EC
FM_REAL			.equ	$ED
FM_VAR			.equ	$EE				; $EE-$F0 a simple variable, $F1-$F3 an array
FM_ESCAPE		.equ	$F4
FM_STRING		.equ	$F5
FM_FN			.equ	$F6
CLASS_FN		.equ	6
HDR_LINES		.equ	2				; the header's offsets: the first line, the declaration table
HDR_NAMES		.equ	6
TABLE_END		.equ	$FF
TABLE_ENTRY		.equ	4				; class, the 2 characters, the slot
TABLE_SLOT		.equ	3
LINE_HEAD		.equ	4				; a line: its next line, its number
TARGET_ADDR		.equ	2				; a jump's address, before the line number
REAL_BYTES		.equ	5
HIGHBIT			.equ	$80
SPACE			.equ	$A0
FOUTBUF			.equ	$0100
LCLASS			.equ	L				; the variable being named: its class, its slot
LSLOT			.equ	L+1
TOKNO			.equ	TMP				; the keyword, the length of a text
ASSIGN			.equ	PTR				; 0 statement start, $FF other, 1 + depth in an assignment target

LISTSTART:
				ldy		#HDR_LINES		; the first line
				lda		(HDR),y
				sta		LPT
				iny
				lda		(HDR),y
				sta		LPT+1
				beq		:done			; a program with no line
:each
				ldy		#2
				lda		(LPT),y
				sta		V0
				iny
				lda		(LPT),y
				sta		V1
				lda		LEND			; beyond the range: done
				cmp		V0
				lda		LEND+1
				sbc		V1
				bcc		:done
				lda		V0				; before it: next
				cmp		LSTART
				lda		V1
				sbc		LSTART+1
				bcc		:next
				jsr		LISTLINE
:next
				lda		(LPT)
				tax
				ldy		#1
				lda		(LPT),y
				beq		:done			; the last line's next is 0
				sta		LPT+1
				stx		LPT
				bra		:each
:done
				rts

/* the line at LPT (V0/V1 = its number) */
LISTLINE:
				lda		CH				; from the start of a line
				beq		:start
				lda		#CR
				jsr		COUT
:start
				lda		#SPACE
				jsr		PUTCH
				jsr		PRINT16
				lda		#SPACE
				jsr		PUTCH
				clc						; DA = the line's items
				lda		LPT
				adc		#LINE_HEAD
				sta		DA
				lda		LPT+1
				adc		#0
				sta		DA+1
				stz		ASSIGN
:body
				lda		CH
				cmp		#LIST_WRAP
				bcc		:fits
				lda		#CR
				jsr		COUT
				lda		#LIST_INDENT
				sta		CH
:fits
				jsr		GETDA
				cmp		#0
				beq		:end
				jsr		LISTCONTEXT
				bcs		:equals
				cmp		#HIGHBIT
				bcs		:marked
:plain
				ora		#HIGHBIT
				jsr		PUTCH
				bra		:body
:equals
				lda		#'='+HIGHBIT
				jsr		COUT
				lda		#SPACE
				jsr		COUT
				bra		:body
:end
				lda		#CR
				jmp		COUT
:marked
				cmp		#M_DEFINT
				beq		:keyword
				cmp		#FM_INT8
				bcs		:constant
:keyword
				sta		TOKNO			; a keyword
				jsr		PRTOKEN
				lda		TOKNO
				cmp		#TOK_THEN
				bne		:notthen
				lda		(DA)			; THEN n is compiled as THEN GOTO n
				cmp		#TOK_GOTO
				bne		:body
				jsr		GETDA
				jsr		TARGET
				bra		:body
:notthen
				cmp		#TOK_GOTO
				beq		:jump
				cmp		#TOK_GOSUB
				beq		:jump
				cmp		#TK_DATA
				bne		:body
				jsr		LISTDATA
				jmp		:body
:jump
				jsr		TARGET
:more									; ON x GOTO a,b,c: the commas stay, each followed by a target
				lda		(DA)
				cmp		#','
				bne		:body
				jsr		GETDA
				lda		#','+HIGHBIT
				jsr		PUTCH
				jsr		TARGET
				bra		:more
:constant
				cmp		#FM_INT8
				bne		:notint8
				jsr		PRINTBYTE
				jmp		:body
:notint8
				cmp		#FM_INT16
				bne		:notint16
				jsr		GETDA
				sta		V0
				jsr		GETDA
				sta		V1
				jsr		PRINT16
				jmp		:body
:notint16
				cmp		#FM_REAL
				bne		:notreal
				ldx		#REAL_BYTES
				jsr		PRREAL
				jmp		:body
:notreal
				cmp		#FM_STRING
				bne		:notstring
				jsr		PRSTRING
				jmp		:body
:notstring
				cmp		#FM_FN
				bne		:notfn
				lda		#CLASS_FN
				bra		:name
:notfn
				cmp		#FM_ESCAPE
				bne		:variable
				jsr		GETDA			; (the compiler never makes it: a class holds 256 slots) class, slot
				jsr		GETDA
				jsr		GETDA
				jmp		:body
:variable
				sec
				sbc		#FM_VAR			; the class
:name
				sta		LCLASS
				jsr		GETDA
				sta		LSLOT
				jsr		PRNAME
				jmp		:body

/* Update the statement context for item A. Carry marks the first top-level '=' of an assignment. */
LISTCONTEXT:
				cmp		#':'
				beq		:start
				cmp		#TOK_THEN
				beq		:start
				ldx		ASSIGN
				beq		:first
				cpx		#$FF
				beq		:done
				cmp		#TOK_EQ
				bne		:paren
				cpx		#1
				bne		:done
				ldx		#$FF
				stx		ASSIGN
				rts
:first
				cmp		#TK_FOR
				beq		:open
				cmp		#TK_LET
				beq		:open
				cmp		#TK_DEF
				beq		:open
				cmp		#FM_VAR
				bcc		:other
				cmp		#FM_STRING		; includes the extended variable marker
				bcc		:open
:other
				dec		ASSIGN
				bra		:done
:paren
				cmp		#'('
				beq		:open
				cmp		#TOK_SCRN
				beq		:open
				cmp		#')'
				bne		:done
				dec		ASSIGN
				bra		:done
:open
				inc		ASSIGN
				bra		:done
:start
				stz		ASSIGN
:done
				clc
				rts

/* DATA's items follow its two-byte skip address. Print the delimiters as each item is listed. */
LISTDATA:
				jsr		GETDA
				jsr		GETDA
				lda		(DA)
				cmp		#DR_EMPTY
				bne		:space
				ldy		#1
				lda		(DA),y
				beq		:item
:space
				lda		#SPACE
				jsr		PUTCH
:item
				jsr		GETDA
				cmp		#0
				beq		:done
				cmp		#DR_EMPTY
				beq		:more
				cmp		#DR_BYTE
				bne		:real
				jsr		PRINTBYTE
				bra		:more
:real
				cmp		#DR_REAL
				bne		:string
				ldx		#REAL_BYTES+1
				jsr		PRREAL
				bra		:more
:string
				cmp		#DR_STRING
				bne		:plain
				jsr		PRSTRING
				bra		:more
:plain
				jsr		PRTEXT
:more
				lda		(DA)
				beq		:item
				lda		#','+HIGHBIT
				jsr		PUTCH
				bra		:item
:done
				rts

PRINTBYTE:
				jsr		GETDA
				sta		V0
				stz		V1
				jmp		PRINT16

PRSTRING:
				lda		#'"'+HIGHBIT
				jsr		PUTCH
				jsr		PRTEXT
				lda		#'"'+HIGHBIT
				jmp		PUTCH

PRTEXT:
				jsr		GETDA
				sta		TOKNO
				lda		TOKNO
				beq		:done
:text
				jsr		GETDA
				ora		#HIGHBIT
				jsr		PUTCH
				dec		TOKNO
				bne		:text
:done
				rts

/* A = a character (high bit set) printed, a new line first, indented, when the cursor is at the wrap column: as the ROM, a
   character at a time (it breaks a string or a number where the column falls) */
PUTCH:
				pha
				lda		CH
				cmp		#LIST_WRAP
				bcc		:ok
				lda		#CR
				jsr		COUT
				lda		#LIST_INDENT
				sta		CH
:ok
				pla
				jmp		COUT

/* A = the byte at DA, DA moved on */
GETDA:
				lda		(DA)
				inc		DA
				bne		:done
				inc		DA+1
:done
				rts

/* a jump's target at DA (its address, then the line number): the number */
TARGET:
				clc
				lda		DA
				adc		#TARGET_ADDR
				sta		DA
				bcc		:ok
				inc		DA+1
:ok
				jsr		GETDA
				sta		V0
				jsr		GETDA
				sta		V1
    /* falls into PRINT16 */

/* V0/V1 (0-65535) in decimal */
PRINT16:
				lda		#0
				pha						; the end of the digits
:next
				lda		#0				; V / 10: the quotient in V0/V1, the remainder in A
				ldx		#16
:bit
				asl		V0
				rol		V1
				rol
				cmp		#10
				bcc		:keep
				sbc		#10
				inc		V0
:keep
				dex
				bne		:bit
				clc
				adc		#'0'
				pha
				lda		V0
				ora		V1
				bne		:next
:out
				pla
				beq		:end
				ora		#HIGHBIT
				jsr		PUTCH
				bra		:out
:end
				rts

/* The packed real at DA to the FAC and FOUT. X is its size, including a guard byte for DATA. */
PRREAL:
				stz		FACEXT
				cpx		#REAL_BYTES
				beq		:unpack
				ldy		#REAL_BYTES
				lda		(DA),y
				sta		FACEXT
:unpack
				ldy		#REAL_BYTES-1
				lda		(DA),y
				sta		FAC+4
				dey
				lda		(DA),y
				sta		FAC+3
				dey
				lda		(DA),y
				sta		FAC+2
				dey
				lda		(DA),y
				sta		FACS
				ora		#HIGHBIT
				sta		FAC+1
				dey
				lda		(DA),y
				sta		FAC
				txa
				clc
				adc		DA
				sta		DA
				bcc		:fout
				inc		DA+1
:fout
				jsr		FOUT			; the text at $0100, ended by 0 (a positive number may start with a space)
				ldx		#0
				lda		FOUTBUF
				cmp		#' '
				bne		:digit
				inx
:digit
				lda		FOUTBUF,x
				beq		:end
				ora		#HIGHBIT
				phx
				jsr		PUTCH
				plx
				inx
				bra		:digit
:end
				rts

/* the variable LCLASS/LSLOT: its 2 characters from the header's table, then its type's suffix */
PRNAME:
				ldy		#HDR_NAMES
				lda		(HDR),y
				sta		OD
				iny
				lda		(HDR),y
				sta		OD+1
:entry
				lda		(OD)
				cmp		#TABLE_END
				beq		:none
				cmp		LCLASS
				bne		:next
				ldy		#TABLE_SLOT
				lda		(OD),y
				cmp		LSLOT
				beq		:found
:next
				clc
				lda		OD
				adc		#TABLE_ENTRY
				sta		OD
				bcc		:entry
				inc		OD+1
				bra		:entry
:none
				lda		#'?'+HIGHBIT
				jmp		PUTCH
:found
				ldy		#1
				lda		(OD),y
				ora		#HIGHBIT
				jsr		PUTCH
				ldy		#2
				lda		(OD),y
				beq		:suffix			; a one character name
				ora		#HIGHBIT
				jsr		PUTCH
:suffix
				ldx		LCLASS
				lda		SUFFIXES,x
				beq		:end
				jmp		PUTCH
:end
				rts
SUFFIXES:								; by class: REAL INT STR, their arrays, FN
				.db		0, '%'+HIGHBIT, '$'+HIGHBIT, 0, '%'+HIGHBIT, '$'+HIGHBIT, 0

/* A = a keyword token: print its name, keeping a function's opening parenthesis attached */
PRTOKEN:
				ldx		#TOKEN_COUNT	; DEFINT follows the standard keywords
				cmp		#M_DEFINT
				beq		:table
				sec
				sbc		#HIGHBIT
				tax
:table
				lda		#<KEYWORD_TEXT
				sta		OD
				lda		#>KEYWORD_TEXT
				sta		OD+1
:find
				cpx		#0
				beq		:found
:skip
				jsr		:next
				bpl		:skip			; the last character has its high bit
				dex
				bra		:find
:found
				lda		#SPACE
				jsr		COUT
:word
				jsr		:next
				pha
				ora		#HIGHBIT		; (the last one has it already)
				jsr		COUT
				pla
				bpl		:word
				cmp		#'('+HIGHBIT	; TAB(, SPC( and SCRN( include the parenthesis
				beq		:done
				lda		TOKNO
				cmp		#TOK_FIRSTFN
				bcc		:trailing
				cmp		#FM_INT8
				bcs		:trailing
				lda		(DA)
				cmp		#'('
				beq		:done
:trailing
				lda		#SPACE
				jmp		COUT
:done
				rts
:next									; the next byte (N = its bit 7)
				lda		(OD)
				inc		OD
				bne		:ok
				inc		OD+1
:ok
				tay						; (sets N)
				rts
KEYWORD_TEXT:
				.repeat	TOKEN_COUNT AS tokenIndex FROM 0
					kw		keywords[tokenIndex]
				.end
				kw		"DEFINT"
LISTEREND:
