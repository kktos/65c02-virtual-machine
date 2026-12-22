/*
 * The runtime's floats: the float core (src/lib/float/core.asm, shared with EDIT's compiler), FIN (from the ROM's code),
 * then the core's constants. FOUT is the ROM's, through Service::FOUT. Same zero page as the ROM's, so what a routine
 * leaves there is what the ROM leaves (the tests compare the two). The core's errors are the runtime's.
 */
FLOAT_OVERFLOW	.equ	E_OVER			; ?OVERFLOW
FLOAT_DIVZERO	.equ	E_DIV			; ?DIVISION BY ZERO

				.option	charmap none

				.include	"../../../../../lib/float/core.asm"

; FIN: the text at TXTPTR into the FAC. The caller has read the first character with CHRGET: A, and C clear for a digit.
; Its zero page: DPNT the digits after the point, EXPON the exponent, DPFLG the point seen, EXPSGN the exponent's sign,
; SGNFLG the sign.
FIN:
				ldy		#0
				ldx		#sys::SGNFLG-sys::DPNT
:clr
				sty		sys::DPNT,x
				dex
				bpl		:clr
				bcc		:first
				cmp		#'-'
				bne		:plus
				stx		sys::SGNFLG
				beq		:next
:plus
				cmp		#'+'
				bne		:c66
:next
				jsr		sys::CHRGET
				bcc		:first
:c66
				cmp		#'.'
				beq		:point
				cmp		#'E'
				bne		:scale
				jsr		sys::CHRGET
				bcc		:exp
				cmp		#ROM_MINUS		; accept a tokenized or ASCII sign
				beq		:eneg
				cmp		#'-'
				beq		:eneg
				cmp		#ROM_PLUS
				beq		:esign
				cmp		#'+'
				beq		:esign
				bne		:nexp
:eneg
				ror		sys::EXPSGN
:esign
				jsr		sys::CHRGET
:exp
				bcc		:edigit
:nexp
				bit		sys::EXPSGN
				bpl		:scale
				lda		#0
				sec
				sbc		sys::EXPON
				bra		:sc2
:point
				ror		sys::DPFLG
				bit		sys::DPFLG
				bvc		:next
:scale
				lda		sys::EXPON
:sc2
				sec
				sbc		sys::DPNT
				sta		sys::EXPON
				beq		:sign
				bpl		:mul
:div
				jsr		DIV10
				inc		sys::EXPON
				bne		:div
				beq		:sign
:mul
				jsr		MUL10
				dec		sys::EXPON
				bne		:mul
:sign
				lda		sys::SGNFLG
				bmi		:neg
				rts
:neg
				jmp		NEGOP
:first									; a digit of the mantissa
				pha
				bit		sys::DPFLG
				bpl		:nd
				inc		sys::DPNT
:nd
				jsr		MUL10
				pla
				sec
				sbc		#'0'
				jsr		ADDACC
				bra		:next
:edigit									; a digit of the exponent
				lda		sys::EXPON
				cmp		#10
				bcc		:e10
				lda		#100
				bit		sys::EXPSGN
				bmi		:est
				jmp		E_OVER
:e10
				asl
				asl
				clc
				adc		sys::EXPON
				asl
				clc
				adc		(sys::TXTPTR)
				sec
				sbc		#'0'
:est
				sta		sys::EXPON
				bra		:esign

; (FOUT, the FAC as text at $0100, is the ROM's, through Service::FOUT)

				.include	"../../../../../lib/float/constants.asm"
