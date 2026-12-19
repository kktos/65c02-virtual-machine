/* Shell command entry: A = argument length, X/Y = low/high address.
   A relocatable command (aux type $0000, see the linker script): the shell loads it where it fits below HIMEM and adds
   the load page to each address the table at the end of the file lists. The header is a BRK (the code never runs without
   its relocation), a version and the offset of the table; the entry follows. */
				.include	"../../../includes/firmware.asm"
				.include	"../../../includes/abi.asm"

ARGPTR			.equ	$06				; shell commands may use $06/$07 as scratch
CHAR_HIGH_BIT	.equ	$80

				.segment	ECHO { reloc: true }
				.segment	ECHO
				.db		RELOC_TRAP, RELOC_VERSION
				.dw		.sizeof(ECHO)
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
