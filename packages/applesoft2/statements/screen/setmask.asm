; SETMASK: A = the monitor's output mask (INVFLG), for NORMAL, INVERSE and FLASH.

SETMASK:
				sta		sys::INVFLG
				jmp		ENDSTMT
