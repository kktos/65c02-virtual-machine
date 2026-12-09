asm $4000
; PAINT: a paint program, the video card and the AppleMouse (see docs/apple2/VIDEOCARD.md).
;   - the canvas (320x176) in the bitmap, a toolbar under it (320x24): the 16 colours, the 8 fill
;     patterns (PAT8, anchored to the VRAM's 0, 0 so a fill joins the next one's), the 4 tools
;   - DRAW (a 3x3 pen) and ERASE (8x8, in the paper's colour): a FILL between the mouse's last
;     position and its new one, in two strokes (an L), so a fast mouse leaves no gap
;   - BOX: the outline dragged as a rubber band, COPY with the XOR op from a solid line in the VRAM
;     (off screen, at rows 200-377): XOR twice gives the canvas back, whatever is under it; the band
;     is drawn again at each move (the old one XORed away, the new one on, in the same list);
;     the button released, it is XORed away and drawn for good (FILLs)
;   - PAT8: the same, a rectangle filled with the pattern, the pen on the paper
;   - the palette in complementary pairs (a colour and 15 minus it), so the band, XOR 15, shows on any
;   - the cursor: a hardware sprite (8x8, image uploaded at VRAM 0, 380), the canvas untouched
;
; Keys: 1-4 the tool, B the paper = the pen's colour, C clears to the paper, Esc quits.
; The mouse: click a colour (the pen), a pattern, a tool; drag on the canvas.
;
; Making it: at the BASIC prompt, drop this file on the emulator (or paste it in the console): it
; assembles at $4000; then BSAVE PAINT,A$4000,L<the length the assembler reports> in the disk's
; EXAMPLES folder; BRUN PAINT, CALL 16384 or 4000G in the console.
; It finds the cards: the video card (its ROM's ID bytes) and the mouse (its ROM's ID bytes); without
; one of them, a beep.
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
; INTCXROM: read (bit 7 set: the //e's internal ROM at $C100-$CFFF), off, on
:RDCXROM  EQU $C015
:SLOTCX   EQU $C006
:INTCX    EQU $C007
; The keyboard: the latch (the last key) and the strobe
:KBD      EQU $C000
:KSTRB    EQU $C010
; The mouse's screen holes (+ its slot): x (low, high), the clamps' bounds (slot 0's), its status
; (bit 7 the button down)
:MXLO     EQU $0478
:MYLO     EQU $04F8
:MXHI     EQU $0578
:MYHI     EQU $05F8
:MSTAT    EQU $0778
;
; The screen: the canvas rows 0-175, the toolbar 176-199
:BARY     EQU 176
;
; The memory: the sprites' table ($6800-$6AFF, 64 entries), the frame's list
:VARS     EQU $6000
:TABLE    EQU $6800
; The palette's entries 0-19 as they were, restored at the end
:PALSAVE  EQU $6B00
:BUF      EQU $6400
; Variables. The mouse: x, y, the button (bit 7) now and at the last frame
:MX       EQU $6000
:MY       EQU $6002
:BTN      EQU $6003
:PBTN     EQU $6004
; The tool (0 DRAW, 1 ERASE, 2 BOX, 3 PAT8), the pen's colour, the paper's, the pattern
:TOOL     EQU $6005
:FG       EQU $6006
:BG       EQU $6007
:PAT      EQU $6008
; A drag going on; the band drawn; the toolbar to draw again
:DRAG     EQU $6009
:BANDON   EQU $600A
:DIRTY    EQU $600B
; The drag's anchor, the pen's last position, the position on the canvas (y under the toolbar),
; the band's last
:AX       EQU $600C
:AY       EQU $600E
:PX       EQU $600F
:PY       EQU $6011
:CX       EQU $6012
:CY       EQU $6014
:LCX      EQU $6015
:LCY      EQU $6017
; The rect of the command being made: x, y, w, h (y and h bytes)
:RX       EQU $6018
:RY       EQU $601A
:RW       EQU $601B
:RH       EQU $601D
; The band's rect, saved (it is drawn again to remove it, and for good at the release)
:SRX      EQU $601E
:SRY      EQU $6020
:SRW      EQU $6021
:SRH      EQU $6023
; Temporaries
:D        EQU $6024
:T0       EQU $6026
:T1       EQU $6027
:BS       EQU $6028
:BC       EQU $6029
:MSLOT    EQU $602A
:MCN      EQU $602B
:MN0      EQU $602C
:ICX      EQU $602D
:CNT      EQU $602E
:TMP      EQU $602F
:XA       EQU $6030
:XB       EQU $6032
:SPX      EQU $6034
:SPW      EQU $6036
:YA       EQU $6038
:YB       EQU $6039
:SPY      EQU $603A
:SPH      EQU $603B
; Zero page: the list's pointer and one more (Applesoft's free bytes: BASIC goes on after it)
:LP       EQU $06
:PTR      EQU $08
;
:MAIN   LDA :RDCXROM
        STA :ICX
        STA :SLOTCX
        JSR :FINDMOUSE
        LDA :MSLOT
        BEQ :NOHW
        JSR :FINDCARD
        BCC :FOUND
        ; No video card or no mouse: a beep
:NOHW   JSR :ICXBACK
        JMP $FF3A
:FOUND  JSR :PATCHIO
        JSR :SAVEPAL
        JSR :CLRTAB
        JSR :INITVARS
        LDA #1
        JSR :WMODE
        JSR :SETPAL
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
        JSR :MSETUP
        JSR :BEGIN
        JSR :DRAWBAR
        JSR :BARDYN
        JSR :FLUSH
;
; A frame: wait for the VBL's start; the list begun; the keys, the mouse; what they do; the
; toolbar if it changed; the cursor; the list run
:FRAME  JSR :RVBL
        BPL :FRAME
        LDA #$80
        JSR :WVBL
        JSR :BEGIN
        JSR :INPUT
        BCC :FR1
        JMP :QUIT
:FR1    JSR :MOUSE
        JSR :LOGIC
        LDA :DIRTY
        BEQ :FR2
        STZ :DIRTY
        JSR :BARDYN
:FR2    JSR :SPRT
        JSR :FLUSH
        BRA :FRAME
;
; Back: the palette as it was, the sprites hidden, the mouse off, the //e's modes
:QUIT   JSR :RESTPAL
        JSR :CLRTAB
        LDA #<:QUITLIST
        LDY #>:QUITLIST
        JSR :RUN
        LDA #0
        JSR :WMODE
        LDA #0
        JSR :MSET
        JMP :ICXBACK
;
; INTCXROM as it was at the start
:ICXBACK
        BIT :ICX
        BPL :ICB
        STA :INTCX
:ICB    RTS
;
; The sprites' table cleared ($6800-$6AFF, 64 entries: SETUP and QUIT hide them all)
:CLRTAB LDA #0
        TAX
:CT     STA :TABLE,X
        STA :TABLE+256,X
        STA :TABLE+512,X
        INX
        BNE :CT
        RTS
;
; Runs the video card's list at YA
:RUN    JSR :WCMDLO
        TYA
        JSR :WCMDHI
        JMP :WGO
;
; The variables cleared ($6000-$6023: not the cards' slots, found before); the pen black, the paper white; the cursor's entry (sprite 0): its image
; at VRAM (0, 380), 8x8, the key colour 19, visible
:INITVARS
        LDX #$24
        LDA #0
:IV1    DEX
        STA :VARS,X
        BNE :IV1
        LDA #15
        STA :BG
        LDA #$7C
        STA :TABLE+6
        LDA #1
        STA :TABLE+7
        LDA #8
        STA :TABLE+8
        STA :TABLE+9
        LDA #19
        STA :TABLE+10
        LDA #$80
        STA :TABLE+11
        RTS
;
; ---- The list ----
; The frame's list is made in BUF: LP the next byte
:BEGIN  LDA #<:BUF
        STA :LP
        LDA #>:BUF
        STA :LP+1
        RTS
; A put in the list (A kept)
:PB     STA (:LP)
        INC :LP
        BNE :PB1
        INC :LP+1
:PB1    RTS
; The list ended and run
:FLUSH  LDA #0
        JSR :PB
        LDA #<:BUF
        LDY #>:BUF
        JMP :RUN
;
; The rect (RX, RY, RW, RH: 8 bytes, y and h in words)
:PUTRECT
        LDA :RX
        JSR :PB
        LDA :RX+1
        JSR :PB
        LDA :RY
        JSR :PB
        LDA #0
        JSR :PB
        LDA :RW
        JSR :PB
        LDA :RW+1
        JSR :PB
        LDA :RH
        JSR :PB
        LDA #0
        JMP :PB
; FILL the rect in the colour A
:CFILL  PHA
        LDA #1
        JSR :PB
        JSR :PUTRECT
        PLA
        JMP :PB
; PAT8 the rect with the pattern PAT, the pen on the paper
:CPAT   LDA #3
        JSR :PB
        JSR :PUTRECT
        LDA :PAT
        ASL
        ASL
        ASL
        TAX
        LDY #8
:CP1    LDA :PATS,X
        JSR :PB
        INX
        DEY
        BNE :CP1
        LDA :FG
        JSR :PB
        LDA :BG
        JMP :PB
; COPY with XOR the rect from the VRAM (0, A): a solid line of the colour 15
:CXOR   PHA
        LDA #4
        JSR :PB
        JSR :PUTRECT
        LDA #0
        JSR :PB
        JSR :PB
        PLA
        JSR :PB
        LDA #0
        JSR :PB
        LDA #1
        JSR :PB
        LDA #0
        JMP :PB
;
; ---- The input ----
; The keys: Esc quits (C set); 1-4 the tool, B the paper the pen's colour, C clears (none in a drag:
; a band on screen would stay)
:INPUT  LDA :KBD
        BPL :IP9
        STA :KSTRB
        AND #$7F
        CMP #$1B
        BEQ :IPQ
        LDX :DRAG
        BNE :IP9
        CMP #$61
        BCC :IP1
        AND #$5F
:IP1    CMP #$43
        BEQ :IPC
        CMP #$42
        BEQ :IPB
        SEC
        SBC #$31
        CMP #4
        BCS :IP9
        STA :TOOL
        LDA #1
        STA :DIRTY
:IP9    CLC
        RTS
:IPQ    SEC
        RTS
:IPC    LDA #0
        STA :RX
        STA :RX+1
        STA :RY
        LDA #<320
        STA :RW
        LDA #>320
        STA :RW+1
        LDA #:BARY
        STA :RH
        LDA :BG
        JSR :CFILL
        BRA :IP9
:IPB    LDA :FG
        STA :BG
        LDA #1
        STA :DIRTY
        BRA :IP9
;
; The mouse read: MX, MY, the button; CX, CY the position on the canvas (y at most 175)
:MOUSE  JSR :MREAD
        LDY :MSLOT
        LDA :MXLO,Y
        STA :MX
        STA :CX
        LDA :MXHI,Y
        STA :MX+1
        STA :CX+1
        LDA :MYLO,Y
        STA :MY
        CMP #:BARY
        BCC :MO1
        LDA #:BARY-1
:MO1    STA :CY
        LDA :MSTAT,Y
        AND #$80
        STA :BTN
        RTS
;
; ---- What the mouse does ----
; The button pressed on the canvas starts a drag, held it goes on, released it ends; pressed on the
; toolbar, a click
:LOGIC  LDA :BTN
        BEQ :LG_UP
        LDA :DRAG
        BNE :LG_MOVE
        LDA :PBTN
        BNE :LG9
        LDA :MY
        CMP #:BARY
        BCS :LG_BAR
        LDA #1
        STA :DRAG
        LDA :CX
        STA :AX
        STA :PX
        LDA :CX+1
        STA :AX+1
        STA :PX+1
        LDA :CY
        STA :AY
        STA :PY
        STZ :BANDON
:LG_MOVE
        JSR :MOVE
        BRA :LG9
:LG_BAR JSR :CLICK
        BRA :LG9
:LG_UP  LDA :DRAG
        BEQ :LG9
        JSR :RELEASE
        STZ :DRAG
:LG9    LDA :BTN
        STA :PBTN
        RTS
;
; The pointer moved in a drag: the pen strokes, or the band
:MOVE   LDA :TOOL
        CMP #2
        BCS :MV_BAND
        JMP :STROKE
:MV_BAND
        LDA :BANDON
        BEQ :MV1
        LDA :CX
        CMP :LCX
        BNE :MV1
        LDA :CX+1
        CMP :LCX+1
        BNE :MV1
        LDA :CY
        CMP :LCY
        BNE :MV1
        RTS
:MV1    LDA :BANDON
        BEQ :MV2
        JSR :BANDXOR
:MV2    LDA :CX
        STA :LCX
        LDA :CX+1
        STA :LCX+1
        LDA :CY
        STA :LCY
        JSR :MKRECT
        JSR :BANDXOR
        LDA #1
        STA :BANDON
        RTS
;
; The button released: the band XORed away, the shape drawn for good (the box's outline in the
; pen's colour, the pattern's rect)
:RELEASE
        LDA :TOOL
        CMP #2
        BCC :RL9
        LDA :BANDON
        BEQ :RL9
        JSR :BANDXOR
        STZ :BANDON
        LDA :TOOL
        CMP #3
        BEQ :RL_PAT
        JSR :RFROMS
        LDA #1
        STA :RH
        LDA :FG
        JSR :CFILL
        JSR :RFROMS
        LDA :SRY
        CLC
        ADC :SRH
        DEC A
        STA :RY
        LDA #1
        STA :RH
        LDA :FG
        JSR :CFILL
        JSR :RFROMS
        LDA #1
        STA :RW
        STZ :RW+1
        LDA :FG
        JSR :CFILL
        JSR :RFROMS
        JSR :XRIGHT
        LDA #1
        STA :RW
        STZ :RW+1
        LDA :FG
        JMP :CFILL
:RL_PAT JSR :RFROMS
        JMP :CPAT
:RL9    RTS
;
; The pen's stroke from its last position to the pointer: a horizontal FILL at the old y, a
; vertical one at the new x (an L); DRAW 3x3 in the pen's colour, ERASE 8x8 in the paper's; the
; height kept above the toolbar
:STROKE LDA :TOOL
        BNE :ST1
        LDA #3
        STA :BS
        LDA :FG
        STA :BC
        BRA :ST2
:ST1    LDA #8
        STA :BS
        LDA :BG
        STA :BC
:ST2    LDA :PX
        STA :XA
        LDA :PX+1
        STA :XA+1
        LDA :CX
        STA :XB
        LDA :CX+1
        STA :XB+1
        JSR :SPANX
        LDA :SPX
        STA :RX
        LDA :SPX+1
        STA :RX+1
        LDA :BS
        DEC A
        CLC
        ADC :SPW
        STA :RW
        LDA :SPW+1
        ADC #0
        STA :RW+1
        LDA :PY
        STA :RY
        LDA :BS
        JSR :CLIPH
        LDA :BC
        JSR :CFILL
        LDA :PY
        STA :YA
        LDA :CY
        STA :YB
        JSR :SPANY
        LDA :CX
        STA :RX
        LDA :CX+1
        STA :RX+1
        LDA :BS
        STA :RW
        STZ :RW+1
        LDA :SPY
        STA :RY
        LDA :BS
        DEC A
        CLC
        ADC :SPH
        JSR :CLIPH
        LDA :BC
        JSR :CFILL
        LDA :CX
        STA :PX
        LDA :CX+1
        STA :PX+1
        LDA :CY
        STA :PY
        RTS
; RH the height A, at most what is left of the canvas under RY
:CLIPH  STA :RH
        LDA #:BARY
        SEC
        SBC :RY
        CMP :RH
        BCS :CH9
        STA :RH
:CH9    RTS
;
; The span of two x (XA, XB): its first (SPX) and its width (SPW), both ends in
:SPANX  SEC
        LDA :XB
        SBC :XA
        STA :D
        LDA :XB+1
        SBC :XA+1
        STA :D+1
        BCS :SX1
        LDA :XB
        STA :SPX
        LDA :XB+1
        STA :SPX+1
        SEC
        LDA #0
        SBC :D
        STA :D
        LDA #0
        SBC :D+1
        STA :D+1
        BRA :SX2
:SX1    LDA :XA
        STA :SPX
        LDA :XA+1
        STA :SPX+1
:SX2    LDA :D
        CLC
        ADC #1
        STA :SPW
        LDA :D+1
        ADC #0
        STA :SPW+1
        RTS
; The same of two y (YA, YB): SPY, SPH
:SPANY  LDA :YA
        CMP :YB
        BCC :SY1
        LDX :YB
        STX :SPY
        SEC
        SBC :YB
        BRA :SY2
:SY1    STA :SPY
        LDA :YB
        SEC
        SBC :YA
:SY2    INC A
        STA :SPH
        RTS
;
; The rect from the anchor to the pointer, saved (SRX...)
:MKRECT LDA :AX
        STA :XA
        LDA :AX+1
        STA :XA+1
        LDA :CX
        STA :XB
        LDA :CX+1
        STA :XB+1
        JSR :SPANX
        LDA :SPX
        STA :SRX
        LDA :SPX+1
        STA :SRX+1
        LDA :SPW
        STA :SRW
        LDA :SPW+1
        STA :SRW+1
        LDA :AY
        STA :YA
        LDA :CY
        STA :YB
        JSR :SPANY
        LDA :SPY
        STA :SRY
        LDA :SPH
        STA :SRH
        RTS
; The saved rect in the command's
:RFROMS LDA :SRX
        STA :RX
        LDA :SRX+1
        STA :RX+1
        LDA :SRY
        STA :RY
        LDA :SRW
        STA :RW
        LDA :SRW+1
        STA :RW+1
        LDA :SRH
        STA :RH
        RTS
; RX the saved rect's last column
:XRIGHT LDA :SRX
        CLC
        ADC :SRW
        STA :RX
        LDA :SRX+1
        ADC :SRW+1
        STA :RX+1
        LDA :RX
        BNE :XR1
        DEC :RX+1
:XR1    DEC :RX
        RTS
;
; The band: the saved rect's outline XORed with a line of the colour 15 (COPY, XOR: twice, it is gone).
; Four edges, none drawn twice (it would cancel): the top, the bottom if the rect is 2 high or more,
; the sides between them if 3 high or more, the right one if 2 wide or more
:BANDXOR
        JSR :RFROMS
        LDA #1
        STA :RH
        LDA #200
        JSR :CXOR
        LDA :SRH
        CMP #2
        BCC :BX9
        JSR :RFROMS
        LDA :SRY
        CLC
        ADC :SRH
        DEC A
        STA :RY
        LDA #1
        STA :RH
        LDA #200
        JSR :CXOR
        LDA :SRH
        CMP #3
        BCC :BX9
        LDA :SRX
        STA :RX
        LDA :SRX+1
        STA :RX+1
        LDA :SRY
        INC A
        STA :RY
        LDA #1
        STA :RW
        STZ :RW+1
        LDA :SRH
        SEC
        SBC #2
        STA :RH
        LDA #202
        JSR :CXOR
        LDA :SRW+1
        BNE :BXR
        LDA :SRW
        CMP #2
        BCC :BX9
:BXR    JSR :XRIGHT
        LDA #202
        JSR :CXOR
:BX9    RTS
;
; ---- The toolbar ----
; A click on it (the button just pressed): a colour is the pen's (12 dots a colour from x 4), a
; pattern (14 from x 200), a tool (48 from x 4)
:CLICK  LDA :MY
        CMP #189
        BCS :CK_TOOLS
        LDA :MX+1
        BNE :CK_PAT
        LDA :MX
        CMP #200
        BCS :CK_PAT
        SEC
        SBC #4
        BCC :CK9
        LDX #0
:CK1    CMP #12
        BCC :CK2
        SBC #12
        INX
        BRA :CK1
:CK2    CPX #16
        BCS :CK9
        STX :FG
:CK_SET LDA #1
        STA :DIRTY
:CK9    RTS
:CK_PAT LDA :MX
        SEC
        SBC #200
        LDX #0
:CK3    CMP #14
        BCC :CK4
        SBC #14
        INX
        BRA :CK3
:CK4    CPX #8
        BCS :CK9
        STX :PAT
        BRA :CK_SET
:CK_TOOLS
        LDA :MX+1
        BNE :CK9
        LDA :MX
        SEC
        SBC #4
        BCC :CK9
        LDX #0
:CK5    CMP #48
        BCC :CK6
        SBC #48
        INX
        BRA :CK5
:CK6    CPX #4
        BCS :CK9
        STX :TOOL
        BRA :CK_SET
;
; The toolbar's fixed part, once: the 16 colours (11x9 from x 4, y 177) and the 8 patterns (13x9
; from x 200), white on black
:DRAWBAR
        LDA #4
        STA :XA
        STZ :XA+1
        STZ :T0
:DB1    LDA :XA
        STA :RX
        LDA :XA+1
        STA :RX+1
        LDA #177
        STA :RY
        LDA #11
        STA :RW
        STZ :RW+1
        LDA #9
        STA :RH
        LDA :T0
        JSR :CFILL
        LDA :XA
        CLC
        ADC #12
        STA :XA
        BCC :DB2
        INC :XA+1
:DB2    INC :T0
        LDA :T0
        CMP #16
        BNE :DB1
        LDA #200
        STA :XA
        STZ :XA+1
        STZ :T0
:DB3    LDA :XA
        STA :RX
        LDA :XA+1
        STA :RX+1
        LDA #177
        STA :RY
        LDA #13
        STA :RW
        STZ :RW+1
        LDA #9
        STA :RH
        LDA #3
        JSR :PB
        JSR :PUTRECT
        LDA :T0
        ASL
        ASL
        ASL
        TAX
        LDY #8
:DB4    LDA :PATS,X
        JSR :PB
        INX
        DEY
        BNE :DB4
        LDA #15
        JSR :PB
        LDA #0
        JSR :PB
        LDA :XA
        CLC
        ADC #14
        STA :XA
        BCC :DB5
        INC :XA+1
:DB5    INC :T0
        LDA :T0
        CMP #8
        BNE :DB3
        RTS
;
; The toolbar's changing part: its lower rows cleared; the pen's colour and the pattern marked
; (a white line under them); the 4 tools, the chosen one lit; the pen, the paper and the pattern
; as they will draw
:BARDYN LDA #0
        STA :RX
        STA :RX+1
        LDA #186
        STA :RY
        LDA #<320
        STA :RW
        LDA #>320
        STA :RW+1
        LDA #14
        STA :RH
        LDA #16
        JSR :CFILL
        ; the colour's mark: x = 4 + 12 * pen
        LDA :FG
        ASL
        ASL
        STA :T0
        ASL
        CLC
        ADC :T0
        CLC
        ADC #4
        STA :RX
        STZ :RX+1
        LDA #186
        STA :RY
        LDA #11
        STA :RW
        STZ :RW+1
        LDA #2
        STA :RH
        LDA #15
        JSR :CFILL
        ; the pattern's: x = 200 + 14 * pattern
        LDA :PAT
        ASL
        STA :T0
        ASL
        ASL
        ASL
        SEC
        SBC :T0
        CLC
        ADC #200
        STA :RX
        LDA #0
        ADC #0
        STA :RX+1
        LDA #13
        STA :RW
        LDA #15
        JSR :CFILL
        ; the tools: T0 the tool, T1 its cell's x
        STZ :T0
        LDA #4
        STA :T1
:DT1    LDA :T1
        STA :RX
        STZ :RX+1
        LDA #189
        STA :RY
        LDA #46
        STA :RW
        STZ :RW+1
        LDA #10
        STA :RH
        LDA #17
        LDX :T0
        CPX :TOOL
        BNE :DT2
        LDA #18
:DT2    JSR :CFILL
        LDA #12
        JSR :PB
        LDX :T0
        LDA :T1
        CLC
        ADC :TXOFS,X
        JSR :PB
        LDA #0
        JSR :PB
        LDA #190
        JSR :PB
        LDA #0
        JSR :PB
        LDA :NAMLO,X
        JSR :PB
        LDA :NAMHI,X
        JSR :PB
        LDA :NAMLEN,X
        JSR :PB
        LDA #$FF
        JSR :PB
        LDA #8
        JSR :PB
        LDA #15
        CPX :TOOL
        BNE :DT3
        LDA #0
:DT3    JSR :PB
        LDA #0
        JSR :PB
        LDA #$80
        JSR :PB
        LDA :T1
        CLC
        ADC #48
        STA :T1
        INC :T0
        LDA :T0
        CMP #4
        BEQ :DT4
        JMP :DT1
:DT4    ; the pen's, the paper's, the pattern's
        LDA #204
        STA :RX
        LDA #18
        STA :RW
        LDA #189
        STA :RY
        LDA #10
        STA :RH
        LDA :FG
        JSR :CFILL
        LDA #224
        STA :RX
        LDA :BG
        JSR :CFILL
        LDA #244
        STA :RX
        LDA #20
        STA :RW
        JMP :CPAT
;
; The cursor: the table's entry 0 on the pointer, sent (SPRITES 0, 1)
:SPRT   LDA :MX
        STA :TABLE
        LDA :MX+1
        STA :TABLE+1
        LDA :MY
        STA :TABLE+2
        STZ :TABLE+3
        LDA #9
        JSR :PB
        LDA #0
        JSR :PB
        LDA #1
        JSR :PB
        LDA #<:TABLE
        JSR :PB
        LDA #>:TABLE
        JMP :PB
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
:RPALDT LDA :PAL_DAT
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
:NIO    EQU 12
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
; The palette's entries 0-19 (60 bytes) kept in PALSAVE, and put back
:SAVEPAL
        LDA #0
        JSR :WPALIX
        TAX
:SV1    JSR :RPALDT
        STA :PALSAVE,X
        INX
        CPX #60
        BNE :SV1
        RTS
:RESTPAL
        LDA #0
        JSR :WPALIX
        TAX
:RS1    LDA :PALSAVE,X
        JSR :WPALDT
        INX
        CPX #60
        BNE :RS1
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
; The mouse on, clamped: x 0-319, y 0-199 (the bounds in slot 0's holes: the lowest, then the
; highest)
:MSETUP JSR :MINIT
        STZ :MXLO
        STZ :MXHI
        LDA #<319
        STA :MYLO
        LDA #>319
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
        JMP :MSET
;
; ---- The tables ----
; The 8 patterns (bit 7 the left dot): solid, a dither, a light one, lines, bars, diagonals,
; bricks, a grid
:PATS   .DB $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF
        .DB $AA, $55, $AA, $55, $AA, $55, $AA, $55
        .DB $88, $00, $22, $00, $88, $00, $22, $00
        .DB $FF, $00, $FF, $00, $FF, $00, $FF, $00
        .DB $CC, $CC, $CC, $CC, $CC, $CC, $CC, $CC
        .DB $11, $22, $44, $88, $11, $22, $44, $88
        .DB $FF, $80, $80, $80, $FF, $08, $08, $08
        .DB $FF, $88, $88, $88, $FF, $88, $88, $88
; The tools' names, centred in their cells (46 wide): their offsets, lengths, addresses
:TXOFS  .DB 7, 3, 11, 7
:NAMLEN .DB 4, 5, 3, 4
:NAMLO  .DB <:N0, <:N1, <:N2, <:N3
:NAMHI  .DB >:N0, >:N1, >:N2, >:N3
:N0     .STR "DRAW"
:N1     .STR "ERASE"
:N2     .STR "BOX"
:N3     .STR "PAT8"
;
; ---- The lists ----
; The last: the sprites hidden (the table cleared)
:QUITLIST
        .DB 9, 0, 64
        .DW :TABLE
        .DB 0
; The first: the display at 0, 0; the cycling stopped; the sprites hidden; the canvas white; the
; toolbar's background; the lines the band is XORed from (a horizontal one at row 200, a vertical
; one at rows 202-377), all colour 15; the cursor's image
:SETUP  .DB 7
        .DW 0, 0
        .DB 8, 0, 0, 1, 0, 0
        .DB 8, 1, 0, 1, 0, 0
        .DB 8, 2, 0, 1, 0, 0
        .DB 8, 3, 0, 1, 0, 0
        .DB 9, 0, 64
        .DW :TABLE
        .DB 1
        .DW 0, 0, 320, 176
        .DB 15
        .DB 1
        .DW 0, 176, 320, 24
        .DB 16
        .DB 1
        .DW 0, 200, 320, 1
        .DB 15
        .DB 1
        .DW 0, 202, 1, 176
        .DB 15
        .DB 6
        .DW 0, 380, 8, 8, :CURIMG, 8
        .DB 0
;
; PALETTE: blocks of the first entry, the count, then their red, green, blue; a count of 0 ends it.
; 0-15 each with its complement at 15 minus it (the XOR's), 16 the toolbar, 17 a tool's cell,
; 18 the chosen one, 19 the cursor's key colour
:PALETTE
        .DB 0, 20
        .DB 0, 0, 0
        .DB 0, 0, 160
        .DB 0, 120, 0
        .DB 0, 128, 128
        .DB 160, 0, 0
        .DB 140, 0, 140
        .DB 140, 80, 20
        .DB 90, 90, 90
        .DB 190, 190, 190
        .DB 110, 170, 255
        .DB 120, 255, 120
        .DB 120, 255, 255
        .DB 255, 120, 120
        .DB 255, 130, 255
        .DB 255, 255, 80
        .DB 255, 255, 255
        .DB 50, 50, 70
        .DB 100, 100, 130
        .DB 255, 200, 60
        .DB 255, 0, 255
        .DB 0, 0
; The cursor, 8x8: an arrow, black edged (0), white inside (15), 19 left out
:CURIMG
        .DB 0, 19, 19, 19, 19, 19, 19, 19
        .DB 0, 0, 19, 19, 19, 19, 19, 19
        .DB 0, 15, 0, 19, 19, 19, 19, 19
        .DB 0, 15, 15, 0, 19, 19, 19, 19
        .DB 0, 15, 15, 15, 0, 19, 19, 19
        .DB 0, 15, 15, 15, 15, 0, 19, 19
        .DB 0, 0, 0, 0, 0, 0, 19, 19
        .DB 19, 19, 19, 19, 19, 19, 19, 19
.
