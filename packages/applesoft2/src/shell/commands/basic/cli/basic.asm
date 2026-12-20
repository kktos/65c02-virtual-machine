/* The disk-loaded command prompt for compiled BASIC programs.
   The runtime calls into this image while the BASIC command is active. */

				.namespace	resident

				.include	"../../../../includes/resident.macros.asm"
				.include	"../../../../system/resident/defs.asm"

BASICENTRY:
				lda		HIMEMPAGE
				sta		WORKSPACE_PAGE
				jsr		REGISTERBASICSERVICES
				bcc		:registered

				lda		#<MSGSERVICEBUSY
				ldx		#>MSGSERVICEBUSY
				jsr		ERRMSG
				bra		LEAVE

:registered

				lda		#<HOOK
				sta		HOOKVEC
				lda		#>HOOK
				sta		HOOKVEC+1

				stz		BASICEXIT
				/* A fresh session: forget the program a previous BASIC left (the workspace outlives the command). */
				stz		LOADED
				stz		READY
				stz		HSTATE
				lda		#LM_STRICT
				trb		LOADMODE
				stz		CHAIN

				/* The command's arguments are the first line, as if typed at the prompt: BASIC RUN DEMO. */
				ldy		#0
:args
				lda		shell::SHELLARGS,y
				sta		sys::IBUF,y
				cmp		#sys::CR
				beq		:argsread
				iny
				bne		:args
:argsread
				lda		sys::IBUF
				cmp		#sys::CR
				beq		LOOP

				jsr		EXEC
				lda		BASICEXIT
				bne		LEAVE
LOOP:
				lda		#PROMPT_CH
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

REGISTERBASICSERVICES:
				cld
				lda		#<BASIC_SERVICES
				sta		NUM
				lda		#>BASIC_SERVICES
				sta		NUM+1
				ldy		#0
:next
				lda		NUM
				ldx		NUM+1
				jsr		REGISTERSERVICEADDR
				bcs		:done
				iny
				cpy		#.size(Service)
				beq		:success
				clc
				lda		NUM
				adc		#.size(ServiceDescriptor)
				sta		NUM
				bcc		:next
				inc		NUM+1
				bra		:next
:success
				clc
:done
				rts

ROMGET:
				lda		(SA),y
				rts

MSGSERVICEBUSY:	cline	"SERVICE SLOT ALREADY IN USE"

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
				lda		HIMEMPAGE
				sta		LOADTOP
				lda		#>LIMIT			; a loaded program without initialized variables ends here or below
				sta		LOADBASE
				lda		#LM_BOUNDED
				tsb		LOADMODE
				lda		READY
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
				sta		LOADTOP
				lda		STREND
				cmp		#1
				lda		STREND+1
				adc		#0
				sta		LOADBASE
				ldy		#FastHeader.End
				lda		(HDR),y
				cmp		#1
				iny
				lda		(HDR),y
				adc		#0
				cmp		LOADBASE
				bcc		:bounded
				sta		LOADBASE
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
				jsr		NORMALIZE
				beq		:empty

				bit		LOADMODE
				bmi		:dos
:basic
				lda		#<COMMANDS
				ldy		#>COMMANDS
				jsr		FINDCOMMAND
				bcc		:unknown
				bit		LOADMODE
				bpl		:args
				cpy		#BASICONLY-COMMANDS
				bcs		:restricted
:args
				jsr		UPPERARGS
				jmp		(COMMANDS,x)
:dos
				jsr		shell::FINDSHELL
				bcc		:basic

				cpy		#shell::SHELLONLY-shell::SHELLCOMMANDS
				bcs		:restricted

				jmp		shell::SHELLDISPATCH
:restricted
				errorout	MSGNOTHERE
:unknown
				bit		LOADMODE
				bmi		:disk
				errorout	MSGSYNTAX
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
				lda		#<MSGHELP
				ldy		#>MSGHELP
				jmp		HELPFROM

/* SHELL command: move the command tail to the start of IBUF, then use the
   same dispatch and memory limits as the output hook. */
SHELLCOMMAND:
				ldx		LS
				jsr		SPACES
				cmp		#sys::CR
				bne		:command
				errorout	MSGSYNTAX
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
				lda		#LM_STRICT
				tsb		LOADMODE
				jsr		EXEC
				lda		#LM_STRICT
				trb		LOADMODE
				rts

/* LOAD "path": a fast-form program into memory, at its own address (the one RUN and LIST use after it) */
LOAD:
				jsr		GETPATH
				bne		LOADNAMED

				errorout	MSGSYNTAX

LOADNAMED:								; PATHBUF is set, C set on failure
				stz		ADDRSET
				stz		BINMODE
				lda		#>sys::PROGSTART
				sta		LOWPAGE
				lda		#>LIMIT
				sta		LIMITPAGE
				jsr		LOADFILE
				bcs		:out

				lda		(PTR)
				cmp		#MAGIC0
				bne		:notprog

				ldy		#FastHeader.Version
				lda		(PTR),y
				cmp		#MAGIC1
				bne		:notprog

				lda		DEST			; the program's address, for RUN and LIST
				sta		LOADAT
				lda		DEST+1
				sta		LOADAT+1
				stz		READY
				lda		#1
				sta		LOADED
				clc
:out
				rts
:notprog
				printerror	MSGNOTPROG
				sec
				rts

/* The output hook while a program runs (CSW points here): what is printed goes to ORIGCSW, except a CTRL-D and what follows it up
   to the CR: that is a command, run by EXEC in the main world (CALLMAIN). Called from the runtime's world, so: absolute
   variables only (the zero page is the aux one), X and Y kept. */
HOOK:
				sta		HOOKA
				lda		HSTATE
				bne		:busy

				lda		HOOKA
				and		#ASCII_MASK
				cmp		#CTRL_D
				beq		:begin
:pass
				lda		HOOKA
				jsr		:out
				pha
				lda		sys::CSW		; the output routine may point CSW elsewhere: PR#n's first character goes to $Cn00, which sets CSW to $Cn07
				cmp		#<HOOK			; (as DOS does, it is taken as the new output and the hook comes back)
				bne		:moved

				lda		sys::CSW+1
				cmp		#>HOOK
				beq		:same
:moved
				lda		sys::CSW
				sta		ORIGCSW
				lda		sys::CSW+1
				sta		ORIGCSW+1
				lda		#<HOOK
				sta		sys::CSW
				lda		#>HOOK
				sta		sys::CSW+1
:same
				pla
				rts

:out
				jmp		(ORIGCSW)		; (returns to :pass)

:begin
				lda		#HS_COLLECT
				sta		HSTATE
				stz		CMDLEN
				lda		HOOKA
				rts

:busy									; (the flags are still HSTATE's)
				bmi		:pass
				lda		HOOKA
				ora		#HIGHBIT
				cmp		#sys::CR
				beq		:run

				ldx		CMDLEN
				cpx		#CMDMAX
				bcs		:taken

				cmp		#LOWER_A
				bcc		:store

				cmp		#LOWER_Z+1
				bcs		:store

				and		#CASE_MASK
:store
				sta		sys::IBUF,x
				inc		CMDLEN
:taken
				lda		HOOKA
				rts

:run
				phx
				phy
				ldx		CMDLEN
				lda		#sys::CR
				sta		sys::IBUF,x
				lda		#HS_EXEC
				sta		HSTATE
				lda		#LM_STRICT|LM_BOUNDED
				tsb		LOADMODE

				ldx		#0
				jsr		LOADBOUNDS
				lda		#<EXEC
				ldx		#>EXEC
				jsr		CALLMAIN
				stz		HSTATE
				lda		#LM_STRICT
				trb		LOADMODE
				lda		CHAIN
				beq		:resume

				ldx		SP0				; a RUN: the program is gone, the runtime's stack too (as an error does): back to RUN's loop
				txs
				rts

:resume
				ply
				plx
				lda		HOOKA
				rts

/* A/X = a routine of this file, called in the main world (the main zero page and stack, the ROM) from the runtime's, and back:
   LCENTER's way out and in again (stub/stub.asm). The monitor's zero page goes both ways ($20-$39: a PR# changes CSW). */
CALLMAIN:
				sta		CALLVEC
				stx		CALLVEC+1
				tsx
				stx		stub::AUXS
				ldx		#sys::ZP_LEN-1
:save
				lda		sys::ZP_FIRST,x
				sta		stub::ZBUF,x
				dex
				bpl		:save
				io::useROM
				io::useMainZPLC
				ldx		#sys::ZP_LEN-1
:main
				lda		stub::ZBUF,x
				sta		sys::ZP_FIRST,x
				dex
				bpl		:main
				ldx		stub::MAINS
				txs
				jsr		:call
				ldx		#sys::ZP_LEN-1
:back
				lda		sys::ZP_FIRST,x
				sta		stub::ZBUF,x
				dex
				bpl		:back
				io::useAuxZPLC
				ldx		#sys::ZP_LEN-1
:aux
				lda		stub::ZBUF,x
				sta		sys::ZP_FIRST,x
				dex
				bpl		:aux
				ldx		stub::AUXS
				txs
				io::useLCBank1
				rts
:call
				jmp		(CALLVEC)

/* the output as it was, unless the program changed it */
HOOKOFF:
				lda		sys::CSW
				cmp		#<HOOK
				bne		:out

				lda		sys::CSW+1
				cmp		#>HOOK
				bne		:out

				lda		ORIGCSW
				sta		sys::CSW
				lda		ORIGCSW+1
				sta		sys::CSW+1
:out
				rts

/* RUN ["path"]: the program (loaded now from the path, else the one LOAD left) through the runtime.
   Given by a program (a chain), it only loads and flags: HOOK leaves the runtime, and the loop here starts the next one,
   so the runtimes do not nest. */
RUN:
				jsr		GETPATH
				beq		:loaded

				jsr		LOADNAMED
				bcc		:run

				rts						; (LOAD said why)
:loaded
				lda		LOADED
				bne		:run

				errorout	MSGNOPROG
:run
				lda		HSTATE
				bpl		RUNLOADED

				lda		#CH_RUN
				sta		CHAIN
				rts

CONT:
				ldx		LS
				jsr		SPACES
				cmp		#sys::CR
				beq		:check
				errorout	MSGSYNTAX
:check
				lda		READY
				bne		:resume
				errorout	MSGCANTCONT
:resume
				lda		#MODE_CONT
				sta		DIRECT
				bra		RUNMODE

RUNLOADED:
				stz		DIRECT
RUNMODE:
				jsr		RUNLOOP
				jsr		sys::SETTXT		; a program may leave the hi-res on
				lda		sys::CH
				beq		:out
				jsr		sys::CROUT
:out
				rts

RUNLOOP:
				lda		#1
				sta		READY
				jsr		ENTERBASIC
				stz		DIRECT
				lda		CHAIN
				beq		:done
				bra		RUNLOOP
:done
				rts

ENTERBASIC:
				stz		HSTATE
				lda		#LM_STRICT
				trb		LOADMODE
				stz		CHAIN
				jsr		HOOKON
				lda		LOADAT
				ldx		LOADAT+1

				callstub
				jmp		HOOKOFF

/* LIST [first][-|,][last]: the loaded program's lines (the runtime's LIST, through the stub, with the range in DIRECT) */
LIST:
				lda		LOADED
				bne		:loaded
				errorout	MSGNOPROG
:loaded
				ldx		LS
				stz		DIRECT_FIRST	; from the first line, to the last one
				stz		DIRECT_FIRST+1
				lda		#LIST_END_FILL
				sta		DIRECT_LAST
				sta		DIRECT_LAST+1
				jsr		NUMBER			; a number alone is that line
				bcc		:separator

				lda		NUM
				sta		DIRECT_FIRST
				sta		DIRECT_LAST
				lda		NUM+1
				sta		DIRECT_FIRST+1
				sta		DIRECT_LAST+1
				jsr		SPACES
:separator
				cmp		#'-'
				beq		:range

				cmp		#COMMA
				bne		:go
:range
				inx						; to the end, or to the number that follows
				lda		#LIST_END_FILL
				sta		DIRECT_LAST
				sta		DIRECT_LAST+1
				jsr		NUMBER
				bcc		:go

				lda		NUM
				sta		DIRECT_LAST
				lda		NUM+1
				sta		DIRECT_LAST+1
:go
				jsr		SPACES
				cmp		#sys::CR
				beq		:list

				errorout	MSGSYNTAX	; (something else after the range)
:list
				lda		#MODE_LIST
				sta		DIRECT
				callstub	LOADAT
				stz		DIRECT
				jmp		sys::SETTXT

/* RUN is also available to the program's DOS hook for chaining. PR# is the shell's own routine (the hook finds the shell's entry first). */
COMMANDS:
CMD_RUN:		command	"RUN", RUN
CMD_PRNUM:		command	"PR#", shell::PRNUM
BASICONLY:
CMD_LOAD:		command	"LOAD", LOAD
CMD_LIST:		command	"LIST", LIST
CMD_HELP:		command	"HELP", HELP
CMD_SHELL:		command	"SHELL", SHELLCOMMAND
CMD_CONT:		command	"CONT", CONT
CMD_EXIT:		command	"EXIT", LEAVEBASIC
CMD_QUIT:		command	"QUIT", LEAVEBASIC
COMMANDS_END:
				.db		NUL

MSGHELP:		helpentry	CMD_LOAD-COMMANDS, ' "PATH"'
				helpentry	CMD_RUN-COMMANDS, ' ["PATH"]'
				helpentry	CMD_CONT-COMMANDS, ""
				helpentry	CMD_LIST-COMMANDS, " [FIRST-LAST]"
				helpentry	CMD_PRNUM-COMMANDS, " SLOT"
				helpentry	CMD_SHELL-COMMANDS, " COMMAND"
				helpentry	CMD_HELP-COMMANDS, ""
				helpentry	CMD_EXIT-COMMANDS, ""
				helpentry	CMD_QUIT-COMMANDS, ""
				helpentry	COMMANDS_END-COMMANDS, ""

BASICEXIT:		.db		0
ALIASTRIED:		.db		0
MSGCANTCONT:	cline	"CAN'T CONTINUE ERROR"
				.if		VM_MEMORY_MAP {
MAP_WORKSPACE:		.cstr	"BASIC Workspace"
MAP_EXPR_STACK:		.cstr	"BASIC Expr Stack"
MAP_CTRL_STACK:		.cstr	"BASIC Ctrl Stack"
				}

				.include	"service-table.asm"
BASICEND:

				.end	namespace
