; Arrays. A cell (2 bytes, in the bank at ARRB) holds the address of the array's block, 0 while it is not dimensioned. A block:
;     +0         the number of dimensions n
;     +1         the largest subscript of each, 2 bytes (the array holds that + 1 elements in each dimension)
;     +1+2n      the elements, the first subscript varying fastest: REAL 5 bytes, INTEGER 2, STRING 3 (length, address),
;                all zero at first. A string element is a descriptor like a variable's: it owns its heap block.
; The blocks are laid one after the other from the end of the banks (STREND, which grows) up to the string heap (FRETOP).
; An array used with no DIM is dimensioned 10 in each dimension, as the ROM does.
; The subscripts of a reference are evaluated into SUBB (a nested reference, A(B(1)), keeps its own on the hardware stack).

				.option	charmap none

MULR			.equ	sys::RES		; MUL16's product (the float's FMULT one: no float operation runs in between)

				.proc	MUL16
					stz		MULR
					stz		MULR+1
loop:
					lda		AMUL
					ora		AMUL+1
					beq		done
					lsr		AMUL+1
					ror		AMUL
					bcc		shift
					clc
					lda		MULR
					adc		ACC
					sta		MULR
					lda		MULR+1
					adc		ACC+1
					sta		MULR+1
					bcs		over
shift:
					asl		ACC
					rol		ACC+1
					bcc		loop
					lda		AMUL		; a bit of ACC went out: fine only if no multiplier bit is left to use it
					ora		AMUL+1
					bne		over
done:
					lda		MULR
					sta		ACC
					lda		MULR+1
					sta		ACC+1
					clc
					rts
over:
					sec
					rts
				.end

				.proc	SUBINT
					lda		TYPE
					beq		int
					cmp		#ValueType::String
					bne		real
					jmp		E_TYPE
int:
					lda		V1
					bpl		ok
					jmp		E_QUANT		; negative
real:
					lda		sys::FACS
					bpl		more
					jmp		E_QUANT
more:
					jmp		FACINT		; (?ILLEGAL QUANTITY beyond 16 bits too: it also keeps the sign out)
ok:
					rts
				.end

				.proc	GETSUBS
					lda		(TP)
					cmp		#'('
					beq		open
					jmp		E_SYNTAX
open:
					lda		#0
					pha					; the count, always on top of the values waiting on the stack
next:
					jsr		INCTP		; past the '(' or the ','
					jsr		EVAL
					jsr		SUBINT
					pla
					tax
					lda		V1
					pha
					lda		V0
					pha
					inx
					txa
					pha
					lda		(TP)
					cmp		#','
					beq		next
					cmp		#')'
					beq		close
					jmp		E_SYNTAX
close:
					jsr		INCTP
					pla
					sta		ADIM
					cmp		#MAX_DIMS+1
					bcc		room
					jmp		E_SUBSCRIPT
room:
					tax					; the last subscript came off first
take:
					dex
					bmi		done
					txa
					asl
					tay
					pla
					sta		SUBB,y
					pla
					sta		SUBB+1,y
					bra		take
done:
					rts
				.end

; The element an array reference names. TP at the array marker, a slot, then the subscripts.
; Out: PTR = the element's address, AMK = its marker, TP past the ')'.
				.proc	ARRELEM
					lda		(TP)
					sta		AMK
					jsr		NEXTTP
					jsr		ARRADR		; PTR = the cell
					jsr		INCTP
					lda		AMK			; (the subscripts may hold a reference too: what is needed after them waits on the stack)
					pha
					lda		PTR+1
					pha
					lda		PTR
					pha
					jsr		GETSUBS
					pla
					sta		ACELL
					pla
					sta		ACELL+1
					pla
					sta		AMK
					lda		(ACELL)
					sta		PTR
					ldy		#1
					lda		(ACELL),y
					sta		PTR+1
					ora		PTR
					bne		have
					jsr		AUTODIM		; no DIM: 10 in each dimension
					bra		found
have:
					lda		(PTR)
					cmp		ADIM
					beq		found
					jmp		E_SUBSCRIPT	; the wrong number of subscripts
found:									; the offset, from the last subscript to the first: acc = acc * (size+1) + subscript
					ldx		ADIM
					dex
					txa
					asl
					tay
					lda		SUBB,y
					sta		ACC
					lda		SUBB+1,y
					sta		ACC+1
					iny					; (the sizes are at +1 + 2 * k)
					lda		(PTR),y
					cmp		ACC
					iny
					lda		(PTR),y
					sbc		ACC+1
					bcs		next
					jmp		E_SUBSCRIPT
next:
					dex
					bmi		scaled
					txa
					asl
					tay
					iny
					lda		(PTR),y		; size - subscript must not be negative
					cmp		SUBB-1,y
					pha
					iny
					lda		(PTR),y
					sbc		SUBB-1,y
					bcs		inside
					pla
					jmp		E_SUBSCRIPT
inside:
					sta		AMUL+1
					pla
					sta		AMUL
					inc		AMUL		; size + 1
					bne		mult
					inc		AMUL+1
mult:
					jsr		MUL16
					txa
					asl
					tay
					clc
					lda		ACC
					adc		SUBB,y
					sta		ACC
					lda		ACC+1
					adc		SUBB+1,y
					sta		ACC+1
					bra		next
scaled:									; * the element's size
					ldx		AMK
					lda		ESIZE-FastMarker::RealArray,x
					sta		AMUL
					stz		AMUL+1
					jsr		MUL16
					clc					; + the header: 1 + 2n
					lda		ADIM
					asl
					sec
					adc		PTR
					sta		PTR
					bcc		add
					inc		PTR+1
add:
					clc
					lda		PTR
					adc		ACC
					sta		PTR
					lda		PTR+1
					adc		ACC+1
					sta		PTR+1
					rts
				.end

ESIZE:			.db		5, 2, 3			; the elements' sizes: real, integer, string

				.proc	AUTODIM
					ldy		#0
					ldx		ADIM
fill:
					lda		#10
					sta		DIMB,y
					iny
					lda		#0
					sta		DIMB,y
					iny
					dex
					bne		fill
					jmp		ALLOCARR
				.end

				.proc	ALLOCARR
					lda		#1			; the elements: the product of (size + 1)
					sta		ACC
					stz		ACC+1
					ldx		ADIM
					ldy		#0
count:
					clc
					lda		DIMB,y
					adc		#1
					sta		AMUL
					lda		DIMB+1,y
					adc		#0
					sta		AMUL+1
					jsr		MUL16
					bcs		mem
					iny
					iny
					dex
					bne		count
					ldx		AMK			; * their size
					lda		ESIZE-FastMarker::RealArray,x
					sta		AMUL
					stz		AMUL+1
					jsr		MUL16
					bcs		mem
					lda		ADIM		; + the header
					asl
					sec
					adc		ACC
					sta		ACC
					bcc		size
					inc		ACC+1
					beq		mem
size:
					jsr		fit
					bcs		room
					jsr		GC			; the strings' garbage may be what is in the way
					jsr		fit
					bcs		room
mem:
					jmp		E_MEM
fit:									; TMP = STREND + ACC: C set if it is not above FRETOP
					clc
					lda		STREND
					adc		ACC
					sta		TMP
					lda		STREND+1
					adc		ACC+1
					sta		TMP+1
					bcs		no
					lda		FRETOP
					cmp		TMP
					lda		FRETOP+1
					sbc		TMP+1
					rts
no:
					clc
					rts
room:
					lda		STREND		; the block
					sta		PTR
					sta		SA
					lda		STREND+1
					sta		PTR+1
					sta		SA+1
					lda		TMP			; the heap's floor moves up
					sta		STREND
					lda		TMP+1
					sta		STREND+1
					ldy		#0			; zeroed
zero:
					lda		ACC
					ora		ACC+1
					beq		built
					lda		#0
					sta		(SA),y
					iny
					bne		count16
					inc		SA+1
count16:
					lda		ACC
					bne		lower
					dec		ACC+1
lower:
					dec		ACC
					bra		zero
built:
					lda		ADIM		; the header
					sta		(PTR)
					lda		ADIM
					asl
					tax					; X = bytes of sizes
					ldy		#0
sizes:
					cpx		#0
					beq		link
					lda		DIMB,y
					iny
					sta		(PTR),y
					dex
					bra		sizes
link:
					ldy		#0
					lda		PTR
					sta		(ACELL),y
					iny
					lda		PTR+1
					sta		(ACELL),y
					rts
				.end

				.proc	S_DIM
item:
					lda		(TP)
					cmp		#FastMarker::RealVar
					bcc		syntax
					cmp		#FastMarker::RealArray
					bcc		simple
					cmp		#FastMarker::StringArray+1
					bcs		syntax
					sta		AMK
					jsr		NEXTTP
					jsr		ARRADR
					jsr		INCTP
					lda		AMK
					pha
					lda		PTR+1
					pha
					lda		PTR
					pha
					jsr		GETSUBS
					pla
					sta		ACELL
					pla
					sta		ACELL+1
					pla
					sta		AMK
					lda		(ACELL)
					ldy		#1
					ora		(ACELL),y
					beq		fresh
					jmp		E_REDIM
fresh:
					lda		ADIM		; the dimensions: SUBB to DIMB
					asl
					tax
					ldy		#0
copy:
					lda		SUBB,y
					sta		DIMB,y
					iny
					dex
					bne		copy
					jsr		ALLOCARR
					bra		more
simple:
					jsr		INCTP		; the marker and its slot
					jsr		INCTP
more:
					lda		(TP)
					cmp		#','
					bne		end
					jsr		INCTP
					bra		item
end:
					cmp		#':'
					beq		done
					cmp		#0
					beq		done
syntax:
					jmp		E_SYNTAX
done:
					jmp		STMT
				.end

				.proc	ARRVAL
					jsr		ARRELEM
					ldy		#0
					lda		AMK
					cmp		#FastMarker::RealArray
					beq		real
					cmp		#FastMarker::IntArray
					beq		int
					lda		(PTR),y		; a string: length, address
					sta		V0
					iny
					lda		(PTR),y
					sta		V1
					iny
					lda		(PTR),y
					sta		V2
					lda		#ValueType::String
					sta		TYPE
					rts
int:
					lda		(PTR),y
					sta		V0
					iny
					lda		(PTR),y
					sta		V1
					stz		TYPE
					rts
real:
					lda		PTR
					ldy		PTR+1
					jsr		MOVFM
					lda		#ValueType::Real
					sta		TYPE
					rts
				.end
