asm $4000
; INTRO.FX: a demoscene intro, the video card and the sound card together (see docs/apple2/DEMOS.md,
; docs/apple2/VIDEOCARD.md, docs/apple2/SOUNDCARD.md).
;   - the logo, VM6502 in big dots: its colours a range of the palette CYCLEd, a white glint
;     sweeping across it; a shadow under it
;   - 3 rainbow lines, another range cycled; the letters' gradient, a third
;   - a sine scroller: 22 hardware sprites, a 16x16 letter each, their table computed at each VBL
;   - a starfield: 32 sprites, 3 layers at 1, 2 and 3 dots a frame, BEHIND the bitmap
;   - the music: a MOD played by MODPLAYER (examples/soundcard/modplayer.asm); a level bar a channel,
;     its notes' volumes (STATUS' HITS and volumes), the background flashing every 4 rows; the song's
;     title (its first 20 bytes, read from the sound card's RAM) under the subtitle
;   - before it, while MODPLAYER loads the song: a loading screen, the bar of 64 cells alone, lit
;     by LOAD's progress hook
; Once set up, nothing is redrawn but the bars: the 6502 computes the sprites' table, the card
; does the rest.
;
; The letters are "Return of the Boss" by GameDevDan (FontStruct, 2019, free for non-commercial use,
; examples/videocard/font.asm's glyphs $20-$5F): each 8x8 glyph doubled by the 6502 (a nibble's
; table), 16x16, then EXPANDed a row at a time to VRAM (0-255, 200-263), the row's colour the
; gradient's entry. The logo's dots are FILLs of the same glyphs, 5 dots a dot.
;
; Making it: at the BASIC prompt, drop this file on the emulator (or paste it in the console): it
; assembles at $4000; then BSAVE INTRO.FX,A$4000,L<the length the assembler reports> in the
; disk's EXAMPLES folder. examples/demo-intro.bas (INTRO) BLOADs it, installs MODPLAYER, shows
; the loading screen, loads a song (its progress to the hook), starts it, runs the intro, stops the
; song.
; Its entry points: $4000 the intro (CALL 16384); $4003 the loading screen (CALL 16387); $4006
; the progress hook, LOAD's (A the part loaded, 0-255), drawing nothing without the loading screen.
; After $4003, LDOK ($7B16, 31510): 1 the video card found, 0 none (INTRO runs no intro then).
; Without MODPLAYER it runs without the music: 4000G in the console works too.
; Esc returns: the sprites hidden, the cycling stopped, the //e's modes back.
; It finds the card's slot (its ROM's ID bytes); without one, it beeps and returns.
;
; Mini-assembler: comments on lines of their own, labels local (":") so none is saved
; as a symbol.
;
; Registers, at $C080 + slot * $10 + offset: read and written by the stubs at IO, patched for
; the card's slot
:MODE     EQU $C080
:VBL      EQU $C087
:PAL_IX   EQU $C088
:PAL_DAT  EQU $C089
:CMD_LO   EQU $C08A
:CMD_HI   EQU $C08B
:GO       EQU $C08C
; INTCXROM: read (bit 7 set: the //e's internal ROM at $C100-$CFFF), off, on
:RDCXROM  EQU $C015
:RDALTZP  EQU $C016
:SLOTCX   EQU $C006
:INTCX    EQU $C007
; The keyboard, its strobe
:KBD      EQU $C000
:KSTRB    EQU $C010
:ESC      EQU $9B
; MODPLAYER: its entry point, its "MP"
:DISPATCH EQU $9800
:MPSIG    EQU :DISPATCH+$12
:A2DISPATCH EQU $9000
;
; The memory: the doubled glyphs, 64 rows of 32 bytes ($6800-$6FFF); the sprites' table, 54
; entries of 12 bytes: 0-21 the scroller's letters, 22-53 the stars ($7C00-$7E87)
:SHEET    EQU $6800
:TABLE    EQU $7C00
:STARS    EQU $7D08
:NSPR     EQU 54
; Variables
:TMP      EQU $7B00
:CNT      EQU $7B01
:RND      EQU $7B02
; The scroller: its offset in its first letter (0-14, even), the sine's phase, the text's first
; letter shown
:SCRS     EQU $7B03
:PHASE    EQU $7B04
:TXTL     EQU $7B05
:TXTH     EQU $7B06
; 1: MODPLAYER is there; the last ROWSEQ seen; the flash (8 down to 0)
:MUSIC    EQU $7B07
:LASTSEQ  EQU $7B08
:FLASH    EQU $7B09
; The sheet's and the logo's: the glyph, its row, its dots, their doubled bytes, the logo's
; letter, the pass (0 the shadow, 1 the dots), the letter's x, the dot's colour
:GLY      EQU $7B0A
:ROWN     EQU $7B0B
:BITS     EQU $7B0C
:LEFTB    EQU $7B0D
:RIGHTB   EQU $7B0E
:LCH      EQU $7B0F
:PASS     EQU $7B10
:CXL      EQU $7B11
:CXH      EQU $7B12
:COLB     EQU $7B13
; u: the letter's x + 16 (0-352)
:UL       EQU $7B14
:UH       EQU $7B15
; The loading screen: 1 shown (the card found); the bar's cells lit (0-64)
:LDOK     EQU $7B16
:BARCOL   EQU $7B17
; Each channel's last HITS, its bar's level (0-64)
:LASTHIT  EQU $7B18
:LEVEL    EQU $7B1C
; STATUS' parameters: the count (40), then its bytes: ST+1 ROW, ST+8 ROWSEQ, ST+9 the flags,
; ST+16 the volumes, ST+36 HITS
:STP      EQU $7B40
:ST       EQU $7B41
; The stars' speeds
:SPEED    EQU $7B80
; The song's title: its first 20 bytes, from the sound card's RAM
:SNAME    EQU $7BA0
; Zero page: two pointers (Applesoft's free bytes: BASIC goes on after it)
:PTR      EQU $06
:PTR2     EQU $08
; The sound card's registers (X its slot * $10): the RAM's address, its data
:SADRLO   EQU $C081
:SADRMID  EQU $C082
:SADRHI   EQU $C083
:SDATA    EQU $C084
;
; The entry points: the intro, the loading screen, LOAD's progress hook
        JMP :MAIN
        JMP :LOADSCR
        JMP :PROGRESS
;
:MAIN   JSR :FINDCARD
        BCC :FOUND
        ; No card: a beep
        JMP $FF3A
:FOUND  JSR :PATCHIO
        ; MODPLAYER: "MP" in its bridge
        LDA #0
        STA :MUSIC
        BIT :RDALTZP          ; a direct Applesoft2 CALL is the silent path
        BMI :NOMP
        LDX #>:A2DISPATCH
        LDA :A2DISPATCH+$11
        CMP #6
        BNE :ROMMP
        LDA :A2DISPATCH+$12
        CMP #$4D
        BNE :ROMMP
        LDA :A2DISPATCH+$13
        CMP #$50
        BEQ :MPFOUND
:ROMMP  LDX #>:DISPATCH
        LDA :MPSIG
        CMP #$4D
        BNE :NOMP
        LDA :MPSIG+1
        CMP #$50
        BNE :NOMP
:MPFOUND STX :SNSTATUS+2
        STX :SONGSTATUS+2
        INC :MUSIC
:NOMP   JSR :INIT
        ; 320x200x8; the first list: the cycling stopped, the sprites hidden, the screen cleared,
        ; the small images, the subtitle
        LDA #1
        JSR :WMODE
        LDA #<:SETUP
        LDY #>:SETUP
        JSR :RUN
        ; A bad command: the //e's modes back, a beep
        JSR :RGO
        AND #$40
        BEQ :SETUPOK
        JSR :QUIT
        JMP $FF3A
:SETUPOK
        JSR :SETPAL
        JSR :MKSHEET
        JSR :EXSHEET
        JSR :DRAWLOGO
        JSR :RAINBOWS
        JSR :SONGNAME
        JSR :INITSPR
        ; The cycling started: it goes on by itself
        LDA #<:STARTLIST
        LDY #>:STARTLIST
        JSR :RUN
;
; A frame: wait for the VBL's start (its interrupt pending, enabled or not); the song's state,
; the scroller, the stars, the bars; the table sent, shown from the next VBL
:FRAME  JSR :RVBL
        BPL :FRAME
        ; Cleared, the interrupt kept off
        LDA #$80
        JSR :WVBL
        JSR :SONG
        JSR :SCROLL
        JSR :MOVESTARS
        JSR :BARS
        LDA #<:FRAMELIST
        LDY #>:FRAMELIST
        JSR :RUN
        LDA :KBD
        BPL :FRAME
        STA :KSTRB
        CMP #:ESC
        BNE :FRAME
;
; Back: the sprites hidden, the cycling stopped, the background black, the //e's modes
:QUIT   JSR :CLRTAB
        LDA #<:QUITLIST
        LDY #>:QUITLIST
        JSR :RUN
        LDA #0
        JSR :WPALIX
        JSR :WPALDT
        JSR :WPALDT
        JSR :WPALDT
        JSR :WMODE
        RTS
;
; The loading screen, as soon as possible (something on screen while the song loads and the intro
; builds): 320x200x8, the palette, a frame of 64 dim cells and nothing else; the lit cells' colours
; (96 + their column / 2) cycled. LDOK 1; no card, 0 (BASIC runs no intro; PROGRESS draws nothing)
:LOADSCR
        STZ :LDOK
        JSR :FINDCARD
        BCS :LS9
        JSR :PATCHIO
        INC :LDOK
        STZ :BARCOL
        JSR :CLRTAB
        LDA #1
        JSR :WMODE
        JSR :SETPAL
        LDA #<:LOADLIST
        LDY #>:LOADLIST
        JSR :RUN
        LDX #0
:LS1    LDA #161
        JSR :BCELL
        INX
        CPX #64
        BNE :LS1
:LS9    RTS
;
; LOAD's progress hook (MODPLAYER calls it after each 512 bytes, in the main memory): A the part
; loaded (0-255), (A + 1) / 4 the cells lit (0-64); those not lit yet drawn
:PROGRESS
        LDX :LDOK
        BEQ :PG9
        CLC
        ADC #1
        ROR
        LSR
        STA :TMP
:PG1    LDX :BARCOL
        CPX :TMP
        BCS :PG9
        TXA
        LSR
        CLC
        ADC #96
        JSR :BCELL
        INC :BARCOL
        BRA :PG1
:PG9    RTS
;
; Cell X (0-63) of the bar in colour A: 3x10 at x 32 + X * 4, y 95
:BCELL  STA :BC
        TXA
        ASL
        ASL
        CLC
        ADC #32
        STA :BX
        LDA #0
        ADC #0
        STA :BX+1
        LDA #<:BCMD
        LDY #>:BCMD
        JMP :RUN
:BCMD   .DB 1
:BX     .DW 0
        .DW 95, 3, 10
:BC     .DB 0
        .DB 0
;
; The song's title under the subtitle: its first 20 bytes (the MOD's), read from the sound card's
; RAM at 0 (its slot from STATUS; between two ticks: the player's tick moves ADDR), up to a 0,
; upper case, the other characters spaces, the spaces after the last letter left out; centred,
; y 84, in 165. No music or no title: nothing
:SONGNAME
        LDA :MUSIC
        BEQ :SN9
:SNSTATUS JSR :DISPATCH
        .DB 8
        .DW :STP
        BCS :SN9
        LDX :ST+11
        PHP
        SEI
        LDA #0
        STA :SADRLO,X
        STA :SADRMID,X
        STA :SADRHI,X
        LDY #0
:SN1    LDA :SDATA,X
        STA :SNAME,Y
        INY
        CPY #20
        BNE :SN1
        PLP
        ; CNT: the length, past the last letter
        LDX #0
        STX :CNT
:SN2    LDA :SNAME,X
        BEQ :SN6
        AND #$7F
        CMP #$61
        BCC :SN3
        CMP #$7B
        BCS :SN3
        AND #$DF
:SN3    CMP #$21
        BCC :SN4
        CMP #$7F
        BCC :SN5
:SN4    LDA #$20
        STA :SNAME,X
        BRA :SN7
:SN5    STA :SNAME,X
        INX
        STX :CNT
        BRA :SN8
:SN7    INX
:SN8    CPX #20
        BNE :SN2
:SN6    LDA :CNT
        BEQ :SN9
        STA :TTLEN
        ; x: 160 - the length * 4
        ASL
        ASL
        STA :TMP
        LDA #160
        SEC
        SBC :TMP
        STA :TTX
        LDA #<:TTLIST
        LDY #>:TTLIST
        JSR :RUN
:SN9    RTS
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
:WMODE  STA :MODE
        RTS
:RVBL   LDA :VBL
        RTS
:WVBL   STA :VBL
        RTS
:WPALIX STA :PAL_IX
        RTS
:WPALDT STA :PAL_DAT
        RTS
:WCMDLO STA :CMD_LO
        RTS
:WCMDHI STA :CMD_HI
        RTS
:WGO    STA :GO
        RTS
:RGO    LDA :GO
        RTS
:NIO    EQU 9
;
; Bits 4-6 cleared first: run again, from another slot, it patches them right
:PATCHIO
        TXA
        ASL
        ASL
        ASL
        ASL
        STA :TMP
        LDY #0
:PIO    LDA :IO+1,Y
        AND #$8F
        ORA :TMP
        STA :IO+1,Y
        INY
        INY
        INY
        INY
        CPY #:NIO*4
        BCC :PIO
        RTS
;
; The card's slot in X (C clear), C set without one: its ROM's ID bytes, the slots' ROMs on
; (SLOTCXROM) while looking, INTCXROM put back as it was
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
; The variables; the table cleared
:INIT   JSR :CLRTAB
        LDA #$5A
        STA :RND
        LDA #0
        STA :SCRS
        STA :PHASE
        STA :FLASH
        STA :LASTSEQ
        LDX #3
:IN1    STA :LEVEL,X
        STA :LASTHIT,X
        DEX
        BPL :IN1
        LDA #40
        STA :STP
        LDA #<:TEXT
        STA :TXTL
        LDA #>:TEXT
        STA :TXTH
        RTS
;
; The sprites' table cleared ($7C00-$7EFF): all hidden
:CLRTAB LDA #0
        TAX
:CT     STA :TABLE,X
        STA :TABLE+256,X
        STA :TABLE+512,X
        INX
        BNE :CT
        RTS
;
; The palette from PALETTE's blocks: the first entry, the count, then their red, green, blue
:SETPAL LDA #<:PALETTE
        STA :PTR
        LDA #>:PALETTE
        STA :PTR+1
:PBLK   LDY #0
        LDA (:PTR),Y
        JSR :WPALIX
        INY
        LDA (:PTR),Y
        BEQ :PDONE
        STA :CNT
:PENT   INY
        LDA (:PTR),Y
        JSR :WPALDT
        INY
        LDA (:PTR),Y
        JSR :WPALDT
        INY
        LDA (:PTR),Y
        JSR :WPALDT
        DEC :CNT
        BNE :PENT
        ; The next block, after this one's last byte
        INY
        TYA
        CLC
        ADC :PTR
        STA :PTR
        BCC :PBLK
        INC :PTR+1
        BRA :PBLK
:PDONE  RTS
;
; The letters' sheet, in the //e's memory: glyph g (the character $20 + g) 16x16 at the sheet's
; x (g mod 16) * 16, y (g / 16) * 16; a row of the sheet 32 bytes. Each glyph's row: its two
; nibbles doubled (DBL), the 2 bytes written on two rows
:MKSHEET
        LDA #<:GLYPHS
        STA :PTR
        LDA #>:GLYPHS
        STA :PTR+1
        LDA #0
        STA :GLY
        ; PTR2: the glyph's top left byte, SHEET + (g / 16) * 512 + (g mod 16) * 2
:MKG    LDA :GLY
        AND #15
        ASL
        STA :PTR2
        LDA :GLY
        LSR
        LSR
        LSR
        LSR
        ASL
        CLC
        ADC #>:SHEET
        STA :PTR2+1
        LDY #0
:MKR    STY :ROWN
        LDA (:PTR),Y
        PHA
        LSR
        LSR
        LSR
        LSR
        TAX
        LDA :DBL,X
        STA :LEFTB
        PLA
        AND #15
        TAX
        LDA :DBL,X
        STA :RIGHTB
        LDA :LEFTB
        LDY #0
        STA (:PTR2),Y
        LDY #32
        STA (:PTR2),Y
        LDA :RIGHTB
        LDY #1
        STA (:PTR2),Y
        LDY #33
        STA (:PTR2),Y
        ; Two rows down
        CLC
        LDA :PTR2
        ADC #64
        STA :PTR2
        BCC :MK1
        INC :PTR2+1
:MK1    LDY :ROWN
        INY
        CPY #8
        BNE :MKR
        CLC
        LDA :PTR
        ADC #8
        STA :PTR
        BCC :MK2
        INC :PTR+1
:MK2    INC :GLY
        LDA :GLY
        CMP #64
        BNE :MKG
        RTS
; A nibble's 4 dots doubled: 8 dots
:DBL    .DB $00,$03,$0C,$0F,$30,$33,$3C,$3F,$C0,$C3,$CC,$CF,$F0,$F3,$FC,$FF
;
; The sheet to VRAM (0, 200), its 64 rows one EXPAND each: row L in the gradient's entry
; 64 + L mod 16, the background 0 (the sprites' key colour)
:EXSHEET
        LDA #0
        STA :CNT
        STA :EXY+1
        LDA #200
        STA :EXY
        LDA #<:SHEET
        STA :EXA
        LDA #>:SHEET
        STA :EXA+1
:EXL    LDA :CNT
        AND #15
        CLC
        ADC #64
        STA :EXFG
        LDA #<:EXCMD
        LDY #>:EXCMD
        JSR :RUN
        INC :EXY
        BNE :EX1
        INC :EXY+1
:EX1    CLC
        LDA :EXA
        ADC #32
        STA :EXA
        BCC :EX2
        INC :EXA+1
:EX2    INC :CNT
        LDA :CNT
        CMP #64
        BNE :EXL
        RTS
; EXPAND: x 0, y, 256x1, the row's address, pitch 32, the colour on 0, opaque
:EXCMD  .DB 5
        .DW 0
:EXY    .DW 200
        .DW 256, 1
:EXA    .DW :SHEET
        .DW 32
:EXFG   .DB 64, 0, 0
        .DB 0
;
; The logo: LOGOTXT's 6 letters, each dot of their glyphs a 4x4 FILL every 5 dots, from x 40,
; y 12 (240x40). Pass 0 the shadow, 2 dots right and down, in 161; pass 1 the dots, in 16 +
; (the dot's column + its row) mod 32: the cycled range, the glint going down and right
:DRAWLOGO
        LDA #4
        STA :FH
        LDA #0
        STA :PASS
:DLPASS LDA #0
        STA :LCH
        STA :CXH
        LDA #40
        LDX :PASS
        BNE :DL1
        LDA #42
:DL1    STA :CXL
        ; The letter's glyph: GLYPHS + (its character - $20) * 8
:DLCHAR LDX :LCH
        LDA :LOGOTXT,X
        SEC
        SBC #$20
        STA :PTR
        LDA #0
        STA :PTR+1
        ASL :PTR
        ROL :PTR+1
        ASL :PTR
        ROL :PTR+1
        ASL :PTR
        ROL :PTR+1
        CLC
        LDA :PTR
        ADC #<:GLYPHS
        STA :PTR
        LDA :PTR+1
        ADC #>:GLYPHS
        STA :PTR+1
        LDA #0
        STA :ROWN
:DLROW  LDY :ROWN
        LDA (:PTR),Y
        STA :BITS
        ; y: 12 + row * 5 (+ 2 the shadow)
        LDA :ROWN
        ASL
        ASL
        CLC
        ADC :ROWN
        ADC #12
        LDX :PASS
        BNE :DL2
        CLC
        ADC #2
:DL2    STA :FY
        LDA :CXL
        STA :FX
        LDA :CXH
        STA :FX+1
        ; The colour's base: the logo's column (letter * 8) + the row
        LDA :LCH
        ASL
        ASL
        ASL
        CLC
        ADC :ROWN
        STA :COLB
        LDA #8
        STA :CNT
:DLBIT  ASL :BITS
        BCC :DLNEXT
        LDA :PASS
        BNE :DLCOL
        LDA #161
        BRA :DLSET
:DLCOL  LDA :COLB
        AND #31
        CLC
        ADC #16
:DLSET  STA :FC
        LDA #<:FCMD
        LDY #>:FCMD
        JSR :RUN
:DLNEXT INC :COLB
        CLC
        LDA :FX
        ADC #5
        STA :FX
        BCC :DL3
        INC :FX+1
:DL3    DEC :CNT
        BNE :DLBIT
        INC :ROWN
        LDA :ROWN
        CMP #8
        BNE :DLROW
        ; The next letter, 40 dots right
        CLC
        LDA :CXL
        ADC #40
        STA :CXL
        BCC :DL4
        INC :CXH
:DL4    INC :LCH
        LDA :LCH
        CMP #6
        BEQ :DL5
        JMP :DLCHAR
:DL5    INC :PASS
        LDA :PASS
        CMP #2
        BEQ :DLDONE
        JMP :DLPASS
:DLDONE RTS
; FILL: x, y, w 4, h, the colour
:FCMD   .DB 1
:FX     .DW 0
:FY     .DW 0
        .DW 4
:FH     .DW 4
:FC     .DB 0
        .DB 0
;
; The rainbow lines, 2 dots high, 80 FILLs of 4 dots each: y 3 and 194 their colours
; 96 + k mod 32 (the cycling moves them right), y 76 the other way (96 + (-k - 1) mod 32)
:RAINBOWS
        LDA #2
        STA :FH
        LDA #3
        LDX #0
        JSR :RBLINE
        LDA #76
        LDX #1
        JSR :RBLINE
        LDA #194
        LDX #0
        JSR :RBLINE
        LDA #4
        STA :FH
        RTS
:RBLINE STA :FY
        STX :PASS
        LDA #0
        STA :FX
        STA :FX+1
        STA :CNT
:RBL    LDA :CNT
        LDX :PASS
        BEQ :RB1
        EOR #$FF
:RB1    AND #31
        CLC
        ADC #96
        STA :FC
        LDA #<:FCMD
        LDY #>:FCMD
        JSR :RUN
        CLC
        LDA :FX
        ADC #4
        STA :FX
        BCC :RB2
        INC :FX+1
:RB2    INC :CNT
        LDA :CNT
        CMP #80
        BNE :RBL
        RTS
;
; The sprites' entries: the scroller's 22 letters 16x16, key colour 0, in front (their positions
; and images set at each frame); the 32 stars in 3 layers (star n's n mod 3): 1, 2, 3 dots a
; frame, their images 1x1 dim, 1x1, 2x1 bright at VRAM (256-258, 200), key colour 255 (none),
; BEHIND the bitmap, anywhere at first
:INITSPR
        LDA #<:TABLE
        STA :PTR
        LDA #>:TABLE
        STA :PTR+1
        LDX #22
:IS1    LDY #8
        LDA #16
        STA (:PTR),Y
        INY
        STA (:PTR),Y
        INY
        LDA #0
        STA (:PTR),Y
        INY
        LDA #$80
        STA (:PTR),Y
        JSR :NEXTENT
        DEX
        BNE :IS1
        ; PTR at STARS; CNT the layer
        LDX #0
        STX :CNT
:IS2    LDY :CNT
        LDA :LSPEED,Y
        STA :SPEED,X
        ; x: 0-318
        JSR :RANDOM
        STA :TMP
        JSR :RANDOM
        AND #63
        CLC
        ADC :TMP
        LDY #0
        STA (:PTR),Y
        LDA #0
        ADC #0
        INY
        STA (:PTR),Y
        JSR :RAND200
        INY
        STA (:PTR),Y
        INY
        LDA #0
        STA (:PTR),Y
        ; The layer's image
        LDY :CNT
        LDA :LIMGX,Y
        PHA
        LDA :LW,Y
        STA :TMP
        PLA
        LDY #4
        STA (:PTR),Y
        INY
        LDA #1
        STA (:PTR),Y
        INY
        LDA #200
        STA (:PTR),Y
        INY
        LDA #0
        STA (:PTR),Y
        INY
        LDA :TMP
        STA (:PTR),Y
        INY
        LDA #1
        STA (:PTR),Y
        INY
        LDA #255
        STA (:PTR),Y
        INY
        LDA #$C0
        STA (:PTR),Y
        JSR :NEXTENT
        INC :CNT
        LDA :CNT
        CMP #3
        BCC :IS3
        LDA #0
        STA :CNT
:IS3    INX
        CPX #32
        BNE :IS2
        RTS
; Each layer's speed, its image's x - 256, its width
:LSPEED .DB 1, 2, 3
:LIMGX  .DB 0, 1, 2
:LW     .DB 1, 1, 2
;
; PTR to the next entry
:NEXTENT
        CLC
        LDA :PTR
        ADC #12
        STA :PTR
        BCC :NE1
        INC :PTR+1
:NE1    RTS
;
; An 8-bit random number (a Galois LFSR, x^8 + x^4 + x^3 + x^2 + 1); RAND200 one below 200
:RANDOM LDA :RND
        ASL
        BCC :RNDOK
        EOR #$1D
:RNDOK  STA :RND
        RTS
:RAND200
        JSR :RANDOM
        CMP #200
        BCC :R200
        SBC #200
:R200   RTS
;
; The song: STATUS read; a new row (ROWSEQ moved), every 4th the flash; a note started on a
; channel (its HITS moved), its bar up to the note's volume. Then the bars fall, 2 a frame,
; the flash fades: the palette's entry 0, the background, from dark blue to black
:SONG   LDA :MUSIC
        BEQ :FALL
:SONGSTATUS JSR :DISPATCH
        .DB 8
        .DW :STP
        BCS :FALL
        ; Playing?
        LDA :ST+9
        BPL :FALL
        LDA :ST+8
        CMP :LASTSEQ
        BEQ :NOTES
        STA :LASTSEQ
        LDA :ST+1
        AND #3
        BNE :NOTES
        LDA #8
        STA :FLASH
:NOTES  LDX #3
:NT1    LDA :ST+36,X
        CMP :LASTHIT,X
        BEQ :NT2
        STA :LASTHIT,X
        LDA :ST+16,X
        STA :LEVEL,X
:NT2    DEX
        BPL :NT1
:FALL   LDX #3
:FA1    LDA :LEVEL,X
        SEC
        SBC #2
        BCS :FA2
        LDA #0
:FA2    STA :LEVEL,X
        DEX
        BPL :FA1
        LDA :FLASH
        BEQ :SDONE
        DEC :FLASH
        LDA #0
        JSR :WPALIX
        ; Red FLASH * 4, green * 2, blue * 10
        LDA :FLASH
        ASL
        ASL
        JSR :WPALDT
        LDA :FLASH
        ASL
        JSR :WPALDT
        ASL
        ASL
        STA :TMP
        LDA :FLASH
        ASL
        CLC
        ADC :TMP
        JSR :WPALDT
:SDONE  RTS
;
; The scroller: 2 dots a frame; a letter gone at the left, the text a letter on (from its start
; at its 0). Each of the 22 letters: its x (u - 16, u its x + 16), its y on the sine
; (SINY at u + u / 2 + the phase: a wave and a half on the screen, moving), its image the sheet's
; glyph (lowercase as capitals)
:SCROLL LDA :SCRS
        CLC
        ADC #2
        CMP #16
        BCC :SC1
        SBC #16
        PHA
        INC :TXTL
        BNE :SC0
        INC :TXTH
:SC0    LDA :TXTL
        STA :PTR2
        LDA :TXTH
        STA :PTR2+1
        LDY #0
        LDA (:PTR2),Y
        BNE :SCOK
        LDA #<:TEXT
        STA :TXTL
        LDA #>:TEXT
        STA :TXTH
:SCOK   PLA
:SC1    STA :SCRS
        CLC
        LDA :PHASE
        ADC #3
        STA :PHASE
        LDA #16
        SEC
        SBC :SCRS
        STA :UL
        LDA #0
        STA :UH
        LDA :TXTL
        STA :PTR2
        LDA :TXTH
        STA :PTR2+1
        LDA #<:TABLE
        STA :PTR
        LDA #>:TABLE
        STA :PTR+1
        LDX #22
        ; The letter, the text wrapping at its 0
:SCL    LDY #0
        LDA (:PTR2),Y
        BNE :SC2
        LDA #<:TEXT
        STA :PTR2
        LDA #>:TEXT
        STA :PTR2+1
        LDA (:PTR2),Y
:SC2    INC :PTR2
        BNE :SC3
        INC :PTR2+1
:SC3    AND #$7F
        CMP #$60
        BCC :SC4
        SBC #$20
:SC4    SEC
        SBC #$20
        STA :GLY
        ; Its image: x (g mod 16) * 16, y 200 + (g / 16) * 16
        AND #15
        ASL
        ASL
        ASL
        ASL
        LDY #4
        STA (:PTR),Y
        INY
        LDA #0
        STA (:PTR),Y
        LDA :GLY
        AND #$F0
        CLC
        ADC #200
        INY
        STA (:PTR),Y
        INY
        LDA #0
        STA (:PTR),Y
        ; x: u - 16
        SEC
        LDA :UL
        SBC #16
        LDY #0
        STA (:PTR),Y
        LDA :UH
        SBC #0
        INY
        STA (:PTR),Y
        ; y: SINY at (u + u / 2 + PHASE) mod 256
        LDA :UH
        LSR
        LDA :UL
        ROR
        CLC
        ADC :UL
        CLC
        ADC :PHASE
        TAY
        LDA :SINY,Y
        LDY #2
        STA (:PTR),Y
        INY
        LDA #0
        STA (:PTR),Y
        CLC
        LDA :UL
        ADC #16
        STA :UL
        BCC :SC5
        INC :UH
:SC5    JSR :NEXTENT
        DEX
        BEQ :SC6
        JMP :SCL
:SC6    RTS
;
; The stars: each its layer's speed left; past the left edge, back at the right (+ 320), at a
; new height
:MOVESTARS
        LDA #<:STARS
        STA :PTR
        LDA #>:STARS
        STA :PTR+1
        LDX #0
:MS1    LDY #0
        SEC
        LDA (:PTR),Y
        SBC :SPEED,X
        STA (:PTR),Y
        INY
        LDA (:PTR),Y
        SBC #0
        STA (:PTR),Y
        BPL :MS2
        DEY
        CLC
        LDA (:PTR),Y
        ADC #<320
        STA (:PTR),Y
        INY
        LDA (:PTR),Y
        ADC #>320
        STA (:PTR),Y
        JSR :RAND200
        LDY #2
        STA (:PTR),Y
:MS2    JSR :NEXTENT
        INX
        CPX #32
        BNE :MS1
        RTS
;
; The level bars: a channel's height h, 1 + its level / 2 (1-32, the bottom at y 127); BARLIST
; patched (a block of 25 bytes a channel), then run
:BARS   LDX #0
        LDY #0
:BR1    LDA :LEVEL,X
        LSR
        CLC
        ADC #1
        CMP #33
        BCC :BR2
        LDA #32
:BR2    STA :TMP
        STA :BARLIST+17,Y
        ; TILE's y: 128 - h; FILL's h, above it: 33 - h
        LDA #128
        SEC
        SBC :TMP
        STA :BARLIST+13,Y
        LDA #33
        SEC
        SBC :TMP
        STA :BARLIST+7,Y
        TYA
        CLC
        ADC #25
        TAY
        INX
        CPX #4
        BNE :BR1
        LDA #<:BARLIST
        LDY #>:BARLIST
        JMP :RUN
;
; The lists
; The first one: the display start at 0, 0; the cycling stopped; the sprites hidden (the table
; cleared: 0-53, then 54-63 from it too); the screen black; the stars' images (4 pixels at
; VRAM (256, 200)); the bars' gradient, a column (1x32 at (300, 200)); the subtitle, in the ROM's
; font, over the black
:SETUP  .DB 7
        .DW 0, 0
        .DB 8, 0, 0, 1, 0, 0
        .DB 8, 1, 0, 1, 0, 0
        .DB 8, 2, 0, 1, 0, 0
        .DB 8, 3, 0, 1, 0, 0
        .DB 9, 0, :NSPR
        .DW :TABLE
        .DB 9, :NSPR, 64-:NSPR
        .DW :TABLE
        .DB 1
        .DW 0, 0, 320, 200
        .DB 0
        .DB 6
        .DW 256, 200, 4, 1, :STARIMG, 4
        .DB 6
        .DW 300, 200, 1, 32, :VUCOL, 1
        .DB 12
        .DW 68, 62, :SUBTITLE
        .DB 0, $FF, 8, 160, 0, $80
        .DB 0
; The loading screen's: the display at 0, 0; the cycling stopped; the sprites hidden; the screen
; black; the frame, centred (264x18 in 162, black inside); the bar's colours cycled
:LOADLIST
        .DB 7
        .DW 0, 0
        .DB 8, 0, 0, 1, 0, 0
        .DB 8, 1, 0, 1, 0, 0
        .DB 8, 2, 0, 1, 0, 0
        .DB 8, 3, 0, 1, 0, 0
        .DB 9, 0, 64
        .DW :TABLE
        .DB 1
        .DW 0, 0, 320, 200
        .DB 0
        .DB 1
        .DW 28, 91, 264, 18
        .DB 162
        .DB 1
        .DW 30, 93, 260, 14
        .DB 0
        .DB 8, 2, 96, 127, 2, 0
        .DB 0
; The song's title (its x and length patched)
:TTLIST .DB 12
:TTX    .DW 0
        .DW 84, :SNAME
:TTLEN  .DB 0, $FF, 8, 165, 0, 0
        .DB 0
; The cycling: range 0 the logo (16-47, up every 2 frames), 1 the letters (64-79, down every
; 3), 2 the rainbows (96-127, up every 2)
:STARTLIST
        .DB 8, 0, 16, 47, 2, 0
        .DB 8, 1, 64, 79, 3, 1
        .DB 8, 2, 96, 127, 2, 0
        .DB 0
; Each frame's: the sprites' table
:FRAMELIST
        .DB 9, 0, :NSPR
        .DW :TABLE
        .DB 0
; The last: the sprites hidden (the table cleared), the cycling stopped
:QUITLIST
        .DB 9, 0, :NSPR
        .DW :TABLE
        .DB 8, 0, 0, 1, 0, 0
        .DB 8, 1, 0, 1, 0, 0
        .DB 8, 2, 0, 1, 0, 0
        .DB 0
; The bars, a channel each at x 104, 132, 160, 188: FILL black above the bar (from y 95), TILE
; the bar with the gradient's column (rows 96-127 its 32: 96 is 3 * 32, TILE's anchor)
:BARLIST
        .DB 1
        .DW 104, 95, 24, 33
        .DB 0
        .DB 2
        .DW 104, 127, 24, 1, 300, 200
        .DB 1, 32
        .DB 1
        .DW 132, 95, 24, 33
        .DB 0
        .DB 2
        .DW 132, 127, 24, 1, 300, 200
        .DB 1, 32
        .DB 1
        .DW 160, 95, 24, 33
        .DB 0
        .DB 2
        .DW 160, 127, 24, 1, 300, 200
        .DB 1, 32
        .DB 1
        .DW 188, 95, 24, 33
        .DB 0
        .DB 2
        .DW 188, 127, 24, 1, 300, 200
        .DB 1, 32
        .DB 0
;
; The stars' images: dim, middle, bright (2 dots)
:STARIMG
        .DB 162, 163, 164, 164
; The bars' gradient: entries 128-159, top to bottom
:VUCOL  .DB 128, 129, 130, 131, 132, 133, 134, 135, 136, 137, 138, 139, 140, 141, 142, 143
        .DB 144, 145, 146, 147, 148, 149, 150, 151, 152, 153, 154, 155, 156, 157, 158, 159
:SUBTITLE
        .STR "VIDEO CARD + SOUND CARD"
        .DB 0
:LOGOTXT
        .STR "VM6502"
; The scroller's text, up to its 0
:TEXT   .STR "                    "
        .STR "HELLO FROM THE VM6502!     AN APPLE //E WITH TWO CARDS OF ITS OWN...     "
        .STR "THE VIDEO CARD: 320X200 IN 256 COLOURS, 64 HARDWARE SPRITES - THESE LETTERS ARE 22 "
        .STR "OF THEM, THE STARS 32 MORE - AND PALETTE CYCLING: THE LOGO, THE LETTERS AND THE "
        .STR "RAINBOWS MOVE WITHOUT A PIXEL REDRAWN.     "
        .STR "THE SOUND CARD: 32 VOICES, 1 MEGABYTE OF SAMPLES AND A MOCKINGBOARD INSIDE. "
        .STR "THIS MUSIC IS A PROTRACKER MOD, PLAYED BY THE 6502 AS THE AMIGA'S 68000 DID; "
        .STR "THE BARS ARE ITS 4 CHANNELS.     "
        .STR "ALL OF IT AT 60 FRAMES A SECOND.     PRESS ESC TO LEAVE...          "
        .DB 0
;
; The tables: the scroller's y (152 + 20 sin), the palette, the glyphs
:SINY
        .DB $98, $98, $99, $99, $9A, $9A, $9B, $9B, $9C, $9C, $9D, $9D, $9E, $9E, $9F, $9F
        .DB $A0, $A0, $A1, $A1, $A1, $A2, $A2, $A3, $A3, $A4, $A4, $A4, $A5, $A5, $A5, $A6
        .DB $A6, $A6, $A7, $A7, $A7, $A8, $A8, $A8, $A9, $A9, $A9, $A9, $AA, $AA, $AA, $AA
        .DB $AA, $AB, $AB, $AB, $AB, $AB, $AB, $AC, $AC, $AC, $AC, $AC, $AC, $AC, $AC, $AC
        .DB $AC, $AC, $AC, $AC, $AC, $AC, $AC, $AC, $AC, $AC, $AB, $AB, $AB, $AB, $AB, $AB
        .DB $AA, $AA, $AA, $AA, $AA, $A9, $A9, $A9, $A9, $A8, $A8, $A8, $A7, $A7, $A7, $A6
        .DB $A6, $A6, $A5, $A5, $A5, $A4, $A4, $A4, $A3, $A3, $A2, $A2, $A1, $A1, $A1, $A0
        .DB $A0, $9F, $9F, $9E, $9E, $9D, $9D, $9C, $9C, $9B, $9B, $9A, $9A, $99, $99, $98
        .DB $98, $98, $97, $97, $96, $96, $95, $95, $94, $94, $93, $93, $92, $92, $91, $91
        .DB $90, $90, $8F, $8F, $8F, $8E, $8E, $8D, $8D, $8C, $8C, $8C, $8B, $8B, $8B, $8A
        .DB $8A, $8A, $89, $89, $89, $88, $88, $88, $87, $87, $87, $87, $86, $86, $86, $86
        .DB $86, $85, $85, $85, $85, $85, $85, $84, $84, $84, $84, $84, $84, $84, $84, $84
        .DB $84, $84, $84, $84, $84, $84, $84, $84, $84, $84, $85, $85, $85, $85, $85, $85
        .DB $86, $86, $86, $86, $86, $87, $87, $87, $87, $88, $88, $88, $89, $89, $89, $8A
        .DB $8A, $8A, $8B, $8B, $8B, $8C, $8C, $8C, $8D, $8D, $8E, $8E, $8F, $8F, $8F, $90
        .DB $90, $91, $91, $92, $92, $93, $93, $94, $94, $95, $95, $96, $96, $97, $97, $98
; PALETTE: blocks of the first entry, the count, then their red, green, blue; a count of 0 ends it
:PALETTE
; 16-47: the logo, cycled (range 0): blue to cyan and back, a white glint
        .DB 16, 32
        .DB $1E, $28, $8C
        .DB $1E, $29, $8D
        .DB $20, $2E, $90
        .DB $21, $35, $96
        .DB $24, $3E, $9D
        .DB $27, $49, $A6
        .DB $2A, $56, $AF
        .DB $2E, $64, $BA
        .DB $32, $73, $C6
        .DB $36, $82, $D1
        .DB $3A, $90, $DC
        .DB $3D, $9D, $E5
        .DB $40, $A8, $EE
        .DB $43, $B1, $F5
        .DB $6A, $C6, $FB
        .DB $B5, $E4, $FF
        .DB $FF, $FF, $FF
        .DB $B5, $E4, $FF
        .DB $6A, $C6, $FB
        .DB $43, $B1, $F5
        .DB $40, $A8, $EE
        .DB $3D, $9D, $E5
        .DB $3A, $90, $DC
        .DB $36, $82, $D1
        .DB $32, $73, $C6
        .DB $2E, $64, $BA
        .DB $2A, $56, $AF
        .DB $27, $49, $A6
        .DB $24, $3E, $9D
        .DB $21, $35, $96
        .DB $20, $2E, $90
        .DB $1E, $29, $8D
; 64-79: the scroller's letters, a row each, cycled (range 1): gold, orange, red and back
        .DB 64, 16
        .DB $FF, $E6, $5A
        .DB $FF, $E0, $57
        .DB $FF, $CD, $50
        .DB $FF, $B2, $44
        .DB $FF, $91, $37
        .DB $FF, $70, $2A
        .DB $FF, $55, $1E
        .DB $FF, $42, $17
        .DB $FF, $3C, $14
        .DB $FF, $42, $17
        .DB $FF, $55, $1E
        .DB $FF, $70, $2A
        .DB $FF, $91, $37
        .DB $FF, $B2, $44
        .DB $FF, $CD, $50
        .DB $FF, $E0, $57
; 96-127: the rainbow lines, cycled (range 2)
        .DB 96, 32
        .DB $FF, $26, $26
        .DB $FF, $4F, $26
        .DB $FF, $78, $26
        .DB $FF, $A0, $26
        .DB $FF, $C9, $26
        .DB $FF, $F1, $26
        .DB $E4, $FF, $26
        .DB $BB, $FF, $26
        .DB $93, $FF, $26
        .DB $6A, $FF, $26
        .DB $41, $FF, $26
        .DB $26, $FF, $34
        .DB $26, $FF, $5C
        .DB $26, $FF, $85
        .DB $26, $FF, $AE
        .DB $26, $FF, $D6
        .DB $26, $FF, $FF
        .DB $26, $D6, $FF
        .DB $26, $AE, $FF
        .DB $26, $85, $FF
        .DB $26, $5C, $FF
        .DB $26, $34, $FF
        .DB $41, $26, $FF
        .DB $6A, $26, $FF
        .DB $93, $26, $FF
        .DB $BB, $26, $FF
        .DB $E4, $26, $FF
        .DB $FF, $26, $F1
        .DB $FF, $26, $C9
        .DB $FF, $26, $A0
        .DB $FF, $26, $78
        .DB $FF, $26, $4F
; 128-159: the level bars' gradient, top to bottom: red, yellow, green
        .DB 128, 32
        .DB $FF, $3C, $28
        .DB $FF, $49, $28
        .DB $FF, $55, $28
        .DB $FF, $62, $28
        .DB $FF, $6E, $28
        .DB $FF, $7B, $28
        .DB $FF, $87, $28
        .DB $FF, $94, $28
        .DB $FF, $A1, $28
        .DB $FF, $AD, $28
        .DB $FF, $BA, $28
        .DB $FF, $C6, $28
        .DB $FF, $D3, $28
        .DB $FF, $E0, $28
        .DB $FF, $EC, $28
        .DB $FF, $F9, $28
        .DB $F9, $FF, $29
        .DB $EC, $FF, $2A
        .DB $DF, $FF, $2B
        .DB $D2, $FF, $2D
        .DB $C5, $FF, $2E
        .DB $B8, $FF, $2F
        .DB $AB, $FF, $30
        .DB $9E, $FF, $32
        .DB $91, $FF, $33
        .DB $84, $FF, $34
        .DB $78, $FF, $36
        .DB $6B, $FF, $37
        .DB $5E, $FF, $38
        .DB $51, $FF, $39
        .DB $44, $FF, $3B
        .DB $37, $FF, $3C
; 160 the subtitle, 161 the logo's shadow, 162-164 the stars: dim, middle, bright; 165 the song's
; title
        .DB 160, 6
        .DB $F0, $F0, $FF
        .DB $19, $14, $3C
        .DB $46, $46, $6E
        .DB $8C, $8C, $BE
        .DB $FF, $FF, $FF
        .DB $FF, $D2, $6E
        .DB 0, 0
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
        .DB %00111000
        .DB %00111000
        .DB %00111000
        .DB %00111000
        .DB %00111000
        .DB %00111000
        .DB %00111000
        .DB %00000000
; $22 "
        .DB %11101110
        .DB %11101110
        .DB %11001100
        .DB %00000000
        .DB %00000000
        .DB %00000000
        .DB %00000000
        .DB %00000000
; $23 #
        .DB %01101100
        .DB %01101100
        .DB %11111110
        .DB %01101100
        .DB %11111110
        .DB %01101100
        .DB %01101100
        .DB %00000000
; $24 $
        .DB %00010000
        .DB %01111110
        .DB %11100000
        .DB %01111100
        .DB %00001110
        .DB %11111100
        .DB %00010000
        .DB %00000000
; $25 %
        .DB %11000110
        .DB %11001110
        .DB %00011100
        .DB %00111000
        .DB %01110000
        .DB %11100110
        .DB %11000110
        .DB %00000000
; $26 &
        .DB %01110000
        .DB %11011000
        .DB %11011000
        .DB %01110000
        .DB %11010110
        .DB %11001100
        .DB %01110110
        .DB %00000000
; $27 '
        .DB %00111000
        .DB %00111000
        .DB %00110000
        .DB %00000000
        .DB %00000000
        .DB %00000000
        .DB %00000000
        .DB %00000000
; $28 (
        .DB %00011100
        .DB %01111000
        .DB %01110000
        .DB %01110000
        .DB %01110000
        .DB %01111000
        .DB %00011100
        .DB %00000000
; $29 )
        .DB %01110000
        .DB %00111100
        .DB %00011100
        .DB %00011100
        .DB %00011100
        .DB %00111100
        .DB %01110000
        .DB %00000000
; $2A *
        .DB %00010000
        .DB %11111110
        .DB %01111100
        .DB %01111100
        .DB %11101110
        .DB %00000000
        .DB %00000000
        .DB %00000000
; $2B +
        .DB %00000000
        .DB %00111000
        .DB %00111000
        .DB %11111110
        .DB %00111000
        .DB %00111000
        .DB %00000000
        .DB %00000000
; $2C ,
        .DB %00000000
        .DB %00000000
        .DB %00000000
        .DB %00000000
        .DB %00000000
        .DB %00111000
        .DB %00111000
        .DB %00111000
; $2D -
        .DB %00000000
        .DB %00000000
        .DB %00000000
        .DB %11111110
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
        .DB %00111000
        .DB %00111000
        .DB %00000000
; $2F /
        .DB %00011100
        .DB %00111000
        .DB %01110000
        .DB %01110000
        .DB %11100000
        .DB %11100000
        .DB %11100000
        .DB %00000000
; $30 0
        .DB %01111100
        .DB %11101110
        .DB %11101110
        .DB %11101110
        .DB %11101110
        .DB %11101110
        .DB %01111100
        .DB %00000000
; $31 1
        .DB %00011100
        .DB %01111100
        .DB %00011100
        .DB %00011100
        .DB %00011100
        .DB %00011100
        .DB %00011100
        .DB %00000000
; $32 2
        .DB %01111100
        .DB %11101110
        .DB %00011110
        .DB %00111000
        .DB %01110000
        .DB %11100000
        .DB %11111110
        .DB %00000000
; $33 3
        .DB %01111100
        .DB %11101110
        .DB %00001110
        .DB %00111100
        .DB %00001110
        .DB %11101110
        .DB %01111100
        .DB %00000000
; $34 4
        .DB %11101110
        .DB %11101110
        .DB %11101110
        .DB %11101110
        .DB %11111110
        .DB %00001110
        .DB %00001110
        .DB %00000000
; $35 5
        .DB %11111110
        .DB %11100000
        .DB %11111110
        .DB %00001110
        .DB %00001110
        .DB %11101110
        .DB %01111100
        .DB %00000000
; $36 6
        .DB %01111100
        .DB %11101110
        .DB %11111100
        .DB %11101110
        .DB %11101110
        .DB %11101110
        .DB %01111100
        .DB %00000000
; $37 7
        .DB %11111110
        .DB %11101110
        .DB %00001110
        .DB %00011100
        .DB %01111000
        .DB %01110000
        .DB %01110000
        .DB %00000000
; $38 8
        .DB %01111100
        .DB %11101110
        .DB %11101110
        .DB %01111100
        .DB %11101110
        .DB %11101110
        .DB %01111100
        .DB %00000000
; $39 9
        .DB %01111100
        .DB %11101110
        .DB %11101110
        .DB %11101110
        .DB %01111110
        .DB %11101110
        .DB %01111100
        .DB %00000000
; $3A :
        .DB %00000000
        .DB %00111000
        .DB %00111000
        .DB %00000000
        .DB %00000000
        .DB %00111000
        .DB %00111000
        .DB %00000000
; $3B ;
        .DB %00000000
        .DB %00111000
        .DB %00111000
        .DB %00000000
        .DB %00000000
        .DB %00111000
        .DB %00111000
        .DB %00111000
; $3C <
        .DB %00000000
        .DB %00011110
        .DB %01111000
        .DB %11100000
        .DB %01111000
        .DB %00011110
        .DB %00000000
        .DB %00000000
; $3D =
        .DB %00000000
        .DB %00000000
        .DB %11111110
        .DB %00000000
        .DB %11111110
        .DB %00000000
        .DB %00000000
        .DB %00000000
; $3E >
        .DB %00000000
        .DB %11110000
        .DB %00111100
        .DB %00001110
        .DB %00111100
        .DB %11110000
        .DB %00000000
        .DB %00000000
; $3F ?
        .DB %01111100
        .DB %11101110
        .DB %00001110
        .DB %00011100
        .DB %00110000
        .DB %00110000
        .DB %00110000
        .DB %00000000
:UPPER
; $40 @
        .DB %01111100
        .DB %11000110
        .DB %11011110
        .DB %11010110
        .DB %11011110
        .DB %11000000
        .DB %01111100
        .DB %00000000
; $41 A
        .DB %01111100
        .DB %11101110
        .DB %11101110
        .DB %11111110
        .DB %11101110
        .DB %11101110
        .DB %11101110
        .DB %00000000
; $42 B
        .DB %11111100
        .DB %11101110
        .DB %11101110
        .DB %11111100
        .DB %11101110
        .DB %11101110
        .DB %11111100
        .DB %00000000
; $43 C
        .DB %01111100
        .DB %11101110
        .DB %11100000
        .DB %11100000
        .DB %11100000
        .DB %11101110
        .DB %01111100
        .DB %00000000
; $44 D
        .DB %11111100
        .DB %11101110
        .DB %11101110
        .DB %11101110
        .DB %11101110
        .DB %11101110
        .DB %11111100
        .DB %00000000
; $45 E
        .DB %11111110
        .DB %11100000
        .DB %11100000
        .DB %11111100
        .DB %11100000
        .DB %11100000
        .DB %11111110
        .DB %00000000
; $46 F
        .DB %11111110
        .DB %11100000
        .DB %11100000
        .DB %11111100
        .DB %11100000
        .DB %11100000
        .DB %11100000
        .DB %00000000
; $47 G
        .DB %01111100
        .DB %11101110
        .DB %11100000
        .DB %11101110
        .DB %11101110
        .DB %11101110
        .DB %01111100
        .DB %00000000
; $48 H
        .DB %11101110
        .DB %11101110
        .DB %11101110
        .DB %11111110
        .DB %11101110
        .DB %11101110
        .DB %11101110
        .DB %00000000
; $49 I
        .DB %00111000
        .DB %00111000
        .DB %00111000
        .DB %00111000
        .DB %00111000
        .DB %00111000
        .DB %00111000
        .DB %00000000
; $4A J
        .DB %01111110
        .DB %00001110
        .DB %00001110
        .DB %00001110
        .DB %00001110
        .DB %11101110
        .DB %01111100
        .DB %00000000
; $4B K
        .DB %11101110
        .DB %11101110
        .DB %11101110
        .DB %11111000
        .DB %11101110
        .DB %11101110
        .DB %11101110
        .DB %00000000
; $4C L
        .DB %11100000
        .DB %11100000
        .DB %11100000
        .DB %11100000
        .DB %11100000
        .DB %11100000
        .DB %11111110
        .DB %00000000
; $4D M
        .DB %01101100
        .DB %11111110
        .DB %11010110
        .DB %11010110
        .DB %11000110
        .DB %11000110
        .DB %11000110
        .DB %00000000
; $4E N
        .DB %11000110
        .DB %11100110
        .DB %11110110
        .DB %11011110
        .DB %11001110
        .DB %11000110
        .DB %11000110
        .DB %00000000
; $4F O
        .DB %01111100
        .DB %11101110
        .DB %11101110
        .DB %11101110
        .DB %11101110
        .DB %11101110
        .DB %01111100
        .DB %00000000
; $50 P
        .DB %11111100
        .DB %11101110
        .DB %11101110
        .DB %11111100
        .DB %11100000
        .DB %11100000
        .DB %11100000
        .DB %00000000
; $51 Q
        .DB %01111100
        .DB %11101110
        .DB %11101110
        .DB %11101110
        .DB %11101110
        .DB %11101100
        .DB %01111010
        .DB %00000000
; $52 R
        .DB %11111100
        .DB %11101110
        .DB %11101110
        .DB %11111100
        .DB %11101110
        .DB %11101110
        .DB %11101110
        .DB %00000000
; $53 S
        .DB %01111100
        .DB %11101110
        .DB %11100000
        .DB %01111100
        .DB %00001110
        .DB %11101110
        .DB %01111100
        .DB %00000000
; $54 T
        .DB %11111110
        .DB %00111000
        .DB %00111000
        .DB %00111000
        .DB %00111000
        .DB %00111000
        .DB %00111000
        .DB %00000000
; $55 U
        .DB %11101110
        .DB %11101110
        .DB %11101110
        .DB %11101110
        .DB %11101110
        .DB %11101110
        .DB %01111100
        .DB %00000000
; $56 V
        .DB %11101110
        .DB %11101110
        .DB %11101110
        .DB %11101110
        .DB %11101110
        .DB %01101100
        .DB %00111000
        .DB %00000000
; $57 W
        .DB %11000110
        .DB %11000110
        .DB %11000110
        .DB %11010110
        .DB %11010110
        .DB %11111110
        .DB %01101100
        .DB %00000000
; $58 X
        .DB %11101110
        .DB %11101110
        .DB %01111100
        .DB %00010000
        .DB %01111100
        .DB %11101110
        .DB %11101110
        .DB %00000000
; $59 Y
        .DB %11101110
        .DB %11101110
        .DB %11101110
        .DB %01111100
        .DB %00111000
        .DB %00111000
        .DB %00111000
        .DB %00000000
; $5A Z
        .DB %11111110
        .DB %00001110
        .DB %00011110
        .DB %00111000
        .DB %11110000
        .DB %11100000
        .DB %11111110
        .DB %00000000
; $5B [
        .DB %01111000
        .DB %01110000
        .DB %01110000
        .DB %01110000
        .DB %01110000
        .DB %01110000
        .DB %01111000
        .DB %00000000
; $5C \
        .DB %11100000
        .DB %01110000
        .DB %00111000
        .DB %00111000
        .DB %00011100
        .DB %00011100
        .DB %00011100
        .DB %00000000
; $5D ]
        .DB %01111000
        .DB %00111000
        .DB %00111000
        .DB %00111000
        .DB %00111000
        .DB %00111000
        .DB %01111000
        .DB %00000000
; $5E ^
        .DB %00010000
        .DB %01111100
        .DB %11000110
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
        .DB %11111110
        .DB %00000000
.
