; PR# slot.

S_PRNUM:
				jsr		EVBYTE
				jsr		shell::SET_OUTPUT_PORT
				jmp		ENDSTMT
