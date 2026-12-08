asm $4000
; Video card example: FONT, the //e's text in a font of the program's (see docs/apple2/VIDEOCARD.md);
; videocard-font.asm's program, another font.
; The font is "Pixelon" by StudioAKTYPE (2024, freeware, non-commercial:
; https://www.fontspace.com/pixelon-font-f114977), a 5x7 pixel font read dot for dot:
; capitals 7 rows, lowercase 5, laid out as the ROM's (a dot of space on the left, two on the
; right; M W m w @ 7 dots wide). Its 2-row descenders (g j p q y) lose a row of their bowl to
; end on the 8th, as the ROM's; its brackets, 9 rows tall, a middle one. ' , ; " % / \ ` are
; redrawn (half-dots), _ is on the 8th row.
;
; Its 96 glyphs ($20-$7F) are below, 8 bytes each in binary (bit 7 the leftmost dot, a 1 a dot):
; the program fills the RAM font with them through ADDR / DATA. FONT first loads the ROM's glyphs
; there (LOAD_ROM), so the mouse text stays; the program then writes, with the //e's numbering of
; the codes:
;   $00-$3F  inverse @-_ then space-?    the glyphs' dots inverted
;   $40-$7F  flashing, the same          normal (the card inverts them every 16 frames)
;   $80-$FF  normal @-_, space-?, @-_, `-DEL
;   alt $60-$7F (256 + $20)              inverse lowercase (ALTCHARSET, 80 columns)
; The font is the card's font 0, the VRAM's last 8 rows ($3F5C0), out of the bitmap's way.
;
; It prints a sample, then any key switches between the ROM's font and this one (FONT, font 0
; or the ROM's, $FF: the VRAM keeps the glyphs); Esc returns, the font shown kept: BASIC's prompt
; and listings in it. RESET puts the ROM's back.
; Drop this file on the emulator or paste it in the debugger console (it assembles at $4000
; with the mini-assembler, $4000-$4557), then 4000G in the console, CALL 16384 from BASIC or
; 4000G from the Monitor. It finds the card's slot (its ROM's ID bytes); without one, it beeps and returns.
;
; Mini-assembler: comments on lines of their own, labels local (":") so none is saved
; as a symbol.
;
; Registers, at $C080 + slot * $10 + offset: X holds slot * $10
:ADDR_LO  EQU $C081
:ADDR_MI  EQU $C082
:ADDR_HI  EQU $C083
:STEP_LO  EQU $C084
:STEP_HI  EQU $C085
:DATA     EQU $C086
:CMD_LO   EQU $C08A
:CMD_HI   EQU $C08B
:GO       EQU $C08C
; INTCXROM: read (bit 7 set: the //e's internal ROM at $C100-$CFFF), off, on
:RDCXROM  EQU $C015
:SLOTCX   EQU $C006
:INTCX    EQU $C007
; The keyboard: the last key (bit 7 a new one), its strobe cleared
:KBD      EQU $C000
:KBDSTRB  EQU $C010
:ESC      EQU $9B
; The Monitor: the screen cleared, a character printed; INVFLG, $FF normal, $3F inverse,
; $7F flashing
:HOME     EQU $FC58
:COUT     EQU $FDED
:INVFLG   EQU $32
;
; The font in VRAM, font 0: its glyph 0, and the alt charset's $60 (glyph 288 = $120 * 8 = $900 on)
:FONT_AT  EQU $3F5C0
:ALT60_AT EQU $3FEC0
; Zero page: a pointer, a counter, the EOR of a page written, slot * $10
:SRC      EQU $06
:BYTE     EQU $FA
:MASK     EQU $FB
:SLOT16   EQU $FC
;
:MAIN   JSR :FINDCARD
        BCC :FOUNDCARD
        ; No card: a beep
        JMP $FF3A
:FOUNDCARD
        TXA
        ASL
        ASL
        ASL
        ASL
        STA :SLOT16
        TAX
        ; FONT: the ROM's glyphs written in font 0 (FONT_AT), shown from the next VBL
        LDA #<:FONTLIST
        LDY #>:FONTLIST
        JSR :RUN
        ; A bad command: a beep
        LDA :GO,X
        AND #$40
        BEQ :LOADED
        JMP $FF3A
:LOADED JSR :WRITE
        JSR :SAMPLE
;
; A key: Esc returns; another switches between the fonts (font 0 or $FF, LOAD_ROM no more)
:KEY    LDA :KBD
        BPL :KEY
        STA :KBDSTRB
        CMP #:ESC
        BEQ :DONE
        LDA #0
        STA :FONTLIST+1
        LDA :FONTLIST+2
        EOR #$FF
        STA :FONTLIST+2
        LDX :SLOT16
        LDA #<:FONTLIST
        LDY #>:FONTLIST
        JSR :RUN
        JMP :KEY
:DONE   RTS
;
; Runs the list at YA: X slot * $10
:RUN    STA :CMD_LO,X
        TYA
        STA :CMD_HI,X
        STA :GO,X
        RTS
;
; The RAM font written through ADDR / DATA (a step of 1): the 256 glyphs of the primary charset,
; 32 at a time (a 256-byte block of GLYPHS each, its EOR), from FONT_AT; then the alt's inverse
; lowercase. The alt's $40-$5F between them, the mouse text, stay the ROM's
:WRITE  LDA #1
        STA :STEP_LO,X
        LDA #0
        STA :STEP_HI,X
        LDA #<:FONT_AT
        STA :ADDR_LO,X
        LDA #>:FONT_AT
        STA :ADDR_MI,X
        LDA #^:FONT_AT
        STA :ADDR_HI,X
        LDY #0
:WNEXT  STY :BYTE
        LDA :BLOCKS,Y
        STA :SRC
        LDA :BLOCKS+1,Y
        STA :SRC+1
        LDA :BLOCKS+2,Y
        JSR :WPAGE
        LDY :BYTE
        INY
        INY
        INY
        CPY #24
        BNE :WNEXT
        LDA #<:ALT60_AT
        STA :ADDR_LO,X
        LDA #>:ALT60_AT
        STA :ADDR_MI,X
        LDA #^:ALT60_AT
        STA :ADDR_HI,X
        LDA #<:LOWER
        STA :SRC
        LDA #>:LOWER
        STA :SRC+1
        LDA #$FF
;
; 256 bytes from SRC written to DATA: A their EOR ($FF: inverse)
:WPAGE  STA :MASK
        LDY #0
:WBYTE  LDA (:SRC),Y
        EOR :MASK
        STA :DATA,X
        INY
        BNE :WBYTE
        RTS
;
; The primary charset's 8 blocks of 32 codes: their glyphs, the EOR
:BLOCKS .DB <:UPPER, >:UPPER, $FF
        .DB <:GLYPHS, >:GLYPHS, $FF
        .DB <:UPPER, >:UPPER, 0
        .DB <:GLYPHS, >:GLYPHS, 0
        .DB <:UPPER, >:UPPER, 0
        .DB <:GLYPHS, >:GLYPHS, 0
        .DB <:UPPER, >:UPPER, 0
        .DB <:LOWER, >:LOWER, 0
;
; The sample, through COUT: in the text, 1 inverse, 2 flashing, 3 normal, 0 the end
:SAMPLE JSR :HOME
        LDA #<:TEXT
        STA :SRC
        LDA #>:TEXT
        STA :SRC+1
        LDY #0
:SCHAR  LDA (:SRC),Y
        BEQ :SDONE
        CMP #4
        BCS :SPRINT
        TAX
        LDA :MODES-1,X
        STA :INVFLG
        JMP :SSKIP
:SPRINT ORA #$80
        JSR :COUT
:SSKIP  INY
        BNE :SCHAR
        INC :SRC+1
        JMP :SCHAR
:SDONE  LDA #$FF
        STA :INVFLG
        RTS
:MODES  .DB $3F, $7F, $FF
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
        STA :SRC+1
        LDA #0
        STA :SRC
        LDY #5
:CHECK  STY :BYTE
        LDA :IDOFS,Y
        TAY
        LDA (:SRC),Y
        LDY :BYTE
        CMP :IDVALS,Y
        BNE :NOTIT
        DEY
        BPL :CHECK
        ; The $C800 space the card's again: the scan's $C3xx read gave it to the //e's 80 columns
        ; (INTC8ROM), $CFFF frees it, a read of the card's $Cn00 takes it (a G from the console may
        ; have stopped the //e in the card's firmware, at $C800-$CFFF)
        LDA $CFFF
        LDY #0
        LDA (:SRC),Y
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
; FONT: flags (LOAD_ROM $80), the font (0-7, $FF the ROM's); END
:FONTLIST
        .DB 10, $80, 0
        .DB 0
;
; The sample's text: 13 a new line
:TEXT   .DB 1
        .STR " PIXELON "
        .DB 3, 13
        .STR "by StudioAKTYPE"
        .DB 13, 13
        .STR "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
        .DB 13
        .STR "abcdefghijklmnopqrstuvwxyz"
        .DB 13
        .STR "0123456789 @:;<=>?"
        .DB 13
        .STR "!\"#$%&'()*+,-./ [\\]^_`{|}~"
        .DB 13, 13
        .STR "Sphinx of black quartz, judge my vow."
        .DB 13, 13, 2
        .STR "FLASHING"
        .DB 3
        .STR " AND "
        .DB 1
        .STR "INVERSE"
        .DB 3, 13, 13
        .STR "Any key: the ROM's font / this one"
        .DB 13
        .STR "Esc: back to BASIC, the font kept"
        .DB 13, 0
;
; The glyphs, $20-$7F: 8 rows of 8 dots each, a 1 a dot; $20-$3F at GLYPHS, $40-$5F at UPPER,
; $60-$7F at LOWER
:GLYPHS
; $20 space
        .DB %00000000
        .DB %00000000
        .DB %00000000
        .DB %00000000
        .DB %00000000
        .DB %00000000
        .DB %00000000
        .DB %00000000
; $21 !
        .DB %00010000
        .DB %00010000
        .DB %00010000
        .DB %00010000
        .DB %00010000
        .DB %00000000
        .DB %00010000
        .DB %00000000
; $22 "
        .DB %00101000
        .DB %01010000
        .DB %00000000
        .DB %00000000
        .DB %00000000
        .DB %00000000
        .DB %00000000
        .DB %00000000
; $23 #
        .DB %00000000
        .DB %00101000
        .DB %01111100
        .DB %00101000
        .DB %01111100
        .DB %00101000
        .DB %00000000
        .DB %00000000
; $24 $
        .DB %00010000
        .DB %00111100
        .DB %01000000
        .DB %00111000
        .DB %00000100
        .DB %01111000
        .DB %00010000
        .DB %00000000
; $25 %
        .DB %01100000
        .DB %01100100
        .DB %00001000
        .DB %00010000
        .DB %00100000
        .DB %01001100
        .DB %00001100
        .DB %00000000
; $26 &
        .DB %00111000
        .DB %01000100
        .DB %01000000
        .DB %00111110
        .DB %01000100
        .DB %01000100
        .DB %00111010
        .DB %00000000
; $27 '
        .DB %00010000
        .DB %00100000
        .DB %00000000
        .DB %00000000
        .DB %00000000
        .DB %00000000
        .DB %00000000
        .DB %00000000
; $28 (
        .DB %00010000
        .DB %00100000
        .DB %00100000
        .DB %00100000
        .DB %00100000
        .DB %00100000
        .DB %00100000
        .DB %00010000
; $29 )
        .DB %00100000
        .DB %00010000
        .DB %00010000
        .DB %00010000
        .DB %00010000
        .DB %00010000
        .DB %00010000
        .DB %00100000
; $2A *
        .DB %00101000
        .DB %00010000
        .DB %00101000
        .DB %00000000
        .DB %00000000
        .DB %00000000
        .DB %00000000
        .DB %00000000
; $2B +
        .DB %00000000
        .DB %00010000
        .DB %00010000
        .DB %01111100
        .DB %00010000
        .DB %00010000
        .DB %00000000
        .DB %00000000
; $2C ,
        .DB %00000000
        .DB %00000000
        .DB %00000000
        .DB %00000000
        .DB %00000000
        .DB %00000000
        .DB %00010000
        .DB %00100000
; $2D -
        .DB %00000000
        .DB %00000000
        .DB %00000000
        .DB %01111000
        .DB %00000000
        .DB %00000000
        .DB %00000000
        .DB %00000000
; $2E .
        .DB %00000000
        .DB %00000000
        .DB %00000000
        .DB %00000000
        .DB %00000000
        .DB %00000000
        .DB %00010000
        .DB %00000000
; $2F /
        .DB %00000100
        .DB %00001000
        .DB %00001000
        .DB %00010000
        .DB %00100000
        .DB %00100000
        .DB %01000000
        .DB %00000000
; $30 0
        .DB %00111000
        .DB %01000100
        .DB %01001100
        .DB %01010100
        .DB %01100100
        .DB %01000100
        .DB %00111000
        .DB %00000000
; $31 1
        .DB %00110000
        .DB %00010000
        .DB %00010000
        .DB %00010000
        .DB %00010000
        .DB %00010000
        .DB %00111000
        .DB %00000000
; $32 2
        .DB %00111000
        .DB %01000100
        .DB %00001000
        .DB %00010000
        .DB %00100000
        .DB %01000000
        .DB %01111100
        .DB %00000000
; $33 3
        .DB %00111000
        .DB %01000100
        .DB %00000100
        .DB %00111000
        .DB %00000100
        .DB %01000100
        .DB %00111000
        .DB %00000000
; $34 4
        .DB %00001000
        .DB %00011000
        .DB %00101000
        .DB %01001000
        .DB %01111100
        .DB %00001000
        .DB %00011100
        .DB %00000000
; $35 5
        .DB %01111100
        .DB %01000000
        .DB %01000000
        .DB %00111000
        .DB %00000100
        .DB %01000100
        .DB %00111000
        .DB %00000000
; $36 6
        .DB %00011000
        .DB %00100000
        .DB %01000000
        .DB %00111000
        .DB %01000100
        .DB %01000100
        .DB %00111000
        .DB %00000000
; $37 7
        .DB %01111100
        .DB %01000100
        .DB %00001000
        .DB %00010000
        .DB %00100000
        .DB %00100000
        .DB %00100000
        .DB %00000000
; $38 8
        .DB %00111000
        .DB %01000100
        .DB %01000100
        .DB %00111000
        .DB %01000100
        .DB %01000100
        .DB %00111000
        .DB %00000000
; $39 9
        .DB %00111000
        .DB %01000100
        .DB %01000100
        .DB %00111100
        .DB %00000100
        .DB %00001000
        .DB %00110000
        .DB %00000000
; $3A :
        .DB %00000000
        .DB %00000000
        .DB %00000000
        .DB %00000000
        .DB %00010000
        .DB %00000000
        .DB %00010000
        .DB %00000000
; $3B ;
        .DB %00000000
        .DB %00000000
        .DB %00000000
        .DB %00000000
        .DB %00010000
        .DB %00000000
        .DB %00010000
        .DB %00100000
; $3C <
        .DB %00000000
        .DB %00001000
        .DB %00010000
        .DB %00100000
        .DB %00010000
        .DB %00001000
        .DB %00000000
        .DB %00000000
; $3D =
        .DB %00000000
        .DB %00000000
        .DB %01111000
        .DB %00000000
        .DB %01111000
        .DB %00000000
        .DB %00000000
        .DB %00000000
; $3E >
        .DB %00000000
        .DB %00100000
        .DB %00010000
        .DB %00001000
        .DB %00010000
        .DB %00100000
        .DB %00000000
        .DB %00000000
; $3F ?
        .DB %00111000
        .DB %01000100
        .DB %00001000
        .DB %00010000
        .DB %00100000
        .DB %00000000
        .DB %00100000
        .DB %00000000
:UPPER
; $40 @
        .DB %01111100
        .DB %10000010
        .DB %10011010
        .DB %10101010
        .DB %10011100
        .DB %10000000
        .DB %01111100
        .DB %00000000
; $41 A
        .DB %00111000
        .DB %01000100
        .DB %01000100
        .DB %01111100
        .DB %01000100
        .DB %01000100
        .DB %01000100
        .DB %00000000
; $42 B
        .DB %01111000
        .DB %01000100
        .DB %01000100
        .DB %01111000
        .DB %01000100
        .DB %01000100
        .DB %01111000
        .DB %00000000
; $43 C
        .DB %00111000
        .DB %01000100
        .DB %01000000
        .DB %01000000
        .DB %01000000
        .DB %01000100
        .DB %00111000
        .DB %00000000
; $44 D
        .DB %01111000
        .DB %01000100
        .DB %01000100
        .DB %01000100
        .DB %01000100
        .DB %01000100
        .DB %01111000
        .DB %00000000
; $45 E
        .DB %01111100
        .DB %01000000
        .DB %01000000
        .DB %01110000
        .DB %01000000
        .DB %01000000
        .DB %01111100
        .DB %00000000
; $46 F
        .DB %01111100
        .DB %01000000
        .DB %01000000
        .DB %01110000
        .DB %01000000
        .DB %01000000
        .DB %01000000
        .DB %00000000
; $47 G
        .DB %00111000
        .DB %01000100
        .DB %01000000
        .DB %01011100
        .DB %01000100
        .DB %01000100
        .DB %00111000
        .DB %00000000
; $48 H
        .DB %01000100
        .DB %01000100
        .DB %01000100
        .DB %01111100
        .DB %01000100
        .DB %01000100
        .DB %01000100
        .DB %00000000
; $49 I
        .DB %00111000
        .DB %00010000
        .DB %00010000
        .DB %00010000
        .DB %00010000
        .DB %00010000
        .DB %00111000
        .DB %00000000
; $4A J
        .DB %00111100
        .DB %00000100
        .DB %00000100
        .DB %00000100
        .DB %00000100
        .DB %01000100
        .DB %00111000
        .DB %00000000
; $4B K
        .DB %01000100
        .DB %01001000
        .DB %01010000
        .DB %01100000
        .DB %01010000
        .DB %01001000
        .DB %01000100
        .DB %00000000
; $4C L
        .DB %01000000
        .DB %01000000
        .DB %01000000
        .DB %01000000
        .DB %01000000
        .DB %01000000
        .DB %01111100
        .DB %00000000
; $4D M
        .DB %11000110
        .DB %10101010
        .DB %10010010
        .DB %10000010
        .DB %10000010
        .DB %10000010
        .DB %10000010
        .DB %00000000
; $4E N
        .DB %01100100
        .DB %01010100
        .DB %01001100
        .DB %01000100
        .DB %01000100
        .DB %01000100
        .DB %01000100
        .DB %00000000
; $4F O
        .DB %00111000
        .DB %01000100
        .DB %01000100
        .DB %01000100
        .DB %01000100
        .DB %01000100
        .DB %00111000
        .DB %00000000
; $50 P
        .DB %01111000
        .DB %01000100
        .DB %01000100
        .DB %01111000
        .DB %01000000
        .DB %01000000
        .DB %01000000
        .DB %00000000
; $51 Q
        .DB %00111000
        .DB %01000100
        .DB %01000100
        .DB %01000100
        .DB %01010100
        .DB %01001000
        .DB %00110100
        .DB %00000000
; $52 R
        .DB %01111000
        .DB %01000100
        .DB %01000100
        .DB %01111000
        .DB %01010000
        .DB %01001000
        .DB %01000100
        .DB %00000000
; $53 S
        .DB %00111000
        .DB %01000100
        .DB %01000000
        .DB %00111000
        .DB %00000100
        .DB %01000100
        .DB %00111000
        .DB %00000000
; $54 T
        .DB %01111100
        .DB %00010000
        .DB %00010000
        .DB %00010000
        .DB %00010000
        .DB %00010000
        .DB %00010000
        .DB %00000000
; $55 U
        .DB %01000100
        .DB %01000100
        .DB %01000100
        .DB %01000100
        .DB %01000100
        .DB %01000100
        .DB %00111000
        .DB %00000000
; $56 V
        .DB %01000100
        .DB %01000100
        .DB %01000100
        .DB %01000100
        .DB %01000100
        .DB %00101000
        .DB %00010000
        .DB %00000000
; $57 W
        .DB %10000010
        .DB %10000010
        .DB %10000010
        .DB %10000010
        .DB %10010010
        .DB %10101010
        .DB %01000100
        .DB %00000000
; $58 X
        .DB %01000100
        .DB %01000100
        .DB %00101000
        .DB %00010000
        .DB %00101000
        .DB %01000100
        .DB %01000100
        .DB %00000000
; $59 Y
        .DB %01000100
        .DB %01000100
        .DB %01000100
        .DB %00101000
        .DB %00010000
        .DB %00010000
        .DB %00010000
        .DB %00000000
; $5A Z
        .DB %01111100
        .DB %00000100
        .DB %00001000
        .DB %00010000
        .DB %00100000
        .DB %01000000
        .DB %01111100
        .DB %00000000
; $5B [
        .DB %00110000
        .DB %00100000
        .DB %00100000
        .DB %00100000
        .DB %00100000
        .DB %00100000
        .DB %00100000
        .DB %00110000
; $5C \
        .DB %01000000
        .DB %00100000
        .DB %00100000
        .DB %00010000
        .DB %00001000
        .DB %00001000
        .DB %00000100
        .DB %00000000
; $5D ]
        .DB %00110000
        .DB %00010000
        .DB %00010000
        .DB %00010000
        .DB %00010000
        .DB %00010000
        .DB %00010000
        .DB %00110000
; $5E ^
        .DB %00010000
        .DB %00101000
        .DB %01000100
        .DB %00000000
        .DB %00000000
        .DB %00000000
        .DB %00000000
        .DB %00000000
; $5F _
        .DB %00000000
        .DB %00000000
        .DB %00000000
        .DB %00000000
        .DB %00000000
        .DB %00000000
        .DB %00000000
        .DB %01111100
:LOWER
; $60 `
        .DB %00100000
        .DB %00010000
        .DB %00000000
        .DB %00000000
        .DB %00000000
        .DB %00000000
        .DB %00000000
        .DB %00000000
; $61 a
        .DB %00000000
        .DB %00000000
        .DB %01111000
        .DB %00000100
        .DB %00111100
        .DB %01000100
        .DB %00111100
        .DB %00000000
; $62 b
        .DB %01000000
        .DB %01000000
        .DB %01111000
        .DB %01000100
        .DB %01000100
        .DB %01000100
        .DB %01111000
        .DB %00000000
; $63 c
        .DB %00000000
        .DB %00000000
        .DB %00111000
        .DB %01000100
        .DB %01000000
        .DB %01000100
        .DB %00111000
        .DB %00000000
; $64 d
        .DB %00000100
        .DB %00000100
        .DB %00111100
        .DB %01000100
        .DB %01000100
        .DB %01000100
        .DB %00111100
        .DB %00000000
; $65 e
        .DB %00000000
        .DB %00000000
        .DB %00111000
        .DB %01000100
        .DB %01111100
        .DB %01000000
        .DB %00111000
        .DB %00000000
; $66 f
        .DB %00011100
        .DB %00100000
        .DB %01111000
        .DB %00100000
        .DB %00100000
        .DB %00100000
        .DB %00100000
        .DB %00000000
; $67 g
        .DB %00000000
        .DB %00000000
        .DB %00111100
        .DB %01000100
        .DB %01000100
        .DB %00111100
        .DB %00000100
        .DB %01111000
; $68 h
        .DB %01000000
        .DB %01000000
        .DB %01111000
        .DB %01000100
        .DB %01000100
        .DB %01000100
        .DB %01000100
        .DB %00000000
; $69 i
        .DB %00010000
        .DB %00000000
        .DB %00010000
        .DB %00010000
        .DB %00010000
        .DB %00010000
        .DB %00010000
        .DB %00000000
; $6A j
        .DB %00001000
        .DB %00000000
        .DB %00001000
        .DB %00001000
        .DB %00001000
        .DB %00001000
        .DB %00001000
        .DB %00110000
; $6B k
        .DB %01000000
        .DB %01000000
        .DB %01001000
        .DB %01010000
        .DB %01100000
        .DB %01010000
        .DB %01001000
        .DB %00000000
; $6C l
        .DB %00010000
        .DB %00010000
        .DB %00010000
        .DB %00010000
        .DB %00010000
        .DB %00010000
        .DB %00010000
        .DB %00000000
; $6D m
        .DB %00000000
        .DB %00000000
        .DB %11111100
        .DB %10010010
        .DB %10010010
        .DB %10010010
        .DB %10010010
        .DB %00000000
; $6E n
        .DB %00000000
        .DB %00000000
        .DB %01111000
        .DB %01000100
        .DB %01000100
        .DB %01000100
        .DB %01000100
        .DB %00000000
; $6F o
        .DB %00000000
        .DB %00000000
        .DB %00111000
        .DB %01000100
        .DB %01000100
        .DB %01000100
        .DB %00111000
        .DB %00000000
; $70 p
        .DB %00000000
        .DB %00000000
        .DB %01111000
        .DB %01000100
        .DB %01000100
        .DB %01111000
        .DB %01000000
        .DB %01000000
; $71 q
        .DB %00000000
        .DB %00000000
        .DB %00111100
        .DB %01000100
        .DB %01000100
        .DB %00111100
        .DB %00000100
        .DB %00000100
; $72 r
        .DB %00000000
        .DB %00000000
        .DB %00111000
        .DB %01000000
        .DB %01000000
        .DB %01000000
        .DB %01000000
        .DB %00000000
; $73 s
        .DB %00000000
        .DB %00000000
        .DB %00111100
        .DB %01000000
        .DB %00111000
        .DB %00000100
        .DB %01111000
        .DB %00000000
; $74 t
        .DB %00100000
        .DB %00100000
        .DB %01111000
        .DB %00100000
        .DB %00100000
        .DB %00100000
        .DB %00011000
        .DB %00000000
; $75 u
        .DB %00000000
        .DB %00000000
        .DB %01000100
        .DB %01000100
        .DB %01000100
        .DB %01000100
        .DB %00111000
        .DB %00000000
; $76 v
        .DB %00000000
        .DB %00000000
        .DB %01000100
        .DB %01000100
        .DB %01000100
        .DB %00101000
        .DB %00010000
        .DB %00000000
; $77 w
        .DB %00000000
        .DB %00000000
        .DB %10000010
        .DB %10010010
        .DB %10010010
        .DB %10010010
        .DB %01101100
        .DB %00000000
; $78 x
        .DB %00000000
        .DB %00000000
        .DB %01000100
        .DB %00101000
        .DB %00010000
        .DB %00101000
        .DB %01000100
        .DB %00000000
; $79 y
        .DB %00000000
        .DB %00000000
        .DB %01000100
        .DB %01000100
        .DB %01000100
        .DB %00111100
        .DB %00000100
        .DB %01111000
; $7A z
        .DB %00000000
        .DB %00000000
        .DB %01110100
        .DB %00001000
        .DB %00010000
        .DB %00100000
        .DB %01011100
        .DB %00000000
; $7B {
        .DB %00001000
        .DB %00010000
        .DB %00010000
        .DB %00100000
        .DB %00010000
        .DB %00010000
        .DB %00010000
        .DB %00001000
; $7C |
        .DB %00010000
        .DB %00010000
        .DB %00010000
        .DB %00010000
        .DB %00010000
        .DB %00010000
        .DB %00010000
        .DB %00010000
; $7D }
        .DB %00100000
        .DB %00010000
        .DB %00010000
        .DB %00001000
        .DB %00010000
        .DB %00010000
        .DB %00010000
        .DB %00100000
; $7E ~
        .DB %00000000
        .DB %00000000
        .DB %00000000
        .DB %00100000
        .DB %01010100
        .DB %00001000
        .DB %00000000
        .DB %00000000
; $7F DEL
        .DB %01010100
        .DB %10101010
        .DB %01010100
        .DB %10101010
        .DB %01010100
        .DB %10101010
        .DB %01010100
        .DB %00000000
.
