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

/* Get PATHBUF's file info into INFOPARMS (its aux type is the file's own load address) and check it is a loadable file: BIN, CMD or A2B.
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
				beq		:ok
				cmp		#prodos::FT_CMD
				beq		:ok
				cmp		#prodos::FT_AS2
				bne		:notbin
:ok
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

/**
 * Read exactly the prepared length into the reserved pages and close the file.
 * @in A - First page returned by PREPARE_IMAGE.
 * @out C - Clear with DEST and PTR set, or set with error and source in A,X.
 */
TRANSFER_IMAGE:
				sta		DEST+1
				sta		READPARMS.buffer+1
				lda		INFOPARMS.auxType
				sta		DEST
				sta		READPARMS.buffer
				jsr		stub::READFILEDATA
				jsr		shell::CLOSEIMAGE
				bcs		:fail
				lda		READERR
				bne		:fail
				ldx		#1
:check
				lda		READPARMS.transferred,x
				cmp		READPARMS.request,x
				bne		:short
				lda		DEST,x
				sta		PTR,x
				dex
				bpl		:check
				clc
				rts
:short
				lda		#prodos::EOF_ERROR
:fail
				jmp		PRODOS_LOAD_ERROR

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
				lda		#<shell::MSGTOOBIG
				ldx		#>shell::MSGTOOBIG
LOADMSG:
				jsr		ERRMSG
				sec
				rts

				.include	"lookup-service.asm"

				.include	"register-service.asm"

/**
 * Load a program under a temporary reservation.
 * @in A,X - Caller-owned length-prefixed pathname.
 * @out A,X - Destination on success, error and source on failure.
 * @out C - Set on failure.
 * @out V - On failure, set only if READ may have changed the program.
 */
LOADPROGRAM:
				jsr		LOAD_FILE
				bcs		:done
				jmp		memory::END_TRANSFER
:done
				rts

/**
 * Internal loader for a client retaining the successful transfer claim.
 * @in A,X - Pathname as for LOADPROGRAM.
 * @in Y - Client's live MAIN slot or NO_SLOT.
 * @out Y - Reserved slot on success.
 * @out A,X,C,V - As for LOADPROGRAM.
 */
LOAD_CLAIMED:
				sty		memory::REPLACE
				jsr		LOAD_FILE
				jmp		memory::CLEAR_REPLACE

/**
 * Load under a fixed claim. Keep the slot only after READ and CLOSE succeed.
 * @in A,X - Length-prefixed pathname.
 * @out A,X,C,V - As for LOADPROGRAM.
 * @out Y - Granted slot on success.
 */
LOAD_FILE:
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
				jsr		CHECK_FILE
				bcs		:failed
				lda		#>sys::PROGSTART
				sta		LOWPAGE
				lda		#>LIMIT
				sta		LIMITPAGE
				lda		INFOPARMS.auxType+1
				cmp		LOWPAGE
				bcc		:address
				bne		:upper
				lda		INFOPARMS.auxType
				cmp		#<sys::PROGSTART
				bcc		:address
				bra		:prepare
:upper
				cmp		LIMITPAGE
				bcs		:address
:prepare
				jsr		shell::PREPARE_IMAGE
				bcs		:failed
				phy
				jsr		TRANSFER_IMAGE
				ply
				bcc		:loaded
				jsr		memory::END_TRANSFER
				bit		:done			; RTS ($60) sets V without touching carry or A,X
				rts
:loaded
				lda		DEST
				ldx		DEST+1
:done
				rts
:address
				lda		#LoadError::AddressOutOfRange
				bra		:error
:syntax
				lda		#LoadError::InvalidPath
:error
				jsr		KERNEL_LOAD_ERROR
:failed
				clv
				rts

MARK_COMMAND_FAILED:
				inc		CMDFAIL
				rts

/**
 * Reads a component version.
 * @in X - KernelComponent ID.
 * @out C - Set for an unknown ID.
 * @out A - Version on success, or COMPONENT_ABSENT.
 */
GET_COMPONENT:
				cpx		#.size(KernelComponent)
				bcs		COMPONENT_DONE
				lda		COMPONENTS,x
				rts

/**
 * Sets or clears a component version.
 * @in X - KernelComponent ID.
 * @in A - Version, or COMPONENT_ABSENT to clear it.
 * @out C - Set for an unknown ID.
 */
SET_COMPONENT:
				cpx		#.size(KernelComponent)
				bcs		COMPONENT_DONE
				sta		COMPONENTS,x
COMPONENT_DONE:
				rts

/** Returns the resident RamInfo pointer. See kernel.intf.asm. */
GET_RAM_INFO:
				lda		#<RAM_INFO.TotalKiB
				ldx		#>RAM_INFO.TotalKiB
				clc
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
LOWPAGE:		.db		0				; the first page a file may take
HIMEMPAGE:		.db		>memory::REGIONS	; the first page BLOAD and the heap may not take
LIMITPAGE:		.db		0				; the first page beyond the load range
AFTER:			.db		0				; where GETPATH stopped in IBUF
READERR:		.db		0
NUM:			.dw		0				; a number read from the line
/* GET_PREFIX writes here, so keep the pathname off the stub's ProDOS-protected pages. */
PATHBUF:		.res	prodos::PATHMAX+1	; length byte and pathname
COMPONENTS:		.ds		.size(KernelComponent)
/* BASIC's session state, which outlives its command image: the resident only reserves the room, its layout is BASIC's (basic/session.asm). */
SESSION:		.ds		SESSION_SIZE
RAM_INFO:		.res	RamInfo

				.end	namespace
