asm $300
; MENU.FX: demo.bas' & command, strings drawn straight into the 40-column text page in the video
; card's console colours: no COUT, no PRINT (docs/apple2/DEMOS.md, The menu's &).
;
;   & row, col, colour, width, string [, colour, width, string]...
;
; row 0-23, col 0-39: where the first segment starts; each segment its string padded with spaces
; to its width, the next one after it; its colour fg + 16 * bg (palette entries 0-15: one argument,
; Applesoft's evaluation of each costing some 600 instructions). Without the card's colours, a
; background (bg not 0) is inverse, lower case shown in capitals. The text page written by
; STA: the card, watching it (COLOURS TRACK, the console's), colours each cell with the pen, set
; here through its CHAR port ($CnF9: Ctrl-F / Ctrl-B and a hex digit); the pen left white on black.
; Nothing printed: the cursor doesn't move, the screen never scrolls (row 23's 40th cell too).
;
; SLOTHI ($300): $C0 + the card's slot, set by demo.bas (POKE 768); 0 without the card's console:
; the colours left out. The & vector ($3F5): JMP $301 (POKE 1013,76: POKE 1014,1: POKE 1015,3).
;
; Making it: at the BASIC prompt, drop this file on the emulator: it assembles at $300; then
; BSAVE MENU.FX,A$300,L<the length the assembler reports> in the disk's EXAMPLES folder.
; $300-$3CE: $3CF is demo.bas' choice.
;
; Applesoft: GETBYT (a byte's expression, in X), COMBYTE (a comma, then GETBYT), CHKCOM (a comma),
; FRMEVL (an expression), FRESTR (a string's: its length in A, its address at INDEX), CHRGOT (the
; character at TXTPTR, again); the Monitor's BASCALC (row A's address at BASL)
:GETBYT   EQU $E6F8
:COMBYTE  EQU $E74C
:CHKCOM   EQU $DEBE
:FRMEVL   EQU $DD7B
:FRESTR   EQU $E5FD
:CHRGOT   EQU $B7
:BASCALC  EQU $FBC1
:INDEX    EQU $5E
:BASL     EQU $28
; Zero page, Applesoft's free bytes: the column, the width, the colours (BG's bit 7: inverse), the
; length, an index
:COL      EQU $06
:WID      EQU $07
:FG       EQU $08
:BG       EQU $09
:LEN      EQU $EB
:IX       EQU $EC
;
:SLOTHI .DB 0
:AMPER  JSR :GETBYT
        TXA
        JSR :BASCALC
        JSR :COMBYTE
        STX :COL
        ; A segment: colour, width, string
:SEG    JSR :COMBYTE
        TXA
        AND #15
        STA :FG
        TXA
        LSR
        LSR
        LSR
        LSR
        STA :BG
        ; Without the colours, a background: inverse
        LDY :SLOTHI
        BNE :SEGW
        TAY
        BEQ :SEGW
        LDA #$80
        STA :BG
:SEGW   JSR :COMBYTE
        STX :WID
        JSR :CHKCOM
        JSR :FRMEVL
        JSR :FRESTR
        STA :LEN
        LDA :FG
        LDX :BG
        JSR :PEN
        LDY #0
        STY :IX
:CH     LDY :IX
        CPY :WID
        BCS :SEGEND
        LDA #$A0
        CPY :LEN
        BCS :PUT
        LDA (:INDEX),Y
        ORA #$80
        ; Inverse: lower case in capitals, then the screen code's bits 6-7 cleared
:PUT    BIT :BG
        BPL :NORM
        CMP #$E0
        BCC :INV
        AND #$DF
:INV    AND #$3F
:NORM   PHA
        LDA :IX
        CLC
        ADC :COL
        TAY
        PLA
        CPY #40
        BCS :SEGEND
        STA (:BASL),Y
        INC :IX
        BNE :CH
        ; The next segment from the column after this one; a comma for another
:SEGEND CLC
        LDA :COL
        ADC :WID
        STA :COL
        JSR :CHRGOT
        CMP #$2C
        BEQ :SEG
        ; The pen back: white on black
        LDA #15
        LDX #0
;
; The pen: fg in A (bits 0-3), bg in X, sent to the card's CHAR port; nothing without the card
:PEN    LDY :SLOTHI
        BEQ :PDONE
        STY :CHAR+2
        AND #15
        TAY
        LDA #$86
        JSR :CHAR
        LDA :HEX,Y
        JSR :CHAR
        TXA
        AND #15
        TAY
        LDA #$82
        JSR :CHAR
        LDA :HEX,Y
:CHAR   STA $C0F9
:PDONE  RTS
:HEX    .STR "0123456789ABCDEF"
.
