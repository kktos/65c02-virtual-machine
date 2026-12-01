asm $6000
; Video card example: hardware sprites and their collisions (see docs/VIDEOCARD.md), the video
; tests' COLLISIONS in 6502: 8 balls (sprites 0-7) bouncing across blocks of the bitmap.
; At each VBL the 6502 reads the collision masks, lights their bits in the panel at the top
; (SPR: a ball hit another, BMP: it hit the bitmap), moves the balls and recolours the ones hit
; (white: a ball, red: the bitmap), then sends one list: the panel's FILLs and the sprites' table.
;
; Drop this file on the emulator or paste it in the debugger console (it assembles at $6000
; with the mini-assembler), then 6000G in the console, CALL 24576 from BASIC or 6000G from
; the Monitor. A key stops it: the sprites hidden, the //e's modes back.
; It finds the card's slot (its ROM's ID bytes); without one, it beeps and returns.
; It assumes the card's default palette (a reset keeps the palette).
;
; Mini-assembler: comments on lines of their own, labels local (":") so none is saved
; as a symbol, and no < / > operators (&$FF, /256).
;
; Registers, at $C080 + slot * $10 + offset: X holds slot * $10
:MODE     EQU $C080
:VBL      EQU $C087
:CMD_LO   EQU $C08A
:CMD_HI   EQU $C08B
:GO       EQU $C08C
:COLL_IX  EQU $C08D
:COLL_DAT EQU $C08E
; INTCXROM: read (bit 7 set: the //e's internal ROM at $C100-$CFFF), off, on
:RDCXROM  EQU $C015
:SLOTCX   EQU $C006
:INTCX    EQU $C007
; The keyboard, its strobe
:KBD      EQU $C000
:KBDSTRB  EQU $C010
;
; The balls: 16x16, in [0, XMAX] across, [YMIN, YMAX] down (below the panel)
:XMAX     EQU 304
:YMIN     EQU 28
:YMAX     EQU 184
; Their images, off screen at VRAM (16 * n, 200): 0-7 the balls', 8 one hitting a ball,
; 9 one hitting the bitmap
:IMG_Y    EQU 200
:HIT_SPR  EQU 128
:HIT_BMP  EQU 144
; Colours: the default palette's IIgs ones (0-15), red the colour cube's (5, 0, 0)
:GREY     EQU 5
:WHITE    EQU 15
:RED      EQU 212
;
; The text's line: 31 glyphs of 8x8 side by side, a row every 31 bytes
:LINE     EQU $6800
:LEN      EQU 31
; 384 bytes of 0: a table hiding the 32 sprites
:ZEROS    EQU $6900
; The sprites' table (8 entries of 12 bytes), then the balls' speeds, signed: DX, DY
:TABLE    EQU $6A80
:DX       EQU $6AE0
:DY       EQU $6AE8
; Variables: slot * $10, the masks read, a ball's id and its bit
:SLOT16   EQU $6AF0
:HITS     EQU $6AF1
:HITB     EQU $6AF2
:ID       EQU $6AF3
:BIT      EQU $6AF4
; Zero page: a pointer, a counter
:PTR      EQU $06
:CNT      EQU $08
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
        JSR :DRAWTEXT
        JSR :INIT
        LDX :SLOT16
        ; 320x200x8, the screen set up by the first list
        LDA #1
        STA :MODE,X
        LDA #:SETUP&$FF
        LDY #:SETUP/256
        JSR :RUN
        ; A bad command: a beep
        LDA :GO,X
        AND #$40
        BEQ :SETUPOK
        JMP $FF3A
:SETUPOK
        ; The masks cleared: reading their 8 bytes
        LDA #0
        STA :COLL_IX,X
        LDY #8
:CLRMASK
        LDA :COLL_DAT,X
        DEY
        BNE :CLRMASK
;
; A frame: wait for the VBL's start (its interrupt pending, enabled or not); a key stops
:FRAME  LDA :KBD
        BMI :QUIT
        LDA :VBL,X
        BPL :FRAME
        ; Cleared, the interrupt kept off
        LDA #$80
        STA :VBL,X
        ; The masks of the frame just shown: byte 0 sprites 0-7 with a sprite, byte 4 with
        ; the bitmap (each cleared as read)
        LDA #0
        STA :COLL_IX,X
        LDA :COLL_DAT,X
        STA :HITS
        LDA #4
        STA :COLL_IX,X
        LDA :COLL_DAT,X
        STA :HITB
        JSR :PANEL
        JSR :MOVE
        ; The panel and the sprites, in one list
        LDA #:FRAMELIST&$FF
        LDY #:FRAMELIST/256
        JSR :RUN
        JMP :FRAME
;
; A key: the strobe cleared, the sprites hidden, the //e's modes back
:QUIT   STA :KBDSTRB
        LDA #:QUITLIST&$FF
        LDY #:QUITLIST/256
        JSR :RUN
        LDA #0
        STA :MODE,X
        RTS
;
; Runs the list at YA: X slot * $10
:RUN    STA :CMD_LO,X
        TYA
        STA :CMD_HI,X
        STA :GO,X
        RTS
;
; The panel: for each ball, its two boxes' FILL colours, white / red if its bit is set,
; grey if not. In FRAMELIST: a FILL every 10 bytes, its colour at 9
:PANEL  LDA #1
        STA :BIT
        LDY #9
:PBOX   LDA :BIT
        AND :HITS
        BEQ :PSGREY
        LDA #:WHITE
        BNE :PSSET
:PSGREY LDA #:GREY
:PSSET  STA :FRAMELIST,Y
        LDA :BIT
        AND :HITB
        BEQ :PBGREY
        LDA #:RED
        BNE :PBSET
:PBGREY LDA #:GREY
:PBSET  STA :FRAMELIST+80,Y
        TYA
        CLC
        ADC #10
        TAY
        ASL :BIT
        BCC :PBOX
        RTS
;
; The balls moved, turned back at the edges, their images chosen. X the entry (id * 12), Y the id
:MOVE   LDA #1
        STA :BIT
        LDA #0
        STA :ID
        TAX
:BALL   LDY :ID
        ; x += DX: 16 bits, DX extended to them
        LDA :DX,Y
        CLC
        ADC :TABLE,X
        STA :TABLE,X
        LDA :DX,Y
        BMI :XNEG
        LDA #0
        BEQ :XADD
:XNEG   LDA #$FF
:XADD   ADC :TABLE+1,X
        STA :TABLE+1,X
        ; Negative: back to 0. Over XMAX (its high byte 1 and its low byte past XMAX's): to XMAX
        BMI :XLOW
        BEQ :XOK
        LDA :TABLE,X
        CMP #:XMAX-255
        BCC :XOK
        LDA #:XMAX-256
        STA :TABLE,X
        BCS :XTURN
:XLOW   LDA #0
        STA :TABLE,X
        STA :TABLE+1,X
        ; DX = -DX
:XTURN  LDA #0
        SEC
        SBC :DX,Y
        STA :DX,Y
:XOK
        ; y += DY: 8 bits, kept in [YMIN, YMAX]
        LDA :DY,Y
        CLC
        ADC :TABLE+2,X
        CMP #:YMIN
        BCC :YLOW
        CMP #:YMAX+1
        BCC :YSET
        LDA #:YMAX
        BNE :YTURN
:YLOW   LDA #:YMIN
        ; DY = -DY
:YTURN  PHA
        LDA #0
        SEC
        SBC :DY,Y
        STA :DY,Y
        PLA
:YSET   STA :TABLE+2,X
        ; Its image's x: hitting a ball, the bitmap, or its own (id * 16)
        LDA :BIT
        AND :HITS
        BEQ :NOTSPR
        LDA #:HIT_SPR
        BNE :SETIMG
:NOTSPR LDA :BIT
        AND :HITB
        BEQ :OWNIMG
        LDA #:HIT_BMP
        BNE :SETIMG
:OWNIMG TYA
        ASL
        ASL
        ASL
        ASL
:SETIMG STA :TABLE+4,X
        ; The next entry
        TXA
        CLC
        ADC #12
        TAX
        INC :ID
        ASL :BIT
        ; The 8th done: its bit shifted out. The loop too long for a branch back
        BCS :MOVED
        JMP :BALL
:MOVED  LDX :SLOT16
        RTS
;
; The tables: ZEROS cleared (its 384 bytes only: the table and the variables follow), the
; balls' entries and speeds from their initial ones
:INIT   LDA #0
        TAY
:CLR    STA :ZEROS,Y
        CPY #128
        BCS :CLRNEXT
        STA :ZEROS+256,Y
:CLRNEXT
        INY
        BNE :CLR
        LDY #111
:COPY   LDA :BALLS,Y
        STA :TABLE,Y
        DEY
        BPL :COPY
        RTS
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
; The text's bitmap at LINE: glyph n's 8 rows at LINE+n, LINE+n+LEN... LINE+n+7*LEN
:DRAWTEXT
        LDA #0
        STA :CNT
:CHAR   LDY :CNT
        LDA :TEXT,Y
        ; Its glyph: its index in CHARS (one not there: 0, the space)
        LDX #14
:FIND   CMP :CHARS,X
        BEQ :FOUND
        DEX
        BNE :FIND
:FOUND  TXA
        ASL
        ASL
        ASL
        TAX
        ; PTR = LINE + n
        TYA
        CLC
        ADC #:LINE&$FF
        STA :PTR
        LDA #:LINE/256
        ADC #0
        STA :PTR+1
        ; Its 8 rows, a row every LEN bytes
        LDY #0
:GROW   LDA :FONT,X
        STA (:PTR),Y
        INX
        TYA
        CLC
        ADC #:LEN
        TAY
        CPY #:LEN*8
        BCC :GROW
        INC :CNT
        LDA :CNT
        CMP #:LEN
        BCC :CHAR
        RTS
;
; The first list: the VRAM cleared, the display start at 0, 0, the palette's cycling stopped,
; the sprites hidden (what a program before left); the texts, the balls' images, the blocks
; FILL: the VRAM, its 409 rows, black
:SETUP  .DB 1
        .DW 0, 0, 320, 409
        .DB 0
; DISPLAY: 0, 0
        .DB 7
        .DW 0, 0
; CYCLE: its 4 ranges stopped (0 frames a step)
        .DB 8, 0, 0, 1, 0, 0
        .DB 8, 1, 0, 1, 0, 0
        .DB 8, 2, 0, 1, 0, 0
        .DB 8, 3, 0, 1, 0, 0
; SPRITES: the 32 hidden
        .DB 9, 0, 32
        .DW :ZEROS
; EXPAND: the texts, from the line (TRANSPARENT): "SPR", "BMP" light grey (10) left of the
; panel, "COLLISIONS," and "A BIT A SPRITE" white right of it
        .DB 5
        .DW 4, 4, 24, 8, :LINE, :LEN
        .DB 10, 0, $80
        .DB 5
        .DW 4, 14, 24, 8, :LINE+3, :LEN
        .DB 10, 0, $80
        .DB 5
        .DW 144, 4, 88, 8, :LINE+6, :LEN
        .DB :WHITE, 0, $80
        .DB 5
        .DW 144, 14, 112, 8, :LINE+17, :LEN
        .DB :WHITE, 0, $80
; FILL: a grey line under the panel
        .DB 1
        .DW 0, 25, 320, 1
        .DB :GREY
; EXPAND: the balls' images, the disc in a colour on black (opaque), side by side off screen:
; orange, light green, light blue, yellow, pink, aquamarine, purple, light grey; white, red
        .DB 5
        .DW 0, :IMG_Y, 16, 16, :DISC, 2
        .DB 9, 0, 0
        .DB 5
        .DW 16, :IMG_Y, 16, 16, :DISC, 2
        .DB 12, 0, 0
        .DB 5
        .DW 32, :IMG_Y, 16, 16, :DISC, 2
        .DB 7, 0, 0
        .DB 5
        .DW 48, :IMG_Y, 16, 16, :DISC, 2
        .DB 13, 0, 0
        .DB 5
        .DW 64, :IMG_Y, 16, 16, :DISC, 2
        .DB 11, 0, 0
        .DB 5
        .DW 80, :IMG_Y, 16, 16, :DISC, 2
        .DB 14, 0, 0
        .DB 5
        .DW 96, :IMG_Y, 16, 16, :DISC, 2
        .DB 3, 0, 0
        .DB 5
        .DW 112, :IMG_Y, 16, 16, :DISC, 2
        .DB 10, 0, 0
        .DB 5
        .DW :HIT_SPR, :IMG_Y, 16, 16, :DISC, 2
        .DB :WHITE, 0, 0
        .DB 5
        .DW :HIT_BMP, :IMG_Y, 16, 16, :DISC, 2
        .DB :RED, 0, 0
; FILL: the blocks, dark green, brown, dark blue
        .DB 1
        .DW 56, 70, 48, 32
        .DB 4
        .DB 1
        .DW 200, 110, 56, 24
        .DB 8
        .DB 1
        .DW 120, 160, 40, 40
        .DB 2
; END
        .DB 0
;
; The list of each frame: the panel's boxes, a FILL each (opcode, x, y, w, h low byte first,
; the colour PANEL sets): SPR at y 4, BMP at y 14, ball n's at x 40 + 12n, 10x8. Then the sprites
:FRAMELIST
        .DB 1, 40,0, 4,0, 10,0, 8,0, 5
        .DB 1, 52,0, 4,0, 10,0, 8,0, 5
        .DB 1, 64,0, 4,0, 10,0, 8,0, 5
        .DB 1, 76,0, 4,0, 10,0, 8,0, 5
        .DB 1, 88,0, 4,0, 10,0, 8,0, 5
        .DB 1, 100,0, 4,0, 10,0, 8,0, 5
        .DB 1, 112,0, 4,0, 10,0, 8,0, 5
        .DB 1, 124,0, 4,0, 10,0, 8,0, 5
        .DB 1, 40,0, 14,0, 10,0, 8,0, 5
        .DB 1, 52,0, 14,0, 10,0, 8,0, 5
        .DB 1, 64,0, 14,0, 10,0, 8,0, 5
        .DB 1, 76,0, 14,0, 10,0, 8,0, 5
        .DB 1, 88,0, 14,0, 10,0, 8,0, 5
        .DB 1, 100,0, 14,0, 10,0, 8,0, 5
        .DB 1, 112,0, 14,0, 10,0, 8,0, 5
        .DB 1, 124,0, 14,0, 10,0, 8,0, 5
; SPRITES: 0-7, the balls, shown from the next VBL
        .DB 9, 0, 8
        .DW :TABLE
; END
        .DB 0
;
; The last list: the 32 sprites hidden
:QUITLIST
        .DB 9, 0, 32
        .DW :ZEROS
        .DB 0
;
; The balls' initial entries, copied to TABLE: x, y, the image's x, y (VRAM), 16x16,
; key colour 0 (black around the disc), VISIBLE
:BALLS  .DW 12, 28, 0, :IMG_Y
        .DB 16, 16, 0, $80
        .DW 49, 69, 16, :IMG_Y
        .DB 16, 16, 0, $80
        .DW 86, 110, 32, :IMG_Y
        .DB 16, 16, 0, $80
        .DW 123, 151, 48, :IMG_Y
        .DB 16, 16, 0, $80
        .DW 160, 36, 64, :IMG_Y
        .DB 16, 16, 0, $80
        .DW 197, 77, 80, :IMG_Y
        .DB 16, 16, 0, $80
        .DW 234, 118, 96, :IMG_Y
        .DB 16, 16, 0, $80
        .DW 271, 159, 112, :IMG_Y
        .DB 16, 16, 0, $80
; Then their speeds, copied to DX and DY: 1 -2 3 -1 2 -3 1 -2 across, 2 1 -2 -1 2 1 -2 -1 down
        .DB $01,$FE,$03,$FF,$02,$FD,$01,$FE
        .DB $02,$01,$FE,$FF,$02,$01,$FE,$FF
;
; The ball, a disc 16 dots wide: 1bpp, 2 bytes a row, bit 7 the left dot
:DISC   .DB $07,$E0,$1F,$F8,$3F,$FC,$7F,$FE,$7F,$FE,$FF,$FF,$FF,$FF,$FF,$FF
        .DB $FF,$FF,$FF,$FF,$FF,$FF,$7F,$FE,$7F,$FE,$3F,$FC,$1F,$F8,$07,$E0
;
:TEXT   .STR "SPRBMPCOLLISIONS,A BIT A SPRITE"
:CHARS  .STR " SPRBMCOLIN,ATE"
; The glyphs, in CHARS' order: the card's font (video.card.font.ts), bit 7 the left dot
:FONT   .DB $00,$00,$00,$00,$00,$00,$00,$00
        .DB $38,$44,$40,$38,$04,$44,$38,$00
        .DB $78,$44,$44,$78,$40,$40,$40,$00
        .DB $78,$44,$44,$78,$50,$48,$44,$00
        .DB $78,$44,$44,$78,$44,$44,$78,$00
        .DB $44,$6C,$54,$54,$44,$44,$44,$00
        .DB $38,$44,$40,$40,$40,$44,$38,$00
        .DB $38,$44,$44,$44,$44,$44,$38,$00
        .DB $40,$40,$40,$40,$40,$40,$7C,$00
        .DB $38,$10,$10,$10,$10,$10,$38,$00
        .DB $44,$44,$64,$54,$4C,$44,$44,$00
        .DB $00,$00,$00,$00,$10,$10,$20,$00
        .DB $10,$28,$44,$44,$7C,$44,$44,$00
        .DB $7C,$10,$10,$10,$10,$10,$10,$00
        .DB $7C,$40,$40,$78,$40,$40,$7C,$00
.
