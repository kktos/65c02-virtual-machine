/* MD <path>: create one ProDOS subdirectory. X/Y point to the shell's argument string. */
				.include	"../../../includes/firmware.asm"
				.include	"../../../includes/prodos.asm"
				.include	"../../../includes/abi.asm"

ARGPTR			.equ	$06				; shell command scratch
ASCII_MASK		.equ	$7F
				.const	CR = sys::CR & ASCII_MASK
				.const	CASE_BIT = 'a' ^ 'A'

				.segment	MD { reloc: true }
				.segment	MD
MD:
				stx		ARGPTR
				sty		ARGPTR+1
				ldx		#0
				ldy		#0
				lda		(ARGPTR)
				and		#ASCII_MASK
				cmp		#'"'
				beq		:quoted
				lda		#' '
				bra		:delimiter
:quoted
				iny
:delimiter
				sta		DELIMITER
:copy
				lda		(ARGPTR),y
				and		#ASCII_MASK
				cmp		#CR
				beq		:eol
				cmp		DELIMITER
				beq		:tail
				cpx		#prodos::PATHMAX
				bcs		:bad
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
:eol
				lda		DELIMITER
				cmp		#'"'
				beq		:bad
				bra		:create
:tail
				iny
				lda		(ARGPTR),y
				and		#ASCII_MASK
				cmp		#' '
				beq		:tail
				cmp		#CR
				bne		:bad
:create
				cpx		#0
				beq		:bad
				stx		PATH
				prodos::CREATE	CREATEPARMS
:done
				rts
:bad
				lda		#prodos::ERR_BADPATH
				bra		:done

DELIMITER:		.db		0
CREATEPARMS:	.res	prodos::CreateParams { path: PATH, fileType: prodos::FT_DIR, storageType: prodos::STORAGE_KIND_DIR }
PATH:			.res	prodos::PATHMAX+1
