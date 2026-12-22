/*
 * Applesoft2's lister: LIST, from the fast form (docs/APPLESOFT2.md). The keywords come from its own table, the
 * variables from the header's declaration table, and the numbers from their binary values. What the fast form dropped
 * stays dropped: a variable's characters past the second, and a number's exact spelling. Hexadecimal literals keep
 * their radix. THEN GOTO n lists as THEN n. A REM's text is ASCII and can include carriage returns. A
 * line that starts with REM starts with a $00 (the runtime's empty line): skipped.
 *
 * It lives in aux language card bank 2 at LISTER. The prompt's LIST and the runtime's LIST statement call it
 * through LISTBANK with the aux zero page in place, so it reads HDR (the program) and LSTART/LEND (the range).
 * Lines start with a space, the number, and a space. Keywords are spaced except at a function's opening parenthesis
 * and to the left of an assignment's '='. A line wraps at column LIST_WRAP, indented by LIST_INDENT.
 * Raw listing skips screen formatting and sends the bytes directly to the sink at CSW.
 */

				.include	"../../../../../lib/float/defs.asm"
				.include	"../core/defs.asm"
				.include	"../core/workspace.asm"
				.include	"../../../../../lib/fast-form/tokens.asm"

				.namespace	lister
; Fast-form literals and keyword table entries use raw character codes.
				.option	charmap none

LIST_WRAP		.equ	33
LIST_INDENT		.equ	5
CLASS_FN		.equ	6
TABLE_END		.equ	$FF
TABLE_ENTRY		.equ	4				; class, the 2 characters, the slot
TABLE_SLOT		.equ	3
LINE_HEAD		.equ	4				; a line: its next line, its number
TARGET_ADDR		.equ	2				; a jump's address, before the line number
REAL_BYTES		.equ	5
SPACE			.equ	$A0
REM_TAB			.equ	$09 | HIGHBIT
TAB_MASK		.equ	7				; tab stops every eight columns
LCLASS			.equ	L				; the variable being named: its class, its slot
LSLOT			.equ	L+1
TOKNO			.equ	TMP				; the keyword, the length of a text
EDITMODE		.equ	TMP+1			; bit 7 selects the raw sink
ASSIGN			.equ	PTR				; 0 statement start, $FF other, 1 + depth in an assignment target

				.db		BASIC_RUNTIME_VERSION	; checked by BASIC's installer before copying this image

/** Lists the full program at HDR to aux CSW. */
LISTRAW:
				lda		#MODE_EDIT
				sta		EDITMODE
				jsr		LISTALL
				bra		LISTSTART

/** Sets the listing range to all lines. */
LISTALL:
				stz		LSTART
				stz		LSTART+1
				lda		#LIST_END_FILL
				sta		LEND
				sta		LEND+1
				rts

LISTSTART:								; C set if interrupted by Ctrl-C
				ldy		#FastHeader.FirstLine	; the first line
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
				bcc		:next
				bit		EDITMODE
				bmi		:stop			; the raw sink is full
:next
				bit		EDITMODE
				bmi		:link
				lda		io::KBD
				cmp		#runtime::CTRL_C_PENDING
				beq		:break
:link
				lda		(LPT)
				tax
				ldy		#1
				lda		(LPT),y
				beq		:done			; the last line's next is 0
				sta		LPT+1
				stx		LPT
				bra		:each
:done
				clc
				rts
:break
				bit		io::KBDSTRB
:stop
				sec
				rts

/* the line at LPT (V0/V1 = its number) */
LISTLINE:
				bit		EDITMODE
				bmi		:number
				lda		sys::CH			; from the start of a line
				beq		:start
				lda		#sys::CR
				jsr		LISTCOUT
:start
				lda		#SPACE
				jsr		PUTCH
:number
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
				lda		(DA)			; a line that starts with REM: a $00 first, the runtime's empty line
				bne		:body
				jsr		GETDA
:body
				jsr		WRAP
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
				lda		#'='|HIGHBIT
				jsr		LISTCOUT
				lda		#SPACE
				jsr		LISTCOUT
				bra		:body
:end
				lda		#sys::CR
				jmp		LISTCOUT
:marked
				cmp		#TOKEN_END
				bcc		:keyword
				jmp		:constant
:keyword
				jsr		PRTOKEN
				lda		TOKNO
				cmp		#TOK_REM
				beq		:rem
				cmp		#TOK_THEN
				bne		:notthen
				lda		(DA)			; THEN n is compiled as THEN GOTO n
				cmp		#TOK_GOTO
				bne		:body
				jsr		GETDA
				jsr		TARGET
				bra		:body
:notthen
				cmp		#TOK_AMP
				bne		:notamp
				jsr		LISTAMP
				jmp		:body
:notamp
				cmp		#TOK_GOTO
				beq		:jump
				cmp		#TOK_GOSUB
				beq		:jump
				cmp		#TOK_DATA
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
				lda		#','|HIGHBIT
				jsr		PUTCH
				jsr		TARGET
				bra		:more
:rem
				jsr		GETDA
				cmp		#0
				beq		:end
				ora		#HIGHBIT
				bit		EDITMODE
				bmi		:remraw
				cmp		#sys::CR
				beq		:remcr
				cmp		#REM_TAB
				beq		:remtab
:remraw
				jsr		PUTCH
				bra		:rem
:remcr
				jsr		LISTCOUT
				bra		:rem
:remtab
				jsr		WRAP
				lda		sys::CH
				and		#TAB_MASK
				eor		#TAB_MASK
				tax
:tabspace
				lda		#SPACE
				phx
				jsr		PUTCH
				plx
				dex
				bpl		:tabspace
				bra		:rem
:constant
				cmp		#FastMarker::Int8
				bne		:notint8
				jsr		PRINTBYTE
				jmp		:body
:notint8
				cmp		#FastMarker::Int16
				bne		:notint16
				jsr		GETWORD
				jsr		PRINT16
				jmp		:body
:notint16
				cmp		#FastMarker::Hex16
				beq		:hexword
				cmp		#FastMarker::Hex8
				bne		:nothex
				jsr		GETBYTE
				bra		:hex
:hexword
				jsr		GETWORD
:hex
				jsr		PRINTHEX
				jmp		:body
:nothex
				cmp		#FastMarker::RealLiteral
				bne		:notreal
				ldx		#REAL_BYTES
				jsr		PRREAL
				jmp		:body
:notreal
				cmp		#FastMarker::StringLiteral
				bne		:notstring
				jsr		PRSTRING
				jmp		:body
:notstring
				cmp		#FastMarker::FnName
				bne		:notfn
				lda		#CLASS_FN
				bra		:name
:notfn
				cmp		#FastMarker::ExtendedVar
				bne		:variable
				jsr		GETDA			; (the compiler never makes it: a class holds 256 slots) class, slot
				jsr		GETDA
				jsr		GETDA
				jmp		:body
:variable
				sec
				sbc		#FastMarker::RealVar	; the class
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
				cmp		#TOK_FOR
				beq		:open
				cmp		#TOK_LET
				beq		:open
				cmp		#TOK_DEF
				beq		:open
				cmp		#FastMarker::RealVar
				bcc		:other
				cmp		#FastMarker::FnName
				bcc		:open
				cmp		#FastMarker::ExtendedVar
				beq		:open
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
				cmp		#DataItemKind::Empty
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
				cmp		#DataItemKind::Empty
				beq		:more
				cmp		#DataItemKind::Byte
				bne		:real
				jsr		PRINTBYTE
				bra		:more
:real
				cmp		#DataItemKind::Real
				bne		:string
				ldx		#REAL_BYTES+1
				jsr		PRREAL
				bra		:more
:string
				cmp		#DataItemKind::String
				bne		:plain
				jsr		PRSTRING
				bra		:more
:plain
				jsr		PRTEXT
:more
				lda		(DA)
				beq		:item
				lda		#','|HIGHBIT
				jsr		PUTCH
				bra		:item
:done
				rts

PRINTBYTE:
				jsr		GETBYTE
				jmp		PRINT16

GETWORD:
				jsr		GETDA
				sta		V0
				jsr		GETDA
				sta		V1
				rts
GETBYTE:
				jsr		GETDA
				sta		V0
				stz		V1
				rts

PRSTRING:
				lda		#'"'|HIGHBIT
				jsr		PUTCH
				jsr		PRTEXT
				lda		#'"'|HIGHBIT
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
				jsr		WRAP
				pla
				jmp		LISTCOUT

WRAP:
				bit		EDITMODE
				bmi		:ok
				lda		sys::CH
				cmp		#LIST_WRAP
				bcc		:ok
				lda		#sys::CR
				jsr		LISTCOUT
				lda		#LIST_INDENT
				sta		sys::CH
:ok
				rts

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
				jsr		GETWORD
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
NUMDIGITS:								; print the stacked digits in order, down to the zero sentinel
				pla
				beq		:end
				ora		#HIGHBIT
				jsr		PUTCH
				bra		NUMDIGITS
:end
				rts

/* V0/V1 (0-65535) in hexadecimal */
PRINTHEX:
				lda		#'$'|HIGHBIT
				jsr		PUTCH
				lda		#0
				pha						; the end of the digits
:next
				lda		V0
				and		#$0F
				cmp		#10
				bcc		:digit
				adc		#6				; carry adds the seventh character between '9' and 'A'
:digit
				adc		#'0'
				pha
				ldx		#4
:shift
				lsr		V1
				ror		V0
				dex
				bne		:shift
				lda		V0
				ora		V1
				bne		:next
				bra		NUMDIGITS

/* The packed real at DA to the FAC and FOUT. X is its size, including a guard byte for DATA. */
PRREAL:
				stz		sys::FACEXT
				cpx		#REAL_BYTES
				beq		:unpack
				ldy		#REAL_BYTES
				lda		(DA),y
				sta		sys::FACEXT
:unpack
				ldy		#REAL_BYTES-1
				lda		(DA),y
				sta		sys::FAC+4
				dey
				lda		(DA),y
				sta		sys::FAC+3
				dey
				lda		(DA),y
				sta		sys::FAC+2
				dey
				lda		(DA),y
				sta		sys::FACS
				ora		#HIGHBIT
				sta		sys::FAC+1
				dey
				lda		(DA),y
				sta		sys::FAC
				txa
				clc
				adc		DA
				sta		DA
				bcc		:fout
				inc		DA+1
:fout
				jsr		LISTFOUT		; the text at $0100, ended by 0 (a positive number may start with a space)
				ldx		#0
				lda		sys::FOUTBUF
				cmp		#' '
				bne		:digit
				inx
:digit
				lda		sys::FOUTBUF,x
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
				ldy		#FastHeader.NameTable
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
				lda		#'?'|HIGHBIT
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
				.db		0, '%'|HIGHBIT, '$'|HIGHBIT, 0, '%'|HIGHBIT, '$'|HIGHBIT, 0

/* LIST reads ROM tokens after &, up to the next unquoted statement separator. */
LISTAMP:
				stz		LSLOT			; quote state
:next
				lda		(DA)
				beq		:done
				cmp		#':'
				bne		:read
				ldx		LSLOT
				beq		:done
:read
				jsr		GETDA
				cmp		#'"'
				bne		:token
				pha
				lda		LSLOT
				eor		#1
				sta		LSLOT
				pla
:token
				ldx		LSLOT
				bne		:char
				cmp		#TOKEN_BASE
				bcc		:char
				cmp		#TOKEN_BASE+.len(romKeywords)
				bcs		:char
				jsr		PRROMTOKEN
				bra		:next
:char
				ora		#TOKEN_BASE
				jsr		PUTCH
				bra		:next
:done
				rts

PRROMTOKEN:
				tax
				lda		ROM_TO_FAST-TOKEN_BASE,x

/* A = a keyword token: print its name, keeping a function's opening parenthesis attached */
PRTOKEN:
				sta		TOKNO
				and		#TOKEN_BASE-KEYWORD_INDEX_STRIDE
				tax						; byte offset of the pair's address in the index
				lda		KEYWORD_INDEX,x
				sta		OD
				lda		KEYWORD_INDEX+1,x
				sta		OD+1
				lda		TOKNO
				lsr						; odd token: skip the first keyword of the pair
				bcc		:found
:skip
				jsr		:next
				bpl		:skip
:found
				lda		#SPACE
				jsr		LISTCOUT
:word
				jsr		:next
				pha
				ora		#HIGHBIT		; (the last one has it already)
				jsr		LISTCOUT
				pla
				bpl		:word
				cmp		#'('|HIGHBIT	; TAB(, SPC( and SCRN( include the parenthesis
				beq		:done
				lda		TOKNO
				cmp		#TOK_FIRSTFN
				bcc		:trailing
				cmp		#FN_TOKEN_END
				bcs		:trailing
				lda		(DA)
				cmp		#'('
				beq		:done
:trailing
				lda		TOKNO
				cmp		#TOK_REM
				bne		:space
				bit		EDITMODE
				bmi		:done
:space
				lda		#SPACE
				jmp		LISTCOUT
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

				.include	"../statements/list.statement.asm"

ROM_TO_FAST:
				.db		... .map(romKeywords, romToFastToken)

/* Output can enter main RAM through CSW. The dispatcher selects bank 2 again on return. */
LISTCOUT:
				bit		EDITMODE
				bmi		:raw
				callTo	sys::COUT, MAP_KEEP | RETURN_LC2
				rts
:raw
				jmp		(sys::CSW)		; keep the sink's carry and bypass console formatting

LISTFOUT:
				callTo	sys::FOUT, MAP_ROM | RETURN_LC2
				rts

LISTEREND:
				.end	namespace

/* The lister fills its pages up to the alias cache. Keep the index with the runtime's bank 2 API. */
				.segment	RUNTIMEAPI
				.namespace	lister
KEYWORD_INDEX_STRIDE	.equ	2
KEYWORD_INDEX:
				.let	keywordOffset = 0
				.repeat	TOKEN_COUNT AS tokenIndex FROM 0
					.if		(tokenIndex & (KEYWORD_INDEX_STRIDE-1)) == 0
						.dw		KEYWORD_TEXT+keywordOffset
					.end
					.let	keywordOffset = keywordOffset+.len(keywords[tokenIndex])
				.end
				.end	namespace
