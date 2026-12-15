; IN# slot.

S_INNUM:
				jsr		EVBYTE
				jsr		sys::INPORT
				jmp		ENDSTMT
