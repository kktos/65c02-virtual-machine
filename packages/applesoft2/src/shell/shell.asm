				.include	"../includes/shell.intf.asm"
				.include	"includes/aliases.defs.asm"

				.segment	SHELL
				.namespace	shell

/* The ProDOS shell runs at the prompt with BASIC suspended. Its command image
   uses the directory scratch buffer or the overlay below the resident shell. */
				.assert	SHELL_COMMAND_ORG == resident::DIRBUF, "shell command address must match the directory buffer"

SHELL_PROMPT	.equ	'>'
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
				jsr		PREFIX
				bit		resident::LOADMODE	; from a program (LM_STRICT): BIN stays where it was
				bpl		SHELLINIT
				rts

/* Pin BIN to the first volume available to the shell. A missing prefix only blocks disk commands. */
SHELLINIT:
				lda		BINPATH
				bne		:done
				prodos::GET_PREFIX	PREFIXPARMS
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

SHELLALIAS:
				stz		ALIASSTATE		; reload on the next lookup, including after a failed edit
				ldx		#0
				jsr		resident::SPACES
				stx		resident::LS
				lda		#1
				bra		LOADCOMMAND
SHELLFILE:
				lda		#0
LOADCOMMAND:
				sta		ALIASMODE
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
				cmp		#resident::QUOTE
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
				jsr		resident::FILEINFO
				bcc		:info
				rts
:info

				lda		resident::INFOPARMS.auxType
				beq		:aligned
				errorout	MSGCMDADDR
:aligned
				ldx		#>resident::BINFIRST
				lda		resident::HIMEMPAGE
				bit		resident::LOADMODE
				bmi		:basicbounds	; strict
				ldy		ALIASMODE		; (LDY keeps V)
				beq		:bounds
				bvc		:bounds			; ALIAS uses the limits when they are valid
:basicbounds
				ldx		resident::LOADBASE
				lda		resident::LOADTOP
:bounds
				stx		resident::LOWPAGE
				sta		resident::LIMITPAGE

				lda		resident::INFOPARMS.auxType+1
				beq		:relocatable
				cmp		#>SHELL_COMMAND_ORG
				beq		:smallcmd
				bit		resident::LOADMODE
				bpl		:readfile

				cmp		resident::LOWPAGE
				bcc		:badcmdaddr
				cmp		resident::LIMITPAGE
				bcc		:readfile
:badcmdaddr
				errorout	MSGCMDADDR
:smallcmd								; the command buffer is outside live BASIC memory
				sta		resident::LOWPAGE
				lda		#>resident::IOBUF
				sta		resident::LIMITPAGE
:readfile
				lda		resident::INFOPARMS.auxType+1
				bra		:image

/* A relocatable command goes just below the load limit, reserving two pages per ProDOS block. */
:relocatable
				lda		resident::INFOPARMS.blocksUsed+1
				bne		:toobig

				lda		resident::INFOPARMS.blocksUsed
				beq		:toobig
				asl
				bcs		:toobig

				sta		resident::NUM
				sec
				lda		resident::LIMITPAGE
				sbc		resident::NUM
				bcc		:toobig
				cmp		resident::LOWPAGE
				bcc		:toobig

				inc		RELOCATABLE
:image
				cmp		resident::LOWPAGE
				bcc		:outside
				cmp		resident::LIMITPAGE
				bcs		:outside
				sta		resident::DEST+1
				sta		resident::READPARMS.buffer+1
				stz		resident::DEST
				stz		resident::READPARMS.buffer
				inc		stub::CURRENT_OWNER
				beq		:overflow
				jsr		READIMAGE
				bcc		:read
				jmp		stub::ENDCOMMAND
:overflow
				dec		stub::CURRENT_OWNER
:outside
				jmp		resident::BADADDR
:toobig
				jmp		resident::TOOBIG
:read
				lda		resident::READPARMS.transferred
				.if		VM_MEMORY_MAP
					sta		:region+ADD_REGION_LEN
				.end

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
				lda		CMD_HIMEM
				pha
				lda		resident::HIMEMPAGE
				sta		CMD_HIMEM
				pha
				lda		resident::DEST+1
				cmp		resident::HIMEMPAGE
				bcs		:callcmd
				sta		resident::HIMEMPAGE
:callcmd
				.if		VM_MEMORY_MAP
					jsr		MARKHIMEM
				.end
				jsr		resident::CALLDISKCOMMAND
				jsr		stub::ENDCOMMAND
				tay						; preserve the command's status while unwinding the memory limits
				plx
				stx		resident::HIMEMPAGE
				pla
				sta		CMD_HIMEM
				tya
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
				jsr		stub::ENDCOMMAND
				errorout	MSGBADRELOC
:done
				rts

/**
 * Size and reserve the open image before the first write.
 * @out C - Set after reporting a load error.
 */
READIMAGE:
				prodos::OPEN	resident::OPENPARMS
				bcs		:fail
				lda		resident::OPENPARMS.refNum
				sta		EOFINFO.refNum
				sta		resident::READPARMS.refNum
				sta		resident::CLOSEPARMS.refNum
				prodos::GET_EOF	EOFINFO
				bcs		:closeFail
				lda		EOFINFO.high
				bne		:large
				lda		EOFINFO.length
				sta		resident::READPARMS.request
				ora		EOFINFO.length+1
				beq		:empty
				/* Round EOF up to pages. Carry adds one for a partial page. */
				lda		EOFINFO.length
				cmp		#1
				lda		EOFINFO.length+1
				sta		resident::READPARMS.request+1
				adc		resident::DEST+1
				bcs		:large
				cmp		resident::LIMITPAGE
				beq		:claim
				bcs		:large
				ldx		RELOCATABLE
				beq		:claim
				lda		resident::LIMITPAGE
:claim
				jsr		memory::CLAIM_COMMAND
				bcs		:large
				jsr		stub::READFILEDATA
				jsr		CLOSEIMAGE
				bcs		:fail
				lda		resident::READERR
				bne		:fail
				ldx		#1
:check
				lda		resident::READPARMS.transferred,x
				cmp		resident::READPARMS.request,x
				bne		:short
				lda		resident::DEST,x
				sta		resident::PTR,x
				dex
				bpl		:check
				clc
				rts
:short
				lda		#prodos::EOF_ERROR
				bra		:fail
:closeFail
				pha
				jsr		CLOSEIMAGE
				pla
:fail
				jmp		resident::LOADFAIL
:large
				jsr		CLOSEIMAGE
				jmp		resident::TOOBIG
:empty
				jsr		CLOSEIMAGE
				lda		#<MSGEMPTYCMD
				ldx		#>MSGEMPTYCMD
				jmp		resident::LOADMSG

/** Close the command file on success or rollback. */
CLOSEIMAGE:
				prodos::CLOSE	resident::CLOSEPARMS
				rts
EOFINFO:		.res	prodos::EofParams

/* The page-aligned command at DEST (also PTR) has a header, code, and a zero-terminated table of fixup distances.
   Validate the whole table before adding the load page to any fixup. Return C set on failure, or DEST at the entry. */
RELOCATE:
				jsr		stub::RELOCBOUNDS
				bcs		:bad
				ldx		#1				; first pass validates, second pass patches
:pass
				stz		resident::PTR
				lda		resident::DEST+1
				sta		resident::PTR+1
				lda		resident::NUM
				sta		resident::HELPPTR
				lda		resident::NUM+1
				sta		resident::HELPPTR+1
				lda		#RELOC_HEADER
				sta		resident::LS	; the first distance must skip the header
:next
				lda		resident::HELPPTR
				cmp		resident::READPARMS.transferred
				lda		resident::HELPPTR+1
				sbc		resident::READPARMS.request+1
				bcs		:bad

				lda		(resident::HELPPTR)
				beq		:done
				cmp		#RELOC_MAX_STEP+1
				bcs		:bad
				cmp		resident::LS
				bcc		:bad
				stz		resident::LS
				clc
				adc		resident::PTR
				sta		resident::PTR
				bcc		:target
				inc		resident::PTR+1
:target
				cmp		resident::NUM
				lda		resident::PTR+1
				sbc		resident::NUM+1
				bcs		:bad

				cpx		#0
				bne		:advance
				lda		(resident::PTR)
				clc
				adc		resident::DEST+1
				sta		(resident::PTR)
:advance
				inc		resident::HELPPTR
				bne		:next
				inc		resident::HELPPTR+1
				bra		:next
:done
				dex
				bpl		:pass
				lda		#RELOC_HEADER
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
SC_PRNUM:		command	"PR#", PRNUM
SC_PREFIX:		command	"PREFIX", SHELLCD
SC_CD:			command	"CD", SHELLCD
SC_CLS:			command	"CLS", sys::HOME
SC_HOME:		command	"HOME", sys::HOME
SC_HELP:		command	"HELP", SHELLHELP
SC_ALIAS:		command	"ALIAS", SHELLALIAS

SHELLONLY:
SC_QUIT:
				.if		VM_MEMORY_MAP
					command	"QUIT", stub::QUITCMD
				.else
					command	"QUIT", QUITCMD
				.end
SHELLCOMMANDS_END:
				.db		resident::NUL

MSGSHELLHELP:	helpentry	SC_CD-SHELLCOMMANDS, " [PATH]"
				helpentry	SC_PREFIX-SHELLCOMMANDS, " [PATH]"
				helpentry	SC_PRNUM-SHELLCOMMANDS, " SLOT"
				helpentry	SC_CLS-SHELLCOMMANDS, ""
				helpentry	SC_HOME-SHELLCOMMANDS, ""
				helpentry	SC_HELP-SHELLCOMMANDS, ""
				helpentry	SC_ALIAS-SHELLCOMMANDS, " [NAME[=COMMAND] | -D NAME]"
				helpentry	SC_QUIT-SHELLCOMMANDS, ""
				helpentry	SHELLCOMMANDS_END-SHELLCOMMANDS, ""

				.segment	RESIDENT
MSGCMDADDR:		cline	"BAD COMMAND ADDRESS"
MSGBADRELOC:	cline	"BAD RELOCATABLE COMMAND"
				.segment	SHELL
MSGNOPREFIX:	cline	"SET A PRODOS PREFIX WITH CD"
MSGEMPTYCMD:	cline	"EMPTY COMMAND FILE"
MSGEXIT:		.cstr	"COMMAND EXIT $"
BINSUFFIX:		.db		... encodeAscii(BIN_NAME)
BINPATH:		.db		0
				.res	BIN_PATH_SIZE
SHELLARGLEN:	.db		0
RELOCATABLE:	.db		0				; the command being loaded is a relocatable one
/* Form the absolute path on the same volume as BIN. */
ALIASPATH:
				lda		BINPATH
				beq		:done
				sec
				sbc		#.len(BIN_NAME)-1
				tay
:volume
				lda		BINPATH,y
				sta		resident::PATHBUF,y
				dey
				bne		:volume
				lda		BINPATH
				sec
				sbc		#.len(BIN_NAME)-1
				tay
				ldx		#0
:name
				iny
				lda		ALIASNAME,x
				sta		resident::PATHBUF,y
				inx
				cpx		#.len(aliasfile::NAME)
				bne		:name
				sty		resident::PATHBUF
:done
				rts

/* Copy the expansion code onto the directory scratch pages. Never touch the aux stack. */
EXPANDALIAS:
				lda		BINPATH
				beq		:skip
				lda		ALIASSTATE
				cmp		#aliasfile::EMPTY
				beq		:skip
				php
				sei
				io::useAuxZPLC
				io::useLCBank2
				ldx		#0
:copy
				lda		aliasfile::OVERLAY,x
				sta		resident::DIRBUF,x
				lda		aliasfile::OVERLAY+PAGE_SIZE,x
				sta		resident::DIRBUF+PAGE_SIZE,x
				inx
				bne		:copy
				io::useROM
				io::useMainZPLC
				plp
				jmp		aliases::EXPAND
:skip
				clc
				rts

ALIASNAME:		.db		... encodeAscii(aliasfile::NAME)
ALIASSTATE:		.db		aliasfile::COLD
ALIASMODE:		.db		0

				.if		VM_MEMORY_MAP
HIMEM_MARK_PAGE		.equ	ADD_REGION_ADDR+1	; the marker's page: the address' high byte

/* HIMEM on the memory map: a marker (size 0) at HIMEMPAGE, moved each time it is set again. Keeps X and Y. */
MARKHIMEM:
					lda		resident::HIMEMPAGE
					sta		:mark+HIMEM_MARK_PAGE
:mark
					addMemRegion	MAP_HIMEM
					rts
MAP_HIMEM:			.cstr	"HIMEM"
				.end

/* PR# slot at offset Y in IBUF: output to the card in that slot (0 is the screen). */
PRNUM:
				lda		#<sys::IBUF
				sta		PATH_ARGS
				lda		#>sys::IBUF
				sta		PATH_ARGS+1
				jsr		READ_INT
				bcs		:bad
				cmp		#0
				bne		:bad
				cpx		#resident::SLOT_MAX+1
				bcs		:bad
				jsr		AT_END
				beq		:ok
:bad
				errorout	resident::MSGSYNTAX
:ok
				txa
				jsr		sys::OUTPORT
				lda		resident::HOOKSTATE
				bpl		:end
				jmp		resident::HOOKON	; from a program: the hook stays, what it passes on is the new output
:end
				rts

/* PREFIX [path] */
PREFIX:
				ldx		resident::LS
				jsr		resident::GETPATH
				beq		:show
				cmp		#1
				bne		:set
				lda		resident::PATHBUF+1
				cmp		#'/' & resident::ASCII_MASK
				bne		:set
				/* Expand a lone slash to the volume in the current prefix. */
				prodos::GET_PREFIX	PREFIXPARMS
				bcs		:fail
				ldx		#1				; skip the leading slash
:volume
				cpx		resident::PATHBUF
				bcs		:missing
				inx
				lda		resident::PATHBUF,x
				cmp		#'/' & resident::ASCII_MASK
				bne		:volume
				dex
				stx		resident::PATHBUF
:set
				prodos::SET_PREFIX	PATHPARMS
				bcc		:ok
:fail
				jmp		resident::FAIL
:missing
				lda		#prodos::ERR_NOPATH
				bra		:fail
:ok
				rts
:show
				prodos::GET_PREFIX	PREFIXPARMS
				bcs		:fail
				lda		resident::HOOKSTATE
				bmi		:pend			; from a program: not shown, the next INPUT gets it (as BASIC.SYSTEM does)
				ldy		#0
:char
				cpy		resident::PATHBUF
				beq		:end
				iny
				lda		resident::PATHBUF,y
				ora		#HIGHBIT
				jsr		sys::COUT
				bra		:char
:end
				jmp		sys::CROUT
:pend
				ldy		#0
:keep
				cpy		resident::PATHBUF
				beq		:kept
				iny
				lda		resident::PATHBUF,y
				sta		resident::PENDBUF-1,y
				bra		:keep
:kept
				sty		resident::PENDLEN
				rts

QUITCMD:
				prodos::QUIT	QUITPARMS
				brk						; (QUIT does not return)

PATHPARMS:		.res	prodos::PathParams { path: resident::PATHBUF }
PREFIXPARMS:	.res	prodos::PathParams { path: resident::PATHBUF }
QUITPARMS:		.res	prodos::QuitParams

				.include	"args.asm"

SHELLEND:
SHELLARGS		.equ	.segment("RESIDENT").start-PAGE_SIZE	; the arguments handed to a command: the page between the shell and the kernel
				.assert	SHELLEND <= SHELLARGS, "the shell runs into the command arguments"
				.end	namespace

				.include	"execute.asm"
