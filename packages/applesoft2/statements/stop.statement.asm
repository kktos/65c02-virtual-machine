S_STOP:									; "BREAK IN n"; CONT goes on after it
				jmp		E_BREAK

CONTINUE:								; CONT after STOP or Ctrl-C (the stack is unwound to this caller)
				tsx
				stx		SP0
				lda		CONTLP+1
				bne		:ok
				jmp		E_CANT
:ok
				sta		LP+1
				lda		CONTLP
				sta		LP
				ldy		#2
				lda		(LP),y
				sta		sys::CURLIN
				iny
				lda		(LP),y
				sta		sys::CURLIN+1
				lda		CONTTP
				sta		TP
				lda		CONTTP+1
				sta		TP+1
				stz		ES
				stz		BASE
				stz		CONTLP+1		; consume the saved continuation
				jmp		STMT
