; The string heap, from HIMEM down to STREND (the end of the variable banks). A block, laid out so that the heap can be
; walked in both directions:
;     +0  the owner: the address of the descriptor (length, address) that holds the string, 0 for a temporary
;     +2  length (1-255)
;     +3  the bytes
;     +3+length  the length again
; A string variable owns its block; a temporary (a concatenation, LEFT$, STR$...) is unowned until a LET adopts it, a
; value read from a variable that is assigned to another is copied (so a block has one owner). The owner of a block is
; valid only while its descriptor still points to the block: a variable assigned again leaves its old block unowned and
; stale, and the collector takes it. A literal lives in the program, outside the heap, and is shared.
; The values in flight (V and the strings in ESTK) are not owners: the collector fixes them as it moves the blocks.

INITHEAP:								; empty, from HIMEM
				lda		HIMEMV
				sta		FRETOP
				lda		HIMEMV+1
				sta		FRETOP+1
				rts

ALLOC:									; A = length (1-255): a new block, DA = its bytes; the collector runs if the heap is full
				sta		ALN
				jsr		:fit
				bcs		:ok
				jsr		GC
				jsr		:fit
				bcs		:ok
				jmp		E_MEM
:fit									; TMP = FRETOP - (length + 4): C set if it is not below STREND
				lda		ALN
				clc
				adc		#BLOCK_OVERHEAD
				sta		TMP
				stz		TMP+1
				bcc		:noCarry
				inc		TMP+1
:noCarry
				sec
				lda		FRETOP
				sbc		TMP
				sta		TMP
				lda		FRETOP+1
				sbc		TMP+1
				sta		TMP+1
				bcc		:fitDone

				lda		TMP
				cmp		STREND
				lda		TMP+1
				sbc		STREND+1
:fitDone
				rts
:ok
				lda		TMP
				sta		FRETOP
				sta		SA
				lda		TMP+1
				sta		FRETOP+1
				sta		SA+1
				ldy		#B_OWNER
				tya
				sta		(SA),y			; no owner
				iny
				sta		(SA),y
				iny
				lda		ALN
				sta		(SA),y			; the length, before the bytes
				clc
				lda		SA
				adc		#BLOCK_HEAD
				sta		DA
				lda		SA+1
				sta		DA+1
				bcc		:footer
				inc		DA+1
:footer
				lda		ALN				; the footer follows the payload at DA
				tay
				sta		(DA),y
				rts

BPOWNER:								; SA = a block: C set and DA = its owner's descriptor if the owner still points to it. OD = its bytes
				clc
				lda		SA
				adc		#BLOCK_HEAD
				sta		OD
				lda		SA+1
				adc		#0
				sta		OD+1
				lda		(SA)
				sta		DA
				ldy		#B_OWNER+1
				lda		(SA),y
				sta		DA+1
				ora		DA
				beq		:no

				ldy		#B_LEN
				lda		(SA),y
				cmp		(DA)			; the owner's length
				bne		:no

				ldy		#D_ADDR
				lda		OD
				cmp		(DA),y
				bne		:no

				iny
				lda		OD+1
				cmp		(DA),y
				bne		:no

				sec
				rts
:no
				clc
				rts

; The collector: the blocks from the top of the heap down; a live one slides up against the live ones above it.
; Live: it has a valid owner, or a value in flight points to it (ROOTS, a list of descriptors' addresses).
GC:
				stz		RC				; the roots: V, then the strings in ESTK
				lda		TYPE
				cmp		#ValueType::String
				bne		:stk

				lda		#<V0
				ldy		#>V0
				jsr		ADDROOT
:stk
				ldx		#0
:roots
				cpx		ES
				bcs		:go

				lda		ESTK+ExprEntry.Type,x
				cmp		#ValueType::String
				bne		:nx

				phx
				txa
				clc
				adc		#ExprEntry.Value	; (ESTK is page aligned)
				ldy		#>ESTK
				jsr		ADDROOT
				plx
:nx
				txa
				clc
				adc		#ENTRY
				tax
				bra		:roots
:go
				lda		HIMEMV			; GP: the end of the block looked at; DT: where the live ones end up
				sta		GP
				sta		DT
				lda		HIMEMV+1
				sta		GP+1
				sta		DT+1
:block
				lda		GP+1			; done when GP reaches FRETOP
				cmp		FRETOP+1
				bne		:more
				lda		GP
				cmp		FRETOP
				bne		:more

				lda		DT
				sta		FRETOP
				lda		DT+1
				sta		FRETOP+1
				rts

:more
				sec						; the length is the last byte
				lda		GP
				sbc		#1
				sta		SA
				lda		GP+1
				sbc		#0
				sta		SA+1
				lda		(SA)
				sta		GN
				sec						; SA = the block's start: GP - length - 4
				lda		GP
				sbc		GN
				sta		SA
				lda		GP+1
				sbc		#0
				sta		SA+1
				sec
				lda		SA
				sbc		#BLOCK_OVERHEAD
				sta		SA
				lda		SA+1
				sbc		#0
				sta		SA+1
				jsr		BPOWNER			; (OD = its bytes)
				lda		#0
				rol						; 1 if it has an owner
				sta		GF
				bne		:live
				ldx		#0				; or a value in flight
:find
				cpx		RC
				beq		:dead

				txa
				tay
				lda		(SBUF),y
				sta		DA
				iny
				lda		(SBUF),y
				sta		DA+1
				ldy		#D_ADDR
				lda		(DA),y
				cmp		OD
				bne		:nf
				iny
				lda		(DA),y
				cmp		OD+1
				beq		:live
:nf
				inx
				inx
				bra		:find
:dead
				lda		SA				; dropped: the walk goes on below it
				sta		GP
				lda		SA+1
				sta		GP+1
				bra		:block
:live									; the new place: DT - length - 4, its bytes 3 above
				sec
				lda		DT
				sbc		GN
				sta		NW
				lda		DT+1
				sbc		#0
				sta		NW+1
				sec
				lda		NW
				sbc		#BLOCK_OVERHEAD
				sta		NW
				lda		NW+1
				sbc		#0
				sta		NW+1
				clc
				lda		NW
				adc		#BLOCK_HEAD
				sta		ND
				lda		NW+1
				adc		#0
				sta		ND+1
				lda		GF				; its owner, read again from the header (the search above used DA)
				beq		:roots2
				lda		(SA)
				sta		DA
				ldy		#B_OWNER+1
				lda		(SA),y
				sta		DA+1
				ldy		#D_ADDR
				lda		ND
				sta		(DA),y
				iny
				lda		ND+1
				sta		(DA),y
:roots2									; the values in flight that point to it
				ldx		#0
:fix
				cpx		RC
				bne		:fix1
				jmp		:move
:fix1
				txa
				tay
				lda		(SBUF),y
				sta		DA
				iny
				lda		(SBUF),y
				sta		DA+1
				ldy		#D_ADDR
				lda		(DA),y
				cmp		OD
				bne		:nx2

				iny
				lda		(DA),y
				cmp		OD+1
				bne		:nx2
				lda		ND+1
				sta		(DA),y
				dey
				lda		ND
				sta		(DA),y
:nx2
				inx
				inx
				bra		:fix
:move									; to NW, from the end: the bytes and the last length (3 + length + 1 from +3), then the header
				lda		NW
				cmp		SA
				bne		:copy
				lda		NW+1
				cmp		SA+1
				beq		:moved
:copy
				clc
				lda		SA
				adc		#BLOCK_HEAD
				sta		OD
				lda		SA+1
				adc		#0
				sta		OD+1
				ldy		GN
:cp
				lda		(OD),y
				sta		(ND),y
				dey
				cpy		#Y_WRAP
				bne		:cp

				ldy		#B_LEN
:hd
				lda		(SA),y
				sta		(NW),y
				dey
				bpl		:hd
:moved
				lda		SA
				sta		GP
				lda		NW
				sta		DT
				lda		SA+1
				sta		GP+1
				lda		NW+1
				sta		DT+1
				jmp		:block

ADDROOT:								; A/Y = a descriptor's address
				phy
				ldy		RC
				sta		(SBUF),y
				iny
				pla
				sta		(SBUF),y
				iny
				sty		RC
				rts
