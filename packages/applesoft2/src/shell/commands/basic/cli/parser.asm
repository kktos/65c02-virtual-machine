				.segment	BASIC
				.namespace	parser

CASE_BIT		.equ	'a' ^ 'A'

/* Normalize the input bytes and find the command start. X is also the shell lookup's input. */
NORMALIZE:
				ldx		#0
:byte
				lda		sys::IBUF,x
				ora		#HIGHBIT
				sta		sys::IBUF,x
				inx
				cmp		#sys::CR
				bne		:byte
				ldx		#0
				jsr		SKIP_SPACES
				stx		ARG_OFFSET
				cmp		#sys::CR
				rts

/* Carry set on a match, with Y at the handler and ARG_OFFSET at its arguments. */
MATCH:
				ldy		#0
:next
				ldx		ARG_OFFSET
				lda		COMMANDS,y
				beq		:miss
:compare
				lda		sys::IBUF,x
				jsr		UPPER
				eor		COMMANDS,y
				asl						; C marks the last letter, Z means the ASCII bits match
				bne		:skip
				inx
				iny
				bcc		:compare

				cpy		#CMD_PRNUM+.len("PR#")-COMMANDS
				beq		:hit			; PR# also accepts its slot immediately after the name
				lda		sys::IBUF,x
				cmp		#sys::CR
				beq		:hit
				cmp		#' '
				beq		:hit
				cmp		#'"'
				beq		:hit
				bra		:skiphandler
:skip
				dey
:skipname
				iny
				lda		COMMANDS,y
				bmi		:skipname
				iny
:skiphandler
				iny
				iny
				bra		:next
:hit
				stx		ARG_OFFSET
				sec
				rts
:miss
				clc
				rts

/* Uppercase a built-in's arguments, leaving X at its handler offset. */
UPPER_ARGS:
				ldx		ARG_OFFSET
:next
				lda		sys::IBUF,x
				cmp		#sys::CR
				beq		:done
				jsr		UPPER
				sta		sys::IBUF,x
				inx
				bra		:next
:done
				tya
				tax
				rts

UPPER:
				cmp		#'a'
				bcc		DONE
				cmp		#'z'+1
				bcs		DONE
				eor		#CASE_BIT
DONE:
				rts

SKIP_SPACES:
				lda		sys::IBUF,x
				cmp		#' '
				bne		DONE
				inx
				bra		SKIP_SPACES

/* Use the monitor input line and BASIC's argument offset with the shell scanner services. */
POINT_AT_ARGS:
				.assert	.lobyte(sys::IBUF) == 0, "the monitor input line is page-aligned"
				stz		PATH_ARGS
				lda		#>sys::IBUF
				sta		PATH_ARGS+1
				ldy		ARG_OFFSET
				rts

ARG_OFFSET:		.db		0

				.end	namespace
