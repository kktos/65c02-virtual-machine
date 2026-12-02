asm $4000
; Video card example: FONT, the //e's text in a font of the program's (see docs/VIDEOCARD.md).
; The font is "Return of the Boss" by GameDevDan (FontStruct, 2019, free for non-commercial use:
; https://www.fontspace.com/return-of-the-boss-font-f152975), its 11-dot tall capitals reduced
; to the card's 8x8 cells: strokes 3 dots thick, capitals 7 rows, lowercase 5, descenders on
; the 8th; a dot of space on the right.
;
; Its 96 glyphs ($20-$7F) are below as pictures, 8 strings of 8 characters each ('#' a dot): the
; 6502 packs them into bytes (bit 7 the leftmost dot), then fills the RAM font through ADDR /
; DATA. FONT first loads the ROM's glyphs there (LOAD_ROM), so the mouse text stays; the program
; then writes, with the //e's numbering of the codes:
;   $00-$3F  inverse @-_ then space-?    the glyphs' dots inverted
;   $40-$7F  flashing, the same          normal (the card inverts them every 16 frames)
;   $80-$FF  normal @-_, space-?, @-_, `-DEL
;   alt $60-$7F (256 + $20)              inverse lowercase (ALTCHARSET, 80 columns)
; The font sits in the VRAM's last 8 rows ($3F5C0), out of the bitmap's way.
;
; It prints a sample, then any key switches between the ROM's font and this one (FONT with the
; RAM flag or not: the VRAM keeps the glyphs); Esc returns, the font shown kept: BASIC's prompt
; and listings in it. RESET puts the ROM's back.
; Drop this file on the emulator or paste it in the debugger console (it assembles at $4000
; with the mini-assembler, $4000-$5A9E, the packed glyphs at $6000-$62FF: hi-res page 2
; and above, free in text mode), then 4000G in the console, CALL 16384 from BASIC or 4000G from
; the Monitor. It finds the card's slot (its ROM's ID bytes); without one, it beeps and returns.
;
; Mini-assembler: comments on lines of their own, labels local (":") so none is saved
; as a symbol, and no < / > operators (&$FF, /256).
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
; The font in VRAM: its glyph 0, and the alt charset's $60 (glyph 288 = $120 * 8 = $900 on)
:FONT_AT  EQU $3F5C0
:ALT60_AT EQU $3FEC0
; The glyphs packed, 8 bytes each: $20-$3F, $40-$5F, $60-$7F, a page each
:PACKED   EQU $6000
; Zero page: two pointers, a byte being packed, the EOR of a page written, slot * $10
:SRC      EQU $06
:DST      EQU $08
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
        JSR :PACK
        LDX :SLOT16
        ; FONT: the ROM's glyphs written at FONT_AT, the font there shown from the next VBL
        LDA #$81
        STA :FONTLIST+1
        LDA #:FONTLIST&$FF
        LDY #:FONTLIST/256
        JSR :RUN
        ; A bad command: a beep
        LDA :GO,X
        AND #$40
        BEQ :LOADED
        JMP $FF3A
:LOADED JSR :WRITE
        JSR :SAMPLE
;
; A key: Esc returns; another switches between the fonts (FONT's RAM flag, LOAD_ROM no more)
:KEY    LDA :KBD
        BPL :KEY
        STA :KBDSTRB
        CMP #:ESC
        BEQ :DONE
        LDA :FONTLIST+1
        AND #$01
        EOR #$01
        STA :FONTLIST+1
        LDX :SLOT16
        LDA #:FONTLIST&$FF
        LDY #:FONTLIST/256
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
; The pictures (GLYPHS) packed at PACKED: 8 characters a byte, '#' (below '.') a dot. Each
; character compared with '.' leaves the carry clear for a dot, rotated into BYTE from the
; right: after 8, the first is bit 7, the dots 0: inverted back
:PACK   LDA #:GLYPHS&$FF
        STA :SRC
        LDA #:GLYPHS/256
        STA :SRC+1
        LDA #:PACKED&$FF
        STA :DST
        LDA #:PACKED/256
        STA :DST+1
:PBYTE  LDY #0
:PBIT   LDA (:SRC),Y
        CMP #$2E
        ROL :BYTE
        INY
        CPY #8
        BNE :PBIT
        LDA :BYTE
        EOR #$FF
        LDY #0
        STA (:DST),Y
        ; The next 8 characters, the next byte, till the 96 glyphs' 768
        LDA :SRC
        CLC
        ADC #8
        STA :SRC
        BCC :PNEXT
        INC :SRC+1
:PNEXT  INC :DST
        BNE :PBYTE
        INC :DST+1
        LDA :DST+1
        CMP #:PACKED/256+3
        BNE :PBYTE
        RTS
;
; The RAM font written through ADDR / DATA (a step of 1): the 256 glyphs of the primary charset,
; 32 at a time (a page of PACKED each, its EOR), from FONT_AT; then the alt's inverse lowercase.
; The alt's $40-$5F between them, the mouse text, stay the ROM's
:WRITE  LDA #1
        STA :STEP_LO,X
        LDA #0
        STA :STEP_HI,X
        LDA #:FONT_AT&$FF
        STA :ADDR_LO,X
        LDA #:FONT_AT/256&$FF
        STA :ADDR_MI,X
        LDA #:FONT_AT/65536&3
        STA :ADDR_HI,X
        LDY #0
:WNEXT  STY :BYTE
        LDA :BLOCKS+1,Y
        PHA
        LDA :BLOCKS,Y
        TAY
        PLA
        JSR :WPAGE
        LDY :BYTE
        INY
        INY
        CPY #16
        BNE :WNEXT
        LDA #:ALT60_AT&$FF
        STA :ADDR_LO,X
        LDA #:ALT60_AT/256&$FF
        STA :ADDR_MI,X
        LDA #:ALT60_AT/65536&3
        STA :ADDR_HI,X
        LDY #:PACKED/256+2
        LDA #$FF
;
; A page of PACKED written to DATA: Y the page, A its EOR ($FF: inverse)
:WPAGE  STA :MASK
        STY :SRC+1
        LDY #0
        STY :SRC
:WBYTE  LDA (:SRC),Y
        EOR :MASK
        STA :DATA,X
        INY
        BNE :WBYTE
        RTS
;
; The primary charset's 8 blocks of 32 codes: PACKED's page, its EOR
:BLOCKS .DB :PACKED/256+1, $FF
        .DB :PACKED/256, $FF
        .DB :PACKED/256+1, 0
        .DB :PACKED/256, 0
        .DB :PACKED/256+1, 0
        .DB :PACKED/256, 0
        .DB :PACKED/256+1, 0
        .DB :PACKED/256+2, 0
;
; The sample, through COUT: in the text, 1 inverse, 2 flashing, 3 normal, 0 the end
:SAMPLE JSR :HOME
        LDA #:TEXT&$FF
        STA :SRC
        LDA #:TEXT/256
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
; FONT: flags (RAM $01, LOAD_ROM $80), the font's VRAM address (3 bytes); END
:FONTLIST
        .DB 10, $81
        .DB :FONT_AT&$FF, :FONT_AT/256&$FF, :FONT_AT/65536&3
        .DB 0
;
; The sample's text: 13 a new line
:TEXT   .DB 1
        .STR " RETURN OF THE BOSS "
        .DB 3, 13
        .STR "by GameDevDan, on FontStruct"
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
; The glyphs, $20-$7F: 8 rows of 8 dots each, '#' a dot
:GLYPHS
; $20 space
        .STR "........"
        .STR "........"
        .STR "........"
        .STR "........"
        .STR "........"
        .STR "........"
        .STR "........"
        .STR "........"
; $21 !
        .STR "..###..."
        .STR "..###..."
        .STR "..###..."
        .STR "..###..."
        .STR "..###..."
        .STR "..###..."
        .STR "..###..."
        .STR "........"
; $22 "
        .STR "###.###."
        .STR "###.###."
        .STR "##..##.."
        .STR "........"
        .STR "........"
        .STR "........"
        .STR "........"
        .STR "........"
; $23 #
        .STR ".##.##.."
        .STR ".##.##.."
        .STR "#######."
        .STR ".##.##.."
        .STR "#######."
        .STR ".##.##.."
        .STR ".##.##.."
        .STR "........"
; $24 $
        .STR "...#...."
        .STR ".######."
        .STR "###....."
        .STR ".#####.."
        .STR "....###."
        .STR "######.."
        .STR "...#...."
        .STR "........"
; $25 %
        .STR "##...##."
        .STR "##..###."
        .STR "...###.."
        .STR "..###..."
        .STR ".###...."
        .STR "###..##."
        .STR "##...##."
        .STR "........"
; $26 &
        .STR ".###...."
        .STR "##.##..."
        .STR "##.##..."
        .STR ".###...."
        .STR "##.#.##."
        .STR "##..##.."
        .STR ".###.##."
        .STR "........"
; $27 '
        .STR "..###..."
        .STR "..###..."
        .STR "..##...."
        .STR "........"
        .STR "........"
        .STR "........"
        .STR "........"
        .STR "........"
; $28 (
        .STR "...###.."
        .STR ".####..."
        .STR ".###...."
        .STR ".###...."
        .STR ".###...."
        .STR ".####..."
        .STR "...###.."
        .STR "........"
; $29 )
        .STR ".###...."
        .STR "..####.."
        .STR "...###.."
        .STR "...###.."
        .STR "...###.."
        .STR "..####.."
        .STR ".###...."
        .STR "........"
; $2A *
        .STR "...#...."
        .STR "#######."
        .STR ".#####.."
        .STR ".#####.."
        .STR "###.###."
        .STR "........"
        .STR "........"
        .STR "........"
; $2B +
        .STR "........"
        .STR "..###..."
        .STR "..###..."
        .STR "#######."
        .STR "..###..."
        .STR "..###..."
        .STR "........"
        .STR "........"
; $2C ,
        .STR "........"
        .STR "........"
        .STR "........"
        .STR "........"
        .STR "........"
        .STR "..###..."
        .STR "..###..."
        .STR "..###..."
; $2D -
        .STR "........"
        .STR "........"
        .STR "........"
        .STR "#######."
        .STR "........"
        .STR "........"
        .STR "........"
        .STR "........"
; $2E .
        .STR "........"
        .STR "........"
        .STR "........"
        .STR "........"
        .STR "........"
        .STR "..###..."
        .STR "..###..."
        .STR "........"
; $2F /
        .STR "...###.."
        .STR "..###..."
        .STR ".###...."
        .STR ".###...."
        .STR "###....."
        .STR "###....."
        .STR "###....."
        .STR "........"
; $30 0
        .STR ".#####.."
        .STR "###.###."
        .STR "###.###."
        .STR "###.###."
        .STR "###.###."
        .STR "###.###."
        .STR ".#####.."
        .STR "........"
; $31 1
        .STR "...###.."
        .STR ".#####.."
        .STR "...###.."
        .STR "...###.."
        .STR "...###.."
        .STR "...###.."
        .STR "...###.."
        .STR "........"
; $32 2
        .STR ".#####.."
        .STR "###.###."
        .STR "...####."
        .STR "..###..."
        .STR ".###...."
        .STR "###....."
        .STR "#######."
        .STR "........"
; $33 3
        .STR ".#####.."
        .STR "###.###."
        .STR "....###."
        .STR "..####.."
        .STR "....###."
        .STR "###.###."
        .STR ".#####.."
        .STR "........"
; $34 4
        .STR "###.###."
        .STR "###.###."
        .STR "###.###."
        .STR "###.###."
        .STR "#######."
        .STR "....###."
        .STR "....###."
        .STR "........"
; $35 5
        .STR "#######."
        .STR "###....."
        .STR "#######."
        .STR "....###."
        .STR "....###."
        .STR "###.###."
        .STR ".#####.."
        .STR "........"
; $36 6
        .STR ".#####.."
        .STR "###.###."
        .STR "######.."
        .STR "###.###."
        .STR "###.###."
        .STR "###.###."
        .STR ".#####.."
        .STR "........"
; $37 7
        .STR "#######."
        .STR "###.###."
        .STR "....###."
        .STR "...###.."
        .STR ".####..."
        .STR ".###...."
        .STR ".###...."
        .STR "........"
; $38 8
        .STR ".#####.."
        .STR "###.###."
        .STR "###.###."
        .STR ".#####.."
        .STR "###.###."
        .STR "###.###."
        .STR ".#####.."
        .STR "........"
; $39 9
        .STR ".#####.."
        .STR "###.###."
        .STR "###.###."
        .STR "###.###."
        .STR ".######."
        .STR "###.###."
        .STR ".#####.."
        .STR "........"
; $3A :
        .STR "........"
        .STR "..###..."
        .STR "..###..."
        .STR "........"
        .STR "........"
        .STR "..###..."
        .STR "..###..."
        .STR "........"
; $3B ;
        .STR "........"
        .STR "..###..."
        .STR "..###..."
        .STR "........"
        .STR "........"
        .STR "..###..."
        .STR "..###..."
        .STR "..###..."
; $3C <
        .STR "........"
        .STR "...####."
        .STR ".####..."
        .STR "###....."
        .STR ".####..."
        .STR "...####."
        .STR "........"
        .STR "........"
; $3D =
        .STR "........"
        .STR "........"
        .STR "#######."
        .STR "........"
        .STR "#######."
        .STR "........"
        .STR "........"
        .STR "........"
; $3E >
        .STR "........"
        .STR "####...."
        .STR "..####.."
        .STR "....###."
        .STR "..####.."
        .STR "####...."
        .STR "........"
        .STR "........"
; $3F ?
        .STR ".#####.."
        .STR "###.###."
        .STR "....###."
        .STR "...###.."
        .STR "..##...."
        .STR "..##...."
        .STR "..##...."
        .STR "........"
; $40 @
        .STR ".#####.."
        .STR "##...##."
        .STR "##.####."
        .STR "##.#.##."
        .STR "##.####."
        .STR "##......"
        .STR ".#####.."
        .STR "........"
; $41 A
        .STR ".#####.."
        .STR "###.###."
        .STR "###.###."
        .STR "#######."
        .STR "###.###."
        .STR "###.###."
        .STR "###.###."
        .STR "........"
; $42 B
        .STR "######.."
        .STR "###.###."
        .STR "###.###."
        .STR "######.."
        .STR "###.###."
        .STR "###.###."
        .STR "######.."
        .STR "........"
; $43 C
        .STR ".#####.."
        .STR "###.###."
        .STR "###....."
        .STR "###....."
        .STR "###....."
        .STR "###.###."
        .STR ".#####.."
        .STR "........"
; $44 D
        .STR "######.."
        .STR "###.###."
        .STR "###.###."
        .STR "###.###."
        .STR "###.###."
        .STR "###.###."
        .STR "######.."
        .STR "........"
; $45 E
        .STR "#######."
        .STR "###....."
        .STR "###....."
        .STR "######.."
        .STR "###....."
        .STR "###....."
        .STR "#######."
        .STR "........"
; $46 F
        .STR "#######."
        .STR "###....."
        .STR "###....."
        .STR "######.."
        .STR "###....."
        .STR "###....."
        .STR "###....."
        .STR "........"
; $47 G
        .STR ".#####.."
        .STR "###.###."
        .STR "###....."
        .STR "###.###."
        .STR "###.###."
        .STR "###.###."
        .STR ".#####.."
        .STR "........"
; $48 H
        .STR "###.###."
        .STR "###.###."
        .STR "###.###."
        .STR "#######."
        .STR "###.###."
        .STR "###.###."
        .STR "###.###."
        .STR "........"
; $49 I
        .STR "..###..."
        .STR "..###..."
        .STR "..###..."
        .STR "..###..."
        .STR "..###..."
        .STR "..###..."
        .STR "..###..."
        .STR "........"
; $4A J
        .STR ".######."
        .STR "....###."
        .STR "....###."
        .STR "....###."
        .STR "....###."
        .STR "###.###."
        .STR ".#####.."
        .STR "........"
; $4B K
        .STR "###.###."
        .STR "###.###."
        .STR "###.###."
        .STR "#####..."
        .STR "###.###."
        .STR "###.###."
        .STR "###.###."
        .STR "........"
; $4C L
        .STR "###....."
        .STR "###....."
        .STR "###....."
        .STR "###....."
        .STR "###....."
        .STR "###....."
        .STR "#######."
        .STR "........"
; $4D M
        .STR ".##.##.."
        .STR "#######."
        .STR "##.#.##."
        .STR "##.#.##."
        .STR "##...##."
        .STR "##...##."
        .STR "##...##."
        .STR "........"
; $4E N
        .STR "##...##."
        .STR "###..##."
        .STR "####.##."
        .STR "##.####."
        .STR "##..###."
        .STR "##...##."
        .STR "##...##."
        .STR "........"
; $4F O
        .STR ".#####.."
        .STR "###.###."
        .STR "###.###."
        .STR "###.###."
        .STR "###.###."
        .STR "###.###."
        .STR ".#####.."
        .STR "........"
; $50 P
        .STR "######.."
        .STR "###.###."
        .STR "###.###."
        .STR "######.."
        .STR "###....."
        .STR "###....."
        .STR "###....."
        .STR "........"
; $51 Q
        .STR ".#####.."
        .STR "###.###."
        .STR "###.###."
        .STR "###.###."
        .STR "###.###."
        .STR "###.##.."
        .STR ".####.#."
        .STR "........"
; $52 R
        .STR "######.."
        .STR "###.###."
        .STR "###.###."
        .STR "######.."
        .STR "###.###."
        .STR "###.###."
        .STR "###.###."
        .STR "........"
; $53 S
        .STR ".#####.."
        .STR "###.###."
        .STR "###....."
        .STR ".#####.."
        .STR "....###."
        .STR "###.###."
        .STR ".#####.."
        .STR "........"
; $54 T
        .STR "#######."
        .STR "..###..."
        .STR "..###..."
        .STR "..###..."
        .STR "..###..."
        .STR "..###..."
        .STR "..###..."
        .STR "........"
; $55 U
        .STR "###.###."
        .STR "###.###."
        .STR "###.###."
        .STR "###.###."
        .STR "###.###."
        .STR "###.###."
        .STR ".#####.."
        .STR "........"
; $56 V
        .STR "###.###."
        .STR "###.###."
        .STR "###.###."
        .STR "###.###."
        .STR "###.###."
        .STR ".##.##.."
        .STR "..###..."
        .STR "........"
; $57 W
        .STR "##...##."
        .STR "##...##."
        .STR "##...##."
        .STR "##.#.##."
        .STR "##.#.##."
        .STR "#######."
        .STR ".##.##.."
        .STR "........"
; $58 X
        .STR "###.###."
        .STR "###.###."
        .STR ".#####.."
        .STR "...#...."
        .STR ".#####.."
        .STR "###.###."
        .STR "###.###."
        .STR "........"
; $59 Y
        .STR "###.###."
        .STR "###.###."
        .STR "###.###."
        .STR ".#####.."
        .STR "..###..."
        .STR "..###..."
        .STR "..###..."
        .STR "........"
; $5A Z
        .STR "#######."
        .STR "....###."
        .STR "...####."
        .STR "..###..."
        .STR "####...."
        .STR "###....."
        .STR "#######."
        .STR "........"
; $5B [
        .STR ".####..."
        .STR ".###...."
        .STR ".###...."
        .STR ".###...."
        .STR ".###...."
        .STR ".###...."
        .STR ".####..."
        .STR "........"
; $5C \
        .STR "###....."
        .STR ".###...."
        .STR "..###..."
        .STR "..###..."
        .STR "...###.."
        .STR "...###.."
        .STR "...###.."
        .STR "........"
; $5D ]
        .STR ".####..."
        .STR "..###..."
        .STR "..###..."
        .STR "..###..."
        .STR "..###..."
        .STR "..###..."
        .STR ".####..."
        .STR "........"
; $5E ^
        .STR "...#...."
        .STR ".#####.."
        .STR "##...##."
        .STR "........"
        .STR "........"
        .STR "........"
        .STR "........"
        .STR "........"
; $5F _
        .STR "........"
        .STR "........"
        .STR "........"
        .STR "........"
        .STR "........"
        .STR "........"
        .STR "#######."
        .STR "........"
; $60 `
        .STR "..##...."
        .STR "...##..."
        .STR "........"
        .STR "........"
        .STR "........"
        .STR "........"
        .STR "........"
        .STR "........"
; $61 a
        .STR "........"
        .STR "........"
        .STR ".#####.."
        .STR "....###."
        .STR "#######."
        .STR "###.###."
        .STR ".####.#."
        .STR "........"
; $62 b
        .STR "###....."
        .STR "###....."
        .STR "######.."
        .STR "###.###."
        .STR "###.###."
        .STR "###.###."
        .STR "#.####.."
        .STR "........"
; $63 c
        .STR "........"
        .STR "........"
        .STR ".#####.."
        .STR "###.###."
        .STR "###....."
        .STR "###.###."
        .STR ".#####.."
        .STR "........"
; $64 d
        .STR "....###."
        .STR "....###."
        .STR ".######."
        .STR "###.###."
        .STR "###.###."
        .STR "###.###."
        .STR ".####.#."
        .STR "........"
; $65 e
        .STR "........"
        .STR "........"
        .STR ".#####.."
        .STR "###.###."
        .STR "#######."
        .STR "###....."
        .STR ".#####.."
        .STR "........"
; $66 f
        .STR "..####.."
        .STR ".###.##."
        .STR ".###...."
        .STR "######.."
        .STR ".###...."
        .STR ".###...."
        .STR ".###...."
        .STR "........"
; $67 g
        .STR "........"
        .STR "........"
        .STR ".####.#."
        .STR "###.###."
        .STR "###.###."
        .STR "###.###."
        .STR ".######."
        .STR "..#####."
; $68 h
        .STR "###....."
        .STR "###....."
        .STR "######.."
        .STR "###.###."
        .STR "###.###."
        .STR "###.###."
        .STR "###.###."
        .STR "........"
; $69 i
        .STR "..###..."
        .STR "........"
        .STR ".####..."
        .STR "..###..."
        .STR "..###..."
        .STR "..###..."
        .STR ".#####.."
        .STR "........"
; $6A j
        .STR "...###.."
        .STR "........"
        .STR "..####.."
        .STR "...###.."
        .STR "...###.."
        .STR "...###.."
        .STR "...###.."
        .STR ".####..."
; $6B k
        .STR "###....."
        .STR "###....."
        .STR "###.###."
        .STR "###.###."
        .STR "#####..."
        .STR "###.###."
        .STR "###.###."
        .STR "........"
; $6C l
        .STR ".###...."
        .STR ".###...."
        .STR ".###...."
        .STR ".###...."
        .STR ".###...."
        .STR ".###...."
        .STR "..###..."
        .STR "........"
; $6D m
        .STR "........"
        .STR "........"
        .STR "######.."
        .STR "##.#.##."
        .STR "##.#.##."
        .STR "##.#.##."
        .STR "##.#.##."
        .STR "........"
; $6E n
        .STR "........"
        .STR "........"
        .STR "#.####.."
        .STR "###.###."
        .STR "###.###."
        .STR "###.###."
        .STR "###.###."
        .STR "........"
; $6F o
        .STR "........"
        .STR "........"
        .STR ".#####.."
        .STR "###.###."
        .STR "###.###."
        .STR "###.###."
        .STR ".#####.."
        .STR "........"
; $70 p
        .STR "........"
        .STR "........"
        .STR "#.####.."
        .STR "###.###."
        .STR "###.###."
        .STR "###.###."
        .STR "######.."
        .STR "###....."
; $71 q
        .STR "........"
        .STR "........"
        .STR ".####.#."
        .STR "###.###."
        .STR "###.###."
        .STR "###.###."
        .STR ".######."
        .STR "....###."
; $72 r
        .STR "........"
        .STR "........"
        .STR "#.####.."
        .STR "###.###."
        .STR "###.###."
        .STR "###....."
        .STR "###....."
        .STR "........"
; $73 s
        .STR "........"
        .STR "........"
        .STR ".#####.."
        .STR "###.###."
        .STR "######.."
        .STR "###.###."
        .STR ".#####.."
        .STR "........"
; $74 t
        .STR "........"
        .STR ".###...."
        .STR "######.."
        .STR ".###...."
        .STR ".###...."
        .STR ".###.##."
        .STR "..####.."
        .STR "........"
; $75 u
        .STR "........"
        .STR "........"
        .STR "###.###."
        .STR "###.###."
        .STR "###.###."
        .STR "###.###."
        .STR ".####.#."
        .STR "........"
; $76 v
        .STR "........"
        .STR "........"
        .STR "###.###."
        .STR "###.###."
        .STR "###.###."
        .STR ".##.##.."
        .STR "..###..."
        .STR "........"
; $77 w
        .STR "........"
        .STR "........"
        .STR "##...##."
        .STR "##.#.##."
        .STR "##.#.##."
        .STR "#######."
        .STR ".##.##.."
        .STR "........"
; $78 x
        .STR "........"
        .STR "........"
        .STR "###.###."
        .STR ".##.##.."
        .STR "..###..."
        .STR ".#####.."
        .STR "###.###."
        .STR "........"
; $79 y
        .STR "........"
        .STR "........"
        .STR "###.###."
        .STR "###.###."
        .STR "###.###."
        .STR "###.###."
        .STR ".######."
        .STR "..#####."
; $7A z
        .STR "........"
        .STR "........"
        .STR "#######."
        .STR "....###."
        .STR "..####.."
        .STR "####...."
        .STR "#######."
        .STR "........"
; $7B {
        .STR "...###.."
        .STR "..###..."
        .STR "..###..."
        .STR ".###...."
        .STR "..###..."
        .STR "..###..."
        .STR "...###.."
        .STR "........"
; $7C |
        .STR "..###..."
        .STR "..###..."
        .STR "..###..."
        .STR "..###..."
        .STR "..###..."
        .STR "..###..."
        .STR "..###..."
        .STR "........"
; $7D }
        .STR ".###...."
        .STR "..###..."
        .STR "..###..."
        .STR "...###.."
        .STR "..###..."
        .STR "..###..."
        .STR ".###...."
        .STR "........"
; $7E ~
        .STR "........"
        .STR "........"
        .STR ".###..#."
        .STR "#######."
        .STR "#..###.."
        .STR "........"
        .STR "........"
        .STR "........"
; $7F DEL
        .STR ".#.#.#.."
        .STR "#.#.#.#."
        .STR ".#.#.#.."
        .STR "#.#.#.#."
        .STR ".#.#.#.."
        .STR "#.#.#.#."
        .STR ".#.#.#.."
        .STR "........"
.
