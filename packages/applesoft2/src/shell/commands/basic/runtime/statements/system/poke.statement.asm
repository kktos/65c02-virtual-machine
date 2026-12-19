; POKE address, byte.

S_POKE:
				jsr		EVADDR
				lda		V1
				pha
				lda		V0
				pha
				jsr		COMMA
				jsr		EVBYTE
				pla
				sta		MEMP
				pla
				sta		MEMP+1
				txa
				sta		(MEMP)
				jmp		ENDSTMT
