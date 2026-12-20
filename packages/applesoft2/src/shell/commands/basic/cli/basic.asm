/* The disk-loaded command prompt for compiled BASIC programs.
   The runtime calls into this image while the BASIC command is active. */

				.include	"../../../../includes/resident.macros.asm"

				.namespace	resident
				.include	"../../../../system/resident/defs.asm"
				.end	namespace

				.namespace	basic

BASICENTRY:
				lda		resident::HIMEMPAGE
				sta		WORKSPACE_PAGE
				jsr		REGISTERBASICSERVICES
				bcc		:registered

				lda		#BasicError::ServiceBusy
				jsr		errors::REPORT_BASIC
				bra		LEAVE

:registered

				lda		#<HOOK
				sta		resident::HOOKVEC
				lda		#>HOOK
				sta		resident::HOOKVEC+1

				stz		BASICEXIT
				/* A fresh session: forget the program a previous BASIC left (the workspace outlives the command). */
				stz		resident::LOADED
				stz		resident::READY
				stz		resident::HSTATE
				lda		#resident::LM_STRICT
				trb		resident::LOADMODE
				stz		resident::CHAIN

				/* The command's arguments are the first line, as if typed at the prompt: BASIC RUN DEMO. */
				ldy		relocator::ENTRY_ARG_LEN
				lda		#sys::CR
				sta		sys::IBUF,y
				cpy		#0
				beq		LOOP
				lda		relocator::ENTRY_ARG_PTR
				sta		PATH_ARGS
				lda		relocator::ENTRY_ARG_PTR+1
				sta		PATH_ARGS+1
:args
				dey
				lda		(PATH_ARGS),y
				sta		sys::IBUF,y
				tya
				bne		:args
				jsr		EXEC
				lda		BASICEXIT
				bne		LEAVE
LOOP:
				lda		#resident::PROMPT_CH
				sta		sys::PROMPT
				jsr		sys::GETLN
				jsr		EXEC
				lda		BASICEXIT
				beq		LOOP
LEAVE:
				.if		VM_MEMORY_MAP
					delRegion	MAP_WORKSPACE
					delRegion	MAP_EXPR_STACK
					delRegion	MAP_CTRL_STACK
				.end

				lda		#0
				rts
ROMGET:
				lda		(SA),y
				rts

				.include	"register-services.asm"

/* Service::Workspace handler. Y selects a pointer's address, returned in A/X with carry clear. */
GETWORKSPACEADDR:
				cpy		#.size(WorkspaceField)
				bcs		:done
				tya
				beq		:banks
				lda		:fields-1,y
				ldx		#0
:done
				rts
:banks
				lda		#BANKS_VARS_BASE_OFFSET
				ldx		WORKSPACE_PAGE
				rts
:fields
				.db		HDR, INTB, STRB, ARRB
				.assert	.pc-:fields == .size(WorkspaceField)-1

WORKSPACE_PAGE:	.db		0

LEAVEBASIC:
				inc		BASICEXIT
				/* ALIAS can run at the shell after BASIC returns. */
SETLOADBOUNDS:
				lda		resident::HIMEMPAGE
				sta		resident::LOADTOP
				lda		#>resident::LIMIT			; a loaded program without initialized variables ends here or below
				sta		resident::LOADBASE
				lda		#resident::LM_BOUNDED
				tsb		resident::LOADMODE
				lda		resident::READY
				beq		:done
				php
				sei
				ldx		#1
				io::useAuxZPLC
				bra		LOADBOUNDS
:done
				rts

/* Round the free range inward to whole pages with aux zero page selected.
   Protect the loaded program even if LOMEM puts the variables below it.
   X is nonzero when returning to the main stack from SETLOADBOUNDS. */
LOADBOUNDS:
				lda		FRETOP+1
				sta		resident::LOADTOP
				lda		STREND
				cmp		#1
				lda		STREND+1
				adc		#0
				sta		resident::LOADBASE
				ldy		#FastHeader.End
				lda		(HDR),y
				cmp		#1
				iny
				lda		(HDR),y
				adc		#0
				cmp		resident::LOADBASE
				bcc		:bounded
				sta		resident::LOADBASE
:bounded
				cpx		#0
				beq		:done
				io::useMainZPLC
				plp
:done
				rts

/* The line in IBUF (ended by CR) as a command: from the prompt, or from a program (HOOK, through CALLMAIN) */
EXEC:
				stz		ALIASTRIED
:dispatch
				jsr		parser::NORMALIZE
				beq		:empty

				bit		resident::LOADMODE
				bmi		:dos
:basic
				jsr		parser::MATCH
				bcc		:unknown
				bit		resident::LOADMODE
				bpl		:args
				cpy		#BASICONLY-COMMANDS
				bcs		:restricted
:args
				jsr		parser::UPPER_ARGS
				ldy		parser::ARG_OFFSET
				jmp		(COMMANDS,x)
:dos
				jsr		shell::FINDSHELL
				bcc		:basic

				cpy		#shell::SHELLONLY-shell::SHELLCOMMANDS
				bcs		:restricted

				jmp		shell::SHELLDISPATCH
:restricted
				lda		#BasicError::Restricted
				jmp		errors::REPORT_BASIC
:unknown
				bit		resident::LOADMODE
				bmi		:disk
				lda		#BasicError::Syntax
				jmp		errors::REPORT_BASIC
:disk
				lda		ALIASTRIED
				bne		:file
				inc		ALIASTRIED
				jsr		shell::EXPANDALIAS
				bcc		:dispatch		; use the same command restrictions after expansion
				rts
:file
				jmp		shell::SHELLFILE
:empty
				rts

HELP:
				ldx		#0
:entry
				ldy		MSGHELP,x
				lda		COMMANDS,y
				beq		:done
:name
				bpl		:last
				jsr		sys::COUT
				iny
				lda		COMMANDS,y
				bra		:name
:last
				ora		#HIGHBIT
				jsr		sys::COUT
:suffix
				inx
				lda		MSGHELP,x
				bpl		:eol
				jsr		sys::COUT
				bra		:suffix
:eol
				jsr		sys::CROUT
				bra		:entry
:done
				rts

/* SHELL command: move the command tail to the start of IBUF, then use the
   same dispatch and memory limits as the output hook. */
SHELLCOMMAND:
				ldx		parser::ARG_OFFSET
				jsr		parser::SKIP_SPACES
				cmp		#sys::CR
				bne		:command
				lda		#BasicError::Syntax
				jmp		errors::REPORT_BASIC
:command
				ldy		#0
:copy
				lda		sys::IBUF,x
				sta		sys::IBUF,y
				cmp		#sys::CR
				beq		:run
				inx
				iny
				bra		:copy
:run
				jsr		SETLOADBOUNDS
				lda		#resident::LM_STRICT
				tsb		resident::LOADMODE
				jsr		EXEC
				lda		#resident::LM_STRICT
				trb		resident::LOADMODE
				rts

				.include	"load.asm"
				.include	"hook.asm"
				.include	"run.asm"
				.include	"list.asm"
				.include	"parser.asm"
				.include	"basic.data.asm"
				.include	"service-table.asm"

				.end	namespace
