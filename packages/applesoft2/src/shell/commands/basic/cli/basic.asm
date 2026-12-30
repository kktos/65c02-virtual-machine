/* The disk-loaded command prompt for compiled BASIC programs.
   The runtime calls into this image while the BASIC command is active. */

				.include	"../../../../includes/resident.macros.asm"

				.namespace	resident
				.include	"../../../../system/resident/defs.asm"
				.end	namespace

				.namespace	basic

BASICENTRY:
				jsr		RegisterBasicServices
				bcc		:registered

				lda		#BasicError::ServiceBusy
				jsr		errors::REPORT_BASIC
				bra		LEAVE

:registered

				lda		stub::CURRENT_OWNER
				sta		PROGRAM_OWNER
				lda		#memory::NO_SLOT
				sta		PROGRAM_SLOT
				lda		#<HOOK
				sta		resident::HOOKVEC
				lda		#>HOOK
				sta		resident::HOOKVEC+1

				stz		BASICEXIT
				/* A fresh session: forget the program a previous BASIC left (the workspace outlives the command). */
				stz		session::LOADED
				stz		session::READY
				stz		resident::HOOKSTATE
				lda		#resident::LM_STRICT
				trb		resident::LOADMODE
				stz		session::CHAIN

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
				lda		#>resident::LIMIT	; a loaded program without initialized variables ends here or below
				sta		resident::LOADBASE
				lda		#resident::LM_BOUNDED
				tsb		resident::LOADMODE
				lda		session::READY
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

/* BASIC's own CLI and the local commands supported by the legacy Ctrl-D hook. */
EXEC:
				jsr		parser::NORMALIZE
				beq		:empty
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
:restricted
				lda		#BasicError::Restricted
				jmp		errors::REPORT_BASIC
:unknown
				bit		resident::LOADMODE
				bmi		FORWARD_LINE
				lda		#BasicError::Syntax
				jmp		errors::REPORT_BASIC
:empty
				rts

FORWARD_LINE:
				lda		#<sys::IBUF
				ldx		#>sys::IBUF
				dispatch	ShellService::Execute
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

/* Send the tail directly to the shell, without reinterpreting it as a BASIC command. */
SHELLCOMMAND:
				ldx		parser::ARG_OFFSET
				jsr		parser::SKIP_SPACES
				cmp		#sys::CR
				bne		:command

				lda		#BasicError::Syntax
				jmp		errors::REPORT_BASIC
:command
				bra		BOUNDED_SHELL

/* EDIT at the BASIC prompt forwards the whole line to the shell. */
EDITCOMMAND:
				ldx		#0
BOUNDED_SHELL:
				phx
				jsr		SETLOADBOUNDS
				lda		#resident::LM_STRICT
				tsb		resident::LOADMODE
				pla
				ldx		#>sys::IBUF
				dispatch	ShellService::Execute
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
