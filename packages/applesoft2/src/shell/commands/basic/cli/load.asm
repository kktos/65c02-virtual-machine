

/* LOAD "path": a fast-form program into memory, at its own address (the one RUN and LIST use after it) */
LOAD:
				jsr		READ_PROGRAM_PATH
				beq		:syntax
				jsr		LOADNAMED
				bcc		:done
				jmp		errors::REPORT
:done
				rts
:syntax
				lda		#BasicError::Syntax
				jmp		errors::REPORT_BASIC

/* Read into BASIC's workspace, preserving the legacy comma delimiter. A is the path length. */
READ_PROGRAM_PATH:
				jsr		parser::POINT_AT_ARGS
				atEnd
				lda		#RuntimeWorkspace.COMMAND_PATH
				sta		PATH_DEST
				ldx		WORKSPACE_PAGE
				stx		PATH_DEST+1
				lda		#PathMode::Remainder
				dispatch	ShellService::ReadPath
				txa
				beq		:done
				ldy		#0
:scan
				iny
				lda		(PATH_DEST),y
				cmp		#asciiChar(',')
				beq		:trim
				dex
				bne		:scan
				tya
				rts
:trim
				dey
				beq		:length
				lda		(PATH_DEST),y
				cmp		#asciiChar(' ')
				beq		:trim
:length
				tya
				sta		(PATH_DEST)
:done
				rts

LOADNAMED:								; BASIC's workspace contains the pathname
				lda		#RuntimeWorkspace.COMMAND_PATH
				ldx		WORKSPACE_PAGE
				dispatch	KernelService::LoadProgram
				bcs		:failed

				sta		CMD_PTR
				stx		CMD_PTR+1

				lda		(CMD_PTR)
				cmp		#MAGIC0
				bne		:notprog

				ldy		#FastHeader.Version
				lda		(CMD_PTR),y
				cmp		#MAGIC1
				bne		:notprog

				lda		CMD_PTR			; the program's address, for RUN and LIST
				sta		session::LOADAT
				stx		session::LOADAT+1
				stz		session::READY
				lda		#1
				sta		session::LOADED
				clc
				rts
:failed
				bvc		:out			; the file was never opened: the program stays
				bra		:invalidate
:notprog
				lda		#BasicError::InvalidProgram
				ldx		#errors::BASIC_SOURCE
				sec
:invalidate								; the read overwrote the program area (STZ keeps A, X and C)
				stz		session::LOADED
				stz		session::READY
:out
				rts

/**
 * Service::ProgramChanged: where a command writes the program, then the program it wrote.
 * @in Y - A ProgramChange.
 * @in A,X - Commit: the program's address, low/high.
 * @out A,X - Where: the program's address, low/high.
 * @out Y - Where: the page the program's end stays at or below.
 * @out C - Set for another Y.
 */
PROGRAMCHANGED:
				cpy		#ProgramChange::Commit
				beq		:commit
				bcs		:done
				ldy		#>resident::LIMIT
				lda		session::LOADED
				beq		:default
				lda		session::LOADAT
				ldx		session::LOADAT+1
				clc
				rts
:default
				lda		#<sys::PROGSTART
				ldx		#>sys::PROGSTART
				clc
				rts
:commit
				sta		session::LOADAT
				stx		session::LOADAT+1
				stz		session::READY
				lda		#1
				sta		session::LOADED
				clc
:done
				rts
