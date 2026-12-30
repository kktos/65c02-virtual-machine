; IN# slot.

S_INNUM:
				jsr		EVBYTE
				jsr		shell::SET_INPUT_PORT
				jmp		ENDSTMT
