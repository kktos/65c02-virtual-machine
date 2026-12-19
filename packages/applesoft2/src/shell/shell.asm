/* The ProDOS shell runs at the prompt with BASIC suspended. Its command image
   uses the directory scratch buffer or the overlay below the resident shell. */
				.assert	SHELL_COMMAND_ORG == resident::DIRBUF, "shell command address must match the directory buffer"

SHELL_PROMPT	.equ	'>'
SHELL_LOAD		.equ	1				; BINMODE: a command is a binary file
				.const	BIN_NAME = "/BIN/"
BIN_PATH_SIZE	.equ	1+prodos::NAME_LEN+.len(BIN_NAME)
				.if		VM_MEMORY_MAP
MAP_COMMAND			.equ	resident::PENDLEN-prodos::NAME_LEN-1
				.end

SHELL:
				jsr		SHELLINIT
:prompt
				.if		VM_MEMORY_MAP
					jsr		MARKHIMEM	; back to the free memory's top once a command has returned
				.end
				lda		#SHELL_PROMPT
				sta		sys::PROMPT
				jsr		sys::GETLN
				jsr		SHELLEXEC
				bra		:prompt

SHELLCD:
				jsr		resident::PREFIX
				bit		resident::HSTATE
				bpl		SHELLINIT
				rts

/* Pin BIN to the first volume available to the shell. A missing prefix only blocks disk commands. */
SHELLINIT:
				lda		BINPATH
				bne		:done
				prodos::GET_PREFIX	resident::PREFIXPARMS
				bcs		:done
				lda		resident::PATHBUF
				beq		:done
				ldy		#0
:volume
				iny
				lda		resident::PATHBUF,y
				sta		BINPATH,y
				cpy		resident::PATHBUF
				beq		:suffix
				cpy		#1
				beq		:volume
				cmp		#'/' & resident::ASCII_MASK
				bne		:volume
:suffix
				ldx		#0
				lda		BINPATH,y
				cmp		#'/' & resident::ASCII_MASK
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
				jsr		resident::NORMALIZE
				beq		:done
				jsr		FINDSHELL
				bcc		SHELLFILE
				bra		SHELLDISPATCH
:done
				rts

FINDSHELL:
				lda		#<SHELLCOMMANDS
				ldy		#>SHELLCOMMANDS
				jmp		resident::FINDCOMMAND

SHELLDISPATCH:
				jsr		resident::UPPERARGS
				jmp		(SHELLCOMMANDS,x)

SHELLFILE:
				ldy		BINPATH
				bne		:base
				errorout	MSGNOPREFIX
:base
				lda		BINPATH,y
				sta		resident::PATHBUF,y
				dey
				bne		:base
				ldy		BINPATH
				ldx		resident::LS
:name
				lda		sys::IBUF,x
				cmp		#resident::SPACE
				beq		:args
				cmp		#sys::CR
				beq		:args
				cmp		#'/'
				beq		:badname
				jsr		resident::UPPER
				and		#resident::ASCII_MASK
				iny
				sta		resident::PATHBUF,y
				inx
				txa
				sec
				sbc		resident::LS
				cmp		#prodos::NAME_LEN+1
				bcc		:name
:badname
				errorout	resident::MSGSYNTAX
:args
				sty		resident::PATHBUF
				jsr		resident::SPACES
				/* ProDOS can overwrite IBUF, so the arguments wait in their own page. */
				ldy		#0
:copyargs
				lda		sys::IBUF,x
				sta		SHELLARGS,y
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
					lda		resident::PATHBUF,y
					sta		MAP_COMMAND,x
					inx
					cpy		resident::PATHBUF
					bcc		:mapname
					stz		MAP_COMMAND,x
				.end
				stz		resident::ADDRSET
				lda		#SHELL_LOAD
				sta		resident::BINMODE
				jsr		resident::FILEINFO
				bcc		:info
				rts
:info

				/* A small command loads at the command area. Any other loads below HIMEMPAGE, the top of the free memory. */
				lda		resident::INFOPARMS.auxType
				bne		:badcmdaddr

				lda		resident::INFOPARMS.auxType+1
				cmp		#>SHELL_COMMAND_ORG
				beq		:smallcmd

				ldx		#>resident::BINFIRST
				stx		resident::LOWPAGE
				lda		resident::HIMEMPAGE
				bra		:setcmdlimit
:smallcmd
				sta		resident::LOWPAGE
				lda		#>resident::IOBUF
:setcmdlimit
				sta		resident::LIMITPAGE
				jsr		resident::READFILE
				bcs		:done

				lda		resident::READPARMS.transferred
				.if		VM_MEMORY_MAP
					sta		:region+ADD_REGION_LEN
				.end
				ora		resident::READPARMS.transferred+1
				beq		:empty

				.if		VM_MEMORY_MAP
					lda		resident::DEST+1
					sta		:region+ADD_REGION_ADDR+1
					lda		resident::READPARMS.transferred+1
					sta		:region+ADD_REGION_LEN+1
:region
					addMemRegion	MAP_COMMAND, 0, 0, VM_MAIN_BANK
				.end

				/* The command takes the memory it loaded in, until it returns. */
				lda		resident::HIMEMPAGE
				pha
				lda		resident::DEST+1
				cmp		resident::HIMEMPAGE
				bcs		:callcmd
				sta		resident::HIMEMPAGE
:callcmd
				.if		VM_MEMORY_MAP
					jsr		MARKHIMEM
				.end
				lda		SHELLARGLEN
				ldx		#<SHELLARGS
				ldy		#>SHELLARGS
				jsr		resident::BINCALL
				plx
				stx		resident::HIMEMPAGE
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
				jmp		resident::PRINTERRORCODE
:badcmdaddr
				errorout	MSGCMDADDR
:empty
				errorout	MSGEMPTYCMD
:done
				rts

SHELLHELP:
				lda		#<MSGSHELLHELP
				ldy		#>MSGSHELLHELP
				jmp		resident::HELPFROM

/* The program's DOS hook can call the commands before SHELLONLY. */
SHELLCOMMANDS:
SC_BLOAD:		command	"BLOAD", resident::BLOAD
SC_BRUN:		command	"BRUN", resident::BRUN
SC_PRNUM:		command	"PR#", resident::PRNUM
SC_PREFIX:		command	"PREFIX", SHELLCD
SHELLONLY:
SC_CD:			command	"CD", SHELLCD
SC_HELP:		command	"HELP", SHELLHELP
SC_QUIT:
				.if		VM_MEMORY_MAP
					command	"QUIT", stub::QUITCMD
				.else
					command	"QUIT", resident::QUITCMD
				.end
SHELLCOMMANDS_END:
				.db		resident::NUL

MSGSHELLHELP:	helpentry	SC_BLOAD-SHELLCOMMANDS, ' "PATH"[,A ADDR]'
				helpentry	SC_BRUN-SHELLCOMMANDS, ' "PATH"[,A ADDR]'
				helpentry	SC_CD-SHELLCOMMANDS, " [PATH]"
				helpentry	SC_PREFIX-SHELLCOMMANDS, " [PATH]"
				helpentry	SC_PRNUM-SHELLCOMMANDS, " SLOT"
				helpentry	SC_HELP-SHELLCOMMANDS, ""
				helpentry	SC_QUIT-SHELLCOMMANDS, ""
				helpentry	SHELLCOMMANDS_END-SHELLCOMMANDS, ""

MSGCMDADDR:		cline	"BAD COMMAND ADDRESS"
MSGNOPREFIX:	cline	"SET A PRODOS PREFIX WITH CD"
MSGEMPTYCMD:	cline	"EMPTY COMMAND FILE"
MSGEXIT:		.cstr	"COMMAND EXIT $"
BINSUFFIX:		.db		... encodeAscii(BIN_NAME)
BINPATH:		.db		0
				.res	BIN_PATH_SIZE
SHELLARGLEN:	.db		0
SHELLEND:
SHELLARGS		.equ	resident::DIRBUF-PAGE_SIZE	; the arguments handed to a command: the page below the command area
				.assert	SHELLEND <= SHELLARGS, "the shell runs into the command arguments"
