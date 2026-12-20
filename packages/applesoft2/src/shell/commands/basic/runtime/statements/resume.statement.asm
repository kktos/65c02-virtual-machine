S_RESUME:								; the statement that failed runs again
				ldy		#RuntimeWorkspace.ERRLP+1
				lda		(WORKPTR),y
				bne		:ok
				jmp		E_SYNTAX		; no error yet
:ok
				sta		LP+1
				dey
				lda		(WORKPTR),y
				sta		LP
				ldy		#2				; CURLIN as it was
				lda		(LP),y
				sta		sys::CURLIN
				iny
				lda		(LP),y
				sta		sys::CURLIN+1
				ldy		#RuntimeWorkspace.ERRTP
				lda		(WORKPTR),y
				sta		TP
				iny
				lda		(WORKPTR),y
				sta		TP+1
				jmp		STMT
