asm $4000
; CYCLING: a night scene animated by palette cycling alone (see docs/apple2/DEMOS.md,
; docs/apple2/VIDEOCARD.md, CYCLE). Drawn once, then the 6502 only waits for a key: the card
; steps its 4 ranges at each VBL, on its own.
;   - range 0 (16-31): the waterfall, each column a gradient of the range, falling
;   - range 1 (32-47): the lake, dashes of 4 dots, a row's going right, the next's left
;   - range 2 (128-143): the volcano's lava, two streams flowing down, the crater pulsing,
;     its glow on the lake
;   - range 3 (192-207): the stars, a star an entry, twinkling in turn
; The rest is still: the sky's bands, the moon, the hills, the cliffs (PAT8), the moon on the
; water. The entries 0-15 left alone: the console's pens.
;
; Making it: at the BASIC prompt, drop this file on the emulator (or paste it in the console): it
; assembles at $4000; then BSAVE CYCLING,A$4000,L<the length the assembler reports> in the disk's
; EXAMPLES folder. 4000G in the console works too.
; A key returns: the cycling stopped, the //e's modes back.
; It finds the card's slot (its ROM's ID bytes); without one, it beeps and returns.
;
; Mini-assembler: comments on lines of their own, labels local (":") so none is saved
; as a symbol.
;
; Registers, at $C080 + slot * $10 + offset: read and written by the stubs at IO, patched for
; the card's slot
:MODE     EQU $C080
:ADDR_L   EQU $C081
:ADDR_M   EQU $C082
:ADDR_H   EQU $C083
:STEP_L   EQU $C084
:STEP_H   EQU $C085
:DATA     EQU $C086
:PAL_IX   EQU $C088
:PAL_DAT  EQU $C089
:CMD_LO   EQU $C08A
:CMD_HI   EQU $C08B
:GO       EQU $C08C
; INTCXROM: read (bit 7 set: the //e's internal ROM at $C100-$CFFF), off, on
:RDCXROM  EQU $C015
:SLOTCX   EQU $C006
:INTCX    EQU $C007
; The keyboard, its strobe
:KBD      EQU $C000
:KSTRB    EQU $C010
;
; The sprites' table, cleared: 64 entries of 12 bytes, all hidden ($7C00-$7EFF)
:TABLE    EQU $7C00
; Variables
:TMP      EQU $7B00
:CNT      EQU $7B01
:RND      EQU $7B02
; A dot's place: its row, its x (16 bits)
:YY       EQU $7B03
:XL       EQU $7B04
:XH       EQU $7B05
; A column's or a row's: its offset in the range, its shift (the waterfall), a counter
:OFF      EQU $7B06
:SH       EQU $7B07
:K        EQU $7B08
; A trapezoid's: its centre, its first row, the row below its last, its half-width * 4 (16
; bits), the half-width's growth a row * 4, its colour; the half-width
:CXL      EQU $7B09
:CXH      EQU $7B0A
:TY       EQU $7B0B
:TB       EQU $7B0C
:HW4L     EQU $7B0D
:HW4H     EQU $7B0E
:TSL      EQU $7B0F
:TCOL     EQU $7B10
:HW       EQU $7B11
; Zero page: a pointer (Applesoft's free bytes: BASIC goes on after it)
:PTR      EQU $06
;
:MAIN   JSR :FINDCARD
        BCC :FOUND
        ; No card: a beep
        JMP $FF3A
:FOUND  JSR :PATCHIO
        JSR :CLRTAB
        LDA #$5A
        STA :RND
        ; The first list: the cycling stopped, the sprites hidden, the screen black, the sky
        LDA #<:SETUP
        LDY #>:SETUP
        JSR :RUN
        ; A bad command: a beep
        JSR :RGO
        AND #$40
        BEQ :SETUPOK
        JMP $FF3A
:SETUPOK
        JSR :SETPAL
        JSR :STARS
        JSR :MOON
        JSR :MOUNTS
        JSR :LAVA
        LDA #<:CLIFFS
        LDY #>:CLIFFS
        JSR :RUN
        JSR :FALLS
        JSR :LAKE
        JSR :FOAM
        LDA #<:REFLECT
        LDY #>:REFLECT
        JSR :RUN
        ; All drawn: shown, the cycling started
        LDA #1
        JSR :WMODE
        LDA #<:STARTLIST
        LDY #>:STARTLIST
        JSR :RUN
;
; The 6502's work from now on: waiting for a key
:WAIT   LDA :KBD
        BPL :WAIT
        STA :KSTRB
;
; Back: the cycling stopped, the //e's modes
:QUIT   LDA #<:QUITLIST
        LDY #>:QUITLIST
        JSR :RUN
        LDA #0
        JMP :WMODE
;
; Runs the list at YA
:RUN    JSR :WCMDLO
        TYA
        JSR :WCMDHI
        JMP :WGO
;
; Runs FL, a FILL patched
:DOFILL LDA #<:FL
        LDY #>:FL
        JMP :RUN
;
; The card's registers, a stub each (4 bytes: the access, RTS); A kept on a write, the flags
; set on a read; X and Y untouched. PATCHIO puts the slot X in their addresses: $C080-$C08F,
; slot 0's, become $C080 + slot * $10
:IO
:WMODE  STA :MODE
        RTS
:WADL   STA :ADDR_L
        RTS
:WADM   STA :ADDR_M
        RTS
:WADH   STA :ADDR_H
        RTS
:WSTL   STA :STEP_L
        RTS
:WSTH   STA :STEP_H
        RTS
:WDATA  STA :DATA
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
:NIO    EQU 13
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
; A random byte in A (and RND): a Galois LFSR, 255 values
:RAND   LDA :RND
        ASL
        BCC :RA1
        EOR #$1D
:RA1    STA :RND
        RTS
;
; The VRAM's address at (XH:XL, YY), in the bitmap (below 64000: 16 bits): YY * 320 + x,
; YY * 256 + YY * 64, YY * 64 its low byte (YY mod 4) * 64, its high YY / 4
:SETXY  LDA :YY
        LSR
        LSR
        STA :TMP
        LDA :YY
        ROR
        ROR
        ROR
        AND #$C0
        CLC
        ADC :XL
        JSR :WADL
        LDA :YY
        ADC :TMP
        CLC
        ADC :XH
        JSR :WADM
        LDA #0
        JMP :WADH
;
; The step after each DATA: A its low byte, Y its high
:SETSTEP
        JSR :WSTL
        TYA
        JMP :WSTH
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
; 64 stars, a dot each in the sky (x 0-318, y 0-94): star n in the range's entry 192 + n mod 16,
; so that they twinkle one after the other. The hills and the moon drawn over them after
:STARS  LDA #64
        STA :K
        LDA #1
        LDY #0
        JSR :SETSTEP
:ST1    JSR :RAND
        STA :XL
        JSR :RAND
        AND #63
        CLC
        ADC :XL
        STA :XL
        LDA #0
        ADC #0
        STA :XH
        JSR :RAND
        AND #63
        STA :YY
        JSR :RAND
        AND #31
        CLC
        ADC :YY
        STA :YY
        JSR :SETXY
        LDA :K
        AND #15
        ORA #192
        JSR :WDATA
        DEC :K
        BNE :ST1
        RTS
;
; The moon: a disc of 25 rows centred on (44, 30), a FILL each, its half-widths in MOONW; then
; its seas
:MOON   LDA #61
        STA :FLC
        LDA #1
        STA :FLH
        STZ :FLH+1
        STZ :FLX+1
        STZ :FLY+1
        STZ :FLW+1
        LDX #0
:MO1    STX :K
        TXA
        CLC
        ADC #18
        STA :FLY
        LDA #44
        SEC
        SBC :MOONW,X
        STA :FLX
        LDA :MOONW,X
        ASL
        INC
        STA :FLW
        JSR :DOFILL
        LDX :K
        INX
        CPX #25
        BNE :MO1
        LDA #<:SEAS
        LDY #>:SEAS
        JMP :RUN
:MOONW  .DB 3, 5, 7, 8, 9, 10, 10, 11, 11, 12, 12, 12, 12, 12, 12, 12, 11, 11, 10, 10
        .DB 9, 8, 7, 5, 3
;
; The hills and the volcano: trapezoids (TRAP), MTAB's 8 bytes each (the centre, 16 bits; the
; first row; the row below the last; the half-width * 4, 16 bits; its growth a row * 4; the
; colour), up to a centre's high byte $FF
:MOUNTS LDX #0
:MT1    LDA :MTAB+1,X
        CMP #$FF
        BEQ :MTDONE
        STA :CXH
        LDA :MTAB,X
        STA :CXL
        LDA :MTAB+2,X
        STA :TY
        LDA :MTAB+3,X
        STA :TB
        LDA :MTAB+4,X
        STA :HW4L
        LDA :MTAB+5,X
        STA :HW4H
        LDA :MTAB+6,X
        STA :TSL
        LDA :MTAB+7,X
        STA :TCOL
        PHX
        JSR :TRAP
        PLX
        TXA
        CLC
        ADC #8
        TAX
        BRA :MT1
:MTDONE RTS
; Two hills (63), far; the volcano (62), its top 15 wide, growing 1.5 a row each side
:MTAB   .DW 20
        .DB 70, 130
        .DW 0
        .DB 10, 63
        .DW 150
        .DB 84, 130
        .DW 0
        .DB 9, 63
        .DW 250
        .DB 48, 160
        .DW 28
        .DB 6, 62
        .DW $FF00
;
; A trapezoid: rows TY to TB - 1, centred on CX, its half-width HW4 / 4 (below 256) growing by
; TSL / 4 a row, a FILL a row; cut at x 0 (the card cuts it at 320)
:TRAP   LDA :TY
        STA :FLY
        STZ :FLY+1
        LDA #1
        STA :FLH
        STZ :FLH+1
        LDA :TCOL
        STA :FLC
        ; hw: HW4 / 4; the width 2 * hw + 1
:TR1    LDA :HW4H
        STA :TMP
        LDA :HW4L
        LSR :TMP
        ROR
        LSR :TMP
        ROR
        STA :HW
        ASL
        STA :FLW
        LDA #0
        ROL
        STA :FLW+1
        INC :FLW
        ; x: CX - hw; below 0, x 0 and the width CX + hw + 1
        SEC
        LDA :CXL
        SBC :HW
        STA :FLX
        LDA :CXH
        SBC #0
        STA :FLX+1
        BCS :TR2
        STZ :FLX
        STZ :FLX+1
        CLC
        LDA :CXL
        ADC :HW
        STA :FLW
        LDA :CXH
        ADC #0
        STA :FLW+1
        INC :FLW
        BNE :TR2
        INC :FLW+1
:TR2    JSR :DOFILL
        CLC
        LDA :HW4L
        ADC :TSL
        STA :HW4L
        BCC :TR3
        INC :HW4H
:TR3    INC :FLY
        LDA :FLY
        CMP :TB
        BCC :TR1
        RTS
;
; The lava: from the crater (y 50) down, two streams 3 dots wide, a FILL a row each, wavering
; by WIG; row dy in the range's entry 128 + dy mod 16: moving up, the entries flow down. The
; left one goes behind the right cliff
:LAVA   LDA #1
        STA :FLH
        STZ :FLH+1
        LDA #3
        STA :FLW
        STZ :FLW+1
        STZ :FLY+1
        STZ :K
:LV1    LDA :K
        CLC
        ADC #50
        STA :FLY
        LDA :K
        AND #15
        ORA #128
        STA :FLC
        ; The right one: x 252 + dy / 2 + WIG(dy mod 16)
        LDA :K
        AND #15
        TAX
        LDA :K
        LSR
        CLC
        ADC :WIG,X
        ADC #252
        STA :FLX
        LDA #0
        ADC #0
        STA :FLX+1
        JSR :DOFILL
        ; The left one: x 246 - dy * 3 / 4 - WIG((dy + 6) mod 16)
        LDA :K
        LSR
        LSR
        STA :TMP
        LDA :K
        SEC
        SBC :TMP
        STA :TMP
        LDA :K
        CLC
        ADC #6
        AND #15
        TAX
        LDA #246
        SEC
        SBC :TMP
        SEC
        SBC :WIG,X
        STA :FLX
        STZ :FLX+1
        JSR :DOFILL
        INC :K
        LDA :K
        CMP #110
        BCC :LV1
        ; The crater: a line of one entry, pulsing
        LDA #<:CRATER
        LDY #>:CRATER
        JMP :RUN
:WIG    .DB 0, 0, 1, 1, 2, 2, 2, 1, 1, 0, 0, 1, 2, 2, 1, 0
;
; The waterfall: x 100-139, y 92-159, a column at a time (the step 320: down a row). Each its
; own offset in the range; half of them stretched (y / 2): two speeds
:FALLS  LDA #<320
        LDY #>320
        JSR :SETSTEP
        LDA #100
        STA :XL
        STZ :XH
:FA1    LDA #92
        STA :YY
        JSR :SETXY
        JSR :RAND
        STA :OFF
        JSR :RAND
        AND #1
        STA :SH
        LDY #0
:FA2    TYA
        LDX :SH
        BEQ :FA3
        LSR
:FA3    CLC
        ADC :OFF
        AND #15
        ORA #16
        JSR :WDATA
        INY
        CPY #68
        BNE :FA2
        INC :XL
        LDA :XL
        CMP #140
        BNE :FA1
        LDA #1
        LDY #0
        JMP :SETSTEP
;
; The lake: y 160-199, the rows one after the other (the step 1), 80 dashes of 4 dots a row,
; dash k in the entry 32 + (offset + k) mod 16, the offset random a row; the odd rows
; (offset - k): their dashes go left. Under the volcano (dashes 56-71), a row in 4 of the
; first 20 in the lava's range: its glow
:LAKE   LDA #160
        STA :YY
        STZ :XL
        STZ :XH
        JSR :SETXY
:LA1    JSR :RAND
        STA :OFF
        STZ :K
:LA2    LDA :YY
        LSR
        LDA :K
        BCC :LA3
        EOR #$FF
:LA3    CLC
        ADC :OFF
        AND #15
        STA :TMP
        ; The glow: rows 160-179, y mod 4 = 1, dashes 56-71
        LDA :YY
        CMP #180
        BCS :LA4
        AND #3
        CMP #1
        BNE :LA4
        LDA :K
        CMP #56
        BCC :LA4
        CMP #72
        BCS :LA4
        LDA :TMP
        ORA #128
        BRA :LA5
:LA4    LDA :TMP
        ORA #32
:LA5    JSR :WDATA
        JSR :WDATA
        JSR :WDATA
        JSR :WDATA
        INC :K
        LDA :K
        CMP #80
        BNE :LA2
        INC :YY
        LDA :YY
        CMP #200
        BNE :LA1
        RTS
;
; The foam at the waterfall's foot: rows 152-167 centred on x 120, their half-widths in FOAMW,
; a dot each in a random entry of the waterfall's range: it sparkles
:FOAM   LDA #152
        STA :YY
        LDX #0
:FO1    STX :K
        LDA #120
        SEC
        SBC :FOAMW,X
        STA :XL
        STZ :XH
        JSR :SETXY
        LDX :K
        LDA :FOAMW,X
        ASL
        INC
        STA :CNT
:FO2    JSR :RAND
        AND #15
        ORA #16
        JSR :WDATA
        DEC :CNT
        BNE :FO2
        INC :YY
        LDX :K
        INX
        CPX #16
        BNE :FO1
        RTS
:FOAMW  .DB 8, 13, 16, 19, 21, 22, 23, 24, 24, 23, 22, 21, 19, 16, 13, 8
;
; The lists
; The first one: the display start at 0, 0; the cycling stopped; the sprites hidden (the table
; cleared); the screen black; the sky, 13 bands of 10 rows (entries 48-60)
:SETUP  .DB 7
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
        .DW 0, 0, 320, 10
        .DB 48
        .DB 1
        .DW 0, 10, 320, 10
        .DB 49
        .DB 1
        .DW 0, 20, 320, 10
        .DB 50
        .DB 1
        .DW 0, 30, 320, 10
        .DB 51
        .DB 1
        .DW 0, 40, 320, 10
        .DB 52
        .DB 1
        .DW 0, 50, 320, 10
        .DB 53
        .DB 1
        .DW 0, 60, 320, 10
        .DB 54
        .DB 1
        .DW 0, 70, 320, 10
        .DB 55
        .DB 1
        .DW 0, 80, 320, 10
        .DB 56
        .DB 1
        .DW 0, 90, 320, 10
        .DB 57
        .DB 1
        .DW 0, 100, 320, 10
        .DB 58
        .DB 1
        .DW 0, 110, 320, 10
        .DB 59
        .DB 1
        .DW 0, 120, 320, 10
        .DB 60
        .DB 0
; A FILL, patched
:FL     .DB 1
:FLX    .DW 0
:FLY    .DW 0
:FLW    .DW 0
:FLH    .DW 0
:FLC    .DB 0
        .DB 0
; The moon's seas (68)
:SEAS   .DB 1
        .DW 36, 23, 6, 4
        .DB 68
        .DB 1
        .DW 46, 28, 5, 6
        .DB 68
        .DB 1
        .DW 39, 34, 4, 3
        .DB 68
        .DB 0
; The crater, on the volcano's top: entry 135, the brightest's neighbour
:CRATER .DB 1
        .DW 243, 48, 15, 2
        .DB 135
        .DB 0
; The cliffs: rock (PAT8, 65 on 64), the grass on their tops (66), a shadow on the waterfall's
; side (64)
:CLIFFS .DB 3
        .DW 0, 92, 100, 68
        .DB %11000110
        .DB %10000011
        .DB %00011001
        .DB %00110000
        .DB %01100011
        .DB %11000110
        .DB %10001100
        .DB %00011000
        .DB 65, 64
        .DB 3
        .DW 140, 100, 80, 60
        .DB %11000110
        .DB %10000011
        .DB %00011001
        .DB %00110000
        .DB %01100011
        .DB %11000110
        .DB %10001100
        .DB %00011000
        .DB 65, 64
        .DB 1
        .DW 96, 94, 4, 66
        .DB 64
        .DB 1
        .DW 140, 102, 3, 58
        .DB 64
        .DB 1
        .DW 0, 92, 100, 2
        .DB 66
        .DB 1
        .DW 140, 100, 80, 2
        .DB 66
        .DB 0
; The moon on the lake: dashes (67), narrower further down
:REFLECT
        .DB 1
        .DW 34, 163, 21, 1
        .DB 67
        .DB 1
        .DW 37, 166, 15, 1
        .DB 67
        .DB 1
        .DW 33, 170, 9, 1
        .DB 67
        .DB 1
        .DW 46, 170, 8, 1
        .DB 67
        .DB 1
        .DW 38, 175, 13, 1
        .DB 67
        .DB 1
        .DW 41, 181, 6, 1
        .DB 67
        .DB 1
        .DW 36, 187, 4, 1
        .DB 67
        .DB 1
        .DW 47, 188, 3, 1
        .DB 67
        .DB 1
        .DW 42, 195, 3, 1
        .DB 67
        .DB 0
; The cycling: range 0 the waterfall (16-31, up every frame), 1 the lake (32-47, every 6), 2 the
; lava (128-143, up every 4), 3 the stars (192-207, every 5)
:STARTLIST
        .DB 8, 0, 16, 31, 1, 0
        .DB 8, 1, 32, 47, 6, 0
        .DB 8, 2, 128, 143, 4, 0
        .DB 8, 3, 192, 207, 5, 0
        .DB 0
; The last: the cycling stopped
:QUITLIST
        .DB 8, 0, 0, 1, 0, 0
        .DB 8, 1, 0, 1, 0, 0
        .DB 8, 2, 0, 1, 0, 0
        .DB 8, 3, 0, 1, 0, 0
        .DB 0
;
; PALETTE: blocks of the first entry, the count, then their red, green, blue; a count of 0 ends it
:PALETTE
; 16-31: the waterfall (range 0), deep blue to white and back, twice
        .DB 16, 16
        .DB $06, $12, $3C
        .DB $0A, $1E, $5A
        .DB $1E, $50, $A0
        .DB $5A, $A0, $E1
        .DB $DC, $F0, $FF
        .DB $5A, $A0, $E1
        .DB $1E, $50, $A0
        .DB $0A, $1E, $5A
        .DB $06, $12, $3C
        .DB $1E, $50, $A0
        .DB $5A, $A0, $E1
        .DB $1E, $50, $A0
        .DB $0A, $1E, $5A
        .DB $06, $12, $3C
        .DB $0A, $1E, $5A
        .DB $1E, $50, $A0
; 32-47: the lake (range 1), dark blues, one highlight
        .DB 32, 16
        .DB $06, $0A, $20
        .DB $0A, $10, $2C
        .DB $0E, $16, $38
        .DB $12, $1E, $46
        .DB $0E, $16, $38
        .DB $0A, $10, $2C
        .DB $06, $0A, $20
        .DB $0A, $10, $2C
        .DB $0E, $16, $38
        .DB $12, $1E, $46
        .DB $26, $3A, $6A
        .DB $56, $72, $A4
        .DB $26, $3A, $6A
        .DB $12, $1E, $46
        .DB $0E, $16, $38
        .DB $0A, $10, $2C
; 48-60: the sky's bands, night blue to purple at the horizon
        .DB 48, 13
        .DB $04, $04, $16
        .DB $07, $06, $1D
        .DB $0A, $08, $23
        .DB $0D, $0A, $2A
        .DB $10, $0C, $30
        .DB $17, $0F, $37
        .DB $1E, $11, $3D
        .DB $25, $14, $44
        .DB $2C, $16, $4A
        .DB $38, $1B, $4E
        .DB $44, $1F, $51
        .DB $50, $24, $55
        .DB $5C, $28, $58
; 61 the moon, 62 the volcano, 63 the hills, 64-65 the rock, 66 the grass, 67 the moon on the
; water, 68 the moon's seas
        .DB 61, 8
        .DB $F0, $EC, $C8
        .DB $1A, $0E, $1C
        .DB $30, $26, $50
        .DB $1A, $18, $22
        .DB $34, $2E, $3A
        .DB $1C, $38, $24
        .DB $C8, $C4, $A0
        .DB $C8, $C2, $A4
; 128-143: the lava (range 2), dark red to yellow-white and back
        .DB 128, 16
        .DB $3C, $00, $00
        .DB $6E, $0A, $00
        .DB $A0, $14, $00
        .DB $C8, $37, $00
        .DB $F0, $5A, $00
        .DB $F8, $91, $14
        .DB $FF, $C8, $28
        .DB $FF, $E1, $6E
        .DB $FF, $FA, $B4
        .DB $FF, $E1, $6E
        .DB $FF, $C8, $28
        .DB $F8, $91, $14
        .DB $F0, $5A, $00
        .DB $C8, $37, $00
        .DB $A0, $14, $00
        .DB $6E, $0A, $00
; 192-207: the stars (range 3), dim, a flash to white
        .DB 192, 16
        .DB $50, $50, $70
        .DB $50, $50, $70
        .DB $50, $50, $70
        .DB $50, $50, $70
        .DB $50, $50, $70
        .DB $50, $50, $70
        .DB $50, $50, $70
        .DB $50, $50, $70
        .DB $50, $50, $70
        .DB $50, $50, $70
        .DB $68, $68, $88
        .DB $90, $90, $B0
        .DB $FF, $FF, $FF
        .DB $90, $90, $B0
        .DB $68, $68, $88
        .DB $50, $50, $70
        .DB 0, 0
.
