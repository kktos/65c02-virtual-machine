; GR: lo-res, mixed, cleared.

S_GR:
				lda		LORESSW
				lda		MIXSW
				jsr		SETGR
				jmp		ENDSTMT
