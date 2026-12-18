; The float library: the ROM's 5-byte floats and its algorithms (the rounding byte FACEXT, the truncations), ported from
; tools/applesoft.traps.ts (itself checked against the ROM), FIN and FOUT from the ROM's code. Same zero page as the
; ROM's, so what a routine leaves there is what the ROM leaves (the tests compare the two).
;
; FAC $9D (exponent, mantissa $9E-$A1, sign $A2), ARG $A5 (mantissa $A6-$A9, sign $AA), SGNCPR $AB, FACEXT $AC.
; A packed float in memory: exponent, mantissa (4 bytes, its top bit the sign), the exponent 0 for zero.
; The ones that take a pointer: A = low, Y = high (MOVFM, FADD, FSUB, FMULT, FDIV, FCOMP), X = low, Y = high (MOVMF).
; An error (?OVERFLOW, ?DIVISION BY ZERO) is the runtime's: E_OVER, E_DIV.

				.option	charmap none

; --- Moves ---

MOVFM:									; FAC = the packed float at (A,Y)
				sta		sys::INDEX
				sty		sys::INDEX+1
				ldy		#4
				lda		(sys::INDEX),y
				sta		sys::FAC+4
				dey
				lda		(sys::INDEX),y
				sta		sys::FAC+3
				dey
				lda		(sys::INDEX),y
				sta		sys::FAC+2
				dey
				lda		(sys::INDEX),y
				sta		sys::FACS
				ora		#HIDDEN
				sta		sys::FAC+1
				dey
				lda		(sys::INDEX),y
				sta		sys::FAC
				sty		sys::FACEXT
				rts

MOV2F:									; the FAC, rounded, to TEMP3 ($98)
				ldx		#sys::TEMP3
				bra		MOVMF0
MOV1F:									; to TEMP2 ($93)
				ldx		#sys::TEMP2
MOVMF0:
				ldy		#0
				bra		MOVMF
MOVVF:									; to the variable at FORPNT ($85)
				ldx		sys::FORPNT
				ldy		sys::FORPNT+1
MOVMF:									; the FAC, rounded, packed at (X,Y)
				jsr		ROUND
				stx		sys::INDEX
				sty		sys::INDEX+1
				ldy		#4
				lda		sys::FAC+4
				sta		(sys::INDEX),y
				dey
				lda		sys::FAC+3
				sta		(sys::INDEX),y
				dey
				lda		sys::FAC+2
				sta		(sys::INDEX),y
				dey
				lda		sys::FACS
				ora		#MAG_MASK
				and		sys::FAC+1
				sta		(sys::INDEX),y
				dey
				lda		sys::FAC
				sta		(sys::INDEX),y
				sty		sys::FACEXT
				rts

MOVFA:									; FAC = ARG
				lda		sys::ARGS
MOVFA1:									; (A = the sign byte: FPWRT's)
				sta		sys::FACS
				ldx		#5
:l
				lda		sys::ARG-1,x
				sta		sys::FAC-1,x
				dex
				bne		:l
				stx		sys::FACEXT
				rts

MOVAF:									; ARG = FAC, rounded
				jsr		ROUND
MOVAF2:									; unrounded
				ldx		#6
:l
				lda		sys::FAC-1,x
				sta		sys::ARG-1,x
				dex
				bne		:l
				stx		sys::FACEXT
				rts

CONUPK:									; ARG = the packed float at (A,Y); SGNCPR the signs compared
				sta		sys::INDEX
				sty		sys::INDEX+1
				ldy		#4
				lda		(sys::INDEX),y
				sta		sys::ARG+4
				dey
				lda		(sys::INDEX),y
				sta		sys::ARG+3
				dey
				lda		(sys::INDEX),y
				sta		sys::ARG+2
				dey
				lda		(sys::INDEX),y
				sta		sys::ARGS
				eor		sys::FACS
				sta		sys::SGNCPR
				lda		sys::ARGS
				ora		#HIDDEN
				sta		sys::ARG+1
				dey
				lda		(sys::INDEX),y
				sta		sys::ARG
				lda		sys::FAC
				rts

ROUND:									; FAC rounded by FACEXT
				lda		sys::FAC
				beq		RTS1
				asl		sys::FACEXT
				bcc		RTS1
ROUNDUP:								; the mantissa + 1 (EXP's)
				jsr		INCRM
				bne		RTS1
				sec						; the mantissa wrapped: one more bit
				bra		NORMC1

; --- Normalizing, complementing, shifting ---

NORMC:									; the mantissa's carry out (C) shifted back in, the exponent up
				bcc		RTS1
NORMC1:
				inc		sys::FAC
				bne		:ok
				jmp		E_OVER
:ok
				ror		sys::FAC+1
				ror		sys::FAC+2
				ror		sys::FAC+3
				ror		sys::FAC+4
				ror		sys::FACEXT
RTS1:
				rts

ZEROFAC:
				lda		#0
				sta		sys::FAC
				sta		sys::FACS
				rts

NORMFAC:								; the mantissa shifted left to its top bit, the exponent down by as much
				ldy		#0
				tya
				clc
:byte
				ldx		sys::FAC+1
				bne		:bits
				ldx		sys::FAC+2		; a whole byte
				stx		sys::FAC+1
				ldx		sys::FAC+3
				stx		sys::FAC+2
				ldx		sys::FAC+4
				stx		sys::FAC+3
				ldx		sys::FACEXT
				stx		sys::FAC+4
				sty		sys::FACEXT
				adc		#8
				cmp		#4*8			; four bytes shifted out: the mantissa was zero
				bne		:byte
				bra		ZEROFAC
:bits
				bmi		:done
:shift
				adc		#1
				asl		sys::FACEXT
				rol		sys::FAC+4
				rol		sys::FAC+3
				rol		sys::FAC+2
				rol		sys::FAC+1
				bpl		:shift
:done
				sec
				sbc		sys::FAC
				bcs		ZEROFAC
				eor		#$FF
				adc		#1
				sta		sys::FAC
				bcc		RTS1
				bra		NORMC1

NORM829:								; C clear: a negative mantissa, complemented first
				bcs		NORMFAC
				jsr		COMPL
				bra		NORMFAC

COMPL:									; the FAC's sign and mantissa complemented
				lda		sys::FACS
				eor		#$FF
				sta		sys::FACS
COMPM:									; the mantissa and FACEXT complemented (two's complement)
				lda		sys::FAC+1
				eor		#$FF
				sta		sys::FAC+1
				lda		sys::FAC+2
				eor		#$FF
				sta		sys::FAC+2
				lda		sys::FAC+3
				eor		#$FF
				sta		sys::FAC+3
				lda		sys::FAC+4
				eor		#$FF
				sta		sys::FAC+4
				lda		sys::FACEXT
				eor		#$FF
				sta		sys::FACEXT
				inc		sys::FACEXT
				bne		RTS1
INCRM:									; the mantissa + 1
				inc		sys::FAC+4
				bne		:r
				inc		sys::FAC+3
				bne		:r
				inc		sys::FAC+2
				bne		:r
				inc		sys::FAC+1
:r
				rts

SHIFTB:									; the float at X (its exponent's address) right by one byte
				ldy		4,x
				sty		sys::FACEXT
				ldy		3,x
				sty		4,x
				ldy		2,x
				sty		3,x
				ldy		1,x
				sty		2,x
				ldy		sys::SHIFTIN
				sty		1,x
SHIFTR:									; right by -A bits, the extension in FACEXT
				adc		#8
				bmi		SHIFTB
				beq		SHIFTB
				sbc		#8
				tay
				lda		sys::FACEXT
				bcs		SHRC
SHRBIT:
				asl		1,x				; a signed shift: the top bit kept
				bcc		SHRNC
				inc		1,x
SHRNC:
				ror		1,x
				ror		1,x
SHRB2:
				ror		2,x
				ror		3,x
				ror		4,x
				ror
				iny
				bne		SHRBIT
SHRC:
				clc
				rts

; --- Addition ---

FSUB:									; FAC = (A,Y) - FAC
				jsr		CONUPK
FSUBT:									; FAC = ARG - FAC
				lda		sys::FACS
				eor		#$FF
				sta		sys::FACS
				eor		sys::ARGS
				sta		sys::SGNCPR
				lda		sys::FAC
				bra		FADDT
FADD:									; FAC = (A,Y) + FAC
				jsr		CONUPK
FADDT:									; FAC = ARG + FAC, A and Z the FAC's exponent
				bne		:a
				jmp		MOVFA
:a
				ldx		sys::FACEXT
				stx		sys::SAVEXT
				ldx		#sys::ARG
				lda		sys::ARG
FADDX:									; as FADDT, A the ARG's exponent, X the float to shift if it is ARG
				tay
				bne		:go
				rts
:go
				sec
				sbc		sys::FAC
				beq		:fa
				bcc		:lt
				sty		sys::FAC		; ARG the bigger: the FAC is the one shifted
				ldy		sys::ARGS
				sty		sys::FACS
				eor		#$FF
				adc		#0
				ldy		#0
				sty		sys::SAVEXT
				ldx		#sys::FAC
				bne		:sh
:lt
				ldy		#0
				sty		sys::FACEXT
:sh
				cmp		#SHIFT_MAX
				bpl		:near
				jsr		SHIFTR
				bra		:fa
:near
				tay
				lda		sys::FACEXT
				lsr		1,x
				jsr		SHRB2
:fa
				bit		sys::SGNCPR
				bpl		:add
				cpx		#sys::ARG		; the signs differ: the mantissas subtracted, the other - the shifted one (X)
				beq		:xarg
				sec						; the FAC is shifted: ARG - FAC
				eor		#$FF
				adc		sys::SAVEXT
				sta		sys::FACEXT
				lda		sys::ARG+4
				sbc		sys::FAC+4
				sta		sys::FAC+4
				lda		sys::ARG+3
				sbc		sys::FAC+3
				sta		sys::FAC+3
				lda		sys::ARG+2
				sbc		sys::FAC+2
				sta		sys::FAC+2
				lda		sys::ARG+1
				sbc		sys::FAC+1
				sta		sys::FAC+1
				bra		:sd
:xarg									; ARG is shifted: FAC - ARG
				sec
				eor		#$FF
				adc		sys::SAVEXT
				sta		sys::FACEXT
				lda		sys::FAC+4
				sbc		sys::ARG+4
				sta		sys::FAC+4
				lda		sys::FAC+3
				sbc		sys::ARG+3
				sta		sys::FAC+3
				lda		sys::FAC+2
				sbc		sys::ARG+2
				sta		sys::FAC+2
				lda		sys::FAC+1
				sbc		sys::ARG+1
				sta		sys::FAC+1
:sd
				bcs		:nf
				jsr		COMPL
:nf
				jmp		NORMFAC
:add
				adc		sys::SAVEXT
				sta		sys::FACEXT
				lda		sys::FAC+4
				adc		sys::ARG+4
				sta		sys::FAC+4
				lda		sys::FAC+3
				adc		sys::ARG+3
				sta		sys::FAC+3
				lda		sys::FAC+2
				adc		sys::ARG+2
				sta		sys::FAC+2
				lda		sys::FAC+1
				adc		sys::ARG+1
				sta		sys::FAC+1
				jmp		NORMC

FADDH:									; FAC + 0.5
				lda		#<HALF
				ldy		#>HALF
				jmp		FADD

; --- Multiplication, division ---

ADDEXP:									; the exponents added (FMULT, FDIV); an underflow zeroes the FAC and returns to the caller's caller
				lda		sys::ARG
ADDEXP1:								; A = ARG's exponent, or the one to add (EXP's)
				beq		:under
				clc
				adc		sys::FAC
				bcc		:nc
				bmi		:over
				clc
				bra		:add
:nc
				bpl		:under
:add
				adc		#EXP_BIAS
				sta		sys::FAC
				beq		:z
				lda		sys::SGNCPR
				sta		sys::FACS
				rts
:z
				sta		sys::FACS
				rts
:under
				pla
				pla
				jmp		ZEROFAC
:over
				jmp		E_OVER

FMULT:									; FAC = (A,Y) * FAC
				jsr		CONUPK
FMULTT:									; FAC = ARG * FAC, A and Z the FAC's exponent
				bne		:a
				rts
:a
				jsr		ADDEXP
				lda		#0
				sta		sys::RES
				sta		sys::RES+1
				sta		sys::RES+2
				sta		sys::RES+3
				lda		sys::FACEXT
				jsr		MULTIPLY1
				lda		sys::FAC+4
				jsr		MULTIPLY1
				lda		sys::FAC+3
				jsr		MULTIPLY1
				lda		sys::FAC+2
				jsr		MULTIPLY1
				lda		sys::FAC+1
				jsr		MULTIPLY2
RESULT:									; the product to the FAC, normalized
				lda		sys::RES
				sta		sys::FAC+1
				lda		sys::RES+1
				sta		sys::FAC+2
				lda		sys::RES+2
				sta		sys::FAC+3
				lda		sys::RES+3
				sta		sys::FAC+4
				jmp		NORMFAC

MULTIPLY1:								; the product + ARG times the byte in A, shifted right 8 bits
				bne		MULTIPLY2
				ldx		#sys::RES-1
				jmp		SHIFTB
MULTIPLY2:
				lsr
				ora		#HIDDEN
:l
				tay
				bcc		:nc
				clc
				lda		sys::RES+3
				adc		sys::ARG+4
				sta		sys::RES+3
				lda		sys::RES+2
				adc		sys::ARG+3
				sta		sys::RES+2
				lda		sys::RES+1
				adc		sys::ARG+2
				sta		sys::RES+1
				lda		sys::RES
				adc		sys::ARG+1
				sta		sys::RES
:nc
				ror		sys::RES
				ror		sys::RES+1
				ror		sys::RES+2
				ror		sys::RES+3
				ror		sys::FACEXT
				tya
				lsr
				bne		:l
				rts

FDIV:									; FAC = (A,Y) / FAC
				jsr		CONUPK
FDIVT:									; FAC = ARG / FAC, A and Z the FAC's exponent
				bne		:a
				jmp		E_DIV
:a
				jsr		ROUND
				lda		#0
				sec
				sbc		sys::FAC
				sta		sys::FAC
				jsr		ADDEXP
				inc		sys::FAC
				bne		:b
				jmp		E_OVER
:b
				ldx		#-4				; the quotient's bytes, counted up to 0
				lda		#1
:cmp									; ARG's mantissa against the FAC's
				ldy		sys::ARG+1
				cpy		sys::FAC+1
				bne		:bit
				ldy		sys::ARG+2
				cpy		sys::FAC+2
				bne		:bit
				ldy		sys::ARG+3
				cpy		sys::FAC+3
				bne		:bit
				ldy		sys::ARG+4
				cpy		sys::FAC+4
:bit
				php
				rol
				bcc		:a3
				inx
				sta		sys::RES+3,x	; a byte of the quotient ($62-$65: X is $FD..$00)
				beq		:z
				bpl		:fin
				lda		#1
				bra		:a3
:z
				lda		#QLAST
:a3
				plp
				bcs		:sub
:shift
				asl		sys::ARG+4
				rol		sys::ARG+3
				rol		sys::ARG+2
				rol		sys::ARG+1
				bcs		:bit
				bmi		:cmp
				bra		:bit
:sub
				tay
				lda		sys::ARG+4
				sbc		sys::FAC+4
				sta		sys::ARG+4
				lda		sys::ARG+3
				sbc		sys::FAC+3
				sta		sys::ARG+3
				lda		sys::ARG+2
				sbc		sys::FAC+2
				sta		sys::ARG+2
				lda		sys::ARG+1
				sbc		sys::FAC+1
				sta		sys::ARG+1
				tya
				bra		:shift
:fin									; the last 2 bits go to FACEXT
				asl
				asl
				asl
				asl
				asl
				asl
				sta		sys::FACEXT
				plp
				jmp		RESULT

MUL10:									; FAC * 10: FAC * 4 + FAC, then * 2
				jsr		MOVAF
				tax
				beq		:r
				clc
				adc		#2
				bcs		:over
				ldx		#0
				stx		sys::SGNCPR
				jsr		FADDX
				inc		sys::FAC
				bne		:r
:over
				jmp		E_OVER
:r
				rts

DIV10:									; FAC / 10
				jsr		MOVAF
				lda		#<TEN
				ldy		#>TEN
				ldx		#0
				stx		sys::SGNCPR
				jsr		MOVFM
				jmp		FDIVT

; --- Sign, comparison, integers ---

SIGN:									; A = 0, 1 or $FF
				lda		sys::FAC
				bne		SIGN1
				rts
SIGN1:
				lda		sys::FACS
SIGN2:
				rol						; A's top bit (and C) to 1 or $FF
				lda		#$FF
				bcs		:r
				lda		#1
:r
				rts

SGN:
				jsr		SIGN
FLOAT:									; FAC = A, a signed byte
				sta		sys::FAC+1
				stz		sys::FAC+2
				ldx		#EXP_8
FLOAT1:
				lda		sys::FAC+1
				eor		#$FF
				rol
				lda		#0
				sta		sys::FAC+4
				sta		sys::FAC+3
				stx		sys::FAC
				sta		sys::FACEXT
				sta		sys::FACS
				jmp		NORM829

GIVAYF:									; FAC = the signed 16 bits A (high) Y (low)
				sta		sys::FAC+1
				sty		sys::FAC+2
				ldx		#EXP_16
				bra		FLOAT1

FCOMP:									; the packed float at (A,Y) against the FAC: A = 0 (equal), 1 (FAC above) or $FF
				sta		sys::INDEX2
				sty		sys::INDEX2+1
				lda		(sys::INDEX2)
				ldy		#1
				tax
				bne		:nz
				jmp		SIGN
:nz
				lda		(sys::INDEX2),y
				eor		sys::FACS
				bpl		:same
				jmp		SIGN1
:same
				cpx		sys::FAC
				bne		:diff
				lda		(sys::INDEX2),y
				ora		#HIDDEN
				cmp		sys::FAC+1
				bne		:diff
				iny
				lda		(sys::INDEX2),y
				cmp		sys::FAC+2
				bne		:diff
				iny
				lda		(sys::INDEX2),y
				cmp		sys::FAC+3
				bne		:diff
				iny
				lda		#MAG_MASK
				cmp		sys::FACEXT
				lda		(sys::INDEX2),y
				sbc		sys::FAC+4
				beq		:r
:diff
				lda		sys::FACS
				bcc		:s
				eor		#$FF
:s
				jmp		SIGN2
:r
				rts

QINT:									; the FAC to a 32-bit integer in its mantissa ($9E-$A1, two's complement)
				lda		sys::FAC
				beq		:zero
				sec
				sbc		#EXP_32
				bit		sys::FACS
				bpl		:p
				tax
				lda		#$FF
				sta		sys::SHIFTIN
				jsr		COMPM
				txa
:p
				ldx		#sys::FAC
				cmp		#SHIFT_MAX
				bpl		:near
				jsr		SHIFTR
				sty		sys::SHIFTIN
				rts
:near
				tay
				lda		sys::FACS
				and		#SIGN_BIT
				lsr		sys::FAC+1
				ora		sys::FAC+1
				sta		sys::FAC+1
				jsr		SHRB2
				sty		sys::SHIFTIN
				rts
:zero
				sta		sys::FAC+1
				sta		sys::FAC+2
				sta		sys::FAC+3
				sta		sys::FAC+4
				tay
				rts

INT:									; FAC = INT(FAC)
				lda		sys::FAC
				cmp		#EXP_32
				bcs		:r
				jsr		QINT
				sty		sys::FACEXT
				lda		sys::FACS
				sty		sys::FACS
				eor		#SIGN_BIT
				rol
				lda		#EXP_32
				sta		sys::FAC
				lda		sys::FAC+4
				sta		sys::INTLO
				jmp		NORM829
:r
				rts

NEGOP:									; FAC = -FAC
				lda		sys::FAC
				beq		:r
				lda		sys::FACS
				eor		#$FF
				sta		sys::FACS
:r
				rts

; --- Text to float (FIN) and float to text (FOUT) ---

ADDACC:									; FAC = FAC + A, FIN's digit
				pha
				jsr		MOVAF
				pla
				jsr		FLOAT
				lda		sys::ARGS
				eor		sys::FACS
				sta		sys::SGNCPR
				ldx		sys::FAC
				jmp		FADDT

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
				cmp		#ROM_MINUS		; a ROM token from CRUNCH, or an ASCII sign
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

; The constants
HALF:			.db		$80, 0, 0, 0, 0	; 0.5
ONE:			.db		$81, 0, 0, 0, 0	; 1
TEN:			.db		$84, $20, 0, 0, 0	; 10
