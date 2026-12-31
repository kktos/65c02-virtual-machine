/*
 * The compiler's passes (PLAN.md, Compile): index the lines; pass 1 tokenizes and scans each one, counting its bytes
 * and the names' uses (every error is found here); the layout places the tables and the lines; then the header, the
 * name table (RANK) and pass 2, which tokenizes and scans the lines again and writes them to main RAM. Past pass 1
 * layout can still detect overflow and the editor must claim space before emitting.
 */
				.segment	EDITAUX
				.namespace	compiler

/**
 * Measures and lays out the fast form without writing to MAIN.
 * @in TEXTEND - The text's last CR (it starts at editor::BUF_START).
 * @in BASE - Where the fast form goes, in main RAM.
 * @out C - Clear on success; set on an error: ERRCODE the CompileError, ERRPTR where it is in the text.
 * @out ENDAT - The fast form's end.
 * @out A,X,Y - Clobbered.
 */
MEASURE:
				tsx
				stx		ERRSP
				stz		ERRCODE
				jsr		BUILDINDEX
				jsr		PASS1
				jsr		LAYOUT
				clc
				rts

/**
 * Emits a successfully measured program into the caller's claimed MAIN extent.
 * @out A,X,Y - Clobbered.
 */
EMITPROGRAM:
				jsr		HEADER
				jsr		RANK
				jsr		PASS2
				clc
				rts

/**
 * Pass 1: each line tokenized and scanned, counting; a line with no tokens is deleted from the index.
 * @out IndexEntry::Address - The line's size, for each entry.
 * @out LINECOUNT, NAMECOUNT, CLASSCOUNT, DATACOUNT - The counts.
 * @out A,X,Y - Clobbered.
 */
PASS1:
				stz		MODE
				stz		LINECOUNT
				stz		LINECOUNT+1
				stz		NAMECOUNT
				stz		NAMECOUNT+1
				stz		DATACOUNT
				stz		DATACOUNT+1
				lda		#<NAMES
				sta		NAMETOP
				lda		#>NAMES
				sta		NAMETOP+1
				ldx		#VarClass::Count-1
:class
				stz		CLASSCOUNT,x
				dex
				bpl		:class
				jsr		CLEARDEFINTS
				lda		#<INDEX
				sta		ENTRY
				sta		CURSOR			; where the kept entries go
				lda		#>INDEX
				sta		ENTRY+1
				sta		CURSOR+1
:line
				lda		ENTRY
				cmp		INDEXTOP
				bne		:scan
				lda		ENTRY+1
				cmp		INDEXTOP+1
				bne		:scan
				copyw	CURSOR, INDEXTOP
				rts
:scan
				jsr		TOKENIZEENTRY
				lda		TOKLEN
				beq		:next			; deleted
				jsr		SCANLINE
				ldy		#IndexEntry::Number	; the entry kept, its size for the layout
				lda		(ENTRY),y
				sta		(CURSOR),y
				iny
				lda		(ENTRY),y
				sta		(CURSOR),y
				iny
				lda		(ENTRY),y
				sta		(CURSOR),y
				iny
				lda		(ENTRY),y
				sta		(CURSOR),y
				iny
				clc
				lda		LINESIZE
				adc		#LINE_OVERHEAD
				sta		(CURSOR),y
				iny
				lda		LINESIZE+1
				adc		#0
				sta		(CURSOR),y
				incw	LINECOUNT
				clc
				lda		CURSOR
				adc		#INDEX_ENTRY
				sta		CURSOR
				bcc		:next
				inc		CURSOR+1
:next
				clc
				lda		ENTRY
				adc		#INDEX_ENTRY
				sta		ENTRY
				bcc		:line
				inc		ENTRY+1
				bra		:line

/**
 * Tokenizes an entry's line into LINEBUF, a 0 after its tokens.
 * @in ENTRY - The entry.
 * @out ERRPTR - The line's text, for the scanner's errors.
 * @out A,X,Y - Clobbered.
 */
TOKENIZEENTRY:
				ldy		#IndexEntry::Text
				lda		(ENTRY),y
				sta		SRC
				sta		ERRPTR
				iny
				lda		(ENTRY),y
				sta		SRC+1
				sta		ERRPTR+1
				jsr		TOKENIZE
				ldx		TOKLEN
				stz		LINEBUF,x
				rts

/**
 * Clears the DEFINT letters: each pass reads them in the source's order.
 * @out X - Clobbered.
 */
CLEARDEFINTS:
				ldx		#LETTERS-1
:letter
				stz		DEFINTS,x
				dex
				bpl		:letter
				rts

/**
 * Places the name table, the DATA table and the lines after the header at BASE.
 * @out TABLEAT, DATAAT, LINESAT, ENDAT - The layout.
 * @out IndexEntry::Address - Each line's address.
 * @out A,X,Y - Clobbered.
 * Fails with CompileError::OutOfMemory if an address wraps.
 */
LAYOUT:
				lda		#<editor::BUF_START	; an error for the whole text
				sta		ERRPTR
				lda		#>editor::BUF_START
				sta		ERRPTR+1
				clc
				lda		BASE
				adc		#HEADER_SIZE
				sta		TABLEAT
				lda		BASE+1
				adc		#0
				sta		TABLEAT+1
				bcs		:full
				copyw	NAMECOUNT, TMP	; DATAAT = TABLEAT + NAMECOUNT*TABLE_ENTRY + the end's byte
				jsr		TIMES4
				sec
				lda		TABLEAT
				adc		TMP
				sta		DATAAT
				lda		TABLEAT+1
				adc		TMP+1
				sta		DATAAT+1
				bcs		:full
				copyw	DATACOUNT, TMP	; LINESAT = DATAAT + DATACOUNT*DATA_ENTRY + the end's word
				jsr		TIMES4
				clc
				lda		DATAAT
				adc		TMP
				sta		LINESAT
				lda		DATAAT+1
				adc		TMP+1
				sta		LINESAT+1
				bcs		:full
				clc
				lda		LINESAT
				adc		#DATA_TABLE_END
				sta		LINESAT
				bcc		:lines
				inc		LINESAT+1
				beq		:full
:lines
				jmp		PLACELINES
:full
				jmp		NOROOM

/**
 * Places the lines from LINESAT.
 * @out ENDAT - The fast form's end.
 * @out IndexEntry::Address - Each line's address.
 * Fails with CompileError::OutOfMemory if an address wraps.
 */
PLACELINES:
				copyw	LINESAT, ENDAT
				lda		#<INDEX
				sta		ENTRY
				lda		#>INDEX
				sta		ENTRY+1
:line
				lda		ENTRY
				cmp		INDEXTOP
				bne		:place
				lda		ENTRY+1
				cmp		INDEXTOP+1
				beq		:end
:place
				ldy		#IndexEntry::Address	; its size, then its address
				lda		(ENTRY),y
				tax
				lda		ENDAT
				sta		(ENTRY),y
				iny
				lda		(ENTRY),y
				pha
				lda		ENDAT+1
				sta		(ENTRY),y
				clc
				txa
				adc		ENDAT
				sta		ENDAT
				pla
				adc		ENDAT+1
				sta		ENDAT+1
				bcs		:full
				clc
				lda		ENTRY
				adc		#INDEX_ENTRY
				sta		ENTRY
				bcc		:line
				inc		ENTRY+1
				bra		:line
:end
				rts
:full
				; fall through

/* The fast form does not fit. */
NOROOM:
				lda		#CompileError::OutOfMemory
				jmp		FAIL

/**
 * Multiplies TMP by 4 (TABLE_ENTRY, DATA_ENTRY).
 * @out TMP - TMP*4.
 */
TIMES4:
				.assert	TABLE_ENTRY == 4 && DATA_ENTRY == 4, "TIMES4 is the tables' entry size"
				asl		TMP
				rol		TMP+1
				asl		TMP
				rol		TMP+1
				rts

/**
 * Writes the header at BASE: the magic, the lines' address (0 with no line), the DATA table's, the name table's, the
 * slots per class, the end.
 * @out OUT - After the header: the name table's address.
 * @out A,X,Y - Clobbered.
 */
HEADER:
				copyw	BASE, OUT
				ldx		#OUT
				lda		#MAGIC0
				jsr		PUTMAIN
				lda		#MAGIC1
				jsr		PUTMAIN
				lda		LINECOUNT
				ora		LINECOUNT+1
				beq		:nolines
				lda		LINESAT
				jsr		PUTMAIN
				lda		LINESAT+1
				jsr		PUTMAIN
				bra		:tables
:nolines
				jsr		PUTMAIN			; A 0
				jsr		PUTMAIN
:tables
				lda		DATAAT
				jsr		PUTMAIN
				lda		DATAAT+1
				jsr		PUTMAIN
				lda		TABLEAT
				jsr		PUTMAIN
				lda		TABLEAT+1
				jsr		PUTMAIN
				ldy		#0
:slots
				lda		CLASSCOUNT,y
				jsr		PUTMAIN
				iny
				cpy		#VarClass::Count
				bne		:slots
				lda		ENDAT
				jsr		PUTMAIN
				lda		ENDAT+1
				jmp		PUTMAIN

/**
 * Pass 2: each line tokenized and scanned again, written to main RAM at LINESAT (next, number, items, $00), its DATA
 * items in the DATA table at DATAAT; then the DATA table's end.
 * @out A,X,Y - Clobbered.
 */
PASS2:
				copyw	LINESAT, OUT
				copyw	DATAAT, DOUT
				lda		#FLAG_ON
				sta		MODE
				jsr		CLEARDEFINTS
				lda		#<INDEX
				sta		ENTRY
				lda		#>INDEX
				sta		ENTRY+1
:line
				lda		ENTRY
				cmp		INDEXTOP
				bne		:write
				lda		ENTRY+1
				cmp		INDEXTOP+1
				bne		:write
				ldx		#DOUT
				lda		#0
				jsr		PUTMAIN
				jmp		PUTMAIN
:write
				clc						; the next line's address: 0 after the last one
				lda		ENTRY
				adc		#INDEX_ENTRY
				sta		CURSOR
				lda		ENTRY+1
				adc		#0
				sta		CURSOR+1
				stz		ADDR
				stz		ADDR+1
				lda		CURSOR
				cmp		INDEXTOP
				bne		:next
				lda		CURSOR+1
				cmp		INDEXTOP+1
				beq		:link
:next
				ldy		#IndexEntry::Address
				lda		(CURSOR),y
				sta		ADDR
				iny
				lda		(CURSOR),y
				sta		ADDR+1
:link
				lda		ADDR
				jsr		EMITFAST
				lda		ADDR+1
				jsr		EMITFAST
				ldy		#IndexEntry::Number
				lda		(ENTRY),y
				jsr		EMITFAST
				iny
				lda		(ENTRY),y
				jsr		EMITFAST
				jsr		TOKENIZEENTRY
				jsr		SCANLINE
				lda		#LINE_END
				jsr		EMITFAST
				clc
				lda		ENTRY
				adc		#INDEX_ENTRY
				sta		ENTRY
				bcc		:line
				inc		ENTRY+1
				bra		:line

				.end	namespace
