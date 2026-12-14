/*
 * Immediate BASIC. Crunch the monitor's input with the ROM, then translate that token stream into
 * one fast-form line. The line's links and branch targets use the same format as a loaded program.
 * The compiler runs with the runtime's zero page and stack in place, so it can use FIN and its errors.
 */

CRUNCH			.equ	$D559			; ROM tokenizer: TXTPTR low = first character in IBUF
ROM_EDIT_FLAG	.equ	$D6				; CRUNCH's deferred line-edit flag
SOURCE_LIMIT	.equ	$EF				; the ROM input limit, including room for CRUNCH's lookahead
HDR_LINES		.equ	2
HDR_NAMES		.equ	6
LINE_NUMBER		.equ	2				; after the next-line link
NAME_ENTRY		.equ	4				; class, 2 characters, slot
NAME_END		.equ	$FF
FN_CLASS		.equ	6
STANDALONE_SLOTS	.equ	24			; maximum distinct names before a program is loaded
DIRECT_BYTES	.equ	$2D0			; room for three bytes per source character plus the terminator
PACKED_REAL_BYTES	.equ	5

BASIC:
				lda		#MODE_DIRECT
				sta		DIRECT
				jsr		ENTERBASIC
				stz		DIRECT
				lda		CHAIN
				beq		:prompt
				jmp		RUNLOADED
:prompt
				lda		CH
				beq		:done
				jmp		CROUT
:done
				rts

EXECBASIC:
				lda		READY
				bne		:ready
				jsr		runtime::INITRUN
				inc		READY
:ready
				stz		CS
				lda		#DIRECT_LINE_HI
				sta		CURLIN+1
				sta		CURLIN
				ldx		#0
:source
				lda		IBUF,x
				cmp		#CR
				beq		:crunch
				inx
				cpx		#SOURCE_LIMIT
				bcc		:source
				jmp		runtime::E_LONG
:crunch
				stz		IBUF,x
				stz		TXTPTR
				stz		ROM_EDIT_FLAG
				bit		ROMON
				jsr		CRUNCH
				bit		LCON
				bit		LCON
				lda		#<BASICBODY
				sta		TP
				lda		#>BASICBODY
				sta		TP+1
				stz		ONLIST
				ldx		#0
:scan
				lda		IBUF,x
				beq		:finish
				bpl		:ascii
				tay
				lda		ROM_TO_FAST-TOKEN_BASE,y
				cmp		#TOK_REM
				beq		:finish
				cmp		#TOK_DEF
				beq		:syntax			; DEF requires a stored program line
				cmp		#TOK_DATA
				bne		:tryamp
				jmp		:data
:tryamp
				cmp		#TOK_AMP
				bne		:keyword
				jmp		:amp
:keyword
				cmp		#TOK_THEN
				beq		:then
				cmp		#TOK_GOTO
				beq		:branch
				cmp		#TOK_GOSUB
				beq		:branch
				cmp		#TOK_FN
				beq		:fn
				cmp		#TOK_ON
				bne		:copy
				inc		ONLIST
				bra		:copy
:ascii
				cmp		#QUOTE
				beq		:string
				cmp		#':'
				bne		:class
				stz		ONLIST
:class
				jsr		ISLETTER
				bcc		:name
				cmp		#'.'
				beq		:number
				jsr		ISDIGIT
				bcc		:number
:copy
				inx
				jsr		EMIT
				bra		:scan
:finish
				lda		#0
				jsr		EMIT
				lda		#<BASICLINE
				sta		LP
				lda		#>BASICLINE
				sta		LP+1
				jmp		runtime::LINE
:syntax
				jmp		runtime::E_SYNTAX
:string
				jsr		STRING
				bra		:scan
:number
				jsr		CONSTANT
				bra		:scan
:name
				stz		NAMECLASS
				jsr		VARIABLE
				bra		:again
:fn
				jsr		EMIT
				inx
				lda		#FN_CLASS
				sta		NAMECLASS
				jsr		VARIABLE
:again
				jmp		:scan
:then
				jsr		EMIT
				inx
				jsr		ISDIGIT
				bcs		:again
				lda		#TOK_GOTO
				jsr		EMIT
				jsr		TARGET
				bra		:again
:branch
				jsr		EMIT
				inx
				jsr		TARGET
				lda		ONLIST
				beq		:again
				lda		IBUF,x
				cmp		#COMMA
				beq		:branch
				bra		:again
:data
				jsr		EMIT
				inx
				jsr		RAWEND			; DATA typed at the prompt contributes no READ records
				clc
				lda		TP
				adc		#2
				pha
				lda		TP+1
				adc		#0
				tay
				pla
				jsr		EMIT
				tya
				jsr		EMIT
				bra		:again
:amp
				jsr		EMIT
				inx
				phx
				jsr		RAWEND
				stx		SOURCEEND
				plx
:raw
				cpx		SOURCEEND
				beq		:again
				lda		IBUF,x
				jsr		EMIT
				inx
				bra		:raw

ISLETTER:								; carry clear for an ASCII letter in A
				cmp		#'A'
				bcc		NOT_ASCII
				cmp		#'Z'+1
				rts
NOT_ASCII:
				sec
				rts

ISDIGIT:								; carry clear for a digit at IBUF,X
				lda		IBUF,x
				cmp		#'0'
				bcc		NOT_ASCII
				cmp		#'9'+1
				rts

EMIT:									; append A at TP, checking the limit before each write
				pha
				lda		TP+1
				cmp		#>BASICEND
				bne		:write
				lda		TP
				cmp		#<BASICEND
				beq		:full
:write
				pla
				sta		(TP)
				jmp		runtime::INCTP
:full
				jmp		runtime::E_LONG

RAWEND:									; end of the statement, ignoring colons inside quotes
				stz		QUOTED
:scan
				lda		IBUF,x
				beq		:done
				cmp		#QUOTE
				bne		:colon
				lda		QUOTED
				eor		#1
				sta		QUOTED
				bra		:next
:colon
				cmp		#':'
				bne		:next
				lda		QUOTED
				beq		:done
:next
				inx
				bra		:scan
:done
				rts

STRING:
				lda		#M_LIT
				jsr		EMIT
				inx
				stx		SOURCESTART
:close
				lda		IBUF,x
				beq		:length
				cmp		#QUOTE
				beq		:length
				inx
				bra		:close
:length
				stx		SOURCEEND
				txa
				sec
				sbc		SOURCESTART
				jsr		EMIT
				ldx		SOURCESTART
:copy
				cpx		SOURCEEND
				beq		:done
				lda		IBUF,x
				jsr		EMIT
				inx
				bra		:copy
:done
				lda		IBUF,x
				beq		:eol
				inx
:eol
				rts

CONSTANT:
				stx		SOURCESTART
				jsr		UINT
				lda		IBUF,x
				cmp		#'.'
				beq		:real
				cmp		#'E'
				beq		:real
				lda		NUMOVER
				bne		:real
				lda		NUM+1
				beq		:byte
				lda		#M_K16
				jsr		EMIT
				lda		NUM
				jsr		EMIT
				lda		NUM+1
				jmp		EMIT
:byte
				lda		#M_K8
				jsr		EMIT
				lda		NUM
				jmp		EMIT
:real
				lda		#M_KREAL
				jsr		EMIT
				lda		SOURCESTART
				ldx		#>IBUF
				jsr		runtime::TXFROM
				jsr		CHRGET
				jsr		runtime::FIN
				lda		TXTPTR
				sta		SOURCEEND
				ldx		#<BASICREAL
				ldy		#>BASICREAL
				jsr		runtime::MOVMF
				ldx		#0
:packed
				lda		BASICREAL,x
				jsr		EMIT
				inx
				cpx		#PACKED_REAL_BYTES
				bcc		:packed
				ldx		SOURCEEND
				rts

UINT:									; consume decimal digits into NUM, recording overflow
				stz		NUM
				stz		NUM+1
				stz		NUMOVER
:digit
				jsr		ISDIGIT
				bcs		:done
				pha
				lda		NUM
				sta		TEN
				lda		NUM+1
				sta		TEN+1
				asl		NUM
				rol		NUM+1
				bcs		:overflow
				asl		NUM
				rol		NUM+1
				bcs		:overflow
				clc
				lda		NUM
				adc		TEN
				sta		NUM
				lda		NUM+1
				adc		TEN+1
				sta		NUM+1
				bcs		:overflow
				asl		NUM
				rol		NUM+1
				bcs		:overflow
				pla
				sec
				sbc		#'0'
				clc
				adc		NUM
				sta		NUM
				bcc		:next
				inc		NUM+1
				bne		:next
				bra		:mark
:overflow
				pla
:mark
				lda		#1
				sta		NUMOVER
:next
				inx
				bra		:digit
:done
				rts

TARGET:
				jsr		ISDIGIT
				bcc		:number
				jmp		runtime::E_SYNTAX
:number
				jsr		UINT
				stz		TMP
				stz		TMP+1
				lda		NUMOVER
				bne		:emit
				ldy		#HDR_LINES
				lda		(HDR),y
				sta		TMP
				iny
				lda		(HDR),y
				sta		TMP+1
:line
				lda		TMP+1
				beq		:emit
				ldy		#LINE_NUMBER
				lda		(TMP),y
				cmp		NUM
				bne		:next
				iny
				lda		(TMP),y
				cmp		NUM+1
				beq		:emit
:next
				lda		(TMP)
				pha
				ldy		#1
				lda		(TMP),y
				sta		TMP+1
				pla
				sta		TMP
				bra		:line
:emit
				lda		TMP
				jsr		EMIT
				lda		TMP+1
				jsr		EMIT
				lda		NUM
				jsr		EMIT
				lda		NUM+1
				jmp		EMIT

VARIABLE:
				lda		IBUF,x
				jsr		ISLETTER
				bcs		:bad
				sta		NAMEFIRST
				stz		NAMESECOND
				inx
				jsr		:namechar
				bcs		:suffix
				sta		NAMESECOND
:skip
				inx
				jsr		:namechar
				bcc		:skip
:suffix
				lda		NAMECLASS
				cmp		#FN_CLASS
				beq		:lookup
				lda		IBUF,x
				cmp		#'%'
				bne		:string
				inc		NAMECLASS
				bra		:suffixed
:string
				cmp		#'$'
				bne		:array
				lda		#M_STR-M_REAL
				sta		NAMECLASS
:suffixed
				inx
:array
				lda		IBUF,x
				cmp		#'('
				bne		:lookup
				lda		NAMECLASS
				clc
				adc		#M_AREAL-M_REAL
				sta		NAMECLASS
:lookup
				jsr		FINDSLOT
				pha
				lda		NAMECLASS
				clc
				adc		#M_REAL
				jsr		EMIT
				pla
				jmp		EMIT
:bad
				jmp		runtime::E_SYNTAX
:namechar
				lda		IBUF,x
				jsr		ISLETTER
				bcc		:legal
				jmp		ISDIGIT
:legal
				rts

FINDSLOT:
				ldy		#HDR_NAMES
				lda		(HDR),y
				sta		TMP
				iny
				lda		(HDR),y
				sta		TMP+1
				stz		NAMESLOT
:lookup
				lda		(TMP)
				cmp		#NAME_END
				beq		:new
				cmp		NAMECLASS
				bne		:next
				inc		NAMESLOT
				ldy		#1
				lda		(TMP),y
				cmp		NAMEFIRST
				bne		:next
				iny
				lda		(TMP),y
				cmp		NAMESECOND
				bne		:next
				iny
				lda		(TMP),y
				rts
:next
				clc
				lda		TMP
				adc		#NAME_ENTRY
				sta		TMP
				bcc		:lookup
				inc		TMP+1
				bra		:lookup
:new
				lda		LOADED
				beq		:standalone
				jmp		runtime::E_SYNTAX
:standalone
				lda		TMP
				cmp		#<EMPTY_NAMES_END
				bne		:add
				lda		TMP+1
				cmp		#>EMPTY_NAMES_END
				bne		:add
				jmp		runtime::E_MEM
:add
				lda		NAMECLASS
				sta		(TMP)
				ldy		#1
				lda		NAMEFIRST
				sta		(TMP),y
				iny
				lda		NAMESECOND
				sta		(TMP),y
				iny
				lda		NAMESLOT
				sta		(TMP),y
				iny
				pha
				lda		#NAME_END
				sta		(TMP),y
				pla
				rts

/* LIST reads ROM tokens after &. This routine shares the CLI segment with the ROM token map. */
LISTAMP:
				stz.b	lister::LSLOT	; quote state
:next
				lda		(DA)
				beq		:done
				cmp		#':'
				bne		:read
				ldx.b	lister::LSLOT
				beq		:done
:read
				jsr		lister::GETDA
				cmp		#'"'
				bne		:token
				pha
				lda.b	lister::LSLOT
				eor		#1
				sta.b	lister::LSLOT
				pla
:token
				ldx.b	lister::LSLOT
				bne		:char
				cmp		#TOKEN_BASE
				bcc		:char
				cmp		#TOKEN_BASE+.len(romKeywords)
				bcs		:char
				jsr		lister::PRROMTOKEN
				bra		:next
:char
				ora		#TOKEN_BASE
				jsr		lister::PUTCH
				bra		:next
:done
				rts

ROM_TO_FAST:
				.db		... .map(romKeywords, fastToken)

EMPTY_PROGRAM:	.db		MAGIC0, MAGIC1
				.dw		0, EMPTY_DATA, EMPTY_NAMES
				.repeat	FN_CLASS+1
					.db		STANDALONE_SLOTS
				.end
				.dw		FIRSTADDR		; no stored program to protect from LOMEM
EMPTY_DATA:		.dw		0
EMPTY_NAMES:	.db		NAME_END
				.ds		STANDALONE_SLOTS*NAME_ENTRY-1
EMPTY_NAMES_END:	.ds	1

ONLIST:			.ds		1
SOURCESTART:	.ds		1
SOURCEEND:		.ds		1
NUMOVER:		.ds		1
NAMECLASS:		.ds		1
NAMEFIRST:		.ds		1
NAMESECOND:		.ds		1
NAMESLOT:		.ds		1
BASICREAL:		.ds		PACKED_REAL_BYTES
BASICLINE:		.dw		0, DIRECT_LINE_HI*256+DIRECT_LINE_HI
BASICBODY:		.ds		DIRECT_BYTES
BASICEND:
