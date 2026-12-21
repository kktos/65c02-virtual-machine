; Expressions. A value is TYPE and V0-V2 (or the FAC): 0 an integer, 1 a string, 3 a real (the FAC, the ROM's float).
; EVAL is the whole expression (operators by priority, on the expression stack ESTK); ATOM is one operand.
; An EVAL starts where the stack is (BASE): a function's argument is one inside another.

EVAL:									; TP at the expression: its value in TYPE and V0-V2 or the FAC, TP at the first token that is not part of it
				lda		BASE
				pha
				tsx
				cpx		#EVAL_STACK_RESERVE-1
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
				lda		#ExprOp::Negate
				ldx		#Precedence::Power	; as ^'s: -2^2 is 4, the ROM's
				bra		:prefix
:not
				lda		#ExprOp::Not
				ldx		#Precedence::Not
				bra		:prefix
:open
				lda		#ExprOp::Paren
				ldx		#Precedence::None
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
				ora		#ExprOp::Compare
				sta		OP
				bra		:left
:simple
				jsr		INCTP
:left
:reduce									; what is stacked at the same priority or above goes first
				ldx		ES
				cpx		BASE
				beq		:push
				lda		ESTK-ENTRY+ExprEntry.Priority,x
				cmp		PRI
				bcc		:push
				jsr		APPLY
				bra		:reduce
:push
				lda		TYPE			; a string is the left operand of + or a comparison only
				cmp		#ValueType::String
				bne		:ntype
				lda		OP
				cmp		#TOK_PLUS
				beq		:ntype
				cmp		#ExprOp::Compare
				bcc		:tmis
				cmp		#ExprOp::CompareEnd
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
				sta		ESTK+ExprEntry.Operator,x
				lda		PRI
				sta		ESTK+ExprEntry.Priority,x
				lda		TYPE
				sta		ESTK+ExprEntry.Type,x
				cmp		#ValueType::Real
				beq		:real
				lda		V0
				sta		ESTK+ExprEntry.Value,x
				lda		V1
				sta		ESTK+ExprEntry.Value+1,x
				lda		V2				; (a string's third byte)
				sta		ESTK+ExprEntry.Value+2,x
				bra		:pushed
:real									; the real, rounded, in the entry
				txa
				clc
				adc		#ExprEntry.Value
				tax
				ldy		#>ESTK
				jsr		MOVMF
:pushed
				lda		ES
				clc
				adc		#ENTRY
				sta		ES
				jmp		:operand
:close									; a ')': what is stacked goes down to its '(' - or to the caller's, a function's argument ends
				ldx		ES
				cpx		BASE
				beq		:end
				lda		ESTK-ENTRY+ExprEntry.Operator,x
				cmp		#ExprOp::Paren
				beq		:closed
				jsr		APPLY
				bra		:close
:closed
				sec
				lda		ES
				sbc		#ENTRY
				sta		ES
				jsr		INCTP
				jmp		:operator
:end									; the expression is over: everything stacked is applied
				ldx		ES
				cpx		BASE
				beq		:done
				lda		ESTK-ENTRY+ExprEntry.Operator,x
				cmp		#ExprOp::Paren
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
				cmp		#TOK_PLUS
				bcc		:no
				cmp		#TOK_FIRSTFN
				bcs		:no
				tax
				lda		PRIOS-TOK_PLUS,x
				bne		PRIO_DONE
:no
				lda		#Precedence::None
PRIO_DONE:
				rts
PRIOS:			.db		Precedence::Add, Precedence::Add, Precedence::Multiply, Precedence::Multiply, Precedence::Power	; + - * / ^
				.db		Precedence::And, Precedence::Or, Precedence::Compare, Precedence::Compare, Precedence::Compare	; AND OR > = <
MASKS:			.db		CompareMask::Greater, CompareMask::Equal, CompareMask::Less	; > = <

NUMCHK:									; the value must be a number
				lda		TYPE
				cmp		#ValueType::String
				bne		PRIO_DONE
				jmp		E_TYPE

UFAC:									; V0/V1, unsigned, to the FAC
				lda		V1
				sta		sys::FAC+1
				lda		V0
				sta		sys::FAC+2
				stz		sys::FAC+3
				stz		sys::FAC+4
				stz		sys::FACEXT
				stz		sys::FACS
				lda		#EXP_16
				sta		sys::FAC
				sec						; a positive mantissa
				jmp		NORM829

TOFAC:									; the value, an integer or a real, in the FAC (TYPE 3)
				lda		TYPE
				cmp		#ValueType::Real
				beq		:done
				cmp		#ValueType::String
				beq		:string
:int
				lda		V1
				ldy		V0
				jsr		GIVAYF
				lda		#ValueType::Real
				sta		TYPE
:done
				rts
:string
				jmp		E_TYPE

FACINT:									; the FAC to an integer in V0/V1 (the ROM's INT: the floor); ?ILLEGAL QUANTITY beyond 16 bits
				lda		sys::FAC
				cmp		#EXP_16
				bcc		:ok
				jmp		E_QUANT
:ok
				jsr		QINT
				lda		sys::FAC+3
				sta		V1
				lda		sys::FAC+4
				sta		V0
				stz		TYPE
				rts

ATOMX:									; the rest of ATOM: FN, an array element, a function
				cmp		#TOK_FN
				bne		:nfn
				jmp		FNCALL
:nfn
				cmp		#FastMarker::RealArray
				bcc		:func
				cmp		#FastMarker::StringArray+1
				bcs		:syn
				jmp		ARRVAL
:func
				cmp		#TOK_FIRSTFN
				bcc		:syn
				cmp		#FN_TOKEN_END
				bcs		:syn
				jmp		FUNC
:syn
				jmp		E_SYNTAX

ATOM:									; TP at the operand: TYPE and V0-V2 (or the FAC) are its value, TP is past it
				lda		(TP)
				cmp		#FastMarker::Int8
				beq		:int8
				bcc		ATOMX
				cmp		#FastMarker::StringVar+1
				bcs		ATOMX
				asl						; double the marker and drop the keyword high bit
				tax
				jmp		(:table-((.min(FastMarker)-TOKEN_BASE)<<1),x)
:table
				.dw		:int8			; Int8
				.dw		:int8			; Hex8
				.dw		:int16			; Int16
				.dw		:int16			; Hex16
				.dw		:real			; RealLiteral
				.dw		:lit			; StringLiteral
				.dw		:rvar			; RealVar
				.dw		:ivar			; IntVar
				.dw		:svar			; StringVar
:int8
				jsr		NEXTTP
				sta		V0
				stz		V1
				stz		TYPE
				jmp		INCTP			; past the constant's last byte
:int16
				jsr		NEXTTP
				sta		V0
				jsr		NEXTTP
				sta		V1
				jsr		INCTP
				stz		TYPE
				lda		V1
				bpl		:numberDone
				jsr		UFAC			; above 32767: a real
				bra		:setReal
:real
				jsr		INCTP
				lda		TP
				ldy		TP+1
				jsr		MOVFM
				clc
				lda		TP
				adc		#REAL_SIZE
				sta		TP
				bcc		:setReal
				inc		TP+1
				bra		:setReal
:rvar
				jsr		:slot
				lda		PTR
				ldy		PTR+1
				jsr		MOVFM
:setReal
				lda		#ValueType::Real
				sta		TYPE
:numberDone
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
				jsr		NEXTTP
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
				lda		#ValueType::String
				sta		TYPE
				rts
:slot									; at the marker (in A): PTR = the slot's variable, TP past the slot, Y = 0
				lda		(TP)			; recover the marker after ASL in the dispatch
				tax
				jsr		NEXTTP
				jsr		VARADR
				ldy		#0
				jmp		INCTP

; The functions: the token, '(' the argument ')'; the handler works on the argument's value (TYPE, V0/V1 or the FAC).
FUNC:									; A = function token
				tax
				cmp		#TOK_SCRN
				bcs		:dispatch		; SCRN( and string slices parse their own arguments
				jsr		NEXTTP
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
:dispatch
				lda		FNLO-TOK_FIRSTFN,x
				sta		VEC
				lda		FNHI-TOK_FIRSTFN,x
				sta		VEC+1
				txa
				jmp		(VEC)			; the handler's RTS goes back to ATOM's caller

F_ABS:
				jsr		NUMCHK
				lda		TYPE
				bne		:real
				lda		V1
				bpl		:done
				jmp		NEGV
:real
				lsr		sys::FACS		; the ROM's: the sign byte's top bit off
:done
				rts

F_SGN:
				jsr		NUMCHK
				lda		TYPE
				bne		F_SGN_REAL
				lda		V1
				bmi		F_SGN_NEG
				ora		V0
				beq		F_SGN_DONE		; 0
				lda		#1
				stz		V1
F_SGN_STORE:
				sta		V0
F_SGN_DONE:
				rts
F_SGN_NEG:
				lda		#<(-1)			; both bytes of the signed result
				sta		V1
				bra		F_SGN_STORE
F_SGN_REAL:
				jmp		SGN

F_INT:
				jsr		NUMCHK
				lda		TYPE
				beq		F_SGN_DONE		; an integer is its own INT
				jmp		INT

; The numeric functions: the argument as a real in the FAC, then the ROM's routine (float/mathfn.asm).
F_SQR:
				jsr		TOFAC
				jmp		SQR
F_RND:
				jsr		TOFAC
				callTo	sys::RND, MAP_ROM
				rts
F_LOG:
				jsr		TOFAC
				jmp		LOG
F_EXP:
				jsr		TOFAC
				jmp		EXP
F_COS:
				jsr		TOFAC
				callTo	sys::COS, MAP_ROM
				rts
F_SIN:
				jsr		TOFAC
				callTo	sys::SIN, MAP_ROM
				rts
F_TAN:
				jsr		TOFAC
				callTo	sys::TAN, MAP_ROM
				rts
F_ATN:
				jsr		TOFAC
				callTo	sys::ATN, MAP_ROM
				rts
