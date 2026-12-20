/* Resident command parsing, ProDOS I/O, and shared services for the shell and BIN/BASIC. */
				.namespace	resident

				.include	"../../includes/resident.macros.asm"
IOBUF			.equ	.segment("STUBHELPERS").start-prodos::IOBUF_SIZE	; ProDOS' buffer for the open file: 1K, on a page boundary
				.include	"defs.asm"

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
				inc		CMDFAIL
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

BINCALL:
				jmp		(DEST)

/* the output through HOOK (what it passes on: the output as it is now) */
HOOKON:
				stz		PENDLEN			; (nothing left over from an earlier run)
				lda		sys::CSW
				sta		ORIGCSW
				lda		sys::CSW+1
				sta		ORIGCSW+1
				lda		HOOKVEC
				sta		sys::CSW
				lda		HOOKVEC+1
				sta		sys::CSW+1
				rts

/* Get PATHBUF's file info into INFOPARMS (its aux type is the file's own load address) and check it is a BIN file.
   Return with C clear on success. On failure, print the message and return with C set. */
FILEINFO:
				prodos::GET_FILE_INFO	INFOPARMS
				bcc		:info
				jmp		LOADFAIL
:info
				lda		INFOPARMS.fileType
				cmp		#prodos::FT_BIN
				bne		:notbin
				clc
				rts
:notbin
				jmp		NOTPROG

/* Read PATHBUF's file at its load address, or at NUM when ADDRSET is set, within LOWPAGE through LIMITPAGE-1.
   Return with C clear and PTR = DEST on success. On failure, print the message and return with C set. */
LOADFILE:
				jsr		FILEINFO
				bcc		READFILE
				rts

/* LOADFILE once FILEINFO is done: a caller that checks the file info first sets its own LOWPAGE and LIMITPAGE. */
READFILE:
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
				bcc		BADADDR
				cmp		LIMITPAGE
				bcs		BADADDR
				sec						; what the file may take: up to LIMIT
				lda		#0
				sbc		DEST
				sta		READPARMS.request
				lda		LIMITPAGE
				sbc		DEST+1
				sta		READPARMS.request+1
				prodos::OPEN	OPENPARMS
				bcs		LOADFAIL
				lda		OPENPARMS.refNum
				sta		READPARMS.refNum
				sta		CLOSEPARMS.refNum
				lda		BINMODE
				bne		:readfile
				stz		LOADED			; the read can now overwrite the current program
				stz		READY
:readfile
				jsr		stub::READFILEDATA
				prodos::CLOSE	CLOSEPARMS
				lda		READERR
				beq		:short
				cmp		#prodos::EOF_ERROR
				bne		LOADFAIL
				bra		:loaded			; nothing left to read
:short
    /* ProDOS reports a short read with no error: the end of the file is in what fits when fewer bytes came than asked */
				lda		READPARMS.transferred+1
				cmp		READPARMS.request+1
				bcc		:loaded
				bne		TOOBIG
				lda		READPARMS.transferred
				cmp		READPARMS.request
				bcc		:loaded
				bra		TOOBIG			; the whole request came back: the file goes on
:loaded
				lda		DEST
				sta		PTR
				lda		DEST+1
				sta		PTR+1
				clc
				rts
LOADFAIL:
				jsr		FAIL
				sec
				rts
BADADDR:
				lda		#<MSGBADADDR
				ldx		#>MSGBADADDR
				bra		LOADMSG
NOTPROG:
				lda		BINMODE
				bne		NOTBIN
				lda		#<MSGNOTPROG
				ldx		#>MSGNOTPROG
				bra		LOADMSG
NOTBIN:
				lda		#<MSGNOTBIN
				ldx		#>MSGNOTBIN
				bra		LOADMSG
TOOBIG:
				lda		#<MSGTOOBIG
				ldx		#>MSGTOOBIG
LOADMSG:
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
				cmp		#1
				bne		:set
				lda		PATHBUF+1
				cmp		#'/' & ASCII_MASK
				bne		:set
				/* Expand a lone slash to the volume in the current prefix. */
				prodos::GET_PREFIX	PREFIXPARMS
				bcs		:fail
				ldx		#1				; skip the leading slash
:volume
				cpx		PATHBUF
				bcs		:missing
				inx
				lda		PATHBUF,x
				cmp		#'/' & ASCII_MASK
				bne		:volume
				dex
				stx		PATHBUF
:set
				prodos::SET_PREFIX	PATHPARMS
				bcc		:ok
:fail
				jmp		FAIL
:missing
				lda		#prodos::ERR_NOPATH
				bra		:fail
:ok
				rts
:show
				prodos::GET_PREFIX	PREFIXPARMS
				bcs		:fail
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
CLOSEPARMS:		.res	prodos::CloseParams
PATHPARMS:		.res	prodos::PathParams { path: PATHBUF }
PREFIXPARMS:	.res	prodos::PathParams { path: PATHBUF }

LOADTOP:		.db		0				; from the BASIC hook: the first page a disk command may not take
LOADBASE:		.db		0				; and its lowest allowed page, above the program, variables and arrays
CMDFAIL:		.db		0				; the shell printed an error (SHELL looks at it)
CHAIN:			.db		CH_NONE			; a program's RUN, seen by HOOK and RUN
HSTATE:			.db		HS_IDLE			; the hook's
CMDLEN:			.db		0				; the command taken so far (in IBUF)
HOOKA:			.db		0				; the character being printed
ORIGCSW:		.dw		0				; the output the hook passes to
HOOKVEC:		.dw		0				; BASIC's output hook while its command image is loaded
EXECBASICVEC:	.dw		0				; the immediate compiler in that image
DIRECTBODY:		.dw		0				; bounds of the immediate line's token buffer
DIRECTEND:		.dw		0
CALLVEC:		.dw		0				; the routine CALLMAIN calls
LOADAT:			.dw		0				; the program's address (LOAD)
DEST:			.dw		0				; where the last file went (LOAD, BLOAD)
ADDRSET:		.db		0
BINMODE:		.db		0				; BLOAD's messages
LOWPAGE:		.db		0				; the first page a file may take
HIMEMPAGE:		.db		>SHELL_ORG		; the first page BLOAD and the heap may not take
WORKPAGE:		.db		0				; the workspace page currently bound into BASIC.LC
LIMITPAGE:		.db		0				; the first page beyond the load range
AFTER:			.db		0				; where GETPATH stopped in IBUF
READERR:		.db		0
LOADED:			.db		0				; a program is loaded (at LOADAT)
NUM:			.dw		0				; a number read from the line
TEN:			.dw		0
QUOTED:			.db		0
READY:			.db		0				; variable banks initialized for the current program
LCREADY:		.db		0				; the runtime and the lister are in the aux card (the BASIC command's relocator put them)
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
				beq		:banks
				lda		:fields-1,y
				ldx		#0
:done
				rts
:banks
				lda		#BANKS_VARS_BASE_OFFSET
				ldx		WORKPAGE
				rts
:fields
				.db		HDR, INTB, STRB, ARRB
				.assert	.pc-:fields == .size(WorkspaceField)-1

/* GET_PREFIX writes here, so keep the pathname off the stub's ProDOS-protected pages. */
PATHBUF:		.res	prodos::PATHMAX+1	; length byte and pathname
/* Keep the immediate-mode name table across reloads of BIN/BASIC. */
EMPTY_NAMES:	.db		NAME_END
				.ds		STANDALONE_SLOTS*NAME_ENTRY-1
EMPTY_NAMES_END:	.ds	1
RESIDENTEND:

				.end	namespace
