; DRAW n [AT x,y], and DRAWSHAPE, shared with XDRAW.

S_DRAW:
				ldx		#<DRAW0
				ldy		#>DRAW0
				bra		DRAWSHAPE

DRAWSHAPE:								; DRAW n [AT x,y]: shape n of the table at HSHAPE (its first byte is the count)
				phy						; the ROM's routine, kept on the stack (EVAL may use MEMP)
				phx
				jsr		EVBYTE
				lda		sys::HSHAPE
				sta		sys::SHPTR
				lda		sys::HSHAPE+1
				sta		sys::SHPTR+1
				txa
				cmp		(sys::SHPTR)
				beq		:ok
				bcc		:ok
				jmp		E_QUANT
:ok
				asl
				bcc		:low
				inc		sys::SHPTR+1
:low
				clc
				tay
				lda		(sys::SHPTR),y
				adc		sys::SHPTR
				tax
				iny
				lda		(sys::SHPTR),y
				adc		sys::HSHAPE+1
				sta		sys::SHPTR+1
				stx		sys::SHPTR
				lda		(TP)
				cmp		#TOK_AT
				bne		:draw
				jsr		INCTP
				jsr		HFNS
				callTo	sys::HPOSN, MAP_ROM
:draw
				pla
				sta		MEMP
				pla
				sta		MEMP+1
				lda		sys::HROT
				jsr		:go
				jmp		ENDSTMT
:go
				jmp		(MEMP)

DRAW0:
				callTo	sys::DRAW0, MAP_ROM
				rts
XDRAW0:
				callTo	sys::XDRAW0, MAP_ROM
				rts
