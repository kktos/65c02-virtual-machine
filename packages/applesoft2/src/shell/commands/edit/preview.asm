/*
 * The loading view is written from main RAM, including when the lister is using
 * the aux stack and language card. It uses no zero page or ROM workspace.
 */
				.segment	EDIT
				.namespace	edit

PREVIEW_PENDING	.equ	$80				; N: wait for the first character from a loaded BASIC session
PREVIEW_DONE	.equ	$40				; V: all visible lines have been emitted
PREVIEW_END		.equ	editor::LAST_TEXT_ROW+1
INVERSE_BLANK	.equ	editor::SPACE

/** Shows the loading bar and clears the text rows for the listing preview. */
SHOWLOADING:
				sta		io::STORE80ON
				sta		io::ALTCHARON
				stz		PREVIEWROW
				stz		PREVIEWCOL
				ldx		#editor::STATUS_ROW
				jsr		PREVIEWADDRESS
				lda		#INVERSE_BLANK
				jsr		CLEARPREVIEWROW
				ldx		#0
:title
				lda		LOADINGTEXT,x
				beq		:rows
				and		#editor::INVERSE_UPPER
				jsr		PUTPREVIEWCHAR
				inx
				bra		:title
:rows
				ldx		#editor::FIRST_TEXT_ROW
:row
				jsr		PREVIEWADDRESS
				lda		#editor::BLANK
				jsr		CLEARPREVIEWROW
				inx
				cpx		#editor::SCREEN_ROWS
				bcc		:row
				ldx		#editor::FIRST_TEXT_ROW
				stx		PREVIEWROW
				stz		PREVIEWCOL
				jmp		PREVIEWADDRESS

/**
 * Shows one character as the lister emits it. The preview crops each row at 80 columns.
 * @in A - The listing character, without its high bit.
 */
PREVIEWCHAR:
				bit		PREVIEWROW
				bmi		:start
:started
				cmp		#editor::CR
				beq		:newline
				pha
				lda		PREVIEWCOL
				cmp		#editor::SCREEN_COLS
				bcs		:discard
				pla
				ora		#HIGHBIT
				phy
				jsr		PUTPREVIEWCHAR
				ply
				rts
:start
				pha
				phx
				phy
				jsr		SHOWLOADING
				ply
				plx
				pla
				bra		:started
:newline
				stz		PREVIEWCOL
				inc		PREVIEWROW
				phx
				ldx		PREVIEWROW
				cpx		#PREVIEW_END
				bcs		:full
				jsr		PREVIEWADDRESS
				plx
				rts
:full
				lda		#PREVIEW_DONE
				sta		PREVIEWROW
				plx
				rts
:discard
				pla
				rts

/**
 * Selects the screen address of a preview row.
 * @in X - The row, including the status and message rows.
 */
PREVIEWADDRESS:
				lda		PREVIEWROWLO,x
				sta		PREVIEWSTORE+1
				sta		PREVIEWCLEAR+1
				lda		PREVIEWROWHI,x
				sta		PREVIEWSTORE+2
				sta		PREVIEWCLEAR+2
				rts

/**
 * Clears both halves of the selected preview row.
 * @in A - The blank screen code.
 * @out Y - Clobbered.
 */
CLEARPREVIEWROW:
				sta		io::PAGE2ON
				jsr		CLEARPREVIEWHALF
				sta		io::PAGE2OFF
				/* Fall through to clear the main half. */

/** Clears the selected half of the preview row with screen code A. */
CLEARPREVIEWHALF:
				ldy		#editor::HALF_COLS-1
PREVIEWCLEAR:
				sta		editor::TEXT_PAGE,y
				dey
				bpl		PREVIEWCLEAR
				rts

/**
 * Writes a screen code at the preview column and advances to the next column.
 * @in A - The screen code.
 * @out Y - Clobbered.
 */
PUTPREVIEWCHAR:
				pha
				lda		PREVIEWCOL
				lsr
				tay
				pla
				bcs		:main
				sta		io::PAGE2ON
:main
				jsr		PREVIEWSTORE
				sta		io::PAGE2OFF
				inc		PREVIEWCOL
				rts

/**
 * Writes a screen code to the selected half of the current preview row.
 * @in A - The screen code.
 * @in Y - Column within this half.
 */
PREVIEWSTORE:
				sta		editor::TEXT_PAGE,y
				rts

PREVIEWROW:		.db		0
PREVIEWCOL:		.db		0
LOADINGTEXT:	.cstr	"EDIT   LOADING..."
PREVIEWROWLO:
				.repeat	editor::SCREEN_ROWS AS row FROM 0
					.db		.lobyte(editor::rowAddress(row))
				.end
PREVIEWROWHI:
				.repeat	editor::SCREEN_ROWS AS row FROM 0
					.db		.hibyte(editor::rowAddress(row))
				.end
				.end	namespace
