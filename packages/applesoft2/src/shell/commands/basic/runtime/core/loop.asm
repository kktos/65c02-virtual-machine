; The statement loop: START, a line, a statement (dispatch on its first byte), the end of a line.

				.option	charmap none

LINE_HEADER_SIZE	.equ	4			; next-line link and line number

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
				lda		session::DIRECT
				beq		:run

				bmi		:list
				cmp		#MODE_LIST
				beq		:list

				jmp		CONTINUE
:list
				lda		#DIRECT_LINE_HI
				sta		sys::CURLIN+1
				jmp		LISTBANK		; the prompt returns straight to the stub, even on Ctrl-C
:run
				jsr		INITRUN
				bra		LINE

/* LIST runs in bank 2 with the runtime's zero page and stack. */
LISTBANK:
				callTo	lister::LISTSTMT, MAP_LC2
				rts

INITRUN:
				stz		CS
				stz		sys::ONERRF		; (the ROM's RUN clears them too)
				lda		#0
				ldy		#RuntimeWorkspace.ERRLP+1
				sta		(WORKPTR),y
				ldy		#RuntimeWorkspace.CONTLP+1
				sta		(WORKPTR),y
				stz		HIMEMV			; the defaults: HIMEM: and LOMEM: last until the next RUN
				lda		resident::HIMEMPAGE
				sta		HIMEMV+1
				lda		#<BANKS
				sta		BANKS_VARS_BASE
				lda		#>BANKS
				sta		BANKS_VARS_BASE+1
				ldy		#FastHeader.FirstLine
				lda		(LP),y
				tax
				iny
				lda		(LP),y
				sta		LP+1
				stx		LP
				jsr		INITVARS
				jsr		DATARESET		; READ starts at the first DATA
				lda		sys::RNDSEED	; RND's seed: the ROM's, unless a program already seeded it
				bne		:done
				ldx		#.len(sys::RND_FALLBACK_SEED)-1
:seed
				lda		SEED0,x
				sta		sys::RNDSEED,x
				dex
				bpl		:seed
:done
				rts

LINE:
				ldy		#2
				lda		(LP),y
				sta		sys::CURLIN
				iny
				lda		(LP),y
				sta		sys::CURLIN+1
				clc
				lda		LP
				adc		#LINE_HEADER_SIZE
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
				ldx		io::KBD
				cpx		#CTRL_C_PENDING
				beq		:break
				cmp		#TOKEN_BASE
				bcc		:bad
				cmp		#STMT_TOKEN_END
				bcc		:token
				cmp		#TOK_SHELL
				beq		:shell
				sbc		#FastMarker::RealVar	; carry set after the statement range check
				cmp		#FastMarker::StringArray-FastMarker::RealVar+1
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
:shell
				jsr		INCTP
				jmp		S_SHELL
:colon
				jsr		INCTP
				bra		STMT
:break
				bit		io::KBDSTRB		; leave other keys pending for INPUT or GET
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
				jmp		LINE

ENDCHK:									; the statement must end here (a ':' or the end of the line), or ?SYNTAX ERROR
				lda		(TP)
				beq		S_END
				cmp		#':'
				beq		S_END
				jmp		E_SYNTAX

S_LIST:
				jsr		LISTBANK
				bcs		BREAKKEY
				jmp		STMT
