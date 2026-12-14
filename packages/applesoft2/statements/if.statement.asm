S_IF:
				jsr		EVAL
				lda		TYPE
				cmp		#1
				bne		:num
				jmp		E_TYPE
:num
				jsr		RTRUE
				beq		:false
				lda		(TP)
				cmp		#TOK_GOTO		; IF x GOTO n
				beq		:go
				cmp		#TOK_THEN
				beq		:then
				jmp		E_SYNTAX
:then
				jsr		INCTP
:go
				jmp		STMT
:false
				jmp		EOL				; the rest of the line is skipped

