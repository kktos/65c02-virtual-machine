				.option	charmap none

S_NEXT:
				stz		MSK				; 0: the innermost FOR, 1: the one on DST
				lda		(TP)
				cmp		#FastMarker::IntVar
				beq		:var
				cmp		#FastMarker::RealVar
				bne		:find
:var
				tax						; the marker
				jsr		NEXTTP
				jsr		VARADR
				lda		PTR
				sta		DST
				lda		PTR+1
				sta		DST+1
				jsr		INCTP
				inc		MSK
:find
				ldx		CS
:f
				beq		:err
				lda		CSTK-1,x
				cmp		#FrameTag::ForInt
				beq		:chk
				cmp		#FrameTag::ForReal
				bne		:err			; a GOSUB in the way: the NEXT belongs to the caller
:chk
				lda		MSK
				beq		:found
				jsr		FVAR
				lda		TMP
				cmp		DST
				bne		:skip
				lda		TMP+1
				cmp		DST+1
				beq		:found
:skip
				jsr		FSIZE
				sta		TMP
				txa
				sec
				sbc		TMP
				tax
				bra		:f
:err
				ldx		#sys::ERR_NEXT
				jmp		ERROR
:found									; X = the end of the frame: what is above it goes
				stx		CS
				lda		CSTK-1,x
				cmp		#FrameTag::ForReal
				bne		:int
				jmp		NEXTREAL
:int
				lda		CSTK-11,x
				sta		DST
				lda		CSTK-10,x
				sta		DST+1
				clc						; var + step
				lda		(DST)
				adc		CSTK-7,x
				sta		L
				ldy		#1
				lda		(DST),y
				adc		CSTK-6,x
				sta		L+1
				bvs		:done			; past 32767: over the limit, which cannot be above it
				lda		L
				sta		(DST)
				lda		L+1
				sta		(DST),y
				lda		CSTK-9,x		; against the limit
				sta		V0
				lda		CSTK-8,x
				sta		V1
				jsr		CMP16
				ldx		CS
				ldy		CSTK-6,x		; the step's sign
				bmi		:down
				cmp		#4				; up: goes on unless var > limit
				beq		:done
				bra		:again
:down
				cmp		#1				; down: goes on unless var < limit
				beq		:done
:again
				ldx		CS
				jsr		RESTORE
				jmp		STMT
:done									; the frame goes
				lda		#11
NEXTPOP:								; A = the size of the frame that ends the loop: it goes, and NEXT I,J goes on
				sta		TMP
				sec
				lda		CS
				sbc		TMP
				sta		CS
				lda		(TP)
				cmp		#','
				bne		:end
				jsr		INCTP			; NEXT I,J
				jmp		S_NEXT
:end
				jmp		STMT

NEXTREAL:								; X = the end of a real FOR frame (CS too)
				lda		CSTK-17,x
				sta		DST
				lda		CSTK-16,x
				sta		DST+1
				txa						; FAC = the step
				sec
				sbc		#10
				ldy		#>CSTK
				jsr		MOVFM
				jsr		SIGN
				sta		MSK
				lda		DST				; var + step
				ldy		DST+1
				jsr		FADD
				ldx		DST
				ldy		DST+1
				jsr		MOVMF
				lda		CS
				sec
				sbc		#15
				ldy		#>CSTK
				jsr		FCOMP			; against the limit: 1 above, $FF below
				sec
				sbc		MSK
				beq		:done			; the step's sign: reached or past the limit
				ldx		CS
				jsr		RESTORE
				jmp		STMT
:done
				lda		#17
				jmp		NEXTPOP

