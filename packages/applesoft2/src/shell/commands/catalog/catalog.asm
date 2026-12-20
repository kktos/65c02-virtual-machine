/* CATALOG [-l] [path]: lists the entries in a directory. It reads one field at a time: a block is 4 link bytes,
   13 entries of 39 bytes, and 1 spare byte. */
				.include	"../../../includes/firmware.asm"
				.include	"../../../includes/prodos.asm"
				.include	"../../../includes/abi.asm"

ARGPTR			.equ	$06				; shell commands may use $06/$07 as scratch
CHAR_HIGH_BIT	.equ	$80
ASCII_MASK		.equ	$7F
CR				.equ	sys::CR & ASCII_MASK
SPACE			.equ	' ' | CHAR_HIGH_BIT
CASE_BIT		.equ	'a' ^ 'A'
IOBUF			.equ	SHELL_COMMAND_ORG+prodos::BLOCK_SIZE	; fixed ProDOS buffer shared by shell commands
BLOCK_SPARE		.equ	prodos::BLOCK_SIZE-prodos::FIRST_ENTRY-prodos::ENTRIES*prodos::ENTRY_SIZE
ENTRY_FILE_TYPE	.equ	$10
ENTRY_EOF		.equ	$15
ENTRY_AUX_TYPE	.equ	$1F
ENTRY_MOD_DATE	.equ	$21
DATE_YEAR_CUTOFF	.equ	40			; match the disk browser: 00–39 are in the 2000s
DATE_YEAR_LIMIT	.equ	100
DATE_DAY_MASK	.equ	$1F
DATE_MONTH_MASK	.equ	$0F
TIME_MIN_MASK	.equ	$3F
TIME_HOUR_MASK	.equ	$1F
TYPE_NAME_WIDTH	.equ	3
AUX_DIGITS		.equ	4
BYTE_DIGITS		.equ	8
EOF_BYTES		.equ	3
VALUE_BITS		.equ	EOF_BYTES*8
DECIMAL_RADIX	.equ	10
NAME_FIELD		.equ	prodos::NAME_LEN+2	; optional directory slash and a space
TIMESTAMP_WIDTH	.equ	16
WIDE_WIDTH		.equ	TYPE_NAME_WIDTH+1+AUX_DIGITS+1+BYTE_DIGITS+1+NAME_FIELD+TIMESTAMP_WIDTH+1

				.segment	CATALOG { reloc: true }
				.segment	CATALOG
CATALOG:
				stx		ARGPTR
				sty		ARGPTR+1
				stz		LONG_LIST
				ldx		#0				; the pathname's length
				ldy		#0
				lda		(ARGPTR)
				and		#ASCII_MASK
				cmp		#'-'
				bne		:path
				iny
				lda		(ARGPTR),y
				and		#ASCII_MASK ^ CASE_BIT
				cmp		#'L'
				bne		:reset
				iny
				lda		(ARGPTR),y
				and		#ASCII_MASK
				cmp		#CR
				beq		:option
				cmp		#' '
				bne		:reset
:option
				inc		LONG_LIST
:spaces
				cmp		#' '
				bne		:path
				iny
				lda		(ARGPTR),y
				and		#ASCII_MASK
				bra		:spaces
:reset
				ldy		#0
				lda		(ARGPTR)
				and		#ASCII_MASK
:path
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
				bne		:checkpath
				prodos::GET_PREFIX	PATHPARMS
				bcc		:prefix
:pathfail
				rts
:prefix
				ldx		PATH
				beq		:checkpath
				lda		PATH,x			; the prefix ends with a /, which a path to open does not
				cmp		#'/'
				bne		:checkpath
				dec		PATH
:checkpath
				/* An absolute path with one component names a volume. Let OPEN resolve it:
				   GET_FILE_INFO on a volume scans its allocation bitmap to count free blocks. */
				ldy		PATH
				beq		:checktype
				lda		PATH+1
				cmp		#'/'
				bne		:checktype
				ldy		#1
:volume
				iny
				cpy		PATH			; a final slash may follow the volume name
				bcs		:open
				lda		PATH,y
				cmp		#'/'
				bne		:volume
:checktype
				prodos::GET_FILE_INFO	INFOPARMS
				bcs		:pathfail
				lda		INFOPARMS.storageType
				cmp		#prodos::STORAGE_KIND_VOLUME
				beq		:open
				cmp		#prodos::STORAGE_KIND_DIR
				beq		:open
				lda		#prodos::ERR_STORAGE
				ldy		#NOT_DIRECTORY-ERROR_TEXT
				jmp		PRINT_ERROR
:open
				prodos::OPEN	OPENPARMS
				bcs		:pathfail
				lda		OPENPARMS.refNum
				sta		READPARMS.refNum
				sta		CLOSEPARMS.refNum
				lda		#1
				sta		HEADER
				lda		LONG_LIST
				beq		:block
				jsr		PRINT_COLUMNS
:block
				lda		#prodos::FIRST_ENTRY	; the block's links
				jsr		READ
				bcs		:blockend
				lda		ENTRY+prodos::NEXT_BLOCK_AT
				ora		ENTRY+prodos::NEXT_BLOCK_AT+1
				sta		NEXT_LINK
				lda		#prodos::ENTRIES
				sta		COUNT
:entry
				lda		#prodos::ENTRY_SIZE
				jsr		READ
				bcs		:required
				lda		HEADER			; the first entry of the first block is the directory's own header
				beq		:used
				stz		HEADER
				bra		:next
:used
				lda		ENTRY
				and		#prodos::TYPE_MASK
				beq		:next			; deleted
				stz		IS_DIR
				cmp		#prodos::STORAGE_DIR
				bne		:filename
				inc		IS_DIR
:filename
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
				lda		IS_DIR
				beq		:details
				lda		#'/' | CHAR_HIGH_BIT
				jsr		sys::COUT
				iny
:details
				lda		LONG_LIST
				beq		:eol
				jsr		PRINT_DETAILS
				jsr		PRINT_MODIFIED
:eol
				jsr		sys::CROUT
:next
				dec		COUNT
				bne		:entry
				lda		#BLOCK_SPARE
				jsr		READ
				bcc		:block
:required
				cmp		#prodos::EOF_ERROR
				bne		:finish
				bra		:damaged
:blockend
				cmp		#prodos::EOF_ERROR
				bne		:finish
				lda		HEADER			; clean EOF requires a complete final block
				ora		NEXT_LINK
				beq		:finish
:damaged
				lda		#prodos::ERR_DIR_DAMAGE
:finish
				pha
				prodos::CLOSE	CLOSEPARMS
				plx
				bne		:readerror
				bcs		:status
				lda		#0
:status
				rts
:readerror
				txa
				cmp		#prodos::ERR_DIR_DAMAGE
				bne		:status
				ldy		#DAMAGED_DIRECTORY-ERROR_TEXT
				jmp		PRINT_ERROR

/* Print a CATALOG diagnostic, preserving the status for the shell. */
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

/* Read exactly A bytes into ENTRY. Return C set with the ProDOS status or a damaged-directory status. */
READ:
				sta		READPARMS.request
				prodos::READ	READPARMS
				bcs		:done
				lda		READPARMS.transferred
				cmp		READPARMS.request
				beq		:complete
				lda		#prodos::ERR_DIR_DAMAGE
				sec
:done
				rts
:complete
				clc
				rts

PRINT_COLUMNS:
				stz		WIDE_LIST
				ldy		#COLUMNS-LIST_TEXT
				lda		sys::WNDWDTH
				cmp		#WIDE_WIDTH
				bcc		:char
				inc		WIDE_LIST
				ldy		#WIDE_COLUMNS-LIST_TEXT
:char
				lda		LIST_TEXT,y
				beq		:done
				ora		#CHAR_HIGH_BIT
				jsr		sys::COUT
				iny
				bra		:char
:done
				jmp		sys::CROUT

PRINT_DETAILS:
:pad
				jsr		PRINT_SPACE
				iny
				cpy		#NAME_FIELD
				bcc		:pad
				jsr		PRINT_TYPE
				jsr		PRINT_SPACE
				lda		IS_DIR
				bne		PRINT_DIR_DETAILS
				lda		WIDE_LIST
				beq		:size
				lda		ENTRY+ENTRY_AUX_TYPE+1
				jsr		sys::PRBYTE
				lda		ENTRY+ENTRY_AUX_TYPE
				jsr		sys::PRBYTE
				jsr		PRINT_SPACE
:size
				lda		ENTRY+ENTRY_EOF
				sta		DECIMAL_VALUE
				lda		ENTRY+ENTRY_EOF+1
				sta		DECIMAL_VALUE+1
				lda		ENTRY+ENTRY_EOF+2
				sta		DECIMAL_VALUE+2
				ldy		#BYTE_DIGITS
				jsr		PRINT_DECIMAL
PRINT_SPACE:
				lda		#SPACE
				jmp		sys::COUT
PRINT_DIR_DETAILS:
				ldy		#BYTE_DIGITS+1
				lda		WIDE_LIST
				beq		PRINT_SPACES
				ldy		#AUX_DIGITS+1+BYTE_DIGITS+1
PRINT_SPACES:
				cpy		#0
				beq		:done
				jsr		PRINT_SPACE
				dey
				bra		PRINT_SPACES
:done
				rts

PRINT_MODIFIED:
				lda		ENTRY+ENTRY_MOD_DATE
				ora		ENTRY+ENTRY_MOD_DATE+1
				beq		:missing
				lda		ENTRY+ENTRY_MOD_DATE+1
				lsr						; the high seven bits hold the year
				cmp		#DATE_YEAR_LIMIT
				bcs		:missing
				pha
				ldx		WIDE_LIST
				beq		:year_digits
				cmp		#DATE_YEAR_CUTOFF
				bcc		:this_century
				lda		#'1' | CHAR_HIGH_BIT
				jsr		sys::COUT
				lda		#'9' | CHAR_HIGH_BIT
				bra		:year
:this_century
				lda		#'2' | CHAR_HIGH_BIT
				jsr		sys::COUT
				lda		#'0' | CHAR_HIGH_BIT
:year
				jsr		sys::COUT
:year_digits
				pla
				jsr		PRINT_TWO_DIGITS
				jsr		PRINT_DATE_DASH
				lda		ENTRY+ENTRY_MOD_DATE+1
				lsr						; bring the month bit from the high byte into carry
				lda		ENTRY+ENTRY_MOD_DATE
				ror
				lsr
				lsr
				lsr
				lsr
				and		#DATE_MONTH_MASK
				jsr		PRINT_TWO_DIGITS
				jsr		PRINT_DATE_DASH
				lda		ENTRY+ENTRY_MOD_DATE
				and		#DATE_DAY_MASK
				jsr		PRINT_TWO_DIGITS
				jsr		PRINT_SPACE
				lda		ENTRY+ENTRY_MOD_DATE+3
				and		#TIME_HOUR_MASK
				jsr		PRINT_TWO_DIGITS
				lda		WIDE_LIST
				beq		:done
				lda		#':' | CHAR_HIGH_BIT
				jsr		sys::COUT
				lda		ENTRY+ENTRY_MOD_DATE+2
				and		#TIME_MIN_MASK
				jmp		PRINT_TWO_DIGITS
:done
				rts
:missing
PRINT_DASH:
				lda		#'-' | CHAR_HIGH_BIT
				jmp		sys::COUT

PRINT_DATE_DASH:
				lda		WIDE_LIST
				bne		PRINT_DASH
				rts

/* A = 0–99, formatted as two decimal digits. */
PRINT_TWO_DIGITS:
				ldx		#'0' | CHAR_HIGH_BIT
:tens
				cmp		#DECIMAL_RADIX
				bcc		:print
				sbc		#DECIMAL_RADIX
				inx
				bra		:tens
:print
				pha
				txa
				jsr		sys::COUT
				pla
				clc
				adc		#'0' | CHAR_HIGH_BIT
				jmp		sys::COUT

PRINT_TYPE:
				ldx		#0
				lda		ENTRY+ENTRY_FILE_TYPE
:find
				cmp		TYPE_NAMES,x
				beq		:found
				inx
				inx
				inx
				inx
				cpx		#TYPE_NAMES_END-TYPE_NAMES
				bcc		:find
				lda		#'$' | CHAR_HIGH_BIT
				jsr		sys::COUT
				lda		ENTRY+ENTRY_FILE_TYPE
				jmp		sys::PRBYTE
:found
				ldy		#TYPE_NAME_WIDTH
:character
				inx
				lda		TYPE_NAMES,x
				ora		#CHAR_HIGH_BIT
				jsr		sys::COUT
				dey
				bne		:character
				rts

/* Y = field width. Divide the 24-bit value by 10 until the quotient is zero, stacking the digits. */
PRINT_DECIMAL:
				cld
				lda		#0
				pha
:next
				lda		#0
				ldx		#VALUE_BITS
:bit
				asl		DECIMAL_VALUE
				rol		DECIMAL_VALUE+1
				rol		DECIMAL_VALUE+2
				rol
				cmp		#DECIMAL_RADIX
				bcc		:keep
				sbc		#DECIMAL_RADIX
				inc		DECIMAL_VALUE
:keep
				dex
				bne		:bit
				clc
				adc		#'0' | CHAR_HIGH_BIT
				pha
				dey
				lda		DECIMAL_VALUE
				ora		DECIMAL_VALUE+1
				ora		DECIMAL_VALUE+2
				bne		:next
				jsr		PRINT_SPACES
:digit
				pla
				beq		:done
				jsr		sys::COUT
				bra		:digit
:done
				rts

				.macro	type_name code, name
					.db		code
					.text	name
				.end

/* Keep these ProDOS mnemonics in sync with the disk browser's FILE_TYPES. */
TYPE_NAMES:
				type_name	$00, "unk"
				type_name	$01, "bad"
				type_name	$02, "pcd"
				type_name	$03, "ptx"
				type_name	$04, "txt"
				type_name	$05, "pda"
				type_name	$06, "bin"
				type_name	$08, "fot"
				type_name	$0F, "dir"
				type_name	$19, "adb"
				type_name	$1A, "awp"
				type_name	$1B, "asp"
				type_name	$B3, "s16"
				type_name	$C0, "pnt"
				type_name	$C1, "pic"
				type_name	$E0, "lbr"
				type_name	$EF, "pas"
				type_name	$F0, "cmd"
				type_name	$F9, "os "
				type_name	$FA, "int"
				type_name	$FB, "ivr"
				type_name	$FC, "bas"
				type_name	$FD, "var"
				type_name	$FE, "rel"
				type_name	$FF, "sys"
TYPE_NAMES_END:
LIST_TEXT:
COLUMNS:		.cstr	"name             typ    bytes modified"
WIDE_COLUMNS:	.cstr	"name             typ aux     bytes modified"
ERROR_TEXT:
NOT_DIRECTORY:	.cstr	"NOT A DIRECTORY"
DAMAGED_DIRECTORY:	.cstr	"DIRECTORY STRUCTURE DAMAGED"
DECIMAL_VALUE:	.res	EOF_BYTES
LONG_LIST:		.db		0
WIDE_LIST:		.db		0
IS_DIR:			.db		0
HEADER:			.db		0
NEXT_LINK:		.db		0
COUNT:			.db		0
NAMELEN:		.db		0
PATHPARMS:		.res	prodos::PathParams { path: PATH }
INFOPARMS:		.res	prodos::FileInfoParams { path: PATH }
OPENPARMS:		.res	prodos::OpenParams { path: PATH, buffer: IOBUF }
READPARMS:		.res	prodos::ReadParams { buffer: ENTRY }
CLOSEPARMS:		.res	prodos::CloseParams
PATH:			.res	prodos::PATHMAX+1
ENTRY:			.res	prodos::ENTRY_SIZE
