; PR# slot.

S_PRNUM:
				jsr		EVBYTE
				jsr		sys::OUTPORT
				jmp		ENDSTMT
