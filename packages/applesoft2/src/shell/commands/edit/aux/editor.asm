/*
 * EDIT.AUX: the editor (PLAN.md, The editor), in aux RAM. The stub's crossing (AUXENTERADDR) enters it at EDITOR with
 * RAMRD and RAMWRT on, ALTZP off (main zero page and stack) and the interrupts masked; it leaves by AUXLEAVEADDR.
 *   - the text: a gap buffer (buffer.asm) from BUF_START to BUF_END, lines ended by CR, characters without bit 7;
 *   - the screen (screen.asm): drawn on the text page directly, the status bar on row 0, the text on rows 1-22,
 *     messages on row 23;
 *   - the keys: below.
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

/* The entry, from the crossing. */
EDITOR:
				cld
				sta		io::STORE80ON	; PAGE2 picks the text page's half
				sta		io::ALTCHARON	; inverse upper and lower case
				lda		#<BUF_START
				sta		GAPLO
				lda		#>BUF_START
				sta		GAPLO+1
				lda		#<BUF_END
				sta		GAPHI
				lda		#>BUF_END
				sta		GAPHI+1
				stz		CURLINE
				stz		CURLINE+1
				stz		TOPLINE
				stz		TOPLINE+1
				stz		CURCOL
				stz		GOALCOL
				stz		MODIFIED
				stz		MESSAGE
				stz		QUIT
				bit		io::KBDSTRB		; a key typed before the command is not the editor's
:loop
				jsr		REDRAW
				jsr		GETKEY
				stz		MESSAGE			; seen: gone with the key
				jsr		DOKEY
				bit		QUIT
				bpl		:loop
				sta		io::PAGE2OFF
				jmp		AUXLEAVEADDR

/**
 * Waits for a key.
 * @out A - The key, without bit 7.
 * @out OAPPLE - Bit 7 set when Open-Apple was down.
 */
GETKEY:
				lda		io::KBD
				bpl		GETKEY
				bit		io::KBDSTRB
				and		#ASCII_MASK
				ldx		io::BUTN0
				stx		OAPPLE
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
				lda		CURCOL
				sta		GOALCOL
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

/* With Open-Apple: < and > also unshifted, as , and . */
OAKEYS:			.db		KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN, '<', ',', '>', '.'
OAKEYS_COUNT	.equ	.pc-OAKEYS
OAHANDLERS:		.dw		LINEHOME, LINEEND, PAGEUP, PAGEDOWN, TOP, TOP, BOTTOM, BOTTOM
				.assert	.pc-OAHANDLERS == 2*OAKEYS_COUNT

/**
 * Types a character at the cursor.
 * @in A - The character.
 */
TYPECHAR:
				pha
				jsr		LINELEN
				cmp		#LINE_MAX
				pla
				bcs		LONGLINE
				jsr		INSERT
				bcs		FULL
				inc		CURCOL
MODIFY:
				lda		#FLAG_ON
				sta		MODIFIED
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
				bra		MODIFY

/* Left: at a line's start, to the end of the line before. */
LEFTKEY:
				lda		CURCOL
				beq		:up
				jsr		LEFT1
				dec		CURCOL
				rts
:up
				jsr		LEFT1
				bcs		:none
				decw	CURLINE
				jsr		COLSCAN
				sta		CURCOL
:none
				rts

/* Right: at a line's end, to the start of the next one. */
RIGHTKEY:
				jsr		RIGHT1
				bcs		:none
				cmp		#CR
				beq		:next
				inc		CURCOL
				rts
:next
				incw	CURLINE
				stz		CURCOL
:none
				rts

/* Open-Apple Left: the line's start. */
LINEHOME:
				lda		CURCOL
				beq		:done
				jsr		LEFT1
				dec		CURCOL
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
				inc		CURCOL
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
:back
				lda		GOALCOL
				cmp		CURCOL
				bcs		:done
				jsr		LEFT1
				dec		CURCOL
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
:forward
				lda		CURCOL
				cmp		GOALCOL
				bcs		:done
				jsr		PEEKRIGHT
				bcs		:done
				cmp		#CR
				beq		:done
				jsr		RIGHT1
				inc		CURCOL
				bra		:forward
:done
				rts

/* Open-Apple Up and Down: a screen of lines. */
PAGEUP:
				lda		#TEXT_ROWS
				sta		COUNT
:line
				jsr		UPKEY
				dec		COUNT
				bne		:line
				rts

PAGEDOWN:
				lda		#TEXT_ROWS
				sta		COUNT
:line
				jsr		DOWNKEY
				dec		COUNT
				bne		:line
				rts

/* Open-Apple <: the text's start. */
TOP:
				jsr		LEFT1
				bcc		TOP
				stz		CURLINE
				stz		CURLINE+1
				stz		CURCOL
				rts

/* Open-Apple >: the text's end. */
BOTTOM:
				jsr		RIGHT1
				bcs		:end
				cmp		#CR
				bne		BOTTOM
				incw	CURLINE
				bra		BOTTOM
:end
				jsr		COLSCAN
				sta		CURCOL
				rts

/* Delete: the character on the left; at a line's start, joins the line to the one before. */
DELLEFTKEY:
				lda		CURCOL
				beq		:join
				jsr		DELLEFT
				dec		CURCOL
				jmp		MODIFY
:join
				lda		CURLINE
				ora		CURLINE+1
				beq		:done
				jsr		PREVLEN
				sta		COUNT
				jsr		RESTLEN			; the line's length: the cursor is at its start
				clc
				adc		COUNT
				cmp		#LINE_MAX+1
				bcs		:long
				jsr		DELLEFT			; the CR
				decw	CURLINE
				lda		COUNT
				sta		CURCOL
				jmp		MODIFY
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
				jsr		NEXTLEN
				clc
				adc		COUNT
				cmp		#LINE_MAX+1
				bcs		:long
:delete
				jsr		DELRIGHT
				jmp		MODIFY
:long
				jmp		LONGLINE
:done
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
				jmp		MODIFY
:last
				lda		CURLINE
				ora		CURLINE+1
				beq		:modified
				jsr		DELLEFT
				decw	CURLINE
				jsr		COLSCAN
				sta		CURCOL
				jsr		LINEHOME
:modified
				jmp		MODIFY

/* Esc: quits; when the text has changed, Y confirms (phase 1: there is no save yet). */
ESCKEY:
				lda		MODIFIED
				beq		:quit
				say		MSGDISCARD
				jsr		REDRAW
				jsr		GETKEY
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
CURCOL:			.db		0				; the cursor's column in its line, from 0
GOALCOL:		.db		0				; the column up and down aim at
MODIFIED:		.db		0				; FLAG_ON once the text has changed
MESSAGE:		.db		0				; the message row's text: its offset in TEXTS, 0 for none
QUIT:			.db		0				; FLAG_ON: Esc confirmed
VERTICAL:		.db		0				; FLAG_ON: the key moved up or down, GOALCOL stays
OAPPLE:			.db		0				; bit 7: Open-Apple was down with the key
COUNT:			.db		0

				.end	namespace

				.include	"buffer.asm"
				.include	"screen.asm"

				.segment	EDITAUX
				.namespace	editor
EDITOREND:
/* The gap buffer takes what the code leaves, up to the compiler's scratch. */
BUF_START		.equ	.ceil(EDITOREND/PAGE_SIZE)*PAGE_SIZE
BUF_END			.equ	AUX_SCRATCH
				.assert	.lobyte(BUF_END) == 0, "the buffer's end is a page: the end tests read its high byte"
				.assert	BUF_START < BUF_END, "no room left for the text"
				.end	namespace
