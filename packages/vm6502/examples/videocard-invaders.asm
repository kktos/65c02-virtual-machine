asm $4000
; Video card example: a space invaders proof of concept, all hardware sprites (see docs/apple2/VIDEOCARD.md).
; A formation of 24 aliens (4 rows of 6) marching left and right, a step down at each edge, faster
; as they fall; the player's ship at the bottom, its shot, the aliens' bombs. 29 sprites: 0-23 the
; aliens, 24 the ship, 25 its shot, 26-28 the bombs. One list a VBL sends their table.
;
; The hits are the card's: its sprite with sprite collision mask, read at each VBL. The shot's bit
; and an alien's: that alien is hit (its x checked against the shot's, a bomb passing over another
; alien sets its bit too); the ship's bit: a bomb or an alien hit it. An alien hit explodes (its
; entry's image the 3 explosion frames in turn), then is hidden.
;
; The images, 16x16, are reduced from a free pixel-art sheet: ASCII art, a byte a pixel as UPLOAD
; takes it, the palette entries of their letters set to their colours, '.' ($2E) the key colour.
; UPLOADed once, side by side off screen at VRAM (16 * n, 200). The shot and the bombs are FILLed
; there. The HUD's text is EXPANDed from glyphs of the card's font, a command a character.
;
; <- and -> move (the last arrow pressed goes on while a key is held: Space fires without
; stopping it), Space or Open-Apple fires, Esc quits: the sprites hidden, the //e's modes back.
; Game over: Space plays again.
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
:COLL_IX  EQU $C08D
:COLL_DAT EQU $C08E
; INTCXROM: read (bit 7 set: the //e's internal ROM at $C100-$CFFF), off, on
:RDCXROM  EQU $C015
:SLOTCX   EQU $C006
:INTCX    EQU $C007
; The keyboard: the last key (bit 7 a new one); AKD, bit 7 a key held down (read, the strobe
; cleared); PB0, Open-Apple; the speaker
:KBD      EQU $C000
:AKD      EQU $C010
:PB0      EQU $C061
:SPKR     EQU $C030
:LEFT     EQU $88
:RIGHT    EQU $95
:ESC      EQU $9B
:SPACE    EQU $A0
;
; The images' row in VRAM; their x: 0 the ship, 16-64 the aliens, 80-112 the explosion's frames,
; 128 the shot, 136 a bomb
:IMG_Y    EQU 200
:EXP1     EQU 80
:EXP2     EQU 96
:EXP3     EQU 112
; Colours: the palette's entries are their letters' codes; 0 the background
:WHITE    EQU $77
:YELLOW   EQU $79
:RED      EQU $72
;
; The sprites' table: 29 entries of 12 bytes, alien n's at TABLE + 12n; the ship's (24), the
; shot's (25), the bombs' (26-28)
:TABLE    EQU $7C00
:SHIP     EQU $7D20
:SHOT     EQU $7D2C
:BOMB0    EQU $7D38
; 384 bytes of 0: a table hiding sprites 0-31 (the only ones used)
:ZEROS    EQU $7E00
; The HUD's list, built by PRINT: an EXPAND a character
:PRTBUF   EQU $7800
; Variables
; The formation's x, 16 bits, biased by 128 (its screen x is FXL/FXH - 128 + 24 * column); its y;
; its way (0 right, 1 left); the frames to its next step; the aliens alive
:FXL      EQU $7B01
:FXH      EQU $7B02
:FY       EQU $7B03
:DIR      EQU $7B04
:MTICK    EQU $7B05
:NALIVE   EQU $7B06
; The arrow held (0 none, 1 left, 2 right); the ship's state (0 flying, then the frames since it
; was hit); its lives; the frames to the next bomb; the random number
:DIRKEY   EQU $7B07
:PSTATE   EQU $7B08
:LIVES    EQU $7B09
:BTICK    EQU $7B0A
:RND      EQU $7B0B
; The sprite with sprite masks read: C0 sprites 0-7 ... C3 sprites 24-31
:C0       EQU $7B0C
:C3       EQU $7B0F
; The score and the high score: 6 BCD digits, low byte first
:SCORE    EQU $7B10
:HISCORE  EQU $7B13
; 0 playing, 1 game over; the wave; temporaries; the leftmost and rightmost columns alive
:GSTATE   EQU $7B16
:WAVE     EQU $7B17
:CNT      EQU $7B18
:TMP      EQU $7B19
:TMP2     EQU $7B1A
:LC       EQU $7B1B
:RC       EQU $7B1C
; PRINT's x (16 bits), y, colour; the march's note; the digits' string (7 bytes)
:PRX      EQU $7B1D
:PRY      EQU $7B1F
:PRCOL    EQU $7B20
:NOTE     EQU $7B21
:DIGBUF   EQU $7B28
; The aliens' states: 0 gone, 1 alive, 2-13 exploding (the frames since it was hit)
:STATE    EQU $7B40
; Zero page: two pointers
:PTR      EQU $06
:PTR2     EQU $08
; The palette's entries COLOURS sets
:NCOLOURS EQU 16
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
        BEQ :NEWGAME
        JSR :QUIT
        JMP $FF3A
;
; A new game: the screen cleared, the stars, the HUD; the first wave, the ship
:NEWGAME
        LDA #<:BGLIST
        LDY #>:BGLIST
        JSR :RUN
        LDA #0
        STA :SCORE
        STA :SCORE+1
        STA :SCORE+2
        STA :GSTATE
        STA :WAVE
        LDA #3
        STA :LIVES
        LDX #0
        JSR :PRMSG
        LDX #1
        JSR :PRMSG
        LDX #2
        JSR :PRMSG
        JSR :SHOWSCORE
        JSR :SHOWHI
        JSR :SHOWLIVES
        JSR :NEWWAVE
        JSR :NEWSHIP
;
; A frame: wait for the VBL's start (its interrupt pending, enabled or not); the collision masks
; of the frame just shown read (each byte cleared as read); the game moved on; the table sent
:FRAME
:WAIT   JSR :RVBL
        BPL :WAIT
        ; Cleared, the interrupt kept off
        LDA #$80
        JSR :WVBL
        ; Bytes 0-3, sprite with sprite; 4-7, with the bitmap (the stars, the HUD), cleared unused
        LDA #0
        JSR :WCOLIX
        LDY #0
:RDMASK JSR :RCOLDT
        STA :C0,Y
        INY
        CPY #4
        BNE :RDMASK
        LDY #4
:CLMASK JSR :RCOLDT
        DEY
        BNE :CLMASK
        LDA :GSTATE
        BNE :OVER
        JSR :HITS
        JSR :INPUT
        BCS :QUITG
        JSR :SHOTS
        JSR :MARCH
        JSR :BLASTS
        JSR :DROP
        JSR :SHIPANIM
        JSR :CHECKEND
:SEND   LDA #<:FRAMELIST
        LDY #>:FRAMELIST
        JSR :RUN
        JMP :FRAME
; Game over: the blasts and the shots end; Space a new game, Esc quits
:OVER   JSR :BLASTS
        JSR :SHOTS
        JSR :SHIPANIM
        LDA :KBD
        BPL :SEND
        STA :AKD
        CMP #:ESC
        BEQ :QUITG
        CMP #:SPACE
        BNE :SEND
        JMP :NEWGAME
:QUITG  JMP :QUIT
;
; Esc: the sprites hidden, colour 0 black again, the //e's modes back
:QUIT   LDA #<:QUITLIST
        LDY #>:QUITLIST
        JSR :RUN
        LDA #0
        JSR :WPALIX
        JSR :WPALDT
        JSR :WPALDT
        JSR :WPALDT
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
:WCOLIX STA :COLL_IX
        RTS
:RCOLDT LDA :COLL_DAT
        RTS
:NIO    EQU 11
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
; The palette's entries from COLOURS, ZEROS cleared, the high score 0, the random seed;
; the shot's and the bombs' entries (their images, hidden)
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
        INY
        BNE :CLR
        STA :HISCORE
        STA :HISCORE+1
        STA :HISCORE+2
        LDA #$5A
        STA :RND
        LDY #11
:ENTS   LDA :SHOTENT,Y
        STA :SHOT,Y
        LDA :BOMBENT,Y
        STA :BOMB0,Y
        STA :BOMB0+12,Y
        STA :BOMB0+24,Y
        DEY
        BPL :ENTS
        RTS
;
; A new wave: the formation at the top (lower each wave), all alive, going right
:NEWWAVE
        LDA #220
        STA :FXL
        LDA #0
        STA :FXH
        STA :DIR
        STA :NOTE
        STA :SHOT+11
        STA :BOMB0+11
        STA :BOMB0+23
        STA :BOMB0+35
        LDX :WAVE
        CPX #5
        BCC :NW1
        LDX #5
:NW1    LDA :WAVEY,X
        STA :FY
        LDA #24
        STA :NALIVE
        LDA #1
        STA :MTICK
        LDA #60
        STA :BTICK
        ; The entries: their row's image, 16x16, key colour '.', VISIBLE
        LDX #0
:NWL    LDA #1
        STA :STATE,X
        JSR :SETPTR
        LDY :ROWOF,X
        LDA :ROWIMG,Y
        LDY #4
        STA (:PTR),Y
        INY
        LDA #0
        STA (:PTR),Y
        INY
        LDA #:IMG_Y
        STA (:PTR),Y
        INY
        LDA #0
        STA (:PTR),Y
        INY
        LDA #16
        STA (:PTR),Y
        INY
        STA (:PTR),Y
        INY
        LDA #$2E
        STA (:PTR),Y
        INY
        LDA #$80
        STA (:PTR),Y
        INX
        CPX #24
        BNE :NWL
        JMP :PLACE
;
; The ship, centred, flying
:NEWSHIP
        LDY #11
:NSL    LDA :SHIPENT,Y
        STA :SHIP,Y
        DEY
        BPL :NSL
        LDA #0
        STA :PSTATE
        STA :DIRKEY
        RTS
;
; PTR: alien X's entry (X kept)
:SETPTR LDA :ELO,X
        STA :PTR
        LDA :EHI,X
        STA :PTR+1
        RTS
;
; The aliens' positions from the formation's: x = FX - 128 + COLX, y = FY + ROWY
:PLACE  LDX #0
:PLL    JSR :SETPTR
        LDA :COLX,X
        CLC
        ADC :FXL
        STA :TMP
        LDA :FXH
        ADC #0
        STA :TMP2
        LDA :TMP
        SEC
        SBC #128
        LDY #0
        STA (:PTR),Y
        LDA :TMP2
        SBC #0
        INY
        STA (:PTR),Y
        LDA :ROWY,X
        CLC
        ADC :FY
        INY
        STA (:PTR),Y
        INX
        CPX #24
        BNE :PLL
        RTS
;
; The hits, from the masks: the shot with an alien alive, its x over the alien's (an alien
; exploding or gone is not hit again); the shot with a bomb; the ship with a bomb or an alien
:HITS   LDA :SHOT+11
        BPL :HPLAYER
        LDA :C3
        AND #$02
        BEQ :HPLAYER
        LDX #0
:HLOOP  LDA :STATE,X
        CMP #1
        BNE :HNEXT
        LDY :BYTEOF,X
        LDA :C0,Y
        AND :BITOF,X
        BEQ :HNEXT
        ; Its bit: the shot's x - the alien's, 0-15
        JSR :SETPTR
        LDY #0
        LDA :SHOT
        SEC
        SBC (:PTR),Y
        STA :TMP
        INY
        LDA :SHOT+1
        SBC (:PTR),Y
        BNE :HNEXT
        LDA :TMP
        CMP #16
        BCC :KILL
:HNEXT  INX
        CPX #24
        BNE :HLOOP
        ; No alien: a bomb (bits 2-4 of C3), both gone
        LDA :C3
        AND #$1C
        BEQ :HPLAYER
        JSR :HIDEB
        LDA #0
        STA :SHOT+11
:HPLAYER
        LDA :PSTATE
        BNE :HDONE
        LDA :C3
        AND #$01
        BEQ :HDONE
        LDA :C3
        JSR :HIDEB
        JMP :KILLSHIP
:HDONE  RTS
;
; Alien X hit: exploding, the shot gone, its points
:KILL   LDA #2
        STA :STATE,X
        LDA #0
        STA :SHOT+11
        DEC :NALIVE
        LDY #4
        LDA #:EXP1
        STA (:PTR),Y
        LDY :ROWOF,X
        LDA :PTS,Y
        JSR :ADDSCORE
        LDY #40
        JMP :NOISE
;
; The bombs whose bits are set in A (bits 2-4, as in C3) hidden
:HIDEB  STA :TMP
        LDA #0
        LSR :TMP
        LSR :TMP
        LSR :TMP
        BCC :HB1
        STA :BOMB0+11
:HB1    LSR :TMP
        BCC :HB2
        STA :BOMB0+23
:HB2    LSR :TMP
        BCC :HB3
        STA :BOMB0+35
:HB3    RTS
;
; The ship hit: exploding, a life less
:KILLSHIP
        LDA #1
        STA :PSTATE
        LDA #:EXP1
        STA :SHIP+4
        DEC :LIVES
        JSR :SHOWLIVES
        LDY #160
        JMP :NOISE
;
; The ship's explosion, then (90 frames after the hit) the next ship, or the game over
:SHIPANIM
        LDA :PSTATE
        BEQ :SHDONE
        CMP #255
        BEQ :SHDONE
        INC :PSTATE
        LDA :PSTATE
        LDX #:EXP2
        CMP #7
        BEQ :SHIMG
        LDX #:EXP3
        CMP #13
        BEQ :SHIMG
        CMP #19
        BEQ :SHHIDE
        CMP #90
        BNE :SHDONE
        LDA :GSTATE
        BNE :SHDONE
        LDA :LIVES
        BEQ :SHOVER
        JMP :NEWSHIP
:SHOVER JMP :GAMEOVER
:SHIMG  STX :SHIP+4
:SHDONE RTS
:SHHIDE LDA #0
        STA :SHIP+11
        RTS
;
; The keys: Esc, carry set. A new arrow: the way the ship goes while a key is held; Space fires.
; Open-Apple held fires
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
        JSR :FIRE
        ; The strobe cleared; nothing held, the ship stops
:INHELD BIT :AKD
        BMI :INPB
        LDA #0
        STA :DIRKEY
:INPB   LDA :PB0
        BPL :INDIR
        JSR :FIRE
:INDIR  LDA :PSTATE
        BNE :INOK
        LDA :DIRKEY
        CMP #1
        BEQ :INLEFT
        CMP #2
        BEQ :INRIGHT
:INOK   CLC
        RTS
; Left, 2 pixels, down to x 4
:INLEFT LDA :SHIP+1
        BNE :INL2
        LDA :SHIP
        CMP #6
        BCC :INOK
:INL2   LDA :SHIP
        SEC
        SBC #2
        STA :SHIP
        LDA :SHIP+1
        SBC #0
        STA :SHIP+1
        CLC
        RTS
; Right, 2 pixels, up to x 300
:INRIGHT
        LDA :SHIP+1
        BEQ :INR2
        LDA :SHIP
        CMP #43
        BCS :INOK
:INR2   LDA :SHIP
        CLC
        ADC #2
        STA :SHIP
        LDA :SHIP+1
        ADC #0
        STA :SHIP+1
        CLC
        RTS
;
; A shot from the ship's nose, if it flies and its shot is not already on the way
:FIRE   LDA :PSTATE
        BNE :FIDONE
        LDA :SHOT+11
        BMI :FIDONE
        LDA :SHIP
        CLC
        ADC #7
        STA :SHOT
        LDA :SHIP+1
        ADC #0
        STA :SHOT+1
        LDA #174
        STA :SHOT+2
        LDA #$80
        STA :SHOT+11
        LDX #12
        LDY #40
        JMP :SOUND
:FIDONE RTS
;
; The shot up 4 pixels a frame, gone under the HUD; the bombs down 2, gone at the bottom
:SHOTS  LDA :SHOT+11
        BPL :SHB
        LDA :SHOT+2
        SEC
        SBC #4
        STA :SHOT+2
        CMP #14
        BCS :SHB
        LDA #0
        STA :SHOT+11
:SHB    LDX #0
:SHBL   LDA :BOMB0+11,X
        BPL :SHBN
        LDA :BOMB0+2,X
        CLC
        ADC #2
        STA :BOMB0+2,X
        CMP #196
        BCC :SHBN
        LDA #0
        STA :BOMB0+11,X
:SHBN   TXA
        CLC
        ADC #12
        TAX
        CPX #36
        BNE :SHBL
        RTS
;
; The formation's step, every NALIVE / 4 + 1 frames (none while the ship explodes): 2 pixels
; its way; at the screen's edge (x 4 to 316, its columns alive), down 6 and the other way
:MARCH  LDA :PSTATE
        BNE :MDONE
        DEC :MTICK
        BEQ :MSTEP
:MDONE  RTS
:MSTEP
        LDA :NALIVE
        LSR
        LSR
        CLC
        ADC #1
        STA :MTICK
        JSR :EDGES
        LDA :DIR
        BNE :MLEFT
        ; Right: turns when FX + COLX(RC) + 2 > 428 (the right edge at 316)
        LDX :RC
        LDA :COLX,X
        CLC
        ADC :FXL
        STA :TMP
        LDA :FXH
        ADC #0
        CMP #1
        BCC :MRGO
        BNE :MTURN
        LDA :TMP
        CMP #$AB
        BCS :MTURN
:MRGO   LDA :FXL
        CLC
        ADC #2
        STA :FXL
        LDA :FXH
        ADC #0
        STA :FXH
        JMP :MPLACE
        ; Left: turns when FX + COLX(LC) - 2 < 132 (the left edge at 4)
:MLEFT  LDX :LC
        LDA :COLX,X
        CLC
        ADC :FXL
        STA :TMP
        LDA :FXH
        ADC #0
        BNE :MLGO
        LDA :TMP
        CMP #134
        BCC :MTURN
:MLGO   LDA :FXL
        SEC
        SBC #2
        STA :FXL
        LDA :FXH
        SBC #0
        STA :FXH
        JMP :MPLACE
:MTURN  LDA :DIR
        EOR #1
        STA :DIR
        LDA :FY
        CLC
        ADC #6
        STA :FY
:MPLACE JSR :PLACE
        ; The march's 4 notes, a short thump each step
        LDA :NOTE
        CLC
        ADC #1
        AND #3
        STA :NOTE
        TAY
        LDX :NOTES,Y
        LDY #6
        JMP :SOUND
;
; LC, RC: the leftmost and rightmost columns with an alien alive
:EDGES  LDX #0
:EDL    JSR :COLALIVE
        BCS :EDL2
        INX
        CPX #5
        BCC :EDL
:EDL2   STX :LC
        LDX #5
:EDR    JSR :COLALIVE
        BCS :EDR2
        DEX
        BNE :EDR
:EDR2   STX :RC
        RTS
; Column X: carry set if an alien of it is alive (Y used)
:COLALIVE
        TXA
        TAY
:CAL    LDA :STATE,Y
        CMP #1
        BEQ :CAYES
        TYA
        CLC
        ADC #6
        TAY
        CPY #24
        BCC :CAL
        CLC
        RTS
:CAYES  SEC
        RTS
;
; The aliens exploding: the next frame every 4, then hidden
:BLASTS LDX #0
:BLL    LDA :STATE,X
        CMP #2
        BCC :BLN
        INC :STATE,X
        LDA :STATE,X
        LDY #:EXP2
        CMP #6
        BEQ :BLIMG
        LDY #:EXP3
        CMP #10
        BEQ :BLIMG
        CMP #14
        BNE :BLN
        LDA #0
        STA :STATE,X
        JSR :SETPTR
        LDY #11
        LDA #0
        STA (:PTR),Y
        JMP :BLN
:BLIMG  JSR :SETPTR
        TYA
        LDY #4
        STA (:PTR),Y
:BLN    INX
        CPX #24
        BNE :BLL
        RTS
;
; A bomb every 16-47 frames, if one is free: from the lowest alien alive of a random column
:DROP   LDA :PSTATE
        BNE :DRDONE
        DEC :BTICK
        BNE :DRDONE
        JSR :RANDOM
        AND #31
        CLC
        ADC #16
        STA :BTICK
        LDY #0
:DRF    LDA :BOMB0+11,Y
        BPL :DRCOL
        TYA
        CLC
        ADC #12
        TAY
        CPY #36
        BNE :DRF
:DRDONE RTS
:DRCOL  STY :TMP2
        JSR :RANDOM
        AND #7
        CMP #6
        BCS :DRDONE
        ; From the bottom row up
        CLC
        ADC #18
        TAX
:DRA    LDA :STATE,X
        CMP #1
        BEQ :DRGO
        TXA
        SEC
        SBC #6
        TAX
        BCS :DRA
        RTS
        ; Under its middle: x + 7, y + 17
:DRGO   JSR :SETPTR
        LDX :TMP2
        LDY #0
        LDA (:PTR),Y
        CLC
        ADC #7
        STA :BOMB0,X
        INY
        LDA (:PTR),Y
        ADC #0
        STA :BOMB0+1,X
        INY
        LDA (:PTR),Y
        CLC
        ADC #17
        STA :BOMB0+2,X
        LDA #$80
        STA :BOMB0+11,X
        RTS
;
; The wave's end: an alien alive down at the ship's row, the game over; none alive and the
; blasts over, the next wave
:CHECKEND
        ; Not after a game over this frame (the aliens hidden: no wave next)
        LDA :GSTATE
        BNE :CEDONE
        LDX #23
:CEL    LDA :STATE,X
        CMP #1
        BEQ :CEROW
        DEX
        BPL :CEL
        LDX #23
:CEB    LDA :STATE,X
        BNE :CEDONE
        DEX
        BPL :CEB
        INC :WAVE
        JMP :NEWWAVE
        ; The lowest alive (the last in the table): its bottom at the ship's top (180)
:CEROW  LDA :ROWY,X
        CLC
        ADC :FY
        CMP #164
        BCC :CEDONE
        JSR :KILLSHIP
        LDA #0
        STA :LIVES
        JSR :SHOWLIVES
        JMP :GAMEOVER
:CEDONE RTS
;
; Game over: the high score, the screen cleared of the aliens, the messages
:GAMEOVER
        LDA #1
        STA :GSTATE
        LDA :SCORE+2
        CMP :HISCORE+2
        BCC :GONOHI
        BNE :GOHI
        LDA :SCORE+1
        CMP :HISCORE+1
        BCC :GONOHI
        BNE :GOHI
        LDA :SCORE
        CMP :HISCORE
        BCC :GONOHI
:GOHI   LDA :SCORE
        STA :HISCORE
        LDA :SCORE+1
        STA :HISCORE+1
        LDA :SCORE+2
        STA :HISCORE+2
        JSR :SHOWHI
        ; The aliens, the shot and the bombs hidden, the messages clear
:GONOHI LDX #23
:GOHIDE LDA #0
        STA :STATE,X
        JSR :SETPTR
        LDY #11
        LDA #0
        STA (:PTR),Y
        DEX
        BPL :GOHIDE
        STA :SHOT+11
        STA :BOMB0+11
        STA :BOMB0+23
        STA :BOMB0+35
        LDX #3
        JSR :PRMSG
        LDX #4
        JMP :PRMSG
;
; A to the score (BCD), shown
:ADDSCORE
        SED
        CLC
        ADC :SCORE
        STA :SCORE
        LDA :SCORE+1
        ADC #0
        STA :SCORE+1
        LDA :SCORE+2
        ADC #0
        STA :SCORE+2
        CLD
;
; The score, the high score, the lives: their digits printed
:SHOWSCORE
        LDX #2
        JSR :BCD6
        LDA #56
        JMP :PRDIG
:SHOWHI LDX #5
        JSR :BCD6
        LDA #160
        JMP :PRDIG
:SHOWLIVES
        LDA :LIVES
        ORA #$30
        STA :DIGBUF
        LDA #0
        STA :DIGBUF+1
        ; x 296
        LDA #40
        STA :PRX
        LDA #1
        STA :PRX+1
        JMP :PRDIG2
;
; The digits' string at x A, on the HUD's line, yellow
:PRDIG  STA :PRX
        LDA #0
        STA :PRX+1
:PRDIG2 LDA #2
        STA :PRY
        LDA #:YELLOW
        STA :PRCOL
        LDA #<:DIGBUF
        STA :PTR2
        LDA #>:DIGBUF
        STA :PTR2+1
        JMP :PRINT
; The 6 digits of the BCD number whose high byte is SCORE + X, in DIGBUF
:BCD6   LDY #0
:B6L    LDA :SCORE,X
        LSR
        LSR
        LSR
        LSR
        ORA #$30
        STA :DIGBUF,Y
        INY
        LDA :SCORE,X
        AND #$0F
        ORA #$30
        STA :DIGBUF,Y
        INY
        DEX
        CPY #6
        BNE :B6L
        LDA #0
        STA :DIGBUF,Y
        RTS
;
; Message X: its text, x, y, colour from the MSG tables
:PRMSG  LDA :MSGLO,X
        STA :PTR2
        LDA :MSGHI,X
        STA :PTR2+1
        LDA :MSGX,X
        STA :PRX
        LDA #0
        STA :PRX+1
        LDA :MSGY,X
        STA :PRY
        LDA :MSGC,X
        STA :PRCOL
;
; The string at PTR2 (ASCII $20-$5A, 0 at its end) at PRX, PRY in PRCOL on colour 0: a list
; of an EXPAND a character (its glyph, 8x8, a byte a row), run
:PRINT  LDA #<:PRTBUF
        STA :PTR
        LDA #>:PRTBUF
        STA :PTR+1
        LDA #0
        STA :CNT
:PRC    LDY :CNT
        LDA (:PTR2),Y
        BNE :PRGLYPH
        JMP :PREND
:PRGLYPH
        ; Its glyph: FONT + (c - $20) * 8
        SEC
        SBC #$20
        STA :TMP
        LDA #0
        STA :TMP2
        ASL :TMP
        ROL :TMP2
        ASL :TMP
        ROL :TMP2
        ASL :TMP
        ROL :TMP2
        LDA :TMP
        CLC
        ADC #<:FONT
        STA :TMP
        LDA :TMP2
        ADC #>:FONT
        STA :TMP2
        ; EXPAND x, y, 8, 8, the glyph, pitch 1, PRCOL on 0, opaque
        LDY #0
        LDA #5
        STA (:PTR),Y
        INY
        LDA :PRX
        STA (:PTR),Y
        INY
        LDA :PRX+1
        STA (:PTR),Y
        INY
        LDA :PRY
        STA (:PTR),Y
        INY
        LDA #0
        STA (:PTR),Y
        INY
        LDA #8
        STA (:PTR),Y
        INY
        LDA #0
        STA (:PTR),Y
        INY
        LDA #8
        STA (:PTR),Y
        INY
        LDA #0
        STA (:PTR),Y
        INY
        LDA :TMP
        STA (:PTR),Y
        INY
        LDA :TMP2
        STA (:PTR),Y
        INY
        LDA #1
        STA (:PTR),Y
        INY
        LDA #0
        STA (:PTR),Y
        INY
        LDA :PRCOL
        STA (:PTR),Y
        INY
        LDA #0
        STA (:PTR),Y
        INY
        STA (:PTR),Y
        ; The next command, the next character's x
        LDA :PTR
        CLC
        ADC #16
        STA :PTR
        BCC :PRC1
        INC :PTR+1
:PRC1   LDA :PRX
        CLC
        ADC #8
        STA :PRX
        BCC :PRC2
        INC :PRX+1
:PRC2   INC :CNT
        JMP :PRC
:PREND  LDY #0
        TYA
        STA (:PTR),Y
        LDA #<:PRTBUF
        LDY #>:PRTBUF
        JMP :RUN
;
; An 8-bit random number (a Galois LFSR, x^8 + x^4 + x^3 + x^2 + 1)
:RANDOM LDA :RND
        ASL
        BCC :RNDOK
        EOR #$1D
:RNDOK  STA :RND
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
; Noise: Y clicks at random delays
:NOISE  JSR :RANDOM
        AND #$3F
        TAX
        INX
:NSD    DEX
        BNE :NSD
        LDA :SPKR
        DEY
        BNE :NOISE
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
; The first list: the display start at 0, 0, the palette's cycling stopped, the sprites hidden
; (what a program before left); the images off screen: UPLOADed, the shot and the bomb FILLed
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
; UPLOAD: the 8 images, 16x16 each, one after the other in memory (pitch 16)
        .DB 6
        .DW 0, :IMG_Y, 16, 16, :IMAGES, 16
        .DB 6
        .DW 16, :IMG_Y, 16, 16, :IMAGES+256, 16
        .DB 6
        .DW 32, :IMG_Y, 16, 16, :IMAGES+512, 16
        .DB 6
        .DW 48, :IMG_Y, 16, 16, :IMAGES+768, 16
        .DB 6
        .DW 64, :IMG_Y, 16, 16, :IMAGES+1024, 16
        .DB 6
        .DW 80, :IMG_Y, 16, 16, :IMAGES+1280, 16
        .DB 6
        .DW 96, :IMG_Y, 16, 16, :IMAGES+1536, 16
        .DB 6
        .DW 112, :IMG_Y, 16, 16, :IMAGES+1792, 16
; FILL: the shot, 2x6 yellow; the bomb, 2x6, white and red
        .DB 1
        .DW 128, :IMG_Y, 2, 6
        .DB :YELLOW
        .DB 1
        .DW 136, :IMG_Y, 1, 6
        .DB :WHITE
        .DB 1
        .DW 137, :IMG_Y, 1, 6
        .DB :RED
        .DB 0
;
; The list of each frame: the 29 sprites, shown from the next VBL
:FRAMELIST
        .DB 9, 0, 29
        .DW :TABLE
        .DB 0
;
; The last list: sprites 0-31 hidden
:QUITLIST
        .DB 9, 0, 32
        .DW :ZEROS
        .DB 0
;
; The entries copied at the start: the ship (x 152, y 180, image 0); the shot (image at 128),
; a bomb (at 136): hidden, their positions set as they go
:SHIPENT
        .DW 152, 180, 0, :IMG_Y
        .DB 16, 16, $2E, $80
:SHOTENT
        .DW 0, 0, 128, :IMG_Y
        .DB 2, 6, $2E, 0
:BOMBENT
        .DW 0, 0, 136, :IMG_Y
        .DB 2, 6, $2E, 0
;
; A row's image's x in VRAM (octopus, crab, saucer, bug), its points (BCD)
:ROWIMG .DB 16, 32, 48, 64
:PTS    .DB $30, $20, $20, $10
; The march's notes (the delay between clicks); the formation's y at each wave's start
:NOTES  .DB 180, 160, 140, 160
:WAVEY  .DB 22, 28, 34, 40, 46, 52
;
; The messages: SCORE, HI, LIVES, GAME OVER, the keys
:MSGLO  .DB <:M0, <:M1, <:M2, <:M3, <:M4
:MSGHI  .DB >:M0, >:M1, >:M2, >:M3, >:M4
:MSGX   .DB 8, 136, 248, 124, 44
:MSGY   .DB 2, 2, 2, 96, 112
:MSGC   .DB :WHITE, :WHITE, :WHITE, :RED, :YELLOW
:M0     .STR "SCORE"
        .DB 0
:M1     .STR "HI"
        .DB 0
:M2     .STR "LIVES"
        .DB 0
:M3     .STR "GAME OVER"
        .DB 0
:M4     .STR "SPACE: PLAY AGAIN   ESC: QUIT"
        .DB 0
;
; Per alien (n = row * 6 + column): its entry's address; its x and y in the formation; its row;
; its bit and byte in the masks (C0-C2)
:ELO    .DB $00, $0C, $18, $24, $30, $3C, $48, $54, $60, $6C, $78, $84
        .DB $90, $9C, $A8, $B4, $C0, $CC, $D8, $E4, $F0, $FC, $08, $14
:EHI    .DB $7C, $7C, $7C, $7C, $7C, $7C, $7C, $7C, $7C, $7C, $7C, $7C
        .DB $7C, $7C, $7C, $7C, $7C, $7C, $7C, $7C, $7C, $7C, $7D, $7D
:COLX   .DB 0, 24, 48, 72, 96, 120, 0, 24, 48, 72, 96, 120
        .DB 0, 24, 48, 72, 96, 120, 0, 24, 48, 72, 96, 120
:ROWY   .DB 0, 0, 0, 0, 0, 0, 20, 20, 20, 20, 20, 20
        .DB 40, 40, 40, 40, 40, 40, 60, 60, 60, 60, 60, 60
:ROWOF  .DB 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1
        .DB 2, 2, 2, 2, 2, 2, 3, 3, 3, 3, 3, 3
:BITOF  .DB $01, $02, $04, $08, $10, $20, $40, $80, $01, $02, $04, $08
        .DB $10, $20, $40, $80, $01, $02, $04, $08, $10, $20, $40, $80
:BYTEOF .DB 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1
        .DB 1, 1, 1, 1, 2, 2, 2, 2, 2, 2, 2, 2
;
; The palette: an entry, then red, green, blue. 0 the background (the sheet's), the stars'
; colours (S, T), the images' letters
:COLOURS .DB $00, $16, $0D, $20 ; 0 the background
        .DB $53, $5A, $1E, $6E ; 'S' a star, purple
        .DB $54, $8C, $8C, $B4 ; 'T' a star, pale
.DB $42, $02, $92, $D0 ; 'B' blue
        .DB $44, $3A, $7F, $2B ; 'D' dark green
        .DB $47, $96, $BD, $38 ; 'G' green
        .DB $52, $9E, $32, $32 ; 'R' dark red
        .DB $62, $5C, $A8, $D8 ; 'b' light blue
        .DB $64, $5D, $5E, $5D ; 'd' dark grey
        .DB $67, $B3, $B2, $B3 ; 'g' light grey
        .DB $6D, $92, $91, $91 ; 'm' grey
        .DB $6F, $F1, $C0, $55 ; 'o' orange
        .DB $70, $89, $36, $89 ; 'p' purple
        .DB $72, $DF, $43, $49 ; 'r' red
        .DB $77, $FD, $FD, $FA ; 'w' white
        .DB $79, $FC, $E8, $79 ; 'y' yellow
;
; Each new game's list: the bitmap cleared, the stars (a FILL of 1x1 each), the HUD's line
:BGLIST .DB 1
        .DW 0, 0, 320, 200
        .DB 0
        .DB 1
        .DW 80, 61, 1, 1
        .DB $53
        .DB 1
        .DW 100, 85, 1, 1
        .DB $53
        .DB 1
        .DW 300, 155, 1, 1
        .DB $53
        .DB 1
        .DW 167, 189, 1, 1
        .DB $54
        .DB 1
        .DW 188, 68, 1, 1
        .DB $53
        .DB 1
        .DW 37, 148, 1, 1
        .DB $53
        .DB 1
        .DW 241, 114, 1, 1
        .DB $53
        .DB 1
        .DW 299, 176, 1, 1
        .DB $53
        .DB 1
        .DW 313, 18, 1, 1
        .DB $54
        .DB 1
        .DW 179, 155, 1, 1
        .DB $53
        .DB 1
        .DW 262, 144, 1, 1
        .DB $53
        .DB 1
        .DW 124, 176, 1, 1
        .DB $53
        .DB 1
        .DW 211, 87, 1, 1
        .DB $53
        .DB 1
        .DW 314, 171, 1, 1
        .DB $54
        .DB 1
        .DW 66, 55, 1, 1
        .DB $53
        .DB 1
        .DW 99, 118, 1, 1
        .DB $54
        .DB 1
        .DW 262, 72, 1, 1
        .DB $53
        .DB 1
        .DW 270, 187, 1, 1
        .DB $53
        .DB 1
        .DW 161, 173, 1, 1
        .DB $53
        .DB 1
        .DW 127, 196, 1, 1
        .DB $53
        .DB 1
        .DW 181, 72, 1, 1
        .DB $53
        .DB 1
        .DW 262, 49, 1, 1
        .DB $53
        .DB 1
        .DW 237, 57, 1, 1
        .DB $54
        .DB 1
        .DW 12, 64, 1, 1
        .DB $53
        .DB 1
        .DW 308, 50, 1, 1
        .DB $53
        .DB 1
        .DW 22, 173, 1, 1
        .DB $53
        .DB 1
        .DW 243, 30, 1, 1
        .DB $53
        .DB 1
        .DW 79, 196, 1, 1
        .DB $53
        .DB 1
        .DW 107, 39, 1, 1
        .DB $53
        .DB 1
        .DW 20, 189, 1, 1
        .DB $54
        .DB 1
        .DW 85, 154, 1, 1
        .DB $54
        .DB 1
        .DW 143, 44, 1, 1
        .DB $54
        .DB 1
        .DW 122, 49, 1, 1
        .DB $54
        .DB 1
        .DW 6, 148, 1, 1
        .DB $53
        .DB 1
        .DW 51, 188, 1, 1
        .DB $53
        .DB 1
        .DW 286, 86, 1, 1
        .DB $53
        .DB 1
        .DW 215, 140, 1, 1
        .DB $53
        .DB 1
        .DW 195, 158, 1, 1
        .DB $53
        .DB 1
        .DW 279, 51, 1, 1
        .DB $53
        .DB 1
        .DW 85, 175, 1, 1
        .DB $53
        .DB 1
        .DW 0, 12, 320, 1
        .DB $64
        .DB 0
;
; The images, 16x16, a byte a pixel, '.' the key colour
; 0: the player's ship
:IMAGES .STR ".......gg......."
        .STR ".....ggBggg....."
        .STR ".....ggBBgg....."
        .STR "....ggBBBBgg...."
        .STR "...gggddddggg..."
        .STR "..ggggddddgggg.."
        .STR ".gggggggggggggg."
        .STR "gggggggggggggggg"
        .STR "gggggggggggggggg"
        .STR "gggggggggggggggg"
        .STR "gggggddddddggggg"
        .STR "gggg........gggg"
        .STR "gggg..orro..gggg"
        .STR "ggg...orro...ggg"
        .STR "g.....oooo.....g"
        .STR "g......oo......g"
; 1: an octopus, 30 points
        .STR "......rrrr......"
        .STR "......rrrr......"
        .STR "....rrrrrrrr...."
        .STR "....RRRrrRRR...."
        .STR "...rrRRRRRRrr..."
        .STR "..rrwdwwwwdwrr.."
        .STR "...rwdwwwwdwr..."
        .STR "..rrrrrrrrrrrr.."
        .STR ".rrrrrrrrrrrrrr."
        .STR "..rrrrrrrrrrrr.."
        .STR "..R..R....R..R.."
        .STR ".rR.rr....Rr.Rr."
        .STR ".r..rr....rr..r."
        .STR ".r..rr....rr..r."
        .STR "..R..R....R..R.."
        .STR "..R..R....R..R.."
; 2: a crab, 20 points
        .STR "................"
        .STR ".gg..........gg."
        .STR ".gp.d......d.pg."
        .STR ".gppddddddddppg."
        .STR "..gppggggggppg.."
        .STR "...gpggggggpg..."
        .STR "....gppggppg...."
        .STR "...gggppppggg..."
        .STR "...gggpppgggg..."
        .STR ".gggggggggggggg."
        .STR ".gggggddddggggg."
        .STR "gg...gddddg...gg"
        .STR "gg...gggggg...gg"
        .STR "gg.....gg.....gg"
        .STR "gg............gg"
        .STR "................"
; 3: a saucer, 20 points
        .STR "................"
        .STR "................"
        .STR ".....BBBBBB....."
        .STR "....BBbbbBB....."
        .STR "...BbbbbBBBBB..."
        .STR "...BBBBBBBBBB..."
        .STR "..gggggggggggg.."
        .STR ".mddmmmddmmmddm."
        .STR "mdBBdmdBBdmdBBdm"
        .STR ".mddmmmddmmmddm."
        .STR "..gggggggggggg.."
        .STR "...mmmmmmmmmm..."
        .STR "...ddddddddd...."
        .STR "................"
        .STR "................"
        .STR "................"
; 4: a bug, 10 points
        .STR ".GGG........GG.."
        .STR "..GG........GG.."
        .STR "...GG......GG..."
        .STR "...GG.GGG.GGG..."
        .STR "....GGGGG.GG...."
        .STR "....wwGGGGwD...."
        .STR "....wwGGGGwD...."
        .STR "....GGwwwwGD...."
        .STR "....GGwwwwGD...."
        .STR "....GGDDDDGD...."
        .STR "...GGG....GGG..."
        .STR "...GGG....GGG..."
        .STR "..GGGG....G.GG.."
        .STR "..G.GG....G.GG.."
        .STR "....GG....G....."
        .STR "..........G....."
; 5: explosion 1
        .STR ".......g.....g.."
        .STR "......rg........"
        .STR "......r..r......"
        .STR ".........r.r...."
        .STR "..g..rooyoo....."
        .STR "......oyyyo....."
        .STR "....rryywyyr...."
        .STR "...gg.oyyyo..g.."
        .STR "......royor....."
        .STR ".....r.ororr...."
        .STR ".....r..r..r...."
        .STR "...g............"
        .STR "..........g....."
        .STR "..........g....."
        .STR "........g......."
        .STR "................"
; 6: explosion 2
        .STR ".....g.....gg..."
        .STR "....rg.........."
        .STR "....r..........."
        .STR ".......rr.r...gg"
        .STR "g.rrooyooorrr..."
        .STR "....oyyyoororr.."
        .STR "...ryywyyyooo..."
        .STR "...ryywyyyyoo..g"
        .STR ".gg.oyyyyyyyo..."
        .STR "....royyywyyyr.."
        .STR "..rrrrrryyyyo.gg"
        .STR ".gg.ryyyoyoor..."
        .STR "....orrrorrrrr.."
        .STR ".............r.."
        .STR "......g..g......"
        .STR "................"
; 7: explosion 3
        .STR ".....g....gg...."
        .STR "....r.......r..."
        .STR ".......r.r...g.."
        .STR ".g.rooyoorrr...."
        .STR "....oyyyororr..."
        .STR "...ryywyyyoo...."
        .STR "..g.oyyyyyyo...g"
        .STR "r...royyywyyr..."
        .STR "...rrryryyyo...."
        .STR "..g..orryyor..gg"
        .STR ".....rryyyrrr.r."
        .STR "....r.yywyy....."
        .STR "......ryyyr....."
        .STR ".g....rryro....."
        .STR "....g.yr.r.r.g.."
        .STR "........g..r...."
;
; The glyphs $20-$5A (space to Z), 8 bytes each: the card's font (video.card.font.ts), bit 7 the left dot
:FONT   .DB $00,$00,$00,$00,$00,$00,$00,$00  ; space
        .DB $10,$10,$10,$10,$10,$00,$10,$00  ; !
        .DB $28,$28,$28,$00,$00,$00,$00,$00  ; "
        .DB $28,$28,$7C,$28,$7C,$28,$28,$00  ; #
        .DB $10,$3C,$50,$38,$14,$78,$10,$00  ; $
        .DB $60,$64,$08,$10,$20,$4C,$0C,$00  ; %
        .DB $20,$50,$50,$20,$54,$48,$34,$00  ; &
        .DB $10,$10,$10,$00,$00,$00,$00,$00  ; '
        .DB $10,$20,$40,$40,$40,$20,$10,$00  ; (
        .DB $10,$08,$04,$04,$04,$08,$10,$00  ; )
        .DB $10,$54,$38,$10,$38,$54,$10,$00  ; *
        .DB $00,$10,$10,$7C,$10,$10,$00,$00  ; +
        .DB $00,$00,$00,$00,$10,$10,$20,$00  ; ,
        .DB $00,$00,$00,$7C,$00,$00,$00,$00  ; -
        .DB $00,$00,$00,$00,$00,$00,$10,$00  ; .
        .DB $00,$04,$08,$10,$20,$40,$00,$00  ; /
        .DB $38,$44,$4C,$54,$64,$44,$38,$00  ; 0
        .DB $10,$30,$10,$10,$10,$10,$38,$00  ; 1
        .DB $38,$44,$04,$18,$20,$40,$7C,$00  ; 2
        .DB $7C,$04,$08,$18,$04,$44,$38,$00  ; 3
        .DB $08,$18,$28,$48,$7C,$08,$08,$00  ; 4
        .DB $7C,$40,$78,$04,$04,$44,$38,$00  ; 5
        .DB $1C,$20,$40,$78,$44,$44,$38,$00  ; 6
        .DB $7C,$04,$08,$10,$20,$20,$20,$00  ; 7
        .DB $38,$44,$44,$38,$44,$44,$38,$00  ; 8
        .DB $38,$44,$44,$3C,$04,$08,$70,$00  ; 9
        .DB $00,$00,$10,$00,$10,$00,$00,$00  ; :
        .DB $00,$00,$10,$00,$10,$10,$20,$00  ; ;
        .DB $08,$10,$20,$40,$20,$10,$08,$00  ; <
        .DB $00,$00,$7C,$00,$7C,$00,$00,$00  ; =
        .DB $20,$10,$08,$04,$08,$10,$20,$00  ; >
        .DB $38,$44,$08,$10,$10,$00,$10,$00  ; ?
        .DB $38,$44,$54,$5C,$58,$40,$3C,$00  ; @
        .DB $10,$28,$44,$44,$7C,$44,$44,$00  ; A
        .DB $78,$44,$44,$78,$44,$44,$78,$00  ; B
        .DB $38,$44,$40,$40,$40,$44,$38,$00  ; C
        .DB $78,$44,$44,$44,$44,$44,$78,$00  ; D
        .DB $7C,$40,$40,$78,$40,$40,$7C,$00  ; E
        .DB $7C,$40,$40,$78,$40,$40,$40,$00  ; F
        .DB $3C,$40,$40,$40,$4C,$44,$3C,$00  ; G
        .DB $44,$44,$44,$7C,$44,$44,$44,$00  ; H
        .DB $38,$10,$10,$10,$10,$10,$38,$00  ; I
        .DB $04,$04,$04,$04,$04,$44,$38,$00  ; J
        .DB $44,$48,$50,$60,$50,$48,$44,$00  ; K
        .DB $40,$40,$40,$40,$40,$40,$7C,$00  ; L
        .DB $44,$6C,$54,$54,$44,$44,$44,$00  ; M
        .DB $44,$44,$64,$54,$4C,$44,$44,$00  ; N
        .DB $38,$44,$44,$44,$44,$44,$38,$00  ; O
        .DB $78,$44,$44,$78,$40,$40,$40,$00  ; P
        .DB $38,$44,$44,$44,$54,$48,$34,$00  ; Q
        .DB $78,$44,$44,$78,$50,$48,$44,$00  ; R
        .DB $38,$44,$40,$38,$04,$44,$38,$00  ; S
        .DB $7C,$10,$10,$10,$10,$10,$10,$00  ; T
        .DB $44,$44,$44,$44,$44,$44,$38,$00  ; U
        .DB $44,$44,$44,$44,$44,$28,$10,$00  ; V
        .DB $44,$44,$44,$54,$54,$6C,$44,$00  ; W
        .DB $44,$44,$28,$10,$28,$44,$44,$00  ; X
        .DB $44,$44,$28,$10,$10,$10,$10,$00  ; Y
        .DB $7C,$04,$08,$10,$20,$40,$7C,$00  ; Z
.
