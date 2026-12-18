/* CATALOG [path]: lists the names in a directory. The image sits in the directory scratch buffer, so the
   directory file is read a field at a time: a block is 4 link bytes, 13 entries of 39 bytes, and 1 spare byte. */
				.include	"../../../includes/firmware.asm"
				.include	"../../../includes/prodos.asm"
				.include	"../../../includes/abi.asm"

ARGPTR			.equ	$06				; shell commands may use $06/$07 as scratch
CHAR_HIGH_BIT	.equ	$80
ASCII_MASK		.equ	$7F
CR				.equ	sys::CR & ASCII_MASK
IOBUF			.equ	SHELL_COMMAND_ORG+prodos::BLOCK_SIZE	; the ProDOS I/O buffer the shell leaves to a command
BLOCK_SPARE		.equ	prodos::BLOCK_SIZE-prodos::FIRST_ENTRY-prodos::ENTRIES*prodos::ENTRY_SIZE

				.segment	CATALOG { start: SHELL_COMMAND_ORG, size: 0 }
				.segment	CATALOG
CATALOG:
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
				inx
				sta		PATH,x
				iny
				bra		:copy
:trim
				cpx		#0
				beq		:named
				lda		PATH,x
				cmp		#' '
				bne		:named
				dex
				bra		:trim
:named
				stx		PATH
				cpx		#0
				bne		:open
				prodos::GET_PREFIX	PATHPARMS
				bcc		:prefix
				rts
:prefix
				ldx		PATH
				beq		:open
				lda		PATH,x			; the prefix ends with a /, which a path to open does not
				cmp		#'/'
				bne		:open
				dec		PATH
:open
				prodos::OPEN	OPENPARMS
				bcs		:fail
				lda		OPENPARMS.refNum
				sta		READPARMS.refNum
				sta		CLOSEPARMS.refNum
				lda		#1
				sta		HEADER
:block
				lda		#prodos::FIRST_ENTRY	; the block's links
				jsr		READ
				bcs		:done
				lda		#prodos::ENTRIES
				sta		COUNT
:entry
				lda		#prodos::ENTRY_SIZE
				jsr		READ
				bcs		:done
				lda		HEADER			; the first entry of the first block is the directory's own header
				beq		:used
				stz		HEADER
				bra		:next
:used
				lda		ENTRY
				and		#prodos::TYPE_MASK
				beq		:next			; deleted
				lda		ENTRY
				and		#prodos::NAME_LEN
				sta		NAMELEN
				ldy		#0
:name
				iny
				lda		ENTRY,y
				ora		#CHAR_HIGH_BIT
				jsr		sys::COUT
				cpy		NAMELEN
				bne		:name
				lda		ENTRY
				and		#prodos::TYPE_MASK
				cmp		#prodos::STORAGE_DIR
				bne		:eol
				lda		#'/' | CHAR_HIGH_BIT
				jsr		sys::COUT
:eol
				jsr		sys::CROUT
:next
				dec		COUNT
				bne		:entry
				lda		#BLOCK_SPARE
				jsr		READ
				bcc		:block
:done
				prodos::CLOSE	CLOSEPARMS
				lda		#0
:fail
				rts

/* A = the byte count to read into ENTRY */
READ:
				sta		READPARMS.request
				prodos::READ	READPARMS
				rts

HEADER:			.db		0
COUNT:			.db		0
NAMELEN:		.db		0
PATHPARMS:		.res	prodos::PathParams { path: PATH }
OPENPARMS:		.res	prodos::OpenParams { path: PATH, buffer: IOBUF }
READPARMS:		.res	prodos::ReadParams { buffer: ENTRY }
CLOSEPARMS:		.res	prodos::CloseParams
PATH:			.res	prodos::PATHMAX+1
ENTRY:			.res	prodos::ENTRY_SIZE
