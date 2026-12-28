				.namespace	prodos

/* MLI entry and system page */
MLI				.equ	$BF00
BITMAP			.equ	$BF58			; one bit per page, page 0 in the high bit of the first byte
NODEV			.equ	$BF10			; the driver address of a slot and drive with no device
DEVADR32		.equ	$BF26			; the driver address of slot 3, drive 2: /RAM's
DEVCNT			.equ	$BF31			; the number of devices, less one
DEVLST			.equ	$BF32			; their unit numbers (DSSS IIII), the last one first
UNIT_MASK		.equ	$F0				; a unit number's drive and slot
UNIT_S3D2		.equ	$B0				; slot 3, drive 2

/* MLI calls */
				.enum	CMD {
					QUIT = $65,
					CREATE = $C0,
					DESTROY = $C1,
					RENAME = $C2,
					GET_FILE_INFO = $C4,
					SET_PREFIX = $C6,
					GET_PREFIX = $C7,
					OPEN = $C8,
					READ = $CA,
					WRITE = $CB,
					CLOSE = $CC,
					GET_EOF = $D1
				}

/* MLI errors */
ERR_BADPATH		.equ	$40
ERR_NOPATH		.equ	$44
ERR_NODIR		.equ	$45
ERR_NOFILE		.equ	$46
ERR_STORAGE		.equ	$4B
EOF_ERROR		.equ	$4C
ERR_DIR_DAMAGE	.equ	$51

/* Files and directories */
PATHMAX			.equ	64
FT_TXT			.equ	$04
FT_BIN			.equ	$06				; the file type of a binary
FT_CMD			.equ	$F0				; a shell command (BIN/NAME)
FT_AS2			.equ	$F1				; an Applesoft2 program, in its fast form
FT_DIR			.equ	$0F
ACCESS_DEFAULT	.equ	$C3				; destroy, rename, write, and read
STORAGE_SEEDLING	.equ	$01
STORAGE_KIND_DIR	.equ	$0D			; unshifted storage types from GET_FILE_INFO
STORAGE_KIND_VOLUME	.equ	$0F
STORAGE_DIR		.equ	STORAGE_KIND_DIR << 4	; a subdirectory's entry, storage type in the high nibble
NAME_LEN		.equ	$0F
NAME_OFFSET		.equ	1				; after the storage type and name length byte
TYPE_MASK		.equ	$F0
ENTRY_SIZE		.equ	$27
ENTRIES			.equ	13				; a directory block holds 13 entries (its header, in the first block, is the first)
FIRST_ENTRY		.equ	4				; after the block's two links
NEXT_BLOCK_AT	.equ	2				; offset of a directory block's forward link
IOBUF_SIZE		.equ	$400			; OPEN buffer size
BLOCK_SIZE		.equ	$200			; disk block size

/* MLI parameter blocks */
QUIT_RESERVED	.equ	5
INFO_REST_SIZE	.equ	8				; the dates and times, after the blocks used

				.struct	QuitParams
					count			.byte	4
					quitType		.byte
					.res	QUIT_RESERVED
				.end

				.struct	FileInfoParams
					count			.byte	10
					path			.word
					access			.byte
					fileType		.byte
					auxType			.word
					storageType		.byte
					blocksUsed		.word
					.res	INFO_REST_SIZE
				.end

				.struct	CreateParams
					count			.byte	7
					path			.word
					access			.byte	ACCESS_DEFAULT
					fileType		.byte
					auxType			.word
					storageType		.byte
					createDate		.word
					createTime		.word
				.end

				.struct	OpenParams
					count			.byte	3
					path			.word
					buffer			.word
					refNum			.byte
				.end

				.struct	EofParams
					count			.byte	2
					refNum			.byte
					length			.word
					high			.byte
				.end

				.struct	ReadParams
					count			.byte	4
					refNum			.byte
					buffer			.word
					request			.word
					transferred		.word
				.end

				.struct	RenameParams
					count			.byte	2
					oldPath			.word
					newPath			.word
				.end

				.struct	CloseParams
					count			.byte	1
					refNum			.byte
				.end

				.struct	PathParams
					count			.byte	1
					path			.word
				.end

				.macro	::callmli call, parms
					jsr		MLI
					.db		call
					.dw		parms
				.end

				.macro	::QUIT parms
					callmli	CMD::QUIT, parms
				.end

				.macro	::DESTROY parms
					callmli	CMD::DESTROY, parms
				.end

				.macro	::RENAME parms
					callmli	CMD::RENAME, parms
				.end

				.macro	::GET_FILE_INFO parms
					callmli	CMD::GET_FILE_INFO, parms
				.end

				.macro	::CREATE parms
					callmli	CMD::CREATE, parms
				.end

				.macro	::SET_PREFIX parms
					callmli	CMD::SET_PREFIX, parms
				.end

				.macro	::GET_PREFIX parms
					callmli	CMD::GET_PREFIX, parms
				.end

				.macro	::OPEN parms
					callmli	CMD::OPEN, parms
				.end

/**
 * Fetch the 24-bit length of an open ProDOS file.
 * @param parms - EofParams with the open reference number.
 * @out C - Set on error, with the ProDOS error code in A.
 */
				.macro	::GET_EOF parms
					callmli	CMD::GET_EOF, parms
				.end

				.macro	::READ parms
					callmli	CMD::READ, parms
				.end

				.macro	::WRITE parms
					callmli	CMD::WRITE, parms
				.end

				.macro	::CLOSE parms
					callmli	CMD::CLOSE, parms
				.end

				.end	namespace


/*
	ProDOS MLI Error Codes
	$00 - No Error
	$01 - Bad Call Number
	$04 - Bad Parameter Count
	$25 - Interrupt Table Full
	$27 - I/O Error
	$28 - No Device Connected
	$2B - Write Protected
	$2E - Disk Switched
	$40 - Invalid Pathname
	$42 - Maximum Number of Files Open
	$43 - Invalid Reference Number
	$44 - Directory Not Found
	$45 - Volume Not Found
	$46 - File Not Found
	$47 - Duplicate File Name
	$48 - Volume Full
	$49 - Directory Full
	$4A - Incompatible File Format
	$4B - Unsupported Storage Type
	$4C - End of File, No More Data
	$4D - Position Out of Range (Beyond EOF)
	$4E - File Access Error, File Locked
	$50 - File Already Open
	$51 - Directory Structure Damaged (Oops!)
	$53 - Invalid Parameter
	$55 - Volume Control Block Table Full (Too Many Volumes)
	$56 - Bad Buffer Address
	$57 - Duplicate Volume
	$5A - File Structure Damaged
*/
