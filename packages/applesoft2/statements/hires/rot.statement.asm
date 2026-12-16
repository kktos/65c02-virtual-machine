; ROT=n: the ROM's rotation byte ($F9).

S_ROT:
				jsr		EVBYTE
				stx		sys::HROT
				jmp		ENDSTMT
