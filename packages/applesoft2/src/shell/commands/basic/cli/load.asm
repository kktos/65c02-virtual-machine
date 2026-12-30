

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
				bne		INVALID_PROGRAM

				ldy		#FastHeader.Version
				lda		(CMD_PTR),y
				cmp		#MAGIC1
				bne		INVALID_PROGRAM

				/* Reject a truncated header or end outside the transferred bytes.
				   Subtract the actual load address before comparing lengths. */
				lda		resident::READPARMS+prodos::ReadParams.transferred+1
				bne		:length
				lda		resident::READPARMS+prodos::ReadParams.transferred
				cmp		#.size(FastHeader)
				bcc		INVALID_PROGRAM
:length
				ldy		#FastHeader.End
				lda		(CMD_PTR),y
				sec
				sbc		CMD_PTR
				tax
				iny
				lda		(CMD_PTR),y
				sbc		CMD_PTR+1
				bcc		INVALID_PROGRAM
				bne		:upper
				cpx		#.size(FastHeader)
				bcc		INVALID_PROGRAM
:upper
				cmp		resident::READPARMS+prodos::ReadParams.transferred+1
				bcc		PUBLISH_PROGRAM
				bne		INVALID_PROGRAM
				cpx		resident::READPARMS+prodos::ReadParams.transferred
				bcc		PUBLISH_PROGRAM
				beq		PUBLISH_PROGRAM
				bra		INVALID_PROGRAM
:failed
				bvc		LOAD_OUT		; READ never started, so the program stays
				bra		INVALIDATE
INVALID_PROGRAM:
				lda		#BasicError::InvalidProgram
				ldx		#errors::BASIC_SOURCE
				sec
INVALIDATE:
				pha
				phx
				lda		#0
				ldy		#0
				jsr		memory::SET_PROGRAM
				plx
				pla
				sec
				stz		session::LOADED
				stz		session::READY
LOAD_OUT:
				rts

/**
 * Service::ProgramChanged: where a command writes the program, then the program it wrote.
 * @in Y - A ProgramChange.
 * @in A,X - Commit: the program's address, low/high.
 * @out A,X - Where: the program's address, low/high.
 * @out Y - Where: the page the program's end stays at or below.
 * @out C - Set for another Y, missing capacity or an invalid extent.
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
				lda		#0
				jsr		memory::SET_PROGRAM
				bcs		:done
				ldy		#>resident::LIMIT
				lda		#<sys::PROGSTART
				ldx		#>sys::PROGSTART
				clc
				rts
:commit
				sta		CMD_PTR
				stx		CMD_PTR+1
				bra		PUBLISH_PROGRAM
:done
				rts

/**
 * Publish only pages through the exclusive fast-form end, excluding file padding.
 * @in CMD_PTR - Address of the loaded or compiled header.
 * @out C - Clear on success, set with a BASIC error in A/X otherwise.
 */
PUBLISH_PROGRAM:
				ldy		#FastHeader.End
				lda		(CMD_PTR),y
				cmp		#1
				iny
				lda		(CMD_PTR),y
				adc		#0
				bcs		:invalid
				cmp		#>resident::LIMIT+1
				bcs		:invalid
				tay
				lda		CMD_PTR+1
				jsr		memory::SET_PROGRAM
				bcs		:invalid
				lda		CMD_PTR
				ldx		CMD_PTR+1
				sta		session::LOADAT
				stx		session::LOADAT+1
				stz		session::READY
				lda		#1
				sta		session::LOADED
				clc
				rts
:invalid
				jmp		INVALID_PROGRAM
