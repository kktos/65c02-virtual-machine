; IN# slot.

S_INNUM:
				jsr		EVBYTE
				jsr		INPORT
				jmp		ENDSTMT
