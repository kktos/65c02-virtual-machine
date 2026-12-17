; HPLOT x,y [TO x,y ...] or HPLOT TO x,y (the ROM's HPLOT0 and HGLIN).

S_HPLOT:								; HPLOT x,y [TO x,y ...] or HPLOT TO x,y
				lda		(TP)
				cmp		#TOK_TO
				beq		:to
				jsr		HFNS
				dispatch	Service::HPLOT0
:more
				lda		(TP)
				cmp		#TOK_TO
				bne		:end
:to
				jsr		INCTP
				jsr		HFNS
				sty		TMP
				tay						; y
				txa						; x lo
				ldx		TMP				; x hi
				dispatch	Service::HGLIN
				bra		:more
:end
				jmp		ENDSTMT
