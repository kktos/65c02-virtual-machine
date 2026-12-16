				.namespace	prodos

/* MLI entry and system page */
MLI				.equ	$BF00
BITMAP			.equ	$BF58			; one bit per page, page 0 in the high bit of the first byte
SYSTEM_ORG		.equ	$2000			; where ProDOS loads system programs

/* MLI calls */
QUIT_CMD		.equ	$65
GET_FILE_INFO_CMD	.equ	$C4
SET_PREFIX_CMD	.equ	$C6
GET_PREFIX_CMD	.equ	$C7
OPEN_CMD		.equ	$C8
READ_CMD		.equ	$CA
CLOSE_CMD		.equ	$CC

/* MLI errors */
ERR_BADPATH		.equ	$40
ERR_NOPATH		.equ	$44
ERR_NODIR		.equ	$45
ERR_NOFILE		.equ	$46
EOF_ERROR		.equ	$4C

/* Files and directories */
PATHMAX			.equ	64
FT_BIN			.equ	$06				; the file type of a program
STORAGE_DIR		.equ	$D0				; a subdirectory's entry, storage type in the high nibble
NAME_LEN		.equ	$0F
NAME_OFFSET		.equ	1				; after the storage type and name length byte
TYPE_MASK		.equ	$F0
ENTRY_SIZE		.equ	$27
ENTRIES			.equ	13				; a directory block holds 13 entries (its header, in the first block, is the first)
FIRST_ENTRY		.equ	4				; after the block's two links
IOBUF_SIZE		.equ	$400			; OPEN buffer size
BLOCK_SIZE		.equ	$200			; disk block size

/* MLI parameter blocks */
QUIT_COUNT		.equ	4
INFO_COUNT		.equ	10
OPEN_COUNT		.equ	3
READ_COUNT		.equ	4
CLOSE_COUNT		.equ	1
PATH_COUNT		.equ	1
QUIT_RESERVED	.equ	5
INFO_TAIL_SIZE	.equ	11

				.struct	QuitParams
count			.byte
quitType		.byte
				.res	QUIT_RESERVED
				.end

				.struct	FileInfoParams
count			.byte
path			.word
access			.byte
fileType		.byte
auxType			.word
				.res	INFO_TAIL_SIZE	; remaining GET_FILE_INFO results
				.end

				.struct	OpenParams
count			.byte
path			.word
buffer			.word
refNum			.byte
				.end

				.struct	ReadParams
count			.byte
refNum			.byte
buffer			.word
request			.word
transferred		.word
				.end

				.struct	CloseParams
count			.byte
refNum			.byte
				.end

				.struct	PathParams
count			.byte
path			.word
				.end

				.end	namespace

				.macro	prodos::callmli call, parms
					jsr		prodos::MLI
					.db		call
					.dw		parms
				.end

				.macro	prodos::QUIT parms
					prodos::callmli	prodos::QUIT_CMD, parms
				.end

				.macro	prodos::GET_FILE_INFO parms
					prodos::callmli	prodos::GET_FILE_INFO_CMD, parms
				.end

				.macro	prodos::SET_PREFIX parms
					prodos::callmli	prodos::SET_PREFIX_CMD, parms
				.end

				.macro	prodos::GET_PREFIX parms
					prodos::callmli	prodos::GET_PREFIX_CMD, parms
				.end

				.macro	prodos::OPEN parms
					prodos::callmli	prodos::OPEN_CMD, parms
				.end

				.macro	prodos::READ parms
					prodos::callmli	prodos::READ_CMD, parms
				.end

				.macro	prodos::CLOSE parms
					prodos::callmli	prodos::CLOSE_CMD, parms
				.end
