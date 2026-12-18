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
				command	"CD", SHELLCD
				command	"CAT", CATALOG
				command	"CATALOG", CATALOG
				command	"HELP", SHELLHELP
				command	"QUIT", QUITCMD
				.db		NUL

MSGSHELLHELP:	cline	"BASIC  CD  CAT  HELP  QUIT"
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
SHELLARGS:		.db		0
