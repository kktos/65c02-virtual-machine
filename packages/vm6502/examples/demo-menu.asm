asm $2800
; MENU.FX: demo.bas' & commands, strings drawn straight into the 40-column text page in the video
; card's console colours: no COUT, no PRINT (docs/apple2/DEMOS.md, The menu's &).
;
;   & row, col, colour, width, string [, colour, width, string]...
;
; row 0-23, col 0-39: where the first segment starts; each segment its string padded with spaces
; to its width, the next one after it; its colour fg + 16 * bg (palette entries 0-15).
;
;   &M sel, old
;
; The menu itself, from demo.bas' arrays F$ (the files), T$ (the titles), L$ (the descriptions, 4
; lines a demo), read where Applesoft keeps them: row old drawn as not chosen, row sel as chosen
; (old 0: all the rows, F$'s size), sel's description (rows 18-21), the cursor on row sel, column 0.
; A move is one statement: Applesoft's evaluation, some 600 instructions an argument, was the cost.
;
; Without the card's colours, a background (bg not 0) is inverse, lower case shown in capitals.
; The text page written by STA: the card, watching it (COLOURS TRACK, the console's), colours each
; cell with the pen, set here through its CHAR port ($CnF9: Ctrl-F / Ctrl-B and a hex digit); the
; pen left white on black. Nothing printed: the screen never scrolls (row 23's 40th cell too).
;
; SLOTHI ($2800): $C0 + the card's slot, set by demo.bas (POKE 10240); 0 without the card's
; console: the colours left out. The & vector ($3F5): JMP $2801. $2800-$2BFF: demo.bas' LOMEM is
; $2C00, its program below $2800.
;
; Making it: at the BASIC prompt, drop this file on the emulator: it assembles at $2800; then
; BSAVE MENU.FX,A$2800,L<the length the assembler reports> in the disk's EXAMPLES folder.
;
; Applesoft: GETBYT (a byte's expression, in X), COMBYTE (a comma, then GETBYT), CHKCOM (a comma),
; FRMEVL (an expression), FRESTR (a string's: its length in A, its address at INDEX), CHRGET /
; CHRGOT (the next character, the one at TXTPTR again), SYNERR; ARYTAB / STREND (the arrays'
; space: each array its name (2 bytes, a string's $80 its second), the offset to the next (2), the
; dimensions' count, their sizes (2 bytes each, high first, the last subscript's first), then the
; elements, the first subscript the fastest: a string's 3 bytes, its length and address). The
; Monitor's BASCALC (row A's address at BASL), VTAB (CV's at BASL), CH / CV (the cursor)
:GETBYT   EQU $E6F8
:COMBYTE  EQU $E74C
:CHKCOM   EQU $DEBE
:FRMEVL   EQU $DD7B
:FRESTR   EQU $E5FD
:CHRGET   EQU $B1
:CHRGOT   EQU $B7
:SYNERR   EQU $DEC9
:ARYTAB   EQU $6B
:STREND   EQU $6D
:BASCALC  EQU $FBC1
:VTAB     EQU $FC22
:CH       EQU $24
:CV       EQU $25
:INDEX    EQU $5E
:BASL     EQU $28
; Zero page, Applesoft's free bytes: the column, the width, the colours (BG's bit 7: inverse), the
; length, an index, a pointer in the arrays
:COL      EQU $06
:WID      EQU $07
:FG       EQU $08
:BG       EQU $09
:LEN      EQU $EB
:IX       EQU $EC
:P        EQU $FA
; The menu's colours: a name, a title, the chosen row (white on blue), the description (white on
; dark grey), its keys' line (yellow on dark grey)
:CNAME    EQU 13
:CTITLE   EQU 10
:CSEL     EQU $6F
:CDESC    EQU $5F
:CKEYS    EQU $5D
;
:SLOTHI .DB 0
:AMPER  JSR :CHRGOT
        CMP #$4D
        BNE :GEN
        JMP :MENU
:GEN    JSR :GETBYT
        TXA
        JSR :BASCALC
        JSR :COMBYTE
        STX :COL
        ; A segment: colour, width, string
:SEG    JSR :COMBYTE
        STX :CA
        JSR :COMBYTE
        STX :WID
        JSR :CHKCOM
        JSR :FRMEVL
        JSR :FRESTR
        STA :LEN
        LDA :CA
        JSR :DRAW
        JSR :CHRGOT
        CMP #$2C
        BEQ :SEG
        ; The pen back: white on black
:DONE   LDA #15
        JMP :COLOUR
;
; A segment at COL on the row at BASL: the string at INDEX (LEN long) padded to WID, colour A;
; COL moved past it
:DRAW   JSR :COLOUR
        LDY #0
        STY :IX
:CHR    LDY :IX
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
        BNE :CHR
:SEGEND CLC
        LDA :COL
        ADC :WID
        STA :COL
        RTS
;
; Colour A (fg + 16 * bg) to FG and BG, sent to the card as its pen; without the card, BG $80
; (inverse) for any background
:COLOUR PHA
        AND #15
        STA :FG
        PLA
        LSR
        LSR
        LSR
        LSR
        STA :BG
        LDY :SLOTHI
        BEQ :NOCOL
        STY :CHAR+2
        LDY :FG
        LDA #$86
        JSR :CHAR
        LDA :HEX,Y
        JSR :CHAR
        LDY :BG
        LDA #$82
        JSR :CHAR
        LDA :HEX,Y
:CHAR   STA $C0F9
        RTS
:NOCOL  LDA :BG
        BEQ :NC1
        LDA #$80
        STA :BG
:NC1    RTS
;
; &M sel, old: the arrays found, the rows, the description, the cursor
:MENU   JSR :CHRGET
        JSR :GETBYT
        STX :SEL
        JSR :COMBYTE
        STX :OLD
        LDA #$46
        JSR :FINDARR
        LDX :D1
        DEX
        STX :NROWS
        LDX #0
        JSR :KEEP
        LDA #$54
        JSR :FINDARR
        LDX #2
        JSR :KEEP
        LDA #$4C
        JSR :FINDARR
        LDX #4
        JSR :KEEP
        ; Old 0: all the rows, 1 to F$'s last
        LDA :OLD
        BEQ :ALL
        JSR :ROW
        LDA :SEL
        JSR :ROW
        BRA :DESC
:ALL    LDA #1
:AL1    STA :J
        JSR :ROW
        LDA :J
        CMP :NROWS
        BCS :DESC
        INC
        BRA :AL1
        ; The description: L$(sel, 1-4) on rows 18-21, a space in column 0 (L$'s first size in D1)
:DESC   LDA #1
        STA :J
:DE1    LDA :J
        CLC
        ADC #17
        JSR :BASCALC
        STZ :COL
        LDA #1
        STA :WID
        STZ :LEN
        LDA #:CDESC
        JSR :DRAW
        LDA #39
        STA :WID
        LDA :SEL
        LDX :J
:DE2    CLC
        ADC :D1
        DEX
        BNE :DE2
        LDX #4
        JSR :ELEM
        LDA #:CDESC
        LDX :J
        CPX #4
        BNE :DE3
        LDA #:CKEYS
:DE3    JSR :DRAW
        INC :J
        LDA :J
        CMP #5
        BNE :DE1
        ; The cursor: row sel, column 0
        LDA :SEL
        STA :CV
        STZ :CH
        JSR :VTAB
        JMP :DONE
;
; Row A: 2 spaces, F$(A) in 16 columns, T$(A) in 22; chosen (sel), all white on blue
:ROW    STA :RI
        JSR :BASCALC
        STZ :COL
        LDX #:CNAME
        LDY #:CTITLE
        LDA :RI
        CMP :SEL
        BNE :RO1
        LDX #:CSEL
        LDY #:CSEL
:RO1    STX :CA
        STY :CB
        LDA #2
        STA :WID
        STZ :LEN
        LDA :CA
        JSR :DRAW
        LDA #16
        STA :WID
        LDA :RI
        LDX #0
        JSR :ELEM
        LDA :CA
        JSR :DRAW
        LDA #22
        STA :WID
        LDA :RI
        LDX #2
        JSR :ELEM
        LDA :CB
        JMP :DRAW
;
; Element A of the array at PTRS+X (0 F$, 2 T$, 4 L$): its length in LEN, its address at INDEX
:ELEM   STA :TMP
        STZ :TMP+1
        ASL
        ROL :TMP+1
        CLC
        ADC :TMP
        BCC :EL1
        INC :TMP+1
:EL1    CLC
        ADC :PTRS,X
        STA :P
        LDA :TMP+1
        ADC :PTRS+1,X
        STA :P+1
        LDY #0
        LDA (:P),Y
        STA :LEN
        INY
        LDA (:P),Y
        STA :INDEX
        INY
        LDA (:P),Y
        STA :INDEX+1
        RTS
;
; P (an array's elements) kept at PTRS+X
:KEEP   LDA :P
        STA :PTRS,X
        LDA :P+1
        STA :PTRS+1,X
        RTS
;
; The string array named A (one letter, "A$"): P its elements, D1 its first subscript's size; not
; there, ?SYNTAX ERROR
:FINDARR
        STA :NM
        LDA :ARYTAB
        STA :P
        LDA :ARYTAB+1
        STA :P+1
:FA1    LDA :P+1
        CMP :STREND+1
        BCC :FA2
        BNE :FAERR
        LDA :P
        CMP :STREND
        BCS :FAERR
:FA2    LDY #0
        LDA (:P),Y
        CMP :NM
        BNE :FANEXT
        INY
        LDA (:P),Y
        CMP #$80
        BEQ :FOUND
:FANEXT LDY #2
        LDA (:P),Y
        CLC
        ADC :P
        PHA
        INY
        LDA (:P),Y
        ADC :P+1
        STA :P+1
        PLA
        STA :P
        BRA :FA1
:FAERR  JMP :SYNERR
        ; The header: 5 bytes, then 2 a dimension; the last pair the first subscript's size
:FOUND  LDY #4
        LDA (:P),Y
        ASL
        CLC
        ADC #5
        TAY
        DEY
        LDA (:P),Y
        STA :D1
        INY
        TYA
        CLC
        ADC :P
        STA :P
        BCC :FO1
        INC :P+1
:FO1    RTS
;
:HEX    .STR "0123456789ABCDEF"
; The variables: the chosen row, the old one, the colours, the row drawn, a counter, L$'s first
; size, F$'s last row, the name looked for, a product, the arrays' elements (F$, T$, L$)
:SEL    .DB 0
:OLD    .DB 0
:CA     .DB 0
:CB     .DB 0
:RI     .DB 0
:J      .DB 0
:D1     .DB 0
:NROWS  .DB 0
:NM     .DB 0
:TMP    .DB 0, 0
:PTRS   .DB 0, 0, 0, 0, 0, 0
.
