/* The ProDOS shell runs at the prompt with BASIC suspended. Its command image
   borrows the directory/VAL scratch buffer after the file has been closed. */
				.include	"../shell/abi.asm"
				.assert	SHELL_COMMAND_ORG == DIRBUF, "shell command address must match the directory buffer"

SHELL_PROMPT	.equ	'>'
SHELL_LOAD		.equ	$80
				.const	BIN_NAME = "/BIN/"
BIN_PATH_SIZE	.equ	1+prodos::NAME_LEN+.len(BIN_NAME)

SHELL:
				stz		SHELLEXIT
				jsr		SHELLINIT
:prompt
				lda		#SHELL_PROMPT
				sta		sys::PROMPT
				jsr		sys::GETLN
				jsr		SHELLEXEC
				lda		SHELLEXIT
				beq		:prompt
				rts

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
				stz		ADDRSET
				lda		#SHELL_LOAD
				sta		BINMODE
				lda		#>DIRBUF
				sta		LOWPAGE
				lda		#>IOBUF
				sta		LIMITPAGE
				jsr		LOADFILE
				bcs		:done
				lda		READPARMS.transferred
				ora		READPARMS.transferred+1
				beq		:empty
				lda		SHELLARGLEN
				ldx		#<ESTK
				ldy		#>ESTK
				jsr		DIRBUF
				cld
				io::useROM
				cmp		#0
				beq		:done
				pha
				printerror	MSGEXIT
				pla
				jsr		sys::PRBYTE
				jmp		sys::CROUT
:empty
				errorout	MSGEMPTYCMD
:done
				rts

SHELLBASIC:
				inc		SHELLEXIT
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
SC_BASIC:		command	"BASIC", SHELLBASIC
SC_CD:			command	"CD", SHELLCD
SC_HELP:		command	"HELP", SHELLHELP
SC_QUIT:		command	"QUIT", QUITCMD
SHELLCOMMANDS_END:
				.db		NUL

MSGSHELLHELP:	helpentry	SC_BASIC-SHELLCOMMANDS, ""
				helpentry	SC_BLOAD-SHELLCOMMANDS, ' "PATH"[,A ADDR]'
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
MSGCMDADDR:		cline	"COMMAND MUST LOAD AT ${.hex(DIRBUF)}"
MSGEMPTYCMD:	cline	"EMPTY COMMAND FILE"
MSGEXIT:		.cstr	"COMMAND EXIT $"
BINSUFFIX:
				.for	ch of .split(BIN_NAME, "")
					.db		ch & ASCII_MASK
				.end
BINPATH:		.db		0
				.res	BIN_PATH_SIZE
SHELLEXIT:		.db		0
SHELLARGLEN:	.db		0
