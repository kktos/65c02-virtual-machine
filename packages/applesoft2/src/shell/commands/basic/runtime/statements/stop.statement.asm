S_STOP:									; "BREAK IN n"; CONT goes on after it
				jmp		E_BREAK

CONTINUE:								; CONT after STOP or Ctrl-C (the stack is unwound to this caller)
				tsx
				stx		SP0
				ldy		#RuntimeWorkspace.CONTLP+1
				lda		(WORKPTR),y
				bne		:ok
				jmp		E_CANT
:ok
				sta		LP+1
				dey
				lda		(WORKPTR),y
				sta		LP
				ldy		#2
				lda		(LP),y
				sta		sys::CURLIN
				iny
				lda		(LP),y
				sta		sys::CURLIN+1
				ldy		#RuntimeWorkspace.CONTTP
				lda		(WORKPTR),y
				sta		TP
				iny
				lda		(WORKPTR),y
				sta		TP+1
				stz		ES
				stz		BASE
				lda		#0				; consume the saved continuation
				ldy		#RuntimeWorkspace.CONTLP+1
				sta		(WORKPTR),y
				jmp		STMT
