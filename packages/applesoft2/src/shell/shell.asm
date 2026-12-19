/* The ProDOS shell runs at the prompt with BASIC suspended. Its command image
   uses the directory scratch buffer or the overlay below the resident shell. */
				.assert	SHELL_COMMAND_ORG == resident::DIRBUF, "shell command address must match the directory buffer"

SHELL_PROMPT	.equ	'>'
SHELL_LOAD		.equ	1				; BINMODE: a command is a binary file
RELOC_AUXPAGE	.equ	0				; the aux type's page of a relocatable command ($0000): it has no address
				.const	BLOCK_PAGES = prodos::BLOCK_SIZE/PAGE_SIZE
				.assert	BLOCK_PAGES == 2, "the file's pages are its blocks doubled"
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
				stz		RELOCATABLE
				lda		#SHELL_LOAD
				sta		resident::BINMODE
				jsr		resident::FILEINFO
				bcc		:info
				rts
:info

				/* A small command loads at the command area. Any other loads below HIMEMPAGE, the top of the free memory. */
				lda		resident::INFOPARMS.auxType
				beq		:aligned
				errorout	MSGCMDADDR
:aligned
				lda		resident::INFOPARMS.auxType+1
				beq		:relocatable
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
				bcc		:read
				rts

/* A relocatable command goes just below HIMEMPAGE, as many pages as its file has blocks (twice): the file's size is not
   known before it is read. Its table of addresses is then patched (RELOCATE). */
:relocatable
				lda		resident::INFOPARMS.blocksUsed+1
				bne		:toobig

				lda		resident::INFOPARMS.blocksUsed
				asl
				bcs		:toobig

				sta		resident::NUM
				sec
				lda		resident::LOADTOP
				bne		:top

				lda		resident::HIMEMPAGE
:top
				sbc		resident::NUM
				bcc		:toobig

				sta		resident::NUM+1
				stz		resident::NUM
				inc		resident::ADDRSET
				inc		RELOCATABLE
				ldx		resident::LOADBASE
				bne		:low
				ldx		#>resident::BINFIRST
:low
				stx		resident::LOWPAGE
				lda		resident::LOADTOP
				bne		:setcmdlimit

				lda		resident::HIMEMPAGE
				bra		:setcmdlimit
:toobig
				jmp		resident::TOOBIG
:read

				lda		resident::READPARMS.transferred
				.if		VM_MEMORY_MAP
					sta		:region+ADD_REGION_LEN
				.end
				ora		resident::READPARMS.transferred+1
				beq		:empty

				lda		RELOCATABLE
				beq		:placed
				jsr		RELOCATE
				bcs		:badreloc
:placed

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
:badreloc
				errorout	MSGBADRELOC
:empty
				errorout	MSGEMPTYCMD
:done
				rts

/* The command is at DEST (PTR), READPARMS.transferred bytes of it: its header (RELOC_HEADER bytes), its code up to the table's
   offset, then the table of the distances from one high byte of an address to the next, 0 at the end. The page it is at is
   added to each, and DEST becomes the entry. C set if the header is not the one expected or the table is not inside the file. */
RELOCATE:
				lda		(resident::PTR)
				cmp		#RELOC_TRAP
				bne		:bad

				ldy		#RELOC_VERSION_AT
				lda		(resident::PTR),y
				cmp		#RELOC_VERSION
				bne		:bad

				ldy		#RELOC_TABLE_AT+1
				lda		(resident::PTR),y
				cmp		resident::READPARMS.transferred+1
				bcc		:sized
				bne		:bad

				dey
				lda		(resident::PTR),y
				cmp		resident::READPARMS.transferred
				bcs		:bad
:sized
				ldy		#RELOC_TABLE_AT
				clc
				lda		(resident::PTR),y
				adc		resident::PTR
				sta		resident::HELPPTR
				iny
				lda		(resident::PTR),y
				adc		resident::PTR+1
				sta		resident::HELPPTR+1
:next
				lda		(resident::HELPPTR)
				beq		:done

				clc
				adc		resident::PTR
				sta		resident::PTR
				bcc		:patch
				inc		resident::PTR+1
:patch
				lda		(resident::PTR)
				clc
				adc		resident::DEST+1
				sta		(resident::PTR)
				inc		resident::HELPPTR
				bne		:next
				inc		resident::HELPPTR+1
				bra		:next
:done
				clc						; the entry: the header's end (DEST's low byte is 0: no carry)
				lda		resident::DEST
				adc		#RELOC_HEADER
				sta		resident::DEST
				clc
				rts
:bad
				sec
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
SC_CD:			command	"CD", SHELLCD
SC_HELP:		command	"HELP", SHELLHELP
SHELLONLY:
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
MSGBADRELOC:	cline	"BAD RELOCATABLE COMMAND"
MSGNOPREFIX:	cline	"SET A PRODOS PREFIX WITH CD"
MSGEMPTYCMD:	cline	"EMPTY COMMAND FILE"
MSGEXIT:		.cstr	"COMMAND EXIT $"
BINSUFFIX:		.db		... encodeAscii(BIN_NAME)
BINPATH:		.db		0
				.res	BIN_PATH_SIZE
SHELLARGLEN:	.db		0
RELOCATABLE:	.db		0				; the command being loaded is a relocatable one
SHELLEND:
SHELLARGS		.equ	resident::DIRBUF-PAGE_SIZE	; the arguments handed to a command: the page below the command area
				.assert	SHELLEND <= SHELLARGS, "the shell runs into the command arguments"
