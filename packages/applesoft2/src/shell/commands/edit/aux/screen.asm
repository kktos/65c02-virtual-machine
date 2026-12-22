/*
 * The screen (PLAN.md, Screen): each row is built in LINEBUF, as screen codes, then written to the text page, the
 * even columns in its aux half and the odd ones in its main half (80STORE on: PAGE2 picks the half). Moving the
 * cursor without scrolling updates its old and new cells. A one-line scroll can shift existing screen rows and
 * draw the newly visible row. Typing redraws the active row. Only the cursor's row scrolls horizontally.
 */
				.segment	EDITAUX
				.namespace	editor

TEXT_PAGE		.equ	$0400
SCREEN_ROWS		.equ	24
SCREEN_COLS		.equ	80
HALF_COLS		.equ	SCREEN_COLS/2	; the columns of each half of the text page
ROW_GROUP		.equ	8				; rows 0-7, 8-15, 16-23 interleave
ROW_STRIDE		.equ	$80				; from a row to the next in a group
GROUP_STRIDE	.equ	HALF_COLS		; from a group to the next
STATUS_ROW		.equ	0
FIRST_TEXT_ROW	.equ	1
LAST_TEXT_ROW	.equ	22
MESSAGE_ROW		.equ	23
TEXT_ROWS		.equ	LAST_TEXT_ROW-FIRST_TEXT_ROW+1

/* Screen codes of the alternate set: bit 7 normal; inverse below $40, and for $40-$5F (upper case) at $00-$1F. */
UPPER_FIRST		.equ	$40
LOWER_FIRST		.equ	$60
INVERSE_UPPER	.equ	$3F				; the mask from an upper case character to its inverse code
BLANK			.equ	SPACE|HIGHBIT

				.function	rowAddress(row) = TEXT_PAGE + (row & (ROW_GROUP-1))*ROW_STRIDE + .floor(row/ROW_GROUP)*GROUP_STRIDE
				.const	POWERS_OF_TEN = [10000, 1000, 100, 10, 1]

/**
 * Redraws the view, moving it first so that the cursor is in it.
 */
REDRAW:
				ldx		CURROW
				stx		OLDROW
				copyw	HSCROLL, OLDSCROLL
				copyw	TOPLINE, OLDTOP
				jsr		SCROLLVIEW
				bit		REFLOW
				bmi		:window
				lda		TOPLINE
				sec
				sbc		OLDTOP
				tax
				lda		TOPLINE+1
				sbc		OLDTOP+1
				bne		:back
				txa
				beq		:sameview
				cpx		#1
				bne		:window
				jsr		CANSHIFT
				bne		:window
				jsr		RESTORECURSOR
				jsr		SHIFTUP
				bra		:active
:back
				cmp		#$FF
				bne		:window
				cpx		#$FF
				bne		:window
				jsr		CANSHIFT
				bne		:window
				jsr		RESTORECURSOR
				jsr		SHIFTDOWN
				bra		:active
:sameview
				lda		CURROW
				cmp		OLDROW
				bne		:otherrow
				bit		DIRTYROW
				bmi		:active
				lda		HSCROLL
				cmp		OLDSCROLL
				bne		:active
				lda		HSCROLL+1
				cmp		OLDSCROLL+1
				beq		:cursor
:active
				copyw	GAPLO, PTR
				jsr		LINESTART
				ldx		CURROW
				jsr		DRAWROW
				bra		:bars
:otherrow
				lda		OLDSCROLL
				ora		OLDSCROLL+1
				ora		HSCROLL
				ora		HSCROLL+1
				bne		:window			; horizontal scrolling follows the cursor to its new row
:cursor
				jsr		MOVECURSOR
				bra		:bars
:window
				stz		REFLOW
				jsr		FINDTOP
				ldx		#FIRST_TEXT_ROW
:row
				jsr		DRAWROW
				ldx		ROW
				inx
				cpx		#LAST_TEXT_ROW+1
				bcc		:row
:bars
				stz		DIRTYROW
				jsr		POLLKEY
				jsr		STATUS
				jmp		MESSAGELINE

/**
 * Draws a text row, polling the keyboard between rows.
 * @in X - The screen row.
 * @in PTR - The start of its text, advanced to the next line.
 */
DRAWROW:
				stx		ROW
				jsr		POLLKEY
				ldx		ROW
				stz		SKIP
				stz		SKIP+1
				cpx		CURROW
				bne		:fill
				copyw	HSCROLL, SKIP
:fill
				jsr		FILLROW
				ldx		ROW
				cpx		CURROW
				bne		:blit
				jsr		PUTCURSOR
:blit
				ldx		ROW
				jmp		BLIT

/**
 * Moves the view so that the cursor's line is on a text row, and sets CURROW and HSCROLL.
 */
SCROLLVIEW:
				lda		CURLINE
				cmp		TOPLINE
				lda		CURLINE+1
				sbc		TOPLINE+1
				bcs		:below
				copyw	CURLINE, TOPLINE	; above the view: at its top
:below
				lda		CURLINE
				sec
				sbc		TOPLINE
				tax
				lda		CURLINE+1
				sbc		TOPLINE+1
				bne		:follow
				cpx		#TEXT_ROWS
				bcc		:row
:follow
				lda		CURLINE			; below the view: at its bottom
				sec
				sbc		#TEXT_ROWS-1
				sta		TOPLINE
				lda		CURLINE+1
				sbc		#0
				sta		TOPLINE+1
				ldx		#TEXT_ROWS-1
:row
				txa
				clc
				adc		#FIRST_TEXT_ROW
				sta		CURROW
				lda		CURCOL
				sec
				sbc		#SCREEN_COLS-1
				tax
				lda		CURCOL+1
				sbc		#0
				bcs		:scroll
				ldx		#0
				txa
:scroll
				stx		HSCROLL
				sta		HSCROLL+1
				rts

/**
 * Points PTR at the start of the view's first line: back from the cursor, as many lines as the cursor's row is below
 * the first text row. Those lines are all before the gap.
 */
FINDTOP:
				copyw	GAPLO, PTR
				lda		CURROW
				sec
				sbc		#FIRST_TEXT_ROW
				tax
:line
				phx
				jsr		POLLKEY
				plx
				jsr		LINESTART
				dex
				bmi		:done
				decw	PTR				; the CR of the line before
				bra		:line
:done
				rts

/**
 * Fills LINEBUF with the line at PTR, and moves PTR to the next line. Past the text's end, the row is blank.
 * @in SKIP - How many of the line's characters to skip (the horizontal scroll).
 */
FILLROW:
				ldy		#0
:next
				pollAtBoundary	PTR
				jsr		NEXTCHAR
				bcs		PADROW
				cmp		#CR
				beq		PADROW
				pha
				lda		SKIP
				ora		SKIP+1
				beq		:put
				decw	SKIP
				pla
				bra		:next
:put
				pla
				cpy		#SCREEN_COLS
				bcs		:next			; past the screen's edge
				ora		#HIGHBIT
				sta		LINEBUF,y
				iny
				bra		:next

/**
 * Fills the rest of LINEBUF with spaces.
 * @in Y - The first column to fill.
 */
PADROW:
				lda		#BLANK
:fill
				cpy		#SCREEN_COLS
				bcs		:done
				sta		LINEBUF,y
				iny
				bra		:fill
:done
				rts

/**
 * Shows the cursor in LINEBUF, saving the normal screen code for when the cursor moves.
 */
PUTCURSOR:
				lda		CURCOL
				sec
				sbc		HSCROLL
				tax
				stx		CURSORCOL
				lda		LINEBUF,x
				sta		CURSORCHAR
				jsr		INVERSE
				sta		LINEBUF,x
				rts

/**
 * Restores the old cursor cell and inverts the new one on the text page.
 */
MOVECURSOR:
				jsr		RESTORECURSOR
				lda		CURCOL
				sec
				sbc		HSCROLL
				sta		CURSORCOL
				ldx		CURROW
				jsr		CURSORCELL
				lda		(SCREEN),y
				sta		CURSORCHAR
				jsr		INVERSE
				sta		(SCREEN),y
				sta		io::PAGE2OFF
				rts

/**
 * Restores the old cursor cell before moving it or shifting the screen rows.
 */
RESTORECURSOR:
				ldx		OLDROW
				lda		CURSORCOL
				jsr		CURSORCELL
				lda		CURSORCHAR
				sta		(SCREEN),y
				rts

/**
 * Checks whether the old cursor row is already drawn at its unscrolled width.
 * @out Z - Set if its screen cells can be reused.
 */
CANSHIFT:
				lda		OLDSCROLL
				ora		OLDSCROLL+1
				rts

/**
 * Shifts the overlapping text rows in both halves of the text page, one byte column at a time.
 * @param first - The first destination row to copy.
 * @param step - The signed distance from a destination row to its source row. Copy in this order to avoid overlap.
 */
				.macro	shiftRows first, step
					sta		io::PAGE2ON
					jsr		:half
					sta		io::PAGE2OFF
:half
					ldy		#HALF_COLS-1
:column
					jsr		POLLKEY
					.repeat	TEXT_ROWS-1 AS i FROM 0
						lda		rowAddress(first+(i+1)*step),y
						sta		rowAddress(first+i*step),y
					.end
					dey
					bmi		:done
					jmp		:column
:done
					rts
				.end

/**
 * Shifts text rows toward the top, leaving the bottom row for the new cursor line.
 */
SHIFTUP:
				shiftRows	FIRST_TEXT_ROW, 1

/**
 * Shifts text rows toward the bottom, leaving the top row for the new cursor line.
 */
SHIFTDOWN:
				shiftRows	LAST_TEXT_ROW, -1

/**
 * Selects the text page half and offset for a single cell.
 * @in X - The screen row.
 * @in A - The screen column.
 * @out SCREEN,Y - The row address and byte offset.
 */
CURSORCELL:
				lsr
				tay
				bcs		:main
				sta		io::PAGE2ON
				bra		SCREENROW
:main
				sta		io::PAGE2OFF

/**
 * Looks up a row's address in the text page.
 * @in X - The screen row.
 * @out SCREEN - The row address.
 */
SCREENROW:
				lda		ROWLO,x
				sta		SCREEN
				lda		ROWHI,x
				sta		SCREEN+1
				rts

/**
 * The inverse screen code of a normal one.
 * @in A - The normal code (bit 7 set).
 * @out A - The inverse code.
 */
INVERSE:
				and		#ASCII_MASK
				cmp		#UPPER_FIRST
				bcc		:done
				cmp		#LOWER_FIRST
				bcs		:done
				and		#INVERSE_UPPER
:done
				rts

/**
 * Writes LINEBUF to a row of the screen.
 * @in X - The row.
 */
BLIT:
				jsr		SCREENROW
				sta		io::PAGE2ON		; the even columns
				ldx		#0
				jsr		:half
				sta		io::PAGE2OFF	; the odd ones
				ldx		#1
:half
				ldy		#0
:column
				lda		LINEBUF,x
				sta		(SCREEN),y
				inx
				inx
				iny
				cpy		#HALF_COLS
				bcc		:column
				rts

/* The status bar, in inverse: POS followed by column and line (from 1), * once modified, and free bytes. */
STATUS:
				ldy		#0
				ldx		#TXTPOS-TEXTS
				jsr		PUTTEXT
				lda		CURCOL
				clc
				adc		#1
				sta		NUM
				lda		CURCOL+1
				adc		#0
				sta		NUM+1
				jsr		PUTNUM
				lda		#BLANK
				sta		LINEBUF,y
				iny
				lda		CURLINE
				clc
				adc		#1
				sta		NUM
				lda		CURLINE+1
				adc		#0
				sta		NUM+1
				jsr		PUTNUM
				lda		MODIFIED
				beq		:free
				ldx		#TXTMODIFIED-TEXTS
				jsr		PUTTEXT
:free
				ldx		#TXTFREE-TEXTS
				jsr		PUTTEXT
				lda		GAPHI
				sec
				sbc		GAPLO
				sta		NUM
				lda		GAPHI+1
				sbc		GAPLO+1
				sta		NUM+1
				jsr		PUTNUM
				jsr		PADROW
				ldx		#SCREEN_COLS-1
:inverse
				lda		LINEBUF,x
				jsr		INVERSE
				sta		LINEBUF,x
				dex
				bpl		:inverse
				ldx		#STATUS_ROW
				jmp		BLIT

/* The message row: MESSAGE's text, or blank. */
MESSAGELINE:
				ldy		#0
				ldx		MESSAGE
				beq		:pad
				jsr		PUTTEXT
:pad
				jsr		PADROW
				ldx		#MESSAGE_ROW
				jmp		BLIT

/**
 * Copies a text of TEXTS to LINEBUF.
 * @in X - Its offset in TEXTS.
 * @in Y - The column.
 * @out Y - The column after it.
 */
PUTTEXT:
				lda		TEXTS,x
				beq		:done
				ora		#HIGHBIT
				sta		LINEBUF,y
				inx
				iny
				bra		PUTTEXT
:done
				rts

/**
 * Writes NUM in decimal to LINEBUF, with no leading zero.
 * @in Y - The column.
 * @out Y - The column after it.
 */
PUTNUM:
				ldx		#0
				stz		LEAD
:power
				lda		#'0'
				sta		DIGIT
:subtract
				lda		NUM
				sec
				sbc		POWERSLO,x
				pha
				lda		NUM+1
				sbc		POWERSHI,x
				bcc		:digit
				sta		NUM+1
				pla
				sta		NUM
				inc		DIGIT
				bra		:subtract
:digit
				pla
				lda		DIGIT
				cpx		#.len(POWERS_OF_TEN)-1
				beq		:put			; the units, even 0
				cmp		#'0'
				bne		:put
				bit		LEAD
				bpl		:skip
:put
				ora		#HIGHBIT
				sta		LINEBUF,y
				iny
				lda		#FLAG_ON
				sta		LEAD
:skip
				inx
				cpx		#.len(POWERS_OF_TEN)
				bcc		:power
				rts

POWERSLO:
				.for	power of POWERS_OF_TEN
					.db		.lobyte(power)
				.end
POWERSHI:
				.for	power of POWERS_OF_TEN
					.db		.hibyte(power)
				.end

ROWLO:
				.repeat	SCREEN_ROWS AS row FROM 0
					.db		.lobyte(rowAddress(row))
				.end
ROWHI:
				.repeat	SCREEN_ROWS AS row FROM 0
					.db		.hibyte(rowAddress(row))
				.end

/* The texts of the status bar and the messages: MESSAGE holds an offset, so none is at 0. */
TEXTS:			.db		0
TXTPOS:			.cstr	"EDIT   POS "
TXTMODIFIED:	.cstr	"   *"
TXTFREE:		.cstr	"   FREE "
MSGLONG:		.cstr	"LINE TOO LONG"
MSGFULL:		.cstr	"NO ROOM LEFT"
MSGDISCARD:		.cstr	"QUIT WITHOUT SAVING? (Y/N)"
MSGSAVED:		.cstr	"SAVED"
MSGNOSAVE:		.cstr	"OPEN FROM BASIC TO SAVE"
MSGSYNTAX:		.cstr	"SYNTAX ERROR"
MSGLINENUM:		.cstr	"BAD LINE NUMBER"
MSGTARGET:		.cstr	"HEX LINE NUMBER"
MSGHEX:			.cstr	"BAD HEX NUMBER"
MSGDEFINT:		.cstr	"BAD DEFINT"
MSGNAMES:		.cstr	"TOO MANY VARIABLES"
MSGLINES:		.cstr	"TOO MANY LINES"
MSGMEMORY:		.cstr	"OUT OF MEMORY"
MSGOVERFLOW:	.cstr	"OVERFLOW"
				.assert	.pc-TEXTS <= PAGE_SIZE, "MESSAGE holds an offset in TEXTS: a byte"

CURROW:			.db		0				; the cursor's screen row
OLDROW:			.db		0				; the cursor's screen row before SCROLLVIEW
OLDTOP:			.dw		0				; the first line before SCROLLVIEW
OLDSCROLL:		.dw		0				; the horizontal scroll before SCROLLVIEW
CURSORCOL:		.db		0				; the column of the inverse cell on the screen
CURSORCHAR:		.db		0				; the normal screen code in that cell
REFLOW:			.db		0				; FLAG_ON when the text rows need a full redraw
DIRTYROW:		.db		0				; FLAG_ON when the active row's text changed
HSCROLL:		.dw		0				; the columns of the cursor's line scrolled out on the left
ROW:			.db		0
SKIP:			.dw		0
LEAD:			.db		0				; FLAG_ON once a digit is written
DIGIT:			.db		0
LINEBUF:		.res	SCREEN_COLS

				.end	namespace
