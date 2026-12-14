; HFNS: the coordinates HPLOT, DRAW and XDRAW read.

HFNS:									; x (below 280), y (below 192): A = y, X/Y = x (lo, hi)
				jsr		EVADDR
				ldx		V0
				ldy		V1
				cpy		#HGR_XHI
				bcc		:ok
				bne		:bad
				cpx		#HGR_XLO
				bcc		:ok
:bad
				jmp		E_QUANT
:ok
				phx
				phy
				lda		#','
				jsr		EXPECT
				jsr		EVBYTE
				cpx		#HGR_ROWS
				bcc		:y
				jmp		E_QUANT
:y
				stx		TMP
				ply
				plx
				lda		TMP
				rts
