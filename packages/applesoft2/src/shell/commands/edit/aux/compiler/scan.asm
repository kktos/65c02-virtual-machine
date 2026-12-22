/*
 * The compiler's scanner (PLAN.md, Compile): a line's tokens in LINEBUF to its fast form, by the rules of the host's
 * tools/applesoft-compiler.ts (scanLine). Pass 1 counts the bytes (MODE 0, LINESIZE) and the names' uses; pass 2
 * writes the bytes to main RAM at OUT (MODE FLAG_ON) with the slots and the lines' addresses.
 */
				.segment	EDITAUX
				.namespace	compiler

/**
 * Scans the line in LINEBUF (a 0 after its tokens).
 * @out LINESIZE - The bytes of its items.
 * @out A,X,Y - Clobbered.
 * Fails with the CompileError of an item.
 */
SCANLINE:
				stz		ONLIST
				stz		REAL1
				stz		LINESIZE
				stz		LINESIZE+1
				ldx		#0
:item
				lda		LINEBUF,x
				beq		:done
				jsr		SCANITEM
				bra		:item
:done
				rts

/**
 * Scans the item at X: a handler of HANDLERS for its first byte, a number, a name, or the byte as it is.
 * @in X - Its index in LINEBUF.
 * @in A - Its first byte.
 * @out X - The next item's.
 * @out A,Y - Clobbered.
 */
SCANITEM:
				ldy		#HANDLER_COUNT-1
:find
				cmp		HANDLER_BYTES,y
				beq		:found
				dey
				bpl		:find
				cmp		#'.'
				beq		:number
				jsr		ISDIGIT
				bcc		:name
:number
				jmp		SCANNUMBER
:name
				jsr		ISLETTER
				bcc		:byte
				jmp		SCANNAME
:byte
				inx
				jmp		EMITFAST
:found
				sta		CHAR			; to the handler by its address-1, as RTS takes it
				lda		HANDLER_HI,y
				pha
				lda		HANDLER_LO,y
				pha
				lda		CHAR
				rts

/* The items whose first byte has a handler: X at that byte, A the byte. */
HANDLER_BYTES:
				.db		':', '"', TOK_REM, TOK_DATA, TOK_AMP, TOK_DEF, '$', TOK_ON, TOK_THEN, TOK_GOTO, TOK_GOSUB, TOK_RUN
HANDLER_COUNT	.equ	* - HANDLER_BYTES
HANDLER_LO:
				.db		<(SCANCOLON-1), <(SCANSTRING-1), <(SCANREM-1), <(SCANDATA-1), <(SCANAMP-1), <(SCANDEF-1)
				.db		<(SCANHEX-1), <(SCANON-1), <(SCANTHEN-1), <(SCANJUMP-1), <(SCANJUMP-1), <(SCANJUMP-1)
HANDLER_HI:
				.db		>(SCANCOLON-1), >(SCANSTRING-1), >(SCANREM-1), >(SCANDATA-1), >(SCANAMP-1), >(SCANDEF-1)
				.db		>(SCANHEX-1), >(SCANON-1), >(SCANTHEN-1), >(SCANJUMP-1), >(SCANJUMP-1), >(SCANJUMP-1)
				.assert	* - HANDLER_HI == HANDLER_COUNT, "a handler for each byte"

/* `:` ends the statement: no ON list, no DEF FN parameter. */
SCANCOLON:
				stz		ONLIST
				stz		REAL1
				inx
				jmp		EMITFAST

/* ON: GOTO and GOSUB take a list after it. */
SCANON:
				lda		#FLAG_ON
				sta		ONLIST
				lda		#TOK_ON
				inx
				jmp		EMITFAST

/* A string: its marker, its length, its characters; to its closing quote (past it) or the line's end. */
SCANSTRING:
				txa
				tay
:find
				iny
				lda		LINEBUF,y
				beq		:found
				cmp		#'"'
				bne		:find
:found
				sty		STOP
				lda		#FastMarker::StringLiteral
				jsr		EMITFAST
				stx		POS
				tya
				clc						; the length: STOP-POS-1
				sbc		POS
				jsr		EMITFAST
:char
				inx
				cpx		STOP
				beq		:end
				lda		LINEBUF,x
				jsr		EMITFAST
				bra		:char
:end
				lda		LINEBUF,x
				beq		:done
				inx						; past the closing quote
:done
				rts

/*
 * REM: its text to the line's end, bit 7 clear, then its continuation rows from the text (CONTROW), a CR before each.
 * At the line's start, a $00 first: the runtime skips the line.
 */
SCANREM:
				lda		LINESIZE
				ora		LINESIZE+1
				bne		:token
				lda		#LINE_END
				jsr		EMITFAST
:token
				lda		#TOK_REM
:char
				jsr		EMITFAST
				inx
				lda		LINEBUF,x
				beq		:continued
				and		#ASCII_MASK
				bra		:char
:continued
				lda		CONTROW+1
				beq		:done
				copyw	CONTROW, SRC
:row
				lda		#CR
:text
				jsr		EMITFAST
				lda		(SRC)
				cmp		#CR
				beq		:next
				incw	SRC
				and		#ASCII_MASK
				bra		:text
:next
				jsr		NEXTROW
				bcs		:done
				cmp		#RowKind::Continuation
				bne		:done
				copyw	ROW, SRC
				bra		:row
:done
				rts

/* `&`: the rest of the statement as the ROM's tokenizer makes it (the machine code reads it with CHRGET). */
SCANAMP:
				jsr		EMITFAST
				txa
				tay
				jsr		STATEMENTEND
				sty		STOP
:byte
				inx
				cpx		STOP
				beq		:done
				lda		LINEBUF,x
				bpl		:emit
				tay
				lda		FASTTOROM-TOKEN_BASE,y
:emit
				jsr		EMITFAST
				bra		:byte
:done
				rts

/**
 * Finds the statement's end: the next `:` outside quotes, or the line's.
 * @in Y - Where to start in LINEBUF.
 * @out Y - The end's index.
 * @out A - Clobbered.
 */
STATEMENTEND:
				stz		QUOTED
:byte
				lda		LINEBUF,y
				beq		:done
				cmp		#':'
				bne		:quote
				bit		QUOTED
				bpl		:done
:quote
				cmp		#'"'
				bne		:next
				lda		QUOTED
				eor		#FLAG_ON
				sta		QUOTED
:next
				iny
				bra		:byte
:done
				rts

/* DEF: DEF INT is DEFINT; DEF FN keeps its parameter real. */
SCANDEF:
				lda		LINEBUF+1,x
				cmp		#TOK_INT
				beq		SCANDEFINT
				lda		#TOK_DEF
				jsr		EMITFAST
				inx
				lda		LINEBUF,x
				cmp		#TOK_FN
				bne		:done
				jsr		FNPARAMETER
:done
				rts

/* DEFINT: its token, then its ranges as they are; the letters in them are integer from here on. */
SCANDEFINT:
				lda		#TOK_DEFINT
				jsr		EMITFAST
				txa
				tay
				jsr		STATEMENTEND
				sty		STOP
				inx						; past DEF and INT
				inx
				txa
				tay
:range
				jsr		DEFLETTER
				sta		CHAR1
				sta		CHAR2
				lda		LINEBUF,y
				cmp		#TOK_MINUS
				bne		:set
				iny
				jsr		DEFLETTER
				sta		CHAR2
				cmp		CHAR1
				bcc		:bad			; backwards
:set
				phx
				ldx		CHAR1
				lda		#FLAG_ON
:letter
				sta		DEFINTS,x
				cpx		CHAR2
				inx
				bcc		:letter
				plx
				cpy		STOP
				beq		:copy
				lda		LINEBUF,y
				iny
				cmp		#','
				beq		:range
:bad
				lda		#CompileError::BadDefint
				jmp		FAIL
:copy
				cpx		STOP
				beq		:done
				lda		LINEBUF,x
				jsr		EMITFAST
				inx
				bra		:copy
:done
				rts

/**
 * A DEFINT range's letter.
 * @in Y - Its index in LINEBUF.
 * @out A - The letter's index (0 for A).
 * @out Y - After it.
 * Fails with CompileError::BadDefint when it is not a letter.
 */
DEFLETTER:
				lda		LINEBUF,y
				iny
				jsr		ISLETTER
				bcc		:bad
				sbc		#'A'			; C set by ISLETTER
				rts
:bad
				lda		#CompileError::BadDefint
				jmp		FAIL

/**
 * The parameter of `DEF FN name(param)`: REAL1 and REAL2, its two first characters (REAL1 0 if there is none).
 * @in X - The FN token's index.
 * @out A,Y - Clobbered.
 */
FNPARAMETER:
				txa
				tay
:name
				iny
				lda		LINEBUF,y
				jsr		ISALNUM
				bcs		:name
				cmp		#'('
				bne		:none
				iny
				lda		LINEBUF,y
				jsr		ISLETTER
				bcc		:none
				sta		REAL1
				iny
				lda		LINEBUF,y
				jsr		ISALNUM
				bcs		:second
				lda		#0
:second
				sta		REAL2
				rts
:none
				stz		REAL1
				rts

/* A hex literal: Hex8 or Hex16. */
SCANHEX:
				stz		NUMBER
				stz		NUMBER+1
				inx
				stx		POS
:digit
				lda		LINEBUF,x
				jsr		HEXVALUE
				bcc		:end
				ldy		#4				; NUMBER*16, over $FFFF an error
:shift
				asl		NUMBER
				rol		NUMBER+1
				bcs		:bad
				dey
				bne		:shift
				ora		NUMBER
				sta		NUMBER
				inx
				bra		:digit
:end
				cpx		POS
				beq		:bad			; no digit
				lda		LINEBUF,x
				cmp		#'.'
				beq		:bad
				jsr		ISLETTER
				bcs		:bad
				lda		NUMBER+1
				bne		:hex16
				lda		#FastMarker::Hex8
				jsr		EMITFAST
				lda		NUMBER
				jmp		EMITFAST
:hex16
				lda		#FastMarker::Hex16
				bra		EMITWORD
:bad
				lda		#CompileError::BadHex
				jmp		FAIL

/**
 * Emits a marker then NUMBER's word.
 * @in A - The marker.
 */
EMITWORD:
				jsr		EMITFAST
				lda		NUMBER
				jsr		EMITFAST
				lda		NUMBER+1
				jmp		EMITFAST

/**
 * A hex digit's value.
 * @in A - The character (upper case).
 * @out C - Set if it is a hex digit.
 * @out A - Its value.
 */
HEXVALUE:
				jsr		ISDIGIT
				bcc		:letter
				sbc		#'0'
				rts
:letter
				cmp		#'A'
				bcc		:no
				cmp		#'F'+1
				bcs		:no
				sbc		#'A'-HEX_LETTER-1	; C clear: one less
				sec
				rts
:no
				clc
				rts
HEX_LETTER		.equ	10				; A's value

/* THEN n is THEN GOTO n: the runtime cannot tell an address from a statement. */
SCANTHEN:
				jsr		EMITFAST
				inx
				lda		LINEBUF,x
				jsr		ISDIGIT
				bcc		:target
				lda		#TOK_GOTO
				jsr		EMITFAST
:target
				jmp		TARGET

/* GOTO, GOSUB, RUN: a target; after ON, GOTO and GOSUB take a list. */
SCANJUMP:
				sta		JUMP
				jsr		EMITFAST
				inx
				jsr		TARGET
				bcc		:done
				bit		ONLIST
				bpl		:done
				lda		JUMP
				cmp		#TOK_RUN
				beq		:done
:list
				lda		LINEBUF,x
				cmp		#','
				bne		:done
				jsr		EMITFAST
				inx
				jsr		TARGET
				bra		:list
:done
				rts

/**
 * A line number as a target: the line's address (0 if there is no such line), then the number.
 * @in X - Its first character's index.
 * @out C - Clear when there is no number (nothing emitted).
 * @out X - After it.
 * @out A,Y - Clobbered.
 * Fails with CompileError::BadTarget at a hex number.
 */
TARGET:
				lda		LINEBUF,x
				cmp		#'$'
				beq		:hex
				jsr		ISDIGIT
				bcc		:done
				stz		NUMBER
				stz		NUMBER+1
				stz		OVER
:digit
				lda		LINEBUF,x
				jsr		ISDIGIT
				bcc		:number
				sbc		#'0'			; C set by ISDIGIT
				jsr		DIGIT10
				inx
				bra		:digit
:number
				stz		ADDR
				stz		ADDR+1
				bit		MODE
				bpl		:emit			; counting: any bytes
				jsr		ISLINENUM
				bcc		:emit
				jsr		LOOKUP
:emit
				lda		ADDR
				jsr		EMITFAST
				lda		ADDR+1
				jsr		EMITFAST
				lda		NUMBER
				jsr		EMITFAST
				lda		NUMBER+1
				jsr		EMITFAST
				sec
:done
				rts
:hex
				lda		#CompileError::BadTarget
				jmp		FAIL

/*
 * A number, as the host's scanNumber: Int8 or Int16 for digits up to 65535; a real (a `.`, an exponent, or over
 * 65535) packed by MOVMF, or CompileError::Overflow. An `E` is the exponent's only with a digit after it (and its sign).
 */
SCANNUMBER:
				stx		FIELD
				stz		NUMBER
				stz		NUMBER+1
				stz		OVER			; FLAG_ON: a real
:digit
				lda		LINEBUF,x
				jsr		ISDIGIT
				bcc		:dot
				sbc		#'0'			; C set by ISDIGIT
				jsr		DIGIT10
				inx
				bra		:digit
:dot
				cmp		#'.'
				bne		:e
				lda		#FLAG_ON
				sta		OVER
:fraction
				inx
				lda		LINEBUF,x
				jsr		ISDIGIT
				bcs		:fraction
:e
				cmp		#'E'
				bne		:integer
				txa						; E, a sign, a digit: an exponent
				tay
				iny
				lda		LINEBUF,y
				cmp		#TOK_PLUS
				beq		:sign
				cmp		#TOK_MINUS
				bne		:exponent
:sign
				iny
				lda		LINEBUF,y
:exponent
				jsr		ISDIGIT
				bcc		:integer
:edigits
				iny
				lda		LINEBUF,y
				jsr		ISDIGIT
				bcs		:edigits
				tya
				tax
				lda		#FLAG_ON
				sta		OVER
:integer
				bit		OVER
				bmi		:real
				lda		NUMBER+1
				bne		:int16
				lda		#FastMarker::Int8
				jsr		EMITFAST
				lda		NUMBER
				jmp		EMITFAST
:int16
				lda		#FastMarker::Int16
				jmp		EMITWORD
:real
				stx		FIELDEND
				stz		REALMODE
				jsr		READREAL
				bcc		:pack
				lda		#CompileError::Overflow
				jmp		FAIL
:pack
				ldx		#<REALBUF
				ldy		#>REALBUF
				jsr		float::MOVMF
				lda		#FastMarker::RealLiteral
				jsr		EMITFAST
				ldy		#0
:byte
				lda		REALBUF,y
				jsr		EMITFAST
				iny
				cpy		#float::REAL_SIZE
				bne		:byte
				ldx		FIELDEND
				rts

/* A name: SHELL, or a variable, an array or an FN name, its slot's marker then its slot. */
SCANNAME:
				txa						; SHELL: a name starting with it is the keyword, as PRINTA is
				tay
				phx
				ldx		#0
:shell
				lda		LINEBUF,y
				cmp		SHELL_WORD,x
				bne		:variable
				iny
				inx
				cpx		#SHELL_LEN
				bne		:shell
				pla
				clc
				adc		#SHELL_LEN
				tax
				lda		#TOK_SHELL
				jmp		EMITFAST
:variable
				plx
				stx		POS				; the name's start
				lda		LINEBUF,x
				sta		CHAR1
				stz		CHAR2
				lda		#VarClass::Real
				sta		NCLASS
				inx
				lda		LINEBUF,x
				jsr		ISALNUM
				bcc		:suffix
				sta		CHAR2
:more
				inx
				lda		LINEBUF,x
				jsr		ISALNUM
				bcs		:more
:suffix
				ldy		POS				; FN just before the name: an FN name, no suffix
				beq		:first
				lda		LINEBUF-1,y
				cmp		#TOK_FN
				bne		:first
				lda		#VarClass::Fn
				sta		NCLASS
				bra		:found
:first
				lda		LINEBUF,x
				cmp		#'$'
				bne		:percent
				lda		#VarClass::Str
				bra		:typed
:percent
				cmp		#'%'
				bne		:defint
				lda		#VarClass::Int
:typed
				sta		NCLASS
				inx
				bra		:array
:defint
				ldy		CHAR1			; a real: integer if DEFINT made its letter so, unless the DEF FN parameter
				lda		DEFINTS-'A',y
				bpl		:array
				lda		CHAR1
				cmp		REAL1
				bne		:integer
				lda		CHAR2
				cmp		REAL2
				beq		:array
:integer
				lda		#VarClass::Int
				sta		NCLASS
:array
				lda		LINEBUF,x
				cmp		#'('
				bne		:found
				lda		NCLASS
				clc
				adc		#ARRAY_CLASS
				sta		NCLASS
:found
				jmp		NAMEITEM

SHELL_WORD:		.db		"SHELL"
SHELL_LEN		.equ	* - SHELL_WORD

/**
 * Emits a byte of the line: counts it, and in pass 2 writes it to main RAM at OUT.
 * @in A - The byte (kept).
 * @out LINESIZE - One more.
 */
EMITFAST:
				inc		LINESIZE
				bne		:mode
				inc		LINESIZE+1
:mode
				bit		MODE
				bpl		:done
				phx
				ldx		#OUT
				jsr		PUTMAIN
				plx
:done
				rts

/**
 * Writes a byte to main RAM at a zero-page pointer, then advances the pointer.
 * @in A - The byte (kept).
 * @in X - The pointer's zero-page address.
 */
PUTMAIN:
				sta		io::RAMWRTOFF
				sta		($00,x)
				sta		io::RAMWRTON
				inc		$00,x
				bne		:done
				inc		$01,x
:done
				rts

/**
 * Tells whether a character is an upper-case letter.
 * @in A - The character (kept).
 * @out C - Set if it is.
 */
ISLETTER:
				cmp		#'A'
				bcc		:no
				cmp		#'Z'+1
				bcs		:no
				sec
				rts
:no
				clc
				rts

/* The ROM's token for each fast one: `&` keeps the ROM's tokens (SHELL is the ROM's SHLOAD; DEFINT is never there). */
				.function	romToken(word)
					.repeat	.len(romKeywords) AS i FROM 0
						.if		romKeywords[i] == .iif(word == "SHELL", "SHLOAD", word)
							.return	TOKEN_BASE+i
						.end
					.end
					.return	0
				.end
FASTTOROM:
				.repeat	.len(keywords) AS i FROM 0
					.db		romToken(keywords[i])
				.end

				.end	namespace
