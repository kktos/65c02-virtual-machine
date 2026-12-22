/*
 * BIN/EDIT: the shell command (PLAN.md, The pieces). No argument. It checks the 80-column display, loads BIN/EDIT.AUX
 * in aux RAM, fills the text buffer, saves the editor's zero page and enters aux through the stub (AUXENTERADDR).
 * Back from it, it restores the zero page and the display switches, and clears the screen.
 * A = argument length, X/Y = its address.
 */
				.segment	EDIT
				.namespace	edit

IOBUF			.equ	SHELL_COMMAND_ORG+prodos::BLOCK_SIZE	; the ProDOS buffer shared by shell commands
DEST			.equ	CMD_PTR			; the aux page being written
				.const	IMAGE_NAME = "EDIT.AUX"
				.const	AUX_START = .segment("EDITAUX").start
				.const	AUX_END_PAGE = .ceil(editor::EDITOREND/PAGE_SIZE)	; the page after the image's last

EDIT:
				stx		PATH_ARGS
				sty		PATH_ARGS+1
				ldy		#0
				atEnd
				beq		:noargs
				usage	MSGUSAGE
				rts
:noargs
				bit		io::RD80VID
				bmi		:eighty
				ldy		#MSG80-MESSAGES
				jmp		FAIL
:eighty
				binDir	PATH
				bcc		:bin
				lda		#prodos::ERR_NOPATH
				rts
:bin
				ldy		#0
:name
				lda		IMAGENAME,y
				inx
				sta		PATH,x
				iny
				cpy		#.len(IMAGE_NAME)
				bcc		:name
				stx		PATH
				jsr		LOADAUX
				bcc		:loaded
				rts
:loaded
				jsr		FILLBUFFER
				bcc		:savezp
				jmp		FAIL
:savezp
				ldx		#EDIT_ZP_SIZE-1
:save
				lda		EDIT_ZP,x
				sta		ZPSAVE,x
				dex
				bpl		:save
				lda		io::RD80STORE
				sta		STORE80
				lda		io::RDALTCHAR
				sta		ALTCHAR

				lda		SINKSTORE+1
				sta		EDIT_ZP			; the editor takes the listing end as its initial GAPLO
				lda		SINKSTORE+2
				sta		EDIT_ZP+1
				lda		#<editor::EDITOR
				ldx		#>editor::EDITOR
				jsr		AUXENTERADDR

				ldx		#EDIT_ZP_SIZE-1
:restore
				lda		ZPSAVE,x
				sta		EDIT_ZP,x
				dex
				bpl		:restore
				sta		io::STORE80ON
				bit		STORE80
				bmi		:altchar
				sta		io::STORE80OFF
:altchar
				sta		io::ALTCHARON
				bit		ALTCHAR
				bmi		:home
				sta		io::ALTCHAROFF
:home
				jsr		sys::HOME
				lda		#0
				rts

/**
 * Lists the loaded program into the beginning of the aux buffer. An inactive BASIC leaves the buffer empty.
 * @out C - Set on failure, with Y the diagnostic offset.
 */
FILLBUFFER:
				stz		SINKSTORE+1		; BUF_START is page-aligned
				lda		#>editor::BUF_START
				sta		SINKSTORE+2
				stz		OVERFLOW
				lda		#<LISTSINK
				ldx		#>LISTSINK
				dispatch	Service::ListForEdit
				bcs		:checkbasic
				cmp		#EditListing::NeedPrompt
				beq		:busy
				lda		OVERFLOW
				bne		:big
:ready
				clc
				rts
:checkbasic
				ldy		#WorkspaceField::Banks
				dispatch	Service::Workspace	; older BASIC registers Workspace but not ListForEdit
				bcs		:ready
				ldy		#MSGUPDATE-MESSAGES
				sec
				rts
:busy
				ldy		#MSGPROMPT-MESSAGES
				sec
				rts
:big
				ldy		#MSGBIG-MESSAGES
				sec
				rts

/**
 * Appends a raw character to the aux buffer. The operand of SINKSTORE is the write pointer.
 * @in A - The character, with bit 7 set.
 * @out C - Set when a character does not fit.
 */
LISTSINK:
				pha
				lda		SINKSTORE+2
				cmp		#>editor::BUF_END
				bcs		SINKFULL
				pla
				and		#editor::ASCII_MASK
				sta		io::RAMWRTON
SINKSTORE:
				sta		editor::BUF_START
				sta		io::RAMWRTOFF
				inc		SINKSTORE+1
				bne		:done
				inc		SINKSTORE+2
:done
				clc
				rts
SINKFULL:
				pla
				sta		OVERFLOW
				sec
				rts

/**
 * Loads BIN/EDIT.AUX, whose path is in PATH, at its address in aux RAM: ProDOS reads it a page at a time in the shell's
 * scratch buffer, which is copied to aux. The file must be the image this command was built with: AUX_PAGES pages.
 * @out C - Clear on success; set on failure, with A the ProDOS error, or 0 when the failure has been printed.
 */
LOADAUX:
				prodos::OPEN	OPENPARMS
				bcs		:done
				lda		OPENPARMS.refNum
				sta		READPARMS.refNum
				sta		CLOSEPARMS.refNum
				lda		CMD_SCRATCH
				sta		READPARMS.buffer
				lda		CMD_SCRATCH+1
				sta		READPARMS.buffer+1
				stz		DEST
				lda		#>AUX_START
				sta		DEST+1
:page
				prodos::READ	READPARMS
				bcs		:end
				lda		DEST+1
				cmp		#AUX_END_PAGE
				bcs		:mismatch		; more pages than the image
				php
				sei
				ldy		#0
				sta		io::RAMWRTON
:copy
				lda		(CMD_SCRATCH),y
				sta		(DEST),y
				iny
				bne		:copy
				sta		io::RAMWRTOFF
				plp
				inc		DEST+1
				lda		READPARMS.transferred+1
				bne		:page			; a whole page: there may be more
:check
				lda		DEST+1
				cmp		#AUX_END_PAGE
				clc
				beq		:close
:mismatch
				ldy		#MSGIMAGE-MESSAGES
				jsr		PRINT
				lda		#0
				sec
				bra		:close
:end
				cmp		#prodos::EOF_ERROR
				beq		:check
				sec
:close
				php						; the result must survive CLOSE
				pha
				prodos::CLOSE	CLOSEPARMS
				pla
				plp
:done
				rts

/**
 * Prints a message, records the failure for SHELL and returns from the command.
 * @in Y - The message's offset in MESSAGES.
 * @out A - 0: the failure is printed.
 */
FAIL:
				jsr		PRINT
				dispatch	KernelService::MarkCommandFailed
				lda		#0
				rts

/**
 * Prints a message of MESSAGES and a CR.
 * @in Y - Its offset in MESSAGES.
 * @out A,Y - Clobbered.
 */
PRINT:
				lda		MESSAGES,y
				beq		:end
				ora		#HIGHBIT
				jsr		sys::COUT
				iny
				bra		PRINT
:end
				jmp		sys::CROUT

MESSAGES:
MSG80:			.cstr	"80 COLUMNS ONLY: COLS 80 FIRST"
MSGIMAGE:		.cstr	"EDIT.AUX DOES NOT MATCH EDIT"
MSGPROMPT:		.cstr	"RUN EDIT FROM THE BASIC PROMPT"
MSGBIG:			.cstr	"PROGRAM TOO BIG TO EDIT"
MSGUPDATE:		.cstr	"UPDATE BASIC AND BASIC.LC, THEN REBOOT"
MSGUSAGE:		.cstr	"EDIT"
IMAGENAME:		.text	IMAGE_NAME

OPENPARMS:		.res	prodos::OpenParams { path: PATH, buffer: IOBUF }
READPARMS:		.res	prodos::ReadParams { request: PAGE_SIZE }
CLOSEPARMS:		.res	prodos::CloseParams
STORE80:		.db		0				; the switches as BIN/EDIT found them (bit 7)
ALTCHAR:		.db		0
OVERFLOW:		.db		0
ZPSAVE:			.res	EDIT_ZP_SIZE
PATH:			.res	prodos::PATHMAX+1

				.end	namespace
