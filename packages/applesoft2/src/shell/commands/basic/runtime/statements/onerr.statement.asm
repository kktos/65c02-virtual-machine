S_ONERR:								; ONERR GOTO n: an error goes to line n, nothing printed (ERRNUM, ERRLIN say what and where)
				lda		(TP)
				cmp		#TOK_GOTO
				beq		:go
				jmp		E_SYNTAX
:go
				jsr		NEXTTP			; the line's address: 0 = a line that does not exist
				tax
				ldy		#1
				lda		(TP),y
				bne		:ok
				jmp		E_UNDEF
:ok
				ldy		#RuntimeWorkspace.ONERRH+1
				sta		(WORKPTR),y
				dey
				txa
				sta		(WORKPTR),y
				lda		#sys::ONERR_ON
				sta		sys::ONERRF
				clc						; past the address and the line number
				lda		TP
				adc		#4
				sta		TP
				bcc		:done
				inc		TP+1
:done
				jmp		EOL				; the ROM skips the rest of the line
