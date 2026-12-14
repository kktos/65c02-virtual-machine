; The statement loop: START, a line, a statement (dispatch on its first byte), the end of a line.

KBD				.equ	$C000			; bit 7 is set while the key is pending
KBDSTRB			.equ	$C010
CTRL_C			.equ	$03
CTRL_C_PENDING	.equ	CTRL_C | $80

START:
				sta		HDR
				stx		HDR+1
				sta		LP
				stx		LP+1
				tsx
				stx		SP0				; an error comes back here, whatever it was in the middle of
				stz		ES
				stz		BASE
				lda		DIRECT
				beq		:run

				cmp		#MODE_LIST
				beq		:list

				jmp		cli::EXECBASIC
:list
				jmp		S_LIST
:run
				jsr		INITRUN
				bra		LINE

INITRUN:
				stz		CS
				stz		ONERRF			; (the ROM's RUN clears them too)
				stz		ERRLP+1
				stz		CONTLP+1
				lda		#<HIMEM			; the defaults: HIMEM: and LOMEM: last until the next RUN
				sta		HIMEMV
				lda		#>HIMEM
				sta		HIMEMV+1
				lda		#<BANKS
				sta		BANKSV
				lda		#>BANKS
				sta		BANKSV+1
				ldy		#2				; header: the first line's address
				lda		(LP),y
				tax
				iny
				lda		(LP),y
				sta		LP+1
				stx		LP
				jsr		INITVARS
				jsr		DATARESET		; READ starts at the first DATA
				lda		RNDSEED			; RND's seed: the ROM's, unless a program already seeded it
				bne		:done
				ldx		#4
:seed
				lda		SEED0,x
				sta		RNDSEED,x
				dex
				bpl		:seed
:done
				rts

DIRECTLINE:
				lda		cli::BASICBODY
				cmp		#TOK_CONT
				bne		:statement
				lda		cli::BASICBODY+1
				bne		:syntax
				jmp		CONTINUE
:syntax
				jmp		E_SYNTAX
:statement
				stz		CS
				stz		CONTLP+1		; immediate BASIC reuses the control stack

LINE:
				ldy		#2
				lda		(LP),y
				sta		CURLIN
				iny
				lda		(LP),y
				sta		CURLIN+1
				clc
				lda		LP
				adc		#4
				sta		TP
				lda		LP+1
				adc		#0
				sta		TP+1

STMT:
				lda		TP				; where this statement starts: RESUME runs it again
				sta		STMTP
				lda		TP+1
				sta		STMTP+1
				lda		(TP)
				beq		EOL
				cmp		#':'
				beq		:colon
				ldx		KBD
				cpx		#CTRL_C_PENDING
				beq		:break
				cmp		#TOKEN_BASE
				bcc		:bad
				cmp		#STMT_TOKEN_END
				bcc		:token
				sbc		#M_REAL			; carry set after the statement range check
				cmp		#M_ASTR-M_REAL+1
				bcc		:let
:bad
				jmp		E_SYNTAX
:let
				jmp		LETVAR			; a variable: LET without its keyword
:token
				tax
				jsr		INCTP
				lda		JLO-TOKEN_BASE,x
				sta		VEC
				lda		JHI-TOKEN_BASE,x
				sta		VEC+1
				jmp		(VEC)
:colon
				jsr		INCTP
				bra		STMT
:break
				bit		KBDSTRB			; leave other keys pending for INPUT or GET
BREAKKEY:
				lda		STMTP			; CONT retries the interrupted statement
				sta		TP
				lda		STMTP+1
				sta		TP+1
				ldx		#ERR_BREAK
				jmp		ERROR

EOL:									; the next line, or the end of the program
				lda		(LP)
				tax
				ldy		#1
				lda		(LP),y
				beq		S_END
				sta		LP+1
				stx		LP
				bra		LINE

INCTP:
				inc		TP
				bne		:done
				inc		TP+1
:done
				rts

NEXTTP:									; advance TP and load the next byte into A
				inc		TP
				bne		:load
				inc		TP+1
:load
				lda		(TP)
				rts

ENDCHK:									; the statement must end here (a ':' or the end of the line), or ?SYNTAX ERROR
				lda		(TP)
				beq		S_END
				cmp		#':'
				beq		S_END
				jmp		E_SYNTAX
