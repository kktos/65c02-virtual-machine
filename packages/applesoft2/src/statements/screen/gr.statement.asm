; GR: lo-res, mixed, cleared.

S_GR:
				lda		io::LORESSW
				lda		io::MIXSW
				jsr		sys::SETGR
				jmp		ENDSTMT
