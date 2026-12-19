; The control stack CSTK and its helpers, shared by FOR/NEXT, GOSUB/RETURN and ON.
;   FOR   var (2), limit (2), step (2), TP (2), LP (2), tag  (11 bytes)
;   GOSUB TP (2), LP (2), tag                                 (5 bytes)
; A FOR on a real variable has a frame of 17 bytes: var (2), limit (5), step (5), TP (2), LP (2), tag. A frame's TP and LP
; are where to go on (after the FOR, after the GOSUB).


INTCHK:									; the value just evaluated must be an integer (V0/V1): a real is floored, ?ILLEGAL QUANTITY beyond 16 bits
				lda		TYPE
				beq		:ok
				cmp		#1
				bne		:real
				jmp		E_TYPE
:real
				jmp		FACINT
:ok
				rts

FSIZE:									; X = the end of a frame: A = its size
				lda		CSTK-1,x
				cmp		#FrameTag::ForReal
				beq		:real
				cmp		#FrameTag::ForInt
				beq		:int
				lda		#5
				rts
:real
				lda		#17
				rts
:int
				lda		#11
				rts

FVAR:									; X = the end of a FOR frame: TMP = its variable's address
				lda		CSTK-1,x
				cmp		#FrameTag::ForReal
				beq		:real
				lda		CSTK-11,x
				sta		TMP
				lda		CSTK-10,x
				sta		TMP+1
				rts
:real
				lda		CSTK-17,x
				sta		TMP
				lda		CSTK-16,x
				sta		TMP+1
				rts

DROPFOR:								; a FOR on DST already open: its frame, and what is above it, goes
				ldx		CS
:old
				beq		:done
				lda		CSTK-1,x
				cmp		#FrameTag::ForInt
				beq		:for
				cmp		#FrameTag::ForReal
				bne		:done
:for
				jsr		FVAR
				lda		TMP
				cmp		DST
				bne		:next
				lda		TMP+1
				cmp		DST+1
				bne		:next
				jsr		FSIZE
				sta		PRI
				txa
				sec
				sbc		PRI
				sta		CS
				rts
:next
				jsr		FSIZE
				sta		PRI
				txa
				sec
				sbc		PRI
				tax
				bra		:old
:done
				rts

PUSHC:									; A onto the control stack
				ldx		CS
				sta		CSTK,x
				inc		CS
				rts

SETCUR:									; CURLIN from LP
				ldy		#2
				lda		(LP),y
				sta		sys::CURLIN
				iny
				lda		(LP),y
				sta		sys::CURLIN+1
				rts

RESTORE:								; X = the end of a frame: TP and LP from it
				lda		CSTK-5,x
				sta		TP
				lda		CSTK-4,x
				sta		TP+1
				lda		CSTK-3,x
				sta		LP
				lda		CSTK-2,x
				sta		LP+1
				jmp		SETCUR

PUSHGO:									; a GOSUB frame returning to TMP
				lda		CS
				cmp		#250
				bcc		:room
				jmp		E_MEM
:room
				lda		TMP
				jsr		PUSHC
				lda		TMP+1
				jsr		PUSHC
				lda		LP
				jsr		PUSHC
				lda		LP+1
				jsr		PUSHC
				lda		#FrameTag::Gosub
				jmp		PUSHC

