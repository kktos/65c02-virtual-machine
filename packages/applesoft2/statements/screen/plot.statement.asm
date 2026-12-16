; PLOT x,y.

S_PLOT:
				jsr		GETXY			; Y = column, X = row
				cpy		#sys::LORES_COLS
				bcc		:ok
				jmp		E_QUANT
:ok
				txa
				jsr		sys::PLOTM
				jmp		ENDSTMT
