/*
DATA, READ, RESTORE. The DATA table indexes typed item streams in the program lines.
INPUT and GET use PARSEITEM to read text from the keyboard.
*/

				.option	charmap none

DATA_ENTRY_SIZE	.equ	4
DR_PAYLOAD		.equ	1
DR_TEXT_BYTES	.equ	2
DR_FLOAT_GUARD	.equ	DR_PAYLOAD+5

S_DATA:									; TP at the address after the item stream
				ldy		#1
				lda		(TP),y
				tax
				lda		(TP)
				sta		TP
				stx		TP+1
				jmp		STMT

S_RESTORE:
				jsr		DATARESET
				jmp		STMT

DATARESET:								; the next item READ gives is the first DATA's first
				ldy		#FastHeader.DataTable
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

READITEM:
				lda		RDMORE
				beq		:next
				lda		RDREC
				sta		SA
				lda		RDREC+1
				sta		SA+1
				lda		(SA)
				bne		:item
:next
				lda		RDTAB
				sta		SA
				lda		RDTAB+1
				sta		SA+1
				lda		(SA)
				sta		RDREC
				ldy		#1
				lda		(SA),y
				sta		RDREC+1
				ora		RDREC
				bne		:found
				jmp		E_DATA
:found
				iny
				lda		(SA),y
				sta		RDLINE
				iny
				lda		(SA),y
				sta		RDLINE+1
				clc
				lda		RDTAB
				adc		#DATA_ENTRY_SIZE
				sta		RDTAB
				bcc		:table
				inc		RDTAB+1
:table
				lda		RDREC
				sta		SA
				lda		RDREC+1
				sta		SA+1
				lda		#1
				sta		RDMORE
				lda		(SA)
:item
				cmp		#DataItemKind::Byte
				beq		:byte
				cmp		#DataItemKind::Real
				beq		:real
				cmp		#DataItemKind::Empty
				beq		:empty
				cmp		#DataItemKind::Invalid
				beq		:syntax
				ldx		DCLS
				cpx		#FastMarker::StringVar
				beq		:text
				cmp		#DataItemKind::Overflow
				bne		:syntax
				jmp		E_OVER
:syntax
				lda		RDLINE
				sta		sys::CURLIN
				lda		RDLINE+1
				sta		sys::CURLIN+1
				jmp		E_SYNTAX
:text
				ldy		#DR_PAYLOAD
				lda		(SA),y
				sta		V0
				clc
				lda		SA
				adc		#DR_TEXT_BYTES
				sta		V1
				lda		SA+1
				adc		#0
				sta		V2
				clc
				lda		V1
				adc		V0
				sta		RDREC
				lda		V2
				adc		#0
				sta		RDREC+1
				lda		#ValueType::String
				sta		TYPE
				rts
:empty
				stz		V0
				stz		V1
				stz		TYPE
				lda		#DR_PAYLOAD
				jsr		:advance
				lda		DCLS
				cmp		#FastMarker::StringVar
				bne		:done
				lda		#ValueType::String
				sta		TYPE
				rts
:byte
				stz		TYPE
				ldy		#DR_PAYLOAD
				lda		(SA),y
				sta		V0
				stz		V1
				lda		#DR_PAYLOAD+1
				bra		:number
:real
				clc
				lda		SA
				adc		#DR_PAYLOAD
				ldy		SA+1
				bcc		:load
				iny
:load
				jsr		MOVFM
				ldy		#DR_FLOAT_GUARD
				lda		(SA),y
				sta		sys::FACEXT
				lda		#ValueType::Real
				sta		TYPE
				lda		#DR_FLOAT_GUARD+1
:number
				jsr		:advance
				lda		DCLS
				cmp		#FastMarker::StringVar
				bne		:done
				jsr		TOFAC
				callTo	sys::FOUT, MAP_ROM
				ldx		#0
				lda		sys::FOUTBUF
				cmp		#' '
				bne		:format
				inx
:format
				jmp		FSTRCOPY
:advance
				clc
				adc		RDREC
				sta		RDREC
				bcc		:done
				inc		RDREC+1
:done
				rts

TXFROM:									; TXTPTR = A/X - 1: the character before the item, CHRGET reads the one after it
				sec
				sbc		#1
				sta		sys::TXTPTR
				txa
				sbc		#0
				sta		sys::TXTPTR+1
				rts

TXINC:
				inc		sys::TXTPTR
				bne		:done
				inc		sys::TXTPTR+1
:done
				rts

ATEND:									; Z set: TXTPTR is at PEND
				lda		sys::TXTPTR
				cmp		PEND
				bne		:no
				lda		sys::TXTPTR+1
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
				cmp		#FastMarker::StringVar
				beq		:string
				jsr		sys::CHRGET		; the first character, spaces skipped
				sta		IFIRST
				jsr		FIN
				lda		#ValueType::Real
				sta		TYPE
				bra		:tail
:string
				lda		#ValueType::String
				sta		TYPE
				jsr		sys::CHRGET
				sta		IFIRST
				stz		V0
				cmp		#'"'
				beq		:quoted
				lda		sys::TXTPTR		; unquoted: up to a ','
				sta		V1
				lda		sys::TXTPTR+1
				sta		V2
:plain
				jsr		ATEND
				beq		:tail
				lda		(sys::TXTPTR)
				cmp		#','
				beq		:tail
				inc		V0
				jsr		TXINC
				bra		:plain
:quoted									; up to the closing quote, then the spaces
				jsr		TXINC
				lda		sys::TXTPTR
				sta		V1
				lda		sys::TXTPTR+1
				sta		V2
:inside
				jsr		ATEND
				beq		:tail
				lda		(sys::TXTPTR)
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
				lda		(sys::TXTPTR)
				cmp		#' '
				bne		:tail
				jsr		TXINC
				bra		:spaces
:tail
				jsr		ATEND
				beq		:good
				lda		(sys::TXTPTR)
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
