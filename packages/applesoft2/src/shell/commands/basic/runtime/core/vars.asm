; The variable banks: their layout from the program's header, a slot's address.
; In order from BANKS: REAL (5 bytes a slot), INT (2), STR (3), the arrays' cells (2), the FN slots (3), then the arrays' blocks.

INITVARS:								; the banks' addresses from the header's counts (REAL 5 bytes, INT 2, STR 3), all cleared
				ldy		#FastHeader.RealSlots
				lda		(HDR),y			; REAL slots * 5
				sta		TMP
				stz		TMP+1
				asl		TMP
				rol		TMP+1
				asl		TMP
				rol		TMP+1
				clc
				lda		TMP
				adc		(HDR),y
				sta		TMP
				bcc		:a
				inc		TMP+1
:a
				clc
				lda		TMP
				adc		BANKS_VARS_BASE
				sta		INTB
				lda		TMP+1
				adc		BANKS_VARS_BASE+1
				sta		INTB+1
				ldy		#FastHeader.IntSlots
				lda		(HDR),y			; INT slots * 2
				sta		TMP
				stz		TMP+1
				asl		TMP
				rol		TMP+1
				clc
				lda		INTB
				adc		TMP
				sta		STRB
				lda		INTB+1
				adc		TMP+1
				sta		STRB+1
				ldy		#FastHeader.StrSlots
				lda		(HDR),y			; STR slots * 3
				sta		TMP
				stz		TMP+1
				asl		TMP
				rol		TMP+1
				clc
				lda		TMP
				adc		(HDR),y
				sta		TMP
				bcc		:b
				inc		TMP+1
:b
				clc
				lda		TMP
				adc		STRB
				sta		ARRB			; the arrays' cells follow the strings
				lda		TMP+1
				adc		STRB+1
				sta		ARRB+1
				jsr		ARRFNBANKS		; then the FN slots: TMP = the banks' end
				lda		BANKS_VARS_BASE	; clear BANKS .. the end
				sta		PTR
				lda		BANKS_VARS_BASE+1
				sta		PTR+1
:clear
				lda		PTR
				cmp		TMP
				bne		:z
				lda		PTR+1
				cmp		TMP+1
				beq		:done
:z
				lda		#0
				sta		(PTR)
				inc		PTR
				bne		:clear
				inc		PTR+1
				bra		:clear
:done
				lda		PTR				; the heap's floor, the heap empty
				sta		STREND
				lda		PTR+1
				sta		STREND+1
				jmp		INITHEAP

VARADR:									; A = slot, X = scalar marker: PTR = the variable's address
				sta		TMP
				stz		TMP+1
				cpx		#FastMarker::StringVar
				beq		:str
				cpx		#FastMarker::RealVar
				beq		:real
				asl		TMP				; 2 * slot
				rol		TMP+1
				clc
				lda		INTB
				adc		TMP
				sta		PTR
				lda		INTB+1
				adc		TMP+1
				sta		PTR+1
				rts
:str
				lda		TMP				; 3 * slot
				asl		TMP
				rol		TMP+1
				clc
				adc		TMP
				sta		TMP
				lda		TMP+1
				adc		#0
				sta		TMP+1
				clc
				lda		STRB
				adc		TMP
				sta		PTR
				lda		STRB+1
				adc		TMP+1
				sta		PTR+1
				rts

:real									; 5 * slot
				lda		TMP
				asl		TMP
				rol		TMP+1
				asl		TMP
				rol		TMP+1
				clc
				adc		TMP
				sta		TMP
				lda		TMP+1
				adc		#0
				sta		TMP+1
				clc
				lda		TMP
				adc		BANKS_VARS_BASE
				sta		PTR
				lda		TMP+1
				adc		BANKS_VARS_BASE+1
				sta		PTR+1
				rts

ARRADR:									; A = slot, AMK = the array's marker: PTR = its cell
				pha
				stz		TMP+1
				lda		AMK
				cmp		#FastMarker::RealArray
				beq		:first
				ldy		#FastHeader.RealArraySlots	; the integer arrays follow the real ones, the strings the integer ones
				lda		(HDR),y
				sta		TMP
				lda		AMK
				cmp		#FastMarker::IntArray
				beq		:base
				iny
				clc
				lda		TMP
				adc		(HDR),y
				sta		TMP
				bcc		:base
				inc		TMP+1
				bra		:base
:first
				stz		TMP
:base
				pla						; + slot
				clc
				adc		TMP
				sta		TMP
				bcc		:x2
				inc		TMP+1
:x2
				asl		TMP				; 2 bytes a cell
				rol		TMP+1
				clc
				lda		ARRB
				adc		TMP
				sta		PTR
				lda		ARRB+1
				adc		TMP+1
				sta		PTR+1
				rts

ARRFNBANKS:								; ARRB is set: FNB after the cells (2 bytes each, the three classes together), TMP = the end of the FN slots (3 each)
				ldy		#FastHeader.RealArraySlots
				lda		(HDR),y
				iny
				clc
				adc		(HDR),y
				sta		TMP
				lda		#0
				adc		#0
				sta		TMP+1
				ldy		#FastHeader.StrArraySlots
				lda		(HDR),y
				clc
				adc		TMP
				sta		TMP
				bcc		:a
				inc		TMP+1
:a
				asl		TMP				; * 2
				rol		TMP+1
				clc
				lda		ARRB
				adc		TMP
				sta		FNB
				lda		ARRB+1
				adc		TMP+1
				sta		FNB+1
				ldy		#FastHeader.FnSlots	; FN slots * 3
				lda		(HDR),y
				sta		TMP
				stz		TMP+1
				asl		TMP
				rol		TMP+1
				clc
				lda		TMP
				adc		(HDR),y
				sta		TMP
				bcc		:b
				inc		TMP+1
:b
				clc
				lda		TMP
				adc		FNB
				sta		TMP
				lda		TMP+1
				adc		FNB+1
				sta		TMP+1
				rts

FNADR:									; A = an FN's slot: PTR = its 3 bytes (3 * slot + FNB)
				sta		TMP
				stz		TMP+1
				asl		TMP
				rol		TMP+1
				clc
				adc		TMP				; (A is the slot still)
				sta		TMP
				lda		TMP+1
				adc		#0
				sta		TMP+1
				clc
				lda		FNB
				adc		TMP
				sta		PTR
				lda		FNB+1
				adc		TMP+1
				sta		PTR+1
				rts
