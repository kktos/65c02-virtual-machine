; CALL address.

S_CALL:
				jsr		EVADDR
				lda		V0
				sta		MEMP
				lda		V1
				sta		MEMP+1
				jsr		:go
				jsr		RESTOREWORKPTR
				jmp		ENDSTMT
:go
				jmp		(MEMP)
