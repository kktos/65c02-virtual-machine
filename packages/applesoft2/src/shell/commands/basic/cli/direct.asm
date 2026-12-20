/*
 * Immediate BASIC. Crunch the monitor's input with the ROM, then translate that token stream into
 * one fast-form line. The line's links and branch targets use the same format as a loaded program.
 * The compiler runs with the runtime's zero page and stack in place, so it can use FIN and its errors.
 */

				.option	charmap none

LINE_NUMBER		.equ	2				; after the next-line link
FN_CLASS		.equ	6

				.assert	FastMarker::FnName-FastMarker::RealVar == FN_CLASS, "FN marker does not match the slot class"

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
				lda		sys::CH
				beq		:done
				jmp		sys::CROUT
:done
				rts

EXECBASIC:
				lda		READY
				bne		:ready
				jsr		runtime::INITRUN
				inc		READY
:ready
				lda		#DIRECT_LINE_HI
				sta		sys::CURLIN+1
				sta		sys::CURLIN
				ldx		#0
:source
				lda		sys::IBUF,x
				cmp		#sys::CR
				beq		:crunch
				and		#ASCII_MASK		; CRUNCH takes raw ASCII before inserting tokens
				sta		sys::IBUF,x
				inx
				cpx		#sys::CRUNCH_INPUT_LIMIT
				bcc		:source
				jmp		runtime::E_LONG
:crunch
				stz		sys::IBUF,x
				stz		sys::TXTPTR
				stz		sys::CRUNCH_EDIT_FLAG
				io::useROM
				jsr		sys::CRUNCH
				io::useLCBank1
				lda		#<BASICBODY
				sta		TP
				lda		#>BASICBODY
				sta		TP+1
				stz		ONLIST
				ldx		#0
:scan
				lda		sys::IBUF,x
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
				jmp		runtime::DIRECTLINE
:syntax
				jmp		runtime::E_SYNTAX
:string
				jsr		STRING
				bra		:scan
:number
				jsr		CONSTANT
				bra		:scan
:name
				jsr		ISSHELL
				bcc		:shell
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
				lda		sys::IBUF,x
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
				lda		sys::IBUF,x
				jsr		EMIT
				inx
				bra		:raw
:shell
				lda		#TOK_SHELL		; the ROM does not know SHELL: its letters come as a name
				jsr		EMIT
				txa
				clc
				adc		#.len(SHELL_WORD)
				tax
				jmp		:scan

ISLETTER:								; carry clear for an ASCII letter in A
				cmp		#'A'
				bcc		NOT_ASCII
				cmp		#'Z'+1
				rts
NOT_ASCII:
				sec
				rts

SHELL_WORD		.equ	"SHELL"

ISSHELL:								; carry clear if SHELL (a name starting with it: spaces are gone, SHELL A$ is SHELLA$) is at IBUF,X
				phx
				ldy		#0
:next
				lda		sys::IBUF,x
				cmp		SHELL_TEXT,y
				bne		:no
				inx
				iny
				cpy		#.len(SHELL_WORD)
				bne		:next

				plx
				clc
				rts
:no
				plx
				sec
				rts
SHELL_TEXT:		.text	SHELL_WORD

ISDIGIT:								; carry clear for a digit at IBUF,X
				lda		sys::IBUF,x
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
				lda		sys::IBUF,x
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
				lda		#FastMarker::StringLiteral
				jsr		EMIT
				inx
				stx		SOURCESTART
:close
				lda		sys::IBUF,x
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
				lda		sys::IBUF,x
				jsr		EMIT
				inx
				bra		:copy
:done
				lda		sys::IBUF,x
				beq		:eol
				inx
:eol
				rts

CONSTANT:
				stx		SOURCESTART
				jsr		UINT
				lda		sys::IBUF,x
				cmp		#'.'
				beq		:real
				cmp		#'E'
				beq		:real
				lda		NUMOVER
				bne		:real
				lda		NUM+1
				beq		:byte
				lda		#FastMarker::Int16
				jsr		EMIT
				lda		NUM
				jsr		EMIT
				lda		NUM+1
				jmp		EMIT
:byte
				lda		#FastMarker::Int8
				jsr		EMIT
				lda		NUM
				jmp		EMIT
:real
				lda		#FastMarker::RealLiteral
				jsr		EMIT
				lda		SOURCESTART
				ldx		#>sys::IBUF
				jsr		runtime::TXFROM
				jsr		sys::CHRGET
				jsr		runtime::FIN
				lda		sys::TXTPTR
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
				ldy		#FastHeader.FirstLine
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
				lda		sys::IBUF,x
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
				lda		sys::IBUF,x
				cmp		#'%'
				bne		:string
				inc		NAMECLASS
				bra		:suffixed
:string
				cmp		#'$'
				bne		:array
				lda		#FastMarker::StringVar-FastMarker::RealVar
				sta		NAMECLASS
:suffixed
				inx
:array
				lda		sys::IBUF,x
				cmp		#'('
				bne		:lookup
				lda		NAMECLASS
				clc
				adc		#FastMarker::RealArray-FastMarker::RealVar
				sta		NAMECLASS
:lookup
				jsr		FINDSLOT
				pha
				lda		NAMECLASS
				clc
				adc		#FastMarker::RealVar
				jsr		EMIT
				pla
				jmp		EMIT
:bad
				jmp		runtime::E_SYNTAX
:namechar
				lda		sys::IBUF,x
				jsr		ISLETTER
				bcc		:legal
				jmp		ISDIGIT
:legal
				rts

FINDSLOT:
				ldy		#FastHeader.NameTable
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

ROM_TO_FAST:
				.db		... .map(romKeywords, romToFastToken)

/*
 * The filler sets every slot count. With no stored program to protect from LOMEM,
 * End is the normal program start.
 */
EMPTY_PROGRAM:	.res	FastHeader {
					DataTable: EMPTY_DATA,
					NameTable: EMPTY_NAMES,
				}, STANDALONE_SLOTS
EMPTY_DATA:		.dw		0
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
/* Registration copies these descriptors before the immediate compiler first uses the buffer. */
BASICBODY:
				.include	"service-table.asm"
				.assert	BASIC_SERVICES_END-BASICBODY <= DIRECT_BYTES
				.ds		DIRECT_BYTES-(BASIC_SERVICES_END-BASICBODY)
BASICEND:
