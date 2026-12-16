; Errors: "?" the message " ERROR", then back to the caller (START's: the stack is unwound to where START found it).
; The messages share one block under 256 bytes, so an error is an offset in it (X): no address, no high byte.

; The ROM's error codes (ERRNUM, PEEK(222)): the message's offset in the ROM's table.
ERR_NEXT		.equ	0
ERR_SYNTAX		.equ	16
ERR_CANT		.equ	17
ERR_RETURN		.equ	22
ERR_DATA		.equ	42
ERR_QUANT		.equ	53
ERR_OVER		.equ	69
ERR_MEM			.equ	77
ERR_UNDEF		.equ	90
ERR_SUBSCRIPT	.equ	107
ERR_REDIM		.equ	120
ERR_DIV			.equ	133
ERR_TYPE		.equ	163
ERR_LONG		.equ	176
ERR_FORMULA		.equ	191
ERR_UNDEFFN		.equ	224
ERR_REENTER		.equ	254
ERR_EXTRA		.equ	0				; (a notice, not an error: never raised)
ERR_BREAK		.equ	255
ROMMSGS			.equ	$D260			; the ROM's error messages (7-bit text, the last character with its high bit set)
MSG_CANT		.equ	210				; its offset for CAN'T CONTINUE
ONERR_ON		.equ	$80				; the value ONERR leaves in $D8 (the ROM sets the high bit; POKE 216,0 turns it off)

E_SYNTAX:
				ldx		#ERR_SYNTAX
				bra		ERROR
E_UNDEF:
				ldx		#ERR_UNDEF
				bra		ERROR
E_TYPE:
				ldx		#ERR_TYPE
				bra		ERROR
E_QUANT:
				ldx		#ERR_QUANT
				bra		ERROR
E_OVER:
				ldx		#ERR_OVER
				bra		ERROR
E_DIV:
				ldx		#ERR_DIV
				bra		ERROR
E_FORMULA:
				ldx		#ERR_FORMULA
				bra		ERROR
E_LONG:
				ldx		#ERR_LONG
				bra		ERROR
E_MEM:
				ldx		#ERR_MEM
				bra		ERROR
E_SUBSCRIPT:
				ldx		#ERR_SUBSCRIPT
				bra		ERROR
E_REDIM:
				ldx		#ERR_REDIM
				bra		ERROR
E_UNDEFFN:
				ldx		#ERR_UNDEFFN
				bra		ERROR
E_DATA:
				ldx		#ERR_DATA
ERROR:									; X = the code: the message's offset in the ROM's table
				stx		ERRNUM
				lda		CURLIN
				sta		ERRLIN
				lda		CURLIN+1
				sta		ERRLIN+1
				cmp		#DIRECT_LINE_HI
				beq		:print
				lda		ONERRF
				beq		:print
				jmp		TRAP			; ONERR GOTO is active: the handler's line, nothing printed
:print
				cpx		#ERR_BREAK
				bne		:normal
				jmp		E_BREAK
:normal
				lda		sys::CH			; a new line, unless the cursor is at the start of one
				beq		:msg
				phx
				lda		#$8D
				jsr		sys::COUT
				plx
:msg
				jsr		PRTROM
				ldx		#0
				jsr		SUFFIXOUT
				jsr		INLINE
				jmp		FAIL

SUFFIXOUT:								; " ERROR"
:suffix
				lda		SUFFIX,x
				beq		:done
				ora		#$80
				jsr		sys::COUT
				inx
				bra		:suffix
:done
				rts

INLINE:									; " IN " and the line number (CURLIN)
				lda		CURLIN+1
				cmp		#DIRECT_LINE_HI
				bne		:number
				rts
:number
				ldx		#0
:in
				lda		INTXT,x
				beq		:num
				ora		#$80
				jsr		sys::COUT
				inx
				bra		:in
:num
				lda		CURLIN
				sta		V0
				lda		CURLIN+1
				sta		V1
				jmp		PRTINT

TRAP:									; the error is handled: back to START's depth, the statement and line kept for RESUME, then the handler's line
				ldx		SP0
				txs
				stz		ES
				stz		BASE
				lda		STMTP
				sta		ERRTP
				lda		STMTP+1
				sta		ERRTP+1
				lda		LP
				sta		ERRLP
				lda		LP+1
				sta		ERRLP+1
				lda		ONERRH
				sta		LP
				lda		ONERRH+1
				sta		LP+1
				jmp		LINE

E_CANT:									; CONT with nothing to continue (CONTINUE's, no line: "?CAN'T CONTINUE ERROR")
				lda		#ERR_CANT
				sta		ERRNUM
				lda		sys::CH
				beq		:q
				lda		#$8D
				jsr		sys::COUT
:q
				ldx		#MSG_CANT
				jsr		PRTROM
				ldx		#0
				jsr		SUFFIXOUT
				jmp		FAIL

E_BREAK:								; STOP or an untrapped Ctrl-C: "BREAK IN n"; CONT uses the current TP
				lda		CURLIN+1
				cmp		#DIRECT_LINE_HI
				beq		:print
				lda		TP
				sta		CONTTP
				lda		TP+1
				sta		CONTTP+1
				lda		LP
				sta		CONTLP
				lda		LP+1
				sta		CONTLP+1
:print
				lda		sys::CH
				beq		:msg
				lda		#$8D
				jsr		sys::COUT
:msg
				ldx		#0
:text
				lda		BREAKTXT,x
				beq		:line
				ora		#$80
				jsr		sys::COUT
				inx
				bra		:text
:line
				jsr		INLINE
				jmp		FAIL

PRTROM:									; "?" and the ROM's message at its table + X (ended by the character with its high bit set)
				lda		#"?" | $80
				phx
				jsr		sys::COUT
				plx
				txa
				clc
				adc		#<ROMMSGS
				sta		SA
				lda		#>ROMMSGS
				adc		#0
				sta		SA+1
				ldy		#0
:text
				jsr		ROMGET
				pha
				ora		#$80
				phy
				jsr		sys::COUT
				ply
				pla
				bmi		:done
				iny
				bra		:text
:done
				rts

PRTMSG:									; "?" and our own message at MESSAGES+X
				lda		#"?" | $80
				phx
				jsr		sys::COUT
				plx
:text
				lda		MESSAGES,x
				beq		:done
				ora		#$80
				phx
				jsr		sys::COUT
				plx
				inx
				bra		:text
:done
				rts

NOTICE:									; the message at MESSAGES+X on a line of its own, no error: INPUT's ?REENTER, ?EXTRA IGNORED
				jsr		PRTMSG
				lda		#$8D
				jmp		sys::COUT

FAIL:
				lda		#$8D
				jsr		sys::COUT
				ldx		SP0				; back to START's caller, from whatever depth
				txs
				rts

MESSAGES:								; the notices the ROM's table does not have
MSG_REENTER:	.cstr	"REENTER"
MSG_EXTRA:		.cstr	"EXTRA IGNORED"
SUFFIX:			.cstr	" ERROR"
INTXT:			.cstr	" IN "
BREAKTXT:		.cstr	"BREAK"
