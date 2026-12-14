; &: the machine code at the & vector reads the rest of the statement with CHRGET. It runs in the runtime's world (the aux
; zero page, the card on): the ROM's routines are not there. An Applesoft2-aware routine (MENU.FX) tells an error by the
; code it leaves in AMPERRF, as ERRNUM's (16 SYNTAX, 53 QUANTITY...), and returns: the statement fails as the ROM's would.

S_AMP:									; &: the machine code at the & vector reads the rest of the statement with CHRGET
				lda		TP
				sta		TXTPTR
				lda		TP+1
				sta		TXTPTR+1
				jsr		CHRGOT
				stz		AMPERRF
				jsr		AMPVEC
				ldx		AMPERRF
				beq		:ok
				jmp		ERROR
:ok
				lda		TXTPTR
				sta		TP
				lda		TXTPTR+1
				sta		TP+1
				jmp		STMT
