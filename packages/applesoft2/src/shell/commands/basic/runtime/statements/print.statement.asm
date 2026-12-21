; PRINT: a list of values; ';' keeps the cursor where it is, ',' goes to the next tab stop (16, 32; a new line from
; column 24 on), TAB( and SPC( move the cursor on.

				.option	charmap none

S_PRINT:
				stz		NOCR
:item
				lda		(TP)
				beq		:fin
				cmp		#':'
				bne		:go
:fin
				jmp		:end
:go
				cmp		#';'
				beq		:semi
				cmp		#','
				beq		:comma
				cmp		#TOK_TAB
				beq		:tab
				cmp		#TOK_SPC
				beq		:tab
				jsr		EVAL
				stz		NOCR			; an item after a ';' brings the carriage return back
				lda		TYPE
				cmp		#1
				beq		:str
				cmp		#3
				beq		:real
				jsr		PRTSGN
				bra		:item
:real
				callTo	sys::FOUT, MAP_ROM	; the text at $0100, ended by 0
				ldx		#0
:rc
				lda		sys::FOUTBUF,x
				beq		:item
				ora		#$80
				phx
				jsr		sys::COUT
				plx
				inx
				bra		:rc
:str
				ldx		V0
:char
				txa
				beq		:item
				lda		(V1)
				ora		#$80
				phx
				jsr		sys::COUT
				plx
				inc		V1
				bne		:n
				inc		V2
:n
				dex
				bra		:char
:semi
				lda		#1
				sta		NOCR
				jsr		INCTP
				bra		:item
:comma
				lda		sys::CH
				cmp		#24
				bcc		:stop
				lda		#sys::CR		; from column 24: a new line
				jsr		sys::COUT
				bra		:cdone
:stop									; to the next multiple of 16: 16 - (column mod 16)
				sec
:z
				sbc		#16
				bcs		:z
				eor		#$FF
				adc		#1
				tax
				jsr		SPACES
:cdone
				lda		#1
				sta		NOCR
				jsr		INCTP
				jmp		:item
:tab									; TAB(n): to column n (1-based; nothing if the cursor is there or beyond), SPC(n): n spaces
				sta		TMP+1
				jsr		INCTP
				jsr		EVAL
				lda		(TP)
				cmp		#')'
				beq		:close
				jmp		E_SYNTAX
:close
				jsr		INCTP
				lda		#1				; like a ';': PRINT TAB(5) or SPC(2) at the end of a statement keeps the cursor there
				sta		NOCR
				jsr		INTCHK
				lda		V1
				beq		:byte
				jmp		E_QUANT
:byte
				lda		TMP+1
				cmp		#TOK_TAB
				bne		:spc
				sec
				lda		V0
				sbc		#1				; TAB(0) is 255, as the ROM
				sec
				sbc		sys::CH
				bcc		:item2
				bra		:pad
:spc
				lda		V0
:pad
				beq		:item2
				tax
				jsr		SPACES
:item2
				jmp		:item
:end
				lda		NOCR
				bne		:done
				lda		#sys::CR
				jsr		sys::COUT
:done
				jmp		STMT

SPACES:									; X spaces (not 0)
				lda		#$A0
				phx
				jsr		sys::COUT
				plx
				dex
				bne		SPACES
				rts
