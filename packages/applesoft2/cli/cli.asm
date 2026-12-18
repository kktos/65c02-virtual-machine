/* Resident command parsing, ProDOS I/O, and shared services for the shell and BIN/BASIC. */
				.namespace	cli

				.assert	.lobyte(BASIC_ORG) == 0, "the BASIC command must be page-aligned"
				.assert	.lobyte(SHELL_ORG) == 0, "the shell must be page-aligned"

				.include	"macros.asm"

/* Scratch memory: pending input in the stub workspace, file and directory buffers below the stub. */
IOBUF			.equ	STUB-prodos::IOBUF_SIZE	; ProDOS' buffer for the open file: 1K, on a page boundary
DIRBUF			.equ	IOBUF-prodos::BLOCK_SIZE	; one directory block, 512 bytes
LIMIT			.equ	$8000			; a program ends below the variable banks

				.assert	.lobyte(LIMIT) == 0, "the program limit must be page-aligned"

BINFIRST		.equ	$0300			; BLOAD: above the zero page, the stack and the input line
SLOT_MAX		.equ	7
DIGIT_0			.equ	'0'
RADIX			.equ	10
NUL				.equ	0
SPACE			.equ	' '
QUOTE			.equ	'"'
COMMA			.equ	','
DOLLAR			.equ	'$'
HEX_DIGITS		.equ	6				; A-F
HEX_A			.equ	10
NIBBLE_BITS		.equ	4
LOWER_A			.equ	'a'
LOWER_Z			.equ	'z'
CTRL_D			.equ	$04				; PRINT CHR$(4);"BLOAD X": the DOS way to give a command from a program
STUBVARS_SIZE	.equ	$100

				.const	PENDMAX = prodos::PATHMAX	; a prefix is a pathname
				.const	PENDLEN = STUBVARS+STUBVARS_SIZE-PENDMAX-1	; the line a command left for the program's next INPUT (BASIC.SYSTEM's PREFIX): its length,
				.assert	WORKSPACE_END <= PENDLEN, "runtime workspace runs into pending input"
PENDBUF			.equ	PENDLEN+1		; and its characters (the runtime's READLINE takes them)
CMDMAX			.equ	$7F				; the longest command taken (what is left over is dropped)

/* the hook's states, chosen so that a LDA HSTATE tells them by its flags alone, no CMP: Z = IDLE, N = EXEC, else COLLECT */
HS_IDLE			.equ	0				; output goes through (Z)
HS_COLLECT		.equ	1				; after a CTRL-D: the command's characters are taken, not printed
HS_EXEC			.equ	$80				; the command runs: its own output goes through (N)

CH_NONE			.equ	0				; CHAIN: a program gave no RUN
CH_RUN			.equ	1				; a program gave RUN: the runtime is left, the program loaded runs next
SP0				.equ	$71				; the runtime's (aux zero page, core/defs.asm): the hardware stack as START found it
CASE_MASK		.equ	$DF				; lower case to upper
ASCII_MASK		.equ	$7F
PROMPT_CH		.equ	$DD				; ']'
PTR				.equ	$06				; main zero page scratch pointer
HELPPTR			.equ	$08				; help offsets and argument suffixes
LS				.equ	$0A				; where the arguments start in IBUF

/* Set the high bit for both dispatch paths. Keep the case for BASIC string literals. */
NORMALIZE:
				ldx		#0
:byte
				lda		sys::IBUF,x
				ora		#HIGHBIT
				sta		sys::IBUF,x
				inx
				cmp		#sys::CR
				bne		:byte
				ldx		#0
				jsr		SPACES
				cmp		#sys::CR
				rts

/* Search the table at A/Y for the name at X. Carry set on a match, with Y at the handler. */
FINDCOMMAND:
				sta		PTR
				sty		PTR+1
				ldy		#0
				stx		LS
:next
				ldx		LS
				lda		(PTR),y
				beq		:miss
:cmp
				lda		sys::IBUF,x
				jsr		UPPER
				eor		(PTR),y
				asl						; C marks the last letter, Z means the ASCII bits match
				bne		:skip
				inx
				iny
				bcc		:cmp

    /* A complete name must end at a space, quote or CR. PR# takes its argument immediately. */
				lda		sys::IBUF,x
				cmp		#sys::CR
				beq		:hit
				cmp		#SPACE
				beq		:hit
				cmp		#QUOTE
				beq		:hit
				dey
				lda		(PTR),y
				iny
				cmp		#'#' & ASCII_MASK
				beq		:hit
:skiphandler
				iny						; skip the handler word
				iny
				bra		:next
:skip
				dey
:tail
				iny
				lda		(PTR),y
				bmi		:tail
				iny
				bra		:skiphandler
:hit
				stx		LS
				sec
				rts
:miss
				clc
				rts

/* Uppercase a built-in's arguments, leaving X at its handler offset. */
UPPERARGS:
:next
				lda		sys::IBUF,x
				cmp		#sys::CR
				beq		:done
				jsr		UPPER
				sta		sys::IBUF,x
				inx
				bra		:next
:done
				tya
				tax
				rts

DONE:									; (a global label: the branches of the routines below use this RTS, as PRINT does)
				rts

UPPER:
				cmp		#LOWER_A
				bcc		DONE
				cmp		#LOWER_Z+1
				bcs		DONE
				and		#CASE_MASK
				rts

/* A/X = an error message. Print its prefix, then fall through to PRINT. */
ERRMSG:
				tay						; COUT preserves Y, as the print loop below relies on
				lda		#'?'
				jsr		sys::COUT
				tya

/* A/X = a COUT message, ended by 0 */
PRINT:
				sta		PTR
				stx		PTR+1
				ldy		#0
:char
				lda		(PTR),y
				beq		DONE
				jsr		sys::COUT
				iny
				bra		:char			; (a message is shorter than 256: no fall-through, so no RTS of its own)

/* PTR already points to the command table that supplied this HELP handler. */
HELPFROM:
				sta		HELPPTR
				sty		HELPPTR+1
				ldx		#0
:next
				txa
				tay
				lda		(HELPPTR),y
				tay
				lda		(PTR),y
				beq		DONE			; the last offset points at the command table's zero
:name
				bpl		:last
				jsr		sys::COUT
				iny
				lda		(PTR),y
				bra		:name
:last
				ora		#HIGHBIT
				jsr		sys::COUT
:suffix
				inx
				txa
				tay
				lda		(HELPPTR),y
				bpl		:eol			; the next name offset ends the COUT suffix
				jsr		sys::COUT
				bra		:suffix
:eol
				jsr		sys::CROUT
				bra		:next

/* the argument of a command (after LS) as a pathname in PATHBUF, its length first: A = the length (0: none) */
GETPATH:
				ldx		LS
				jsr		SPACES
				cmp		#QUOTE
				bne		:start
				inx
:start
				ldy		#0
:copy
				lda		sys::IBUF,x
				cmp		#sys::CR
				beq		:done
				cmp		#QUOTE
				beq		:done
				cmp		#COMMA			; (a pathname has none: BLOAD's ,A follows)
				beq		:done
				cpy		#prodos::PATHMAX
				bcs		:done
				iny
				and		#ASCII_MASK
				sta		PATHBUF,y
				inx
				bra		:copy

:done
				stx		AFTER
				tya						; the trailing spaces off: an empty name first (the loop below ends on DEY's Z)
				beq		:end
:trim
				lda		PATHBUF,y
				cmp		#SPACE & ASCII_MASK
				bne		:end
				dey
				bne		:trim
:end
				sty		PATHBUF
				tya
				rts

/* A = a ProDOS error: its message, or its code */
FAIL:
				cmp		#prodos::ERR_BADPATH
				bne		:nopath
				errorout	MSGBADPATH

:nopath
				cmp		#prodos::ERR_NOPATH
				beq		:notfound

				cmp		#prodos::ERR_NODIR
				bne		:nofile
:notfound
				errorout	MSGNOPATH

:nofile
				cmp		#prodos::ERR_NOFILE
				bne		:code
				errorout	MSGNOFILE

:code
				pha
				lda		#<MSGERROR
				ldx		#>MSGERROR
PRINTERRORCODE:							; A/X = message, error byte on the stack
				jsr		ERRMSG
				pla
				jsr		sys::PRBYTE
				jmp		sys::CROUT

QUITCMD:
				prodos::QUIT	QUITPARMS
				brk						; (QUIT does not return)

/* BLOAD "path"[,A addr]: a binary file into memory, at its own address or at addr (DEST); C set if it failed */
BLOAD:
				jsr		GETPATH
				beq		:syntax
				jsr		GETADDR
				bcs		:out
				lda		#1
				sta		BINMODE
				lda		#>BINFIRST
				sta		LOWPAGE
				lda		HIMEMPAGE		; below the BASIC command (if active) and the resident shell
				sta		LIMITPAGE
				jmp		LOADFILE
:syntax
				printerror	MSGSYNTAX
				sec
:out
				rts

/* BRUN "path"[,A addr]: BLOAD, then a JSR to where it went; what returns finds the ROM mapped again */
BRUN:
				jsr		BLOAD
				bcs		:out
				jsr		BINCALL
				io::useROM
:out
				rts
BINCALL:
				jmp		(DEST)

/* Parse ,A addr at AFTER into NUM and set ADDRSET. On a syntax error, print the message and return with C set. */
GETADDR:
				stz		ADDRSET
				ldx		AFTER
				lda		sys::IBUF,x
				cmp		#QUOTE
				bne		:tail
				inx
:tail
				jsr		SPACES
				cmp		#sys::CR
				beq		:ok				; none
				cmp		#COMMA
				bne		:bad
				jsr		NEXT_NONSPACE
				cmp		#'A'
				bne		:bad
				jsr		NEXT_NONSPACE
				cmp		#'='
				bne		:value
				jsr		NEXT_NONSPACE
:value
				jsr		ADDRNUM
				bcc		:bad
				jsr		SPACES
				cmp		#sys::CR
				bne		:bad
				inc		ADDRSET
:ok
				clc
				rts
:bad
				printerror	MSGSYNTAX
				sec
				rts

/* X = in IBUF: $hex or decimal into NUM, C set; C clear if there is none */
ADDRNUM:
				lda		sys::IBUF,x
				cmp		#DOLLAR
				beq		:hex
				jmp		NUMBER
:hex
				inx
				stz		NUM
				stz		NUM+1
				stz		DIGITS			; the digits seen
:digit
				lda		sys::IBUF,x
				sec
				sbc		#DIGIT_0
				cmp		#RADIX
				bcc		:got
				sbc		#'A'-DIGIT_0	; (C is set)
				bcc		:end
				cmp		#HEX_DIGITS
				bcs		:end
				clc
				adc		#HEX_A
:got
				pha
				ldy		#NIBBLE_BITS
:shift
				asl		NUM
				rol		NUM+1
				dey
				bne		:shift
				pla
				ora		NUM
				sta		NUM
				inc		DIGITS
				inx
				bra		:digit
:end
				lda		DIGITS
				beq		:none
				sec
				rts
:none
				clc
				rts

/* the output through HOOK (what it passes on: the output as it is now) */
HOOKON:
				stz		PENDLEN			; (nothing left over from an earlier run)
				lda		sys::CSW
				sta		ORIGCSW
				lda		sys::CSW+1
				sta		ORIGCSW+1
				lda		#<HOOK
				sta		sys::CSW
				lda		#>HOOK
				sta		sys::CSW+1
				rts

/* Read PATHBUF's file at its load address, or at NUM when ADDRSET is set, within LOWPAGE through LIMITPAGE-1.
   Return with C clear and PTR = DEST on success. On failure, print the message and return with C set. */
LOADFILE:
				prodos::GET_FILE_INFO	INFOPARMS
				bcc		:info
				jmp		:fail
:info
				lda		INFOPARMS.fileType
				cmp		#prodos::FT_BIN
				beq		:isbin
				jmp		:notprog
:isbin
				bit		BINMODE
				bpl		:address
				lda		INFOPARMS.auxType
				bne		:badcmdaddr
				lda		INFOPARMS.auxType+1
				cmp		#>SHELL_COMMAND_ORG
				beq		:smallcmd
				cmp		#>BASIC_ORG
				bne		:badcmdaddr
				sta		LOWPAGE
				lda		#>SHELL_ORG
				bra		:setcmdlimit
:smallcmd
				sta		LOWPAGE
				lda		#>IOBUF
:setcmdlimit
				sta		LIMITPAGE
				bra		:address
:badcmdaddr
				printerror	MSGCMDADDR
				sec
				rts
:address
				lda		ADDRSET
				bne		:given
				ldx		INFOPARMS.auxType	; its own address: the aux type
				lda		INFOPARMS.auxType+1
				bra		:placed
:given
				ldx		NUM
				lda		NUM+1
:placed
				stx		DEST
				sta		DEST+1
				stx		READPARMS.buffer
				sta		READPARMS.buffer+1
				cmp		LOWPAGE
				bcc		:badaddr
				cmp		LIMITPAGE
				bcs		:badaddr
				sec						; what the file may take: up to LIMIT
				lda		#0
				sbc		DEST
				sta		READPARMS.request
				lda		LIMITPAGE
				sbc		DEST+1
				sta		READPARMS.request+1
				prodos::OPEN	OPENPARMS
				bcs		:fail
				lda		OPENPARMS.refNum
				sta		READPARMS.refNum
				sta		CLOSEPARMS.refNum
				lda		BINMODE
				bne		:readfile
				stz		LOADED			; the read can now overwrite the current program
				stz		READY
:readfile
				prodos::READ	READPARMS
				stz		READERR
				bcc		:read
				sta		READERR
:read
				prodos::CLOSE	CLOSEPARMS
				lda		READERR
				beq		:short
				cmp		#prodos::EOF_ERROR
				bne		:fail
				bra		:loaded			; nothing left to read
:short
    /* ProDOS reports a short read with no error: the end of the file is in what fits when fewer bytes came than asked */
				lda		READPARMS.transferred+1
				cmp		READPARMS.request+1
				bcc		:loaded
				bne		:toobig
				lda		READPARMS.transferred
				cmp		READPARMS.request
				bcc		:loaded
				bra		:toobig			; the whole request came back: the file goes on
:loaded
				lda		DEST
				sta		PTR
				lda		DEST+1
				sta		PTR+1
				clc
				rts
:fail
				jsr		FAIL
				sec
				rts
:badaddr
				lda		#<MSGBADADDR
				ldx		#>MSGBADADDR
				bra		:message
:notprog
				lda		BINMODE
				bne		:notbin
				lda		#<MSGNOTPROG
				ldx		#>MSGNOTPROG
				bra		:message
:notbin
				lda		#<MSGNOTBIN
				ldx		#>MSGNOTBIN
				bra		:message
:toobig
				lda		#<MSGTOOBIG
				ldx		#>MSGTOOBIG
:message
				jsr		ERRMSG
				sec
				rts

/* Skip spaces at X in IBUF and return the first non-space character in A. */
NEXT_NONSPACE:
				inx
SPACES:
				lda		sys::IBUF,x
				cmp		#SPACE
				beq		NEXT_NONSPACE
				rts

/* Parse a decimal number at X in IBUF, skipping spaces. Return it in NUM with C set.
   If there is no number, return the first non-space character in A with C clear. */
NUMBER:
				jsr		SPACES
				cmp		#DIGIT_0
				bcc		:none
				cmp		#DIGIT_0+RADIX
				bcs		:none
				stz		NUM
				stz		NUM+1
:digit
				lda		sys::IBUF,x
				sec
				sbc		#DIGIT_0
				cmp		#RADIX
				bcs		:end
				pha
    /* NUM * 10 + digit: (NUM*4 + NUM)*2 */
				lda		NUM+1
				sta		TEN+1
				lda		NUM
				sta		TEN
				asl		NUM
				rol		NUM+1
				asl		NUM
				rol		NUM+1
				clc
				lda		NUM
				adc		TEN
				sta		NUM
				lda		NUM+1
				adc		TEN+1
				sta		NUM+1
				asl		NUM
				rol		NUM+1
				pla
				clc
				adc		NUM
				sta		NUM
				bcc		:next
				inc		NUM+1
:next
				inx
				bra		:digit
:end
				sec
				rts
:none
				clc
				rts

/* PR# slot: the output to the card in that slot (0 is the screen) */
PRNUM:
				ldx		LS
				jsr		SPACES
				sec
				sbc		#DIGIT_0
				cmp		#SLOT_MAX+1
				bcs		:bad			; one digit, 0 to 7, and nothing after it
				ldy		sys::IBUF+1,x
				cpy		#sys::CR
				beq		:ok
				cpy		#SPACE
				beq		:ok
:bad
				errorout	MSGSYNTAX
:ok
				jsr		sys::OUTPORT
				lda		HSTATE
				bpl		:end
				jmp		HOOKON			; from a program: the hook stays, what it passes on is the new output
:end
				rts

/* PREFIX [path] */
PREFIX:
				jsr		GETPATH
				beq		:show
				prodos::SET_PREFIX	PATHPARMS
				bcc		:ok
				jmp		FAIL
:ok
				rts
:show
				prodos::GET_PREFIX	PREFIXPARMS
				bcc		:got
				jmp		FAIL
:got
				lda		HSTATE
				bmi		:pend			; from a program: not shown, the next INPUT gets it (as BASIC.SYSTEM does)
				ldy		#0
:char
				cpy		PATHBUF
				beq		:end
				iny
				lda		PATHBUF,y
				ora		#HIGHBIT
				jsr		sys::COUT
				bra		:char
:end
				jmp		sys::CROUT
:pend
				ldy		#0
:keep
				cpy		PATHBUF
				beq		:kept
				iny
				lda		PATHBUF,y
				sta		PENDBUF-1,y
				bra		:keep
:kept
				sty		PENDLEN
				rts

/* CATALOG [path]: the names in a directory file, a block (512 bytes) at a time */
CATALOG:
				jsr		GETPATH
				bne		:open
				prodos::GET_PREFIX	PREFIXPARMS
				bcc		:prefix
				jmp		FAIL
:prefix
				ldy		PATHBUF			; the prefix ends with a /, which a path to open does not
				beq		:open
				lda		PATHBUF,y
				cmp		#'/' & ASCII_MASK
				bne		:open
				dec		PATHBUF
:open
				prodos::OPEN	OPENPARMS
				bcc		:opened
				jmp		FAIL
:opened
				lda		OPENPARMS.refNum
				sta		CLOSEPARMS.refNum
				sta		DIRPARMS.refNum
				lda		#1
				sta		HEADER
:block
				prodos::READ	DIRPARMS
				bcs		:done
				lda		DIRPARMS.transferred
				ora		DIRPARMS.transferred+1
				beq		:done
				lda		#<(DIRBUF+prodos::FIRST_ENTRY)
				sta		PTR
				lda		#>(DIRBUF+prodos::FIRST_ENTRY)
				sta		PTR+1
				ldx		#prodos::ENTRIES
:entry
				lda		HEADER			; the first entry of the first block is the directory's own header
				beq		:used
				stz		HEADER
				bra		:step
:used
				lda		(PTR)
				and		#prodos::TYPE_MASK
				beq		:step			; deleted
				lda		(PTR)
				and		#prodos::NAME_LEN
				sta		NAMELEN
				ldy		#prodos::NAME_OFFSET
:name
				cpy		NAMELEN
				beq		:last
				bcs		:named
:last
				lda		(PTR),y
				ora		#HIGHBIT
				jsr		sys::COUT
				iny
				bra		:name
:named
				lda		(PTR)
				and		#prodos::TYPE_MASK
				cmp		#prodos::STORAGE_DIR
				bne		:eol
				lda		#'/'
				jsr		sys::COUT
:eol
				jsr		sys::CROUT
:step
				clc
				lda		PTR
				adc		#prodos::ENTRY_SIZE
				sta		PTR
				bcc		:more
				inc		PTR+1
:more
				dex
				bne		:entry
				bra		:block
:done
				prodos::CLOSE	CLOSEPARMS
				rts

MSGSYNTAX:		cline	"SYNTAX ERROR"
MSGBADPATH:		cline	"BAD PATHNAME"
MSGNOPATH:		cline	"PATH NOT FOUND"
MSGNOFILE:		cline	"FILE NOT FOUND"
MSGERROR:		.cstr	"ERROR $"
MSGNOPROG:		cline	"NO PROGRAM"
MSGNOTPROG:		cline	"NOT AN APPLESOFT2 PROGRAM"
MSGNOTHERE:		cline	"NOT FROM A PROGRAM"
MSGNOTBIN:		cline	"NOT A BINARY FILE"
MSGBADADDR:		cline	"LOADS OUTSIDE ${.hex(sys::PROGSTART)}-${.hex(LIMIT-1)}"
MSGTOOBIG:		cline	"PROGRAM TOO BIG"

QUITPARMS:		.res	prodos::QuitParams
INFOPARMS:		.res	prodos::FileInfoParams { path: PATHBUF }
OPENPARMS:		.res	prodos::OpenParams { path: PATHBUF, buffer: IOBUF }
READPARMS:		.res	prodos::ReadParams
DIRPARMS:		.res	prodos::ReadParams { buffer: DIRBUF, request: prodos::BLOCK_SIZE }
CLOSEPARMS:		.res	prodos::CloseParams
PATHPARMS:		.res	prodos::PathParams { path: PATHBUF }
PREFIXPARMS:	.res	prodos::PathParams { path: PATHBUF }

CHAIN:			.db		CH_NONE			; a program's RUN, seen by HOOK and RUN
HSTATE:			.db		HS_IDLE			; the hook's
CMDLEN:			.db		0				; the command taken so far (in IBUF)
HOOKA:			.db		0				; the character being printed
ORIGCSW:		.dw		0				; the output the hook passes to
CALLVEC:		.dw		0				; the routine CALLMAIN calls
LOADAT:			.dw		0				; the program's address (LOAD)
DEST:			.dw		0				; where the last file went (LOAD, BLOAD)
ADDRSET:		.db		0
BINMODE:		.db		0				; BLOAD's messages
LOWPAGE:		.db		0				; the first page a file may take
HIMEMPAGE:		.db		>SHELL_ORG		; the first page BLOAD and the heap may not take: the BASIC command's while it is active
DIGITS:			.db		0				; hex digits read
LIMITPAGE:		.db		0				; the first page beyond the load range
AFTER:			.db		0				; where GETPATH stopped in IBUF
READERR:		.db		0
HEADER:			.db		0
LOADED:			.db		0				; a program is loaded (at LOADAT)
NUM:			.dw		0				; a number read from the line
TEN:			.dw		0
QUOTED:			.db		0
NAMELEN:		.db		0
READY:			.db		0				; variable banks initialized for the current program
/* LIST runs in bank 2 with the aux zero page and stack still active. */
LISTBANK:
				dispatch	Service::List
				rts

LISTSYNTAX:
				io::useLCBank1
				jmp		runtime::E_SYNTAX	; unwinds the stack from the parser

/* CSW can invoke CALLMAIN, which returns with bank 1 selected. Restore bank 2 after output or ROM formatting. */
LISTCOUT:
				jsr		sys::COUT
				io::useLCBank2
				rts

LISTFOUT:
				dispatch	Service::ListFout
				rts

; Public stub service. Y selects a field. A/X holds the address on success, carry is set for an unknown selector.
GETWORKSPACEADDR:
				cpy		#.size(WorkspaceField)
				bcs		:done
				tya
				asl
				tay
				lda		:fields,y
				ldx		:fields+1,y
:done
				rts
:fields
				.dw		BANKSV, HDR, INTB, STRB, ARRB
				.assert	.pc-:fields == 2*.size(WorkspaceField)

/* GET_PREFIX writes here, so keep the pathname off the stub's ProDOS-protected pages. */
PATHBUF:		.res	prodos::PATHMAX+1	; length byte and pathname
				.include	"../stub/dispatch-table.asm"
				.include	"shell.asm"
				.include	"basic.asm"
				.segment	CLI
CLIEND:
				.assert	CLIEND <= ESTK, "the resident shell runs into the expression stack"
				.assert	CSTK+PAGE_SIZE == DIRBUF, "the directory buffer must follow the control stack"

				.end	namespace
