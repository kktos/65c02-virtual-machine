asm $4000
; Video card example: a character walking, a hardware sprite animated (see docs/apple2/VIDEOCARD.md).
; Its frames, 21x33, in one sheet: 0 standing, 1-8 the walk's 8 poses (contact, down, passing,
; up, for each leg). UPLOADed once, off screen at VRAM (0, 200): the 6502 animates it by changing
; the entry's image (its x in VRAM, 21 * frame) every few VBLs, turns it by FLIP_H (one sheet for
; both ways), and draws it BEHIND the bitmap: it walks behind a tree and a rock (their pixels not
; of colour 0), the sky where it walks being colour 0.
;
; The pictures are ASCII art, a byte a pixel as UPLOAD takes it: the palette entries of their
; letters and digits are set to their colours ('S' $53 skin, '1' $31 a green...), '.' ($2E) is the
; sprite's key colour and COPY's transparent one, the tree and the rock COPYed on the bitmap.
; The walker is drawn by a script (its legs by a 2-bone IK); the tree and the rock are reduced from
; free clip-art boards (7 and 6 colours).
;
; Hold <- or -> to walk; released, it stands. Esc stops it: the sprite hidden, the //e's modes back.
; Drop this file on the emulator or paste it in the debugger console (it assembles at $4000
; with the mini-assembler, up to about $7800: hi-res page 2 and above, free while the card shows
; its own screen), then 4000G in the console, CALL 16384 from BASIC or 4000G from the Monitor.
; It finds the card's slot (its ROM's ID bytes); without one, it beeps and returns.
;
; Mini-assembler: comments on lines of their own, labels local (":") so none is saved
; as a symbol.
;
; Registers, at $C080 + slot * $10 + offset: X holds slot * $10
:MODE     EQU $C080
:VBL      EQU $C087
:PAL_IX   EQU $C088
:PAL_DAT  EQU $C089
:CMD_LO   EQU $C08A
:CMD_HI   EQU $C08B
:GO       EQU $C08C
; INTCXROM: read (bit 7 set: the //e's internal ROM at $C100-$CFFF), off, on
:RDCXROM  EQU $C015
:SLOTCX   EQU $C006
:INTCX    EQU $C007
; The keyboard: the last key (bit 7 a new one); AKD, bit 7 a key held down (read, the strobe cleared)
:KBD      EQU $C000
:AKD      EQU $C010
:LEFT     EQU $88
:RIGHT    EQU $95
:ESC      EQU $9B
;
; The sheet's frames: 21x33 at VRAM (21 * n, IMG_Y); the tree and the rock off screen below it
:IMG_Y    EQU 200
:TREE_Y   EQU 240
:ROCK_X   EQU 90
; The character: x in [0, XMAX], its feet on the grass (y 176)
:XMAX     EQU 299
:FEET     EQU 143
; VBLs a pose: walking a pixel a VBL, a foot on the ground moves back 11 pixels in 4 poses
:PACE     EQU 3
; Flags: VISIBLE, BEHIND, FLIP_H
:FACE_R   EQU $C0
:FACE_L   EQU $C1
; The palette's entries COLOURS sets
:NCOLOURS EQU 35
;
; The sprite's entry (12 bytes), the variables, 384 bytes of 0 (a table hiding sprites 0-31 (the only ones used))
:TABLE    EQU $7C00
:SLOT16   EQU $7C10
:POSE     EQU $7C11
:TICKS    EQU $7C12
:ZEROS    EQU $7D00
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
        TAX
        JSR :INIT
        ; 320x200x8, the screen set up by the first list
        LDA #1
        STA :MODE,X
        LDA #<:SETUP
        LDY #>:SETUP
        JSR :RUN
        ; A bad command: a beep
        LDA :GO,X
        AND #$40
        BEQ :FRAME
        JMP $FF3A
;
; A frame: wait for the VBL's start (its interrupt pending, enabled or not), the keys read, the
; character moved and its frame chosen, its entry sent (shown from the next VBL)
:FRAME  LDA :VBL,X
        BPL :FRAME
        ; Cleared, the interrupt kept off
        LDA #$80
        STA :VBL,X
        JSR :WALK
        BCS :QUIT
        LDA #<:FRAMELIST
        LDY #>:FRAMELIST
        JSR :RUN
        JMP :FRAME
;
; Esc: the sprite hidden, colour 0 black again, the //e's modes back
:QUIT   LDA #<:QUITLIST
        LDY #>:QUITLIST
        JSR :RUN
        LDA #0
        STA :PAL_IX,X
        STA :PAL_DAT,X
        STA :PAL_DAT,X
        STA :PAL_DAT,X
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
; The keys: Esc (a new key), carry set. <- or -> held: a pixel that way, facing it, the pose the
; next every PACE VBLs. Nothing held, or at the screen's edge: the standing frame
:WALK   LDA :KBD
        BPL :HELD
        CMP #:ESC
        BNE :HELD
        BIT :AKD
        SEC
        RTS
:HELD   BIT :AKD
        BPL :STAND
        ORA #$80
        CMP #:LEFT
        BEQ :GOLEFT
        CMP #:RIGHT
        BEQ :GORIGHT
;
; Standing: frame 0; walking again starts from the first pose
:STAND  LDA #0
        STA :POSE
        STA :TABLE+4
        LDA #:PACE
        STA :TICKS
        CLC
        RTS
;
:GOLEFT LDA #:FACE_L
        STA :TABLE+11
        ; x - 1, at 0 it stands
        LDA :TABLE
        ORA :TABLE+1
        BEQ :STAND
        LDA :TABLE
        BNE :DECLO
        DEC :TABLE+1
:DECLO  DEC :TABLE
        JMP :ANIM
;
:GORIGHT
        LDA #:FACE_R
        STA :TABLE+11
        ; x + 1, at XMAX it stands (high byte 1 and low byte XMAX's)
        LDA :TABLE+1
        BEQ :INCX
        LDA :TABLE
        CMP #:XMAX-256
        BCS :STAND
:INCX   INC :TABLE
        BNE :ANIM
        INC :TABLE+1
;
; The pose (0-7) the next one every PACE VBLs; the image's x in VRAM, frame 1 + pose's
:ANIM   DEC :TICKS
        BNE :SHOW
        LDA #:PACE
        STA :TICKS
        LDA :POSE
        CLC
        ADC #1
        AND #7
        STA :POSE
:SHOW   LDY :POSE
        LDA :POSEX,Y
        STA :TABLE+4
        CLC
        RTS
; The poses' frames' x in VRAM: 21 * (1 + pose)
:POSEX  .DB 21, 42, 63, 84, 105, 126, 147, 168
;
; The tables: ZEROS cleared, the entry from ENTRY, standing; the palette's entries from COLOURS
:INIT   LDA #0
        TAY
:CLR    STA :ZEROS,Y
        STA :ZEROS+256,Y
        INY
        BNE :CLR
        STA :POSE
        LDA #:PACE
        STA :TICKS
        LDY #11
:COPY   LDA :ENTRY,Y
        STA :TABLE,Y
        DEY
        BPL :COPY
        ; An entry, its index then red, green, blue
        LDY #0
:PAL    LDA :COLOURS,Y
        STA :PAL_IX,X
        LDA :COLOURS+1,Y
        STA :PAL_DAT,X
        LDA :COLOURS+2,Y
        STA :PAL_DAT,X
        LDA :COLOURS+3,Y
        STA :PAL_DAT,X
        INY
        INY
        INY
        INY
        CPY #:NCOLOURS*4
        BCC :PAL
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
; The first list: the display start at 0, 0, the palette's cycling stopped, the sprites hidden
; (what a program before left); the sheet, the tree and the rock off screen; the sky, the ground,
; the tree and the rock on the bitmap
; DISPLAY: 0, 0
:SETUP  .DB 7
        .DW 0, 0
; CYCLE: its 4 ranges stopped (0 frames a step)
        .DB 8, 0, 0, 1, 0, 0
        .DB 8, 1, 0, 1, 0, 0
        .DB 8, 2, 0, 1, 0, 0
        .DB 8, 3, 0, 1, 0, 0
; SPRITES: 0-31 hidden
        .DB 9, 0, 32
        .DW :ZEROS
; UPLOAD: the sheet, its three blocks of three frames side by side (189x33)
        .DB 6
        .DW 0, :IMG_Y, 63, 33, :WALKER0, 63
        .DB 6
        .DW 63, :IMG_Y, 63, 33, :WALKER1, 63
        .DB 6
        .DW 126, :IMG_Y, 63, 33, :WALKER2, 63
; UPLOAD: the tree (79x80), the rock (35x24)
        .DB 6
        .DW 0, :TREE_Y, 79, 80, :TREE, 79
        .DB 6
        .DW :ROCK_X, :TREE_Y, 35, 24, :ROCK, 35
; FILL: the sky, 6 bands lighter down to colour 0 (where the character walks), from row 120
        .DB 1
        .DW 0, 0, 320, 20
        .DB $F0
        .DB 1
        .DW 0, 20, 320, 20
        .DB $F1
        .DB 1
        .DW 0, 40, 320, 20
        .DB $F2
        .DB 1
        .DW 0, 60, 320, 20
        .DB $F3
        .DB 1
        .DW 0, 80, 320, 20
        .DB $F4
        .DB 1
        .DW 0, 100, 320, 20
        .DB $F5
        .DB 1
        .DW 0, 120, 320, 56
        .DB 0
; FILL: the ground, grass (a light row, then darker) and earth
        .DB 1
        .DW 0, 176, 320, 1
        .DB $F6
        .DB 1
        .DW 0, 177, 320, 3
        .DB $F7
        .DB 1
        .DW 0, 180, 320, 20
        .DB $F8
; COPY + TRANSPARENT ('.'): the tree, the rock, on the grass
        .DB 4
        .DW 200, 97, 79, 80, 0, :TREE_Y
        .DB $80, $2E
        .DB 4
        .DW 76, 154, 35, 24, :ROCK_X, :TREE_Y
        .DB $80, $2E
; END
        .DB 0
;
; The list of each frame: the character's entry, shown from the next VBL
:FRAMELIST
        .DB 9, 0, 1
        .DW :TABLE
        .DB 0
;
; The last list: the sprite hidden
:QUITLIST
        .DB 9, 0, 1
        .DW :ZEROS
        .DB 0
;
; The character's entry, copied to TABLE: x, y, the image's x, y (VRAM: frame 0), 21x33,
; key colour '.', facing right
:ENTRY  .DW 24, :FEET, 0, :IMG_Y
        .DB 21, 33, $2E, :FACE_R
;
; The palette's entries (NCOLOURS): an index, then red, green, blue. Colour 0 and the sky's bands,
; the grass and the earth; the walker's letters: K outline, H h hair, S s skin, R the front arm,
; Q the shirt, r the back arm, B b trousers (the front, the back leg), W w shoes; the tree's 1-7;
; the rock's a, c-g
:COLOURS
        .DB $00, 112, 170, 238
        .DB $F0, 76, 126, 214
        .DB $F1, 82, 133, 218
        .DB $F2, 88, 141, 222
        .DB $F3, 94, 148, 226
        .DB $F4, 100, 155, 230
        .DB $F5, 106, 162, 234
        .DB $F6, 126, 192, 76
        .DB $F7, 84, 148, 52
        .DB $F8, 116, 82, 50
        .DB $4B, 28, 20, 26
        .DB $48, 128, 72, 32
        .DB $68, 86, 46, 20
        .DB $53, 246, 196, 150
        .DB $73, 206, 146, 106
        .DB $52, 244, 96, 72
        .DB $51, 168, 36, 40
        .DB $72, 150, 34, 38
        .DB $42, 66, 98, 196
        .DB $62, 40, 58, 130
        .DB $57, 96, 58, 30
        .DB $77, 62, 36, 20
        .DB $31, 44, 67, 38
        .DB $32, 132, 142, 116
        .DB $33, 82, 122, 67
        .DB $34, 57, 89, 50
        .DB $35, 74, 114, 60
        .DB $36, 99, 149, 83
        .DB $37, 96, 65, 46
        .DB $61, 69, 63, 48
        .DB $63, 104, 96, 76
        .DB $64, 151, 140, 112
        .DB $65, 49, 44, 30
        .DB $66, 189, 195, 98
        .DB $67, 126, 118, 90
; The walker: 9 frames of 21x33, three blocks of three side by side (63 bytes a row)
:WALKER0
; standing, walking 0 (contact), 1
        .STR ".......KKKK......................................KKKK.........."
        .STR "......KHHHHK................KKKK................KHHHHK........."
        .STR ".....KHHHHHHK..............KHHHHK..............KHHHHHHK........"
        .STR "....KHHHHHSSSK............KHHHHHHK............KHHHHHSSSK......."
        .STR "....KHHHhSSKSK...........KHHHHHSSSK...........KHHHhSSKSK......."
        .STR "....KHhhSSSSSSK..........KHHHhSSKSK...........KHhhSSSSSSK......"
        .STR ".....KhSSSSSsK...........KHhhSSSSSSK...........KhSSSSSsK......."
        .STR "......KsSSSsK.............KhSSSSSsK.............KsSSSsK........"
        .STR ".......KsSsK...............KsSSSsK...............KsSsK........."
        .STR "......KQQQQQK...............KsSsK...............KQQQQQK........"
        .STR ".....KQQQRQQQK.............KQQQQQK.............KQQQRQQQK......."
        .STR ".....KQQRRRQQK............KQQQRQQQK............KQQRRRQQK......."
        .STR ".....KQQRRRQQK............KQQRRRQQK............KQQRRRQQK......."
        .STR ".....KQQRRRQQK............KQRRRRQQK............KQRRRQQQK......."
        .STR ".....KQQRRRQQK............KQRRRQQQK............KQRRRQQQK......."
        .STR ".....KQQRRRQQK............KRRRRQQQK............KRRRRQQQK......."
        .STR ".....KBBRRRBBK............KRRRQQQQK............KRRRBBBBK......."
        .STR ".....KBBRRRBBK...........KRRRRBBBBrK...........KRRRBBBBK......."
        .STR "......KbRRRBK............KRRRBBBBBrK..........KRRRKBBBBrK......"
        .STR "......KbRRRBBK..........KRRRbKBBBBrrK.........KRSRbKBBBrK......"
        .STR "......KbSRRBBK..........KRSRbbKBBBBrK.........KSSSbKBBBBK......"
        .STR ".......KSKSBBBK.........KSSSbbbKBBBBK..........KSKbbKBBBK......"
        .STR ".......KSbKBBBK..........KSbbbK.KBBBK...........KKbbKBBBBK....."
        .STR ".......KbbKBBBK...........KbbbK..KBBBK...........KbbbKBBBK....."
        .STR ".......KbbKBBBK...........KbbbK...KBBBK..........KbbbKBBBK....."
        .STR ".......KbbKBBBK...........KbbbK...KBBBK........KKbbbbKBBBK....."
        .STR "......KbbbKBBBK..........KbbbK....KBBBK.......KbbbbbKKBBBK....."
        .STR "......KbbbKBBBK.........KbbbbK....KBBBK......KbbbbbK.KBBBK....."
        .STR "......KbbKBBBBK........KbbbbK.....KBBBK.....KwwwwKK..KBBBK....."
        .STR ".....KbbbKBBBK........KbbbbK......KBBBKK....KwwwwwK..KBBBK....."
        .STR ".....KwwwKWWWWK......KwwwwK.......KBWWWWK....KKKKK...KWWWWK...."
        .STR ".....KwwwKWWWWWK.....KwwwwwK.......KWWWWWK...........KWWWWWK..."
        .STR "......KKKKKKKKK.......KKKKK.........KKKKK.............KKKKK...."
:WALKER1
; walking 2 (passing), 3, 4 (the other contact)
        .STR ".......KKKK.................KKKK..............................."
        .STR "......KHHHHK...............KHHHHK................KKKK.........."
        .STR ".....KHHHHHHK.............KHHHHHHK..............KHHHHK........."
        .STR "....KHHHHHSSSK...........KHHHHHSSSK............KHHHHHHK........"
        .STR "....KHHHhSSKSK...........KHHHhSSKSK...........KHHHHHSSSK......."
        .STR "....KHhhSSSSSSK..........KHhhSSSSSSK..........KHHHhSSKSK......."
        .STR ".....KhSSSSSsK............KhSSSSSsK...........KHhhSSSSSSK......"
        .STR "......KsSSSsK..............KsSSSsK.............KhSSSSSsK......."
        .STR ".......KsSsK................KsSsK...............KsSSSsK........"
        .STR "......KQQQQQK..............KQQQQQK...............KsSsK........."
        .STR ".....KQQQRQQQK............KQQQRQQQK.............KQQQQQK........"
        .STR ".....KQQRRRQQK............KQQRRRQQK............KQQQRQQQK......."
        .STR ".....KQQRRRQQK............KQQRRRQQK............KQQRRRQQK......."
        .STR ".....KQQRRRQQK............KQQRRRRQK............KQQRRRQQK......."
        .STR ".....KQQRRRQQK............KQQQRRRQK............KQQQRRRQK......."
        .STR ".....KQQRRRQQK............KQQQRRRQK............KQQQRRRQK......."
        .STR ".....KBBRRRBBK............KBBBRRRBK............KQQQRRRRK......."
        .STR ".....KBBRRRBBK............KBBBRRRRK............KBBBBRRRK......."
        .STR "......KbRRRBK.............KrbKBRRRK...........KrBBBBRRRRK......"
        .STR ".......KRRRBBK............KrsKBRSRK...........KrrbKBBRRRK......"
        .STR ".......KSRRBBK............KsssBSSSbK..........KrsrKBBRSRK......"
        .STR ".......KSKSBBKK............KsKBBSKbbK.........KsssKBBSSSK......"
        .STR ".......KSKBBBBKK............KKBBBKbbbK.........KsKBBBKSK......."
        .STR "........K.KBBBK..............KBBBKbbK...........KKBBBKbbK......"
        .STR ".........KKBBBK..............KBBBBKbK............KBBBKbbbK....."
        .STR "........KbKBBBK..............KBBBKbbK............KBBBKbbbK....."
        .STR ".......KbKBBBK..............KBBBBKbK............KBBBKKbbbK....."
        .STR "......KwwKBBBK..............KBBBKbbK...........KBBBBKKbbbK....."
        .STR "......KwwKBBBK.............KBBBBKwwwK.........KBBBBK.KbbbK....."
        .STR ".......KKBBBK..............KBBBKKwwwwK.......KBBBBK..KbbbKK...."
        .STR "........KWWWWK............KWWWWKKKKKK.......KWWWWK...KbwwwwK..."
        .STR "........KWWWWWK...........KWWWWWK...........KWWWWWK...KwwwwwK.."
        .STR ".........KKKKK.............KKKKK.............KKKKK.....KKKKK..."
:WALKER2
; walking 5, 6 (passing), 7
        .STR ".......KKKK.................KKKK.................KKKK.........."
        .STR "......KHHHHK...............KHHHHK...............KHHHHK........."
        .STR ".....KHHHHHHK.............KHHHHHHK.............KHHHHHHK........"
        .STR "....KHHHHHSSSK...........KHHHHHSSSK...........KHHHHHSSSK......."
        .STR "....KHHHhSSKSK...........KHHHhSSKSK...........KHHHhSSKSK......."
        .STR "....KHhhSSSSSSK..........KHhhSSSSSSK..........KHhhSSSSSSK......"
        .STR ".....KhSSSSSsK............KhSSSSSsK............KhSSSSSsK......."
        .STR "......KsSSSsK..............KsSSSsK..............KsSSSsK........"
        .STR ".......KsSsK................KsSsK................KsSsK........."
        .STR "......KQQQQQK..............KQQQQQK..............KQQQQQK........"
        .STR ".....KQQQRQQQK............KQQQRQQQK............KQQQRQQQK......."
        .STR ".....KQQRRRQQK............KQQRRRQQK............KQQRRRQQK......."
        .STR ".....KQQRRRQQK............KQQRRRQQK............KQQRRRQQK......."
        .STR ".....KQQRRRRQK............KQQRRRQQK............KQRRRQQQK......."
        .STR ".....KQQQRRRQK............KQQRRRQQK............KQRRRQQQK......."
        .STR ".....KQQQRRRQK............KQQRRRQQK............KRRRRQQQK......."
        .STR ".....KBBBRRRBK............KBBRRRBBK............KRRRBBBBK......."
        .STR ".....KBBBRRRRK............KBBRRRBBK............KRRRBBBBK......."
        .STR ".....KrbKBRRRK.............KbRRRBBK...........KRRRKBBBBrK......"
        .STR ".....KrsKBRSRK.............KbRRRBBBK..........KRSRbKBBBBBK....."
        .STR ".....KssbKSSSK..............KSRRBBBBK.........KSSSbbKsBBBBK...."
        .STR "......KsKKBSBK..............KSbSKBBBBK.........KSbbbKKsBBBBK..."
        .STR ".......KKKBBBK..............KSbbbKBBBBK.........KbbbK.KKBBBBK.."
        .STR ".........KBBBK...............KbbbKBBBK..........KbbbK..KBBBK..."
        .STR ".........KBBBBK..............KbbKBBBK...........KbbbbK.KBBBK..."
        .STR ".......KKBBBBK...............KbKBBBK............KbbbK.KBBBBK..."
        .STR "......KBBBBBKK..............KKKBBBK............KbbbbK.KBBBK...."
        .STR ".....KBBBBBKbK..............KKWWWWK............KbbbK..KBBBK...."
        .STR "....KWWWWKKbbK..............KKWWWWWK..........KbbbbK..KWWWWK..."
        .STR "....KWWWWWKbbK.............KbKKKKKK...........KbbbK...KWWWWWK.."
        .STR ".....KKKKKKwwwK............KwwwwK............KwwwwK....KKKKK..."
        .STR ".........KwwwwwK...........KwwwwwK...........KwwwwwK..........."
        .STR "..........KKKKK.............KKKKK.............KKKKK............"
; The tree: 79x80, its colours 1-7
:TREE
        .STR "..................................66666666..36................................."
        .STR ".............................6626666666666226332656............................"
        .STR "...........................6666666666666666636333555..........................."
        .STR ".........................66666666666666666666333355555........................."
        .STR ".......................6666666666666666666666333355555441......................"
        .STR "......................666666666666666666666663333555555544....................."
        .STR ".....................6666666666666666666666663333555555554....................."
        .STR "....................366666666666666336666666355555555555441...................."
        .STR "....................666666636666666355556665555555555555445...................."
        .STR "....................36666533366666635555555555555555554443332.................."
        .STR "..................363366335356655555555555555544444444443333333................"
        .STR ".................333333335555555555555666655544444444444353333335.............."
        .STR "................26633333535553666355666666664563444141414333333333............."
        .STR ".............3666663333553566666666666666666666633541111133333333335..........."
        .STR "............66666666335566666666666666666666666633331111133333333333..........."
        .STR "...........6666666635356666666666666666666666666333311111333333333333.........."
        .STR "...........6666666355566666666666666666666666666333554111333333333333.........."
        .STR "..........66666663555666666666333666366666666666533553111143333333333.........."
        .STR ".........2666665555566666666663333333366666666653333531111143333344335........."
        .STR ".........6666655555566666666663333333333666666653333311111113335444441........."
        .STR ".........6666655555566666666663333333336666666633333331111114444444444........."
        .STR "........666666555555666666666633333333366666633333333551111114444444446........"
        .STR ".......6666666555555666666666633333333333333333333335531111114444444444........"
        .STR "......666666665555566666666666333333333333333333333445541111144444444444......."
        .STR ".....36666666655566666666666663333333333333333333334444441111144444444441......"
        .STR ".....266666666556666666666666633333333333333333333344444441111444444444444....."
        .STR "...3666666666555366666666666663333333333333333333354444444111144444444444445..."
        .STR "..366666653555553566666666666333333333333333333333544444411111144444444444444.."
        .STR ".36666663333355533366666666663333333335433333333351444441111114334444444444444."
        .STR ".36666663333335453366666666333333333554444433333511144441111113333344444444544."
        .STR ".66666665333335143333333333333333354444441111113111111411111113333354444444444."
        .STR "1466666635355335145333333333333333444444111111111111111111111133333344444444441"
        .STR "3466666635555535155333333333334444444441111111111111111111111333333334444444441"
        .STR "4566666633533355513355555553334444441111111111111111111111133333333334444444441"
        .STR "4466663553333355511535333335554444441111111111111111133333333333333334444444441"
        .STR "5445333335555535111114111145554444411111111111111111333333333333335354444444445"
        .STR "4444435355555351111111111115555111111111111111111111333333333333335344444444411"
        .STR "1414444455553541111111111114554111111111111111111111333333333353355444444444111"
        .STR ".11114444445351111111111111111111111111111111115111333333333333354444444111111."
        .STR "..111144444333333111111111111111111111111111111553333333333333354444444411111.."
        .STR "..111144444353353554144111111111111111111111111433333333354555544444444411111.."
        .STR ".11111444445333533333555555111111111111111111111115333335444444444444444111111."
        .STR ".11111444445555553335555555411111111111111111111111433333444444444444444411111."
        .STR ".11111444445535335555555555511111111177771111111111444554444444444444444411111."
        .STR ".41111144444555555555555555411111111177771111111111444444444444444444444411111."
        .STR ".11111114444444444444444544111111111777771111111111111444444444444411444111111."
        .STR "..111111111144444444444444111111111177777711111111111111444444444411111111111.."
        .STR "...11111111111144444444444111111111177777711...111111111114441111111111111115.."
        .STR "...1111111111111111441144411111111.1777777......4111111111111111111111111111..."
        .STR "....1111111111111111111111111411....777777.......11111111111111111111111111...."
        .STR ".....2.1111111111111111111111.......777777.........111111111111111111111......."
        .STR "........1111111111111111117777......777777........1111111111111111111111......."
        .STR ".........11111111111111111777777....277777.......777..41111111111111111........"
        .STR "...........1.4111111111.117777777...777777......77777711....111111............."
        .STR "...............4...111...11...7777777777772...77777711..........1.............."
        .STR "...............................777777777777..7777.............................."
        .STR "................................7777777777777772..............................."
        .STR ".................................7777777777777................................."
        .STR "..................................777777777777................................."
        .STR "..................................77777777777.................................."
        .STR "...................................7777777777.................................."
        .STR "...................................777777777..................................."
        .STR "...................................777777777..................................."
        .STR "...................................77777777...................................."
        .STR "...................................77777777...................................."
        .STR "...................................77777777...................................."
        .STR "...................................27777777...................................."
        .STR "...................................27777777...................................."
        .STR "...................................27777777...................................."
        .STR "...................................77777777...................................."
        .STR "...................................777777771..................................."
        .STR "...................................777777777..................................."
        .STR "...................................777777777..................................."
        .STR "...................................777777777..................................."
        .STR "...................................777777777..................................."
        .STR "...................................777777777..................................."
        .STR "..................................77777777771.................................."
        .STR "..................................77777777777.................................."
        .STR ".................................7777777777771................................."
        .STR ".................................7777777777771................................."
; The rock: 35x24, its colours a, c-g
:ROCK
        .STR ".....ffdffffffffff................."
        .STR "....dffdfffffdddddd................"
        .STR "....dfffffffddddddddd.............."
        .STR "....dfffffdddddddddddg............."
        .STR "...dddfffdddddddddddddddd.........."
        .STR "...dddddddddddddddddddddddd........"
        .STR "...ddddddddddddddddddddddddd......."
        .STR "..ddddddddddddddddddddddddddd......"
        .STR "..ddddddddddddddddddddddddddgg....."
        .STR "..dddddddddddddddddddddddggggg....."
        .STR "..dddddddddddddddddddddddgggggg...."
        .STR "..dddddddddddddddddddddddgggggg...."
        .STR ".ddddddddddddddddddddddddgggggg...."
        .STR ".ddddddddddddddddddddddddgggggg...."
        .STR ".ggggddddddddddddddddddddgggggcc..."
        .STR ".aggggdddddddggdddddddddggggcccc..."
        .STR "eaagggddddddggggddddddddcccccccc..."
        .STR "aaaggdddddggggggdddddddgcccccccc..."
        .STR "aaaaaaddddggggggggddddggaccccccc..."
        .STR "aaaaaacddgggagaaaaacggaaaacccccag.."
        .STR "aaaaaaaaagaaaaaaaaaaaaaaaaacccggggg"
        .STR ".aaaaaaaaaaaagggaaaaaa.....aaccgggg"
        .STR "...eaaaaaa.aggggacaa..........aagaa"
        .STR "............aaaaaaaa..............."
.
