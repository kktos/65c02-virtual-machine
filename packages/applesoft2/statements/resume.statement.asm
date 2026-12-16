S_RESUME:								; the statement that failed runs again
				lda		ERRLP+1
				bne		:ok
				jmp		E_SYNTAX		; no error yet
:ok
				sta		LP+1
				lda		ERRLP
				sta		LP
				ldy		#2				; CURLIN as it was
				lda		(LP),y
				sta		sys::CURLIN
				iny
				lda		(LP),y
				sta		sys::CURLIN+1
				lda		ERRTP
				sta		TP
				lda		ERRTP+1
				sta		TP+1
				jmp		STMT
