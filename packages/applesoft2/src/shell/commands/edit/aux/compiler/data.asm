/*
 * The compiler's DATA (PLAN.md, Compile): a DATA statement's text to typed records, by the rules of the host's
 * tools/applesoft-compiler.ts (compileData). In the line: DATA, the address after the records, the records. In the
 * DATA table (DOUT, pass 2): the records' address and the line's number.
 */
				.segment	EDITAUX
				.namespace	compiler

BYTE_DIGITS		.equ	3				; a byte field: at most three digits after its leading zeros

/* DATA: its token, the address after its records, its records. */
SCANDATA:
				jsr		EMITFAST
				inx
				txa
				tay
				jsr		STATEMENTEND
				sty		DATAEND
				bit		MODE
				bmi		:write
				incw	DATACOUNT		; pass 1: the address's two bytes, counted
				jsr		EMITFAST
				jsr		EMITFAST
				jmp		RECORDS
:write
				stx		POS				; pass 2: the records' length first, counted
				copyw	LINESIZE, LINESAVE
				stz		MODE
				stz		LINESIZE
				stz		LINESIZE+1
				jsr		RECORDS
				copyw	LINESIZE, RECLEN
				copyw	LINESAVE, LINESIZE
				lda		#FLAG_ON
				sta		MODE
				ldx		POS
				clc						; the records' address: after the one to emit
				lda		OUT
				adc		#DATA_ADDRESS
				sta		ADDR
				lda		OUT+1
				adc		#0
				sta		ADDR+1
				phx						; the DATA table's entry
				ldx		#DOUT
				lda		ADDR
				jsr		PUTMAIN
				lda		ADDR+1
				jsr		PUTMAIN
				ldy		#IndexEntry::Number
				lda		(ENTRY),y
				jsr		PUTMAIN
				iny
				lda		(ENTRY),y
				jsr		PUTMAIN
				plx
				clc						; the address after the records
				lda		ADDR
				adc		RECLEN
				jsr		EMITFAST
				lda		ADDR+1
				adc		RECLEN+1
				jsr		EMITFAST
				; fall through

/**
 * The records of DATA's text, then DataItemKind::End.
 * @in X - The text's start in LINEBUF.
 * @in DATAEND - Its end.
 * @out X - DATAEND.
 * @out A,Y - Clobbered.
 */
RECORDS:
:field
				lda		LINEBUF,x
				cmp		#SPACE
				bne		:kind
				inx
				bra		:field
:kind
				cmp		#'"'
				bne		:number
				jsr		QUOTEDFIELD
				bcs		:end			; invalid: to DATA's end
				bra		:next
:number
				jsr		FIELDRECORD
:next
				cpx		DATAEND
				beq		:end
				inx						; past the comma: another field, even at the end
				bra		:field
:end
				lda		#DataItemKind::End
				jmp		EMITFAST

/**
 * A quoted field: a String record, or an Invalid one (from the quote to DATA's end) when something other than spaces
 * comes between its closing quote and the next comma.
 * @in X - The quote's index.
 * @out C - Set when it is invalid.
 * @out X - The comma, or DATAEND.
 */
QUOTEDFIELD:
				stx		OPENQUOTE
				inx
				stx		FIELD
:find
				cpx		DATAEND
				beq		:open
				lda		LINEBUF,x
				cmp		#'"'
				beq		:closed
				inx
				bra		:find
:open
				stx		FIELDEND
				bra		:spaces
:closed
				stx		FIELDEND
				inx
:spaces
				lda		LINEBUF,x
				cmp		#SPACE
				bne		:after
				inx
				bra		:spaces
:after
				cpx		DATAEND
				beq		:string
				cmp		#','
				beq		:string
				ldy		OPENQUOTE
				ldx		DATAEND
				stx		TEXTSTOP
				lda		#DataItemKind::Invalid
				jsr		EMITTEXT
				sec
				rts
:string
				ldy		FIELD
				lda		FIELDEND
				sta		TEXTSTOP
				lda		#DataItemKind::String
				jsr		EMITTEXT
				clc
				rts

/**
 * An unquoted field: Empty (spaces only), Byte (`+`, then digits for 0-255, at most three after the leading zeros),
 * Real (FIN's unrounded value and FACEXT), Overflow (as typed, the real over the range), or Text (as typed, when it
 * is not a number). Spaces inside are not counted.
 * @in X - The field's first character that is not a space.
 * @out X - The comma, or DATAEND.
 */
FIELDRECORD:
				stx		FIELD
:end
				cpx		DATAEND
				beq		:found
				lda		LINEBUF,x
				cmp		#','
				beq		:found
				inx
				bra		:end
:found
				stx		FIELDEND
				ldy		FIELD
				jsr		NUMCHAR
				bne		:byte
				lda		#DataItemKind::Empty
				jmp		EMITFAST
:byte
				jsr		ISBYTE
				bcc		:real
				lda		#DataItemKind::Byte
				jsr		EMITFAST
				lda		NUMBER
				jmp		EMITFAST
:real
				lda		#FLAG_ON
				sta		REALMODE
				jsr		READREAL
				bcs		:overflow
				lda		REALSTOP
				bne		:text			; not all of it is the number
				lda		#DataItemKind::Real	; FIN's value, unrounded: READ rounds it with FACEXT
				jsr		EMITFAST
				lda		sys::FAC
				jsr		EMITFAST
				lda		sys::FAC+1
				and		#float::MAG_MASK
				sta		DIGIT
				lda		sys::FACS
				and		#float::SIGN_BIT
				ora		DIGIT
				jsr		EMITFAST
				lda		sys::FAC+2
				jsr		EMITFAST
				lda		sys::FAC+3
				jsr		EMITFAST
				lda		sys::FAC+4
				jsr		EMITFAST
				lda		sys::FACEXT
				jsr		EMITFAST
				ldx		FIELDEND
				rts
:overflow
				ldx		FIELDEND		; READREAL's error: the field as typed
				ldy		FIELD
				stx		TEXTSTOP
				lda		#DataItemKind::Overflow
				bra		:emit
:text
				ldx		FIELDEND
				ldy		FIELD
				lda		FIELDEND
				sta		TEXTSTOP
				lda		#DataItemKind::Text
:emit
				; fall through

/**
 * A text record: its kind, its length, its characters.
 * @in A - The kind.
 * @in Y - The text's start in LINEBUF.
 * @in TEXTSTOP - Its end.
 * @out A,Y - Clobbered.
 */
EMITTEXT:
				jsr		EMITFAST
				sty		TEXTSTART
				lda		TEXTSTOP
				sec
				sbc		TEXTSTART
				jsr		EMITFAST
:char
				cpy		TEXTSTOP
				beq		:done
				lda		LINEBUF,y
				jsr		EMITFAST
				iny
				bra		:char
:done
				rts

/**
 * The field's next character that is not a space.
 * @in Y - Where to look, in the field.
 * @out A - The character, 0 at the field's end (Z set).
 * @out Y - After it.
 */
NUMCHAR:
				cpy		FIELDEND
				beq		:end
				lda		LINEBUF,y
				iny
				cmp		#SPACE
				beq		NUMCHAR
				rts
:end
				lda		#0
				rts

/**
 * Tells whether the field is a byte: `+`, then digits, at most BYTE_DIGITS after the leading zeros, at most 255.
 * @out C - Set if it is.
 * @out NUMBER - Its value.
 * @out A,Y - Clobbered.
 */
ISBYTE:
				ldy		FIELD
				stz		NUMBER
				stz		NUMBER+1
				stz		SIGNIFICANT
				jsr		NUMCHAR
				cmp		#'+'
				bne		:first
				jsr		NUMCHAR
:first
				jsr		ISDIGIT
				bcc		:no
:digit
				sbc		#'0'			; C set by ISDIGIT
				pha
				ora		NUMBER
				ora		NUMBER+1
				beq		:leading
				inc		SIGNIFICANT
:leading
				pla
				jsr		DIGIT10
				lda		SIGNIFICANT
				cmp		#BYTE_DIGITS+1
				bcs		:no
				jsr		NUMCHAR
				beq		:end
				jsr		ISDIGIT
				bcs		:digit
:no
				clc
				rts
:end
				lda		NUMBER+1
				bne		:no
				sec
				rts

				.end	namespace
