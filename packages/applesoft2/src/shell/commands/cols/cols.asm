/* COLS 40|80: the 40 or the 80 columns, through the 80-column firmware (slot 3). A = argument length, X/Y = its address. */
				.include	"../../../includes/firmware.asm"
				.include	"../../../includes/abi.asm"
				.include	"../../../includes/charmap.asm"
				.include	"../../includes/stubcalls.asm"
				.include	"../../../includes/shell.intf.asm"
				.option		charmap coutChar

COLS_40			.equ	40
COLS_80			.equ	80
CHAR_HIGH_BIT	.equ	$80
CARD_SLOT		.equ	3				; the 80-column firmware's slot
CTRL_U			.equ	$15				; the firmware's way out of the 80 columns, back to the 40

				.segment	COLS { reloc: true }
				.segment	COLS
COLS:
				stx		PATH_ARGS
				sty		PATH_ARGS+1
				ldy		#0
				readInt
				bcs		:usage
				cmp		#0
				bne		:usage			; more than 255
				cpx		#COLS_80
				beq		:eighty
				cpx		#COLS_40
				bne		:usage
				jsr		:end			; nothing after the number
				bne		:usage
				jsr		:firmware		; the firmware on, then out of it: it restores the 40-column output and input
				lda		#CTRL_U|CHAR_HIGH_BIT
				jsr		sys::COUT
				bra		:ok
:eighty
				jsr		:end
				bne		:usage
				jsr		:firmware
:ok
				lda		#0
				rts
:end
				lda		(PATH_ARGS),y
				ora		#CHAR_HIGH_BIT
				cmp		#' '
				bne		:endchar
				iny
				bra		:end
:endchar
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
