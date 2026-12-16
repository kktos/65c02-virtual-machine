; HLIN a,b AT y.

S_HLIN:									; HLIN a,b AT y
				jsr		GETSPAN			; A = the right column, Y = the left, X = the row
				sta		sys::H2
				cmp		#sys::LORES_COLS
				bcc		:ok
				jmp		E_QUANT
:ok
				txa
				jsr		sys::HLINEM
				jmp		ENDSTMT
