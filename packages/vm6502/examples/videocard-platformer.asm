asm $4000
; Video card example: a side-scrolling platformer proof of concept, its level wider than the
; screen scrolled by DISPLAY (see docs/apple2/VIDEOCARD.md). A level of 160 columns of 16x16
; tiles (2560 pixels, 8 screens), the hero running and jumping through it, the camera following
; him both ways; blobs walking on the ground, stomped from above.
;
; The scroll. The VRAM's rows are 320 wide, as the screen: no column off screen to draw the next
; ones in. So the VRAM is a ring: world column x lives at VRAM column x mod 320, the display
; start's column (DISPLAY) the camera's x mod 320. Scrolled right by a pixel, the column that left
; at the left edge is the one coming in at the right: it must hold the world's column 320 further
; on by then. The screen is drawn from the VRAM as it is, at any time, not at the VBL: a column
; redrawn while shown would show its new content at the wrong edge for a frame. So a sprite masks
; the screen's left 16 columns, black, as the NES masks its left 8: the VRAM's columns under it
; are the buffer. Moving right, the columns passing under the mask are redrawn with the world's
; columns 320 further on, ready when they come in at the right; moving left, the columns under
; the mask get back the world's columns they show when they come out of it. LO, the world column
; the VRAM's ring starts at, stays within the camera's x + 0-16; up to 16 pixels a frame.
;
; A column is drawn with TILE, a command a run of the same tile down it (the sky: one): TILE is
; anchored to the VRAM's 0, 0 and 320 is 20 tiles, so a slice of a tile's column at VRAM x is
; the right slice of it. A few pixels a frame: a slice or two, a list of a few TILEs.
;
; The blobs are SCROLLS sprites: their position is the VRAM's, world x mod 320, and the card
; moves them with DISPLAY. Shown while their world x is in the camera's 320: outside, mod 320
; would show them at the wrong place. The hero's is the screen's: world x - the camera's x.
;
; The level is a map of 13 rows of 256 tile numbers (a page a row), built at the start from a
; list of objects: rectangles of a tile, stamps (a cloud, a hill, a bush, a pipe's top). The
; tiles and sprites, 16x16, ASCII art (the palette's entries their letters' codes, '.' the
; sprites' key colour), are UPLOADed once off screen: the tiles at VRAM rows 208-239, the
; sprites at row 240, the mask (16x200, FILLed) at row 256.
;
; <- and -> run (the last arrow pressed goes on while a key is held), Space or Open-Apple
; jumps; a block hit from under: a ? block turns into a used one, redrawn. Falling in a hole:
; back to the start. Esc quits: the sprites hidden, the //e's modes back.
; Drop this file on the emulator or paste it in the debugger console (it assembles at $4000
; with the mini-assembler), then 4000G in the console, CALL 16384 from BASIC or 4000G from
; the Monitor. It finds the card's slot (its ROM's ID bytes); without one, it beeps and returns.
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
:SLOTCX   EQU $C006
:INTCX    EQU $C007
; The keyboard: the last key (bit 7 a new one); AKD, bit 7 a key held down (read, the strobe
; cleared); Open-Apple, Solid-Apple; the speaker
:KBD      EQU $C000
:AKD      EQU $C010
:PB0      EQU $C061
:PB1      EQU $C062
:SPKR     EQU $C030
:LEFT     EQU $88
:RIGHT    EQU $95
:ESC      EQU $9B
:SPACE    EQU $A0
;
; The level: its map, 13 rows of 256 tiles, row r at MAP + r * 256; 160 columns used
:MAP      EQU $8000
:ROWS     EQU 13
; The camera's x at most: 160 * 16 - 320
:MAXS     EQU 2240
; The tiles' sheet in VRAM (tile n at x (n mod 20) * 16, y 208 + (n / 20) * 16); the sprites'
; images' row (x: 0-48 the hero standing, walking, jumping; 64 a blob, 80 squashed)
:IMG_Y    EQU 240
:BLOBIMG  EQU 64
:FLATIMG  EQU 80
; The hero: where he starts; his moves, 8.8 pixels a frame: acceleration, friction, top speed
; (and its negative), gravity, top falling speed, a jump's speed up, a stomp's bounce, a push
:STARTX   EQU 40
:STARTY   EQU 160
:ACC      EQU $18
:FRIC     EQU $10
:MAXV     EQU $0240
:NMAXV    EQU $FDC0
:GRAV     EQU $30
:MAXFALL  EQU $0500
:JUMPV    EQU $FA80
:BOUNCEV  EQU $FC80
:PUSHV    EQU $0200
:NPUSHV   EQU $FE00
:NENEMY   EQU 6
; The palette's entries COLOURS sets
:NCOLOURS EQU 20
;
; The list TILE's commands are built in (13 at most, 15 bytes each)
:LIST     EQU $8D00
; Variables
; The camera's x for the next frame (16 bits); LO, the world's x the VRAM's ring starts at
:SNEXT    EQU $8E00
:LO       EQU $8E02
; The hero: x (fraction, 16 bits), y (fraction, 8 bits), their speeds (8.8, signed), on the
; ground (1), facing left (1)
:HXF      EQU $8E04
:HXL      EQU $8E05
:HXH      EQU $8E06
:HYF      EQU $8E07
:HY       EQU $8E08
:VXL      EQU $8E09
:VXH      EQU $8E0A
:VYL      EQU $8E0B
:VYH      EQU $8E0C
:ONGND    EQU $8E0D
:FACE     EQU $8E0E
; The arrow held (0 none, 1 left, 2 right); a jump asked; the frames counted
:DIRKEY   EQU $8E0F
:JUMPREQ  EQU $8E10
:FCNT     EQU $8E11
; Temporaries; TX, an x in the world (16 bits); Q, a value mod 320 (16 bits)
:TMP      EQU $8E12
:TMP2     EQU $8E13
:TMP3     EQU $8E14
:TX       EQU $8E15
:Q        EQU $8E17
; DRAWRANGE's range [RA, RB), the piece's end RE; DRAWPIECE's start PA, width PW, tile column PT;
; the row; the list's length
:RA       EQU $8E19
:RB       EQU $8E1B
:RE       EQU $8E1D
:PA       EQU $8E1F
:PW       EQU $8E21
:PT       EQU $8E22
:ROW      EQU $8E23
:LOFS     EQU $8E24
; EMIT's TILE: its VRAM x (16 bits), y, w, h, the tile's number
:EVX      EQU $8E25
:EVY      EQU $8E27
:EW       EQU $8E28
:EH       EQU $8E29
:ETILE    EQU $8E2A
; The row a head hit; an enemy's index kept
:HROW     EQU $8E2B
:EIX      EQU $8E2C
; BUILD's object: its kind, x, y, w, h, tile (or stamp); a column, a count
:OKIND    EQU $8E2D
:OX       EQU $8E2E
:OY       EQU $8E2F
:OW       EQU $8E30
:OH       EQU $8E31
:OT       EQU $8E32
:COL      EQU $8E33
:CNT      EQU $8E34
; The blobs: x (16 bits), y, way (0 right, 1 left), state (0 gone, 1 walking, 2-39 squashed)
:EXL      EQU $8E40
:EXH      EQU $8E48
:EY       EQU $8E50
:EDIR     EQU $8E58
:ESTATE   EQU $8E60
; The sprites' table: 8 entries of 12 bytes: 0 the mask, 1 the hero, 2-7 the blobs
:TABLE    EQU $8F00
; 768 bytes of 0: a table hiding the 64 sprites
:ZEROS    EQU $9000
; Zero page: three pointers
:PTR      EQU $06
:PTR2     EQU $08
:PTR3     EQU $EB
;
:MAIN   JSR :FINDCARD
        BCC :FOUNDCARD
        ; No card: a beep
        JMP $FF3A
:FOUNDCARD
        JSR :PATCHIO
        JSR :INIT
        ; 320x200x8, the images set up by the first list
        LDA #1
        JSR :WMODE
        LDA #<:SETUP
        LDY #>:SETUP
        JSR :RUN
        ; A bad command: the //e's modes back, a beep
        JSR :RGO
        AND #$40
        BEQ :START
        JSR :QUIT
        JMP $FF3A
:START  JSR :RESPAWN
;
; A frame: wait for the VBL's start (its interrupt pending, enabled or not): the display start
; sent last frame is now shown. The hero, the blobs, the camera moved on (the columns coming in
; drawn under the mask); the display start and the table sent, shown from the next VBL
:FRAME
:WAIT   JSR :RVBL
        BPL :WAIT
        ; Cleared, the interrupt kept off
        LDA #$80
        JSR :WVBL
        JSR :INPUT
        BCS :QUITG
        JSR :HERO
        JSR :ENEMIES
        JSR :CAMERA
        JSR :SPRBUILD
        ; DISPLAY's column: the camera's x mod 320
        LDA :SNEXT
        STA :Q
        LDA :SNEXT+1
        STA :Q+1
        JSR :MOD320
        LDA :Q
        STA :FLCOL
        LDA :Q+1
        STA :FLCOL+1
        LDA #<:FRAMELIST
        LDY #>:FRAMELIST
        JSR :RUN
        INC :FCNT
        JMP :FRAME
:QUITG  JMP :QUIT
;
; Esc: the sprites hidden, the display start at 0, 0, the //e's modes back
:QUIT   LDA #<:QUITLIST
        LDY #>:QUITLIST
        JSR :RUN
        LDA #0
        JSR :WMODE
        STA :AKD
        RTS
;
; Runs the list at YA
:RUN    JSR :WCMDLO
        TYA
        JSR :WCMDHI
        JMP :WGO
;
; The card's registers, a stub each (4 bytes: the access, RTS); A kept on a write, the flags
; set on a read; X and Y untouched. PATCHIO puts the slot X in their addresses: $C080-$C08F,
; slot 0's, become $C080 + slot * $10 - bits 4-6 of their low byte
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
; The palette's entries from COLOURS, ZEROS cleared, the sprites' table from its template
:INIT   LDY #0
:PAL    LDA :COLOURS,Y
        JSR :WPALIX
        LDA :COLOURS+1,Y
        JSR :WPALDT
        LDA :COLOURS+2,Y
        JSR :WPALDT
        LDA :COLOURS+3,Y
        JSR :WPALDT
        INY
        INY
        INY
        INY
        CPY #:NCOLOURS*4
        BCC :PAL
        LDA #0
        TAY
:CLR    STA :ZEROS,Y
        STA :ZEROS+256,Y
        STA :ZEROS+512,Y
        INY
        BNE :CLR
        STA :FCNT
        LDY #95
:TPL    LDA :TEMPLATE,Y
        STA :TABLE,Y
        DEY
        BPL :TPL
        RTS
;
; The level (re)built, the hero at the start, the blobs at theirs, the camera at 0: the VRAM's
; ring the world's [0, 320), all drawn
:RESPAWN
        JSR :BUILD
        LDA #<:STARTX
        STA :HXL
        LDA #>:STARTX
        STA :HXH
        LDA #:STARTY
        STA :HY
        LDA #0
        STA :HXF
        STA :HYF
        STA :VXL
        STA :VXH
        STA :VYL
        STA :VYH
        STA :ONGND
        STA :FACE
        STA :JUMPREQ
        STA :SNEXT
        STA :SNEXT+1
        STA :LO
        STA :LO+1
        LDX #:NENEMY-1
:RSE    LDA :SPXL,X
        STA :EXL,X
        LDA :SPXH,X
        STA :EXH,X
        LDA :SPY,X
        STA :EY,X
        LDA #1
        STA :ESTATE,X
        STA :EDIR,X
        DEX
        BPL :RSE
        LDA #0
        STA :RA
        STA :RA+1
        LDA #<320
        STA :RB
        LDA #>320
        STA :RB+1
        JMP :DRAWRANGE
;
; The keys: Esc, carry set. A new arrow: the way the hero runs while a key is held; Space jumps.
; Open-Apple or Solid-Apple held jumps
:INPUT  LDA :KBD
        BPL :INHELD
        CMP #:ESC
        BNE :INK0
        STA :AKD
        SEC
        RTS
:INK0   CMP #:LEFT
        BNE :INK1
        LDA #1
        STA :DIRKEY
        BNE :INHELD
:INK1   CMP #:RIGHT
        BNE :INK2
        LDA #2
        STA :DIRKEY
        BNE :INHELD
:INK2   CMP #:SPACE
        BNE :INHELD
        LDA #1
        STA :JUMPREQ
        ; The strobe cleared; nothing held, the hero stops running
:INHELD BIT :AKD
        BMI :INPB
        LDA #0
        STA :DIRKEY
:INPB   LDA :PB0
        ORA :PB1
        BPL :INOK
        LDA #1
        STA :JUMPREQ
:INOK   CLC
        RTS
;
; The hero: fallen in a hole, back to the start; a jump; his speed from the arrow held; moved
; across, stopped by a wall; then down or up, landing on a tile, or his head hitting one
:HERO   LDA :HY
        CMP #200
        BCC :H0
        JMP :RESPAWN
:H0     LDA :JUMPREQ
        BEQ :H1
        LDA #0
        STA :JUMPREQ
        LDA :ONGND
        BEQ :H1
        LDA #<:JUMPV
        STA :VYL
        LDA #>:JUMPV
        STA :VYH
        LDA #0
        STA :ONGND
        LDX #20
        LDY #30
        JSR :SOUND
:H1     LDA :DIRKEY
        CMP #2
        BEQ :HRIGHT
        CMP #1
        BEQ :HLEFT
        ; No arrow: the friction, down to 0
        LDA :VXH
        BMI :HFNEG
        ORA :VXL
        BEQ :HFDONE
        LDA :VXL
        SEC
        SBC #:FRIC
        STA :VXL
        LDA :VXH
        SBC #0
        STA :VXH
        BPL :HFDONE
        BMI :HZERO
:HFNEG  LDA :VXL
        CLC
        ADC #:FRIC
        STA :VXL
        LDA :VXH
        ADC #0
        STA :VXH
        BMI :HFDONE
:HZERO  LDA #0
        STA :VXL
        STA :VXH
:HFDONE JMP :HMOVE
        ; Right: faster, up to MAXV
:HRIGHT LDA #0
        STA :FACE
        LDA :VXL
        CLC
        ADC #:ACC
        STA :VXL
        LDA :VXH
        ADC #0
        STA :VXH
        BMI :HMOVE
        LDA :VXL
        CMP #<:MAXV
        LDA :VXH
        SBC #>:MAXV
        BCC :HMOVE
        LDA #<:MAXV
        STA :VXL
        LDA #>:MAXV
        STA :VXH
        JMP :HMOVE
        ; Left: faster, down to -MAXV
:HLEFT  LDA #1
        STA :FACE
        LDA :VXL
        SEC
        SBC #:ACC
        STA :VXL
        LDA :VXH
        SBC #0
        STA :VXH
        BPL :HMOVE
        LDA :VXL
        CMP #<:NMAXV
        LDA :VXH
        SBC #>:NMAXV
        BCS :HMOVE
        LDA #<:NMAXV
        STA :VXL
        LDA #>:NMAXV
        STA :VXH
        ; x += the speed, sign-extended
:HMOVE  LDA :VXH
        AND #$80
        BEQ :HM1
        LDA #$FF
:HM1    STA :TMP
        LDA :HXF
        CLC
        ADC :VXL
        STA :HXF
        LDA :HXL
        ADC :VXH
        STA :HXL
        LDA :HXH
        ADC :TMP
        STA :HXH
        ; A wall: his side's column (x + 13 right, x + 2 left) solid at his rows
        LDA :VXH
        BMI :HCLEFT
        ORA :VXL
        BEQ :HVERT
        LDA :HXL
        CLC
        ADC #13
        STA :TX
        LDA :HXH
        ADC #0
        STA :TX+1
        JSR :SIDEHIT
        BEQ :HVERT
        ; Against its left side: x = its x - 14
        LDA :TX
        AND #$F0
        SEC
        SBC #14
        STA :HXL
        LDA :TX+1
        SBC #0
        STA :HXH
        JMP :HSTOP
:HCLEFT LDA :HXL
        CLC
        ADC #2
        STA :TX
        LDA :HXH
        ADC #0
        STA :TX+1
        JSR :SIDEHIT
        BEQ :HLIM
        ; Against its right side: x = its x + 14
        LDA :TX
        AND #$F0
        CLC
        ADC #14
        STA :HXL
        LDA :TX+1
        ADC #0
        STA :HXH
        JMP :HSTOP
        ; Not under the mask: x 16 at least
:HLIM   LDA :HXH
        BNE :HVERT
        LDA :HXL
        CMP #16
        BCS :HVERT
        LDA #16
        STA :HXL
:HSTOP  LDA #0
        STA :HXF
        STA :VXL
        STA :VXH
        ; Down: gravity, up to MAXFALL
:HVERT  LDA :VYL
        CLC
        ADC #:GRAV
        STA :VYL
        LDA :VYH
        ADC #0
        STA :VYH
        BMI :HV1
        CMP #>:MAXFALL
        BCC :HV1
        LDA #<:MAXFALL
        STA :VYL
        LDA #>:MAXFALL
        STA :VYH
:HV1    LDA :HYF
        CLC
        ADC :VYL
        STA :HYF
        LDA :HY
        ADC :VYH
        STA :HY
        ; The carry kept: going up, clear if y went under 0
        LDA :VYH
        BMI :HUP
        ; Falling: the row under his feet, at x + 3 and x + 12
        LDA #0
        STA :ONGND
        LDA #3
        JSR :FEETAT
        BNE :HLAND
        LDA #12
        JSR :FEETAT
        BEQ :HVDONE
        ; Landed: on the tile's top
:HLAND  LDA :HY
        AND #$F0
        STA :HY
        LDA #1
        STA :ONGND
:HVSTOP LDA #0
        STA :HYF
        STA :VYL
        STA :VYH
:HVDONE RTS
        ; Over the screen's top: stopped there
:HUP    BCS :HU1
        LDA #0
        STA :HY
        BEQ :HVSTOP
        ; Up: his head's row, at x + 8, x + 4, x + 11
:HU1    LDA #8
        JSR :HEADAT
        BNE :HBUMP
        LDA #4
        JSR :HEADAT
        BNE :HBUMP
        LDA #11
        JSR :HEADAT
        BEQ :HVDONE
        ; Under the tile at TX, HROW: down from it; a ? block turns into a used one
:HBUMP  LDA :HY
        AND #$F0
        CLC
        ADC #16
        STA :HY
        LDA #0
        STA :HYF
        STA :VYL
        STA :VYH
        LDA :HROW
        JSR :MAPPTR
        JSR :TXCOL
        LDA (:PTR),Y
        CMP #4
        BNE :HTHUD
        LDA #5
        STA (:PTR),Y
        ; Redrawn: it is on screen, so the VRAM holds its world column
        TYA
        JSR :VXOF
        LDA :HROW
        ASL
        ASL
        ASL
        ASL
        STA :EVY
        LDA #16
        STA :EW
        STA :EH
        LDA #5
        STA :ETILE
        LDA #0
        STA :LOFS
        JSR :EMIT
        JSR :RUNLIST
        LDX #8
        LDY #80
        JMP :SOUND
:HTHUD  LDX #90
        LDY #8
        JMP :SOUND
;
; The tile under his feet, at x + A: solid (Z clear)
:FEETAT CLC
        ADC :HXL
        STA :TX
        LDA :HXH
        ADC #0
        STA :TX+1
        LDA :HY
        LSR
        LSR
        LSR
        LSR
        CLC
        ADC #1
        JMP :SOLID
;
; The tile at his head, at x + A: solid (Z clear); its row in HROW
:HEADAT CLC
        ADC :HXL
        STA :TX
        LDA :HXH
        ADC #0
        STA :TX+1
        LDA :HY
        LSR
        LSR
        LSR
        LSR
        STA :HROW
        JMP :SOLID
;
; Column TX at his rows (y + 2, y + 14): solid (Z clear)
:SIDEHIT
        LDA :HY
        CLC
        ADC #2
        LSR
        LSR
        LSR
        LSR
        JSR :SOLID
        BNE :SHDONE
        LDA :HY
        CLC
        ADC #14
        LSR
        LSR
        LSR
        LSR
        JMP :SOLID
:SHDONE RTS
;
; The tile at world x TX, row A: solid (A not 0, Z clear); under the map's rows, the sky
; (A, X, Y used)
:SOLID  CMP #:ROWS
        BCS :SNO
        JSR :MAPPTR
        JSR :TXCOL
        LDA (:PTR),Y
        TAX
        LDA :SOLIDT,X
        RTS
:SNO    LDA #0
        RTS
;
; PTR: the map's row A
:MAPPTR CLC
        ADC #>:MAP
        STA :PTR+1
        LDA #0
        STA :PTR
        RTS
;
; Y: TX's tile column (TX / 16)
:TXCOL  LDA :TX+1
        STA :TMP3
        LDA :TX
        LSR :TMP3
        ROR
        LSR :TMP3
        ROR
        LSR :TMP3
        ROR
        LSR :TMP3
        ROR
        TAY
        RTS
;
; EVX: tile column A's x in the VRAM's ring, (A mod 20) * 16
:VXOF
:VXM    CMP #20
        BCC :VXM2
        SBC #20
        BCS :VXM
:VXM2   STA :EVX
        LDA #0
        STA :EVX+1
        ASL :EVX
        ROL :EVX+1
        ASL :EVX
        ROL :EVX+1
        ASL :EVX
        ROL :EVX+1
        ASL :EVX
        ROL :EVX+1
        RTS
;
; Q mod 320
:MOD320 LDA :Q
        SEC
        SBC #<320
        STA :TMP3
        LDA :Q+1
        SBC #>320
        BCC :M3DONE
        STA :Q+1
        LDA :TMP3
        STA :Q
        JMP :MOD320
:M3DONE RTS
;
; The blobs: walking a pixel every other frame, turning at a wall or a hole's edge; touched by
; the hero. Squashed: gone 38 frames later
:ENEMIES
        LDX #0
:ENL    LDA :ESTATE,X
        BEQ :ENNEXT
        CMP #1
        BEQ :ENWALK
        INC :ESTATE,X
        LDA :ESTATE,X
        CMP #40
        BCC :ENNEXT
        LDA #0
        STA :ESTATE,X
        BEQ :ENNEXT
:ENWALK LDA :FCNT
        AND #1
        BNE :ENHIT
        ; The column ahead: solid at its row, or no ground under it, it turns
        STX :EIX
        JSR :EAHEAD
        LDA :EY,X
        LSR
        LSR
        LSR
        LSR
        STA :TMP2
        JSR :SOLID
        BNE :ENTURN
        LDA :TMP2
        CLC
        ADC #1
        JSR :SOLID
        BEQ :ENTURN
        LDX :EIX
        LDA :EDIR,X
        BNE :ENLEFT
        INC :EXL,X
        BNE :ENHIT
        INC :EXH,X
        JMP :ENHIT
:ENLEFT LDA :EXL,X
        BNE :ENL1
        DEC :EXH,X
:ENL1   DEC :EXL,X
        JMP :ENHIT
:ENTURN LDX :EIX
        LDA :EDIR,X
        EOR #1
        STA :EDIR,X
:ENHIT  JSR :TOUCH
:ENNEXT INX
        CPX #:NENEMY
        BNE :ENL
        RTS
;
; TX: the column ahead of blob X (x + 16 going right, x - 1 left)
:EAHEAD LDA :EDIR,X
        BNE :EAL
        LDA :EXL,X
        CLC
        ADC #16
        STA :TX
        LDA :EXH,X
        ADC #0
        STA :TX+1
        RTS
:EAL    LDA :EXL,X
        SEC
        SBC #1
        STA :TX
        LDA :EXH,X
        SBC #0
        STA :TX+1
        RTS
;
; Blob X and the hero, their boxes overlapping (x within 11, y within 15): falling on its top
; half, he squashes it and bounces; otherwise he is pushed away (X kept)
:TOUCH  LDA :EY,X
        CLC
        ADC #16
        CMP :HY
        BEQ :TNO
        BCC :TNO
        LDA :HY
        CLC
        ADC #16
        CMP :EY,X
        BEQ :TNO
        BCC :TNO
        ; D = hero's x - its x: -11 to 11
        LDA :HXL
        SEC
        SBC :EXL,X
        STA :TMP
        LDA :HXH
        SBC :EXH,X
        STA :TMP2
        BEQ :TPOS
        CMP #$FF
        BNE :TNO
        LDA :TMP
        CMP #$F5
        BCS :THIT
:TNO    RTS
:TPOS   LDA :TMP
        CMP #12
        BCS :TNO
:THIT   LDA :VYH
        BMI :TPUSH
        LDA :HY
        CLC
        ADC #8
        CMP :EY,X
        BCS :TPUSH
        ; Stomped
        LDA #2
        STA :ESTATE,X
        LDA #<:BOUNCEV
        STA :VYL
        LDA #>:BOUNCEV
        STA :VYH
        LDA #0
        STA :ONGND
        STX :EIX
        LDX #40
        LDY #20
        JSR :SOUND
        LDX :EIX
        RTS
        ; Pushed its way, a hop if on the ground
:TPUSH  LDA :TMP2
        BMI :TPLEFT
        LDA #<:PUSHV
        STA :VXL
        LDA #>:PUSHV
        STA :VXH
        JMP :TPHOP
:TPLEFT LDA #<:NPUSHV
        STA :VXL
        LDA #>:NPUSHV
        STA :VXH
:TPHOP  LDA :ONGND
        BEQ :TPDONE
        LDA #<:NPUSHV
        STA :VYL
        LDA #>:NPUSHV
        STA :VYH
        LDA #0
        STA :ONGND
:TPDONE RTS
;
; The camera: the hero at screen x 152, within the level. The ring follows: LO kept within
; [SNEXT, SNEXT + 16], the columns it passes redrawn under the mask (shown now at the camera's x
; of this frame, the next one's at the VBL: both mask them)
:CAMERA LDA :HXL
        SEC
        SBC #152
        STA :SNEXT
        LDA :HXH
        SBC #0
        STA :SNEXT+1
        BPL :CA1
        LDA #0
        STA :SNEXT
        STA :SNEXT+1
:CA1    LDA :SNEXT
        CMP #<:MAXS
        LDA :SNEXT+1
        SBC #>:MAXS
        BCC :CA2
        LDA #<:MAXS
        STA :SNEXT
        LDA #>:MAXS
        STA :SNEXT+1
        ; Right: LO < SNEXT, the columns [LO, SNEXT) get the world's 320 further on
:CA2    LDA :LO
        CMP :SNEXT
        LDA :LO+1
        SBC :SNEXT+1
        BCS :CALEFT
        LDA :LO
        CLC
        ADC #<320
        STA :RA
        LDA :LO+1
        ADC #>320
        STA :RA+1
        LDA :SNEXT
        CLC
        ADC #<320
        STA :RB
        LDA :SNEXT+1
        ADC #>320
        STA :RB+1
        ; A jump of more than 320 (a respawn): the last 320 only, [SNEXT, SNEXT + 320)
        LDA :RA
        CMP :SNEXT
        LDA :RA+1
        SBC :SNEXT+1
        BCS :CAR1
        LDA :SNEXT
        STA :RA
        LDA :SNEXT+1
        STA :RA+1
:CAR1   JSR :DRAWRANGE
        LDA :SNEXT
        STA :LO
        LDA :SNEXT+1
        STA :LO+1
        RTS
        ; Left: LO > SNEXT + 16, the columns [SNEXT + 16, LO) get their own world's back
:CALEFT LDA :SNEXT
        CLC
        ADC #16
        STA :RA
        LDA :SNEXT+1
        ADC #0
        STA :RA+1
        LDA :RA
        CMP :LO
        LDA :RA+1
        SBC :LO+1
        BCS :CADONE
        LDA :LO
        STA :RB
        LDA :LO+1
        STA :RB+1
        ; More than 320: the first 320 only, [SNEXT + 16, SNEXT + 336)
        LDA :RA
        CLC
        ADC #<320
        STA :RE
        LDA :RA+1
        ADC #>320
        STA :RE+1
        LDA :RE
        CMP :RB
        LDA :RE+1
        SBC :RB+1
        BCS :CAL1
        LDA :RE
        STA :RB
        LDA :RE+1
        STA :RB+1
:CAL1   LDA :RA
        STA :LO
        LDA :RA+1
        STA :LO+1
        JMP :DRAWRANGE
:CADONE RTS
;
; The world's columns [RA, RB) drawn at their place in the VRAM's ring: a piece a tile column
:DRAWRANGE
        LDA :RA
        CMP :RB
        LDA :RA+1
        SBC :RB+1
        BCS :DRDONE
        ; The piece's end: the next tile's column, or RB
        LDA :RA
        AND #$F0
        CLC
        ADC #16
        STA :RE
        LDA :RA+1
        ADC #0
        STA :RE+1
        LDA :RB
        CMP :RE
        LDA :RB+1
        SBC :RE+1
        BCS :DR1
        LDA :RB
        STA :RE
        LDA :RB+1
        STA :RE+1
:DR1    LDA :RA
        STA :PA
        LDA :RA+1
        STA :PA+1
        LDA :RE
        SEC
        SBC :RA
        STA :PW
        JSR :DRAWPIECE
        LDA :RE
        STA :RA
        LDA :RE+1
        STA :RA+1
        JMP :DRAWRANGE
:DRDONE RTS
;
; The world's columns [PA, PA + PW), in one tile column: a TILE a run of the same tile down it
:DRAWPIECE
        ; PT: the tile column, PA / 16
        LDA :PA+1
        STA :TMP
        LDA :PA
        LSR :TMP
        ROR
        LSR :TMP
        ROR
        LSR :TMP
        ROR
        LSR :TMP
        ROR
        STA :PT
        ; Its x in the ring, plus PA's offset in the tile
        JSR :VXOF
        LDA :PA
        AND #$0F
        ORA :EVX
        STA :EVX
        LDA :PW
        STA :EW
        LDA #0
        STA :LOFS
        STA :ROW
:DPROW  LDA :ROW
        STA :TMP2
        JSR :MAPPTR
        LDY :PT
        LDA (:PTR),Y
        STA :ETILE
        ; The rows below with the same tile
:DPRUN  INC :ROW
        LDA :ROW
        CMP #:ROWS
        BEQ :DPEMIT
        JSR :MAPPTR
        LDY :PT
        LDA (:PTR),Y
        CMP :ETILE
        BEQ :DPRUN
        ; TILE at y TMP2 * 16, (ROW - TMP2) * 16 high
:DPEMIT LDA :TMP2
        ASL
        ASL
        ASL
        ASL
        STA :EVY
        LDA :ROW
        SEC
        SBC :TMP2
        ASL
        ASL
        ASL
        ASL
        STA :EH
        JSR :EMIT
        LDA :ROW
        CMP #:ROWS
        BNE :DPROW
;
; The list ended and run
:RUNLIST
        LDX :LOFS
        LDA #0
        STA :LIST,X
        LDA #<:LIST
        LDY #>:LIST
        JMP :RUN
;
; A TILE added to the list: EVX, EVY, EW, EH, the tile ETILE (16x16, from the sheet)
:EMIT   LDX :LOFS
        LDA #2
        STA :LIST,X
        LDA :EVX
        STA :LIST+1,X
        LDA :EVX+1
        STA :LIST+2,X
        LDA :EVY
        STA :LIST+3,X
        LDA #0
        STA :LIST+4,X
        STA :LIST+6,X
        STA :LIST+8,X
        STA :LIST+12,X
        LDA :EW
        STA :LIST+5,X
        LDA :EH
        STA :LIST+7,X
        LDY :ETILE
        LDA :TSXL,Y
        STA :LIST+9,X
        LDA :TSXH,Y
        STA :LIST+10,X
        LDA :TSY,Y
        STA :LIST+11,X
        LDA #16
        STA :LIST+13,X
        STA :LIST+14,X
        TXA
        CLC
        ADC #15
        STA :LOFS
        RTS
;
; The sprites' table: the hero at his screen x (world x - the camera's), his image; the blobs
; in the camera's 320 at their VRAM x (world x mod 320, SCROLLS), the others hidden
:SPRBUILD
        LDA :HXL
        SEC
        SBC :SNEXT
        STA :TABLE+12
        LDA :HXH
        SBC :SNEXT+1
        STA :TABLE+13
        LDA :HY
        STA :TABLE+14
        ; In the air, jumping; still, standing; else walking, a pose every 8 frames
        LDA :ONGND
        BEQ :SBJUMP
        LDA :VXL
        ORA :VXH
        BEQ :SBIMG
        LDA :FCNT
        AND #8
        BEQ :SBW1
        LDA #32
        BNE :SBIMG
:SBW1   LDA #16
        BNE :SBIMG
:SBJUMP LDA #48
:SBIMG  STA :TABLE+16
        ; VISIBLE, FLIP_H facing left
        LDA :FACE
        ORA #$80
        STA :TABLE+23
        LDX #0
        LDY #24
:SBE    LDA :ESTATE,X
        BEQ :SBHIDE
        ; Its x - the camera's: 0-319
        LDA :EXL,X
        SEC
        SBC :SNEXT
        STA :TMP
        LDA :EXH,X
        SBC :SNEXT+1
        BMI :SBHIDE
        CMP #1
        BCC :SBIN
        BNE :SBHIDE
        LDA :TMP
        CMP #64
        BCS :SBHIDE
:SBIN   LDA :EXL,X
        STA :Q
        LDA :EXH,X
        STA :Q+1
        JSR :MOD320
        LDA :Q
        STA :TABLE,Y
        LDA :Q+1
        STA :TABLE+1,Y
        LDA :EY,X
        STA :TABLE+2,Y
        LDA :ESTATE,X
        CMP #1
        BEQ :SBWALK
        LDA #:FLATIMG
        STA :TABLE+4,Y
        LDA #$A0
        BNE :SBFLAGS
        ; Walking: flipped every 16 frames, a waddle
:SBWALK LDA #:BLOBIMG
        STA :TABLE+4,Y
        LDA :FCNT
        AND #16
        LSR
        LSR
        LSR
        LSR
        ORA #$A0
:SBFLAGS
        STA :TABLE+11,Y
        JMP :SBNEXT
:SBHIDE LDA #0
        STA :TABLE+11,Y
:SBNEXT TYA
        CLC
        ADC #12
        TAY
        INX
        CPX #:NENEMY
        BNE :SBE
        RTS
;
; The level's map built: all sky, then the objects of LEVEL in order (6 bytes each: the kind,
; x, y, w, h, the tile; kind 1 a rectangle of the tile, kind 2 the stamp number "tile", its w
; and h its own; 0 the end)
:BUILD  LDA #>:MAP
        STA :PTR+1
        LDA #0
        STA :PTR
        LDX #:ROWS
        TAY
:BCL    STA (:PTR),Y
        INY
        BNE :BCL
        INC :PTR+1
        DEX
        BNE :BCL
        LDA #<:LEVEL
        STA :PTR2
        LDA #>:LEVEL
        STA :PTR2+1
:BOBJ   LDY #0
        LDA (:PTR2),Y
        BEQ :BDONE
        STA :OKIND
        INY
        LDA (:PTR2),Y
        STA :OX
        INY
        LDA (:PTR2),Y
        STA :OY
        INY
        LDA (:PTR2),Y
        STA :OW
        INY
        LDA (:PTR2),Y
        STA :OH
        INY
        LDA (:PTR2),Y
        STA :OT
        LDA :OKIND
        CMP #1
        BEQ :BRECT
        JSR :STAMP
        JMP :BNEXT
:BRECT  JSR :RECT
:BNEXT  LDA :PTR2
        CLC
        ADC #6
        STA :PTR2
        BCC :BOBJ
        INC :PTR2+1
        JMP :BOBJ
:BDONE  RTS
;
; OW x OH of tile OT at OX, OY
:RECT   LDA :OY
        STA :ROW
        LDX :OH
:RRL    LDA :ROW
        JSR :MAPPTR
        LDY :OX
        LDA :OW
        STA :CNT
:RCL    LDA :OT
        STA (:PTR),Y
        INY
        DEC :CNT
        BNE :RCL
        INC :ROW
        DEX
        BNE :RRL
        RTS
;
; Stamp OT at OX, OY: its w, h, then its tiles row by row ($FF: left as it is)
:STAMP  LDX :OT
        LDA :STAMPLO,X
        STA :PTR3
        LDA :STAMPHI,X
        STA :PTR3+1
        LDY #0
        LDA (:PTR3),Y
        STA :OW
        INY
        LDA (:PTR3),Y
        STA :OH
        LDA :PTR3
        CLC
        ADC #2
        STA :PTR3
        BCC :ST0
        INC :PTR3+1
:ST0    LDA :OY
        STA :ROW
:STR    LDA :ROW
        JSR :MAPPTR
        LDA :OX
        STA :COL
        LDA :OW
        STA :CNT
:STC    LDY #0
        LDA (:PTR3),Y
        CMP #$FF
        BEQ :STSKIP
        LDY :COL
        STA (:PTR),Y
:STSKIP INC :PTR3
        BNE :ST1
        INC :PTR3+1
:ST1    INC :COL
        DEC :CNT
        BNE :STC
        INC :ROW
        DEC :OH
        BNE :STR
        RTS
;
; The speaker: Y clicks, X the delay between them (A, X, Y used)
:SOUND  STX :TMP
:SNDL   LDA :SPKR
        LDX :TMP
:SNDD   DEX
        BNE :SNDD
        DEY
        BNE :SNDL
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
; The list of each frame: the display start (row 0, the camera's x mod 320), the 8 sprites;
; both shown from the next VBL
:FRAMELIST
        .DB 7
        .DW 0
:FLCOL  .DW 0
        .DB 9, 0, 8
        .DW :TABLE
        .DB 0
;
; The last list: the 64 sprites hidden, the display start at 0, 0
:QUITLIST
        .DB 9, 0, 64
        .DW :ZEROS
        .DB 7
        .DW 0, 0
        .DB 0
;
; The sprites' table at the start: 0 the mask (16x200 black at the screen's left, on top of the
; others: the lowest id); 1 the hero (x, y and image set each frame); 2-7 the blobs (SCROLLS)
:TEMPLATE
        .DW 0, 0, 0, 256
        .DB 16, 200, $2E, $80
        .DW 0, 0, 0, :IMG_Y
        .DB 16, 16, $2E, $80
        .DW 0, 0, :BLOBIMG, :IMG_Y
        .DB 16, 16, $2E, 0
        .DW 0, 0, :BLOBIMG, :IMG_Y
        .DB 16, 16, $2E, 0
        .DW 0, 0, :BLOBIMG, :IMG_Y
        .DB 16, 16, $2E, 0
        .DW 0, 0, :BLOBIMG, :IMG_Y
        .DB 16, 16, $2E, 0
        .DW 0, 0, :BLOBIMG, :IMG_Y
        .DB 16, 16, $2E, 0
        .DW 0, 0, :BLOBIMG, :IMG_Y
        .DB 16, 16, $2E, 0
;
; The blobs' starts: x (16 bits), y
:SPXL   .DB <352, <672, <832, <864, <1312, <2000
:SPXH   .DB >352, >672, >832, >864, >1312, >2000
:SPY    .DB 160, 160, 160, 160, 32, 160
;
; The tiles: 0 sky; 1 grass, 2 dirt; 3 brick, 4 ? block, 5 used block, 6 hard block; 7-10 a pipe
; (its top's left and right, its body's); 11-16 a cloud (its top's left, middle, right, its
; bottom's); 17-21 a hill (left slope, top, right slope, inside, inside with spots); 22-24 a
; bush (left, middle, right). Their x and y in the sheet; solid (1) or not
:TSXL   .DB 0, 16, 32, 48, 64, 80, 96, 112, 128, 144, 160, 176, 192, 208, 224, 240
        .DB <256, <272, <288, <304, 0, 16, 32, 48, 64
:TSXH   .DB 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
        .DB 1, 1, 1, 1, 0, 0, 0, 0, 0
:TSY    .DB 208, 208, 208, 208, 208, 208, 208, 208, 208, 208, 208, 208, 208, 208, 208, 208
        .DB 208, 208, 208, 208, 224, 224, 224, 224, 224
:SOLIDT .DB 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0
        .DB 0, 0, 0, 0, 0, 0, 0, 0, 0
;
; The stamps: w, h, the tiles row by row, $FF left as it is
:STAMPLO .DB <:CLOUD, <:HILLS, <:HILLB, <:BUSHS, <:BUSHB, <:PIPETOP, <:CLOUDB
:STAMPHI .DB >:CLOUD, >:HILLS, >:HILLB, >:BUSHS, >:BUSHB, >:PIPETOP, >:CLOUDB
:CLOUD  .DB 3, 2, 11, 12, 13, 14, 15, 16
:HILLS  .DB 3, 2, $FF, 18, $FF, 17, 21, 19
:HILLB  .DB 5, 3, $FF, $FF, 18, $FF, $FF, $FF, 17, 21, 19, $FF, 17, 20, 20, 21, 19
:BUSHS  .DB 3, 1, 22, 23, 24
:BUSHB  .DB 4, 1, 22, 23, 23, 24
:PIPETOP .DB 2, 1, 7, 8
:CLOUDB .DB 4, 2, 11, 12, 12, 13, 14, 15, 15, 16
;
; The level: 160 columns, the ground on rows 11-12 (the hero and the blobs stand on row 10, y 160)
; Kind 1, a rectangle: x, y, w, h, the tile. Kind 2, a stamp: x, y, 0, 0, its number (0 cloud,
; 1 small hill, 2 big hill, 3 small bush, 4 big bush, 5 a pipe's top, 6 a big cloud)
:LEVEL
        ; The clouds
        .DB 2, 8, 1, 0, 0, 0
        .DB 2, 19, 2, 0, 0, 6
        .DB 2, 37, 1, 0, 0, 0
        .DB 2, 56, 2, 0, 0, 0
        .DB 2, 67, 1, 0, 0, 6
        .DB 2, 85, 2, 0, 0, 0
        .DB 2, 104, 1, 0, 0, 0
        .DB 2, 115, 2, 0, 0, 6
        .DB 2, 133, 1, 0, 0, 0
        .DB 2, 150, 2, 0, 0, 0
        ; The hills
        .DB 2, 0, 8, 0, 0, 2
        .DB 2, 16, 9, 0, 0, 1
        .DB 2, 48, 8, 0, 0, 2
        .DB 2, 64, 9, 0, 0, 1
        .DB 2, 96, 8, 0, 0, 2
        .DB 2, 144, 8, 0, 0, 2
        ; The bushes
        .DB 2, 11, 10, 0, 0, 4
        .DB 2, 23, 10, 0, 0, 3
        .DB 2, 41, 10, 0, 0, 3
        .DB 2, 59, 10, 0, 0, 4
        .DB 2, 72, 10, 0, 0, 3
        .DB 2, 89, 10, 0, 0, 4
        .DB 2, 107, 10, 0, 0, 3
        .DB 2, 137, 10, 0, 0, 4
        ; The ground: grass, dirt; its holes
        .DB 1, 0, 11, 160, 1, 1
        .DB 1, 0, 12, 160, 1, 2
        .DB 1, 69, 11, 2, 2, 0
        .DB 1, 86, 11, 3, 2, 0
        .DB 1, 118, 11, 2, 2, 0
        ; The blocks: bricks, ? blocks
        .DB 1, 16, 7, 1, 1, 4
        .DB 1, 20, 7, 5, 1, 3
        .DB 1, 21, 7, 1, 1, 4
        .DB 1, 23, 7, 1, 1, 4
        .DB 1, 22, 3, 1, 1, 4
        .DB 1, 77, 7, 3, 1, 3
        .DB 1, 78, 7, 1, 1, 4
        .DB 1, 80, 3, 8, 1, 3
        .DB 1, 91, 3, 3, 1, 3
        .DB 1, 94, 3, 1, 1, 4
        .DB 1, 94, 7, 1, 1, 3
        .DB 1, 100, 7, 2, 1, 3
        .DB 1, 106, 7, 1, 1, 4
        .DB 1, 109, 7, 1, 1, 4
        .DB 1, 112, 7, 1, 1, 4
        .DB 1, 109, 3, 1, 1, 4
        ; The pipes: a top, a body of each side's tile
        .DB 2, 28, 9, 0, 0, 5
        .DB 1, 28, 10, 1, 1, 9
        .DB 1, 29, 10, 1, 1, 10
        .DB 2, 38, 8, 0, 0, 5
        .DB 1, 38, 9, 1, 2, 9
        .DB 1, 39, 9, 1, 2, 10
        .DB 2, 46, 7, 0, 0, 5
        .DB 1, 46, 8, 1, 3, 9
        .DB 1, 47, 8, 1, 3, 10
        .DB 2, 57, 7, 0, 0, 5
        .DB 1, 57, 8, 1, 3, 9
        .DB 1, 58, 8, 1, 3, 10
        .DB 2, 128, 9, 0, 0, 5
        .DB 1, 128, 10, 1, 1, 9
        .DB 1, 129, 10, 1, 1, 10
        ; The stairs: up to a hole, down after it
        .DB 1, 113, 10, 1, 1, 6
        .DB 1, 114, 9, 1, 2, 6
        .DB 1, 115, 8, 1, 3, 6
        .DB 1, 116, 7, 2, 4, 6
        .DB 1, 120, 7, 1, 4, 6
        .DB 1, 121, 8, 1, 3, 6
        .DB 1, 122, 9, 1, 2, 6
        .DB 1, 123, 10, 1, 1, 6
        ; A pyramid
        .DB 1, 134, 10, 1, 1, 6
        .DB 1, 135, 9, 1, 2, 6
        .DB 1, 136, 8, 1, 3, 6
        .DB 1, 137, 7, 1, 4, 6
        .DB 1, 140, 7, 1, 4, 6
        .DB 1, 141, 8, 1, 3, 6
        .DB 1, 142, 9, 1, 2, 6
        .DB 1, 143, 10, 1, 1, 6
        ; The last staircase, the level's end: a wall
        .DB 1, 148, 10, 1, 1, 6
        .DB 1, 149, 9, 1, 2, 6
        .DB 1, 150, 8, 1, 3, 6
        .DB 1, 151, 7, 1, 4, 6
        .DB 1, 152, 6, 1, 5, 6
        .DB 1, 153, 5, 1, 6, 6
        .DB 1, 154, 4, 1, 7, 6
        .DB 1, 155, 3, 2, 8, 6
        .DB 1, 159, 0, 1, 11, 6
        .DB 0
;
; The first list: the display start at 0, 0, the palette's cycling stopped, the sprites hidden
; (what a program before left); the images off screen: the sky's tile FILLed, the tiles and the
; sprites UPLOADed, the mask FILLed
; DISPLAY: 0, 0
:SETUP  .DB 7
        .DW 0, 0
; CYCLE: its 4 ranges stopped (0 frames a step)
        .DB 8, 0, 0, 1, 0, 0
        .DB 8, 1, 0, 1, 0, 0
        .DB 8, 2, 0, 1, 0, 0
        .DB 8, 3, 0, 1, 0, 0
; SPRITES: the 64 hidden
        .DB 9, 0, 64
        .DW :ZEROS
; FILL: tile 0, the sky
        .DB 1
        .DW 0, 208, 16, 16
        .DB $73
; UPLOAD: tiles 1-24 to the sheet, then the 6 sprites' images at row IMG_Y
        .DB 6
        .DW 16, 208, 16, 16, :ART+0, 16
        .DB 6
        .DW 32, 208, 16, 16, :ART+256, 16
        .DB 6
        .DW 48, 208, 16, 16, :ART+512, 16
        .DB 6
        .DW 64, 208, 16, 16, :ART+768, 16
        .DB 6
        .DW 80, 208, 16, 16, :ART+1024, 16
        .DB 6
        .DW 96, 208, 16, 16, :ART+1280, 16
        .DB 6
        .DW 112, 208, 16, 16, :ART+1536, 16
        .DB 6
        .DW 128, 208, 16, 16, :ART+1792, 16
        .DB 6
        .DW 144, 208, 16, 16, :ART+2048, 16
        .DB 6
        .DW 160, 208, 16, 16, :ART+2304, 16
        .DB 6
        .DW 176, 208, 16, 16, :ART+2560, 16
        .DB 6
        .DW 192, 208, 16, 16, :ART+2816, 16
        .DB 6
        .DW 208, 208, 16, 16, :ART+3072, 16
        .DB 6
        .DW 224, 208, 16, 16, :ART+3328, 16
        .DB 6
        .DW 240, 208, 16, 16, :ART+3584, 16
        .DB 6
        .DW 256, 208, 16, 16, :ART+3840, 16
        .DB 6
        .DW 272, 208, 16, 16, :ART+4096, 16
        .DB 6
        .DW 288, 208, 16, 16, :ART+4352, 16
        .DB 6
        .DW 304, 208, 16, 16, :ART+4608, 16
        .DB 6
        .DW 0, 224, 16, 16, :ART+4864, 16
        .DB 6
        .DW 16, 224, 16, 16, :ART+5120, 16
        .DB 6
        .DW 32, 224, 16, 16, :ART+5376, 16
        .DB 6
        .DW 48, 224, 16, 16, :ART+5632, 16
        .DB 6
        .DW 64, 224, 16, 16, :ART+5888, 16
        .DB 6
        .DW 0, :IMG_Y, 16, 16, :ART+6144, 16
        .DB 6
        .DW 16, :IMG_Y, 16, 16, :ART+6400, 16
        .DB 6
        .DW 32, :IMG_Y, 16, 16, :ART+6656, 16
        .DB 6
        .DW 48, :IMG_Y, 16, 16, :ART+6912, 16
        .DB 6
        .DW 64, :IMG_Y, 16, 16, :ART+7168, 16
        .DB 6
        .DW 80, :IMG_Y, 16, 16, :ART+7424, 16
; FILL: the mask's image, 16x200 black
        .DB 1
        .DW 0, 256, 16, 200
        .DB $6B
        .DB 0
;
; The palette: an entry, then red, green, blue; the entries the letters' codes
:COLOURS
        .DB $73, $5C, $94, $FC ; 's' sky
        .DB $6B, $00, $00, $00 ; 'k' black
        .DB $77, $FC, $FC, $FC ; 'w' white
        .DB $63, $C4, $E2, $FC ; 'c' cloud shade
        .DB $43, $80, $AC, $EC ; 'C' cloud edge
        .DB $6F, $C8, $4C, $0C ; 'o' brick
        .DB $62, $58, $20, $08 ; 'b' dark brown
        .DB $68, $FC, $A0, $44 ; 'h' brick light
        .DB $79, $FC, $BC, $00 ; 'y' gold
        .DB $75, $9C, $58, $28 ; 'u' used block
        .DB $6C, $C4, $C4, $C4 ; 'l' stone light
        .DB $6D, $84, $84, $84 ; 'm' stone
        .DB $44, $44, $44, $44 ; 'D' stone dark
        .DB $67, $00, $A8, $44 ; 'g' green
        .DB $47, $80, $D8, $60 ; 'G' light green
        .DB $64, $00, $58, $18 ; 'd' dark green
        .DB $42, $28, $60, $DC ; 'B' blue
        .DB $6E, $FC, $C8, $A0 ; 'n' skin
        .DB $70, $9C, $3C, $C8 ; 'p' purple
        .DB $50, $60, $18, $88 ; 'P' dark purple
;
; The images, 16x16, a byte a pixel ('.' the sprites' key colour): tiles 1-24, then the sprites
:ART
; 1: grass
        .STR "GGGGGGGGGGGGGGGG"
        .STR "GGgGGGGGgGGGGGgG"
        .STR "gggggGgggggggggg"
        .STR "dgdggdgggdggdgdg"
        .STR "bdbdbbdbdbbdbbdb"
        .STR "ohbohooohooooooo"
        .STR "oooooooooobooooo"
        .STR "oooboooooohobboo"
        .STR "obbohoboooooohoo"
        .STR "oohhoooobooooboo"
        .STR "oooooooooooooooo"
        .STR "ooobbooooooooooo"
        .STR "oooooooohooooooo"
        .STR "oooooooohooooooo"
        .STR "oohboooooooooooo"
        .STR "oohooooooooooboo"
; 2: dirt
        .STR "oooooooooohohoob"
        .STR "oooooboboobooooo"
        .STR "oooooooooooboooo"
        .STR "oobooooobooohooo"
        .STR "hohboooooohohooo"
        .STR "oooooooohoooooob"
        .STR "hooooooooooooooo"
        .STR "ooooooohbooooooo"
        .STR "oobooooooobooboo"
        .STR "ohooooooobbooobo"
        .STR "oooobooooooooooo"
        .STR "oooooooohooooooo"
        .STR "oohobooooooooboo"
        .STR "oooooooooooooooo"
        .STR "hooooooooooooooo"
        .STR "oobboboooobhoboo"
; 3: brick
        .STR "bbbbbbbbbbbbbbbb"
        .STR "hhhhhhhbhhhhhhhb"
        .STR "ooooooobooooooob"
        .STR "ooooooobooooooob"
        .STR "ooooooobooooooob"
        .STR "ooooooobooooooob"
        .STR "ooooooobooooooob"
        .STR "ooooooobooooooob"
        .STR "bbbbbbbbbbbbbbbb"
        .STR "hhhbhhhhhhhbhhhh"
        .STR "oooboooooooboooo"
        .STR "oooboooooooboooo"
        .STR "oooboooooooboooo"
        .STR "oooboooooooboooo"
        .STR "oooboooooooboooo"
        .STR "oooboooooooboooo"
; 4: question block
        .STR "bbbbbbbbbbbbbbbb"
        .STR "bhhhhhhhhhhhhhhb"
        .STR "bhbyyyyyyyyyybyb"
        .STR "bhyyyybbbbyyyyyb"
        .STR "bhyyybbyybbyyyyb"
        .STR "bhyyybbyybbyyyyb"
        .STR "bhyyyyyyybbyyyyb"
        .STR "bhyyyyyybbyyyyyb"
        .STR "bhyyyyybbyyyyyyb"
        .STR "bhyyyyybbyyyyyyb"
        .STR "bhyyyyyyyyyyyyyb"
        .STR "bhyyyyybbyyyyyyb"
        .STR "bhyyyyybbyyyyyyb"
        .STR "bhbyyyyyyyyyybyb"
        .STR "bhyyyyyyyyyyyyyb"
        .STR "bbbbbbbbbbbbbbbb"
; 5: used block
        .STR "bbbbbbbbbbbbbbbb"
        .STR "buuuuuuuuuuuuuub"
        .STR "bubuuuuuuuuuubub"
        .STR "buuuuuuuuuuuuuub"
        .STR "buuuuuuuuuuuuuub"
        .STR "buuuuuuuuuuuuuub"
        .STR "buuuuuuuuuuuuuub"
        .STR "buuuuuuuuuuuuuub"
        .STR "buuuuuuuuuuuuuub"
        .STR "buuuuuuuuuuuuuub"
        .STR "buuuuuuuuuuuuuub"
        .STR "buuuuuuuuuuuuuub"
        .STR "buuuuuuuuuuuuuub"
        .STR "bubuuuuuuuuuubub"
        .STR "buuuuuuuuuuuuuub"
        .STR "bbbbbbbbbbbbbbbb"
; 6: hard block
        .STR "lllllllllllllllD"
        .STR "llllllllllllllDD"
        .STR "llmmmmmmmmmmmmDD"
        .STR "llmmmmmmmmmmmmDD"
        .STR "llmmmmmmmmmDmmDD"
        .STR "llmmmDDmmmmmmmDD"
        .STR "llmmmmlmmmmmmmDD"
        .STR "llmmmmmmmmmmmmDD"
        .STR "llmmmmmmmmmmmmDD"
        .STR "llmmmmmmmDlmmmDD"
        .STR "llmmDmmmmmDmmmDD"
        .STR "llmmmlmmmmmmmmDD"
        .STR "llmmmmmmmmmmmmDD"
        .STR "llmmmmmmmmmmmmDD"
        .STR "lDDDDDDDDDDDDDDD"
        .STR "DDDDDDDDDDDDDDDD"
; 7: pipe top, left
        .STR "kkkkkkkkkkkkkkkk"
        .STR "kgggGGGGGGggGGgg"
        .STR "kgggGGGGGGggGGgg"
        .STR "kgggGGGGGGggGGgg"
        .STR "kgggGGGGGGggGGgg"
        .STR "kgggGGGGGGggGGgg"
        .STR "kgggGGGGGGggGGgg"
        .STR "kgggGGGGGGggGGgg"
        .STR "kgggGGGGGGggGGgg"
        .STR "kgggGGGGGGggGGgg"
        .STR "kgggGGGGGGggGGgg"
        .STR "kgggGGGGGGggGGgg"
        .STR "kgggGGGGGGggGGgg"
        .STR "kkkkkkkkkkkkkkkk"
        .STR "sskggGGGGGGgGGgg"
        .STR "sskggGGGGGGgGGgg"
; 8: pipe top, right
        .STR "kkkkkkkkkkkkkkkk"
        .STR "ggggggggddgddddk"
        .STR "ggggggggddgddddk"
        .STR "ggggggggddgddddk"
        .STR "ggggggggddgddddk"
        .STR "ggggggggddgddddk"
        .STR "ggggggggddgddddk"
        .STR "ggggggggddgddddk"
        .STR "ggggggggddgddddk"
        .STR "ggggggggddgddddk"
        .STR "ggggggggddgddddk"
        .STR "ggggggggddgddddk"
        .STR "ggggggggddgddddk"
        .STR "kkkkkkkkkkkkkkkk"
        .STR "gggggggdgddddkss"
        .STR "gggggggdgddddkss"
; 9: pipe, left
        .STR "sskggGGGGGGgGGgg"
        .STR "sskggGGGGGGgGGgg"
        .STR "sskggGGGGGGgGGgg"
        .STR "sskggGGGGGGgGGgg"
        .STR "sskggGGGGGGgGGgg"
        .STR "sskggGGGGGGgGGgg"
        .STR "sskggGGGGGGgGGgg"
        .STR "sskggGGGGGGgGGgg"
        .STR "sskggGGGGGGgGGgg"
        .STR "sskggGGGGGGgGGgg"
        .STR "sskggGGGGGGgGGgg"
        .STR "sskggGGGGGGgGGgg"
        .STR "sskggGGGGGGgGGgg"
        .STR "sskggGGGGGGgGGgg"
        .STR "sskggGGGGGGgGGgg"
        .STR "sskggGGGGGGgGGgg"
; 10: pipe, right
        .STR "gggggggdgddddkss"
        .STR "gggggggdgddddkss"
        .STR "gggggggdgddddkss"
        .STR "gggggggdgddddkss"
        .STR "gggggggdgddddkss"
        .STR "gggggggdgddddkss"
        .STR "gggggggdgddddkss"
        .STR "gggggggdgddddkss"
        .STR "gggggggdgddddkss"
        .STR "gggggggdgddddkss"
        .STR "gggggggdgddddkss"
        .STR "gggggggdgddddkss"
        .STR "gggggggdgddddkss"
        .STR "gggggggdgddddkss"
        .STR "gggggggdgddddkss"
        .STR "gggggggdgddddkss"
; 11: cloud, top left
        .STR "ssssssssssssssss"
        .STR "ssssssssssssssss"
        .STR "ssssssssssssssss"
        .STR "ssssssssssssssss"
        .STR "ssssssssssssssss"
        .STR "ssssssssssssssss"
        .STR "ssssssssssCsssss"
        .STR "ssssssssCCwCssss"
        .STR "ssssssCCwwwwCsss"
        .STR "sssssCwwwwwwCsss"
        .STR "ssssCwwwwwwwwCss"
        .STR "sssCwwwwwwwwwwCs"
        .STR "ssCwwwwwwwwwwwCs"
        .STR "ssCwwwwwwwwwwwwC"
        .STR "sCwwwwwwwwwwwwww"
        .STR "sCwwwwwwwwwwwwww"
; 12: cloud, top middle
        .STR "ssssssssssssssss"
        .STR "ssssssssssssssss"
        .STR "ssssssssssssssss"
        .STR "ssssssssssssssss"
        .STR "ssssssssssssssss"
        .STR "ssssssssssssssss"
        .STR "sssssCCCCCCsssss"
        .STR "ssssCwwwwwwCssss"
        .STR "sssCwwwwwwwwCsss"
        .STR "sssCwwwwwwwwCsss"
        .STR "ssCwwwwwwwwwwCss"
        .STR "sCwwwwwwwwwwwwCs"
        .STR "sCwwwwwwwwwwwwCs"
        .STR "CwwwwwwwwwwwwwwC"
        .STR "wwwwwwwwwwwwwwww"
        .STR "wwwwwwwwwwwwwwww"
; 13: cloud, top right
        .STR "ssssssssssssssss"
        .STR "ssssssssssssssss"
        .STR "ssssssssssssssss"
        .STR "ssssssssssssssss"
        .STR "ssssssssssssssss"
        .STR "ssssssssssssssss"
        .STR "sssssCssssssssss"
        .STR "ssssCwCCssssssss"
        .STR "sssCwwwwCCssssss"
        .STR "sssCwwwwwwCsssss"
        .STR "ssCwwwwwwwwCssss"
        .STR "sCwwwwwwwwwwCsss"
        .STR "sCwwwwwwwwwwwCss"
        .STR "CwwwwwwwwwwwwCss"
        .STR "wwwwwwwwwwwwwwCs"
        .STR "wwwwwwwwwwwwwwCs"
; 14: cloud, bottom left
        .STR "Cwwwwwwwwwwwwwww"
        .STR "Cwwwwwwwwwwwwwww"
        .STR "Cwwwwwwwwwwwwwww"
        .STR "Cwwwwwwwwwwwwwww"
        .STR "Cwwwwwwwwwwwwwww"
        .STR "Cwwwwwwwwwwwwwww"
        .STR "sCwwwwwwwwwwwwww"
        .STR "sCcccccccccccccc"
        .STR "ssCccccccccccccC"
        .STR "sssCCcccccccccCs"
        .STR "sssssCccccccCCss"
        .STR "ssssssCCCCCCssss"
        .STR "ssssssssssssssss"
        .STR "ssssssssssssssss"
        .STR "ssssssssssssssss"
        .STR "ssssssssssssssss"
; 15: cloud, bottom middle
        .STR "wwwwwwwwwwwwwwww"
        .STR "wwwwwwwwwwwwwwww"
        .STR "wwwwwwwwwwwwwwww"
        .STR "wwwwwwwwwwwwwwww"
        .STR "wwwwwwwwwwwwwwww"
        .STR "wwwwwwwwwwwwwwww"
        .STR "wwwwwwwwwwwwwwww"
        .STR "cccccccccccccccc"
        .STR "CccccccccccccccC"
        .STR "sCccccccccccccCs"
        .STR "ssCCccccccccCCss"
        .STR "ssssCCCCCCCCssss"
        .STR "ssssssssssssssss"
        .STR "ssssssssssssssss"
        .STR "ssssssssssssssss"
        .STR "ssssssssssssssss"
; 16: cloud, bottom right
        .STR "wwwwwwwwwwwwwwwC"
        .STR "wwwwwwwwwwwwwwwC"
        .STR "wwwwwwwwwwwwwwwC"
        .STR "wwwwwwwwwwwwwwwC"
        .STR "wwwwwwwwwwwwwwwC"
        .STR "wwwwwwwwwwwwwwwC"
        .STR "wwwwwwwwwwwwwwCs"
        .STR "ccccccccccccccCs"
        .STR "CccccccccccccCss"
        .STR "sCcccccccccCCsss"
        .STR "ssCCccccccCsssss"
        .STR "ssssCCCCCCssssss"
        .STR "ssssssssssssssss"
        .STR "ssssssssssssssss"
        .STR "ssssssssssssssss"
        .STR "ssssssssssssssss"
; 17: hill, left slope
        .STR "sssssssssssssssd"
        .STR "ssssssssssssssdg"
        .STR "sssssssssssssdgg"
        .STR "ssssssssssssdggg"
        .STR "sssssssssssdgggg"
        .STR "ssssssssssdggggg"
        .STR "sssssssssdgggggg"
        .STR "ssssssssdggggggg"
        .STR "sssssssdgggggggg"
        .STR "ssssssdggggggggg"
        .STR "sssssdgggggggggg"
        .STR "ssssdggggggggggg"
        .STR "sssdgggggggggggg"
        .STR "ssdggggggggggggg"
        .STR "sdgggggggggggggg"
        .STR "dggggggggggggggg"
; 18: hill, top
        .STR "ssssssssssssssss"
        .STR "ssssssssssssssss"
        .STR "ssssssssssssssss"
        .STR "ssssssssssssssss"
        .STR "ssssssssssssssss"
        .STR "ssssssddddssssss"
        .STR "sssssdggggdsssss"
        .STR "ssssdggggggdssss"
        .STR "ssssdggggggdssss"
        .STR "sssdggggggggdsss"
        .STR "sssdggggggggdsss"
        .STR "ssdggggggggggdss"
        .STR "ssdggggggggggdss"
        .STR "sdggggggggggggds"
        .STR "sdggggggggggggds"
        .STR "dggggggggggggggd"
; 19: hill, right slope
        .STR "dsssssssssssssss"
        .STR "gdssssssssssssss"
        .STR "ggdsssssssssssss"
        .STR "gggdssssssssssss"
        .STR "ggggdsssssssssss"
        .STR "gggggdssssssssss"
        .STR "ggggggdsssssssss"
        .STR "gggggggdssssssss"
        .STR "ggggggggdsssssss"
        .STR "gggggggggdssssss"
        .STR "ggggggggggdsssss"
        .STR "gggggggggggdssss"
        .STR "ggggggggggggdsss"
        .STR "gggggggggggggdss"
        .STR "ggggggggggggggds"
        .STR "gggggggggggggggd"
; 20: hill
        .STR "gggggggggggggggg"
        .STR "gggggggggggggggg"
        .STR "gggggggggggggggg"
        .STR "gggggggggggggggg"
        .STR "gggggggggggggggg"
        .STR "gggggggggggggggg"
        .STR "gggggggggggggggg"
        .STR "gggggggggggggggg"
        .STR "gggggggggggggggg"
        .STR "gggggggggggggggg"
        .STR "gggggggggggggggg"
        .STR "gggggggggggggggg"
        .STR "gggggggggggggggg"
        .STR "gggggggggggggggg"
        .STR "gggggggggggggggg"
        .STR "gggggggggggggggg"
; 21: hill, spots
        .STR "gggggggggggggggg"
        .STR "gggggggggggggggg"
        .STR "gggggggggggggggg"
        .STR "gggggggggggggggg"
        .STR "gggggdggggdggggg"
        .STR "gggggdggggdggggg"
        .STR "gggggdggggdggggg"
        .STR "gggggggggggggggg"
        .STR "gggggggggggggggg"
        .STR "gggggggggggggggg"
        .STR "gggggggggggggggg"
        .STR "gggggggggggggggg"
        .STR "gggggggggggggggg"
        .STR "gggggggggggggggg"
        .STR "gggggggggggggggg"
        .STR "gggggggggggggggg"
; 22: bush, left
        .STR "ssssssssssssssss"
        .STR "ssssssssssssssss"
        .STR "ssssssssssssssss"
        .STR "ssssssssssdsssss"
        .STR "ssssssssddgdssss"
        .STR "ssssssddGgggdsss"
        .STR "sssssdGGGggggdss"
        .STR "ssssdGGGGgggggds"
        .STR "sssdGGGGGgggggds"
        .STR "ssdGGGGGGggggggd"
        .STR "ssdGGGGGGggggggg"
        .STR "sdgggggggggggggg"
        .STR "sdgggggggggggggg"
        .STR "dggggggggggggggg"
        .STR "dggggggggggggggg"
        .STR "dggggggggggggggg"
; 23: bush, middle
        .STR "ssssssssssssssss"
        .STR "ssssssssssssssss"
        .STR "ssssssssssssssss"
        .STR "sssssddddddsssss"
        .STR "ssssdGGGGggdssss"
        .STR "sssdGGGGGgggdsss"
        .STR "ssdGGGGGGggggdss"
        .STR "sdGGGGGGGgggggds"
        .STR "sdGGGGGGGgggggds"
        .STR "dGGGGGGGGggggggd"
        .STR "GGGGGGGGGggggggg"
        .STR "gggggggggggggggg"
        .STR "gggggggggggggggg"
        .STR "gggggggggggggggg"
        .STR "gggggggggggggggg"
        .STR "gggggggggggggggg"
; 24: bush, right
        .STR "ssssssssssssssss"
        .STR "ssssssssssssssss"
        .STR "ssssssssssssssss"
        .STR "sssssdssssssssss"
        .STR "ssssdGddssssssss"
        .STR "sssdGGGGddssssss"
        .STR "ssdGGGGGGgdsssss"
        .STR "sdGGGGGGGggdssss"
        .STR "sdGGGGGGGgggdsss"
        .STR "dGGGGGGGGggggdss"
        .STR "GGGGGGGGGggggdss"
        .STR "ggggggggggggggds"
        .STR "ggggggggggggggds"
        .STR "gggggggggggggggd"
        .STR "gggggggggggggggd"
        .STR "gggggggggggggggd"
; s0: the hero standing
        .STR "................"
        .STR ".....BBBBBB....."
        .STR "....BBBBBBBB...."
        .STR "...BBBBBnnnnB..."
        .STR "...BBBBnnnnnn..."
        .STR "...BBBBnnnnkn..."
        .STR "...BBBBnnnnkn..."
        .STR "....BBBBnnnn...."
        .STR ".....yyyyyyy...."
        .STR "....BByyyyBBB..."
        .STR "...nBBBBBBBBBn.."
        .STR "...nBBBBBBBBBn.."
        .STR "....BBBBBBBBB..."
        .STR ".....BBB.BBB...."
        .STR ".....bbb.bbb...."
        .STR "....bbbb.bbbb..."
; s1: walking 1
        .STR "................"
        .STR ".....BBBBBB....."
        .STR "....BBBBBBBB...."
        .STR "...BBBBBnnnnB..."
        .STR "...BBBBnnnnnn..."
        .STR "...BBBBnnnnkn..."
        .STR "...BBBBnnnnkn..."
        .STR "....BBBBnnnn...."
        .STR ".....yyyyyyy...."
        .STR "....BByyyyBBBn.."
        .STR "..nBBBBBBBBBB..."
        .STR "....BBBBBBBBB..."
        .STR "....BBBBBBBBB..."
        .STR "...BBB....BBB..."
        .STR "..bbb......bbb.."
        .STR ".bbbb......bbbb."
; s2: walking 2
        .STR "................"
        .STR ".....BBBBBB....."
        .STR "....BBBBBBBB...."
        .STR "...BBBBBnnnnB..."
        .STR "...BBBBnnnnnn..."
        .STR "...BBBBnnnnkn..."
        .STR "...BBBBnnnnkn..."
        .STR "....BBBBnnnn...."
        .STR ".....yyyyyyy...."
        .STR "....BByyyyBBB..."
        .STR "....BBBBBBBBB..."
        .STR "....nBBBBBBBn..."
        .STR "....BBBBBBBBB..."
        .STR "......BBBB......"
        .STR "......bbbb......"
        .STR ".....bbbbbb....."
; s3: jumping
        .STR "................"
        .STR ".....BBBBBB....."
        .STR "....BBBBBBBB...."
        .STR "...BBBBBnnnnB..."
        .STR "...BBBBnnnnnn..."
        .STR "...BBBBnnnnkn..."
        .STR "...BBBBnnnnkn..."
        .STR "....BBBBnnnn...."
        .STR ".....yyyyyyy...."
        .STR ".n..BByyyyBBB.n."
        .STR ".nnBBBBBBBBBBnn."
        .STR "...BBBBBBBBBBB.."
        .STR "....BBBBBBBBB..."
        .STR "....BBB..BBB...."
        .STR "...bbb....bbb..."
        .STR "................"
; s4: a blob walking
        .STR "................"
        .STR "................"
        .STR "................"
        .STR "......pppp......"
        .STR "....pppppppp...."
        .STR "...pppppppppp..."
        .STR "..ppwwppppwwpp.."
        .STR "..pwwkwppwkwwp.."
        .STR ".ppwwkwppwkwwpp."
        .STR ".pppwwppppwwppp."
        .STR ".pppppppppppppp."
        .STR ".ppPPppppppPPpp."
        .STR "..pppppppppppp.."
        .STR "...pppppppppp..."
        .STR "...bb......bb..."
        .STR "..bbb......bbb.."
; s5: a blob squashed
        .STR "................"
        .STR "................"
        .STR "................"
        .STR "................"
        .STR "................"
        .STR "................"
        .STR "................"
        .STR "................"
        .STR "................"
        .STR "................"
        .STR "................"
        .STR "................"
        .STR "................"
        .STR "...pppppppppp..."
        .STR "..pwwkppppkwwp.."
        .STR ".bbbppppppppbbb."
.
