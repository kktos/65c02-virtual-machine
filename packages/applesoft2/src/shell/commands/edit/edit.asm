/*
 * BIN/EDIT accepts an optional AS2 pathname. It checks the 80-column display, loads BIN/EDIT.AUX and fills the
 * aux text buffer. It tells the editor where a save goes (SAVETARGET), saves the editor's zero page and enters aux
 * through the stub (AUXENTERADDR). Back from it, it restores the zero page and the display switches, clears the
 * screen, and tells BASIC when the editor saved (Service::ProgramChanged).
 * A = argument length, X/Y = its address.
 */
				.segment	EDIT
				.namespace	edit

IOBUF			.equ	SHELL_COMMAND_ORG+prodos::BLOCK_SIZE	; the ProDOS buffer shared by shell commands
DEST			.equ	CMD_PTR			; the aux page or the program address
AUX_STACK_TOP	.equ	PAGE_SIZE-1
				.const	IMAGE_NAME = "EDIT.AUX"
				.const	AUX_START = .segment("EDITAUX").start
				.const	AUX_END_PAGE = .ceil(editor::EDITOREND/PAGE_SIZE)	; the page after the image's last

EDIT:
				stx		PATH_ARGS
				sty		PATH_ARGS+1
				ldy		#0
				atEnd
				beq		:noargs
				cmp		#'"'
				php						; remember whether the pathname began with a quote
				readPath	PathMode::Single | PathMode::Upper, PROGRAM_PATH
				bcs		:badpath
				cpx		#0
				beq		:badpath
				plp
				bne		:tail
				cmp		#'"'|HIGHBIT
				bne		:usage
				iny
:tail
				atEnd
				beq		:display
				bra		:usage
:badpath
				plp
:usage
				usage	MSGUSAGE
				rts
:noargs
				stz		PROGRAM_PATH
:display
				bit		io::RD80VID
				bmi		:eighty
				ldy		#MSG80-MESSAGES
				jmp		FAIL
:eighty
				stz		RUNTIME_READY
				ldx		#KernelComponent::BasicRuntime
				dispatch	KernelService::GetComponent
				bcs		:runtime
				cmp		#BASIC_RUNTIME_VERSION
				bne		:runtime
				inc		RUNTIME_READY
:runtime
				lda		PROGRAM_PATH
				beq		:aux
				lda		RUNTIME_READY
				bne		:checksession
				ldy		#MSGRUNTIME-MESSAGES
				jmp		FAIL
:checksession
				ldy		#WorkspaceField::Banks
				dispatch	Service::Workspace
				bcs		:aux
				ldy		#MSGEXIT-MESSAGES
				jmp		FAIL
:aux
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
				lda		io::RD80STORE
				sta		STORE80
				lda		io::RDALTCHAR
				sta		ALTCHAR
				lda		#PREVIEW_PENDING
				sta		PREVIEWROW
				jsr		FILLBUFFER
				bcc		:savezp
				bit		PREVIEWROW
				bmi		:diagnostic
				pha
				phy
				jsr		RESTOREDISPLAY
				ply
				pla
:diagnostic
				cmp		#0
				beq		:fail
				rts						; return a ProDOS error to the shell
:fail
				jmp		FAIL
:savezp
				.if		VM_MEMORY_MAP
					addMemRegion	MAP_IMAGE, AUX_START, editor::EDITOREND-AUX_START, VM_AUX_BANK
					addMemRegion	MAP_BUFFER, editor::BUF_START, editor::BUF_END-editor::BUF_START, VM_AUX_BANK
				.end
				jsr		SAVETARGET
				ldx		#EDIT_ZP_SIZE-1
:save
				lda		EDIT_ZP,x
				sta		ZPSAVE,x
				dex
				bpl		:save

				lda		SINKSTORE+1
				sta		EDIT_ZP			; the editor takes the listing end as its initial GAPLO
				lda		SINKSTORE+2
				sta		EDIT_ZP+1
				lda		#<editor::EDITOR
				ldx		#>editor::EDITOR
				jsr		AUXENTERADDR
				sta		SAVED

				.if		VM_MEMORY_MAP
					delRegion	MAP_IMAGE
					delRegion	MAP_BUFFER
				.end
				ldx		#EDIT_ZP_SIZE-1
:restore
				lda		ZPSAVE,x
				sta		EDIT_ZP,x
				dex
				bpl		:restore
				jsr		RESTOREDISPLAY
				bit		SAVED
				bpl		:done
				lda		TARGET
				ldx		TARGET+1
				ldy		#ProgramChange::Commit
				dispatch	Service::ProgramChanged
:done
				lda		#0
				rts

/**
 * Tells the editor where its save writes the program: over BASIC's, when EDIT opens it from the BASIC prompt, its
 * end below the variable banks and clear of all live MAIN reservations. Elsewhere (a named file,
 * the `>` prompt) the save is off.
 * @out TARGET - The program's address.
 * @out A,X,Y - Clobbered.
 */
SAVETARGET:
				lda		PROGRAM_PATH
				bne		:done
				lda		RUNTIME_READY
				beq		:done
				ldy		#ProgramChange::Where
				dispatch	Service::ProgramChanged
				bcs		:done
				sta		TARGET
				stx		TARGET+1
				jsr		SAVELIMIT
				bcs		:done
				lda		TARGET
				ldx		TARGET+1
				php
				sei
				sta		io::RAMWRTON
				sta		compiler::BASE
				stx		compiler::BASE+1
				stz		compiler::LIMIT
				sty		compiler::LIMIT+1
				lda		#editor::FLAG_ON
				sta		editor::CANSAVE
				sta		io::RAMWRTOFF
				plp
:done
				rts

/**
 * Clips the compiler's output at the first occupied MAIN page, including EDIT itself.
 * The AUX editor makes no allocation or release calls before returning to MAIN.
 * @in TARGET - First output byte.
 * @in Y - BASIC's exclusive upper page.
 * @out Y - Exclusive upper page, at most TARGET's page if the start is occupied.
 * @out C - Set if the reservation table is unavailable.
 * @out A,X,CMD_PTR - Clobbered.
 */
SAVELIMIT:
				sty		CEILING
				lda		CMD_PTR
				sta		SAVE_HANDLE
				lda		CMD_PTR+1
				sta		SAVE_HANDLE+1
				memoryService	MemoryOp::GetRegions
				bcs		:done
				sta		CMD_PTR
				stx		CMD_PTR+1
				tya
				tax
:slot
				ldy		#MemoryRegion.Space
				lda		(CMD_PTR),y
				cmp		#MemorySpace::Main
				bne		:next
				lda		SAVE_HANDLE
				ora		SAVE_HANDLE+1
				beq		:check
				ldy		#MemoryRegion.Handle
				lda		(CMD_PTR),y
				cmp		SAVE_HANDLE
				bne		:check
				iny
				lda		(CMD_PTR),y
				cmp		SAVE_HANDLE+1
				beq		:next
:check
				ldy		#MemoryRegion.FirstPage
				lda		(CMD_PTR),y
				cmp		CEILING
				bcs		:next
				cmp		TARGET+1
				bcs		:clip
				lda		TARGET+1
				sec
				sbc		(CMD_PTR),y
				ldy		#MemoryRegion.PageCount
				cmp		(CMD_PTR),y
				bcs		:next
				lda		TARGET+1
:clip
				sta		CEILING
:next
				clc
				lda		CMD_PTR
				adc		#.size(MemoryRegion)
				sta		CMD_PTR
				bcc		:advance
				inc		CMD_PTR+1
:advance
				dex
				bne		:slot
				ldy		CEILING
				clc
:done
				rts

CEILING:		.db		0
SAVE_HANDLE:	.dw		0

/** Restores the display after the loading view or the editor. */
RESTOREDISPLAY:
				sta		io::PAGE2OFF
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
				jmp		sys::HOME

/**
 * Lists the named or currently loaded program into the aux buffer.
 * @out C - Set on failure, with a ProDOS error in A or zero and the diagnostic offset in Y.
 */
FILLBUFFER:
				stz		SINKSTORE+1		; BUF_START is page-aligned
				lda		#>editor::BUF_START
				sta		SINKSTORE+2
				stz		OVERFLOW
				lda		PROGRAM_PATH
				beq		:current
				jsr		LOADNAMED
				bcs		:done
				jsr		SHOWLOADING
				jsr		LISTNAMED
				beq		:ready
				cmp		#BasicRuntimeError::OutputFull
				beq		:big
				bra		:update
:current
				lda		RUNTIME_READY
				beq		:checkbasic
				lda		#<LISTSINK
				ldx		#>LISTSINK
				dispatch	Service::ListForEdit
				bcs		:checkbasic
				cmp		#EditListing::NeedPrompt
				beq		:busy
:overflow
				lda		OVERFLOW
				bne		:big
:ready
				clc
:done
				rts
:checkbasic
				ldy		#WorkspaceField::Banks
				dispatch	Service::Workspace	; an active BASIC without a compatible lister needs an upgrade
				bcs		:ready
:update
				ldy		#MSGUPDATE-MESSAGES
				bra		:diagnostic
:busy
				ldy		#MSGPROMPT-MESSAGES
				bra		:diagnostic
:big
				ldy		#MSGBIG-MESSAGES
:diagnostic
				lda		#0
				sec
				rts

IMAGE:			.res	ImageRequest { Path: PROGRAM_PATH, Types: AS2_TYPES, First: AS2_FIRST, Limit: AS2_LIMIT }
AS2_TYPES:		as2FileTypes

/**
 * Loads and validates a named AS2 image while EDIT owns the shell.
 * @out C - Set on failure, with a ProDOS error in A or zero and the diagnostic offset in Y.
 */
LOADNAMED:
				lda		#<IMAGE
				ldx		#>IMAGE
				ldy		#ImageOp::Temporary
				dispatch	KernelService::LoadImage
				bcc		:loaded
				cpx		#LoadErrorSource::ProDOS
				beq		:done
				ldy		#MSGBIG-MESSAGES
				cmp		#LoadError::TooLarge
				beq		:diagnostic
				bra		:invalid
:loaded
				jsr		VALIDATE_AS2
				bcc		:done			; validation leaves the image address in DEST
:invalid
				ldy		#MSGINVALID-MESSAGES
:diagnostic
				lda		#0
				sec
:done
				rts

				.include	"../../../includes/basic.image.validate.asm"

/**
 * Runs the installed lister with the program at DEST and the editor's sink.
 * The shell is at its prompt, so the aux stack is available.
 * @out A,Z - Zero on success, otherwise a BasicRuntimeError.
 */
LISTNAMED:
				lda		DEST
				sta		LISTPARAMS.Program
				lda		DEST+1
				sta		LISTPARAMS.Program+1
				php
				sei
				tsx
				stx		MAIN_STACK
				io::useAuxZPLC
				ldx		#AUX_STACK_TOP	; leave room for the ROM's FOUT buffer at the bottom
				txs
				bit		io::LC1READ
				basicRuntimeCall	BasicRuntimeCall::ListText, LISTPARAMS
				io::useROM
				io::useMainZPLC
				ldx		MAIN_STACK
				txs
				plp
				cmp		#0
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
				bit		PREVIEWROW
				bvs		:stored
				jsr		PREVIEWCHAR
:stored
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

				.end	namespace
				.include	"preview.asm"
				.namespace	edit

OPENPARMS:		.res	prodos::OpenParams { path: PATH, buffer: IOBUF }
READPARMS:		.res	prodos::ReadParams { request: PAGE_SIZE }
CLOSEPARMS:		.res	prodos::CloseParams
LISTPARAMS:		.res	BasicListTextParams { Sink: LISTSINK }
STORE80:		.db		0				; the switches as BIN/EDIT found them (bit 7)
ALTCHAR:		.db		0
OVERFLOW:		.db		0
RUNTIME_READY:	.db		0
SAVED:			.db		0				; bit 7: the editor saved the program
TARGET:			.dw		0				; where it saved it
ZPSAVE:			.res	EDIT_ZP_SIZE
MAIN_STACK:		.db		0
PATH:			.res	prodos::PATHMAX+1
PROGRAM_PATH:	.res	prodos::PATHMAX+1

MESSAGES:
MSG80:			.cstr	"80 COLUMNS ONLY: COLS 80 FIRST"
MSGIMAGE:		.cstr	"EDIT.AUX DOES NOT MATCH EDIT"
MSGPROMPT:		.cstr	"RUN EDIT FROM THE BASIC PROMPT"
MSGBIG:			.cstr	"PROGRAM TOO BIG TO EDIT"
MSGUPDATE:		.cstr	"UPDATE BASIC AND BASIC.LC, THEN REBOOT"
MSGRUNTIME:		.cstr	"RUN BASIC ONCE BEFORE EDITING A FILE"
MSGEXIT:		.cstr	"EXIT BASIC BEFORE EDITING A FILE"
MSGINVALID:		.cstr	"NOT AN AS2 PROGRAM"
MSGUSAGE:		.cstr	"EDIT [PATH]"
IMAGENAME:		.text	IMAGE_NAME
				.if		VM_MEMORY_MAP
MAP_IMAGE:			.cstr	"Asoft2 EDIT.AUX"
MAP_BUFFER:			.cstr	"Asoft2 EDIT Buffer"
				.end

				.end	namespace
