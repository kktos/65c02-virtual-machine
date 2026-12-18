/* The ProDOS shell runs at the prompt with BASIC suspended. Its command image
   uses the directory scratch buffer or the overlay below the resident shell. */
				.include	"../shell/abi.asm"
				.assert	SHELL_COMMAND_ORG == DIRBUF, "shell command address must match the directory buffer"

SHELL_PROMPT	.equ	'>'
SHELL_LOAD		.equ	$80
				.const	BIN_NAME = "/BIN/"
BIN_PATH_SIZE	.equ	1+prodos::NAME_LEN+.len(BIN_NAME)
				.if		VM_MEMORY_MAP
MAP_COMMAND		.equ	WORKSPACE_END
					.assert	MAP_COMMAND+prodos::NAME_LEN+1 <= PENDLEN, "command name runs into pending input"
				.end

SHELL:
				jsr		SHELLINIT
:prompt
				lda		#SHELL_PROMPT
				sta		sys::PROMPT
				jsr		sys::GETLN
				jsr		SHELLEXEC
				bra		:prompt

SHELLCD:
				jsr		PREFIX
				bit		HSTATE
				bpl		SHELLINIT
				rts

/* Pin BIN to the first volume available to the shell. A missing prefix only blocks disk commands. */
SHELLINIT:
				lda		BINPATH
				bne		:done
				prodos::GET_PREFIX	PREFIXPARMS
				bcs		:done
				lda		PATHBUF
				beq		:done
				ldy		#0
:volume
				iny
				lda		PATHBUF,y
				sta		BINPATH,y
				cpy		PATHBUF
				beq		:suffix
				cpy		#1
				beq		:volume
				cmp		#'/' & ASCII_MASK
				bne		:volume
:suffix
				ldx		#0
				lda		BINPATH,y
				cmp		#'/' & ASCII_MASK
				beq		:append
				iny
:append
				lda		BINSUFFIX,x
				sta		BINPATH,y
				inx
				cpx		#.len(BIN_NAME)
				beq		:ready
				iny
				bra		:append
:ready
				sty		BINPATH
:done
				rts

SHELLEXEC:
				jsr		NORMALIZE
				beq		:done
				jsr		FINDSHELL
				bcc		SHELLFILE
				bra		SHELLDISPATCH
:done
				rts

FINDSHELL:
				lda		#<SHELLCOMMANDS
				ldy		#>SHELLCOMMANDS
				jmp		FINDCOMMAND

SHELLDISPATCH:
				jsr		UPPERARGS
				jmp		(SHELLCOMMANDS,x)

SHELLFILE:
				ldy		BINPATH
				bne		:base
				errorout	MSGNOPREFIX
:base
				lda		BINPATH,y
				sta		PATHBUF,y
				dey
				bne		:base
				ldy		BINPATH
				ldx		LS
:name
				lda		sys::IBUF,x
				cmp		#SPACE
				beq		:args
				cmp		#sys::CR
				beq		:args
				cmp		#'/'
				beq		:badname
				jsr		UPPER
				and		#ASCII_MASK
				iny
				sta		PATHBUF,y
				inx
				txa
				sec
				sbc		LS
				cmp		#prodos::NAME_LEN+1
				bcc		:name
:badname
				errorout	MSGSYNTAX
:args
				sty		PATHBUF
				jsr		SPACES
				/* ProDOS can overwrite IBUF. The expression stack is idle at the shell prompt. */
				ldy		#0
:copyargs
				lda		sys::IBUF,x
				sta		ESTK,y
				cmp		#sys::CR
				beq		:load
				inx
				iny
				bra		:copyargs
:load
				sty		SHELLARGLEN
				.if		VM_MEMORY_MAP
					/* Keep the name while BASIC and other commands reuse the pathname buffer. */
					ldy		BINPATH
					ldx		#0
:mapname
					iny
					lda		PATHBUF,y
					sta		MAP_COMMAND,x
					inx
					cpy		PATHBUF
					bcc		:mapname
					stz		MAP_COMMAND,x
				.end
				stz		ADDRSET
				lda		#SHELL_LOAD
				sta		BINMODE
				jsr		LOADFILE
				bcs		:done

				lda		READPARMS.transferred
				.if		VM_MEMORY_MAP
					sta		:region+ADD_REGION_LEN
				.end
				ora		READPARMS.transferred+1
				beq		:empty

				.if		VM_MEMORY_MAP
					/* LOADFILE accepts only page-aligned command addresses. */
					lda		DEST+1
					sta		:region+ADD_REGION_ADDR+1
					lda		READPARMS.transferred+1
					sta		:region+ADD_REGION_LEN+1
:region
					addMemRegion	MAP_COMMAND, 0, 0, VM_MAIN_BANK
				.end

				lda		SHELLARGLEN
				ldx		#<ESTK
				ldy		#>ESTK
				jsr		BINCALL
				cld
				io::useROM
				.if		VM_MEMORY_MAP
					delRegion	MAP_COMMAND
				.end
				cmp		#0
				beq		:done

				pha
				lda		#<MSGEXIT
				ldx		#>MSGEXIT
				jmp		PRINTERRORCODE
:empty
				errorout	MSGEMPTYCMD
:done
				rts

SHELLHELP:
				lda		#<MSGSHELLHELP
				ldy		#>MSGSHELLHELP
				jmp		HELPFROM

/* The program's DOS hook can call the commands before SHELLONLY. */
SHELLCOMMANDS:
SC_BLOAD:		command	"BLOAD", BLOAD
SC_BRUN:		command	"BRUN", BRUN
SC_PRNUM:		command	"PR#", PRNUM
SC_CATALOG:		command	"CATALOG", CATALOG
SC_CAT:			command	"CAT", CATALOG
SC_PREFIX:		command	"PREFIX", SHELLCD
SHELLONLY:
SC_CD:			command	"CD", SHELLCD
SC_HELP:		command	"HELP", SHELLHELP
SC_QUIT:		command	"QUIT", QUITCMD
SHELLCOMMANDS_END:
				.db		NUL

MSGSHELLHELP:	helpentry	SC_BLOAD-SHELLCOMMANDS, ' "PATH"[,A ADDR]'
				helpentry	SC_BRUN-SHELLCOMMANDS, ' "PATH"[,A ADDR]'
				helpentry	SC_CAT-SHELLCOMMANDS, " [PATH]"
				helpentry	SC_CATALOG-SHELLCOMMANDS, " [PATH]"
				helpentry	SC_CD-SHELLCOMMANDS, " [PATH]"
				helpentry	SC_PREFIX-SHELLCOMMANDS, " [PATH]"
				helpentry	SC_PRNUM-SHELLCOMMANDS, " SLOT"
				helpentry	SC_HELP-SHELLCOMMANDS, ""
				helpentry	SC_QUIT-SHELLCOMMANDS, ""
				helpentry	SHELLCOMMANDS_END-SHELLCOMMANDS, ""

MSGNOPREFIX:	cline	"SET A PRODOS PREFIX WITH CD"
MSGCMDADDR:		cline	"COMMAND MUST LOAD AT ${.hex(DIRBUF)} OR ${.hex(BASIC_ORG)}"
MSGEMPTYCMD:	cline	"EMPTY COMMAND FILE"
MSGEXIT:		.cstr	"COMMAND EXIT $"
BINSUFFIX:
				.for	ch of .split(BIN_NAME, "")
					.db		ch & ASCII_MASK
				.end
BINPATH:		.db		0
				.res	BIN_PATH_SIZE
SHELLARGLEN:	.db		0
