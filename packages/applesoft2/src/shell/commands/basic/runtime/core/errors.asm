; Errors: "?" the message " ERROR", then back to the caller (START's: the stack is unwound to where START found it).
; The messages share one block under 256 bytes, so an error is an offset in it (X): no address, no high byte.

; Applesoft2 error codes stored in ERRNUM.
ERR_CANT		.equ	17
ERR_SHELL		.equ	253				; a SHELL command failed: the shell said why already
ERR_REENTER		.equ	254
ERR_EXTRA		.equ	0				; (a notice, not an error: never raised)
ERR_BREAK		.equ	255

E_SYNTAX:
				ldx		#sys::ERR_SYNTAX
				bra		ERROR
E_UNDEF:
				ldx		#sys::ERR_UNDEF
				bra		ERROR
E_TYPE:
				ldx		#sys::ERR_TYPE
				bra		ERROR
E_QUANT:
				ldx		#sys::ERR_QUANT
				bra		ERROR
E_OVER:
				ldx		#sys::ERR_OVER
				bra		ERROR
E_DIV:
				ldx		#sys::ERR_DIV
				bra		ERROR
E_FORMULA:
				ldx		#sys::ERR_FORMULA
				bra		ERROR
E_LONG:
				ldx		#sys::ERR_LONG
				bra		ERROR
E_MEM:
				ldx		#sys::ERR_MEM
				bra		ERROR
E_SUBSCRIPT:
				ldx		#sys::ERR_SUBSCRIPT
				bra		ERROR
E_REDIM:
				ldx		#sys::ERR_REDIM
				bra		ERROR
E_UNDEFFN:
				ldx		#sys::ERR_UNDEFFN
				bra		ERROR
E_DATA:
				ldx		#sys::ERR_DATA
ERROR:									; X = the code: the message's offset in the ROM's table
				stx		sys::ERRNUM
				lda		sys::CURLIN
				sta		sys::ERRLIN
				lda		sys::CURLIN+1
				sta		sys::ERRLIN+1
				cmp		#DIRECT_LINE_HI
				beq		:print
				lda		sys::ONERRF
				beq		:print
				jmp		TRAP			; ONERR GOTO is active: the handler's line, nothing printed
:print
				cpx		#ERR_BREAK
				bne		:notbreak
				jmp		E_BREAK
:notbreak
				cpx		#ERR_SHELL
				bne		:normal
				jmp		FAIL			; (no message of ours: the shell's was printed)
:normal
				lda		sys::CH			; a new line, unless the cursor is at the start of one
				beq		:msg
				phx
				lda		#sys::CR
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
				jsr		sys::COUT
				inx
				bra		:suffix
:done
				rts

INLINE:									; " IN " and the line number (CURLIN)
				lda		sys::CURLIN+1
				cmp		#DIRECT_LINE_HI
				bne		:number
				rts
:number
				ldx		#0
:in
				lda		INTXT,x
				beq		:num
				jsr		sys::COUT
				inx
				bra		:in
:num
				lda		sys::CURLIN
				sta		V0
				lda		sys::CURLIN+1
				sta		V1
				jmp		PRTINT

TRAP:									; the error is handled: back to START's depth, the statement and line kept for RESUME, then the handler's line
				ldx		SP0
				txs
				stz		ES
				stz		BASE
				ldy		#RuntimeWorkspace.ERRTP
				lda		STMTP
				sta		(WORKPTR),y
				iny
				lda		STMTP+1
				sta		(WORKPTR),y
				ldy		#RuntimeWorkspace.ERRLP
				lda		LP
				sta		(WORKPTR),y
				iny
				lda		LP+1
				sta		(WORKPTR),y
				ldy		#RuntimeWorkspace.ONERRH
				lda		(WORKPTR),y
				sta		LP
				iny
				lda		(WORKPTR),y
				sta		LP+1
				jmp		LINE

E_CANT:									; CONT with nothing to continue (CONTINUE's, no line: "?CAN'T CONTINUE ERROR")
				lda		#ERR_CANT
				sta		sys::ERRNUM
				lda		sys::CH
				beq		:q
				lda		#sys::CR
				jsr		sys::COUT
:q
				ldx		#sys::MSG_CANT
				jsr		PRTROM
				ldx		#0
				jsr		SUFFIXOUT
				jmp		FAIL

E_BREAK:								; STOP or an untrapped Ctrl-C: "BREAK IN n"; CONT uses the current TP
				lda		sys::CURLIN+1
				cmp		#DIRECT_LINE_HI
				beq		:print
				ldy		#RuntimeWorkspace.CONTTP
				lda		TP
				sta		(WORKPTR),y
				iny
				lda		TP+1
				sta		(WORKPTR),y
				ldy		#RuntimeWorkspace.CONTLP
				lda		LP
				sta		(WORKPTR),y
				iny
				lda		LP+1
				sta		(WORKPTR),y
:print
				lda		sys::CH
				beq		:msg
				lda		#sys::CR
				jsr		sys::COUT
:msg
				ldx		#0
:text
				lda		BREAKTXT,x
				beq		:line
				jsr		sys::COUT
				inx
				bra		:text
:line
				jsr		INLINE
				jmp		FAIL

PRTROM:									; "?" and the ROM's message at its table + X (ended by the character with its high bit set)
				lda		#'?'
				phx
				jsr		sys::COUT
				plx
				txa
				clc
				adc		#<sys::ROMMSGS
				sta		SA
				lda		#>sys::ROMMSGS
				adc		#0
				sta		SA+1
				ldy		#0
:text
				dispatch	Service::RomGet
				pha
				ora		#HIGHBIT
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
				lda		#'?'
				phx
				jsr		sys::COUT
				plx
:text
				lda		MESSAGES,x
				beq		:done
				phx
				jsr		sys::COUT
				plx
				inx
				bra		:text
:done
				rts

NOTICE:									; the message at MESSAGES+X on a line of its own, no error: INPUT's ?REENTER, ?EXTRA IGNORED
				jsr		PRTMSG
				lda		#sys::CR
				jmp		sys::COUT

FAIL:
				lda		#sys::CR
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
