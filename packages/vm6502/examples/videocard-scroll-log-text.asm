asm $6000
; Video card example: DISPLAY in the //e's text (40 or 80 columns, the card drawing it), a log
; scrolling up a dot at a time as its lines arrive, as a terminal's window does (see
; docs/apple2/VIDEOCARD.md). The bitmap's version: videocard-scroll-log.asm.
;
; The text has no rows off screen: DISPLAY's lines wrap at 192, the 24 rows all shown. Scrolled
; by j dots (1-7), the top row is cut in two: its lines j-7 at the screen's top, its lines 0 to
; j-1 at its bottom (wrapped). The old line going out at the top and the new one coming in at the
; bottom are the same row of the text page. The 8-bit way out: soft characters. While it scrolls,
; that row shows glyphs of its own, one a column, in a RAM font: their lines 0 to j-1 the new
; line's character's, j-7 the old one's. Each frame, j moves on and one more line of each glyph
; turns new; at 8, the row holds the new line, all of it at the bottom, and gets its real codes.
;
; The card does the glyphs' work. A font is in the VRAM (FONT, LOAD_ROM), 8 rows of 320: glyph
; g's 8 bytes a 8x1 rect at ((g mod 40) * 8, the font's row + g / 40). A command list of a COPY a
; column copies the first w bytes of a character's glyph to the column's own glyph; for a new line
; its sources set once, then each frame only their widths (j) and a GO. The 6502 never reads a
; glyph.
;
; Two fonts, A (the card's font 0, row 811) and B (font 1, row 803): a double buffer. A glyph written in the font shown shows at
; once, its display start only from the next VBL: a frame with the new glyph's line at the old
; place (the top line showing a sliver of the new text). So each step writes the font not shown,
; then one list sends DISPLAY and FONT (that font): both taken at the same VBL, together.
; The columns' glyphs: codes $00-$3F, then $80-$8F (80 columns): the inverse and control codes a
; log doesn't show ($40-$7F flash, $A0-$FF are its text).
;
; 40 or 80 columns, as it finds the //e: PR#3 first (or from the 80-column firmware) for 80.
; The lines arrive at random; space sends a burst of 20. The window scrolls a dot a frame, 2, 4 or
; 8 when lines wait. Esc returns: the display start at 0, the ROM's font, the screen cleared.
; Drop this file on the emulator or paste it in the debugger console (it assembles at $6000
; with the mini-assembler), then 6000G in the console, CALL 24576 from BASIC or 6000G from
; the Monitor. It finds the card's slot (its ROM's ID bytes); without one, it beeps and returns.
; The monitor shows the card's output: the //e's text drawn by the card (the default).
;
; Mini-assembler: comments on lines of their own, labels local (":") so none is saved
; as a symbol.
;
; Registers, at $C080 + slot * $10 + offset: read and written by the stubs at IO, patched for
; the card's slot
:VBL      EQU $C087
:CMD_LO   EQU $C08A
:CMD_HI   EQU $C08B
:GO       EQU $C08C
; INTCXROM: read (bit 7 set: the //e's internal ROM at $C100-$CFFF), off, on
:RDCXROM  EQU $C015
:SLOTCX   EQU $C006
:INTCX    EQU $C007
; The //e's switches: RD80VID (bit 7, 80 columns), 80STORE on, PAGE2 off and on (with 80STORE:
; the text page's main and aux halves)
:RD80VID  EQU $C01F
:STORE80  EQU $C001
:PAGE1    EQU $C054
:PAGE2    EQU $C055
; The keyboard: the last key (bit 7 a new one), its strobe; space, Esc
:KBD      EQU $C000
:KBDSTRB  EQU $C010
:K_SPACE  EQU $A0
:K_ESC    EQU $9B
; The Monitor's HOME
:HOME     EQU $FC58
;
; The fonts' rows in the VRAM, low bytes (high 3): A, font 0, 811 ($3F5C0, the last 8), B, font 1,
; 803 ($3EBC0);
; a glyph's y, the row + g / 40
:FONT_Y   EQU $2B
:FONTB_Y  EQU $23
; A line's message: 33 characters, after its number (4 digits) and a space
:MSG_LEN  EQU 33
; A line arrives on a frame when the random byte is below this: about 3 a second
:CHANCE   EQU 12
; The lines waiting, at most
:PMAX     EQU 60
; The command lists of the columns' glyphs, font A's and B's: a COPY (15 bytes) a column, then
; END; B's LSTEP bytes after A's
:CLISTA   EQU $7000
:CLISTB   EQU $74C0
:LSTEP    EQU $04C0
; A row's characters (read from the text page, or to write there), the new line's, the
; columns' glyph codes
:ROWBUF   EQU $7A00
:NEWC     EQU $7A50
:COMPC    EQU $7AA0
; The glyphs of $A0-$FF, their place in font A (the sources): x (16 bits), y's low byte
:GXL      EQU $7B00
:GXH      EQU $7B60
:GYL      EQU $7BC0
; Zero page: the list's pointer, B's (SETSRC), a characters' pointer, the text row's, a counter
:PTR      EQU $06
:PTR2     EQU $CE
:SRC      EQU $08
:ROWP     EQU $FA
:I        EQU $EB
:CNT      EQU $EC
;
:MAIN   JSR :FINDCARD
        BCC :FOUNDCARD
        ; No card: a beep
        JMP $FF3A
:FOUNDCARD
        JSR :PATCHIO
        STA :KBDSTRB
        ; 40 or 80 columns, as the //e is
        LDA #40
        BIT :RD80VID
        BPL :COLSOK
        STA :STORE80
        LDA #80
:COLSOK STA :COLS
        JSR :INIT
        ; The ROM's font loaded in the VRAM twice, A shown, the display start at 0, no colour plane
        LDA #<:SETUP
        LDY #>:SETUP
        JSR :RUN
        ; Empty: the first lines arrive at once, scrolling in
        LDA #23
        STA :BURST
;
; A frame: wait for the VBL's start (its interrupt pending, enabled or not: the IRQ stays off),
; then the keys, a line maybe, the window moved (shown from the next VBL)
:FRAME  JSR :RVBL
        BPL :FRAME
        ; Cleared, the interrupt kept off
        LDA #$80
        JSR :WVBL
        INC :TICK
        LDA :KBD
        BPL :ARRIVE
        STA :KBDSTRB
        CMP #:K_ESC
        BNE :NOTESC
        JMP :QUIT
:NOTESC CMP #:K_SPACE
        BNE :ARRIVE
        LDA #20
        STA :BURST
;
; A line arrives (it waits): from a burst, or at random
:ARRIVE LDA :PENDING
        CMP #:PMAX
        BCS :STEP
        LDA :BURST
        BEQ :ARRND
        DEC :BURST
        INC :PENDING
        JMP :STEP
:ARRND  JSR :RANDOM
        CMP #:CHANCE
        BCS :STEP
        INC :PENDING
;
; A line scrolling in: in (J 8: the frame shown has it all at the bottom), its row gets the
; line's real codes (the same glyphs), the next row at the top; else a step
:STEP   LDA :ACTIVE
        BEQ :NEXT
        LDA :J
        CMP #8
        BCC :ADVANCE
        LDY #79
:REAL   LDA :NEWC,Y
        STA :ROWBUF,Y
        DEY
        BPL :REAL
        LDA :TOP
        JSR :WROW
        INC :TOP
        LDA :TOP
        CMP #24
        BCC :TOPOK
        LDA #0
        STA :TOP
:TOPOK  LDA #0
        STA :J
        STA :ACTIVE
; The next line, if one waits: its glyphs set up (nothing changes on screen), then its first step.
; START is long (a frame or two at 1 MHz): the step is late, but whole (both fonts' lists, then
; the DISPLAY and FONT the next VBL takes)
:NEXT   LDA :PENDING
        BNE :NEXTGO
        JMP :FRAME
:NEXTGO DEC :PENDING
        JSR :START
        LDA #1
        STA :ACTIVE
;
; The step: 1, 2, 4 or 8 dots, as lines wait; J at most 8 (the speed may change on the way)
:ADVANCE
        LDX #1
        LDA :PENDING
        CMP #2
        BCC :SPEED
        LDX #2
        CMP #5
        BCC :SPEED
        LDX #4
        CMP #10
        BCC :SPEED
        LDX #8
:SPEED  TXA
        CLC
        ADC :J
        CMP #9
        BCC :JOK
        LDA #8
:JOK    STA :J
        ; The font not shown: its columns' glyphs, their first J lines the new characters'
        LDA :BACK
        JSR :LBASE
        JSR :SETW
        LDA :LBLO
        LDY :LBHI
        JSR :RUN
        ; Shown from the next VBL, together: that font, the display start
        LDX :BACK
        STX :DFONT
        TXA
        EOR #1
        STA :BACK
        LDA :TOP
        ASL
        ASL
        ASL
        CLC
        ADC :J
        CMP #192
        BCC :ROWOK
        SBC #192
:ROWOK  STA :ROW
        LDA #<:DLIST
        LDY #>:DLIST
        JSR :RUN
        JMP :FRAME
;
; Esc: the display start at 0, the ROM's font (from the next VBL), the screen cleared
:QUIT   LDA #<:QLIST
        LDY #>:QLIST
        JSR :RUN
        STA :PAGE1
        JMP :HOME
;
; Runs the list at YA
:RUN    JSR :WCMDLO
        TYA
        JSR :WCMDHI
        JMP :WGO
;
; The card's registers, a stub each (4 bytes: the access, RTS); A kept on a write, the flags
; set on a read; X and Y untouched. PATCHIO puts the slot X in their addresses: $C080-$C08F,
; slot 0's, become $C080 + slot * $10
:IO
:RVBL   LDA :VBL
        RTS
:WVBL   STA :VBL
        RTS
:WCMDLO STA :CMD_LO
        RTS
:WCMDHI STA :CMD_HI
        RTS
:WGO    STA :GO
        RTS
:NIO    EQU 5
;
; The stubs' addresses, for the slot X
:PATCHIO
        TXA
        ASL
        ASL
        ASL
        ASL
        STA :CNT
        LDY #0
:PIO    LDA :IO+1,Y
        AND #$8F
        ORA :CNT
        STA :IO+1,Y
        INY
        INY
        INY
        INY
        CPY #:NIO*4
        BCC :PIO
        RTS
;
; A random byte in A: an 8-bit LFSR (x^8 + x^4 + x^3 + x^2 + 1, all 255 values but 0)
:RANDOM LDA :SEED
        ASL
        BCC :RNDOK
        EOR #$1D
:RNDOK  STA :SEED
        RTS
;
; The tables, the list, the screen cleared
:INIT
        ; The glyphs of $A0-$FF: their place in the font
        LDA #0
        STA :I
:IGLY   LDA :I
        CLC
        ADC #$A0
        JSR :GLYXY
        LDY :I
        LDA :GX
        STA :GXL,Y
        LDA :GX+1
        STA :GXH,Y
        LDA :GY
        STA :GYL,Y
        INC :I
        LDA :I
        CMP #96
        BCC :IGLY
        ; The lists: a COPY a column, from its glyph's place (set by SETSRC) to its own glyph's in
        ; their font, 8x1 (its width set by SETW); then END
        LDA #0
        STA :FONT
:ILIST  LDA :FONT
        JSR :LBASE
        JSR :LSTART
        LDA #0
        STA :I
:ICOL   LDA :I
        CMP #64
        BCC :ICODE
        ; Columns 64-79: codes $80-$8F
        ADC #$3F
:ICODE  LDY :I
        STA :COMPC,Y
        JSR :GLYXY
        ; Font B: its rows, 8 up
        LDA :FONT
        BEQ :IFONTA
        SEC
        LDA :GY
        SBC #:FONT_Y-:FONTB_Y
        STA :GY
:IFONTA LDY #0
        LDA #4
        STA (:PTR),Y
        ; x, y
        INY
        LDA :GX
        STA (:PTR),Y
        INY
        LDA :GX+1
        STA (:PTR),Y
        INY
        LDA :GY
        STA (:PTR),Y
        INY
        LDA #3
        STA (:PTR),Y
        ; w 8, h 1
        INY
        LDA #8
        STA (:PTR),Y
        INY
        LDA #0
        STA (:PTR),Y
        INY
        LDA #1
        STA (:PTR),Y
        INY
        LDA #0
        STA (:PTR),Y
        ; The source's x and y (y's high byte 3), the raster op COPY, the key
        INY
        STA (:PTR),Y
        INY
        STA (:PTR),Y
        INY
        STA (:PTR),Y
        INY
        LDA #3
        STA (:PTR),Y
        INY
        LDA #0
        STA (:PTR),Y
        INY
        STA (:PTR),Y
        JSR :LNEXT
        INC :I
        LDA :I
        CMP :COLS
        BCC :ICOL
        ; END
        LDY #0
        TYA
        STA (:PTR),Y
        INC :FONT
        LDA :FONT
        CMP #2
        BCS :ISCREEN
        JMP :ILIST
:ISCREEN
        ; The screen: 24 rows of spaces
        LDA #$A0
        LDY #79
:ISPC   STA :ROWBUF,Y
        DEY
        BPL :ISPC
        LDA #23
        STA :I
:IROW   LDA :I
        JSR :WROW
        DEC :I
        BPL :IROW
        RTS
;
; Glyph A's place in the font: GX (16 bits) its x, (A mod 40) * 8; GY its y's low byte,
; FONT_Y + A / 40 (its high byte 3). X lost
:GLYXY  LDX #0
:GDIV   CMP #40
        BCC :GREM
        SBC #40
        INX
        BNE :GDIV
:GREM   STA :GX
        LDA #0
        STA :GX+1
        ASL :GX
        ROL :GX+1
        ASL :GX
        ROL :GX+1
        ASL :GX
        ROL :GX+1
        TXA
        CLC
        ADC #:FONT_Y
        STA :GY
        RTS
;
; LBLO/LBHI: font A's list (A 0) or B's (A 1)
:LBASE  TAX
        LDA :LISTLO,X
        STA :LBLO
        LDA :LISTHI,X
        STA :LBHI
        RTS
:LISTLO .DB <:CLISTA, <:CLISTB
:LISTHI .DB >:CLISTA, >:CLISTB
; PTR at the list's first COPY (LBLO/LBHI's); at the next one (15 bytes on)
:LSTART LDA :LBLO
        STA :PTR
        LDA :LBHI
        STA :PTR+1
        RTS
:LNEXT  CLC
        LDA :PTR
        ADC #15
        STA :PTR
        BCC :LNDONE
        INC :PTR+1
:LNDONE RTS
;
; Both lists' COPYs' sources: column c's, the glyph of the character at SRC+c ($A0-$FF; below,
; the space), in font A. PTR2 at B's COPY
:SETSRC LDA #0
        JSR :LBASE
        JSR :LSTART
        LDA #0
        STA :I
:SSCOL  LDY :I
        LDA (:SRC),Y
        SEC
        SBC #$A0
        BCS :SSOK
        LDA #0
:SSOK   TAX
        CLC
        LDA :PTR
        ADC #<:LSTEP
        STA :PTR2
        LDA :PTR+1
        ADC #>:LSTEP
        STA :PTR2+1
        LDY #9
        LDA :GXL,X
        STA (:PTR),Y
        STA (:PTR2),Y
        INY
        LDA :GXH,X
        STA (:PTR),Y
        STA (:PTR2),Y
        INY
        LDA :GYL,X
        STA (:PTR),Y
        STA (:PTR2),Y
        JSR :LNEXT
        INC :I
        LDA :I
        CMP :COLS
        BCC :SSCOL
        RTS
;
; The COPYs' widths in the list at LBLO/LBHI: J (the glyphs' lines copied)
:SETW   JSR :LSTART
        LDX :COLS
:SWCOL  LDY #5
        LDA :J
        STA (:PTR),Y
        JSR :LNEXT
        DEX
        BNE :SWCOL
        RTS
;
; A new line starts (the window aligned: the top row TOP, all of it at the top): its text; the
; columns' glyphs, in both fonts, made the top row's characters' (COPY 8 wide), then that row's
; codes the columns' (it looks the same); the COPYs' sources the new line's characters
:START  JSR :COMPOSE
        LDA :TOP
        JSR :RROW
        LDA #<:ROWBUF
        STA :SRC
        LDA #>:ROWBUF
        STA :SRC+1
        JSR :SETSRC
        LDA #8
        STA :J
        LDA #0
        JSR :OLDGLY
        LDA #1
        JSR :OLDGLY
        LDY #79
:SCODE  LDA :COMPC,Y
        STA :ROWBUF,Y
        DEY
        BPL :SCODE
        LDA :TOP
        JSR :WROW
        LDA #<:NEWC
        STA :SRC
        LDA #>:NEWC
        STA :SRC+1
        JSR :SETSRC
        LDA #0
        STA :J
        RTS
; Font A's (A 0) or B's (A 1) columns' glyphs, 8 wide
:OLDGLY JSR :LBASE
        JSR :SETW
        LDA :LBLO
        LDY :LBHI
        JMP :RUN
;
; The new line's text at NEWC: its number (the last + 1, 4 digits), a space, a message at random,
; spaces to the 80th column
:COMPOSE
        LDA #$A0
        LDY #79
:CSPC   STA :NEWC,Y
        DEY
        BPL :CSPC
        SED
        CLC
        LDA :NUM
        ADC #1
        STA :NUM
        LDA :NUM+1
        ADC #0
        STA :NUM+1
        CLD
        LDY #0
        LDA :NUM+1
        JSR :DIGITS
        LDA :NUM
        JSR :DIGITS
        ; The message: the random byte mixed with the frame's count (alone, the LFSR's byte
        ; after one below CHANCE is one of few)
        JSR :RANDOM
        EOR :TICK
        AND #$0F
        TAX
        LDA :MSGLO,X
        STA :SRC
        LDA :MSGHI,X
        STA :SRC+1
        LDY #0
:CMSG   LDA (:SRC),Y
        ORA #$80
        STA :NEWC+5,Y
        INY
        CPY #:MSG_LEN
        BCC :CMSG
        RTS
;
; A's two BCD digits at NEWC+Y (the screen's codes, $B0-$B9), Y moved past them
:DIGITS PHA
        LSR
        LSR
        LSR
        LSR
        ORA #$B0
        STA :NEWC,Y
        INY
        PLA
        AND #$0F
        ORA #$B0
        STA :NEWC,Y
        INY
        RTS
;
; Text row A to ROWBUF (RROW), ROWBUF to it (WROW). 80 columns: the even ones in aux (PAGE2,
; with 80STORE), the odd ones in main, a byte each of the row's 40
:ROWADR TAX
        LDA :ROWLO,X
        STA :ROWP
        LDA :ROWHI,X
        STA :ROWP+1
        LDA :COLS
        CMP #80
        RTS
:WROW   JSR :ROWADR
        BEQ :W80
        LDY #39
:W40    LDA :ROWBUF,Y
        STA (:ROWP),Y
        DEY
        BPL :W40
        RTS
:W80    STA :PAGE2
        LDX #0
        JSR :W80H
        STA :PAGE1
        LDX #1
:W80H   LDY #0
:W80L   LDA :ROWBUF,X
        STA (:ROWP),Y
        INX
        INX
        INY
        CPY #40
        BCC :W80L
        RTS
:RROW   JSR :ROWADR
        BEQ :R80
        LDY #39
:R40    LDA (:ROWP),Y
        STA :ROWBUF,Y
        DEY
        BPL :R40
        RTS
:R80    STA :PAGE2
        LDX #0
        JSR :R80H
        STA :PAGE1
        LDX #1
:R80H   LDY #0
:R80L   LDA (:ROWP),Y
        STA :ROWBUF,X
        INX
        INX
        INY
        CPY #40
        BCC :R80L
        RTS
; The text page's rows: the //e's interleaved addresses
:ROWLO  .DB $00,$80,$00,$80,$00,$80,$00,$80,$28,$A8,$28,$A8,$28,$A8,$28,$A8
        .DB $50,$D0,$50,$D0,$50,$D0,$50,$D0
:ROWHI  .DB $04,$04,$05,$05,$06,$06,$07,$07,$04,$04,$05,$05,$06,$06,$07,$07
        .DB $04,$04,$05,$05,$06,$06,$07,$07
;
; Finds the video card: X its slot (1-7), carry clear; carry set without one.
; Its 6 ID bytes checked in the slots' ROMs ($Cn00), from slot 7 down.
; They show with INTCXROM off: it may be on, when the console's G interrupts the //e's
; 80-column firmware (its keyboard loop runs in the internal ROM). Put back as it was.
:FINDCARD
        LDA :RDCXROM
        PHA
        STA :SLOTCX
        JSR :SCAN
        PLA
        BPL :FCDONE
        STA :INTCX
:FCDONE RTS
:SCAN   LDX #7
:SLOT   TXA
        ORA #$C0
        STA :PTR+1
        LDA #0
        STA :PTR
        LDY #5
:CHECK  STY :CNT
        LDA :IDOFS,Y
        TAY
        LDA (:PTR),Y
        LDY :CNT
        CMP :IDVALS,Y
        BNE :NOTIT
        DEY
        BPL :CHECK
        ; The $C800 space the card's again: the scan's $C3xx read gave it to the //e's 80 columns
        ; (INTC8ROM), $CFFF frees it, a read of the card's $Cn00 takes it (a G from the console may
        ; have stopped the //e in the card's firmware, at $C800-$CFFF)
        LDA $CFFF
        LDY #0
        LDA (:PTR),Y
        CLC
        RTS
:NOTIT  DEX
        BNE :SLOT
        SEC
        RTS
; Where they are in $Cn00-$CnFF, and their values: Pascal 1.1 protocol, class $A ID 1, "VC"
:IDOFS  .DB $05,$07,$0B,$0C,$F0,$F1
:IDVALS .DB $38,$18,$01,$A1,$56,$43
;
; The state: the columns (40, 80); the top row (the one going out, then coming in); the glyphs'
; lines turned new (0-8); a line scrolling in; the lines waiting; a burst's still to come; the
; random seed; the frames counted; the last number (BCD); a glyph's place (GLYXY)
:COLS   .DB 40
:TOP    .DB 0
:J      .DB 0
:ACTIVE .DB 0
:PENDING .DB 0
:BURST  .DB 0
:SEED   .DB $A7
:TICK   .DB 0
:NUM    .DW 0
:GX     .DW 0
:GY     .DB 0
; The font not shown (0 A, 1 B: the card's font numbers; written, then sent), a list's (font 0 A,
; 1 B; LBASE's), a font (INIT's)
:BACK   .DB 1
:LBLO   .DB 0
:LBHI   .DB 0
:FONT   .DB 0
;
; The first list. FONT: the ROM's glyphs loaded in font 1, B, then in font 0, A, shown (LOAD_ROM:
; at once in the VRAM, shown from the next VBL)
:SETUP  .DB 10, $80, 1
        .DB 10, $80, 0
; DISPLAY: 0, 0
        .DB 7
        .DW 0, 0
; COLOURS: off, the //e's (a colour plane a program before left)
        .DB 11, 0, 0, 0, 0
        .DB 0
;
; The list of each step: DISPLAY, the display start (row 0-191, column 0); FONT, the one just
; written (0 or 1); END. Both from the next VBL
:DLIST  .DB 7
:ROW    .DW 0
        .DW 0
        .DB 10, 0
:DFONT  .DB 0
        .DB 0
;
; The last list: DISPLAY 0, 0; FONT: the ROM's
:QLIST  .DB 7
        .DW 0, 0
        .DB 10, 0, $FF
        .DB 0
;
; The messages, 33 characters each
:MSG0    .STR "info  card found, ID bytes ok    "
:MSG1    .STR "ok    block $0002 read           "
:MSG2    .STR "info  vbl: 17030 cycles a frame  "
:MSG3    .STR "ok    list ran, a COPY a column  "
:MSG4    .STR "warn  slot 4: no answer          "
:MSG5    .STR "info  display start moved        "
:MSG6    .STR "ok    glyph copied, 8x1          "
:MSG7    .STR "error checksum $A5, wanted $5A   "
:MSG8    .STR "info  soft characters: 80        "
:MSG9    .STR "ok    font loaded at row 811     "
:MSGA    .STR "info  text wraps at 192 lines    "
:MSGB    .STR "warn  keyboard buffer full       "
:MSGC    .STR "ok    real codes back in the row "
:MSGD    .STR "info  bus clock 1.02 MHz         "
:MSGE    .STR "error dma past $FFFF, wrapped    "
:MSGF    .STR "ok    a dot a frame, 60 Hz       "
:MSGLO  .DB <:MSG0,<:MSG1,<:MSG2,<:MSG3,<:MSG4,<:MSG5,<:MSG6,<:MSG7
        .DB <:MSG8,<:MSG9,<:MSGA,<:MSGB,<:MSGC,<:MSGD,<:MSGE,<:MSGF
:MSGHI  .DB >:MSG0,>:MSG1,>:MSG2,>:MSG3,>:MSG4,>:MSG5,>:MSG6,>:MSG7
        .DB >:MSG8,>:MSG9,>:MSGA,>:MSGB,>:MSGC,>:MSGD,>:MSGE,>:MSGF
.
