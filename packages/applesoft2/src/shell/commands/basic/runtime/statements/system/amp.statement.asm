; &: the machine code at the & vector reads the rest of the statement with CHRGET. It runs in the runtime's world (the aux
; zero page, the card on): the ROM's routines are not there. The routine returns A = 0 on success or an ERRNUM
; code in A (16 SYNTAX, 53 QUANTITY...), which Applesoft2 raises as a BASIC error.

S_AMP:									; &: the machine code at the & vector reads the rest of the statement with CHRGET
				lda		TP
				sta		sys::TXTPTR
				lda		TP+1
				sta		sys::TXTPTR+1
				jsr		sys::CHRGOT
				jsr		sys::AMPVEC
				jsr		RESTOREWORKPTR
				tax
				beq		:ok
				jmp		ERROR
:ok
				lda		sys::TXTPTR
				sta		TP
				lda		sys::TXTPTR+1
				sta		TP+1
				jmp		STMT
