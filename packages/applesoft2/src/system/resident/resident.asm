/* Resident command parsing, ProDOS I/O, and shared services for the shell and BIN/BASIC. */
				.segment	RESIDENT
				.namespace	resident

				.include	"../../includes/resident.macros.asm"
IOBUF			.equ	.segment("STUBHELPERS").start-prodos::IOBUF_SIZE	; ProDOS' buffer for the open file: 1K, on a page boundary
				.include	"defs.asm"

/* The pending input is the last bytes of the stub data page, so the BASIC command imports these two. */
STUBVARS_SIZE	.equ	$100

				.const	PENDMAX = prodos::PATHMAX	; a prefix is a pathname
				.const	PENDLEN = .segment("STUBDATA").start+STUBVARS_SIZE-PENDMAX-1	; the line a command left for the program's next INPUT (BASIC.SYSTEM's PREFIX): its length,
PENDBUF			.equ	PENDLEN+1		; and its characters (the runtime's READLINE takes them)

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

/* Parse a pathname from X in IBUF into PATHBUF. A is the length (0: none). */
GETPATH:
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

/* Publish the scratch pointer for the duration of a shell command. */
CALLDISKCOMMAND:
				lda		CMD_SCRATCH
				pha
				lda		CMD_SCRATCH+1
				pha
				lda		#<resident::DIRBUF
				sta		CMD_SCRATCH
				lda		#>resident::DIRBUF
				sta		CMD_SCRATCH+1
				jsr		stub::CALLCOMMAND
				tay
				pla
				sta		CMD_SCRATCH+1
				pla
				sta		CMD_SCRATCH
				tya
				rts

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
				jsr		CHECK_FILE
				bcc		:done
				jmp		REPORT_LOAD_ERROR
:done
				rts

CHECK_FILE:
				prodos::GET_FILE_INFO	INFOPARMS
				bcs		PRODOS_LOAD_ERROR
				lda		INFOPARMS.fileType
				cmp		#prodos::FT_BIN
				bne		:notbin
				clc
				rts
:notbin
				lda		#LoadError::NotBinary
				bra		KERNEL_LOAD_ERROR

PRODOS_LOAD_ERROR:
				ldx		#LoadErrorSource::ProDOS
				bra		LOAD_ERROR
KERNEL_LOAD_ERROR:
				ldx		#LoadErrorSource::Kernel
LOAD_ERROR:
				sec
				rts

/* Read PATHBUF's file at its load address, or at NUM when ADDRSET is set, within LOWPAGE through LIMITPAGE-1.
   Return with C clear and PTR = DEST on success. On failure, print the message and return with C set. */
LOADFILE:
				jsr		FILEINFO
				bcc		READFILE
				rts

/* LOADFILE once FILEINFO is done: a caller that checks the file info first sets its own LOWPAGE and LIMITPAGE. */
READFILE:
				jsr		READ_FILE_STATUS
				bcc		:done
				jmp		REPORT_LOAD_ERROR
:done
				rts

READ_FILE_STATUS:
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
				bcc		:address
				cmp		LIMITPAGE
				bcs		:address
				sec						; what the file may take: up to LIMIT
				lda		#0
				sbc		DEST
				sta		READPARMS.request
				lda		LIMITPAGE
				sbc		DEST+1
				sta		READPARMS.request+1
				prodos::OPEN	OPENPARMS
				bcs		PRODOS_LOAD_ERROR
				lda		OPENPARMS.refNum
				sta		READPARMS.refNum
				sta		CLOSEPARMS.refNum
				jsr		stub::READFILEDATA
				prodos::CLOSE	CLOSEPARMS
				lda		READERR
				beq		:short
				cmp		#prodos::EOF_ERROR
				bne		PRODOS_LOAD_ERROR
				bra		:loaded			; nothing left to read
:short
    /* ProDOS reports a short read with no error: the end of the file is in what fits when fewer bytes came than asked */
				lda		READPARMS.transferred+1
				cmp		READPARMS.request+1
				bcc		:loaded
				bne		:tooBig
				lda		READPARMS.transferred
				cmp		READPARMS.request
				bcc		:loaded
:tooBig									; the whole request came back: the file goes on
				lda		#LoadError::TooLarge
				jmp		KERNEL_LOAD_ERROR
:address
				lda		#LoadError::AddressOutOfRange
				jmp		KERNEL_LOAD_ERROR
:loaded
				lda		DEST
				sta		PTR
				lda		DEST+1
				sta		PTR+1
				clc
				rts
REPORT_LOAD_ERROR:
				cpx		#LoadErrorSource::ProDOS
				beq		LOADFAIL
				cmp		#LoadError::NotBinary
				beq		NOTBIN
				cmp		#LoadError::AddressOutOfRange
				beq		BADADDR
				bra		TOOBIG
LOADFAIL:
				jsr		FAIL
				sec
				rts
BADADDR:
				lda		#<MSGBADADDR
				ldx		#>MSGBADADDR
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

CALL_STACK		.equ	$0100
CALL_OPERAND_BYTES	.equ	3			; ShellService::Call: the address and the flags
CALL_PATCHED	.equ	$FFFF

/**
 * Finds the table row of a service, for the stub's dispatcher. ShellService::Call takes no row from the caller: the
 * address and the flags that follow its id are copied into the Call row and skipped on return.
 * @in A - The service id.
 * @in X - Index of the outer return's high byte on the stack, whose address is the id's.
 * @out C - Clear if the service is there; set if no slot has the id.
 * @out X - The row's offset in the table.
 */
LOOKUP_SERVICE:
				cmp		#ShellService::Call
				bne		:find
				pha
				lda.w	CALL_STACK-1,x
				sta		:inline+1
				lda		CALL_STACK,x
				sta		:inline+2
				phx
				ldx		#1
:inline
				lda		CALL_PATCHED,x
				sta		stub::DISPATCHTABLE+ServiceTable.Call-1,x
				inx
				cpx		#CALL_OPERAND_BYTES+1
				bcc		:inline
				plx
				lda.w	CALL_STACK-1,x
				clc
				adc		#CALL_OPERAND_BYTES
				sta.w	CALL_STACK-1,x
				bcc		:skipped
				inc		CALL_STACK,x
:skipped
				pla
:find
				ldx		#SERVICE_COUNT-1
:scan
				cmp		stub::IDS,x
				beq		:found
				dex
				bpl		:scan
				sec						; X is $FF: no such id
				rts
:found
				txa
				asl
				asl
				tax
				clc
				rts

/**
 * Registers a service for the lifetime of the running command: the first free slot takes the descriptor.
 * The id must be in the commands' range ($01-$7F) and not already offered.
 * @in A - Descriptor address, low byte (a ServiceDescriptor in main RAM).
 * @in X - Descriptor address, high byte.
 * @out C - Clear on success; set if the id is invalid or taken, the handler is zero, or no slot is free.
 */
REGISTER_SERVICE:
				sta		PTR
				stx		PTR+1
				lda		(PTR)			; the id
				beq		:fail
				bmi		:fail			; $80 and above are the system's
				ldx		#SERVICE_COUNT-1
:taken
				cmp		stub::IDS,x
				beq		:fail
				dex
				bpl		:taken

				ldy		#ServiceDescriptor.Target
				lda		(PTR),y
				iny
				ora		(PTR),y
				beq		:fail			; no handler
				ldx		#SERVICE_COUNT-1
:free
				lda		stub::IDS,x
				beq		:claim
				dex
				cpx		#SHELL_SERVICES-1
				bne		:free
:fail
				sec
				rts
:claim
				lda		(PTR)
				sta		stub::IDS,x
				txa
				asl
				asl
				tax
				lda		stub::CURRENT_OWNER
				sta		stub::DISPATCHTABLE+ServiceEntry.Owner,x
				ldy		#ServiceDescriptor.Flags
				lda		(PTR),y
				sta		stub::DISPATCHTABLE+ServiceEntry.Flags,x
				dey
				lda		(PTR),y
				sta		stub::DISPATCHTABLE+ServiceEntry.Target+1,x
				dey
				lda		(PTR),y
				sta		stub::DISPATCHTABLE+ServiceEntry.Target,x
				clc
				rts

/* KernelService::LoadProgram accepts a caller-owned pathname and uses the existing bounded loader. */
LOADPROGRAM:
				stz		OPENPARMS.refNum	; ProDOS' reference numbers start at 1: still 0 on failure, the file was never opened
				sta		PTR
				stx		PTR+1
				lda		(PTR)
				tay
				beq		:syntax
				cpy		#prodos::PATHMAX+1
				bcs		:syntax
:copy
				lda		(PTR),y
				sta		PATHBUF,y
				dey
				bpl		:copy
				stz		ADDRSET
				lda		#>sys::PROGSTART
				sta		LOWPAGE
				lda		#>LIMIT
				sta		LIMITPAGE
				jsr		CHECK_FILE
				bcs		:failed
				jsr		READ_FILE_STATUS
				bcs		:failed
				lda		DEST
				ldx		DEST+1
				rts
:syntax
				lda		#LoadError::InvalidPath
				jsr		KERNEL_LOAD_ERROR
/* V set: the file was opened, so the read may have overwritten the program area. LDY and BIT keep C. */
:failed
				clv
				ldy		OPENPARMS.refNum
				beq		:kept
				bit		:kept			; an RTS ($60): its bit 6 sets V
:kept
				rts

MARK_COMMAND_FAILED:
				inc		CMDFAIL
				rts

/* Skip spaces at X in IBUF and return the first non-space character in A. */
NEXT_NONSPACE:
				inx
SPACES:
				lda		sys::IBUF,x
				cmp		#SPACE
				beq		NEXT_NONSPACE
				rts

MSGSYNTAX:		cline	"SYNTAX ERROR"
MSGBADPATH:		cline	"BAD PATHNAME"
MSGNOPATH:		cline	"PATH NOT FOUND"
MSGNOFILE:		cline	"FILE NOT FOUND"
MSGERROR:		.cstr	"ERROR $"
MSGNOTBIN:		cline	"NOT A BINARY FILE"
MSGBADADDR:		cline	"LOADS OUTSIDE ${.hex(sys::PROGSTART)}-${.hex(LIMIT-1)}"
MSGTOOBIG:		cline	"PROGRAM TOO BIG"

INFOPARMS:		.res	prodos::FileInfoParams { path: PATHBUF }
OPENPARMS:		.res	prodos::OpenParams { path: PATHBUF, buffer: IOBUF }
READPARMS:		.res	prodos::ReadParams
CLOSEPARMS:		.res	prodos::CloseParams

LOADTOP:		.db		0				; from the BASIC hook: the first page a disk command may not take
LOADBASE:		.db		0				; and its lowest allowed page, above the program, variables and arrays
LOADMODE:		.db		LM_NONE			; how those two limit a disk command (LM_xxx)
CMDFAIL:		.db		0				; the shell printed an error (SHELL looks at it)
HOOKSTATE:		.db		HOOK_IDLE		; the hook's
ORIGCSW:		.dw		0				; the output the hook passes to
HOOKVEC:		.dw		0				; BASIC's output hook while its command image is loaded
LCENTRY:		.dw		RUNTIME_ORG		; the aux card's program the stub's LCENTER calls: BASIC's runtime, unless another one puts its own here
DEST:			.dw		0				; where the last file went (LOAD, BLOAD)
ADDRSET:		.db		0
LOWPAGE:		.db		0				; the first page a file may take
HIMEMPAGE:		.db		>.segment("SHELL").start	; the first page BLOAD and the heap may not take
LIMITPAGE:		.db		0				; the first page beyond the load range
AFTER:			.db		0				; where GETPATH stopped in IBUF
READERR:		.db		0
NUM:			.dw		0				; a number read from the line
/* GET_PREFIX writes here, so keep the pathname off the stub's ProDOS-protected pages. */
PATHBUF:		.res	prodos::PATHMAX+1	; length byte and pathname
/* BASIC's session state, which outlives its command image: the resident only reserves the room, its layout is BASIC's (basic/session.asm). */
SESSION:		.ds		SESSION_SIZE

				.end	namespace
