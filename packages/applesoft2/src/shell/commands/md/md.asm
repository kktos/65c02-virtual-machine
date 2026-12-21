/* MD <path>: create one ProDOS subdirectory. X/Y point to the shell's argument string. */
				.include	"../../../includes/firmware.asm"
				.include	"../../../includes/prodos.asm"
				.include	"../../../includes/abi.asm"
				.include	"../../includes/stub.calls.asm"
				.include	"../../../includes/shell.intf.asm"

ASCII_MASK		.equ	$7F

				.segment	MD { reloc: true }
				.segment	MD
MD:
				stx		PATH_ARGS
				sty		PATH_ARGS+1
				ldy		#0
				readPath	PathMode::Single | PathMode::Upper, PATH
				bcs		:bad
				cpx		#0
				beq		:bad
				cmp		#sys::CR
				bne		:tail
				lda		(PATH_ARGS)
				and		#ASCII_MASK
				cmp		#'"'
				bne		:create
				bra		:bad
:tail
				iny
				atEnd
				bne		:bad
:create
				prodos::CREATE	CREATEPARMS
:done
				rts
:bad
				lda		#prodos::ERR_BADPATH
				bra		:done

CREATEPARMS:	.res	prodos::CreateParams { path: PATH, fileType: prodos::FT_DIR, storageType: prodos::STORAGE_KIND_DIR }
PATH:			.res	prodos::PATHMAX+1
