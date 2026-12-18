/* Shell command entry: A = argument length, X/Y = low/high address. */
				.include	"../../../includes/firmware.asm"
				.include	"../../../includes/abi.asm"

ARGPTR			.equ	$06				; shell commands may use $06/$07 as scratch
CHAR_HIGH_BIT	.equ	$80

				.segment	ECHO { start: SHELL_COMMAND_ORG, size: 0 }
				.segment	ECHO
ECHO:
				stx		ARGPTR
				sty		ARGPTR+1
				tax
				ldy		#0
:more
				cpx		#0
				beq		:done
				lda		(ARGPTR),y
				ora		#CHAR_HIGH_BIT
				jsr		sys::COUT
				iny
				dex
				bra		:more
:done
				jsr		sys::CROUT
				lda		#0
				rts
