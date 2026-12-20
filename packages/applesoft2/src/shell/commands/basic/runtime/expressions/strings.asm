; Strings: LET of a string, + and the comparisons, LEN ASC VAL STR$ CHR$ LEFT$ RIGHT$ MID$ FRE (the heap: core/heap.asm).
; A string value: TYPE 1, V0 the length, V1/V2 the address; in an ESTK entry, at +3 (the same three bytes).

ASSIGNSTR:								; the string in V into the variable DST (a descriptor)
				lda		V0
				beq		:plain
				lda		V1
				cmp		resident::DIRECTBODY
				lda		V2
				sbc		resident::DIRECTBODY+1
				bcc		:heap
				lda		V1
				cmp		resident::DIRECTEND
				lda		V2
				sbc		resident::DIRECTEND+1
				bcc		:copy			; an immediate literal is overwritten at the next prompt
:heap
				sec						; in the heap? FRETOP <= address < HIMEM (else a literal, in the program: shared)
				lda		V1
				sbc		FRETOP
				lda		V2
				sbc		FRETOP+1
				bcc		:plain
				lda		V1
				cmp		HIMEMV
				lda		V2
				sbc		HIMEMV+1
				bcs		:plain
				sec						; its block
				lda		V1
				sbc		#BLOCK_HEAD
				sta		SA
				lda		V2
				sbc		#0
				sta		SA+1
				jsr		BPOWNER
				bcc		:own			; a temporary: this variable owns it now
:copy
				lda		V0
				jsr		ALLOC			; (V is in flight: if the collector moved its block, V says where)
				lda		V1
				sta		SA
				lda		V2
				sta		SA+1
				ldy		#0
:c
				lda		(SA),y
				sta		(DA),y
				iny
				cpy		V0
				bne		:c
				lda		DA
				sta		V1
				lda		DA+1
				sta		V2
				sec						; the new block is this variable's
				lda		DA
				sbc		#BLOCK_HEAD
				sta		SA
				lda		DA+1
				sbc		#0
				sta		SA+1
:own
				lda		DST
				sta		(SA)
				ldy		#B_OWNER+1
				lda		DST+1
				sta		(SA),y
:plain
				lda		V0
				sta		(DST)
				ldy		#D_ADDR
				lda		V1
				sta		(DST),y
				iny
				lda		V2
				sta		(DST),y
				rts

SAPPLY:									; two strings: the top entry's operator, + or a comparison
				ldx		ES
				lda		ESTK-ENTRY+ExprEntry.Operator,x
				cmp		#TOK_PLUS
				beq		CONCAT
				cmp		#ExprOp::CompareFirst
				bcc		:bad
				cmp		#ExprOp::CompareEnd
				bcs		:bad
				jsr		STRCMP
				jmp		CMPRES
:bad
				jmp		E_TYPE

CONCAT:									; the entry's string then V
				ldx		ES
				clc
				lda		ESTK-ENTRY+ExprEntry.Value,x
				adc		V0
				bcc		:ok
				jmp		E_LONG
:ok
				bne		:some
				lda		#ValueType::String	; "" + "": "" (no block)
				sta		TYPE
				jmp		:pop
:some
				sta		ARGN
				jsr		ALLOC			; (both strings are in flight)
				ldx		ES
				lda		ESTK-ENTRY+ExprEntry.Value+1,x
				sta		SA
				lda		ESTK-ENTRY+ExprEntry.Value+2,x
				sta		SA+1
				ldy		#0
				lda		ESTK-ENTRY+ExprEntry.Value,x
				sta		ARGP			; the left's length
				beq		:right
:left
				lda		(SA),y
				sta		(DA),y
				iny
				cpy		ARGP
				bne		:left
:right
				lda		V1
				sta		SA
				lda		V2
				sta		SA+1
				lda		V0
				beq		:done
				sta		GN
:r
				lda		(SA)
				sta		(DA),y
				inc		SA
				bne		:s
				inc		SA+1
:s
				iny
				dec		GN
				bne		:r
:done
				lda		ARGN			; the result: the new block, the total length
				sta		V0
				lda		DA
				sta		V1
				lda		DA+1
				sta		V2
				lda		#ValueType::String
				sta		TYPE
:pop
				sec
				lda		ES
				sbc		#ENTRY
				sta		ES
				rts

STRCMP:									; the entry's string against V: A = 1 (below), 2 (equal), 4 (above), as the numbers' comparisons
				ldx		ES
				lda		ESTK-ENTRY+ExprEntry.Value+1,x
				sta		SA
				lda		ESTK-ENTRY+ExprEntry.Value+2,x
				sta		SA+1
				lda		ESTK-ENTRY+ExprEntry.Value,x
				sta		GN
				lda		V1
				sta		DA
				lda		V2
				sta		DA+1
				ldy		#0
:next
				cpy		GN
				beq		:lend
				cpy		V0
				beq		:above			; the right is the shorter
				lda		(SA),y
				cmp		(DA),y
				bne		:diff
				iny
				bra		:next
:lend
				cpy		V0
				beq		:equal
:diff
				bcs		:above
				lda		#CompareMask::Less	; the left is the shorter or sorts before the right
				rts
:above
				lda		#CompareMask::Greater
				rts
:equal
				lda		#CompareMask::Equal
				rts

STRCHK:									; the value must be a string
				lda		TYPE
				cmp		#ValueType::String
				beq		:ok
				jmp		E_TYPE
:ok
				rts

BYTEARG:								; the value as a byte (0-255) in A and V0
				jsr		INTCHK
				lda		V1
				beq		:ok
				jmp		E_QUANT
:ok
				lda		V0
				rts

F_LEN:
				jsr		STRCHK
				bra		STRINT

F_ASC:
				jsr		STRCHK
				lda		V0
				bne		:ok
				jmp		E_QUANT
:ok
				lda		(V1)
				sta		V0
STRINT:
				stz		V1
				stz		TYPE
				rts

F_CHR:
				jsr		BYTEARG
				sta		ARGN
				lda		#CHR_LEN
				jsr		ALLOC
				lda		ARGN
				sta		(DA)
				lda		#CHR_LEN
				sta		V0
				lda		#ValueType::String
				sta		TYPE
				lda		DA
				sta		V1
				lda		DA+1
				sta		V2
				rts

F_STR:									; the number as FOUT prints it
				jsr		NUMCHK
				jsr		TOFAC
				dispatch	Service::FOUT
				ldx		#0
FSTRCOPY:								; copy the formatted number from FOUTBUF+X to a temporary
				phx
				ldy		#0
:len
				lda		sys::FOUTBUF,x
				beq		:got
				inx
				iny
				bra		:len
:got
				tya
				jsr		ALLOC			; (no string is in flight)
				plx
				ldy		#0
:cp
				lda		sys::FOUTBUF,x
				beq		:end
				sta		(DA),y
				inx
				iny
				bra		:cp
:end
				sty		V0
				lda		DA
				sta		V1
				lda		DA+1
				sta		V2
				lda		#ValueType::String
				sta		TYPE
				rts

F_VAL:									; the string's number: its text (ended by a 0) in SBUF, read by FIN as the ROM's VAL does
				jsr		STRCHK
				ldy		V0
				lda		#0
				sta		SBUF,y
:cp
				tya
				beq		:copied
				dey
				lda		(V1),y
				sta		SBUF,y
				bra		:cp
:copied
				lda		V0
				beq		:zero
				lda		#<SBUF-1
				sta		sys::TXTPTR
				lda		#>SBUF-1
				sta		sys::TXTPTR+1
				jsr		sys::CHRGET
				jsr		FIN
				lda		#ValueType::Real
				sta		TYPE
				rts
:zero
				stz		sys::FAC
				lda		#ValueType::Real
				sta		TYPE
				rts

F_FRE:									; the heap collected, the free bytes: an integer, or a real above 32767
				jsr		GC
				sec
				lda		FRETOP
				sbc		STREND
				sta		V0
				lda		FRETOP+1
				sbc		STREND+1
				sta		V1
				stz		TYPE
				bpl		:done
				jsr		UFAC
				lda		#ValueType::Real
				sta		TYPE
:done
				rts

; LEFT$ RIGHT$ MID$ (token in A): ( string , n [, n] ). The string waits in an ESTK entry while the numbers are read.
FUNCS:
				pha
				jsr		NEXTTP
				cmp		#'('
				beq		:open
				jmp		E_SYNTAX
:open
				jsr		INCTP
				jsr		EVAL
				jsr		STRCHK
				lda		(TP)
				cmp		#','
				beq		:comma
				jmp		E_SYNTAX
:comma
				jsr		INCTP
				ldx		ES
				cpx		#ESTK_FULL
				bcc		:room
				jmp		E_FORMULA
:room
				stz		ESTK+ExprEntry.Operator,x
				stz		ESTK+ExprEntry.Priority,x
				lda		#ValueType::String
				sta		ESTK+ExprEntry.Type,x
				lda		V0
				sta		ESTK+ExprEntry.Value,x
				lda		V1
				sta		ESTK+ExprEntry.Value+1,x
				lda		V2
				sta		ESTK+ExprEntry.Value+2,x
				txa
				clc
				adc		#ENTRY
				sta		ES
				jsr		EVAL
				jsr		BYTEARG
				sta		ARGN
				pla
				sta		TOKF
				cmp		#TOK_MID
				bne		:close
				lda		#STR_MAX		; MID$ without its length: to the end
				sta		ARGP
				lda		(TP)
				cmp		#','
				bne		:close
				jsr		INCTP
				jsr		EVAL
				jsr		BYTEARG
				sta		ARGP
				lda		#TOK_MID		; (the nested expression may have been a function of its own)
				sta		TOKF
:close
				lda		(TP)
				cmp		#')'
				beq		:end
				jmp		E_SYNTAX
:end
				jsr		INCTP
				sec						; the string back in V
				lda		ES
				sbc		#ENTRY
				sta		ES
				tax
				lda		ESTK+ExprEntry.Value,x
				sta		V0
				lda		ESTK+ExprEntry.Value+1,x
				sta		V1
				lda		ESTK+ExprEntry.Value+2,x
				sta		V2
				lda		#ValueType::String
				sta		TYPE
				lda		TOKF
				cmp		#TOK_MID
				beq		:mid
				lda		ARGN			; (the ROM: LEFT$ and RIGHT$ of 0 characters is ?ILLEGAL QUANTITY)
				bne		:n
				jmp		E_QUANT
:n
				lda		TOKF
				cmp		#TOK_RIGHT
				beq		:right
				stz		OFF				; LEFT$: from 0, n bytes (at most all)
				lda		ARGN
				bra		:count
:right									; the last n
				lda		ARGN
				cmp		V0
				bcc		:rn
				stz		OFF
				lda		V0
				bra		:count
:rn
				sec
				lda		V0
				sbc		ARGN
				sta		OFF
				lda		ARGN
				bra		:count
:mid									; from p (1-based), n bytes
				lda		ARGN
				bne		:p
				jmp		E_QUANT
:p
				sec
				sbc		#FIRST_CHAR		; 1-based to an offset
				cmp		V0
				bcc		:inside
				stz		V0				; past the end: ""
				rts
:inside
				sta		OFF
				sec
				lda		V0
				sbc		OFF				; what is left
				cmp		ARGP
				bcc		:count			; (the shorter of the two)
				lda		ARGP
:count									; A = the count, OFF = where it starts
				cmp		V0
				bcs		:whole			; all of it: the string as it is
				cmp		#0
				bne		:alloc
				stz		V0				; nothing: ""
				rts
:alloc
				sta		ARGP
				jsr		ALLOC			; (the source is V, in flight)
				clc
				lda		V1
				adc		OFF
				sta		SA
				lda		V2
				adc		#0
				sta		SA+1
				ldy		#0
:cp
				lda		(SA),y
				sta		(DA),y
				iny
				cpy		ARGP
				bne		:cp
				lda		ARGP
				sta		V0
				lda		DA
				sta		V1
				lda		DA+1
				sta		V2
:whole
				rts
