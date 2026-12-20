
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
				bra		:read
:next
				iny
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
				bra		:next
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

PATH_MODE:		.db		0
PATH_DELIMITER:	.db		0

