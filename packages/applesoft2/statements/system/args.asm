; The helpers the statements and functions share: bytes and addresses out of expressions, the next token.

ENDSTMT:								; the statement must end here: on to the next
				jsr		ENDCHK
				jmp		STMT

EXPECT:									; A = the token or character that must come next: past it, or ?SYNTAX ERROR
				cmp		(TP)
				bne		:bad
				jmp		INCTP
:bad
				jmp		E_SYNTAX

COMMA:
				lda		#','
				bra		EXPECT

EVBYTE:									; an expression, a byte: A and X (the ROM's GETBYT), ?ILLEGAL QUANTITY otherwise
				jsr		EVAL
				jsr		INTCHK
				lda		V1
				beq		:ok
				jmp		E_QUANT
:ok
				lda		V0
				tax
				rts

EVADDR:									; an expression, an address: V0/V1, 0-65535 (the ROM's GETADR: a negative number wraps)
				jsr		EVAL
TOADDR:									; the value just evaluated, as an address
				lda		TYPE
				beq		:done
				cmp		#ValueType::String
				bne		:real
				jmp		E_TYPE
:real
				lda		sys::FAC
				cmp		#EXP_16+1
				bcc		:ok
				jmp		E_QUANT
:ok
				jsr		QINT
				lda		sys::FAC+3
				sta		V1
				lda		sys::FAC+4
				sta		V0
				stz		TYPE
:done
				rts
