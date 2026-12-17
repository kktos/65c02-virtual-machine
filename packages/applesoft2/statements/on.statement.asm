				.option	charmap none

S_ON:									; ON x GOTO / GOSUB a,b,c
				jsr		EVAL
				jsr		INTCHK
				lda		V1
				beq		:ok
				jmp		E_QUANT			; negative or above 255
:ok
				lda		V0
				sta		MSK				; the index wanted
				lda		(TP)
				sta		OP
				cmp		#TOK_GOTO
				beq		:kind
				cmp		#TOK_GOSUB
				beq		:kind
				jmp		E_SYNTAX
:kind
				jsr		INCTP
				stz		L				; L: the address of the target wanted, none yet
				stz		L+1
				lda		#1
				sta		PRI
:scan
				lda		PRI
				cmp		MSK
				bne		:skip
				lda		TP
				sta		L
				lda		TP+1
				sta		L+1
:skip
				clc
				lda		TP
				adc		#4
				sta		TP
				bcc		:c
				inc		TP+1
:c
				lda		(TP)
				cmp		#','
				bne		:end
				jsr		INCTP
				inc		PRI
				bra		:scan
:end									; TP is past the list
				lda		L+1
				bne		:take
				jmp		STMT			; x is 0 or beyond the list: the next statement
:take
				lda		OP
				cmp		#TOK_GOSUB
				bne		:goto
				lda		TP
				sta		TMP
				lda		TP+1
				sta		TMP+1
				jsr		PUSHGO
:goto
				lda		L
				sta		TP
				lda		L+1
				sta		TP+1
				jmp		S_GOTO
