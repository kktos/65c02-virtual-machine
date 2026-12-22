/*
 * The gap buffer (PLAN.md, Text model): the text before the cursor from BUF_START up to GAPLO, the text after it from
 * GAPHI up to BUF_END. Inserting and deleting at the cursor move one pointer; moving the cursor moves a byte across the
 * gap. BUF_START and BUF_END are pages, so a test for either reads the high byte once the low one is 0.
 */
				.segment	EDITAUX
				.namespace	editor

/**
 * Moves the initial listing to the end of the buffer, copying backward so it can overlap.
 * @in GAPLO - The first byte after the listing at BUF_START.
 * @out GAPLO/GAPHI - The gap at the start of the listing.
 */
REWINDLISTING:
				ldy		GAPLO
				lda		#<BUF_END
				sec
				sbc		GAPLO
				sta		PTR
				sta		GAPHI
				stz		GAPLO
				lda		#>BUF_END
				sbc		#0
				sta		PTR+1			; destination corresponding to offset 0 of the last source page
				sec
				sbc		GAPLO+1
				clc
				adc		#>BUF_START
				sta		GAPHI+1
				tya
				beq		:page
:copy
				dey
				lda		(GAPLO),y
				sta		(PTR),y
				cpy		#0
				bne		:copy
:page
				lda		GAPLO+1
				cmp		#>BUF_START
				beq		:done
				dec		GAPLO+1
				dec		PTR+1
				bra		:copy			; Y wraps to the last byte of a full page
:done
				rts

/**
 * Moves the gap to the text's end: the text after it goes down to GAPLO, the text is then all from BUF_START.
 * @out GAPLO - The text's end.
 * @out GAPHI - BUF_END.
 * @out A,Y - Clobbered.
 */
GAPTOEND:
				lda		GAPHI
				bne		:move
				lda		GAPHI+1
				cmp		#>BUF_END
				beq		:done
:move
				lda		(GAPHI)
				sta		(GAPLO)
				incw	GAPLO
				incw	GAPHI
				bra		GAPTOEND
:done
				rts

/**
 * Moves the gap back from the text's end to a place in the text: the text after it goes up to the buffer's end.
 * @in NUM - The place: GAPLO's new value, at or before GAPLO.
 * @out GAPLO, GAPHI - The gap at NUM.
 * @out A - Clobbered.
 */
GAPTO:
				lda		GAPLO
				cmp		NUM
				bne		:move
				lda		GAPLO+1
				cmp		NUM+1
				beq		:done
:move
				decw	GAPLO
				decw	GAPHI
				lda		(GAPLO)
				sta		(GAPHI)
				bra		GAPTO
:done
				rts

/**
 * Moves the cursor one character left: the character before the gap goes after it.
 * @out C - Set at the text's start (nothing moved).
 * @out A - The character moved.
 */
LEFT1:
				jsr		ATSTART
				bcs		EDGE
				decw	GAPLO
				decw	GAPHI
				lda		(GAPLO)
				sta		(GAPHI)
				clc
				rts

/**
 * Moves the cursor one character right: the character after the gap goes before it.
 * @out C - Set at the text's end (nothing moved).
 * @out A - The character moved.
 */
RIGHT1:
				jsr		PEEKRIGHT
				bcs		EDGE
				sta		(GAPLO)
				incw	GAPLO
				incw	GAPHI
				clc
				rts

/**
 * Reads the character under the cursor.
 * @out C - Set at the text's end.
 * @out A - The character.
 */
PEEKRIGHT:
				lda		GAPHI
				bne		:read
				lda		GAPHI+1
				cmp		#>BUF_END
				beq		EDGE
:read
				lda		(GAPHI)
				clc
				rts

/* The end of the moves that cannot go further. */
EDGE:
				sec
				rts

/**
 * Tells whether the cursor is at the text's start.
 * @out C - Set at the start.
 * @out A - Clobbered.
 */
ATSTART:
				lda		GAPLO
				bne		:no
				lda		GAPLO+1
				cmp		#>BUF_START
				beq		EDGE
:no
				clc
				rts

/**
 * Inserts a character at the cursor, before it.
 * @in A - The character.
 * @out C - Set when the buffer is full (nothing inserted).
 * @out X - Clobbered.
 */
INSERT:
				ldx		GAPLO
				cpx		GAPHI
				bne		:insert
				ldx		GAPLO+1
				cpx		GAPHI+1
				beq		EDGE
:insert
				sta		(GAPLO)
				incw	GAPLO
				clc
				rts

/**
 * Deletes the character before the cursor.
 * @out C - Set at the text's start (nothing deleted).
 * @out A - Clobbered.
 */
DELLEFT:
				jsr		ATSTART
				bcs		EDGE
				decw	GAPLO
				clc
				rts

/**
 * Deletes the character under the cursor.
 * @out C - Set at the text's end (nothing deleted).
 * @out A - Clobbered.
 */
DELRIGHT:
				jsr		PEEKRIGHT
				bcs		EDGE
				incw	GAPHI
				clc
				rts

/**
 * Moves PTR, in the text before the gap, back to the start of its line.
 * @out A - Clobbered.
 */
LINESTART:
				lda		PTR
				bne		:back
				lda		PTR+1
				cmp		#>BUF_START
				beq		:done
:back
				decw	PTR
				lda		(PTR)
				cmp		#CR
				bne		LINESTART
				incw	PTR
:done
				rts

/**
 * The column of PTR, in the text before the gap: its distance from its line's start.
 * @out A,X - The column, low/high.
 * @out PTR - The line's start.
 */
LINECOL:
				copyw	PTR, NUM
				jsr		LINESTART
				lda		NUM
				sec
				sbc		PTR
				tay
				lda		NUM+1
				sbc		PTR+1
				tax
				tya
				rts

/**
 * The cursor's column, counted in the text.
 * @out A,X - The column, low/high.
 */
COLSCAN:
				copyw	GAPLO, PTR
				bra		LINECOL

/**
 * The length of the line before the cursor's, when the cursor is at its line's start (after a CR).
 * @out A,X - The length, low/high.
 */
PREVLEN:
				copyw	GAPLO, PTR
				decw	PTR				; the CR
				bra		LINECOL

/**
 * The number of characters from the cursor to its line's end.
 * @out A,X - The count, low/high.
 * @out C - Set when the line is the last one (no CR ends it).
 */
RESTLEN:
				copyw	GAPHI, PTR
				bra		COUNTLINE

/**
 * The length of the line after the cursor's, when the cursor is on its line's CR.
 * @out A,X - The length, low/high.
 */
NEXTLEN:
				copyw	GAPHI, PTR
				incw	PTR				; past the CR
				bra		COUNTLINE

/**
 * The length of the cursor's line.
 * @out A,X - The length, low/high.
 */
LINELEN:
				jsr		RESTLEN
				clc
				adc		CURCOL
				tay
				txa
				adc		CURCOL+1
				tax
				tya
				rts

/**
 * Counts the characters from PTR, after the gap, to the line's CR or the text's end.
 * @out A,X - The count, low/high.
 * @out C - Set when the text's end came first.
 */
COUNTLINE:
				ldx		#0
				ldy		#0
:char
				lda		PTR
				bne		:read
				lda		PTR+1
				cmp		#>BUF_END
				beq		:end
:read
				lda		(PTR)
				cmp		#CR
				beq		:line
				iny
				bne		:advance
				inx
:advance
				incw	PTR
				bra		:char
:line
				tya
				clc
				rts
:end
				tya
				sec
				rts

/**
 * The next character of the text from PTR, across the gap.
 * @out C - Set at the text's end.
 * @out A - The character.
 */
NEXTCHAR:
				lda		PTR
				cmp		GAPLO
				bne		:end
				lda		PTR+1
				cmp		GAPLO+1
				bne		:end
				copyw	GAPHI, PTR		; at the gap: the text goes on after it
:end
				lda		PTR
				bne		:read
				lda		PTR+1
				cmp		#>BUF_END
				beq		:edge
:read
				lda		(PTR)
				incw	PTR
				clc
				rts
:edge
				sec
				rts

				.end	namespace
