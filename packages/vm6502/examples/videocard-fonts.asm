asm $4000
; Video card example: FONT, the //e's text in four fonts, switched by a key (see
; docs/apple2/VIDEOCARD.md, FONT and The VRAM's layout). Three RAM fonts, the card's numbered
; ones, and the ROM's:
;   font 0  "Return of the Boss" by GameDevDan (videocard-font.asm's)
;   font 1  "Pixelon" by StudioAKTYPE (videocard-font-pixelon.asm's)
;   font 2  the emulator's debug bar's (src/machines/apple2/video/debug/arcade.font.ts): capitals,
;           digits, symbols $20-$5A; as on the bar, the lowercase drawn as capitals and the codes
;           it hasn't ([ \ ] ^ _ ` { | } ~ DEL) a solid block
;   $FF     the ROM's
; Their 96 glyphs ($20-$7F) are below, 8 bytes each, a byte a row from the top, bit 7 the left
; dot. FONT loads the ROM's glyphs in fonts 0-2 first (LOAD_ROM: the mouse text kept), then the
; program writes each through ADDR / DATA, with the //e's numbering of the codes (as
; videocard-font.asm does):
;   $00-$3F  inverse @-_ then space-?    the glyphs' dots inverted
;   $40-$7F  flashing, the same          normal (the card inverts them every 16 frames)
;   $80-$FF  normal @-_, space-?, @-_, `-DEL
;   alt $60-$7F (256 + $20)              inverse lowercase (ALTCHARSET, 80 columns)
; The fonts sit at their places, 8 rows each from the VRAM's end: font n at row 811 - 8n.
;
; It prints a sample in the font shown. 0 the ROM's, 1-3 fonts 0-2, another key the next one
; (FONT, from the next VBL: the VRAM keeps the glyphs); Esc returns, the font shown kept: BASIC's
; prompt and listings in it. RESET puts the ROM's back.
; Drop this file on the emulator or paste it in the debugger console (it assembles at $4000
; with the mini-assembler, $4000-$4C78), then 4000G in the console, CALL 16384 from BASIC or
; 4000G from the Monitor. It finds the card's slot (its ROM's ID bytes); without one, it beeps and returns.
;
; Mini-assembler: labels local (":") so none is saved as a symbol.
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
:KEY0     EQU $B0
; The Monitor: the screen cleared, a character printed; INVFLG, $FF normal, $3F inverse,
; $7F flashing
:HOME     EQU $FC58
:COUT     EQU $FDED
:INVFLG   EQU $32
;
; The fonts in VRAM, font n at (811 - 8n) * 320: its glyph 0, and the alt charset's $60
; (glyph 288 = $120 * 8 = $900 on)
:FONT0    EQU $3F5C0
:FONT1    EQU $3EBC0
:FONT2    EQU $3E1C0
; Zero page: a pointer, a counter, the EOR of a page written, slot * $10, the font written,
; the choice shown (0 the ROM's, 1-3 fonts 0-2)
:SRC      EQU $06
:BYTE     EQU $FA
:MASK     EQU $FB
:SLOT16   EQU $FC
:FNUM     EQU $FD
:CHOICE   EQU $FE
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
        ; FONT: the ROM's glyphs written in fonts 0-2, at once
        LDA #<:SETUP
        LDY #>:SETUP
        JSR :RUN
        ; A bad command: a beep
        LDA :GO,X
        AND #$40
        BEQ :LOADED
        JMP $FF3A
:LOADED LDA #2
:WFONT  PHA
        JSR :WRITE
        PLA
        SEC
        SBC #1
        BPL :WFONT
        ; Font 0 first
        LDA #1
        STA :CHOICE
;
; The choice shown: FONT (from the next VBL), the sample printed
:SHOW   LDY :CHOICE
        LDA :FONTNUM,Y
        STA :FONTLIST+2
        LDX :SLOT16
        LDA #<:FONTLIST
        LDY #>:FONTLIST
        JSR :RUN
        JSR :SAMPLE
;
; A key: Esc returns; 0-3 a choice; another the next one
:KEY    LDA :KBD
        BPL :KEY
        STA :KBDSTRB
        CMP #:ESC
        BEQ :DONE
        SEC
        SBC #:KEY0
        CMP #4
        BCC :CHOSEN
        LDA :CHOICE
        CLC
        ADC #1
        AND #3
:CHOSEN STA :CHOICE
        JMP :SHOW
:DONE   RTS
;
; Runs the list at YA: X slot * $10
:RUN    STA :CMD_LO,X
        TYA
        STA :CMD_HI,X
        STA :GO,X
        RTS
;
; RAM font A (0-2) written through ADDR / DATA (a step of 1): the 256 glyphs of the primary
; charset, 32 at a time (a 256-byte page of its glyphs each, its EOR); then the alt's inverse
; lowercase. The alt's $40-$5F between them, the mouse text, stay the ROM's. X slot * $10
:WRITE  STA :FNUM
        LDA #1
        STA :STEP_LO,X
        LDA #0
        STA :STEP_HI,X
        LDY :FNUM
        LDA :FADDRLO,Y
        STA :ADDR_LO,X
        LDA :FADDRMI,Y
        STA :ADDR_MI,X
        LDA :FADDRHI,Y
        STA :ADDR_HI,X
        LDY #0
:WNEXT  STY :BYTE
        LDA :BLOCKS+1,Y
        PHA
        LDA :BLOCKS,Y
        JSR :WSRC
        PLA
        JSR :WPAGE
        LDY :BYTE
        INY
        INY
        CPY #16
        BNE :WNEXT
        ; The alt's $60-$7F: the font + $900, the lowercase inverted
        LDY :FNUM
        LDA :FADDRLO,Y
        STA :ADDR_LO,X
        LDA :FADDRMI,Y
        CLC
        ADC #$09
        STA :ADDR_MI,X
        LDA :FADDRHI,Y
        ADC #0
        STA :ADDR_HI,X
        LDA #2
        JSR :WSRC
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
; SRC: page A (0 $20-$3F, 1 $40-$5F, 2 $60-$7F) of font FNUM's glyphs
:WSRC   LDY :FNUM
        CLC
        ADC :GLYPHHI,Y
        STA :SRC+1
        LDA :GLYPHLO,Y
        STA :SRC
        RTS
;
; The primary charset's 8 blocks of 32 codes: their glyphs' page, the EOR
:BLOCKS .DB 1, $FF
        .DB 0, $FF
        .DB 1, 0
        .DB 0, 0
        .DB 1, 0
        .DB 0, 0
        .DB 1, 0
        .DB 2, 0
;
; Fonts 0-2: their VRAM addresses, their glyphs
:FADDRLO .DB <:FONT0, <:FONT1, <:FONT2
:FADDRMI .DB >:FONT0, >:FONT1, >:FONT2
:FADDRHI .DB ^:FONT0, ^:FONT1, ^:FONT2
:GLYPHLO .DB <:BOSS, <:PIXELON, <:ARCADE
:GLYPHHI .DB >:BOSS, >:PIXELON, >:ARCADE
;
; The sample, through COUT: the choice's title, then the text
:SAMPLE JSR :HOME
        LDY :CHOICE
        LDA :TITLELO,Y
        STA :SRC
        LDA :TITLEHI,Y
        STA :SRC+1
        JSR :PRINT
        LDA #<:TEXT
        STA :SRC
        LDA #>:TEXT
        STA :SRC+1
;
; The string at SRC through COUT: 1 inverse, 2 flashing, 3 normal, 0 the end
:PRINT  LDY #0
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
; The first list. FONT: flags (LOAD_ROM $80), the font: the ROM's glyphs in fonts 0, 1, 2; END
:SETUP  .DB 10, $80, 0
        .DB 10, $80, 1
        .DB 10, $80, 2
        .DB 0
;
; FONT: no flag, the font (SHOW sets it from FONTNUM); END
:FONTLIST
        .DB 10, 0, $FF
        .DB 0
; The choices' fonts: the ROM's, 0, 1, 2
:FONTNUM .DB $FF, 0, 1, 2
;
; The choices' titles: inverse, then normal, a new line, their author
:TITLELO .DB <:T0, <:T1, <:T2, <:T3
:TITLEHI .DB >:T0, >:T1, >:T2, >:T3
:T0     .DB 1
        .STR " THE ROM'S FONT "
        .DB 3, 13
        .STR "the //e's own, font $FF"
        .DB 13, 0
:T1     .DB 1
        .STR " RETURN OF THE BOSS "
        .DB 3, 13
        .STR "by GameDevDan, on FontStruct: font 0"
        .DB 13, 0
:T2     .DB 1
        .STR " PIXELON "
        .DB 3, 13
        .STR "by StudioAKTYPE: font 1"
        .DB 13, 0
:T3     .DB 1
        .STR " ARCADE "
        .DB 3, 13
        .STR "the emulator's debug bar's: font 2"
        .DB 13, 0
;
; The sample's text: 13 a new line
:TEXT   .DB 13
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
        .STR "0: the ROM's  1: Boss  2: Pixelon"
        .DB 13
        .STR "3: Arcade     another key: the next"
        .DB 13
        .STR "Esc: back to BASIC, the font kept"
        .DB 13, 0
;
; The fonts' glyphs, $20-$7F: 8 bytes each, a byte a row from the top, bit 7 the left dot
; Return of the Boss
:BOSS
        .DB $00,$00,$00,$00,$00,$00,$00,$00  ; $20 space
        .DB $38,$38,$38,$38,$38,$38,$38,$00  ; $21 !
        .DB $EE,$EE,$CC,$00,$00,$00,$00,$00  ; $22 "
        .DB $6C,$6C,$FE,$6C,$FE,$6C,$6C,$00  ; $23 #
        .DB $10,$7E,$E0,$7C,$0E,$FC,$10,$00  ; $24 $
        .DB $C6,$CE,$1C,$38,$70,$E6,$C6,$00  ; $25 %
        .DB $70,$D8,$D8,$70,$D6,$CC,$76,$00  ; $26 &
        .DB $38,$38,$30,$00,$00,$00,$00,$00  ; $27 '
        .DB $1C,$78,$70,$70,$70,$78,$1C,$00  ; $28 (
        .DB $70,$3C,$1C,$1C,$1C,$3C,$70,$00  ; $29 )
        .DB $10,$FE,$7C,$7C,$EE,$00,$00,$00  ; $2A *
        .DB $00,$38,$38,$FE,$38,$38,$00,$00  ; $2B +
        .DB $00,$00,$00,$00,$00,$38,$38,$38  ; $2C ,
        .DB $00,$00,$00,$FE,$00,$00,$00,$00  ; $2D -
        .DB $00,$00,$00,$00,$00,$38,$38,$00  ; $2E .
        .DB $1C,$38,$70,$70,$E0,$E0,$E0,$00  ; $2F /
        .DB $7C,$EE,$EE,$EE,$EE,$EE,$7C,$00  ; $30 0
        .DB $1C,$7C,$1C,$1C,$1C,$1C,$1C,$00  ; $31 1
        .DB $7C,$EE,$1E,$38,$70,$E0,$FE,$00  ; $32 2
        .DB $7C,$EE,$0E,$3C,$0E,$EE,$7C,$00  ; $33 3
        .DB $EE,$EE,$EE,$EE,$FE,$0E,$0E,$00  ; $34 4
        .DB $FE,$E0,$FE,$0E,$0E,$EE,$7C,$00  ; $35 5
        .DB $7C,$EE,$FC,$EE,$EE,$EE,$7C,$00  ; $36 6
        .DB $FE,$EE,$0E,$1C,$78,$70,$70,$00  ; $37 7
        .DB $7C,$EE,$EE,$7C,$EE,$EE,$7C,$00  ; $38 8
        .DB $7C,$EE,$EE,$EE,$7E,$EE,$7C,$00  ; $39 9
        .DB $00,$38,$38,$00,$00,$38,$38,$00  ; $3A :
        .DB $00,$38,$38,$00,$00,$38,$38,$38  ; $3B ;
        .DB $00,$1E,$78,$E0,$78,$1E,$00,$00  ; $3C <
        .DB $00,$00,$FE,$00,$FE,$00,$00,$00  ; $3D =
        .DB $00,$F0,$3C,$0E,$3C,$F0,$00,$00  ; $3E >
        .DB $7C,$EE,$0E,$1C,$30,$30,$30,$00  ; $3F ?
        .DB $7C,$C6,$DE,$D6,$DE,$C0,$7C,$00  ; $40 @
        .DB $7C,$EE,$EE,$FE,$EE,$EE,$EE,$00  ; $41 A
        .DB $FC,$EE,$EE,$FC,$EE,$EE,$FC,$00  ; $42 B
        .DB $7C,$EE,$E0,$E0,$E0,$EE,$7C,$00  ; $43 C
        .DB $FC,$EE,$EE,$EE,$EE,$EE,$FC,$00  ; $44 D
        .DB $FE,$E0,$E0,$FC,$E0,$E0,$FE,$00  ; $45 E
        .DB $FE,$E0,$E0,$FC,$E0,$E0,$E0,$00  ; $46 F
        .DB $7C,$EE,$E0,$EE,$EE,$EE,$7C,$00  ; $47 G
        .DB $EE,$EE,$EE,$FE,$EE,$EE,$EE,$00  ; $48 H
        .DB $38,$38,$38,$38,$38,$38,$38,$00  ; $49 I
        .DB $7E,$0E,$0E,$0E,$0E,$EE,$7C,$00  ; $4A J
        .DB $EE,$EE,$EE,$F8,$EE,$EE,$EE,$00  ; $4B K
        .DB $E0,$E0,$E0,$E0,$E0,$E0,$FE,$00  ; $4C L
        .DB $6C,$FE,$D6,$D6,$C6,$C6,$C6,$00  ; $4D M
        .DB $C6,$E6,$F6,$DE,$CE,$C6,$C6,$00  ; $4E N
        .DB $7C,$EE,$EE,$EE,$EE,$EE,$7C,$00  ; $4F O
        .DB $FC,$EE,$EE,$FC,$E0,$E0,$E0,$00  ; $50 P
        .DB $7C,$EE,$EE,$EE,$EE,$EC,$7A,$00  ; $51 Q
        .DB $FC,$EE,$EE,$FC,$EE,$EE,$EE,$00  ; $52 R
        .DB $7C,$EE,$E0,$7C,$0E,$EE,$7C,$00  ; $53 S
        .DB $FE,$38,$38,$38,$38,$38,$38,$00  ; $54 T
        .DB $EE,$EE,$EE,$EE,$EE,$EE,$7C,$00  ; $55 U
        .DB $EE,$EE,$EE,$EE,$EE,$6C,$38,$00  ; $56 V
        .DB $C6,$C6,$C6,$D6,$D6,$FE,$6C,$00  ; $57 W
        .DB $EE,$EE,$7C,$10,$7C,$EE,$EE,$00  ; $58 X
        .DB $EE,$EE,$EE,$7C,$38,$38,$38,$00  ; $59 Y
        .DB $FE,$0E,$1E,$38,$F0,$E0,$FE,$00  ; $5A Z
        .DB $78,$70,$70,$70,$70,$70,$78,$00  ; $5B [
        .DB $E0,$70,$38,$38,$1C,$1C,$1C,$00  ; $5C \
        .DB $78,$38,$38,$38,$38,$38,$78,$00  ; $5D ]
        .DB $10,$7C,$C6,$00,$00,$00,$00,$00  ; $5E ^
        .DB $00,$00,$00,$00,$00,$00,$FE,$00  ; $5F _
        .DB $30,$18,$00,$00,$00,$00,$00,$00  ; $60 `
        .DB $00,$00,$7C,$0E,$FE,$EE,$7A,$00  ; $61 a
        .DB $E0,$E0,$FC,$EE,$EE,$EE,$BC,$00  ; $62 b
        .DB $00,$00,$7C,$EE,$E0,$EE,$7C,$00  ; $63 c
        .DB $0E,$0E,$7E,$EE,$EE,$EE,$7A,$00  ; $64 d
        .DB $00,$00,$7C,$EE,$FE,$E0,$7C,$00  ; $65 e
        .DB $3C,$76,$70,$FC,$70,$70,$70,$00  ; $66 f
        .DB $00,$00,$7A,$EE,$EE,$EE,$7E,$3E  ; $67 g
        .DB $E0,$E0,$FC,$EE,$EE,$EE,$EE,$00  ; $68 h
        .DB $38,$00,$78,$38,$38,$38,$7C,$00  ; $69 i
        .DB $1C,$00,$3C,$1C,$1C,$1C,$1C,$78  ; $6A j
        .DB $E0,$E0,$EE,$EE,$F8,$EE,$EE,$00  ; $6B k
        .DB $70,$70,$70,$70,$70,$70,$38,$00  ; $6C l
        .DB $00,$00,$FC,$D6,$D6,$D6,$D6,$00  ; $6D m
        .DB $00,$00,$BC,$EE,$EE,$EE,$EE,$00  ; $6E n
        .DB $00,$00,$7C,$EE,$EE,$EE,$7C,$00  ; $6F o
        .DB $00,$00,$BC,$EE,$EE,$EE,$FC,$E0  ; $70 p
        .DB $00,$00,$7A,$EE,$EE,$EE,$7E,$0E  ; $71 q
        .DB $00,$00,$BC,$EE,$EE,$E0,$E0,$00  ; $72 r
        .DB $00,$00,$7C,$EE,$FC,$EE,$7C,$00  ; $73 s
        .DB $00,$70,$FC,$70,$70,$76,$3C,$00  ; $74 t
        .DB $00,$00,$EE,$EE,$EE,$EE,$7A,$00  ; $75 u
        .DB $00,$00,$EE,$EE,$EE,$6C,$38,$00  ; $76 v
        .DB $00,$00,$C6,$D6,$D6,$FE,$6C,$00  ; $77 w
        .DB $00,$00,$EE,$6C,$38,$7C,$EE,$00  ; $78 x
        .DB $00,$00,$EE,$EE,$EE,$EE,$7E,$3E  ; $79 y
        .DB $00,$00,$FE,$0E,$3C,$F0,$FE,$00  ; $7A z
        .DB $1C,$38,$38,$70,$38,$38,$1C,$00  ; $7B {
        .DB $38,$38,$38,$38,$38,$38,$38,$00  ; $7C |
        .DB $70,$38,$38,$1C,$38,$38,$70,$00  ; $7D }
        .DB $00,$00,$72,$FE,$9C,$00,$00,$00  ; $7E ~
        .DB $54,$AA,$54,$AA,$54,$AA,$54,$00  ; $7F DEL
;
; Pixelon
:PIXELON
        .DB $00,$00,$00,$00,$00,$00,$00,$00  ; $20 space
        .DB $10,$10,$10,$10,$10,$00,$10,$00  ; $21 !
        .DB $28,$50,$00,$00,$00,$00,$00,$00  ; $22 "
        .DB $00,$28,$7C,$28,$7C,$28,$00,$00  ; $23 #
        .DB $10,$3C,$40,$38,$04,$78,$10,$00  ; $24 $
        .DB $60,$64,$08,$10,$20,$4C,$0C,$00  ; $25 %
        .DB $38,$44,$40,$3E,$44,$44,$3A,$00  ; $26 &
        .DB $10,$20,$00,$00,$00,$00,$00,$00  ; $27 '
        .DB $10,$20,$20,$20,$20,$20,$20,$10  ; $28 (
        .DB $20,$10,$10,$10,$10,$10,$10,$20  ; $29 )
        .DB $28,$10,$28,$00,$00,$00,$00,$00  ; $2A *
        .DB $00,$10,$10,$7C,$10,$10,$00,$00  ; $2B +
        .DB $00,$00,$00,$00,$00,$00,$10,$20  ; $2C ,
        .DB $00,$00,$00,$78,$00,$00,$00,$00  ; $2D -
        .DB $00,$00,$00,$00,$00,$00,$10,$00  ; $2E .
        .DB $04,$08,$08,$10,$20,$20,$40,$00  ; $2F /
        .DB $38,$44,$4C,$54,$64,$44,$38,$00  ; $30 0
        .DB $30,$10,$10,$10,$10,$10,$38,$00  ; $31 1
        .DB $38,$44,$08,$10,$20,$40,$7C,$00  ; $32 2
        .DB $38,$44,$04,$38,$04,$44,$38,$00  ; $33 3
        .DB $08,$18,$28,$48,$7C,$08,$1C,$00  ; $34 4
        .DB $7C,$40,$40,$38,$04,$44,$38,$00  ; $35 5
        .DB $18,$20,$40,$38,$44,$44,$38,$00  ; $36 6
        .DB $7C,$44,$08,$10,$20,$20,$20,$00  ; $37 7
        .DB $38,$44,$44,$38,$44,$44,$38,$00  ; $38 8
        .DB $38,$44,$44,$3C,$04,$08,$30,$00  ; $39 9
        .DB $00,$00,$00,$00,$10,$00,$10,$00  ; $3A :
        .DB $00,$00,$00,$00,$10,$00,$10,$20  ; $3B ;
        .DB $00,$08,$10,$20,$10,$08,$00,$00  ; $3C <
        .DB $00,$00,$78,$00,$78,$00,$00,$00  ; $3D =
        .DB $00,$20,$10,$08,$10,$20,$00,$00  ; $3E >
        .DB $38,$44,$08,$10,$20,$00,$20,$00  ; $3F ?
        .DB $7C,$82,$9A,$AA,$9C,$80,$7C,$00  ; $40 @
        .DB $38,$44,$44,$7C,$44,$44,$44,$00  ; $41 A
        .DB $78,$44,$44,$78,$44,$44,$78,$00  ; $42 B
        .DB $38,$44,$40,$40,$40,$44,$38,$00  ; $43 C
        .DB $78,$44,$44,$44,$44,$44,$78,$00  ; $44 D
        .DB $7C,$40,$40,$70,$40,$40,$7C,$00  ; $45 E
        .DB $7C,$40,$40,$70,$40,$40,$40,$00  ; $46 F
        .DB $38,$44,$40,$5C,$44,$44,$38,$00  ; $47 G
        .DB $44,$44,$44,$7C,$44,$44,$44,$00  ; $48 H
        .DB $38,$10,$10,$10,$10,$10,$38,$00  ; $49 I
        .DB $3C,$04,$04,$04,$04,$44,$38,$00  ; $4A J
        .DB $44,$48,$50,$60,$50,$48,$44,$00  ; $4B K
        .DB $40,$40,$40,$40,$40,$40,$7C,$00  ; $4C L
        .DB $C6,$AA,$92,$82,$82,$82,$82,$00  ; $4D M
        .DB $64,$54,$4C,$44,$44,$44,$44,$00  ; $4E N
        .DB $38,$44,$44,$44,$44,$44,$38,$00  ; $4F O
        .DB $78,$44,$44,$78,$40,$40,$40,$00  ; $50 P
        .DB $38,$44,$44,$44,$54,$48,$34,$00  ; $51 Q
        .DB $78,$44,$44,$78,$50,$48,$44,$00  ; $52 R
        .DB $38,$44,$40,$38,$04,$44,$38,$00  ; $53 S
        .DB $7C,$10,$10,$10,$10,$10,$10,$00  ; $54 T
        .DB $44,$44,$44,$44,$44,$44,$38,$00  ; $55 U
        .DB $44,$44,$44,$44,$44,$28,$10,$00  ; $56 V
        .DB $82,$82,$82,$82,$92,$AA,$44,$00  ; $57 W
        .DB $44,$44,$28,$10,$28,$44,$44,$00  ; $58 X
        .DB $44,$44,$44,$28,$10,$10,$10,$00  ; $59 Y
        .DB $7C,$04,$08,$10,$20,$40,$7C,$00  ; $5A Z
        .DB $30,$20,$20,$20,$20,$20,$20,$30  ; $5B [
        .DB $40,$20,$20,$10,$08,$08,$04,$00  ; $5C \
        .DB $30,$10,$10,$10,$10,$10,$10,$30  ; $5D ]
        .DB $10,$28,$44,$00,$00,$00,$00,$00  ; $5E ^
        .DB $00,$00,$00,$00,$00,$00,$00,$7C  ; $5F _
        .DB $20,$10,$00,$00,$00,$00,$00,$00  ; $60 `
        .DB $00,$00,$78,$04,$3C,$44,$3C,$00  ; $61 a
        .DB $40,$40,$78,$44,$44,$44,$78,$00  ; $62 b
        .DB $00,$00,$38,$44,$40,$44,$38,$00  ; $63 c
        .DB $04,$04,$3C,$44,$44,$44,$3C,$00  ; $64 d
        .DB $00,$00,$38,$44,$7C,$40,$38,$00  ; $65 e
        .DB $1C,$20,$78,$20,$20,$20,$20,$00  ; $66 f
        .DB $00,$00,$3C,$44,$44,$3C,$04,$78  ; $67 g
        .DB $40,$40,$78,$44,$44,$44,$44,$00  ; $68 h
        .DB $10,$00,$10,$10,$10,$10,$10,$00  ; $69 i
        .DB $08,$00,$08,$08,$08,$08,$08,$30  ; $6A j
        .DB $40,$40,$48,$50,$60,$50,$48,$00  ; $6B k
        .DB $10,$10,$10,$10,$10,$10,$10,$00  ; $6C l
        .DB $00,$00,$FC,$92,$92,$92,$92,$00  ; $6D m
        .DB $00,$00,$78,$44,$44,$44,$44,$00  ; $6E n
        .DB $00,$00,$38,$44,$44,$44,$38,$00  ; $6F o
        .DB $00,$00,$78,$44,$44,$78,$40,$40  ; $70 p
        .DB $00,$00,$3C,$44,$44,$3C,$04,$04  ; $71 q
        .DB $00,$00,$38,$40,$40,$40,$40,$00  ; $72 r
        .DB $00,$00,$3C,$40,$38,$04,$78,$00  ; $73 s
        .DB $20,$20,$78,$20,$20,$20,$18,$00  ; $74 t
        .DB $00,$00,$44,$44,$44,$44,$38,$00  ; $75 u
        .DB $00,$00,$44,$44,$44,$28,$10,$00  ; $76 v
        .DB $00,$00,$82,$92,$92,$92,$6C,$00  ; $77 w
        .DB $00,$00,$44,$28,$10,$28,$44,$00  ; $78 x
        .DB $00,$00,$44,$44,$44,$3C,$04,$78  ; $79 y
        .DB $00,$00,$74,$08,$10,$20,$5C,$00  ; $7A z
        .DB $08,$10,$10,$20,$10,$10,$10,$08  ; $7B {
        .DB $10,$10,$10,$10,$10,$10,$10,$10  ; $7C |
        .DB $20,$10,$10,$08,$10,$10,$10,$20  ; $7D }
        .DB $00,$00,$00,$20,$54,$08,$00,$00  ; $7E ~
        .DB $54,$AA,$54,$AA,$54,$AA,$54,$00  ; $7F DEL
;
; Arcade
:ARCADE
        .DB $00,$00,$00,$00,$00,$00,$00,$00  ; $20 space
        .DB $18,$3C,$3C,$18,$18,$00,$18,$00  ; $21 !
        .DB $66,$66,$24,$00,$00,$00,$00,$00  ; $22 "
        .DB $6C,$6C,$FE,$6C,$FE,$6C,$6C,$00  ; $23 #
        .DB $18,$3E,$60,$3C,$06,$7C,$18,$00  ; $24 $
        .DB $00,$C6,$CC,$18,$30,$66,$C6,$00  ; $25 %
        .DB $38,$6C,$38,$76,$DC,$CC,$76,$00  ; $26 &
        .DB $18,$18,$30,$00,$00,$00,$00,$00  ; $27 '
        .DB $0C,$18,$30,$30,$30,$18,$0C,$00  ; $28 (
        .DB $30,$18,$0C,$0C,$0C,$18,$30,$00  ; $29 )
        .DB $00,$66,$3C,$FF,$3C,$66,$00,$00  ; $2A *
        .DB $00,$18,$18,$7E,$18,$18,$00,$00  ; $2B +
        .DB $00,$00,$00,$00,$00,$18,$18,$30  ; $2C ,
        .DB $00,$00,$00,$7E,$00,$00,$00,$00  ; $2D -
        .DB $00,$00,$00,$00,$00,$18,$18,$00  ; $2E .
        .DB $00,$06,$0C,$18,$30,$60,$C0,$00  ; $2F /
        .DB $3C,$66,$6E,$76,$66,$66,$3C,$00  ; $30 0
        .DB $18,$38,$18,$18,$18,$18,$7E,$00  ; $31 1
        .DB $3C,$66,$06,$0C,$30,$60,$7E,$00  ; $32 2
        .DB $3C,$66,$06,$1C,$06,$66,$3C,$00  ; $33 3
        .DB $0C,$1C,$3C,$6C,$FE,$0C,$0C,$00  ; $34 4
        .DB $7E,$60,$7C,$06,$06,$66,$3C,$00  ; $35 5
        .DB $3C,$60,$7C,$66,$66,$66,$3C,$00  ; $36 6
        .DB $7E,$06,$0C,$18,$30,$30,$30,$00  ; $37 7
        .DB $3C,$66,$66,$3C,$66,$66,$3C,$00  ; $38 8
        .DB $3C,$66,$66,$66,$3E,$06,$3C,$00  ; $39 9
        .DB $00,$18,$18,$00,$00,$18,$18,$00  ; $3A :
        .DB $00,$18,$18,$00,$00,$18,$18,$30  ; $3B ;
        .DB $0C,$18,$30,$60,$30,$18,$0C,$00  ; $3C <
        .DB $00,$00,$7E,$00,$7E,$00,$00,$00  ; $3D =
        .DB $30,$18,$0C,$06,$0C,$18,$30,$00  ; $3E >
        .DB $3C,$66,$06,$0C,$18,$00,$18,$00  ; $3F ?
        .DB $3C,$66,$6E,$6E,$60,$66,$3C,$00  ; $40 @
        .DB $18,$3C,$66,$66,$7E,$66,$66,$00  ; $41 A
        .DB $7C,$66,$66,$7C,$66,$66,$7C,$00  ; $42 B
        .DB $3C,$66,$60,$60,$60,$66,$3C,$00  ; $43 C
        .DB $78,$6C,$66,$66,$66,$6C,$78,$00  ; $44 D
        .DB $7E,$60,$60,$78,$60,$60,$7E,$00  ; $45 E
        .DB $7E,$60,$60,$78,$60,$60,$60,$00  ; $46 F
        .DB $3C,$66,$60,$6E,$66,$66,$3C,$00  ; $47 G
        .DB $66,$66,$66,$7E,$66,$66,$66,$00  ; $48 H
        .DB $3C,$18,$18,$18,$18,$18,$3C,$00  ; $49 I
        .DB $1E,$0C,$0C,$0C,$0C,$CC,$78,$00  ; $4A J
        .DB $66,$6C,$78,$70,$78,$6C,$66,$00  ; $4B K
        .DB $60,$60,$60,$60,$60,$60,$7E,$00  ; $4C L
        .DB $63,$77,$7F,$6B,$63,$63,$63,$00  ; $4D M
        .DB $63,$67,$6F,$7B,$73,$63,$63,$00  ; $4E N
        .DB $3C,$66,$66,$66,$66,$66,$3C,$00  ; $4F O
        .DB $7C,$66,$66,$7C,$60,$60,$60,$00  ; $50 P
        .DB $3C,$66,$66,$66,$66,$3C,$0E,$00  ; $51 Q
        .DB $7C,$66,$66,$7C,$78,$6C,$66,$00  ; $52 R
        .DB $3C,$66,$60,$3C,$06,$66,$3C,$00  ; $53 S
        .DB $7E,$18,$18,$18,$18,$18,$18,$00  ; $54 T
        .DB $66,$66,$66,$66,$66,$66,$3C,$00  ; $55 U
        .DB $66,$66,$66,$66,$66,$3C,$18,$00  ; $56 V
        .DB $63,$63,$63,$6B,$7F,$77,$63,$00  ; $57 W
        .DB $66,$66,$3C,$18,$3C,$66,$66,$00  ; $58 X
        .DB $66,$66,$66,$3C,$18,$18,$18,$00  ; $59 Y
        .DB $7E,$06,$0C,$18,$30,$60,$7E,$00  ; $5A Z
        .DB $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF  ; $5B [
        .DB $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF  ; $5C \
        .DB $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF  ; $5D ]
        .DB $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF  ; $5E ^
        .DB $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF  ; $5F _
        .DB $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF  ; $60 `
        .DB $18,$3C,$66,$66,$7E,$66,$66,$00  ; $61 a
        .DB $7C,$66,$66,$7C,$66,$66,$7C,$00  ; $62 b
        .DB $3C,$66,$60,$60,$60,$66,$3C,$00  ; $63 c
        .DB $78,$6C,$66,$66,$66,$6C,$78,$00  ; $64 d
        .DB $7E,$60,$60,$78,$60,$60,$7E,$00  ; $65 e
        .DB $7E,$60,$60,$78,$60,$60,$60,$00  ; $66 f
        .DB $3C,$66,$60,$6E,$66,$66,$3C,$00  ; $67 g
        .DB $66,$66,$66,$7E,$66,$66,$66,$00  ; $68 h
        .DB $3C,$18,$18,$18,$18,$18,$3C,$00  ; $69 i
        .DB $1E,$0C,$0C,$0C,$0C,$CC,$78,$00  ; $6A j
        .DB $66,$6C,$78,$70,$78,$6C,$66,$00  ; $6B k
        .DB $60,$60,$60,$60,$60,$60,$7E,$00  ; $6C l
        .DB $63,$77,$7F,$6B,$63,$63,$63,$00  ; $6D m
        .DB $63,$67,$6F,$7B,$73,$63,$63,$00  ; $6E n
        .DB $3C,$66,$66,$66,$66,$66,$3C,$00  ; $6F o
        .DB $7C,$66,$66,$7C,$60,$60,$60,$00  ; $70 p
        .DB $3C,$66,$66,$66,$66,$3C,$0E,$00  ; $71 q
        .DB $7C,$66,$66,$7C,$78,$6C,$66,$00  ; $72 r
        .DB $3C,$66,$60,$3C,$06,$66,$3C,$00  ; $73 s
        .DB $7E,$18,$18,$18,$18,$18,$18,$00  ; $74 t
        .DB $66,$66,$66,$66,$66,$66,$3C,$00  ; $75 u
        .DB $66,$66,$66,$66,$66,$3C,$18,$00  ; $76 v
        .DB $63,$63,$63,$6B,$7F,$77,$63,$00  ; $77 w
        .DB $66,$66,$3C,$18,$3C,$66,$66,$00  ; $78 x
        .DB $66,$66,$66,$3C,$18,$18,$18,$00  ; $79 y
        .DB $7E,$06,$0C,$18,$30,$60,$7E,$00  ; $7A z
        .DB $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF  ; $7B {
        .DB $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF  ; $7C |
        .DB $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF  ; $7D }
        .DB $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF  ; $7E ~
        .DB $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF  ; $7F DEL
.
