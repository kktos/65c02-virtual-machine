; The transcendental functions and ^. The ROM's own code runs them (COS, SIN, TAN, ATN, RND through their thunks; LOG, SQR,
; EXP after a guard): the ROM raises its own error by jumping to its handler, which never returns here, so what could
; raise one is checked first. The ROM's FMULT, FADD... work on the same zero page (FAC, ARG, the RND seed at $C9) and
; give the same digits as the port they replace. In: the argument in the FAC (^: ARG = the base, FAC = the exponent,
; A = the FAC's exponent); out: the result in the FAC.
; Known: EXP at the limit (127 ln 2) is decided by our comparison, the ROM's by its own rounding: an argument within an ulp of it may differ.

COS				.equ	T_COS
SIN				.equ	T_SIN
TAN				.equ	T_TAN
ATN				.equ	T_ATN
RND				.equ	T_RND

LOG:									; the ROM's, for an argument above 0
				jsr		SIGN
				bmi		:bad
				beq		:bad
				jmp		T_LOG
:bad
				jmp		E_QUANT

SQR:									; the ROM's, for an argument of 0 or more
				jsr		SIGN
				bpl		:ok
				jmp		E_QUANT
:ok
				jmp		T_SQR

EXP:									; the ROM's, below 127 ln 2 (a bigger argument: ?OVERFLOW)
				lda		FACS
				bmi		:ok				; negative: the ROM's own underflow (0)
				lda		FAC
				beq		:ok
				lda		#<LN127
				ldy		#>LN127
				jsr		FCOMP
				bpl		:over			; the FAC is not below it
:ok
				jmp		T_EXP
:over
				jmp		E_OVER

; ^: the ROM's FPWRT (EXP of LOG of the base times the exponent), with our guards in LOG and EXP
FPWRT:
				beq		EXP
				lda		$A5
				bne		REEA0
				jmp		ZEROFAC
REEA0:
				ldx		#$8A
				ldy		#$00
				jsr		MOVMF
				lda		$AA
				bpl		REEBA
				jsr		INT
				lda		#$8A
				ldy		#$00
				jsr		FCOMP
				bne		REEBA
				tya
				ldy		$0D
REEBA:
				jsr		MOVFA1
				tya
				pha
				jsr		LOG
				lda		#$8A
				ldy		#$00
				jsr		FMULT
				jsr		EXP
				pla
				lsr		a
				bcc		:r
				jmp		NEGOP
:r
				rts

LN127:			.db		$87, $30, $0F, $33, $C8	; 127 ln 2 = 88.0297: where e^x passes the floats' range (2^127)
SEED0:			.db		$80, $4F, $C7, $52, $58	; RND's first value (the ROM's)
