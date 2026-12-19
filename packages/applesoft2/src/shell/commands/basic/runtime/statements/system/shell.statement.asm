; SHELL string: the string as a shell command, as PRINT CHR$(4);string does (the hook, HOOK, runs it: ProDOS commands, disk commands).
; A command that fails ends the statement with ERR_SHELL: ONERR GOTO catches it (the message is the shell's own).

S_SHELL:
				jsr		EVAL
				lda		TYPE
				cmp		#ValueType::String
				beq		:string
				jmp		E_TYPE
:string
				stz		resident::CMDFAIL
				lda		FRETOP+1	; a command is loaded in the gap between the arrays and the string heap
				sta		resident::LOADTOP
				lda		STREND+1
				inc		a
				sta		resident::LOADBASE
				lda		#resident::CTRL_D
				jsr		sys::COUT
				ldy		#0
:char
				cpy		V0
				beq		:run
				lda		(V1),y
				phy
				jsr		sys::COUT
				ply
				iny
				bra		:char
:run
				lda		#sys::CR
				jsr		sys::COUT
				stz		resident::LOADTOP
				stz		resident::LOADBASE
				lda		resident::CMDFAIL
				beq		:done
				ldx		#ERR_SHELL
				jmp		ERROR
:done
				jmp		ENDSTMT
