/*
DATA, READ, RESTORE. A DATA statement is `$83, length, text` in the fast form; the header's DATA table lists their
addresses (the DATA tokens), ended by 0. READ takes the table's next entry when a statement's items are used up.
PARSEITEM, which reads one item (a number or a string) out of text, is shared with INPUT and GET.
*/

S_DATA:									; run: skipped, TP at the length
				lda		(TP)
				sec						; TP + length + 1: past the text
				adc		TP
				sta		TP
				bcc		:done
				inc		TP+1
:done
				jmp		STMT

S_RESTORE:
				jsr		DATARESET
				jmp		STMT

DATARESET:								; the next item READ gives is the first DATA's first
				ldy		#4
				lda		(HDR),y
				sta		RDTAB
				iny
				lda		(HDR),y
				sta		RDTAB+1
				stz		RDMORE
				rts

S_READ:
:var
				jsr		VARTARGET
				jsr		READITEM
				jsr		STOREVAL
				lda		(TP)
				cmp		#','
				bne		:end
				jsr		INCTP
				bra		:var
:end
				jsr		ENDCHK
				jmp		STMT

DATALINE:								; CURLIN = the line holding the DATA at (DA): the last line that starts at or before it
				ldy		#2				; the header's first line
				lda		(HDR),y
				sta		ACC
				iny
				lda		(HDR),y
				sta		ACC+1
:next
				lda		(ACC)			; the line after this one: past DA, or none, and this is it
				ldy		#1
				ora		(ACC),y
				beq		:found
				lda		(ACC),y
				cmp		DA+1
				bcc		:go
				bne		:found
				lda		(ACC)
				cmp		DA
				bcs		:found
:go
				lda		(ACC)			; on to the next line
				pha
				lda		(ACC),y
				sta		ACC+1
				pla
				sta		ACC
				bra		:next
:found
				ldy		#2
				lda		(ACC),y
				sta		CURLIN
				iny
				lda		(ACC),y
				sta		CURLIN+1
				rts

READITEM:								; the next DATA item as the value of a variable of class DCLS: ?OUT OF DATA when there is none
				lda		RDMORE
				bne		:item
				lda		RDTAB			; the next DATA statement
				sta		SA
				lda		RDTAB+1
				sta		SA+1
				lda		(SA)
				sta		DA
				ldy		#1
				lda		(SA),y
				sta		DA+1
				ora		DA
				bne		:found
				jmp		E_DATA
:found
				clc
				lda		RDTAB
				adc		#2
				sta		RDTAB
				bcc		:text
				inc		RDTAB+1
:text									; (DA): the DATA token, its length, its text
				clc
				lda		DA
				adc		#2
				sta		RDPTR
				lda		DA+1
				adc		#0
				sta		RDPTR+1
				clc
				lda		RDPTR
				adc		(DA),y			; (Y is 1: the length)
				sta		RDEND
				lda		RDPTR+1
				adc		#0
				sta		RDEND+1
:item
				lda		RDEND
				sta		PEND
				lda		RDEND+1
				sta		PEND+1
				lda		RDPTR
				ldx		RDPTR+1
				jsr		TXFROM
				jsr		PARSEITEM
				bcc		:ok
				jsr		DATALINE		; the error is reported at the DATA's line, as the ROM
				jmp		E_SYNTAX		; something else than ',' after the item
:ok
				jsr		ITEMEND
				sta		RDMORE			; (a ',' at the end leaves an empty item, as the ROM)
				lda		TXTPTR
				sta		RDPTR
				lda		TXTPTR+1
				sta		RDPTR+1
				rts

TXFROM:									; TXTPTR = A/X - 1: the character before the item, CHRGET reads the one after it
				sec
				sbc		#1
				sta		TXTPTR
				txa
				sbc		#0
				sta		TXTPTR+1
				rts

TXINC:
				inc		TXTPTR
				bne		:done
				inc		TXTPTR+1
:done
				rts

ATEND:									; Z set: TXTPTR is at PEND
				lda		TXTPTR
				cmp		PEND
				bne		:no
				lda		TXTPTR+1
				cmp		PEND+1
:no
				rts

ITEMEND:								; after an item: A = 0 if the text is used up, or 1 (a ',' follows: skipped)
				jsr		ATEND
				beq		:end
				jsr		TXINC
				lda		#1
				rts
:end
				lda		#0
				rts

/*
PARSEITEM: an item of the text at TXTPTR+1 .. PEND as the value of a DCLS variable: a number (TYPE 3, the FAC) or a
string (V: in place in the text). C set: neither ',' nor the end of the text follows.
*/
PARSEITEM:
				lda		DCLS
				cmp		#M_STR
				beq		:string
				jsr		CHRGET			; the first character, spaces skipped
				sta		IFIRST
				jsr		FIN
				lda		#T_REAL
				sta		TYPE
				bra		:tail
:string
				lda		#T_STR
				sta		TYPE
				jsr		CHRGET
				sta		IFIRST
				stz		V0
				cmp		#'"'
				beq		:quoted
				lda		TXTPTR			; unquoted: up to a ','
				sta		V1
				lda		TXTPTR+1
				sta		V2
:plain
				jsr		ATEND
				beq		:tail
				lda		(TXTPTR)
				cmp		#','
				beq		:tail
				inc		V0
				jsr		TXINC
				bra		:plain
:quoted									; up to the closing quote, then the spaces
				jsr		TXINC
				lda		TXTPTR
				sta		V1
				lda		TXTPTR+1
				sta		V2
:inside
				jsr		ATEND
				beq		:tail
				lda		(TXTPTR)
				cmp		#'"'
				beq		:close
				inc		V0
				jsr		TXINC
				bra		:inside
:close
				jsr		TXINC
:spaces
				jsr		ATEND
				beq		:tail
				lda		(TXTPTR)
				cmp		#' '
				bne		:tail
				jsr		TXINC
				bra		:spaces
:tail
				jsr		ATEND
				beq		:good
				lda		(TXTPTR)
				cmp		#','
				beq		:good
				sec
				rts
:good
				clc
				rts

MKTEMP:									; the string V (outside the heap: a buffer) copied into a block: a temporary the variable adopts
				lda		V0
				beq		:done
				jsr		ALLOC
				lda		V1
				sta		SA
				lda		V2
				sta		SA+1
				ldy		#0
:copy
				lda		(SA),y
				sta		(DA),y
				iny
				cpy		V0
				bne		:copy
				lda		DA
				sta		V1
				lda		DA+1
				sta		V2
:done
				rts
