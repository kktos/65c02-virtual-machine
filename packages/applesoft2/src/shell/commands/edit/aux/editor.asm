/*
 * EDIT.AUX: the editor (PLAN.md, The editor), in aux RAM. The stub's crossing (AUXENTERADDR) enters it at EDITOR with
 * RAMRD and RAMWRT on, ALTZP off (main zero page and stack) and the interrupts masked; it leaves by AUXLEAVEADDR.
 *   - the text: a gap buffer (buffer.asm) from BUF_START to BUF_END, lines ended by CR, characters without bit 7;
 *   - the screen (screen.asm): drawn on the text page directly, the status bar on row 0, the text on rows 1-22,
 *     messages on row 23;
 *   - the keys: below; Open-Apple S saves (save.asm).
 */
				.segment	EDITAUX
				.namespace	editor

/* The zero page (main's, saved by BIN/EDIT): pointers only. */
GAPLO			.equ	EDIT_ZP			; the gap's first byte: the text before the cursor ends here
GAPHI			.equ	EDIT_ZP+2		; the first byte after the gap: the text after the cursor starts here
PTR				.equ	EDIT_ZP+4		; a reader in the text
SCREEN			.equ	EDIT_ZP+6		; a text row's address
NUM				.equ	EDIT_ZP+8		; a number to print, a mark in the text
				.assert	NUM+2 <= EDIT_ZP+EDIT_ZP_SIZE, "the editor's zero page outgrows the save area"

/* Characters and keys */
CR				.equ	$0D
ESC				.equ	$1B
CTRL_D			.equ	$04				; delete right
CTRL_Y			.equ	$19				; delete the line
DEL				.equ	$7F				; the Delete key: delete left, and the first non-printable character
KEY_LEFT		.equ	$08
KEY_RIGHT		.equ	$15
KEY_UP			.equ	$0B
KEY_DOWN		.equ	$0A
SPACE			.equ	' '
ASCII_MASK		.equ	$7F
CASE_MASK		.equ	$DF				; lower case to upper
LINE_MAX		.equ	239				; the longest line Applesoft takes
KEY_SLOTS		.equ	32				; power of two, one slot kept empty
KEY_MASK		.equ	KEY_SLOTS-1
KEY_POLL_STEP	.equ	32				; poll every 32 bytes while walking through text

/* A state flag: 0 off, FLAG_ON on (tested by BIT/N) */
FLAG_ON			.equ	$80

/* Words: 16-bit helpers. */
/**
 * Increments a word.
 * @param word - Its address.
 */
				.macro	incw word
					inc		word
					bne		:+
					inc		word+1
:
				.end

/**
 * Decrements a word.
 * @param word - Its address.
 * @out A - Clobbered.
 */
				.macro	decw word
					lda		word
					bne		:+
					dec		word+1
:
					dec		word
				.end

/**
 * Copies a word.
 * @param from - The source.
 * @param to - The destination.
 * @out A - Clobbered.
 */
				.macro	copyw from, to
					lda		from
					sta		to
					lda		from+1
					sta		to+1
				.end

/**
 * Shows a message on the message row until the next key.
 * @param text - Its label in TEXTS.
 * @out A - Clobbered.
 */
				.macro	say text
					lda		#text-TEXTS
					sta		MESSAGE
				.end

/**
 * Polls the keyboard when the low byte of a text pointer reaches a multiple of KEY_POLL_STEP.
 * @param pointer - The text pointer.
 * @out A,X - Clobbered.
 */
				.macro	pollAtBoundary pointer
					lda		pointer
					and		#KEY_POLL_STEP-1
					bne		:+
					jsr		POLLKEY
:
				.end

/* The entry, from the crossing. */
EDITOR:
				cld
				sta		io::STORE80ON	; PAGE2 picks the text page's half
				sta		io::ALTCHARON	; inverse upper and lower case
				jsr		REWINDLISTING
				stz		CURLINE
				stz		CURLINE+1
				stz		TOPLINE
				stz		TOPLINE+1
				stz		CURCOL
				stz		CURCOL+1
				stz		GOALCOL
				stz		GOALCOL+1
				stz		MODIFIED
				stz		MESSAGE
				stz		QUIT
				stz		SAVE_PENDING
				stz		KEYHEAD
				stz		KEYTAIL
				lda		#FLAG_ON
				sta		REFLOW			; redraw the first view
				bit		io::KBDSTRB		; a key typed before the command is not the editor's
/** Continues the editing loop after entry or a save. */
EDITLOOP:
				jsr		REDRAW
				jsr		NEXTKEY
				stz		MESSAGE			; seen: gone with the key
				jsr		DOKEY
				bit		SAVE_PENDING
				bpl		:checkQuit
				jmp		REQUESTSAVE
:checkQuit
				bit		QUIT
				bpl		EDITLOOP
				sta		io::PAGE2OFF
				ldy		#EditRequest::Exit
				jmp		AUXLEAVEADDR

/**
 * Takes the oldest buffered key, waiting if needed.
 * @out A - The key, without bit 7.
 * @out OAPPLE - Bit 7 set when Open-Apple was down.
 */
NEXTKEY:
				ldx		KEYHEAD
				cpx		KEYTAIL
				bne		TAKEKEY
GETKEY:
				jsr		POLLKEY
				ldx		KEYHEAD
				cpx		KEYTAIL
				beq		GETKEY
TAKEKEY:
				lda		KEYBUF,x
				sta		OAPPLE
				inx
				txa
				and		#KEY_MASK
				sta		KEYHEAD
				lda		OAPPLE
				and		#ASCII_MASK
				rts

/**
 * Buffers a waiting key during screen or cursor work. Leave the strobe alone when the queue is full.
 * @out A,X - Clobbered.
 */
POLLKEY:
				lda		KEYTAIL
				inc
				and		#KEY_MASK
				cmp		KEYHEAD
				beq		:done
				pha
				lda		io::KBD
				bpl		:empty
				bit		io::BUTN0
				bmi		:store			; bit 7 records Open-Apple
				and		#ASCII_MASK
:store
				bit		io::KBDSTRB
				ldx		KEYTAIL
				sta		KEYBUF,x
				pla
				sta		KEYTAIL
:done
				rts
:empty
				pla
				rts

/**
 * Does what a key says. A key the tables do not have types itself when it is printable; else it is ignored. A move
 * other than up and down sets the column up and down aim at.
 * @in A - The key.
 */
DOKEY:
				stz		VERTICAL
				jsr		:run
				bit		VERTICAL
				bmi		:done
				copyw	CURCOL, GOALCOL
:done
				rts
:run
				bit		OAPPLE
				bpl		:plain
				ldx		#OAKEYS_COUNT-1
:oapple
				cmp		OAKEYS,x
				beq		:oafound
				dex
				bpl		:oapple
:plain
				ldx		#KEYS_COUNT-1
:key
				cmp		KEYS,x
				beq		:found
				dex
				bpl		:key
				cmp		#SPACE
				bcc		:done
				cmp		#DEL
				bcs		:done
				jmp		TYPECHAR
:found
				txa
				asl
				tax
				jmp		(KEYHANDLERS,x)
:oafound
				txa
				asl
				tax
				jmp		(OAHANDLERS,x)

KEYS:			.db		KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN, CR, DEL, CTRL_D, CTRL_Y, ESC
KEYS_COUNT		.equ	.pc-KEYS
KEYHANDLERS:	.dw		LEFTKEY, RIGHTKEY, UPKEY, DOWNKEY, NEWLINE, DELLEFTKEY, DELRIGHTKEY, DELLINE, ESCKEY
				.assert	.pc-KEYHANDLERS == 2*KEYS_COUNT

/* With Open-Apple: < and > also unshifted, as , and . ; S in either case */
OAKEYS:			.db		KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN, '<', ',', '>', '.', 'S', 's'
OAKEYS_COUNT	.equ	.pc-OAKEYS
OAHANDLERS:		.dw		LINEHOME, LINEEND, PAGEUP, PAGEDOWN, TOP, TOP, BOTTOM, BOTTOM, SAVEKEY, SAVEKEY
				.assert	.pc-OAHANDLERS == 2*OAKEYS_COUNT

/**
 * Types a character at the cursor.
 * @in A - The character.
 */
TYPECHAR:
				pha
				jsr		LINELEN
				cpx		#1
				bcs		:limit
				cmp		#LINE_MAX
:limit
				pla
				bcs		LONGLINE
				jsr		INSERT
				bcs		FULL
				incw	CURCOL
MODIFY:
				lda		#FLAG_ON
				sta		MODIFIED
				sta		DIRTYROW
				rts
LONGLINE:
				say		MSGLONG
				rts
FULL:
				say		MSGFULL
				rts

/* Return: splits the line at the cursor. */
NEWLINE:
				lda		#CR
				jsr		INSERT
				bcs		FULL
				incw	CURLINE
				stz		CURCOL
				stz		CURCOL+1
				bra		MODIFYLINES

/**
 * Marks the document modified and the whole view due for a redraw after a split, join or line deletion.
 */
MODIFYLINES:
				lda		#FLAG_ON
				sta		REFLOW
				jmp		MODIFY

/* Left: at a line's start, to the end of the line before. */
LEFTKEY:
				lda		CURCOL
				ora		CURCOL+1
				beq		:up
				jsr		LEFT1
				decw	CURCOL
				rts
:up
				jsr		LEFT1
				bcs		:none
				decw	CURLINE
				jsr		COLSCAN
				sta		CURCOL
				stx		CURCOL+1
:none
				rts

/* Right: at a line's end, to the start of the next one. */
RIGHTKEY:
				jsr		RIGHT1
				bcs		:none
				cmp		#CR
				beq		:next
				incw	CURCOL
				rts
:next
				incw	CURLINE
				stz		CURCOL
				stz		CURCOL+1
:none
				rts

/* Open-Apple Left: the line's start. */
LINEHOME:
				lda		CURCOL
				ora		CURCOL+1
				beq		:done
				jsr		LEFT1
				decw	CURCOL
				bra		LINEHOME
:done
				rts

/* Open-Apple Right: the line's end. */
LINEEND:
				jsr		PEEKRIGHT
				bcs		:done
				cmp		#CR
				beq		:done
				jsr		RIGHT1
				incw	CURCOL
				bra		LINEEND
:done
				rts

/* Up: the line before, at the column aimed at or its end. */
UPKEY:
				lda		#FLAG_ON
				sta		VERTICAL
				lda		CURLINE
				ora		CURLINE+1
				beq		:done
				jsr		LINEHOME
				jsr		LEFT1			; the CR before
				decw	CURLINE
				jsr		COLSCAN
				sta		CURCOL
				stx		CURCOL+1
:back
				lda		GOALCOL
				cmp		CURCOL
				lda		GOALCOL+1
				sbc		CURCOL+1
				bcs		:done
				jsr		LEFT1
				decw	CURCOL
				bra		:back
:done
				rts

/* Down: the line after, at the column aimed at or its end. */
DOWNKEY:
				lda		#FLAG_ON
				sta		VERTICAL
				jsr		RESTLEN
				bcs		:done			; the last line
				jsr		LINEEND
				jsr		RIGHT1			; the CR
				incw	CURLINE
				stz		CURCOL
				stz		CURCOL+1
:forward
				lda		CURCOL
				cmp		GOALCOL
				lda		CURCOL+1
				sbc		GOALCOL+1
				bcs		:done
				jsr		PEEKRIGHT
				bcs		:done
				cmp		#CR
				beq		:done
				jsr		RIGHT1
				incw	CURCOL
				bra		:forward
:done
				rts

/* Open-Apple Up and Down: a screen of lines. */
PAGEUP:
				lda		#TEXT_ROWS
				sta		COUNT
:line
				jsr		POLLKEY
				jsr		UPKEY
				dec		COUNT
				bne		:line
				rts

PAGEDOWN:
				lda		#TEXT_ROWS
				sta		COUNT
:line
				jsr		POLLKEY
				jsr		DOWNKEY
				dec		COUNT
				bne		:line
				rts

/* Open-Apple <: the text's start. */
TOP:
				pollAtBoundary	GAPLO
				jsr		LEFT1
				bcc		TOP
				stz		CURLINE
				stz		CURLINE+1
				stz		CURCOL
				stz		CURCOL+1
				rts

/* Open-Apple >: the text's end. */
BOTTOM:
				pollAtBoundary	GAPLO
				jsr		RIGHT1
				bcs		:end
				cmp		#CR
				bne		BOTTOM
				incw	CURLINE
				bra		BOTTOM
:end
				jsr		COLSCAN
				sta		CURCOL
				stx		CURCOL+1
				rts

/* Delete: the character on the left; at a line's start, joins the line to the one before. */
DELLEFTKEY:
				lda		CURCOL
				ora		CURCOL+1
				beq		:join
				jsr		DELLEFT
				decw	CURCOL
				jmp		MODIFY
:join
				lda		CURLINE
				ora		CURLINE+1
				beq		:done
				jsr		PREVLEN
				sta		COUNT
				stx		COUNT+1
				jsr		RESTLEN			; the line's length: the cursor is at its start
				jsr		CHECKJOIN
				bcs		:long
				jsr		DELLEFT			; the CR
				decw	CURLINE
				copyw	COUNT, CURCOL
				jmp		MODIFYLINES
:long
				jmp		LONGLINE
:done
				rts

/* Ctrl-D: the character under the cursor; at a line's end, joins the next line to it. */
DELRIGHTKEY:
				jsr		PEEKRIGHT
				bcs		:done
				cmp		#CR
				bne		:delete
				jsr		LINELEN
				sta		COUNT
				stx		COUNT+1
				jsr		NEXTLEN
				jsr		CHECKJOIN
				bcs		:long
				jsr		DELRIGHT
				jmp		MODIFYLINES
:delete
				jsr		DELRIGHT
				jmp		MODIFY
:long
				jmp		LONGLINE
:done
				rts

/**
 * Checks whether two lines fit on one line after joining.
 * @in A,X - One length (low/high), with the other in COUNT.
 * @out C - Set if the joined line would exceed LINE_MAX.
 */
CHECKJOIN:
				clc
				adc		COUNT
				tay
				txa
				adc		COUNT+1
				bne		:long
				cpy		#LINE_MAX+1
				rts
:long
				sec
				rts

/* Ctrl-Y: deletes the line; the last one takes the CR before it. */
DELLINE:
				jsr		LINEHOME
:char
				jsr		PEEKRIGHT
				bcs		:last
				cmp		#CR
				beq		:cr
				jsr		DELRIGHT
				bra		:char
:cr
				jsr		DELRIGHT
				jmp		MODIFYLINES
:last
				lda		CURLINE
				ora		CURLINE+1
				beq		:modified
				jsr		DELLEFT
				decw	CURLINE
				jsr		COLSCAN
				sta		CURCOL
				stx		CURCOL+1
				jsr		LINEHOME
:modified
				jmp		MODIFYLINES

/* Esc: quits; when the text has changed since it was opened or saved, Y confirms. */
ESCKEY:
				lda		MODIFIED
				beq		:quit
				say		MSGDISCARD
				jsr		REDRAW
				jsr		NEXTKEY
				stz		MESSAGE
				and		#CASE_MASK
				cmp		#'Y'
				bne		:stay
:quit
				lda		#FLAG_ON
				sta		QUIT
:stay
				rts

/* The editor's state */
CURLINE:		.dw		0				; the cursor's line, from 0
TOPLINE:		.dw		0				; the line on the first text row
CURCOL:			.dw		0				; the cursor's column in its line, from 0
GOALCOL:		.dw		0				; the column up and down aim at
MODIFIED:		.db		0				; FLAG_ON once the text has changed
MESSAGE:		.db		0				; the message row's text: its offset in TEXTS, 0 for none
QUIT:			.db		0				; FLAG_ON: Esc confirmed
VERTICAL:		.db		0				; FLAG_ON: the key moved up or down, GOALCOL stays
OAPPLE:			.db		0				; bit 7: Open-Apple was down with the key
COUNT:			.dw		0
KEYHEAD:		.db		0				; next key to take
KEYTAIL:		.db		0				; next slot to fill
KEYBUF:			.res	KEY_SLOTS		; ASCII plus Open-Apple in bit 7

				.end	namespace

				.include	"buffer.asm"
				.include	"screen.asm"
				.include	"compiler/compiler.asm"
				.include	"save.asm"

				.segment	EDITAUX
				.namespace	editor
EDITOREND:
/* The gap buffer takes what the code leaves, up to the compiler's scratch. */
BUF_START		.equ	.ceil(EDITOREND/PAGE_SIZE)*PAGE_SIZE
BUF_END			.equ	AUX_SCRATCH
				.assert	.lobyte(BUF_END) == 0, "the buffer's end is a page: the end tests read its high byte"
				.assert	BUF_START < BUF_END, "no room left for the text"
				.end	namespace
