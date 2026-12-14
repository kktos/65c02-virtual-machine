; SCALE=n: the ROM's scale byte ($E7).

S_SCALE:
				jsr		EVBYTE
				stx		HSCALE
				jmp		ENDSTMT
