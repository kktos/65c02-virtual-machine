; DEFINT letters (skipped: the compiler made the variables' classes of it), DEF FN name(param) = expression, and the call
; FN name(argument). An FN slot (3 bytes in the bank at FNB) holds the
; body's address in the fast form and the parameter's slot (a REAL variable); the body's address is 0 until the DEF has run.
; A call evaluates the argument, puts it in the parameter variable (the variable's value waits on the stack), evaluates the
; body where it is in the program, and puts the variable back.

/* An FN slot: the body's address (2; the high byte is 0 until the DEF has run), and the parameter's slot. */
FN_BODY			.equ	0
FN_BODYH		.equ	1
FN_PARAM		.equ	2

S_DEFINT:
:next
				lda		(TP)			; the compiler already applied the ranges
				beq		:done
				cmp		#':'
				beq		:done
				jsr		INCTP
				bra		:next
:done
				jmp		STMT

				.proc	S_DEF
LEN_TOKEN			.equ	1			; sizes in the fast form, marker included: a token,
LEN_K8				.equ	2
LEN_K16				.equ	3
LEN_KREAL			.equ	LEN_TOKEN+REAL_SIZE
LEN_ESC				.equ	4
LEN_LIT				.equ	2			; a string literal's marker and length byte: the bytes follow
LIT_LEN_OFFSET		.equ	1			; where its length byte is

					lda		(TP)
					cmp		#TOK_FN
					bne		syntax

					jsr		NEXTTP
					cmp		#FastMarker::FnName
					bne		syntax

					jsr		NEXTTP
					jsr		FNADR		; PTR = the slot
					jsr		NEXTTP
					cmp		#'('
					bne		syntax

					jsr		NEXTTP
					cmp		#FastMarker::RealVar	; the parameter: a real variable
					bne		syntax

					jsr		NEXTTP
					ldy		#FN_PARAM
					sta		(PTR),y
					jsr		NEXTTP
					cmp		#')'
					bne		syntax

					jsr		NEXTTP
					cmp		#TOK_EQ
					bne		syntax

					jsr		INCTP
					ldy		#FN_BODY	; the body starts here
					lda		TP
					sta		(PTR),y
					iny
					lda		TP+1
					sta		(PTR),y
skip:									; and runs to the end of the statement: not the bytes of a constant, which can hold a ':' or a 0
					lda		(TP)
					beq		done

					cmp		#':'
					beq		done

					ldx		#LEN_TOKEN
					cmp		#TOKEN_END
					bcc		step

					ldx		#LEN_K16	; FastMarker::Int16: 2 bytes
					cmp		#FastMarker::Int16
					beq		step
					cmp		#FastMarker::Hex16
					beq		step

					ldx		#LEN_KREAL	; FastMarker::RealLiteral: 5
					cmp		#FastMarker::RealLiteral
					beq		step

					ldx		#LEN_K8		; one-byte operand: variable, FN name or byte literal
					cmp		#FastMarker::ExtendedVar
					bcc		step
					beq		escape

					cmp		#FastMarker::StringLiteral
					beq		literal

					cmp		#FastMarker::Hex8+1
					bcc		step

					ldx		#LEN_TOKEN
					bra		step

escape:
					ldx		#LEN_ESC	; FastMarker::ExtendedVar: class, slot (2)
					bra		step

syntax:
					jmp		E_SYNTAX

literal:								; FastMarker::StringLiteral: length, the bytes
					ldy		#LIT_LEN_OFFSET
					lda		(TP),y
					clc
					adc		#LEN_LIT
					tax
step:
					txa
					clc
					adc		TP
					sta		TP
					bcc		skip
					inc		TP+1
					bra		skip
done:
					jmp		STMT
				.end

				.proc	FNCALL
					jsr		NEXTTP
					cmp		#FastMarker::FnName
					beq		named
					jmp		E_SYNTAX
named:
					jsr		NEXTTP
					jsr		FNADR		; PTR = the slot
					jsr		INCTP
					ldy		#FN_BODYH
					lda		(PTR),y
					bne		defined
					jmp		E_UNDEFFN
defined:
					lda		(TP)
					cmp		#'('
					beq		open
					jmp		E_SYNTAX
open:
					jsr		INCTP
					lda		PTR+1
					pha
					lda		PTR
					pha
					jsr		EVAL
					lda		(TP)
					cmp		#')'
					beq		close
					jmp		E_SYNTAX
close:
					jsr		INCTP
					jsr		TOFAC		; the argument is a number
					pla
					sta		PTR
					pla
					sta		PTR+1
					ldy		#FN_BODY	; the body's address waits in SA, the parameter's slot gives its variable
					lda		(PTR),y
					sta		SA
					iny
					lda		(PTR),y
					sta		SA+1
					iny					; FN_PARAM
					lda		(PTR),y
					ldx		#FastMarker::RealVar
					jsr		VARADR		; PTR = the parameter
					ldy		#REAL_SIZE-1	; its value, to put back
save:
					lda		(PTR),y
					pha
					dey
					bpl		save
					lda		TP+1		; and where to go on
					pha
					lda		TP
					pha
					lda		PTR+1
					pha
					lda		PTR
					pha
					ldx		PTR
					ldy		PTR+1
					jsr		MOVMF		; the parameter = the argument
					lda		SA
					sta		TP
					lda		SA+1
					sta		TP+1
					jsr		EVAL
					pla
					sta		PTR
					pla
					sta		PTR+1
					pla
					sta		TP
					pla
					sta		TP+1
					ldy		#0
back:
					pla
					sta		(PTR),y
					iny
					cpy		#REAL_SIZE
					bne		back
					rts
				.end
