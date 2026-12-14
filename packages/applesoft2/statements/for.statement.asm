S_FOR:
				lda		(TP)
				cmp		#$EE
				bne		:notreal
				jmp		FORREAL
:notreal
				cmp		#$EF
				beq		:var
				jmp		E_SYNTAX
:var
				jsr		INCTP
				lda		(TP)
				ldx		#$EF
				jsr		VARADR
				lda		PTR
				sta		DST
				lda		PTR+1
				sta		DST+1
				jsr		INCTP
				lda		(TP)
				cmp		#TOK_EQ
				beq		:eq
				jmp		E_SYNTAX
:eq
				jsr		INCTP
				jsr		EVAL
				jsr		INTCHK
				lda		V0
				sta		(DST)
				ldy		#1
				lda		V1
				sta		(DST),y
				jsr		DROPFOR			; a FOR on the same variable replaces its frame (and what is above it)
				lda		(TP)
				cmp		#TOK_TO
				beq		:to
				jmp		E_SYNTAX
:to
				jsr		INCTP
				jsr		EVAL
				jsr		INTCHK
				lda		CS
				cmp		#240
				bcc		:room
				jmp		E_MEM
:room
				lda		DST
				jsr		PUSHC
				lda		DST+1
				jsr		PUSHC
				lda		V0
				jsr		PUSHC
				lda		V1
				jsr		PUSHC
				lda		(TP)
				cmp		#TOK_STEP
				bne		:one
				jsr		INCTP
				jsr		EVAL
				jsr		INTCHK
				bra		:step
:one
				lda		#1
				sta		V0
				stz		V1
:step
				lda		V0
				jsr		PUSHC
				lda		V1
				jsr		PUSHC
				lda		TP
				jsr		PUSHC
				lda		TP+1
				jsr		PUSHC
				lda		LP
				jsr		PUSHC
				lda		LP+1
				jsr		PUSHC
				lda		#TAG_FOR
				jsr		PUSHC
				jmp		STMT

FORREAL:								; FOR on a real variable (TP at its marker)
				jsr		INCTP
				lda		(TP)
				ldx		#$EE
				jsr		VARADR
				lda		PTR
				sta		DST
				lda		PTR+1
				sta		DST+1
				jsr		INCTP
				lda		(TP)
				cmp		#TOK_EQ
				beq		:eq
				jmp		E_SYNTAX
:eq
				jsr		INCTP
				jsr		EVAL
				jsr		TOFAC
				ldx		DST
				ldy		DST+1
				jsr		MOVMF
				jsr		DROPFOR
				lda		(TP)
				cmp		#TOK_TO
				beq		:to
				jmp		E_SYNTAX
:to
				jsr		INCTP
				jsr		EVAL
				jsr		TOFAC
				lda		CS
				cmp		#230
				bcc		:room
				jmp		E_MEM
:room
				lda		DST
				jsr		PUSHC
				lda		DST+1
				jsr		PUSHC
				ldx		CS				; the limit, 5 bytes
				ldy		#>CSTK
				jsr		MOVMF
				lda		CS
				clc
				adc		#5
				sta		CS
				lda		(TP)
				cmp		#TOK_STEP
				bne		:one
				jsr		INCTP
				jsr		EVAL
				jsr		TOFAC
				bra		:step
:one
				lda		#<ONE
				ldy		#>ONE
				jsr		MOVFM
:step
				ldx		CS
				ldy		#>CSTK
				jsr		MOVMF
				lda		CS
				clc
				adc		#5
				sta		CS
				lda		TP
				jsr		PUSHC
				lda		TP+1
				jsr		PUSHC
				lda		LP
				jsr		PUSHC
				lda		LP+1
				jsr		PUSHC
				lda		#TAG_FORR
				jsr		PUSHC
				jmp		STMT

