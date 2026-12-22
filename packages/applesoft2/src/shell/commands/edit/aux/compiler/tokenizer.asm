/*
 * The compiler's line tokenizer (PLAN.md, Compile): a line's text to tokens in LINEBUF, by the rules of the host's
 * tools/applesoft-tokenizer.ts (the ROM's PARSE) but with fast token numbers (tokens.asm), so the scanner reads fast
 * tokens and plain characters:
 *   - spaces and tabs dropped outside strings, REM and DATA; letters upper-cased there;
 *   - a keyword: the first one in ROM token order that the text starts with, spaces inside it allowed (`GO TO`),
 *     not tabs; AT then N is ATN, "ATO" is A then TO; `?` is PRINT;
 *   - `$` then hex digits is a hex literal, kept as text, unless it follows a letter or a digit (a string name's `$`)
 *     or comes after `&` in its statement;
 *   - a string to its closing quote or the row's end; DATA's text to the next `:` outside quotes; REM's to the row's
 *     end, as typed;
 *   - REM continuation: after a REM (not after `&`), each following row that starts with a space or a tab and whose
 *     first other character is not a digit is more of the REM's text, a CR before it. Blank rows are skipped. Those
 *     rows stay in the text (CONTROW): the scanner reads them there, so a REM is not bound by LINEBUF's page.
 * The text ends with a CR at TEXTEND (a sentinel): a row's reader never checks the end.
 */
				.segment	EDITAUX
				.namespace	compiler

/**
 * Tokenizes the line whose text (after its number) starts at SRC, into LINEBUF.
 * @in SRC - The text's first character, in a row that ends with a CR.
 * @out TOKLEN - The tokens' length.
 * @out SRC - The CR that ends the line's last row (its REM continuation included).
 * @out A,X,Y - Clobbered.
 * @out CONTROW - The REM's first continuation row; its high byte 0 if none.
 * Fails (FAIL) with CompileError::TooLong over LINE_MAX bytes (its first row's), and
 * CompileError::Syntax, ERRPTR at the row, when a continuation row follows a line that does not end in a REM.
 */
TOKENIZE:
				stz		TOKLEN
				stz		AMPERSAND
				stz		CONTROW+1
:next
				lda		(SRC)
				cmp		#CR
				bne		:char
				jsr		CHECKLEN
				jmp		NOCONTINUATION
:char
				cmp		#SPACE
				beq		:skip
				cmp		#TAB
				beq		:skip
				cmp		#'"'
				beq		:string
				cmp		#'?'
				bne		:colon
				lda		#TOK_PRINT
				jsr		EMIT
:skip
				incw	SRC
				bra		:next
:string
				jsr		STRING
				bra		:next
:colon
				cmp		#':'
				bne		:dollar
				stz		AMPERSAND
				bra		:word
:dollar
				cmp		#'$'
				bne		:word
				bit		AMPERSAND
				bmi		:word
				jsr		HEX
				bcc		:next
:word
				jsr		KEYWORD
				sty		KWLEN
				bcc		:token
				lda		(SRC)			; not a keyword: the character, upper-cased
				jsr		UPPER
				jsr		EMIT
				bra		:skip
:token
				jsr		ATQUIRK
				bcs		:skip
				jsr		EMIT
				jsr		PASTWORD
				bcc		:next
				jmp		REM

/**
 * Reads past the keyword just emitted, and what it starts: `&` stops hex literals and REM's continuation, DATA's
 * text is copied.
 * @in X - The keyword's token's index in LINEBUF.
 * @in KWLEN - Its length in the text.
 * @out C - Set when it is REM: its text is still to read.
 * @out SRC - After the keyword (and DATA's text).
 */
PASTWORD:
				lda		KWLEN
				clc
				adc		SRC
				sta		SRC
				bcc		:token
				inc		SRC+1
:token
				lda		LINEBUF,x
				cmp		#TOK_AMP
				bne		:data
				lda		#FLAG_ON
				sta		AMPERSAND
				clc
				rts
:data
				cmp		#TOK_DATA
				bne		:rem
				jsr		DATA
				clc
				rts
:rem
				cmp		#TOK_REM
				beq		:done			; C set by the equal compare
				clc
:done
				rts

/**
 * The ROM's quirks after AT: AT then N is ATN, "ATO" is A then TO.
 * @in A - The keyword's token.
 * @in SRC - The keyword's first character.
 * @out C - Set when it is "ATO": the A emitted, the rest still to read.
 * @out A - The token to emit (C clear).
 * @out KWLEN - ATN's length for ATN.
 */
ATQUIRK:
				cmp		#TOK_AT
				bne		:keep
				ldy		#AT_NEXT
				lda		(SRC),y
				jsr		UPPER
				cmp		#'N'
				bne		:ato
				lda		#ATN_LEN
				sta		KWLEN
				lda		#TOK_ATN
				clc
				rts
:ato
				cmp		#'O'
				bne		:at
				lda		#'A'
				jsr		EMIT
				sec
				rts
:at
				lda		#TOK_AT
:keep
				clc
				rts

/**
 * Fails when the row after SRC's CR is a continuation row: only a REM has those.
 * @in SRC - A row's CR.
 * @out A,Y - Clobbered.
 */
NOCONTINUATION:
				jsr		NEXTROW
				bcs		:done
				cmp		#RowKind::Continuation
				bne		:done
				copyw	ROW, ERRPTR
				lda		#CompileError::Syntax
				jmp		FAIL
:done
				rts

/**
 * A REM: its text as typed to the row's end, then its continuation rows (not after `&`), left in the text.
 * @in SRC - The first character after REM.
 * @out SRC - The CR that ends the REM's last row.
 * @out CONTROW - The first continuation row; its high byte 0 if none.
 */
REM:
				jsr		COPYROW
				jsr		CHECKLEN
				bit		AMPERSAND
				bmi		NOCONTINUATION
				jsr		NEXTROW
				bcs		:done
				cmp		#RowKind::Continuation
				bne		:done
				copyw	ROW, CONTROW
:row
				copyw	ROW, SRC
				jsr		ENDROW
				jsr		NEXTROW
				bcs		:done
				cmp		#RowKind::Continuation
				beq		:row
:done
				rts

/**
 * Copies the text from SRC to the row's CR, as typed.
 * @in SRC - The first character.
 * @out SRC - The row's CR.
 */
COPYROW:
				lda		(SRC)
				cmp		#CR
				beq		ROWDONE
				jsr		EMIT
				incw	SRC
				bra		COPYROW

/**
 * Moves SRC to its row's CR.
 * @in SRC - In a row.
 * @out SRC - The row's CR.
 * @out A - Clobbered.
 */
ENDROW:
				lda		(SRC)
				cmp		#CR
				beq		ROWDONE
				incw	SRC
				bra		ENDROW
ROWDONE:
				rts

/**
 * Finds the first row after SRC's CR that is not blank.
 * @in SRC - A row's CR.
 * @out C - Set at the text's end.
 * @out A - Its RowKind.
 * @out ROW - Its start.
 * @out Y - Clobbered.
 */
NEXTROW:
				copyw	SRC, ROW
:row
				incw	ROW				; past the CR
				jsr		ROWKIND
				bcs		:done
				bne		:done			; not Blank (Z from the kind's load)
:cr
				lda		(ROW)			; a blank row: to its CR, then the next row
				cmp		#CR
				beq		:row
				incw	ROW
				bra		:cr
:done
				rts

/**
 * Tells what kind of row starts at ROW.
 * @in ROW - The row's first character.
 * @out C - Set when ROW is the text's end.
 * @out A - RowKind: Blank (spaces and tabs only), Continuation (indented, not a digit first) or Line (the rest).
 * @out Z - Set for Blank (C clear).
 * @out Y - Clobbered.
 */
ROWKIND:
				lda		ROW+1
				cmp		TEXTEND+1
				bne		:inside
				lda		ROW
				cmp		TEXTEND
:inside
				bcs		:done			; ROW >= TEXTEND
				ldy		#0
				lda		(ROW)
				jsr		ISBLANK
				bne		:unindented
:indent
				iny
				lda		(ROW),y
				jsr		ISBLANK
				beq		:indent
				cmp		#CR
				beq		:blank
				jsr		ISDIGIT
				bcs		:line
				lda		#RowKind::Continuation
				clc
				rts
:unindented
				cmp		#CR
				bne		:line
:blank
				lda		#RowKind::Blank
				clc
				rts
:line
				lda		#RowKind::Line
				clc
:done
				rts

/**
 * A string: the quote, its text as typed, and its closing quote if the row has one.
 * @in SRC - The opening quote.
 * @out SRC - After the closing quote, or the row's CR.
 */
STRING:
				lda		#'"'
:char
				jsr		EMIT
				incw	SRC
				lda		(SRC)
				cmp		#CR
				beq		:done
				cmp		#'"'
				bne		:char
				jsr		EMIT
				incw	SRC
:done
				rts

/**
 * DATA's text, as typed, to the next `:` outside quotes or the row's end.
 * @in SRC - The first character after DATA.
 * @out SRC - The `:` or the CR.
 */
DATA:
				stz		QUOTED
:char
				lda		(SRC)
				cmp		#CR
				beq		:done
				cmp		#'"'
				bne		:colon
				lda		QUOTED
				eor		#FLAG_ON
				sta		QUOTED
				lda		#'"'
				bra		:emit
:colon
				cmp		#':'
				bne		:emit
				bit		QUOTED
				bpl		:done
:emit
				jsr		EMIT
				incw	SRC
				bra		:char
:done
				rts

/**
 * A hex literal at SRC's `$`, kept as text with its digits upper-cased, unless the token before is a letter or a
 * digit (a string name's `$`) or no hex digit follows.
 * @in SRC - The `$`.
 * @out C - Set when it is not a hex literal (nothing emitted).
 * @out SRC - After the digits.
 */
HEX:
				ldx		TOKLEN
				beq		:start
				lda		LINEBUF-1,x
				jsr		ISALNUM
				bcs		:no
:start
				ldy		#1
				lda		(SRC),y
				jsr		ISHEX
				bcc		:no
				lda		#'$'
:digit
				jsr		EMIT
				incw	SRC
				lda		(SRC)
				jsr		ISHEX
				bcs		:digit
				clc
				rts
:no
				sec
				rts

/**
 * The keyword the text at SRC starts with: the first of its first character's bucket, in ROM token order, whose characters it holds,
 * spaces skipped after the first one.
 * @in SRC - A character that is not a space.
 * @out C - Clear when found.
 * @out A - The keyword's fast token.
 * @out Y - Its length in the text, spaces inside it counted.
 * @out X - Clobbered.
 */
KEYWORD:
				lda		(SRC)			; the keywords that start with its first character
				jsr		UPPER
				sec
				sbc		#KW_LOW
				bcc		:none
				cmp		#KW_RANGE
				bcs		:none
				asl
				tax
				lda		KWBUCKETS,x
				sta		KWPTR
				lda		KWBUCKETS+1,x
				sta		KWPTR+1
:entry
				lda		(KWPTR)
				beq		:none
				ldy		#0
:char
				lda		(SRC),y
				jsr		UPPER
				sta		CHAR
				lda		(KWPTR)
				and		#ASCII_MASK
				cmp		CHAR
				bne		:mismatch
				lda		(KWPTR)
				incw	KWPTR
				asl						; the last character has bit 7 set
				bcs		:found
:space
				iny
				beq		:mismatch		; spaces past the page: not this one
				lda		(SRC),y
				cmp		#SPACE
				beq		:space
				bra		:char
:mismatch
				lda		(KWPTR)
				incw	KWPTR
				asl
				bcc		:mismatch
:skipword
				incw	KWPTR			; past the token
				bra		:entry
:found
				lda		(KWPTR)
				iny
				clc
				rts
:none
				sec
				rts

/**
 * Fails over LINE_MAX bytes: the ROM's line length.
 * @out A - Clobbered.
 */
CHECKLEN:
				lda		TOKLEN
				cmp		#LINE_MAX+1
				bcs		:long
				rts
:long
				lda		#CompileError::TooLong
				jmp		FAIL

/**
 * Appends a byte to LINEBUF.
 * @in A - The byte.
 * @out X - Its index in LINEBUF.
 * Fails with CompileError::TooLong when LINEBUF is full.
 */
EMIT:
				ldx		TOKLEN
				cpx		#LINEBUF_MAX
				bcs		:full
				sta		LINEBUF,x
				inc		TOKLEN
				rts
:full
				lda		#CompileError::TooLong
				jmp		FAIL

/**
 * Upper-cases a letter.
 * @in A - A character.
 * @out A - Upper case if it was a lower-case letter.
 */
UPPER:
				cmp		#'a'
				bcc		:done
				cmp		#'z'+1
				bcs		:done
				and		#CASE_MASK
:done
				rts

/**
 * Tells whether a character is a space or a tab.
 * @in A - The character.
 * @out Z - Set if it is.
 */
ISBLANK:
				cmp		#SPACE
				beq		:done
				cmp		#TAB
:done
				rts

/**
 * Tells whether a character is a decimal digit.
 * @in A - The character (kept).
 * @out C - Set if it is.
 */
ISDIGIT:
				cmp		#'0'
				bcc		:done
				cmp		#'9'+1
				bcs		NOT
				sec
:done
				rts

/* The end of the tests that fail. */
NOT:
				clc
				rts

/**
 * Tells whether a character is a hex digit, either case.
 * @in A - The character.
 * @out A - Upper-cased.
 * @out C - Set if it is.
 */
ISHEX:
				jsr		UPPER
				jsr		ISDIGIT
				bcs		:done
				cmp		#'A'
				bcc		NOT
				cmp		#'F'+1
				bcs		NOT
				sec
:done
				rts

/**
 * Tells whether a character is an upper-case letter or a digit.
 * @in A - The character (kept).
 * @out C - Set if it is.
 */
ISALNUM:
				jsr		ISDIGIT
				bcs		:done
				cmp		#'A'
				bcc		NOT
				cmp		#'Z'+1
				bcs		NOT
				sec
:done
				rts

/*
 * The keywords in buckets, one per first character from KW_LOW to KW_HIGH (a pointer to each in KWBUCKETS), each in
 * ROM token order (keywords.json) and ended by KWTABLE_END: a keyword, the characters with bit 7 set on the last,
 * then its fast token.
 */
KW_LOW			.equ	'&'
KW_HIGH			.equ	'^'
KW_RANGE		.equ	KW_HIGH-KW_LOW+1
				.function	kwFirst(word) = .split(word, "")[0] | 0

kwOffset		=		0
KWBUCKETS:
				.repeat	KW_RANGE AS c FROM KW_LOW
					.dw		KWTABLE+kwOffset
					.repeat	.len(romKeywords) AS i FROM 0
						.if		kwFirst(romKeywords[i]) == c
kwOffset					=		kwOffset+.len(romKeywords[i])+1
						.end
					.end
kwOffset			=		kwOffset+1
				.end
KWTABLE:
				.repeat	KW_RANGE AS c FROM KW_LOW
					.repeat	.len(romKeywords) AS i FROM 0
						.if		kwFirst(romKeywords[i]) == c
							kw		romKeywords[i]
							.db		romToFastToken(romKeywords[i])
						.end
					.end
					.db		KWTABLE_END
				.end
				.assert	* - KWTABLE == kwOffset, "KWBUCKETS points in KWTABLE"
				.repeat	.len(romKeywords) AS i FROM 0
					.assert	kwFirst(romKeywords[i]) >= KW_LOW && kwFirst(romKeywords[i]) <= KW_HIGH, "a keyword outside the buckets"
				.end

				.end	namespace
