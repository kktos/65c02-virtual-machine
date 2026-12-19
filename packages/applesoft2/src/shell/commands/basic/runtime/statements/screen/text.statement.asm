; TEXT: page 1, full window.

S_TEXT:
				lda		io::PAGE1SW
				jsr		sys::SETTXT
				jmp		ENDSTMT
