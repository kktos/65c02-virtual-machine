/*
LET, with or without the keyword: an integer or a string variable = a value.
VARTARGET and STOREVAL are shared with READ, INPUT and GET: a variable to find, a value to put in it.
*/

VARTARGET:								; TP at a variable's marker or an array element: DST its address, DCLS its class; TP past it
				lda		(TP)
				cmp		#M_AREAL
				bcc		:simple
				cmp		#M_ASTR+1
				bcs		:simple
				jsr		ARRELEM			; an array element: PTR (it stays where it is, whatever the expression does)
				lda		AMK
				sec
				sbc		#M_AREAL-M_REAL	; its class as a simple variable's marker
				sta		DCLS
				lda		PTR
				sta		DST
				lda		PTR+1
				sta		DST+1
				rts
:simple
				sta		DCLS
				cmp		#M_REAL
				beq		:ok
				cmp		#M_INT
				beq		:ok
				cmp		#M_STR
				beq		:ok
				jmp		E_SYNTAX
:ok
				jsr		INCTP
				lda		(TP)
				ldx		DCLS
				jsr		VARADR
				lda		PTR
				sta		DST
				lda		PTR+1
				sta		DST+1
				jmp		INCTP

STOREVAL:								; the value (TYPE, V0-V2 or the FAC) into the variable DST of class DCLS
				lda		DCLS
				cmp		#M_STR
				beq		:str
				cmp		#M_REAL
				beq		:real
				jsr		INTCHK			; an integer variable: a number up to 32767
				lda		V0
				sta		(DST)
				ldy		#1
				lda		V1
				sta		(DST),y
				rts
:real									; a real variable: an integer or a real
				jsr		TOFAC
				ldx		DST
				ldy		DST+1
				jmp		MOVMF
:str
				lda		TYPE
				cmp		#1
				beq		:ok
				jmp		E_TYPE
:ok
				jmp		ASSIGNSTR

LETVAR:									; TP at the variable's marker: var = expression
				jsr		VARTARGET
				lda		(TP)
				cmp		#TOK_EQ
				beq		:eq
				jmp		E_SYNTAX
:eq
				jsr		INCTP
				jsr		EVAL
				jsr		ENDCHK			; nothing may follow the expression
				jsr		STOREVAL
				jmp		STMT

S_LET:
				jmp		LETVAR
