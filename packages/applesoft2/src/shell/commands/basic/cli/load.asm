

/* LOAD "path": a fast-form program into memory, at its own address (the one RUN and LIST use after it) */
LOAD:
				jsr		READ_PROGRAM_PATH
				beq		:syntax
				jsr		LOADNAMED
				bcc		:done
				jmp		REPORT_LOAD_ERROR
:done
				rts
:syntax
				lda		#LoadError::InvalidPath
				ldx		#LoadErrorSource::Kernel
				jmp		REPORT_LOAD_ERROR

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
				bcs		:out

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
				sta		resident::LOADAT
				stx		resident::LOADAT+1
				stz		resident::READY
				lda		#1
				sta		resident::LOADED
				clc
:out
				rts
:notprog
				lda		#INVALID_PROGRAM
				ldx		#LoadErrorSource::Kernel
				sec
				rts

INVALID_PROGRAM	.equ	.size(LoadError)
NO_LOADED_PROGRAM	.equ	INVALID_PROGRAM+1

/* A/X describe the failure returned by LOADNAMED, or a BASIC command error. */
REPORT_LOAD_ERROR:
				dispatch	KernelService::MarkCommandFailed
				pha
				lda		#'?'
				jsr		sys::COUT
				pla
				cpx		#LoadErrorSource::ProDOS
				bne		:command
				cmp		#prodos::ERR_BADPATH
				beq		:badpath
				cmp		#prodos::ERR_NOPATH
				beq		:nopath
				cmp		#prodos::ERR_NODIR
				beq		:nopath
				cmp		#prodos::ERR_NOFILE
				beq		:nofile
				bra		:code
:command
				cmp		#LOAD_ERROR_OFFSETS_END-LOAD_ERROR_OFFSETS
				bcs		:code
				tax
				ldy		LOAD_ERROR_OFFSETS,x
				bra		:print
:badpath
				ldy		#MSG_BAD_PATH-LOAD_ERROR_TEXT
				bra		:print
:nopath
				ldy		#MSG_NO_PATH-LOAD_ERROR_TEXT
				bra		:print
:nofile
				ldy		#MSG_NO_FILE-LOAD_ERROR_TEXT
:print
				jsr		PRINT_LOAD_ERROR
				sec
				rts
:code
				pha
				ldy		#MSG_ERROR_CODE-LOAD_ERROR_TEXT
				jsr		PRINT_LOAD_ERROR
				pla
				jsr		sys::PRBYTE
				jsr		sys::CROUT
				sec
				rts

PRINT_LOAD_ERROR:
				lda		LOAD_ERROR_TEXT,y
				beq		:done
				jsr		sys::COUT
				iny
				bra		PRINT_LOAD_ERROR
:done
				rts

LOAD_ERROR_OFFSETS:
				.db		MSG_LOAD_SYNTAX-LOAD_ERROR_TEXT, MSG_INVALID_PROGRAM-LOAD_ERROR_TEXT
				.db		MSG_LOAD_ADDRESS-LOAD_ERROR_TEXT, MSG_LOAD_TOO_LARGE-LOAD_ERROR_TEXT
				.db		MSG_INVALID_PROGRAM-LOAD_ERROR_TEXT, MSG_NO_PROGRAM-LOAD_ERROR_TEXT
LOAD_ERROR_OFFSETS_END:

LOAD_ERROR_TEXT:
MSG_LOAD_SYNTAX:	cline	"SYNTAX ERROR"
MSG_INVALID_PROGRAM:	cline	"NOT AN APPLESOFT2 PROGRAM"
MSG_LOAD_ADDRESS:	cline	"LOADS OUTSIDE ${.hex(sys::PROGSTART)}-${.hex(resident::LIMIT-1)}"
MSG_LOAD_TOO_LARGE:	cline	"PROGRAM TOO BIG"
MSG_NO_PROGRAM:		cline	"NO PROGRAM"
MSG_BAD_PATH:		cline	"BAD PATHNAME"
MSG_NO_PATH:		cline	"PATH NOT FOUND"
MSG_NO_FILE:		cline	"FILE NOT FOUND"
MSG_ERROR_CODE:		.cstr	"ERROR $"

