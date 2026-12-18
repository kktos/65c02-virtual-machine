/*
INPUT ["prompt";] var[,var...]: a line from the keyboard (the monitor's GETLN: its editing, the ROM's behaviour),
its items (separated by ',') into the variables. "?" prompts the first line unless there is a prompt string, "??" the
next ones. A bad number or an empty one: ?REENTER, and the statement starts again; items left over: ?EXTRA IGNORED.
*/

				.option	charmap none

S_INPUT:
				lda		TP
				sta		ISTART
				lda		TP+1
				sta		ISTART+1
:restart
				lda		ISTART
				sta		TP
				lda		ISTART+1
				sta		TP+1
				stz		INMORE
				stz		IPROMPT
				stz		ILINES
				lda		(TP)
				cmp		#FastMarker::StringLiteral
				bne		:var
				jsr		NEXTTP			; the prompt string: length, text, then the ';'
				tax
				jsr		INCTP
:prompt
				txa
				beq		:semi
				lda		(TP)
				ora		#$80
				phx
				jsr		sys::COUT
				plx
				jsr		INCTP
				dex
				bra		:prompt
:semi
				lda		(TP)
				cmp		#';'
				beq		:go
				jmp		E_SYNTAX
:go
				jsr		INCTP
				lda		#1
				sta		IPROMPT
:var
				jsr		VARTARGET
				lda		INMORE
				bne		:have
				jsr		READLINE
:have
				lda		IEND
				sta		PEND
				lda		IEND+1
				sta		PEND+1
				lda		IPTR
				ldx		IPTR+1
				jsr		TXFROM
				jsr		PARSEITEM
				bcs		:reenter
				lda		DCLS
				cmp		#FastMarker::StringVar
				beq		:got
				lda		IFIRST			; a number is not empty
				beq		:reenter
				cmp		#','
				beq		:reenter
:got
				jsr		ITEMEND
				sta		INMORE
				lda		sys::TXTPTR
				sta		IPTR
				lda		sys::TXTPTR+1
				sta		IPTR+1
				lda		DCLS
				cmp		#FastMarker::StringVar
				bne		:store
				jsr		MKTEMP			; the text is in the line buffer: the string is copied
:store
				jsr		STOREVAL
				lda		(TP)
				cmp		#','
				bne		:end
				jsr		INCTP
				bra		:var
:end
				jsr		ENDCHK
				lda		INMORE
				beq		:done
				ldx		#MSG_EXTRA-MESSAGES
				jsr		NOTICE
:done
				jmp		STMT
:reenter
				ldx		#MSG_REENTER-MESSAGES
				jsr		NOTICE
				jmp		:restart

READLINE:								; a line into IBUF, the high bits dropped, ended by 0: IPTR its start, IEND its end
				lda		#PROMPT_Q
				sta		sys::PROMPT
				lda		resident::PENDLEN	; a line left by a command (PREFIX): the keyboard is not asked
				beq		:keys
				ldx		#0
:take
				lda		resident::PENDBUF,x
				sta		sys::IBUF,x
				inx
				cpx		resident::PENDLEN
				bne		:take
				stz		resident::PENDLEN
				bra		:got
:keys
				lda		ILINES
				bne		:more
				lda		IPROMPT
				beq		:get
				jsr		sys::GETLN1		; a prompt string stands for the "?"
				bra		:got
:more									; "??"
				lda		#PROMPT_Q
				jsr		sys::COUT
:get
				jsr		sys::GETLN
:got
				inc		ILINES
				stx		TMP
				ldy		#0
:strip
				cpy		TMP
				beq		:end
				lda		sys::IBUF,y
				and		#$7F
				sta		sys::IBUF,y
				iny
				bra		:strip
:end
				lda		#0
				sta		sys::IBUF,y
				lda		#<sys::IBUF
				sta		IPTR
				lda		#>sys::IBUF
				sta		IPTR+1
				clc
				tya
				adc		#<sys::IBUF
				sta		IEND
				lda		#>sys::IBUF
				adc		#0
				sta		IEND+1
				lda		#1
				sta		INMORE
				rts
