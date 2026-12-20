; HIMEM: address, LOMEM: address, CLEAR: where the string heap starts and where the variables do.
; Like the ROM's, each one clears the variables, the arrays and the strings, and empties the control stack.
; HIMEM: the heap's top, at most resident::HIMEMPAGE (the start of the command line).
; LOMEM: the banks' base, never inside the fast form: an address in it (its end is in the header, FastHeader.End) puts them at its end.
; Both are back to their defaults at each RUN.

S_CLEAR:
				jsr		CLEARALL
				jmp		ENDSTMT

S_HIMEM:
				jsr		EVADDR
				lda		V1
				cmp		resident::HIMEMPAGE
				bcc		:ok
				bne		:bad
				lda		V0
				bne		:bad
:ok
				lda		V0
				sta		HIMEMV
				lda		V1
				sta		HIMEMV+1
				jsr		CLEARALL
				jsr		CHKROOM
				jmp		ENDSTMT
:bad
				jmp		E_MEM

S_LOMEM:
				jsr		EVADDR
				ldy		#FastHeader.End	; at or above the fast form's end: as it is
				lda		V0
				cmp		(HDR),y
				iny
				lda		V1
				sbc		(HDR),y
				bcs		:set
				lda		V0				; below its start: as it is
				cmp		HDR
				lda		V1
				sbc		HDR+1
				bcc		:set
				lda		(HDR),y			; inside it: at its end
				sta		V1
				dey
				lda		(HDR),y
				sta		V0
:set
				lda		V0
				sta		BANKS_VARS_BASE
				lda		V1
				sta		BANKS_VARS_BASE+1
				jsr		CLEARALL
				jsr		CHKROOM
				jmp		ENDSTMT

CLEARALL:								; the variables, the arrays, the strings and the FN cleared (the heap empty), no FOR or GOSUB left
				stz		CS
				jmp		INITVARS

CHKROOM:								; the heap's top must be above the banks' end, else ?OUT OF MEMORY
				lda		FRETOP
				cmp		STREND
				lda		FRETOP+1
				sbc		STREND+1
				bcc		:bad
				rts
:bad
				jmp		E_MEM
