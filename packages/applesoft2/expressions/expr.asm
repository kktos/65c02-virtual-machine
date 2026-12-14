; Expressions. A value is TYPE and V0-V2 (or the FAC): 0 an integer, 1 a string, 3 a real (the FAC, the ROM's float).
; EVAL is the whole expression (operators by priority, on the expression stack ESTK); ATOM is one operand.
; An EVAL starts where the stack is (BASE): a function's argument is one inside another.

EVAL:									; TP at the expression: its value in TYPE and V0-V2 or the FAC, TP at the first token that is not part of it
				lda		BASE
				pha
				tsx
				cpx		#$B0			; the hardware stack runs out with the nesting of the functions
				bcs		:go
				jmp		E_FORMULA
:go
				lda		ES
				sta		BASE
:operand
				lda		(TP)
				cmp		#TOK_MINUS
				beq		:neg
				cmp		#TOK_PLUS
				beq		:plus
				cmp		#TOK_NOT
				beq		:not
				cmp		#'('
				beq		:open
				jsr		ATOM
				bra		:operator
:plus
				jsr		INCTP
				bra		:operand
:neg
				lda		#OP_NEG
				ldx		#8				; as ^'s: -2^2 is 4, the ROM's
				bra		:prefix
:not
				lda		#OP_NOT
				ldx		#3
				bra		:prefix
:open
				lda		#OP_PAREN
				ldx		#0
:prefix
				sta		OP
				stx		PRI
				stz		TYPE
				jsr		INCTP
				jmp		:push
:operator
				lda		(TP)
				cmp		#')'
				bne		:notclose
				jmp		:close
:notclose
				sta		OP
				jsr		PRIO
				bne		:isop
				jmp		:end
:isop
				sta		PRI
				lda		OP
				cmp		#TOK_GT
				bcc		:simple
				stz		MSK				; > = < (and their pairs, <= >= <>): one comparison, its bits gathered
:cmps
				lda		(TP)
				cmp		#TOK_GT
				bcc		:cdone
				cmp		#TOK_FIRSTFN
				bcs		:cdone
				sec
				sbc		#TOK_GT
				tax
				lda		MASKS,x
				ora		MSK
				sta		MSK
				jsr		INCTP
				bra		:cmps
:cdone
				lda		MSK
				ora		#OP_CMP
				sta		OP
				bra		:left
:simple
				jsr		INCTP
:left
:reduce									; what is stacked at the same priority or above goes first
				ldx		ES
				cpx		BASE
				beq		:push
				lda		ESTK-7,x
				cmp		PRI
				bcc		:push
				jsr		APPLY
				bra		:reduce
:push
				lda		TYPE			; a string is the left operand of + or a comparison only
				cmp		#1
				bne		:ntype
				lda		OP
				cmp		#TOK_PLUS
				beq		:ntype
				cmp		#OP_CMP
				bcc		:tmis
				cmp		#OP_CMP_END
				bcc		:ntype
:tmis
				jmp		E_TYPE
:ntype
				ldx		ES
				cpx		#ESTK_FULL
				bcc		:room
				jmp		E_FORMULA
:room
				lda		OP
				sta		ESTK,x
				lda		PRI
				sta		ESTK+1,x
				lda		TYPE
				sta		ESTK+ENT_TYPE,x
				cmp		#T_REAL
				beq		:real
				lda		V0
				sta		ESTK+ENT_VAL,x
				lda		V1
				sta		ESTK+ENT_VAL+1,x
				lda		V2				; (a string's third byte)
				sta		ESTK+ENT_VAL+2,x
				bra		:pushed
:real									; the real, rounded, in the entry
				txa
				clc
				adc		#3
				tax
				ldy		#>ESTK
				jsr		MOVMF
:pushed
				lda		ES
				clc
				adc		#8
				sta		ES
				jmp		:operand
:close									; a ')': what is stacked goes down to its '(' - or to the caller's, a function's argument ends
				ldx		ES
				cpx		BASE
				beq		:end
				lda		ESTK-8,x
				cmp		#OP_PAREN
				beq		:closed
				jsr		APPLY
				bra		:close
:closed
				sec
				lda		ES
				sbc		#8
				sta		ES
				jsr		INCTP
				jmp		:operator
:end									; the expression is over: everything stacked is applied
				ldx		ES
				cpx		BASE
				beq		:done
				lda		ESTK-8,x
				cmp		#OP_PAREN
				bne		:apply
				jmp		E_SYNTAX		; a '(' with no ')'
:apply
				jsr		APPLY
				bra		:end
:done
				pla
				sta		BASE
				rts

PRIO:									; A = a token: its priority as a binary operator, 0 if it is not one
				cmp		#$C8
				bcc		:no
				cmp		#$D2
				bcs		:no
				sec
				sbc		#$C8
				tax
				lda		PRIOS,x
				rts
:no
				lda		#0
				rts
PRIOS:			.db		5, 5, 6, 6, 8, 2, 1, 4, 4, 4	; + - * / ^ AND OR > = <  (NOT is 3, a unary minus 8: -2^2 is 4)
MASKS:			.db		4, 2, 1			; > = <

NUMCHK:									; the value must be a number
				lda		TYPE
				cmp		#1
				bne		:ok
				jmp		E_TYPE
:ok
				rts

UFAC:									; V0/V1, unsigned, to the FAC
				lda		V1
				sta		FAC+1
				lda		V0
				sta		FAC+2
				stz		FAC+3
				stz		FAC+4
				stz		FACEXT
				stz		FACS
				lda		#EXP_16
				sta		FAC
				sec						; a positive mantissa
				jmp		NORM829

TOFAC:									; the value, an integer or a real, in the FAC (TYPE 3)
				lda		TYPE
				cmp		#3
				beq		:done
				cmp		#1
				bne		:int
				jmp		E_TYPE
:int
				lda		V1
				ldy		V0
				jsr		GIVAYF
				lda		#3
				sta		TYPE
:done
				rts

FACINT:									; the FAC to an integer in V0/V1 (the ROM's INT: the floor); ?ILLEGAL QUANTITY beyond 16 bits
				lda		FAC
				cmp		#EXP_16
				bcc		:ok
				jmp		E_QUANT
:ok
				jsr		QINT
				lda		FAC+3
				sta		V1
				lda		FAC+4
				sta		V0
				stz		TYPE
				rts

ATOMX:									; the rest of ATOM: FN, an array element, a function
				cmp		#TOK_FN
				bne		:nfn
				jmp		FNCALL
:nfn
				cmp		#M_AREAL
				bcc		:func
				cmp		#M_ASTR+1
				bcs		:syn
				jmp		ARRVAL
:func
				cmp		#$D2
				bcc		:syn
				cmp		#$EB
				bcs		:syn
				jmp		FUNC
:syn
				jmp		E_SYNTAX

ATOM:									; TP at the operand: TYPE and V0-V2 (or the FAC) are its value, TP is past it
				lda		(TP)
				cmp		#$EB
				beq		:int8
				cmp		#$EC
				beq		:int16
				cmp		#$ED
				beq		:real
				cmp		#$EE
				beq		:rvar
				cmp		#$EF
				beq		:ivar
				cmp		#$F0
				beq		:svar
				cmp		#$F5
				bne		:nl
				jmp		:lit
:nl
				jmp		ATOMX
:syn
				jmp		E_SYNTAX
:int8
				jsr		INCTP
				lda		(TP)
				sta		V0
				stz		V1
				jsr		INCTP			; past the constant's last byte
				stz		TYPE
				rts
:int16
				jsr		INCTP
				lda		(TP)
				sta		V0
				jsr		INCTP
				lda		(TP)
				sta		V1
				jsr		INCTP
				stz		TYPE
				lda		V1
				bpl		:small
				jsr		UFAC			; above 32767: a real
				lda		#3
				sta		TYPE
:small
				rts
:real
				jsr		INCTP
				lda		TP
				ldy		TP+1
				jsr		MOVFM
				clc
				lda		TP
				adc		#5
				sta		TP
				bcc		:r5
				inc		TP+1
:r5
				lda		#3
				sta		TYPE
				rts
:rvar
				jsr		:slot
				lda		PTR
				ldy		PTR+1
				jsr		MOVFM
				lda		#3
				sta		TYPE
				rts
:ivar
				jsr		:slot			; (TP is already past the variable)
				lda		(PTR),y
				sta		V0
				iny
				lda		(PTR),y
				sta		V1
				stz		TYPE
				rts
:svar
				jsr		:slot
				lda		(PTR),y
				sta		V0
				iny
				lda		(PTR),y
				sta		V1
				iny
				lda		(PTR),y
				sta		V2
				bra		:string
:lit
				jsr		INCTP
				lda		(TP)
				sta		V0
				jsr		INCTP
				lda		TP
				sta		V1
				lda		TP+1
				sta		V2
				clc						; past the bytes
				lda		TP
				adc		V0
				sta		TP
				bcc		:string
				inc		TP+1
:string
				lda		#1
				sta		TYPE
				rts
:slot									; at the marker (in A): PTR = the slot's variable, TP past the slot, Y = 0
				tax
				jsr		INCTP
				lda		(TP)
				jsr		VARADR
				jsr		INCTP
				ldy		#0
				rts

; The functions: the token, '(' the argument ')'; the handler works on the argument's value (TYPE, V0/V1 or the FAC).
FUNC:									; A = a function's token ($D2-$EA)
				cmp		#TOK_SCRN
				bne		:notscrn
				jmp		F_SCRN			; its token has the parenthesis, and it takes two arguments
:notscrn
				cmp		#TOK_LEFT
				bcc		:one
				jmp		FUNCS			; LEFT$ RIGHT$ MID$: more than one argument
:one
				tax
				jsr		INCTP
				lda		(TP)
				cmp		#'('
				beq		:open
				jmp		E_SYNTAX
:open
				jsr		INCTP
				phx						; (on the hardware stack: EVAL guards its depth)
				jsr		EVAL
				lda		(TP)
				cmp		#')'
				beq		:close
				jmp		E_SYNTAX
:close
				jsr		INCTP
				plx
				lda		FNLO-$D2,x
				sta		VEC
				lda		FNHI-$D2,x
				sta		VEC+1
				jmp		(VEC)			; the handler's RTS goes back to ATOM's caller

F_SYNTAX:
				jmp		E_SYNTAX

F_ABS:
				jsr		NUMCHK
				lda		TYPE
				bne		:real
				lda		V1
				bpl		:done
				jmp		NEGV
:real
				lsr		FACS			; the ROM's: the sign byte's top bit off
:done
				rts

F_SGN:
				jsr		NUMCHK
				lda		TYPE
				bne		:real
				lda		V1
				bmi		:neg
				ora		V0
				beq		:done			; 0
				lda		#1
				sta		V0
				stz		V1
:done
				rts
:neg
				lda		#$FF
				sta		V0
				sta		V1
				rts
:real
				jmp		SGN

F_INT:
				jsr		NUMCHK
				lda		TYPE
				beq		:done			; an integer is its own INT
				jmp		INT
:done
				rts

; The numeric functions: the argument as a real in the FAC, then the ROM's routine (float/mathfn.asm).
F_SQR:
				jsr		TOFAC
				jmp		SQR
F_RND:
				jsr		TOFAC
				jmp		RND
F_LOG:
				jsr		TOFAC
				jmp		LOG
F_EXP:
				jsr		TOFAC
				jmp		EXP
F_COS:
				jsr		TOFAC
				jmp		COS
F_SIN:
				jsr		TOFAC
				jmp		SIN
F_TAN:
				jsr		TOFAC
				jmp		TAN
F_ATN:
				jsr		TOFAC
				jmp		ATN
