/* COLS 40|80: the 40 or the 80 columns, through the 80-column firmware (slot 3). A = argument length, X/Y = its address. */
				.include	"../../../includes/firmware.asm"
				.include	"../../../includes/abi.asm"
				.include	"../../../includes/charmap.asm"
				.option		charmap coutChar

ARGPTR			.equ	$06				; shell commands may use $06/$07 as scratch
CHAR_HIGH_BIT	.equ	$80
CARD_SLOT		.equ	3				; the 80-column firmware's slot
CTRL_U			.equ	$15				; the firmware's way out of the 80 columns, back to the 40

				.segment	COLS { reloc: true }
				.segment	COLS
COLS:
				stx		ARGPTR
				sty		ARGPTR+1
				ldy		#$FF
:skip
				iny
				lda		(ARGPTR),y
				ora		#CHAR_HIGH_BIT
				cmp		#' '
				beq		:skip
				cmp		#'8'
				beq		:eighty
				cmp		#'4'
				bne		:usage

				iny
				lda		(ARGPTR),y
				ora		#CHAR_HIGH_BIT
				cmp		#'0'
				bne		:usage

				jsr		:end			; "40" and nothing after it
				bne		:usage

				jsr		:firmware		; the firmware on, then out of it: it restores the 40-column output and input
				lda		#CTRL_U|CHAR_HIGH_BIT
				jsr		sys::COUT
				bra		:ok
:eighty
				iny
				lda		(ARGPTR),y
				ora		#CHAR_HIGH_BIT
				cmp		#'0'
				bne		:usage

				jsr		:end
				bne		:usage

				jsr		:firmware
:ok
				lda		#0
				rts
:end
				iny
				lda		(ARGPTR),y
				ora		#CHAR_HIGH_BIT
				cmp		#' '
				beq		:end
				cmp		#sys::CR
				rts
:firmware
				lda		#CARD_SLOT
				jsr		sys::OUTPORT
				lda		#CARD_SLOT
				jmp		sys::INPORT
:usage
				ldx		#0
:text
				lda		MSGUSAGE,x
				beq		:crout
				jsr		sys::COUT
				inx
				bra		:text
:crout
				jsr		sys::CROUT
				bra		:ok

MSGUSAGE:		.cstr	"USAGE: COLS 40|80"
