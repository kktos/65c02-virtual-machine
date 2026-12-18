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
				lda		BINPATH
				bne		:prompt
				jsr		SHELLBIN
				bcs		:done
:prompt
				lda		#SHELL_PROMPT
				sta		sys::PROMPT
				jsr		sys::GETLN
				jsr		SHELLEXEC
				lda		SHELLEXIT
				beq		:prompt
:done
				rts

/* Pin the command directory to the volume of the first SHELL invocation. */
SHELLBIN:
				prodos::GET_PREFIX	PREFIXPARMS
				bcc		:prefix
				jsr		FAIL
				sec
				rts
:prefix
				lda		PATHBUF
				beq		:missing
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
				clc
				rts
:missing
				printerror	MSGNOPREFIX
				sec
				rts

SHELLEXEC:
				jsr		NORMALIZE
				beq		:done
				lda		#<SHELLCOMMANDS
				ldy		#>SHELLCOMMANDS
				jsr		FINDCOMMAND
				bcc		SHELLFILE
				jsr		UPPERARGS
				jmp		(SHELLCOMMANDS,x)
:done
				rts

SHELLFILE:
				ldy		BINPATH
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
				stx		SHELLARGS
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
				ldx		SHELLARGS
:count
				lda		sys::IBUF,x
				cmp		#sys::CR
				beq		:invoke
				inx
				bra		:count
:invoke
				txa
				sec
				sbc		SHELLARGS
				ldx		SHELLARGS
				ldy		#>sys::IBUF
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
				say		MSGSHELLHELP
				rts

SHELLCOMMANDS:
				command	"BASIC", SHELLBASIC
				command	"CD", PREFIX
				command	"CAT", CATALOG
				command	"CATALOG", CATALOG
				command	"HELP", SHELLHELP
				command	"QUIT", QUITCMD
				.db		NUL

MSGSHELLHELP:	cline	"BASIC  CD  CAT  HELP  QUIT"
MSGNOPREFIX:	cline	"SET A PRODOS PREFIX BEFORE SHELL"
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
SHELLARGS:		.db		0
