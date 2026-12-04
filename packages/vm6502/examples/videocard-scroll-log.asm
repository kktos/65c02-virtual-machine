asm $6000
; Video card example: DISPLAY, a log window scrolling up as lines arrive, as a terminal does
; (see docs/apple2/VIDEOCARD.md). New text comes in at the bottom; the old lines leave at the top
; and never come back, though the display start still wraps.
;
; The trick, the one the 8-bit consoles used: the VRAM is a ring of 819 rows, the screen a
; window of 200 on it. A new line is drawn just below the window (off screen), then the display
; start moves down until it shows: nothing is copied, a line costs one FILL and two EXPANDs. The
; rows that left at the top are reused, much later, for the lines arriving at the bottom.
; A line is 9 rows: 819 = 9 * 91, so the ring holds 91 lines exactly and none ever straddles
; its seam (the last row, back to the first): a line is always one rect.
;
; The lines arrive at random; space sends a burst of 20. The window scrolls a dot or two a frame
; for one line, faster when it is behind (its distance / 8 + 1 rows a frame, slowing down as it
; gets there). Esc returns, the //e's modes back.
; Drop this file on the emulator or paste it in the debugger console (it assembles at $6000
; with the mini-assembler), then 6000G in the console, CALL 24576 from BASIC or 6000G from
; the Monitor. It finds the card's slot (its ROM's ID bytes); without one, it beeps and returns.
;
; Mini-assembler: comments on lines of their own, labels local (":") so none is saved
; as a symbol.
;
; Registers, at $C080 + slot * $10 + offset: X holds slot * $10
:MODE     EQU $C080
:VBL      EQU $C087
:CMD_LO   EQU $C08A
:CMD_HI   EQU $C08B
:GO       EQU $C08C
; INTCXROM: read (bit 7 set: the //e's internal ROM at $C100-$CFFF), off, on
:RDCXROM  EQU $C015
:SLOTCX   EQU $C006
:INTCX    EQU $C007
; The keyboard: the last key (bit 7 a new one), its strobe; space, Esc
:KBD      EQU $C000
:KBDSTRB  EQU $C010
:K_SPACE  EQU $A0
:K_ESC    EQU $9B
;
; The ring: the VRAM's rows; a line's rows, its slot's
:RING_LO  EQU $33
:RING_HI  EQU $03
:LINE_H   EQU 9
; A line's characters: its number (4 digits), a space, its message (33)
:LEN      EQU 38
:MSG_LEN  EQU 33
; The window's distance to the last line, at most: 24 lines ahead (with the 23 shown, far from
; the ring's 91: a line is never drawn over one still shown)
:DMAX     EQU 216
; A line arrives on a frame when the random byte is below this: about 3 a second
:CHANCE   EQU 12
; The line's text and its glyphs' rows (1bpp, a row every LEN bytes)
:LBUF     EQU $6E00
:BITS     EQU $6E40
; Zero page: a glyph's pointer, the bits' pointer, slot * $10, a counter
:GLY      EQU $06
:SLOT16   EQU $08
:I        EQU $09
:DST      EQU $FA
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
        STA :KBDSTRB
        ; 320x200x8, the VRAM cleared, the window at its start
        LDA #1
        STA :MODE,X
        LDA #<:SETUP
        LDY #>:SETUP
        JSR :RUN
        ; Empty: the first lines arrive at once, scrolling in
        LDA #23
        STA :BURST
;
; A frame: wait for the VBL's start (its interrupt pending, enabled or not: the IRQ stays off),
; then the keys, a line maybe, the window moved (shown from the next VBL)
:FRAME  LDX :SLOT16
        LDA :VBL,X
        BPL :FRAME
        ; Cleared, the interrupt kept off
        LDA #$80
        STA :VBL,X
        INC :TICK
        LDA :KBD
        BPL :ARRIVE
        STA :KBDSTRB
        CMP #:K_ESC
        BEQ :QUIT
        CMP #:K_SPACE
        BNE :ARRIVE
        LDA #20
        STA :BURST
;
; A line arrives: from a burst, or at random; not when the window is too far behind
:ARRIVE LDA :D
        CMP #:DMAX
        BCS :SCROLL
        LDA :BURST
        BEQ :ARRND
        DEC :BURST
        JMP :ARNEW
:ARRND  JSR :RANDOM
        CMP #:CHANCE
        BCS :SCROLL
:ARNEW  JSR :NEWLINE
        ; The window, a line further from it
        CLC
        LDA :D
        ADC #:LINE_H
        STA :D
;
; The window moved towards the last line: D / 8 + 1 rows (at most D), the display start wrapping
; at the ring's end
:SCROLL LDA :D
        BEQ :FRAME
        LSR
        LSR
        LSR
        CLC
        ADC #1
        STA :STEP
        SEC
        LDA :D
        SBC :STEP
        STA :D
        CLC
        LDA :ROW
        ADC :STEP
        STA :ROW
        LDA :ROW+1
        ADC #0
        STA :ROW+1
        ; 819 or more: back by 819 (at most 818 + 28: its high byte 3)
        CMP #:RING_HI
        BCC :SEND
        LDA :ROW
        CMP #:RING_LO
        BCC :SEND
        SBC #:RING_LO
        STA :ROW
        LDA #0
        STA :ROW+1
:SEND   LDX :SLOT16
        LDA #<:DLIST
        LDY #>:DLIST
        JSR :RUN
        JMP :FRAME
;
; Esc: the display start back at 0, 0 (it scrolls the //e's text too), the //e's modes back
:QUIT   LDA #0
        STA :ROW
        STA :ROW+1
        LDA #<:DLIST
        LDY #>:DLIST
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
; A random byte in A: an 8-bit LFSR (x^8 + x^4 + x^3 + x^2 + 1, all 255 values but 0)
:RANDOM LDA :SEED
        ASL
        BCC :RNDOK
        EOR #$1D
:RNDOK  STA :SEED
        RTS
;
; The next line, drawn at the ring's next slot (below the window): its number, a message at
; random in its level's colour, over a band (the zebra's, by the number)
:NEWLINE
        ; Its number: the last one + 1, in decimal (BCD)
        SED
        CLC
        LDA :NUM
        ADC #1
        STA :NUM
        LDA :NUM+1
        ADC #0
        STA :NUM+1
        CLD
        LDY #0
        LDA :NUM+1
        JSR :DIGITS
        LDA :NUM
        JSR :DIGITS
        LDA #$20
        STA :LBUF,Y
        ; Its message, its colour: the random byte mixed with the frame's count (after a line
        ; arrived at random, the byte was below CHANCE: the LFSR's next one, alone, is one of few)
        JSR :RANDOM
        EOR :TICK
        AND #$0F
        TAX
        LDA :MSGLO,X
        STA :GLY
        LDA :MSGHI,X
        STA :GLY+1
        LDA :MSGCOL,X
        STA :LCOL
        LDY #0
:MCOPY  LDA (:GLY),Y
        STA :LBUF+5,Y
        INY
        CPY #:MSG_LEN
        BCC :MCOPY
        ; Its band: odd numbers black, even ones a dark blue
        LDA :NUM
        AND #1
        TAX
        LDA :ZEBRA,X
        STA :BAND
        ; Its rect: the slot's rows, the text a row down
        LDA :NEXTY
        STA :FILLY
        LDA :NEXTY+1
        STA :FILLY+1
        CLC
        LDA :NEXTY
        ADC #1
        STA :NUMY
        STA :TEXTY
        LDA :NEXTY+1
        ADC #0
        STA :NUMY+1
        STA :TEXTY+1
        JSR :RENDER
        LDX :SLOT16
        LDA #<:LLIST
        LDY #>:LLIST
        JSR :RUN
        ; The next slot: 9 rows down, the ring's end back to 0 (819 a multiple of 9: reached exactly)
        CLC
        LDA :NEXTY
        ADC #:LINE_H
        STA :NEXTY
        LDA :NEXTY+1
        ADC #0
        STA :NEXTY+1
        CMP #:RING_HI
        BNE :NLDONE
        LDA :NEXTY
        CMP #:RING_LO
        BNE :NLDONE
        LDA #0
        STA :NEXTY
        STA :NEXTY+1
:NLDONE RTS
;
; A's two BCD digits at LBUF+Y, Y moved past them
:DIGITS PHA
        LSR
        LSR
        LSR
        LSR
        ORA #$30
        STA :LBUF,Y
        INY
        PLA
        AND #$0F
        ORA #$30
        STA :LBUF,Y
        INY
        RTS
;
; The line's glyphs at BITS: character n's 8 rows at BITS+n, BITS+n+LEN... BITS+n+7*LEN
:RENDER LDA #0
        STA :I
:RCHAR  LDY :I
        ; Its glyph: FONT + (the character - $20) * 8
        LDA :LBUF,Y
        SEC
        SBC #$20
        STA :GLY
        LDA #0
        STA :GLY+1
        ASL :GLY
        ROL :GLY+1
        ASL :GLY
        ROL :GLY+1
        ASL :GLY
        ROL :GLY+1
        CLC
        LDA :GLY
        ADC #<:FONT
        STA :GLY
        LDA :GLY+1
        ADC #>:FONT
        STA :GLY+1
        ; DST = BITS + n
        TYA
        CLC
        ADC #<:BITS
        STA :DST
        LDA #>:BITS
        ADC #0
        STA :DST+1
        ; Its 8 rows, a row every LEN bytes (X 0: (DST,X) is (DST))
        LDX #0
        LDY #0
:RROW   LDA (:GLY),Y
        STA (:DST,X)
        CLC
        LDA :DST
        ADC #:LEN
        STA :DST
        BCC :RNEXT
        INC :DST+1
:RNEXT  INY
        CPY #8
        BCC :RROW
        INC :I
        LDA :I
        CMP #:LEN
        BCC :RCHAR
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
        STA :GLY+1
        LDA #0
        STA :GLY
        LDY #5
:CHECK  STY :I
        LDA :IDOFS,Y
        TAY
        LDA (:GLY),Y
        LDY :I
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
; The state: the window's distance to the last line (rows), this frame's step, the lines of
; a burst still to come, the random seed, the frames counted, the last number (BCD), the next
; line's slot (its row)
:D      .DB 0
:STEP   .DB 0
:BURST  .DB 0
:SEED   .DB $A7
:TICK   .DB 0
:NUM    .DW 0
:NEXTY  .DW 207
; The bands' colours: dark blue (the palette's cube, 0 0 1), black
:ZEBRA  .DB 33, 0
;
; The first list: the VRAM cleared, the window at row 7 (empty: its last row 206, just above the
; first slot, 207), the palette's cycling stopped (what a program before left)
; FILL: the VRAM, its 819 rows, black
:SETUP  .DB 1
        .DW 0, 0, 320, 819
        .DB 0
; DISPLAY: row 7, column 0
        .DB 7
        .DW 7, 0
; CYCLE: its 4 ranges stopped (0 frames a step)
        .DB 8, 0, 0, 1, 0, 0
        .DB 8, 1, 0, 1, 0, 0
        .DB 8, 2, 0, 1, 0, 0
        .DB 8, 3, 0, 1, 0, 0
        .DB 0
;
; The list of each frame: DISPLAY, the display start (row 0-818, column 0), then END
:DLIST  .DB 7
:ROW    .DW 7
        .DW 0
        .DB 0
;
; The list of a new line: its band, its number, its message (NEWLINE sets the rows, the colours)
; FILL: the band, 320x9
:LLIST  .DB 1
        .DW 0
:FILLY  .DW 0
        .DW 320, :LINE_H
:BAND   .DB 0
; EXPAND: the number, 4 glyphs, light blue, TRANSPARENT (only the glyphs' dots drawn)
        .DB 5
        .DW 8
:NUMY   .DW 0
        .DW 32, 8, :BITS, :LEN
        .DB 7, 0, $80
; EXPAND: the message, 33 glyphs from the 6th, its level's colour, TRANSPARENT
        .DB 5
        .DW 48
:TEXTY  .DW 0
        .DW 264, 8, :BITS+5, :LEN
:LCOL   .DB 15
        .DB 0, $80
        .DB 0
;
; The messages, 33 characters each; their colours: info light grey, ok light green, warn
; yellow, error orange
:MSG0    .STR "info  card found, ID bytes ok    "
:MSG1    .STR "ok    block $0002 read           "
:MSG2    .STR "info  vbl: 17030 cycles a frame  "
:MSG3    .STR "ok    list ran, 3 commands       "
:MSG4    .STR "warn  slot 4: no answer          "
:MSG5    .STR "info  display start moved        "
:MSG6    .STR "ok    palette set, 256 colours   "
:MSG7    .STR "error checksum $A5, wanted $5A   "
:MSG8    .STR "info  line drawn off screen      "
:MSG9    .STR "ok    font loaded, 96 glyphs     "
:MSGA    .STR "info  ring: 91 lines of 9 rows   "
:MSGB    .STR "warn  keyboard buffer full       "
:MSGC    .STR "ok    sprite table sent          "
:MSGD    .STR "info  bus clock 1.02 MHz         "
:MSGE    .STR "error dma past $FFFF, wrapped    "
:MSGF    .STR "ok    collision masks cleared    "
:MSGLO  .DB <:MSG0,<:MSG1,<:MSG2,<:MSG3,<:MSG4,<:MSG5,<:MSG6,<:MSG7
        .DB <:MSG8,<:MSG9,<:MSGA,<:MSGB,<:MSGC,<:MSGD,<:MSGE,<:MSGF
:MSGHI  .DB >:MSG0,>:MSG1,>:MSG2,>:MSG3,>:MSG4,>:MSG5,>:MSG6,>:MSG7
        .DB >:MSG8,>:MSG9,>:MSGA,>:MSGB,>:MSGC,>:MSGD,>:MSGE,>:MSGF
:MSGCOL .DB 10,12,10,12,13,10,12,9,10,12,10,13,12,10,9,12
;
; The glyphs of $20-$7F (ASCII: space to DEL): the card's font (video.card.font.ts), 8 rows each
; from the top, bit 7 the left dot
:FONT   .DB $00,$00,$00,$00,$00,$00,$00,$00
        .DB $10,$10,$10,$10,$10,$00,$10,$00
        .DB $28,$28,$28,$00,$00,$00,$00,$00
        .DB $28,$28,$7C,$28,$7C,$28,$28,$00
        .DB $10,$3C,$50,$38,$14,$78,$10,$00
        .DB $60,$64,$08,$10,$20,$4C,$0C,$00
        .DB $20,$50,$50,$20,$54,$48,$34,$00
        .DB $10,$10,$10,$00,$00,$00,$00,$00
        .DB $10,$20,$40,$40,$40,$20,$10,$00
        .DB $10,$08,$04,$04,$04,$08,$10,$00
        .DB $10,$54,$38,$10,$38,$54,$10,$00
        .DB $00,$10,$10,$7C,$10,$10,$00,$00
        .DB $00,$00,$00,$00,$10,$10,$20,$00
        .DB $00,$00,$00,$7C,$00,$00,$00,$00
        .DB $00,$00,$00,$00,$00,$00,$10,$00
        .DB $00,$04,$08,$10,$20,$40,$00,$00
        .DB $38,$44,$4C,$54,$64,$44,$38,$00
        .DB $10,$30,$10,$10,$10,$10,$38,$00
        .DB $38,$44,$04,$18,$20,$40,$7C,$00
        .DB $7C,$04,$08,$18,$04,$44,$38,$00
        .DB $08,$18,$28,$48,$7C,$08,$08,$00
        .DB $7C,$40,$78,$04,$04,$44,$38,$00
        .DB $1C,$20,$40,$78,$44,$44,$38,$00
        .DB $7C,$04,$08,$10,$20,$20,$20,$00
        .DB $38,$44,$44,$38,$44,$44,$38,$00
        .DB $38,$44,$44,$3C,$04,$08,$70,$00
        .DB $00,$00,$10,$00,$10,$00,$00,$00
        .DB $00,$00,$10,$00,$10,$10,$20,$00
        .DB $08,$10,$20,$40,$20,$10,$08,$00
        .DB $00,$00,$7C,$00,$7C,$00,$00,$00
        .DB $20,$10,$08,$04,$08,$10,$20,$00
        .DB $38,$44,$08,$10,$10,$00,$10,$00
        .DB $38,$44,$54,$5C,$58,$40,$3C,$00
        .DB $10,$28,$44,$44,$7C,$44,$44,$00
        .DB $78,$44,$44,$78,$44,$44,$78,$00
        .DB $38,$44,$40,$40,$40,$44,$38,$00
        .DB $78,$44,$44,$44,$44,$44,$78,$00
        .DB $7C,$40,$40,$78,$40,$40,$7C,$00
        .DB $7C,$40,$40,$78,$40,$40,$40,$00
        .DB $3C,$40,$40,$40,$4C,$44,$3C,$00
        .DB $44,$44,$44,$7C,$44,$44,$44,$00
        .DB $38,$10,$10,$10,$10,$10,$38,$00
        .DB $04,$04,$04,$04,$04,$44,$38,$00
        .DB $44,$48,$50,$60,$50,$48,$44,$00
        .DB $40,$40,$40,$40,$40,$40,$7C,$00
        .DB $44,$6C,$54,$54,$44,$44,$44,$00
        .DB $44,$44,$64,$54,$4C,$44,$44,$00
        .DB $38,$44,$44,$44,$44,$44,$38,$00
        .DB $78,$44,$44,$78,$40,$40,$40,$00
        .DB $38,$44,$44,$44,$54,$48,$34,$00
        .DB $78,$44,$44,$78,$50,$48,$44,$00
        .DB $38,$44,$40,$38,$04,$44,$38,$00
        .DB $7C,$10,$10,$10,$10,$10,$10,$00
        .DB $44,$44,$44,$44,$44,$44,$38,$00
        .DB $44,$44,$44,$44,$44,$28,$10,$00
        .DB $44,$44,$44,$54,$54,$6C,$44,$00
        .DB $44,$44,$28,$10,$28,$44,$44,$00
        .DB $44,$44,$28,$10,$10,$10,$10,$00
        .DB $7C,$04,$08,$10,$20,$40,$7C,$00
        .DB $7C,$60,$60,$60,$60,$60,$7C,$00
        .DB $00,$40,$20,$10,$08,$04,$00,$00
        .DB $7C,$0C,$0C,$0C,$0C,$0C,$7C,$00
        .DB $00,$00,$10,$28,$44,$00,$00,$00
        .DB $00,$00,$00,$00,$00,$00,$00,$FF
        .DB $20,$10,$08,$00,$00,$00,$00,$00
        .DB $00,$00,$38,$04,$3C,$44,$3C,$00
        .DB $40,$40,$78,$44,$44,$44,$78,$00
        .DB $00,$00,$3C,$40,$40,$40,$3C,$00
        .DB $04,$04,$3C,$44,$44,$44,$3C,$00
        .DB $00,$00,$38,$44,$7C,$40,$3C,$00
        .DB $18,$24,$20,$78,$20,$20,$20,$00
        .DB $00,$00,$38,$44,$44,$3C,$04,$38
        .DB $40,$40,$78,$44,$44,$44,$44,$00
        .DB $10,$00,$30,$10,$10,$10,$38,$00
        .DB $08,$00,$18,$08,$08,$08,$48,$30
        .DB $40,$40,$44,$48,$70,$48,$44,$00
        .DB $30,$10,$10,$10,$10,$10,$38,$00
        .DB $00,$00,$6C,$54,$54,$54,$44,$00
        .DB $00,$00,$78,$44,$44,$44,$44,$00
        .DB $00,$00,$38,$44,$44,$44,$38,$00
        .DB $00,$00,$78,$44,$44,$78,$40,$40
        .DB $00,$00,$3C,$44,$44,$3C,$04,$04
        .DB $00,$00,$5C,$60,$40,$40,$40,$00
        .DB $00,$00,$3C,$40,$38,$04,$78,$00
        .DB $20,$20,$78,$20,$20,$24,$18,$00
        .DB $00,$00,$44,$44,$44,$4C,$34,$00
        .DB $00,$00,$44,$44,$44,$28,$10,$00
        .DB $00,$00,$44,$44,$54,$54,$6C,$00
        .DB $00,$00,$44,$28,$10,$28,$44,$00
        .DB $00,$00,$44,$44,$44,$3C,$04,$38
        .DB $00,$00,$7C,$08,$10,$20,$7C,$00
        .DB $1C,$30,$30,$60,$30,$30,$1C,$00
        .DB $10,$10,$10,$10,$10,$10,$10,$10
        .DB $70,$18,$18,$0C,$18,$18,$70,$00
        .DB $34,$58,$00,$00,$00,$00,$00,$00
        .DB $00,$54,$28,$54,$28,$54,$00,$00
.
