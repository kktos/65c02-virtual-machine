/* TYPE <path>: display a text file. X/Y point to the shell's argument string.
   Space pauses and any key goes on, ESC or CTRL-C stops. Control characters are skipped, except CR which ends a line. */
				.include	"../../../includes/firmware.asm"
				.include	"../../../includes/io.asm"
				.include	"../../../includes/prodos.asm"
				.include	"../../../includes/abi.asm"

ARGPTR			.equ	$06				; shell commands may use $06/$07 as scratch
CHAR_HIGH_BIT	.equ	$80
ASCII_MASK		.equ	$7F
CR				.equ	sys::CR & ASCII_MASK
SPACE			.equ	' '
DEL				.equ	$7F				; the first non-printable character after the ASCII text
CTRL_C			.equ	$03
ESC				.equ	$1B
CASE_BIT		.equ	'a' ^ 'A'
IOBUF			.equ	SHELL_COMMAND_ORG+prodos::BLOCK_SIZE	; fixed ProDOS buffer shared by shell commands
CHUNK_SIZE		.equ	128				; bytes read per MLI call

				.segment	TYPE { reloc: true }
				.segment	TYPE
TYPE:
				stx		ARGPTR
				sty		ARGPTR+1
				ldx		#0				; the pathname's length
				ldy		#0
				lda		(ARGPTR)
				and		#ASCII_MASK
				cmp		#'"'
				bne		:copy
				iny
:copy
				lda		(ARGPTR),y
				and		#ASCII_MASK
				cmp		#CR
				beq		:trim
				cmp		#'"'
				beq		:trim
				cpx		#prodos::PATHMAX
				bcs		:trim
				cmp		#'a'
				bcc		:store
				cmp		#'z'+1
				bcs		:store
				eor		#CASE_BIT
:store
				inx
				sta		PATH,x
				iny
				bra		:copy
:trim
				cpx		#0
				bne		:untrail
				jmp		:usage
:untrail
				lda		PATH,x
				cmp		#' '
				bne		:named
				dex
				bra		:trim
:named
				stx		PATH

				prodos::GET_FILE_INFO	INFOPARMS
				bcc		:known
				rts
:known
				lda		INFOPARMS.fileType
				cmp		#prodos::FT_DIR
				bne		:open
				lda		#prodos::ERR_STORAGE
				ldy		#NOT_FILE-ERROR_TEXT
				jmp		PRINT_ERROR
:open
				prodos::OPEN	OPENPARMS
				bcc		:opened
				rts
:opened
				lda		OPENPARMS.refNum
				sta		READPARMS.refNum
				sta		CLOSEPARMS.refNum
				bit		io::KBDSTRB		; a key typed before the command is not a pause
:chunk
				lda		#CHUNK_SIZE
				sta		READPARMS.request
				prodos::READ	READPARMS
				bcs		:finish
				lda		READPARMS.transferred
				beq		:finish			; nothing left
				sta		COUNT
				stz		INDEX
:char
				ldx		INDEX
				lda		BUFFER,x
				and		#ASCII_MASK
				cmp		#CR
				bne		:printable
				jsr		sys::CROUT
				bra		:next
:printable
				cmp		#SPACE
				bcc		:next			; LF, tab and the other control characters
				cmp		#DEL
				bcs		:next
				ora		#CHAR_HIGH_BIT
				jsr		sys::COUT
:next
				lda		io::KBD
				bpl		:go
				jsr		POLL
				bcs		:stopped
:go
				inc		INDEX
				dec		COUNT
				bne		:char
				bra		:chunk
:stopped
				lda		#0
:finish
				cmp		#prodos::EOF_ERROR
				bne		:close
				lda		#0
:close
				pha
				prodos::CLOSE	CLOSEPARMS
				bcs		:closefail
				pla
				rts
:closefail
				plx						; a read error comes first
				beq		:done
				txa
:done
				rts
:usage
				ldy		#USAGE-ERROR_TEXT
				jsr		PRINT_ERROR
				lda		#0
				rts

/* A key is pending. Return C set to stop (ESC or CTRL-C), C clear to go on; a space waits for another key first. */
POLL:
				lda		io::KBD
				bit		io::KBDSTRB
				and		#ASCII_MASK
				jsr		ISSTOP
				bcs		:stop
				cmp		#SPACE
				bne		:go
:wait
				lda		io::KBD
				bpl		:wait
				bit		io::KBDSTRB
				and		#ASCII_MASK
				jsr		ISSTOP
				bcs		:stop
:go
				clc
				rts
:stop
				sec
				rts

/* Return C set when A is a key that stops the display. */
ISSTOP:
				cmp		#ESC
				beq		:stop
				cmp		#CTRL_C
				beq		:stop
				clc
				rts
:stop
				sec
				rts

/* Print a message of ERROR_TEXT from the offset in Y, preserving A for the shell. */
PRINT_ERROR:
				pha
:char
				lda		ERROR_TEXT,y
				beq		:done
				ora		#CHAR_HIGH_BIT
				jsr		sys::COUT
				iny
				bra		:char
:done
				jsr		sys::CROUT
				pla
				rts

ERROR_TEXT:
USAGE:			.cstr	"USAGE: TYPE PATH"
NOT_FILE:		.cstr	"NOT A FILE"
COUNT:			.db		0
INDEX:			.db		0
INFOPARMS:		.res	prodos::FileInfoParams { path: PATH }
OPENPARMS:		.res	prodos::OpenParams { path: PATH, buffer: IOBUF }
READPARMS:		.res	prodos::ReadParams { buffer: BUFFER }
CLOSEPARMS:		.res	prodos::CloseParams
PATH:			.res	prodos::PATHMAX+1
BUFFER:			.res	CHUNK_SIZE
