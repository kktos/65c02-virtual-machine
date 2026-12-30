				.segment	RESIDENT
				.namespace	shell

/* Copy the caller's line before parsing so the shell owns all command resolution. */
EXECUTE_LINE:
				sta		CMD_PTR
				stx		CMD_PTR+1
				ldy		#0
:copy
				lda		(CMD_PTR),y
				ora		#HIGHBIT
				sta		sys::IBUF,y
				cmp		#sys::CR
				beq		:execute
				iny
				bne		:copy
				errorout	resident::MSGSYNTAX
:execute
				jsr		SHELLEXEC
				php
				pha
				jsr		SYNC_OUTPUT
				pla
				plp
				rts

SHELLEXEC:
				jsr		resident::NORMALIZE
				beq		:done

				jsr		FINDSHELL
				bcs		SHELLDISPATCH

				jsr		EXPANDALIAS
				bcs		:done

				jsr		resident::NORMALIZE
				jsr		FINDSHELL
				bcs		SHELLDISPATCH
				jmp		SHELLFILE

:done
				rts

FINDSHELL:
				lda		#<SHELLCOMMANDS
				ldy		#>SHELLCOMMANDS
				jmp		resident::FINDCOMMAND

SHELLDISPATCH:
				bit		resident::LOADMODE
				bpl		:allowed
				cpy		#SHELLONLY-SHELLCOMMANDS
				bcc		:allowed
				errorout	MSGRESTRICTED
:allowed
				cpy		#SC_ALIAS+.len("ALIAS")-SHELLCOMMANDS
				bne		:builtin
				jmp		SHELLALIAS
:builtin
				jsr		resident::UPPERARGS
				ldy		resident::LS
				jmp		(SHELLCOMMANDS,x)

MSGRESTRICTED:	cline	"NOT FROM A PROGRAM"

				.end	namespace
