				.namespace	prodos

/* MLI entry and system page */
MLI				.equ	$BF00
BITMAP			.equ	$BF58			; one bit per page, page 0 in the high bit of the first byte
SYSTEM_ORG		.equ	$2000			; where ProDOS loads system programs

/* MLI calls */
QUIT			.equ	$65
GET_FILE_INFO	.equ	$C4
SET_PREFIX		.equ	$C6
GET_PREFIX		.equ	$C7
OPEN			.equ	$C8
READ			.equ	$CA
CLOSE			.equ	$CC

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
TYPE_MASK		.equ	$F0
ENTRY_SIZE		.equ	$27
ENTRIES			.equ	13				; a directory block holds 13 entries (its header, in the first block, is the first)
FIRST_ENTRY		.equ	4				; after the block's two links
IOBUF_SIZE		.equ	$400			; OPEN buffer size
BLOCK_SIZE		.equ	$200			; disk block size

				.end	namespace

				.macro	callmli call, parms
					jsr		prodos::MLI
					.db		call
					.dw		parms
				.end
