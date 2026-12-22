/*
 * The compiler's line index (PLAN.md, Compile): an entry per line number, sorted, from INDEX to INDEXTOP. A number
 * typed again replaces the line's text (the last one wins); a number alone deletes the line (pass 1, from its empty
 * tokens). Then LOOKUP finds a line's address for a GOTO.
 */
				.segment	EDITAUX
				.namespace	compiler

/**
 * Indexes the text's lines: the rows that are not blank and not a REM's continuation.
 * @out INDEXTOP - The index's end.
 * @out A,X,Y - Clobbered.
 * Fails with CompileError::Syntax at a row with no line number or an indented row before the first line,
 * CompileError::BadLineNumber over MAX_LINE, CompileError::TooManyLines over INDEX_MAX.
 */
BUILDINDEX:
				lda		#<INDEX
				sta		INDEXTOP
				lda		#>INDEX
				sta		INDEXTOP+1
				lda		#<editor::BUF_START
				sta		ROW
				lda		#>editor::BUF_START
				sta		ROW+1
				stz		SEEN
:row
				jsr		ROWKIND
				bcs		:done
				beq		:skip			; Blank
				cmp		#RowKind::Continuation
				bne		:line
				bit		SEEN			; a REM's, or an error the tokenizer finds
				bmi		:skip
				copyw	ROW, ERRPTR
				lda		#CompileError::Syntax
				jmp		FAIL
:line
				jsr		LINENUMBER
				jsr		INSERTLINE
				lda		#FLAG_ON
				sta		SEEN
:skip
				lda		(ROW)			; to the row's CR, then past it
				cmp		#CR
				beq		:next
				incw	ROW
				bra		:skip
:next
				incw	ROW
				bra		:row
:done
				rts

/**
 * Reads a row's line number.
 * @in ROW - The row's first character.
 * @out NUMBER - The number.
 * @out ROW - After its digits.
 * @out ERRPTR - The row.
 * @out A,Y - Clobbered.
 * Fails with CompileError::Syntax when the row does not start with a digit after its blanks,
 * CompileError::BadLineNumber over MAX_LINE.
 */
LINENUMBER:
				copyw	ROW, ERRPTR
:blank
				lda		(ROW)
				jsr		ISBLANK
				bne		:first
				incw	ROW
				bra		:blank
:first
				jsr		ISDIGIT
				bcs		:number
				lda		#CompileError::Syntax
				jmp		FAIL
:number
				stz		NUMBER
				stz		NUMBER+1
				stz		OVER
:digit
				lda		(ROW)
				jsr		ISDIGIT
				bcc		:end
				sbc		#'0'			; C set by ISDIGIT
				jsr		DIGIT10
				incw	ROW
				bra		:digit
:end
				jsr		ISLINENUM
				bcs		:done
				lda		#CompileError::BadLineNumber
				jmp		FAIL
:done
				rts

/**
 * Puts a line in the index, in order: replaces the text of an entry of the same number.
 * @in NUMBER - The line's number.
 * @in ROW - Its text.
 * @out A,Y - Clobbered.
 * Fails with CompileError::TooManyLines when the index is full.
 */
INSERTLINE:
				copyw	INDEXTOP, ENTRY
:back
				lda		ENTRY			; at the index's start: the line goes first
				cmp		#<INDEX
				bne		:previous
				lda		ENTRY+1
				cmp		#>INDEX
				beq		:insert
:previous
				sec
				lda		ENTRY
				sbc		#INDEX_ENTRY
				sta		ENTRY
				bcs		:compare
				dec		ENTRY+1
:compare
				ldy		#IndexEntry::Number+1
				lda		(ENTRY),y
				cmp		NUMBER+1
				bne		:differ
				dey
				lda		(ENTRY),y
				cmp		NUMBER
				beq		:replace
:differ
				bcs		:back			; the entry's number is greater: further back
				clc						; it is less: the line goes after it
				lda		ENTRY
				adc		#INDEX_ENTRY
				sta		ENTRY
				bcc		:insert
				inc		ENTRY+1
:insert
				lda		INDEXTOP
				cmp		#<INDEX_END
				bne		:room
				lda		INDEXTOP+1
				cmp		#>INDEX_END
				bne		:room
				lda		#CompileError::TooManyLines
				jmp		FAIL
:room
				copyw	INDEXTOP, CURSOR	; the entries from ENTRY up: one entry up, from the last byte
:shift
				lda		CURSOR
				cmp		ENTRY
				bne		:move
				lda		CURSOR+1
				cmp		ENTRY+1
				beq		:write
:move
				decw	CURSOR
				lda		(CURSOR)
				ldy		#INDEX_ENTRY
				sta		(CURSOR),y
				bra		:shift
:write
				ldy		#IndexEntry::Number
				lda		NUMBER
				sta		(ENTRY),y
				iny
				lda		NUMBER+1
				sta		(ENTRY),y
				clc
				lda		INDEXTOP
				adc		#INDEX_ENTRY
				sta		INDEXTOP
				bcc		:replace
				inc		INDEXTOP+1
:replace
				ldy		#IndexEntry::Text
				lda		ROW
				sta		(ENTRY),y
				iny
				lda		ROW+1
				sta		(ENTRY),y
				rts

/**
 * Appends a decimal digit to NUMBER, modulo 65536.
 * @in A - The digit's value.
 * @out NUMBER - NUMBER*10+A.
 * @out OVER - FLAG_ON once NUMBER overflowed.
 * @out A - Clobbered.
 */
DIGIT10:
				pha
				stz		NUMBER+2
				lda		NUMBER
				sta		TMP
				lda		NUMBER+1
				sta		TMP+1
				asl		NUMBER			; *2
				rol		NUMBER+1
				rol		NUMBER+2
				asl		NUMBER			; *4
				rol		NUMBER+1
				rol		NUMBER+2
				clc						; *5
				lda		NUMBER
				adc		TMP
				sta		NUMBER
				lda		NUMBER+1
				adc		TMP+1
				sta		NUMBER+1
				bcc		:times10
				inc		NUMBER+2
:times10
				asl		NUMBER
				rol		NUMBER+1
				rol		NUMBER+2
				pla
				clc
				adc		NUMBER
				sta		NUMBER
				bcc		:check
				inc		NUMBER+1
				bne		:check
				inc		NUMBER+2
:check
				lda		NUMBER+2
				beq		:done
				lda		#FLAG_ON
				sta		OVER
:done
				rts

/**
 * Tells whether NUMBER is a line number.
 * @out C - Set when it did not overflow and is at most MAX_LINE.
 * @out A - Clobbered.
 */
ISLINENUM:
				bit		OVER
				bmi		:no
				lda		NUMBER
				cmp		#<(MAX_LINE+1)
				lda		NUMBER+1
				sbc		#>(MAX_LINE+1)
				bcs		:no
				sec
				rts
:no
				clc
				rts

/**
 * Finds a line's address, by a binary search of the index.
 * @in NUMBER - The line's number.
 * @out ADDR - Its address, 0 if there is no such line.
 * @out A,Y - Clobbered.
 */
LOOKUP:
				stz		BLO
				stz		BLO+1
				copyw	LINECOUNT, BHI
:search
				lda		BLO				; BLO >= BHI: not there
				cmp		BHI
				lda		BLO+1
				sbc		BHI+1
				bcc		:middle
				stz		ADDR
				stz		ADDR+1
				rts
:middle
				clc						; MID = (BLO+BHI)/2
				lda		BLO
				adc		BHI
				sta		MID
				lda		BLO+1
				adc		BHI+1
				ror
				sta		MID+1
				ror		MID
				lda		MID				; CURSOR = INDEX + MID*INDEX_ENTRY (2+4)
				asl
				sta		CURSOR
				lda		MID+1
				rol
				sta		CURSOR+1
				lda		CURSOR
				asl
				sta		TMP
				lda		CURSOR+1
				rol
				sta		TMP+1
				clc
				lda		CURSOR
				adc		TMP
				sta		CURSOR
				lda		CURSOR+1
				adc		TMP+1
				sta		CURSOR+1
				clc
				lda		CURSOR
				adc		#<INDEX
				sta		CURSOR
				lda		CURSOR+1
				adc		#>INDEX
				sta		CURSOR+1
				ldy		#IndexEntry::Number+1
				lda		(CURSOR),y
				cmp		NUMBER+1
				bne		:differ
				dey
				lda		(CURSOR),y
				cmp		NUMBER
				beq		:found
:differ
				bcc		:above
				copyw	MID, BHI		; the entry's number is greater: below MID
				jmp		:search
:above
				clc						; less: above MID
				lda		MID
				adc		#1
				sta		BLO
				lda		MID+1
				adc		#0
				sta		BLO+1
				jmp		:search
:found
				ldy		#IndexEntry::Address
				lda		(CURSOR),y
				sta		ADDR
				iny
				lda		(CURSOR),y
				sta		ADDR+1
				rts

				.end	namespace
