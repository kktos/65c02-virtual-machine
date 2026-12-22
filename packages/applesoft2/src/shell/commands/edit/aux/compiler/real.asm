/*
 * The compiler's reals (PLAN.md, Numbers): a number's text to the ROM's float, by the rules of the host's
 * tools/applesoft-float.ts (readNumber): MUL10 and ADDACC per digit, then MUL10 or DIV10 per power of ten. Not FIN.
 * The float core (src/lib/float/) is assembled here, in the namespace float, on main's zero page (the ROM's FAC, ARG,
 * INDEX...: nobody else's while EDIT runs, BASIC's runtime has its own with ALTZP).
 */
				.segment	EDITAUX
				.namespace	compiler

EXPONENT_MAX	.equ	10				; an exponent of two digits or more...
EXPONENT_CLAMP	.equ	100				; ...is 100 from its next digit on (DATA: ?OVERFLOW unless negative)

/**
 * Reads a real into the FAC, as the host's readNumber: an optional sign (DATA only), digits with one `.` at most, then
 * `E`, a sign and digits; spaces skipped; the signs as characters or tokens. Stops at the first character that does
 * not fit.
 * @in FIELD - The text's start in LINEBUF.
 * @in FIELDEND - Its end.
 * @in REALMODE - FLAG_ON for DATA: a sign first, an exponent of three digits overflows, the scale is 8-bit signed.
 * @out C - Set on ?OVERFLOW (the FAC is then undefined).
 * @out REALSTOP - The character it stopped at, 0 at FIELDEND.
 * @out A,X,Y - Clobbered.
 */
READREAL:
				tsx						; float::FLOAT_OVERFLOW returns from here
				stx		REALSP
				ldx		#sys::FACEXT-sys::FAC	; FAC, ARG and theirs zeroed, as the host starts (a zero's mantissa is kept)
:clear
				stz		sys::FAC,x
				dex
				bpl		:clear
				stz		DOTSEEN
				stz		DECIMALS
				stz		EXPONENT
				stz		EXPNEG
				stz		NEGATIVE
				lda		FIELD
				sta		REALPOS
				jsr		REALCHAR
				bit		REALMODE
				bpl		:mantissa
				cmp		#'+'
				beq		:signed
				cmp		#'-'
				bne		:mantissa
				ror		NEGATIVE		; C set by CMP
:signed
				jsr		REALCHAR
:mantissa
				cmp		#'.'
				bne		:digit
				bit		DOTSEEN
				bmi		:exponent		; a second `.`: the end
				lda		#FLAG_ON
				sta		DOTSEEN
				bra		:next
:digit
				jsr		ISDIGIT
				bcc		:exponent
				sbc		#'0'			; C set by ISDIGIT
				pha
				bit		DOTSEEN
				bpl		:int
				inc		DECIMALS
:int
				jsr		float::MUL10
				pla
				jsr		float::ADDACC
:next
				jsr		REALCHAR
				bra		:mantissa
:exponent
				cmp		#'E'
				bne		:scale
				jsr		REALCHAR
				cmp		#'+'
				beq		:esign
				cmp		#'-'
				bne		:edigit
				ror		EXPNEG			; C set by CMP
:esign
				jsr		REALCHAR
:edigit
				jsr		ISDIGIT
				bcc		:scale
				sbc		#'0'			; C set by ISDIGIT
				tax
				lda		EXPONENT
				cmp		#EXPONENT_MAX
				bcc		:times10
				bit		REALMODE
				bpl		:clamp
				bit		EXPNEG
				bmi		:clamp
				jmp		float::FLOAT_OVERFLOW
:clamp
				lda		#EXPONENT_CLAMP
				bra		:eset
:times10
				asl						; EXPONENT * 10 + the digit (C clear: below 10)
				asl
				adc		EXPONENT
				asl
				stx		DIGIT
				adc		DIGIT
:eset
				sta		EXPONENT
				jsr		REALCHAR
				bra		:edigit
:scale
				sta		REALSTOP
				lda		EXPONENT		; the scale: the exponent, signed, less the decimals
				stz		SCALE+1
				bit		EXPNEG
				bpl		:positive
				eor		#$FF
				inc
				beq		:positive
				dec		SCALE+1
:positive
				sec
				sbc		DECIMALS
				sta		SCALE
				bcs		:wrap
				dec		SCALE+1
:wrap
				bit		REALMODE		; DATA: FIN's 8-bit signed counter
				bpl		:times
				stz		SCALE+1
				asl						; A = SCALE: its sign bit to C
				bcc		:times
				dec		SCALE+1
:times
				lda		SCALE+1
				bmi		:divide
				ora		SCALE
				beq		:sign
				jsr		float::MUL10
				decw	SCALE
				bra		:times
:divide
				jsr		float::DIV10
				incw	SCALE
				bra		:times
:sign
				bit		NEGATIVE		; DATA's `-`: the sign flipped, unless zero
				bpl		:done
				lda		sys::FAC
				beq		:done
				lda		sys::FACS
				eor		#$FF
				sta		sys::FACS
:done
				clc
				rts

/**
 * The real's next character that is not a space, a sign token as its character.
 * @in REALPOS - Where to look.
 * @out A - The character, 0 at FIELDEND (Z set).
 * @out REALPOS - After it.
 * @out Y - Clobbered.
 */
REALCHAR:
				ldy		REALPOS
				jsr		NUMCHAR
				sty		REALPOS
				cmp		#TOK_PLUS
				bne		:minus
				lda		#'+'
:minus
				cmp		#TOK_MINUS
				bne		:done
				lda		#'-'
:done
				cmp		#0				; Z for the end, after the mapping
				rts

				.end	namespace

				.namespace	float
				.include	"../../../../../lib/float/defs.asm"
				.include	"../../../../../lib/float/core.asm"
				.include	"../../../../../lib/float/constants.asm"

/**
 * The core's ?OVERFLOW: back to READREAL's caller, with C set.
 */
FLOAT_OVERFLOW:
				ldx		compiler::REALSP
				txs
				sec
				rts
FLOAT_DIVZERO	.equ	FLOAT_OVERFLOW	; DIV10 divides by ten: never

				.end	namespace
