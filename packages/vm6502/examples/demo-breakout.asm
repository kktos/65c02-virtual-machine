asm $4000
; BREAKOUT: a breakout in stereo, the video card and the sound card together, the AppleMouse too
; (see docs/apple2/DEMOS.md, docs/apple2/VIDEOCARD.md, docs/apple2/SOUNDCARD.md).
;   - the wall: 8 rows of 16 bricks (16x8, drawn 15x7) in the bitmap, each row textured by PAT8
;     (4 patterns, 2 colours a row); a brick hit is a FILL of colour 0
;   - the ball (sprite 0, 6x6) and the paddle (sprite 1, 32x6): the hits are the card's collision
;     masks, read at each VBL: the ball with the bitmap (a brick), the ball with a sprite (the
;     paddle). The masks say when, the ball's position says which brick
;   - the sounds: each panned to the ball's x (the field is 256 wide: its x is the pan), a brick's
;     pitch by its row (a pentatonic scale, the top row the highest), the paddle lower, the walls
;     a tick (PLAY's offset: the sample's quiet end); the ball lost, a falling tone (SET its rate
;     and its volume a frame); the wall cleared, a chord across the stereo
;   - the samples built by the 6502: a decaying square (2048 frames) and a square cycle (32,
;     looped), UPLOADed to the sound card's RAM at $F0000 (far above a song's), SAMPLE 50-51
;
; The masks' lag: the table sent at a frame is shown from the next VBL, its collisions found at
; the one after; so the masks read at a frame are those of the ball sent two frames before (H1,
; its history). A hit puts the ball back there (H1, its velocity too), bounces it, and ignores the
; next frame's masks (the ball sent in between, past the hit).
;
; <- -> or the mouse move the paddle, Space or a click serves (and plays again after the game),
; Esc quits: the voices stopped, the mixer back, the sprites hidden, the //e's modes.
; 3 balls; points by the row: 7, 5, 3, 1 from the top; the ball faster after 12 bricks or one of the
; 4 top rows hit.
;
; Making it: at the BASIC prompt, drop this file on the emulator (or paste it in the console): it
; assembles at $4000; then BSAVE BREAKOUT,A$4000,L<the length the assembler reports> in the disk's
; EXAMPLES folder; BRUN BREAKOUT, CALL 16384 or 4000G in the console.
; It finds the cards: the video card (its ROM's ID bytes; without one, a beep), the sound card (a
; VIA at $Cn00, then "SC" in its I/O; without one, silent), the mouse (its ROM's ID bytes; the keys
; only without one).
;
; The video card's registers, at $C080 + slot * $10 + offset: read and written by the stubs at IO,
; patched for the card's slot
:MODE     EQU $C080
:VBL      EQU $C087
:PAL_IX   EQU $C088
:PAL_DAT  EQU $C089
:CMD_LO   EQU $C08A
:CMD_HI   EQU $C08B
:GO       EQU $C08C
:COLL_IX  EQU $C08D
:COLL_DAT EQU $C08E
; The sound card's (X its slot * $10): CMD, GO, its ID
:S_CMDL   EQU $C08A
:S_CMDH   EQU $C08B
:S_GO     EQU $C08C
:S_ID0    EQU $C08E
:S_ID1    EQU $C08F
; INTCXROM: read (bit 7 set: the //e's internal ROM at $C100-$CFFF), off, on
:RDCXROM  EQU $C015
:SLOTCX   EQU $C006
:INTCX    EQU $C007
; The keyboard: the latch (the last key), the strobe and AKD (bit 7: a key is down)
:KBD      EQU $C000
:KSTRB    EQU $C010
:LEFT     EQU $08
:RIGHT    EQU $15
:ESC      EQU $9B
:SPACE    EQU $A0
; The mouse's screen holes (+ its slot): x (low, high), the clamps' bounds (slot 0's), its status
; (bit 7 the button down)
:MXLO     EQU $0478
:MYLO     EQU $04F8
:MXHI     EQU $0578
:MYHI     EQU $05F8
:MSTAT    EQU $0778
;
; The field: 256 wide at x 32 (a ball's or the paddle's x a byte, 0 at the left wall), its top at
; y 32; the bricks' rows at y 40-103; the paddle at y 184
:FIELDX   EQU 32
:TOPY     EQU 32
:BRICKY   EQU 40
:PADY     EQU 184
; The ball: 6x6, x 0-250 in the field; it serves from y 178, is lost at y 196
:BMAXX    EQU 250
:SERVEY   EQU 178
:LOSTY    EQU 196
; The paddle: 32 wide, x 0-224; the mouse clamped to 48-272 (the paddle's middle on screen)
:PMAXX    EQU 224
;
; The memory: the samples built ($6000-$681F), the sound card's list, the bricks (1 alive), the
; sprites' table (the ball, the paddle)
:WAVE     EQU $6000
:SQUARE   EQU $6800
:SLIST    EQU $7800
:BRICKS   EQU $7A00
:TABLE    EQU $7C00
; Variables
:TMP      EQU $7B00
:CNT      EQU $7B01
:ICX      EQU $7B02
:SX       EQU $7B03
:HASSND   EQU $7B04
:MSLOT    EQU $7B05
:MCN      EQU $7B06
:MN0      EQU $7B07
; 0 serving (the ball on the paddle), 1 playing, 2 the ball lost (its tone falling), 3 game over
:GSTATE   EQU $7B08
; The ball: x, y, velocity (signed bytes); the paddle's x; the ball's speed (dy's size); the
; frames whose masks are ignored
:BX       EQU $7B09
:BY       EQU $7B0A
:DX       EQU $7B0B
:DY       EQU $7B0C
:PX       EQU $7B0D
:SPEED    EQU $7B0E
:COOL     EQU $7B0F
; The ball's history: H0 sent at the last frame, H1 at the one before (the masks' ball)
:HX0      EQU $7B10
:HY0      EQU $7B11
:HDX0     EQU $7B12
:HDY0     EQU $7B13
:HX1      EQU $7B14
:HY1      EQU $7B15
:HDX1     EQU $7B16
:HDY1     EQU $7B17
; The masks read: the ball with a sprite, with the bitmap
:C0       EQU $7B18
:B0       EQU $7B19
; The bricks left, the balls left, the score and the high score (6 BCD digits, low byte first)
:NB       EQU $7B1A
:BALLS    EQU $7B1B
:SCORE    EQU $7B1D
:HISCORE  EQU $7B20
; The lost ball's tone: the frames left, its rate, its volume
:LTIME    EQU $7B23
:LRATEL   EQU $7B24
:LRATEH   EQU $7B25
:LVOL     EQU $7B26
; The next voice for a brick or the paddle (0-5); the lists' lengths (the sound card's, the
; frame's FILLs)
:NEXTV    EQU $7B27
:SLEN     EQU $7B28
:DLEN     EQU $7B29
; A hit: the bricks' union (x in the field, y on screen), the bricks hit, a corner, its row and
; index, the previous x
:UX0      EQU $7B2A
:UX1      EQU $7B2B
:UY0      EQU $7B2C
:UY1      EQU $7B2D
:HIT      EQU $7B2E
:CX       EQU $7B2F
:CY       EQU $7B30
:ROW      EQU $7B31
:IDX      EQU $7B32
:PRX      EQU $7B33
; The mouse: its button before, the paddle's x it gave last
:MBPREV   EQU $7B34
:MPLAST   EQU $7B35
; The frames counted, the bricks hit by this ball
:FRAMES   EQU $7B36
:HITS     EQU $7B37
; A PLAY's fields: voice, sample, rate, volume, pan, the offset's middle byte
:SNDV     EQU $7B38
:SNDS     EQU $7B39
:SNDRL    EQU $7B3A
:SNDRH    EQU $7B3B
:SNDVOL   EQU $7B3C
:SNDPAN   EQU $7B3D
:SNDOFM   EQU $7B3E
; Zero page: two pointers (Applesoft's free bytes: BASIC goes on after it)
:PTR      EQU $06
:PTR2     EQU $08
;
:MAIN   LDA :RDCXROM
        STA :ICX
        STA :SLOTCX
        STZ :HASSND
        JSR :FINDSND
        BCS :MA1
        STX :SX
        INC :HASSND
:MA1    JSR :FINDMOUSE
        JSR :FINDCARD
        BCC :FOUND
        ; No video card: a beep
        JSR :ICXBACK
        JMP $FF3A
:FOUND  JSR :PATCHIO
        JSR :INIT
        ; 320x200x8; the first list: the screen cleared, the images, the walls, the help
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
        JSR :MKWAVES
        LDA #<:SINIT
        LDY #>:SINIT
        JSR :SRUN
        JSR :MSETUP
        JSR :NEWGAME
;
; A frame: wait for the VBL's start; the masks read; the keys, the mouse; the game moved on; the
; history; the table, the sound card's list, the frame's list
:FRAME  JSR :RVBL
        BPL :FRAME
        LDA #$80
        JSR :WVBL
        JSR :MASKS
        STZ :SLEN
        STZ :DLEN
        INC :FRAMES
        JSR :INPUT
        BCS :QUIT
        JSR :MOUSE
        LDA :GSTATE
        BNE :FR1
        JSR :SERVE
        BRA :FR9
:FR1    CMP #1
        BNE :FR2
        JSR :PLAY
        BRA :FR9
:FR2    CMP #2
        BNE :FR9
        JSR :LOST
:FR9    JSR :HIST
        JSR :SPRT
        JSR :SNDGO
        JSR :SHOWHUD
        LDX :DLEN
        STZ :DYN,X
        LDA #<:FRAMELIST
        LDY #>:FRAMELIST
        JSR :RUN
        BRA :FRAME
;
; Back: the voices stopped, the mixer as at power on, the sprites hidden, the mouse off, the //e's
; modes
:QUIT   LDA #<:SQUIT
        LDY #>:SQUIT
        JSR :SRUN
        JSR :CLRTAB
        LDA #<:QUITLIST
        LDY #>:QUITLIST
        JSR :RUN
        LDA #0
        JSR :WMODE
        LDA :MSLOT
        BEQ :QU1
        LDA #0
        JSR :MSET
:QU1    JMP :ICXBACK
;
; INTCXROM as it was at the start
:ICXBACK
        BIT :ICX
        BPL :ICB
        STA :INTCX
:ICB    RTS
;
; The table: cleared, the ball's and the paddle's images (VRAM 0, 200 and 8, 200), their sizes;
; the high score 0, the paddle in the middle
:INIT   JSR :CLRTAB
        LDA #200
        STA :TABLE+6
        STA :TABLE+18
        LDA #6
        STA :TABLE+8
        STA :TABLE+9
        STA :TABLE+21
        LDA #8
        STA :TABLE+16
        LDA #32
        STA :TABLE+20
        LDA #:PADY
        STA :TABLE+14
        STZ :HISCORE
        STZ :HISCORE+1
        STZ :HISCORE+2
        STZ :NEXTV
        STZ :MBPREV
        LDA #112
        STA :PX
        STA :MPLAST
        RTS
;
; The sprites' table cleared ($7C00-$7EFF, 64 entries: SETUP and QUIT hide them all)
:CLRTAB LDA #0
        TAX
:CT     STA :TABLE,X
        STA :TABLE+256,X
        STA :TABLE+512,X
        INX
        BNE :CT
        RTS
;
; The samples: WAVE a square of 32 frames decaying, 16 frames at +a, 16 at -a, a from 127 down
; to 0 (2048 frames); SQUARE a cycle at 100, looped
:MKWAVES
        LDA #<:WAVE
        STA :PTR
        LDA #>:WAVE
        STA :PTR+1
        LDX #0
:MW1    TXA
        EOR #$7F
        STA :TMP
        TXA
        LSR
        BCC :MW2
        LDA :TMP
        EOR #$FF
        INC A
        STA :TMP
:MW2    LDA :TMP
        LDY #15
:MW3    STA (:PTR),Y
        DEY
        BPL :MW3
        LDA :PTR
        CLC
        ADC #16
        STA :PTR
        BCC :MW4
        INC :PTR+1
:MW4    INX
        BPL :MW1
        LDX #15
:MW5    LDA #100
        STA :SQUARE,X
        LDA #156
        STA :SQUARE+16,X
        DEX
        BPL :MW5
        RTS
;
; Runs the video card's list at YA
:RUN    JSR :WCMDLO
        TYA
        JSR :WCMDHI
        JMP :WGO
;
; Runs the sound card's list at YA (none: nothing)
:SRUN   LDX :HASSND
        BEQ :SR9
        LDX :SX
        STA :S_CMDL,X
        TYA
        STA :S_CMDH,X
        STA :S_GO,X
:SR9    RTS
;
; The frame's list for the sound card, if any: SLIST, its END added
:SNDGO  LDY :SLEN
        BEQ :SG9
        LDA #0
        STA :SLIST,Y
        LDA #<:SLIST
        LDY #>:SLIST
        JMP :SRUN
:SG9    RTS
;
; The masks of the frame just shown (each byte cleared as read): byte 0 sprites 0-7 with a sprite,
; byte 4 with the bitmap; the others read to clear them
:MASKS  LDA #0
        JSR :WCOLIX
        JSR :RCOLDT
        STA :C0
        JSR :RCOLDT
        JSR :RCOLDT
        JSR :RCOLDT
        JSR :RCOLDT
        STA :B0
        LDY #3
:MK1    JSR :RCOLDT
        DEY
        BNE :MK1
        RTS
;
; ---- The game ----
; A new game: the score 0, 3 balls, a new wall, the ball served
:NEWGAME
        STZ :SCORE
        STZ :SCORE+1
        STZ :SCORE+2
        LDA #3
        STA :BALLS
        JSR :NEWWALL
:NEWBALL
        STZ :GSTATE
        LDA #2
        STA :SPEED
        STZ :HITS
        LDA #<:MSERVE
        LDY #>:MSERVE
:SETMSG STA :TXMSG+5
        STY :TXMSG+6
        RTS
;
; Space or a click: serving, the ball goes; game over, a new game
:ACTION LDA :GSTATE
        BEQ :LAUNCH
        CMP #3
        BEQ :NEWGAME
        RTS
:LAUNCH LDA #1
        STA :GSTATE
        LDA #2
        STA :COOL
        LDA #$FE
        STA :DY
        LDA :FRAMES
        AND #1
        BNE :LA1
        LDA #$FF
:LA1    STA :DX
        LDA #<:MBLANK
        LDY #>:MBLANK
        JMP :SETMSG
;
; Serving: the ball on the paddle
:SERVE  LDA :PX
        CLC
        ADC #13
        STA :BX
        LDA #:SERVEY
        STA :BY
        RTS
;
; Playing: the masks (unless ignored), a brick hit first, else the paddle; then the ball moved
:PLAY   LDA :COOL
        BEQ :PL1
        DEC :COOL
        BRA :MOVE
:PL1    LDA :B0
        AND #1
        BEQ :PL2
        JSR :BHIT
        LDA :GSTATE
        CMP #1
        BEQ :PL0
        RTS
:PL0    LDA :HIT
        BNE :MOVE
:PL2    LDA :C0
        AND #1
        BEQ :MOVE
        JSR :PADHIT
;
; The ball moved by its velocity; the walls bounce it (a tick, panned to its side), the bottom
; loses it
:MOVE   LDA :DX
        BMI :MV1
        CLC
        ADC :BX
        CMP #:BMAXX+1
        BCC :MV2
        LDA #:BMAXX
        STA :BX
        JSR :NEGDX
        LDA #255
        JSR :TICK
        BRA :MV3
:MV1    CLC
        ADC :BX
        BCS :MV2
        STZ :BX
        JSR :NEGDX
        LDA #0
        JSR :TICK
        BRA :MV3
:MV2    STA :BX
:MV3    LDA :DY
        BMI :MV4
        CLC
        ADC :BY
        STA :BY
        CMP #:PADY-5
        BCC :MV6
        CMP #:PADY+6
        BCS :MV6
        JSR :SOFTPAD
        LDA :BY
:MV6    CMP #:LOSTY
        BCC :MV9
        JMP :LOSE
:MV4    CLC
        ADC :BY
        CMP #:TOPY
        BCS :MV5
        LDA #:TOPY
        STA :BY
        LDA :DY
        EOR #$FF
        INC A
        STA :DY
        LDA :BX
        JMP :TICK
:MV5    STA :BY
:MV9    RTS
;
:NEGDX  LDA :DX
        EOR #$FF
        INC A
        STA :DX
        RTS
;
; DY at the speed, its sign kept
:DYSPD  LDA :DY
        BMI :DS1
        LDA :SPEED
        STA :DY
        RTS
:DS1    LDA #0
        SEC
        SBC :SPEED
        STA :DY
        RTS
;
; The ball put back where the masks saw it (H1)
:BACK   LDA :HX1
        STA :BX
        LDA :HY1
        STA :BY
        LDA :HDX1
        STA :DX
        LDA :HDY1
        STA :DY
        LDA #1
        STA :COOL
        RTS
;
; The ball with the bitmap: the bricks under the corners of the ball the masks saw (H1) gone;
; any: the ball back there, bounced off their union: it came from above or below if its previous
; x (H1 less its velocity) overlapped the union's, from a side if not
:BHIT   STZ :HIT
        STZ :UX1
        STZ :UY1
        LDA #$FF
        STA :UX0
        STA :UY0
        LDA :HX1
        STA :CX
        LDA :HY1
        STA :CY
        JSR :CORNER
        LDA :HX1
        CLC
        ADC #5
        STA :CX
        JSR :CORNER
        LDA :HY1
        CLC
        ADC #5
        STA :CY
        JSR :CORNER
        LDA :HX1
        STA :CX
        JSR :CORNER
        LDA :HIT
        BNE :BH1
        RTS
:BH1    JSR :BACK
        ; The previous x: H1 - dx (0 if under the wall)
        LDA :HX1
        SEC
        SBC :HDX1
        LDX :HDX1
        BMI :BH2
        BCS :BH2
        LDA #0
:BH2    STA :PRX
        CLC
        ADC #5
        BCC :BH25
        LDA #$FF
:BH25   CMP :UX0
        BCC :BHS
        LDA :UX1
        CMP :PRX
        BCC :BHS
        ; Above or below: away from the union's middle
        LDA :UY0
        CLC
        ADC :UY1
        ROR
        STA :TMP
        LDA :HY1
        CLC
        ADC #3
        CMP :TMP
        BCS :BH3
        LDA #$FF
        STA :DY
        BRA :BH5
:BH3    LDA #1
        STA :DY
        BRA :BH5
        ; A side
:BHS    LDA :UX0
        CLC
        ADC :UX1
        ROR
        STA :TMP
        LDA :HX1
        CLC
        ADC #3
        CMP :TMP
        LDA :DX
        BCS :BH4
        ; Left of it: dx negative
        BMI :BH5
        JSR :NEGDX
        BRA :BH5
:BH4    BPL :BH5
        JSR :NEGDX
        ; Faster after 12 bricks
:BH5    LDA :HITS
        CMP #12
        BCC :BH6
        LDA #3
        STA :SPEED
:BH6    JSR :DYSPD
        LDA :NB
        BNE :BH9
        JMP :CLEARED
:BH9    RTS
;
; A corner (CX, CY): its brick, alive, gone: the union grown, the score, a FILL, a note
:CORNER LDA :CY
        SEC
        SBC #:BRICKY
        BCC :CO9
        CMP #64
        BCS :CO9
        LSR
        LSR
        LSR
        STA :ROW
        ASL
        ASL
        ASL
        ASL
        STA :IDX
        LDA :CX
        LSR
        LSR
        LSR
        LSR
        ORA :IDX
        TAX
        LDA :BRICKS,X
        BNE :CO1
:CO9    RTS
:CO1    STZ :BRICKS,X
        DEC :NB
        INC :HITS
        INC :HIT
        ; The union: x CX & $F0 to +15, y BRICKY + 8 * row to +7
        LDA :CX
        AND #$F0
        CMP :UX0
        BCS :CO2
        STA :UX0
:CO2    ORA #$0F
        CMP :UX1
        BCC :CO3
        STA :UX1
:CO3    LDA :ROW
        ASL
        ASL
        ASL
        ADC #:BRICKY
        STA :TMP
        CMP :UY0
        BCS :CO4
        STA :UY0
:CO4    CLC
        ADC #7
        CMP :UY1
        BCC :CO5
        STA :UY1
        ; The 4 top rows: faster
:CO5    LDA :ROW
        CMP #4
        BCS :CO6
        LDA #3
        STA :SPEED
        ; The score, by the row
:CO6    LDX :ROW
        SED
        LDA :SCORE
        CLC
        ADC :POINTS,X
        STA :SCORE
        LDA :SCORE+1
        ADC #0
        STA :SCORE+1
        LDA :SCORE+2
        ADC #0
        STA :SCORE+2
        CLD
        ; FILL x FIELDX + (CX & $F0), y TMP, 16x8, colour 0
        LDX :DLEN
        LDA #1
        STA :DYN,X
        LDA :CX
        AND #$F0
        CLC
        ADC #:FIELDX
        STA :DYN+1,X
        LDA #0
        ADC #0
        STA :DYN+2,X
        LDA :TMP
        STA :DYN+3,X
        STZ :DYN+4,X
        LDA #16
        STA :DYN+5,X
        STZ :DYN+6,X
        LDA #8
        STA :DYN+7,X
        STZ :DYN+8,X
        STZ :DYN+9,X
        TXA
        CLC
        ADC #10
        STA :DLEN
        ; The note: the row's pitch, panned to the ball
        LDX :ROW
        LDA :RATEL,X
        STA :SNDRL
        LDA :RATEH,X
        STA :SNDRH
        LDA #56
        STA :SNDVOL
        LDA :HX1
        STA :SNDPAN
:BLIP   LDA :NEXTV
        STA :SNDV
        INC A
        CMP #6
        BCC :BL1
        LDA #0
:BL1    STA :NEXTV
        LDA #50
        STA :SNDS
        STZ :SNDOFM
        JMP :SPLAY
;
; The ball just moved down to the paddle's rows: over it (x within -5..31 of the paddle's), it
; bounces now, as the masks would, but two frames late: it would be seen sunk in the paddle
:SOFTPAD LDA :BX
        SEC
        SBC :PX
        BCS :SO1
        CMP #$FB
        BCC :SO9
        BRA :SO2
:SO1    CMP #32
        BCS :SO9
:SO2    LDA :BX
        STA :HX1
        LDA :BY
        STA :HY1
        LDA :DX
        STA :HDX1
        LDA :DY
        STA :HDY1
        JMP :PADHIT
:SO9    RTS
;
; The ball with a sprite, going down: the paddle. Back where the masks saw it, up, its dx by
; where it hit the paddle, set on its top (5 zones: -3, -2, its way at 1, +2, +3)
:PADHIT LDA :HDY1
        BMI :PH9
        JSR :BACK
        ; the masks saw the ball already sunk in the paddle: set it on top (its bottom at PADY)
        LDA #:PADY-6
        STA :BY
        ; HX1 + 7 - PX, 0-39: the ball's middle less the paddle's, + 20
        LDA :HX1
        SEC
        SBC :PX
        BCC :PH0
        CLC
        ADC #7
        BCC :PH1
        LDA #39
        BRA :PH2
:PH0    CLC
        ADC #7
        BCS :PH1
        LDA #0
:PH1    CMP #40
        BCC :PH2
        LDA #39
:PH2    LSR
        LSR
        LSR
        TAX
        LDA :DXZONE,X
        BNE :PH3
        LDA #1
        BIT :DX
        BPL :PH3
        LDA #$FF
:PH3    STA :DX
        LDA #$FF
        STA :DY
        JSR :DYSPD
        ; The paddle's note, panned to the ball
        LDA #<8384
        STA :SNDRL
        LDA #>8384
        STA :SNDRH
        LDA #48
        STA :SNDVOL
        LDA :HX1
        STA :SNDPAN
        JMP :BLIP
:PH9    RTS
;
; A wall's tick, A its pan: voice 6, the wave from frame 1536 (its quiet end)
:TICK   STA :SNDPAN
        LDA #6
        STA :SNDV
        LDA #50
        STA :SNDS
        LDA #<14000
        STA :SNDRL
        LDA #>14000
        STA :SNDRH
        LDA #64
        STA :SNDVOL
        LDA #6
        STA :SNDOFM
        JMP :SPLAY
;
; A PLAY added to SLIST from SNDV ... SNDOFM, the rate in Hz
:SPLAY  LDX :SLEN
        LDA #3
        STA :SLIST,X
        LDA :SNDV
        STA :SLIST+1,X
        LDA :SNDS
        STA :SLIST+2,X
        LDA :SNDRL
        STA :SLIST+3,X
        LDA :SNDRH
        STA :SLIST+4,X
        LDA :SNDVOL
        STA :SLIST+5,X
        LDA :SNDPAN
        STA :SLIST+6,X
        STZ :SLIST+7,X
        STZ :SLIST+8,X
        LDA :SNDOFM
        STA :SLIST+9,X
        STZ :SLIST+10,X
        TXA
        CLC
        ADC #11
        STA :SLEN
        RTS
;
; The ball lost: hidden, a ball less, its tone (voice 7, the square looped, from 660 Hz)
:LOSE   LDA #2
        STA :GSTATE
        DEC :BALLS
        LDA #40
        STA :LTIME
        LDA #56
        STA :LVOL
        STA :SNDVOL
        LDA #<21120
        STA :LRATEL
        STA :SNDRL
        LDA #>21120
        STA :LRATEH
        STA :SNDRH
        LDA :BX
        STA :SNDPAN
        LDA #7
        STA :SNDV
        LDA #51
        STA :SNDS
        STZ :SNDOFM
        JMP :SPLAY
;
; Its tone falling: the rate less a 16th, the volume less 2 a frame (SET both); at its end,
; stopped, then the next ball, or the game over
:LOST   DEC :LTIME
        BEQ :LO5
        LDA :LRATEH
        STA :TMP
        LDA :LRATEL
        LDX #4
:LO1    LSR :TMP
        ROR
        DEX
        BNE :LO1
        STA :CNT
        LDA :LRATEL
        SEC
        SBC :CNT
        STA :LRATEL
        LDA :LRATEH
        SBC :TMP
        STA :LRATEH
        LDA :LVOL
        SEC
        SBC #2
        BCS :LO2
        LDA #0
:LO2    STA :LVOL
        LDX :SLEN
        LDA #4
        STA :SLIST,X
        LDA #7
        STA :SLIST+1,X
        LDA #3
        STA :SLIST+2,X
        LDA :LRATEL
        STA :SLIST+3,X
        LDA :LRATEH
        STA :SLIST+4,X
        LDA :LVOL
        STA :SLIST+5,X
        STZ :SLIST+6,X
        TXA
        CLC
        ADC #7
        STA :SLEN
        RTS
:LO5    LDX :SLEN
        LDA #5
        STA :SLIST,X
        LDA #$80
        STA :SLIST+1,X
        STZ :SLIST+2,X
        STZ :SLIST+3,X
        STZ :SLIST+4,X
        TXA
        CLC
        ADC #5
        STA :SLEN
        LDA :BALLS
        BEQ :LO6
        JMP :NEWBALL
        ; Game over: the high score kept
:LO6    LDA #3
        STA :GSTATE
        LDA :SCORE+2
        CMP :HISCORE+2
        BCC :LO8
        BNE :LO7
        LDA :SCORE+1
        CMP :HISCORE+1
        BCC :LO8
        BNE :LO7
        LDA :SCORE
        CMP :HISCORE
        BCC :LO8
:LO7    LDA :SCORE
        STA :HISCORE
        LDA :SCORE+1
        STA :HISCORE+1
        LDA :SCORE+2
        STA :HISCORE+2
:LO8    LDA #<:MOVER
        LDY #>:MOVER
        JMP :SETMSG
;
; The wall cleared: a new one (the frame's FILLs dropped: it covers them), a chord across the
; stereo (C5 left, E5 in the middle, G5 right), the ball served again
:CLEARED
        STZ :DLEN
        JSR :NEWWALL
        LDX #2
:CL1    STX :SNDV
        LDA :CHORDL,X
        STA :SNDRL
        LDA :CHORDH,X
        STA :SNDRH
        LDA :CHORDP,X
        STA :SNDPAN
        LDA #50
        STA :SNDS
        LDA #48
        STA :SNDVOL
        STZ :SNDOFM
        JSR :SPLAY
        LDX :SNDV
        DEX
        BPL :CL1
        JSR :NEWBALL
        JSR :SERVE
        LDA #<:MCLEAR
        LDY #>:MCLEAR
        JMP :SETMSG
;
; A new wall: the field cleared, the 128 bricks alive, each a PAT8 of its row's pattern and
; colours (BRL patched, run a brick at a time)
:NEWWALL
        LDA #<:FCLEAR
        LDY #>:FCLEAR
        JSR :RUN
        LDA #128
        STA :NB
        LDX #127
        LDA #1
:NW1    STA :BRICKS,X
        DEX
        BPL :NW1
        STZ :ROW
:NW2    LDA :ROW
        ASL
        ASL
        ASL
        ADC #:BRICKY
        STA :BRL+3
        ; The pattern: row / 2's, 8 bytes
        LDA :ROW
        AND #6
        ASL
        ASL
        TAY
        LDX #0
:NW3    LDA :PATS,Y
        STA :BRL+9,X
        INY
        INX
        CPX #8
        BCC :NW3
        LDA :ROW
        ASL
        ADC #16
        STA :BRL+17
        INC A
        STA :BRL+18
        STZ :CNT
:NW4    LDA :CNT
        ASL
        ASL
        ASL
        ASL
        CLC
        ADC #:FIELDX
        STA :BRL+1
        LDA #0
        ADC #0
        STA :BRL+2
        LDA #<:BRL
        LDY #>:BRL
        JSR :RUN
        INC :CNT
        LDA :CNT
        CMP #16
        BCC :NW4
        INC :ROW
        LDA :ROW
        CMP #8
        BCC :NW2
        RTS
;
; The history moved on: H1 the ball sent at the last frame, H0 this one's
:HIST   LDX #3
:HI1    LDA :HX0,X
        STA :HX1,X
        LDA :BX,X
        STA :HX0,X
        DEX
        BPL :HI1
        RTS
;
; The table: the ball (hidden while lost and after the game), the paddle
:SPRT   LDA :BX
        CLC
        ADC #:FIELDX
        STA :TABLE
        LDA #0
        ADC #0
        STA :TABLE+1
        LDA :BY
        STA :TABLE+2
        LDA #$80
        LDX :GSTATE
        CPX #2
        BCC :SP1
        LDA #0
:SP1    STA :TABLE+11
        LDA :PX
        CLC
        ADC #:FIELDX
        STA :TABLE+12
        LDA #0
        ADC #0
        STA :TABLE+13
        LDA #$80
        STA :TABLE+23
        RTS
;
; The HUD's strings: the score, the balls, the high score
:SHOWHUD
        LDX #2
        LDY #0
:SH1    LDA :SCORE,X
        JSR :BCD2
        STA :SCOREST+6,Y
        TXA
        STA :SCOREST+7,Y
        LDX :CNT
        LDA :HISCORE,X
        JSR :BCD2
        STA :HISTR+3,Y
        TXA
        STA :HISTR+4,Y
        LDX :CNT
        INY
        INY
        DEX
        BPL :SH1
        LDA :BALLS
        ORA #$30
        STA :BALLST+6
        RTS
; A BCD byte (X its index, kept in CNT): A its high digit, X its low one, as characters
:BCD2   STX :CNT
        PHA
        AND #$0F
        ORA #$30
        TAX
        PLA
        LSR
        LSR
        LSR
        LSR
        ORA #$30
        RTS
;
; ---- The input ----
; The keys: Esc quits (C set), Space serves; an arrow held moves the paddle 4 dots a frame
:INPUT  LDA :KBD
        BPL :IP1
        STA :KSTRB
        CMP #:ESC
        BNE :IP0
        SEC
        RTS
:IP0    CMP #:SPACE
        BNE :IP1
        JSR :ACTION
:IP1    LDA :KSTRB
        BPL :IP9
        LDA :KBD
        AND #$7F
        CMP #:LEFT
        BNE :IP2
        LDA :PX
        SEC
        SBC #4
        BCS :IP3
        LDA #0
        BRA :IP3
:IP2    CMP #:RIGHT
        BNE :IP9
        LDA :PX
        CLC
        ADC #4
        CMP #:PMAXX+1
        BCC :IP3
        LDA #:PMAXX
:IP3    STA :PX
:IP9    CLC
        RTS
;
; ---- The mouse ----
; The AppleMouse: its ROM's ID bytes; MSLOT its slot (0: none), MCN $Cn, MN0 $n0; its firmware's
; entry points (their low bytes at $Cn12-$Cn19) put in the stubs' JMPs
:FINDMOUSE
        STZ :MSLOT
        LDX #7
:FM1    TXA
        ORA #$C0
        STA :PTR+1
        STZ :PTR
        LDY #3
:FM2    STY :CNT
        LDA :MIDOFS,Y
        TAY
        LDA (:PTR),Y
        LDY :CNT
        CMP :MIDVAL,Y
        BNE :FM3
        DEY
        BPL :FM2
        STX :MSLOT
        LDA :PTR+1
        STA :MCN
        STA :MSETJ+2
        STA :MREADJ+2
        STA :MCLMPJ+2
        STA :MINITJ+2
        TXA
        ASL
        ASL
        ASL
        ASL
        STA :MN0
        LDY #$12
        LDA (:PTR),Y
        STA :MSETJ+1
        LDY #$14
        LDA (:PTR),Y
        STA :MREADJ+1
        LDY #$17
        LDA (:PTR),Y
        STA :MCLMPJ+1
        LDY #$19
        LDA (:PTR),Y
        STA :MINITJ+1
        RTS
:FM3    DEX
        BNE :FM1
        RTS
:MIDOFS .DB $05, $07, $0B, $0C
:MIDVAL .DB $38, $18, $01, $20
;
; The firmware's calls: X $Cn, Y $n0, A kept; SETMOUSE (A the mode), READMOUSE, CLAMPMOUSE (A 0
; x, 1 y), INITMOUSE
:MSET   JSR :MXY
:MSETJ  JMP $C000
:MREAD  JSR :MXY
:MREADJ JMP $C000
:MCLAMP JSR :MXY
:MCLMPJ JMP $C000
:MINIT  JSR :MXY
:MINITJ JMP $C000
:MXY    LDX :MCN
        LDY :MN0
        RTS
;
; The mouse on, clamped: x 48-272 (the paddle's middle on screen), y 0-199 (the bounds in slot
; 0's holes)
:MSETUP LDA :MSLOT
        BEQ :MS9
        JSR :MINIT
        LDA #48
        STA :MXLO
        STZ :MXHI
        LDA #<272
        STA :MYLO
        LDA #>272
        STA :MYHI
        LDA #0
        JSR :MCLAMP
        STZ :MXLO
        STZ :MXHI
        LDA #199
        STA :MYLO
        STZ :MYHI
        LDA #1
        JSR :MCLAMP
        LDA #1
        JSR :MSET
:MS9    RTS
;
; Each frame: the mouse moved, the paddle under it (the keys move it too); the button pressed,
; Space's action
:MOUSE  LDA :MSLOT
        BEQ :MO9
        JSR :MREAD
        LDY :MSLOT
        LDA :MXLO,Y
        SEC
        SBC #48
        CMP :MPLAST
        BEQ :MO1
        STA :MPLAST
        STA :PX
:MO1    LDA :MSTAT,Y
        AND #$80
        TAX
        BEQ :MO2
        LDA :MBPREV
        BNE :MO2
        PHX
        JSR :ACTION
        PLX
:MO2    STX :MBPREV
:MO9    RTS
;
; ---- The cards ----
; The video card's registers, a stub each (4 bytes: the access, RTS); A kept on a write, the
; flags set on a read; X and Y untouched. PATCHIO puts the slot X in their addresses: $C080-$C08F,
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
; The video card's slot in X (C clear), C set without one: its ROM's ID bytes (the slots' ROMs
; on, SLOTCXROM, since MAIN)
:FINDCARD
        LDX #7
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
        ; The $C800 space the card's again: a $C3xx read gave it to the //e's 80 columns
        ; (INTC8ROM), $CFFF frees it, a read of the card's $Cn00 takes it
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
; The sound card: from slot 7 down, a VIA at $Cn00 (its T1 counting: two reads differ), then "SC"
; at $C08E + slot * $10; X its slot * $10, C clear; C set without one
:FINDSND
        LDX #7
:FS1    TXA
        ORA #$C0
        STA :FSR+2
        LDY #4
        JSR :FSR
        STA :TMP
        JSR :FSR
        CMP :TMP
        BEQ :FS2
        STX :CNT
        TXA
        ASL
        ASL
        ASL
        ASL
        TAX
        LDA :S_ID0,X
        CMP #$53
        BNE :FS3
        LDA :S_ID1,X
        CMP #$43
        BNE :FS3
        CLC
        RTS
:FS3    LDX :CNT
:FS2    DEX
        BNE :FS1
        SEC
        RTS
:FSR    LDA $C400,Y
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
; ---- The tables ----
; Points by the row (BCD); the rows' rates (a 32-frame cycle: 32 x a pentatonic scale, C6 A5 G5
; E5 D5 C5 A4 G4); the paddle's zones' dx (0: its way, at 1); the chord's rates and pans
:POINTS .DB 7, 7, 5, 5, 3, 3, 1, 1
:RATEL  .DB <33504, <28160, <25088, <21088, <18784, <16736, <14080, <12544
:RATEH  .DB >33504, >28160, >25088, >21088, >18784, >16736, >14080, >12544
:DXZONE .DB $FD, $FE, 0, 2, 3
:CHORDL .DB <16736, <21088, <25088
:CHORDH .DB >16736, >21088, >25088
:CHORDP .DB 0, 128, 255
; The bricks' patterns, a pair of rows each (bit 7 the left dot; the bricks at x and y multiples
; of 16 and 8, so a brick shows rows 0-6 of its pattern): a light top line over a dither, dots,
; a 2x2 checker, diagonals
:PATS   .DB $FF, $D5, $AA, $D5, $AA, $D5, $AA, $00
        .DB $FF, $88, $22, $88, $22, $88, $22, $00
        .DB $FF, $CC, $CC, $33, $33, $CC, $CC, $00
        .DB $FF, $92, $49, $24, $92, $49, $24, $00
;
; ---- The lists ----
; The sound card's first: the samples to its RAM at $F0000 and $F0800, SAMPLE 50 (2048 frames) and
; 51 (32, looped), the mixer (the voices at 200)
:SINIT  .DB 1
        .DB $00, $00, $0F
        .DW :WAVE, 2048
        .DB 1
        .DB $00, $08, $0F
        .DW :SQUARE, 32
        .DB 2, 50, $00, $00, $0F, $00, $08, 0, 0, 0, 0, 0, 0, 0, 0
        .DB 2, 51, $00, $08, $0F, 32, 0, 0, 0, 0, 0, 32, 0, 0, 0
        .DB 6, 255, 255, 200, 0, 0, 0, 255, 255, 255
        .DB 0
; Its last: the voices stopped, the mixer as at power on
:SQUIT  .DB 5, $FF, $FF, $FF, $FF
        .DB 6, 255, 255, 255, 0, 0, 0, 255, 255, 255
        .DB 0
; The video card's last: the sprites hidden (the table cleared)
:QUITLIST
        .DB 9, 0, 64
        .DW :TABLE
        .DB 0
; The first: the display at 0, 0; the cycling stopped; the sprites hidden; the screen black; the
; ball's and the paddle's images; the walls (PAT8: left, right, top); the help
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
        .DB 6
        .DW 0, 200, 6, 6, :BALLIMG, 6
        .DB 6
        .DW 8, 200, 32, 6, :PADIMG, 32
        .DB 3
        .DW 24, 24, 8, 168
        .DB $FF, $81, $81, $81, $FF, $18, $18, $18, 40, 41
        .DB 3
        .DW 288, 24, 8, 168
        .DB $FF, $81, $81, $81, $FF, $18, $18, $18, 40, 41
        .DB 3
        .DW 24, 24, 272, 8
        .DB $FF, $81, $81, $81, $FF, $18, $18, $18, 40, 41
        .DB 12
        .DW 10, 192, :HELP
        .DB 43, $FF, 7, 44, 0, 0
        .DB 0
; The field cleared (the bricks' rows and below, to the message's)
:FCLEAR .DB 1
        .DW 32, 32, 256, 110
        .DB 0
        .DB 0
; A brick: PAT8 x, y, 15x7, its pattern, its colours (patched)
:BRL    .DB 3
        .DW 0, 0, 15, 7
        .DB 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
        .DB 0
; Each frame's: the sprites (the ball, the paddle), the HUD, the message; then the bricks hit
; (FILLs, DYN), its END
:FRAMELIST
        .DB 9, 0, 2
        .DW :TABLE
        .DB 12
        .DW 32, 8, :SCOREST
        .DB 12, $FF, 8, 42, 0, 0
        .DB 12
        .DW 140, 8, :BALLST
        .DB 7, $FF, 8, 42, 0, 0
        .DB 12
        .DW 216, 8, :HISTR
        .DB 9, $FF, 8, 42, 0, 0
:TXMSG  .DB 12
        .DW 56, 150, :MBLANK
        .DB 26, $FF, 8, 43, 0, 0
:DYN    .DB 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
        .DB 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
        .DB 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
        .DB 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
        .DB 0
; Texts: the HUD's, the messages (26 characters each), the help
:SCOREST .STR "SCORE 000000"
:BALLST .STR "BALLS 3"
:HISTR  .STR "HI 000000"
:MSERVE .STR "  SPACE OR A CLICK SERVES "
:MOVER  .STR "   GAME OVER: SPACE AGAIN "
:MCLEAR .STR "  WALL DOWN! SPACE SERVES "
:MBLANK .STR "                          "
:HELP   .STR "<- -> OR THE MOUSE  SPACE: SERVE  ESC: QUIT"
;
; PALETTE: blocks of the first entry, the count, then their red, green, blue; a count of 0 ends it
:PALETTE
; 0: the background
        .DB 0, 1, 0, 0, 0
; 16-31: the bricks' rows, a light and a base colour each: red, vermilion, orange, yellow, green,
; cyan, blue, violet
        .DB 16, 16
        .DB 255, 150, 150, 200, 40, 40
        .DB 255, 180, 120, 215, 90, 30
        .DB 255, 215, 130, 220, 140, 20
        .DB 255, 255, 160, 195, 185, 20
        .DB 170, 255, 160, 40, 160, 50
        .DB 160, 240, 255, 20, 150, 190
        .DB 170, 180, 255, 50, 70, 200
        .DB 225, 170, 255, 130, 60, 190
; 40-41 the walls, 42 the HUD, 43 the message, 44 the help, 45 the ball, 46-48 the paddle
        .DB 40, 9
        .DB 185, 185, 200, 85, 85, 105
        .DB 255, 255, 255, 255, 215, 80, 130, 130, 150
        .DB 255, 255, 255
        .DB 190, 230, 255, 80, 150, 230, 30, 70, 150
        .DB 0, 0
; The ball, 6x6: 0 left out
:BALLIMG
        .DB 0, 45, 45, 45, 45, 0
        .DB 45, 45, 45, 45, 45, 45
        .DB 45, 45, 45, 45, 45, 45
        .DB 45, 45, 45, 45, 45, 45
        .DB 45, 45, 45, 45, 45, 45
        .DB 0, 45, 45, 45, 45, 0
; The paddle, 32x6: light on top and at the left, dark at the bottom and the right
:PADIMG
        .DB 0, 46, 46, 46, 46, 46, 46, 46, 46, 46, 46, 46, 46, 46, 46, 46
        .DB 46, 46, 46, 46, 46, 46, 46, 46, 46, 46, 46, 46, 46, 46, 46, 0
        .DB 46, 47, 47, 47, 47, 47, 47, 47, 47, 47, 47, 47, 47, 47, 47, 47
        .DB 47, 47, 47, 47, 47, 47, 47, 47, 47, 47, 47, 47, 47, 47, 47, 48
        .DB 46, 47, 47, 47, 47, 47, 47, 47, 47, 47, 47, 47, 47, 47, 47, 47
        .DB 47, 47, 47, 47, 47, 47, 47, 47, 47, 47, 47, 47, 47, 47, 47, 48
        .DB 46, 47, 47, 47, 47, 47, 47, 47, 47, 47, 47, 47, 47, 47, 47, 47
        .DB 47, 47, 47, 47, 47, 47, 47, 47, 47, 47, 47, 47, 47, 47, 47, 48
        .DB 46, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48
        .DB 48, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48
        .DB 0, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48
        .DB 48, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48, 48, 0
.
