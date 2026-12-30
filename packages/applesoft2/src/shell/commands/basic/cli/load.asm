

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

IMAGE:			.res	ImageRequest { Types: AS2_TYPES, First: AS2_FIRST, Limit: AS2_LIMIT, Flags: MemoryRegionFlag::Program }
AS2_TYPES:		as2FileTypes
PROGRAM_OWNER:	.db		0

/* Load from BASIC's workspace path, then keep only the program's declared extent. */
LOADNAMED:
				lda		#RuntimeWorkspace.COMMAND_PATH
				sta		IMAGE.Path
				lda		WORKSPACE_PAGE
				sta		IMAGE.Path+1
				ldy		#ImageOp::Retain
				jsr		IMAGE_CALL
				bcs		:failed
				jsr		VALIDATE_AS2
				bcs		INVALID_PROGRAM
				ldy		#ImageOp::Claim
				jsr		IMAGE_CALL
				bcs		INVALID_PROGRAM
				jmp		PUBLISH_PROGRAM
:failed
				bvc		LOAD_OUT		; no READ, so preserve the program and CONT
				bra		FORGET_PROGRAM

INVALID_PROGRAM:
				ldy		#ImageOp::Release
				jsr		IMAGE_CALL
				lda		#BasicError::InvalidProgram
				ldx		#errors::BASIC_SOURCE
				sec
FORGET_PROGRAM:
				stz		session::LOADED
				stz		session::READY
LOAD_OUT:
				rts

				.include	"../../../../includes/basic.image.validate.asm"

IMAGE_CALL:
				lda		#<IMAGE
				ldx		#>IMAGE
				dispatch	KernelService::LoadImage
				rts

/**
 * EDIT calls into BASIC while the editor owns the shell. Commit within this callback
 * so the new extent is protected before any parent shell command resumes.
 */
PROGRAMCHANGED:
				bit		session::HOOK_STATE
				bmi		:invalid
				cpy		#ProgramChange::Commit
				beq		:commit
				bcs		:invalid
				lda		session::LOADED
				bne		:current
				memoryService	MemoryOp::CheckRegionCapacity
				bcs		:done
				lda		#<AS2_FIRST
				ldx		#>AS2_FIRST
				bra		:bounds
:current
				lda		session::LOADAT
				ldx		session::LOADAT+1
:bounds
				ldy		IMAGE.Handle
				sty		CMD_PTR
				ldy		IMAGE.Handle+1
				sty		CMD_PTR+1
				ldy		#>AS2_LIMIT
				clc
:done
				rts
:commit
				sta		IMAGE.Start
				stx		IMAGE.Start+1
				lda		#$FF
				sta		IMAGE.Length+1
				jsr		VALIDATE_AS2
				bcs		:done

				/* Scope the no-I/O kernel call to the BASIC invocation whose service is running. */
				php
				sei
				lda		stub::CURRENT_OWNER
				pha
				lda		PROGRAM_OWNER
				sta		stub::CURRENT_OWNER
				ldy		#ImageOp::Claim
				jsr		IMAGE_CALL
				bcs		:reject
				jsr		PUBLISH_PROGRAM
				pla
				sta		stub::CURRENT_OWNER
				plp
				clc
				rts
:reject
				jsr		INVALID_PROGRAM
				pla
				sta		stub::CURRENT_OWNER
				plp
:invalid
				sec
				rts

PUBLISH_PROGRAM:
				lda		IMAGE.Start
				sta		session::LOADAT
				lda		IMAGE.Start+1
				sta		session::LOADAT+1
				stz		session::READY
				lda		#1
				sta		session::LOADED
				clc
				rts
