; DRAW n [AT x,y], and DRAWSHAPE, shared with XDRAW.

S_DRAW:
				ldx		#<DRAW0
				ldy		#>DRAW0
				bra		DRAWSHAPE

DRAWSHAPE:								; DRAW n [AT x,y]: shape n of the table at HSHAPE (its first byte is the count)
				phy						; the ROM's routine, kept on the stack (EVAL may use MEMP)
				phx
				jsr		EVBYTE
				lda		HSHAPE
				sta		SHPTR
				lda		HSHAPE+1
				sta		SHPTR+1
				txa
				ldx		#0
				cmp		(SHPTR,x)
				beq		:ok
				bcc		:ok
				jmp		E_QUANT
:ok
				asl
				bcc		:low
				inc		SHPTR+1
:low
				clc
				tay
				lda		(SHPTR),y
				adc		SHPTR
				tax
				iny
				lda		(SHPTR),y
				adc		HSHAPE+1
				sta		SHPTR+1
				stx		SHPTR
				lda		(TP)
				cmp		#TOK_AT
				bne		:draw
				jsr		INCTP
				jsr		HFNS
				jsr		HPOSN
:draw
				pla
				sta		MEMP
				pla
				sta		MEMP+1
				lda		HROT
				jsr		:go
				jmp		ENDSTMT
:go
				jmp		(MEMP)
