; The operators. Two integers (-32767..32767) are computed as 16 bits; a result that does not fit, a division with a
; remainder, or a real on either side: both become floats (the ROM's FADD.. FDIVT). Comparisons and AND/OR/NOT give
; 1 or 0, as Applesoft.
; An entry of ESTK (X = ES-8): operator (+0), priority (+1), the left operand's type (+2), its value (+3: 2 bytes, or a
; packed real).

APPLY:									; reduce the top entry of ESTK with the value as its right operand: the result is the value, the entry is popped
				ldx		ES
				lda		ESTK-ENTRY+ExprEntry.Operator,x
				cmp		#ExprOp::Negate
				bne		:a1
				jmp		:neg
:a1
				cmp		#ExprOp::Not
				bne		:a2
				jmp		:not
:a2
				ldx		ES
				lda		TYPE
				cmp		#ValueType::String
				beq		:s
				lda		ESTK-ENTRY+ExprEntry.Type,x
				cmp		#ValueType::String
				bne		:nn
				jmp		E_TYPE			; a string and a number
:s
				lda		ESTK-ENTRY+ExprEntry.Type,x
				cmp		#ValueType::String
				beq		:ss
				jmp		E_TYPE
:ss
				jmp		SAPPLY			; two strings
:nn
				ldx		ES
				lda		ESTK-ENTRY+ExprEntry.Operator,x
				cmp		#TOK_AND
				bne		:a3
				jmp		:and
:a3
				cmp		#TOK_OR
				bne		:a4
				jmp		:or
:a4
				lda		TYPE			; two integers: the integer way
				ora		ESTK-ENTRY+ExprEntry.Type,x
				beq		:ints
				jmp		FAPPLY
:ints
				ldy		#RuntimeWorkspace.RV	; keep the right operand in case the integer path overflows
				lda		V0
				sta		(WORKPTR),y
				iny
				lda		V1
				sta		(WORKPTR),y
				lda		ESTK-ENTRY+ExprEntry.Value,x
				sta		L
				lda		ESTK-ENTRY+ExprEntry.Value+1,x
				sta		L+1
				lda		ESTK-ENTRY+ExprEntry.Operator,x
				cmp		#TOK_PLUS
				beq		:add
				cmp		#TOK_MINUS
				beq		:sub
				cmp		#TOK_MUL
				bne		:n1
				jmp		:mul
:n1
				cmp		#TOK_DIV
				bne		:n2
				jmp		:div
:n2
				cmp		#TOK_POW
				bne		:n3
				jmp		FAPPLY			; ^: the floats
:n3
				jmp		:cmp
:add
				clc
				lda		L
				adc		V0
				sta		V0
				lda		L+1
				adc		V1
				sta		V1
				bvs		:over
				bra		:chk
:sub
				sec
				lda		L
				sbc		V0
				sta		V0
				lda		L+1
				sbc		V1
				sta		V1
				bvs		:over
:chk									; -32768 is out of the range too
				lda		V1
				cmp		#$80
				bne		:ok
				lda		V0
				beq		:over
:ok
				jmp		:int
:over									; the result does not fit: floats
				ldy		#RuntimeWorkspace.RV
				lda		(WORKPTR),y
				sta		V0
				iny
				lda		(WORKPTR),y
				sta		V1
				jmp		FAPPLY
:neg
				jsr		NUMCHK
				lda		TYPE
				bne		:nreal
				jsr		NEGV
				jmp		:pop
:nreal
				jsr		NEGOP
				jmp		:pop
:not
				jsr		NUMCHK
				jsr		RTRUE
				beq		:one
				bra		:zero
:and
				jsr		LTRUE
				sta		L
				jsr		RTRUE
				sta		L+1
				lda		L
				beq		:zero
				lda		L+1
				beq		:zero
:one
				lda		#1
				bra		:bool
:or
				jsr		LTRUE
				sta		L
				jsr		RTRUE
				ora		L
				bne		:one
:zero
				lda		#0
:bool
				sta		V0
				stz		V1
				stz		TYPE
:pop
				sec
				lda		ES
				sbc		#8
				sta		ES
				rts
:cmp
				jsr		CMP16
				jmp		CMPRES
:mul									; |L| * |V| by shift and add, then the sign
				jsr		ABSL
				jsr		ABSV
				stz		TMP
				stz		TMP+1
:ml
				lda		L
				ora		L+1
				beq		:md
				lsr		L+1
				ror		L
				bcc		:ms
				clc
				lda		TMP
				adc		V0
				sta		TMP
				lda		TMP+1
				adc		V1
				sta		TMP+1
				bcs		:mo
:ms
				asl		V0
				rol		V1
				bcc		:ml
				lda		L				; a bit lost: fine only if no multiplier bit is left
				ora		L+1
				bne		:mo
:md
				lda		TMP
				sta		V0
				lda		TMP+1
				sta		V1
				bmi		:mo
				bra		:sign
:mo
				jmp		:over
:div
				lda		V0
				ora		V1
				bne		:dv
				jmp		E_DIV
:dv
				jsr		ABSL
				jsr		ABSV
				stz		TMP				; the remainder
				stz		TMP+1
				ldx		#16
:dl
				asl		L
				rol		L+1
				rol		TMP
				rol		TMP+1
				sec
				lda		TMP
				sbc		V0
				tay
				lda		TMP+1
				sbc		V1
				bcc		:dn
				sta		TMP+1
				sty		TMP
				inc		L
:dn
				dex
				bne		:dl
				lda		TMP
				ora		TMP+1
				beq		:q
				jmp		:over			; a fraction: a real
:q
				lda		L
				sta		V0
				lda		L+1
				sta		V1
:sign
				lda		MSK
				bpl		:int
				jsr		NEGV
:int
				stz		TYPE
				jmp		:pop

CMPRES:									; A = 1 (left < right), 2 (equal), 4 (left > right): the answer under the entry's bits
				ldx		ES
				and		ESTK-ENTRY+ExprEntry.Operator,x
				beq		:zero
				lda		#1
				bra		:bool
:zero
				lda		#0
:bool
				sta		V0
				stz		V1
				stz		TYPE
				sec
				lda		ES
				sbc		#8
				sta		ES
				rts

LTRUE:									; A = 0 if the top entry's left operand is zero
				ldx		ES
				lda		ESTK-ENTRY+ExprEntry.Type,x
				bne		:real
				lda		ESTK-ENTRY+ExprEntry.Value,x
				ora		ESTK-ENTRY+ExprEntry.Value+1,x
				rts
:real
				lda		ESTK-ENTRY+ExprEntry.Value,x	; its exponent
				rts

RTRUE:									; A = 0 if the value, an integer or a real, is zero
				lda		TYPE
				bne		:real
				lda		V0
				ora		V1
				rts
:real
				lda		sys::FAC
				rts

FAPPLY:									; a real among the operands (or an integer operation that gave up): the ROM's way. Right to the FAC,
				lda		TYPE			; the left packed in its entry, then ARG = left and the T entry of the operator
				bne		:right
				lda		V1
				ldy		V0
				jsr		GIVAYF
:right
				ldx		ES
				lda		ESTK-ENTRY+ExprEntry.Type,x
				bne		:left
				ldx		#RuntimeWorkspace.RTMP	; the left is an integer: the FAC kept aside, the left as a real into the entry
				ldy		WORKPTR+1
				jsr		MOVMF
				ldx		ES
				lda		ESTK-ENTRY+ExprEntry.Value+1,x
				ldy		ESTK-ENTRY+ExprEntry.Value,x
				jsr		GIVAYF
				lda		ES
				sec
				sbc		#5
				tax
				ldy		#>ESTK
				jsr		MOVMF
				lda		#RuntimeWorkspace.RTMP
				ldy		WORKPTR+1
				jsr		MOVFM
:left
				ldx		ES
				lda		ESTK-ENTRY+ExprEntry.Operator,x
				cmp		#TOK_PLUS
				bcs		:arith
				lda		ES				; a comparison
				sec
				sbc		#5
				ldy		#>ESTK
				jsr		FCOMP			; 1: the FAC (the right) is above, $FF: below
				cmp		#1
				beq		:lt
				cmp		#$FF
				beq		:gt
				lda		#2
				jmp		CMPRES
:lt
				lda		#1
				jmp		CMPRES
:gt
				lda		#4
				jmp		CMPRES
:arith
				sta		L
				lda		ES
				sec
				sbc		#5
				ldy		#>ESTK
				jsr		CONUPK			; ARG = the left
				lda		L
				cmp		#TOK_PLUS
				beq		:fadd
				cmp		#TOK_MINUS
				beq		:fsub
				cmp		#TOK_MUL
				beq		:fmul
				cmp		#TOK_DIV
				beq		:fdiv
				cmp		#TOK_POW
				beq		:fpwr
				jmp		E_SYNTAX
:fpwr
				lda		sys::FAC
				jsr		FPWRT
				bra		:done
:fadd
				lda		sys::FAC
				jsr		FADDT
				bra		:done
:fsub
				lda		sys::FAC
				jsr		FSUBT
				bra		:done
:fmul
				lda		sys::FAC
				jsr		FMULTT
				bra		:done
:fdiv
				lda		sys::FAC
				jsr		FDIVT
:done
				lda		#3
				sta		TYPE
				sec
				lda		ES
				sbc		#8
				sta		ES
				rts

NEGV:
				sec
				lda		#0
				sbc		V0
				sta		V0
				lda		#0
				sbc		V1
				sta		V1
				rts

ABSL:									; L = |L|, MSK's sign bit = L's
				stz		MSK
				lda		L+1
				bpl		:done
				sec
				lda		#0
				sbc		L
				sta		L
				lda		#0
				sbc		L+1
				sta		L+1
				lda		#$80
				sta		MSK
:done
				rts

ABSV:									; V = |V|, MSK's sign bit flipped if V was negative
				lda		V1
				bpl		:done
				jsr		NEGV
				lda		MSK
				eor		#$80
				sta		MSK
:done
				rts

CMP16:									; L against V, signed: A = 1 (L < V), 2 (equal), 4 (L > V)
				lda		L
				cmp		V0
				bne		:ne
				lda		L+1
				cmp		V1
				bne		:ne
				lda		#2
				rts
:ne
				sec
				lda		L
				sbc		V0
				lda		L+1
				sbc		V1
				bvc		:nv
				eor		#$80
:nv
				bmi		:lt
				lda		#4
				rts
:lt
				lda		#1
				rts
