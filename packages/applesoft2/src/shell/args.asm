
ARG_SPACE		.equ	resident::SPACE & resident::ASCII_MASK
				.assert	PATH_ARGS == resident::PTR
				.assert	PATH_DEST == resident::HELPPTR

/* PathMode::Single sets N and PathMode::Upper sets V when tested with BIT. */
READ_PATH:
				sta		PATH_MODE
				ldx		#0
				lda		(PATH_ARGS),y
				ora		#HIGHBIT
				cmp		#resident::QUOTE
				beq		:quoted

				lda		#resident::QUOTE
				bit		PATH_MODE
				bpl		:delimiter

				lda		#resident::SPACE
				bra		:delimiter
:quoted
				iny
:delimiter
				sta		PATH_DELIMITER

:read
				lda		(PATH_ARGS),y
				ora		#HIGHBIT
				cmp		#sys::CR
				beq		:end

				cmp		PATH_DELIMITER
				beq		:end

				cpx		#prodos::PATHMAX
				bcs		:limit

				bit		PATH_MODE
				bvc		:store

				jsr		resident::UPPER
:store
				and		#resident::ASCII_MASK
				inx
				sta		resident::PATHBUF,x
				iny
				bra		:read

:limit
				bit		PATH_MODE
				bpl		:trim
				rts
:end
				bit		PATH_MODE
				bmi		:done
:trim
				txa
				beq		:done

				lda		resident::PATHBUF,x
				cmp		#ARG_SPACE
				bne		:done

				dex
				bra		:trim
:done
				stx		resident::PATHBUF
				jmp		stub::COPY_PATH

/* ReadWord: see shell.intf.asm. Scans into the shell's scratch like ReadPath, then copies it out. */
READ_WORD:
				jsr		AT_END			; skips the spaces
				beq		:fail			; nothing but CR
				ldx		#0
:read
				lda		(PATH_ARGS),y
				ora		#HIGHBIT
				cmp		#sys::CR
				beq		:end
				cmp		#resident::SPACE
				beq		:end
				cmp		#'='
				beq		:end
				cpx		#prodos::PATHMAX
				bcs		:fail
				jsr		resident::UPPER
				and		#resident::ASCII_MASK
				inx
				sta		resident::PATHBUF,x
				iny
				bra		:read
:end
				cpx		#0
				beq		:fail			; a word is at least one character
				stx		resident::PATHBUF
				jmp		stub::COPY_PATH
:fail
				sec
				rts

PATH_MODE:		.db		0
PATH_DELIMITER:	.db		0


ARG_ZERO		.equ	'0' & resident::ASCII_MASK
ARG_DOLLAR		.equ	'$' & resident::ASCII_MASK
ARG_HEX_A		.equ	'A' & resident::ASCII_MASK
ARG_UPPER_MASK	.equ	resident::ASCII_MASK & resident::CASE_MASK
DECIMAL_BASE	.equ	10
HEX_LETTERS		.equ	6
NIBBLE_BITS		.equ	4
TIMES8_SHIFTS	.equ	2				; from 2*value to 8*value

/* ReadInt: see shell.intf.asm. Check for overflow as each digit is accumulated. */
READ_INT:
				jsr		AT_END			; skips spaces
				phy						; restore the first non-space offset on failure
				stz		INT_VALUE
				stz		INT_VALUE+1
				stz		INT_SEEN
				stz		INT_HEX
				cmp		#ARG_DOLLAR
				bne		:digit
				inc		INT_HEX
				iny
:digit
				lda		(PATH_ARGS),y
				and		#resident::ASCII_MASK
				sec
				sbc		#ARG_ZERO
				ldx		INT_HEX
				bne		:hex
				cmp		#DECIMAL_BASE
				bcs		:end

				sta		INT_DIGIT
				asl		INT_VALUE		; 2*value
				rol		INT_VALUE+1
				bcs		:overflow

				lda		INT_VALUE
				sta		INT_TIMES8
				lda		INT_VALUE+1
				sta		INT_TIMES8+1
				ldx		#TIMES8_SHIFTS
:times8
				asl		INT_TIMES8
				rol		INT_TIMES8+1
				bcs		:overflow

				dex
				bne		:times8

				lda		INT_VALUE		; 2*value + 8*value
				clc
				adc		INT_TIMES8
				sta		INT_VALUE
				lda		INT_VALUE+1
				adc		INT_TIMES8+1
				sta		INT_VALUE+1
				bcs		:overflow

				lda		INT_VALUE
				clc
				adc		INT_DIGIT
				sta		INT_VALUE
				bcc		:next

				inc		INT_VALUE+1
				beq		:overflow
:next
				inc		INT_SEEN
				iny
				bra		:digit
:hex
				cmp		#DECIMAL_BASE
				bcc		:hexvalue
				lda		(PATH_ARGS),y
				and		#ARG_UPPER_MASK
				sbc		#ARG_HEX_A		; C is set by the base comparison
				cmp		#HEX_LETTERS
				bcs		:end
				adc		#DECIMAL_BASE	; C is clear, so A-F become 10-15
:hexvalue
				ldx		#NIBBLE_BITS
:hexshift
				asl		INT_VALUE
				rol		INT_VALUE+1
				bcs		:overflow
				dex
				bne		:hexshift
				ora		INT_VALUE
				sta		INT_VALUE
				bra		:next
:end
				lda		INT_SEEN
				beq		:overflow		; no digit at all
				plx
				ldx		INT_VALUE
				lda		INT_VALUE+1
				clc
				rts
:overflow
				ply
				sec
				rts

INT_VALUE:		.dw		0
INT_TIMES8:		.dw		0
INT_DIGIT:		.db		0
INT_SEEN:		.db		0
INT_HEX:		.db		0

ARG_CR			.equ	sys::CR & resident::ASCII_MASK

/* AtEnd: see shell.intf.asm. */
AT_END:
				lda		(PATH_ARGS),y
				and		#resident::ASCII_MASK
				cmp		#ARG_SPACE
				bne		:test
				iny
				bra		AT_END
:test
				cmp		#ARG_CR
				rts

/* BinDir: see shell.intf.asm. */
BIN_DIR:
				ldy		BINPATH
				beq		:none
:copy
				lda		BINPATH,y
				sta		(PATH_DEST),y
				dey
				bpl		:copy
				ldx		BINPATH
				clc
				rts
:none
				sec
				rts

/* Usage: see shell.intf.asm. PATH_DEST is the scratch pointer to the text. */
USAGE:
				sta		PATH_DEST
				stx		PATH_DEST+1
				ldx		#0
:prefix
				lda		USAGE_PREFIX,x
				beq		:text
				ora		#HIGHBIT
				jsr		sys::COUT
				inx
				bra		:prefix
:text
				ldy		#0
:char
				lda		(PATH_DEST),y
				beq		:end
				ora		#HIGHBIT
				jsr		sys::COUT
				iny
				bra		:char
:end
				jsr		sys::CROUT
				lda		#0
				rts

USAGE_PREFIX:	.cstr	"USAGE: "

NUM_VALUE:		.res	3
NUM_BITS		.equ	24

/* PrintNumber: see shell.intf.asm. PATH_DEST (low byte) is the field width. Divide by 10 until the quotient is zero, stacking the digits. */
PRINT_NUMBER:
				sta		NUM_VALUE
				stx		NUM_VALUE+1
				sty		NUM_VALUE+2
				cld
				ldy		PATH_DEST
				lda		#0
				pha
:next
				lda		#0
				ldx		#NUM_BITS
:bit
				asl		NUM_VALUE
				rol		NUM_VALUE+1
				rol		NUM_VALUE+2
				rol
				cmp		#DECIMAL_BASE
				bcc		:keep
				sbc		#DECIMAL_BASE
				inc		NUM_VALUE
:keep
				dex
				bne		:bit
				clc
				adc		#ARG_ZERO | HIGHBIT
				pha
				dey
				lda		NUM_VALUE
				ora		NUM_VALUE+1
				ora		NUM_VALUE+2
				bne		:next
:pad
				tya
				beq		:digit			; field filled
				bmi		:digit			; or exceeded
				lda		#resident::SPACE | HIGHBIT
				jsr		sys::COUT
				dey
				bra		:pad
:digit
				pla
				beq		:done
				jsr		sys::COUT
				bra		:digit
:done
				rts
