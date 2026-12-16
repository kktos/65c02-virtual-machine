; SCALE=n: the ROM's scale byte ($E7).

S_SCALE:
				jsr		EVBYTE
				stx		sys::HSCALE
				jmp		ENDSTMT
