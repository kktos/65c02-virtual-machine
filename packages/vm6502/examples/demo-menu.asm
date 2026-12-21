asm $2400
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
; (old 0: all the rows), sel's description (rows 18-21), the cursor on sel's row, column 0.
; The list is a window of 17 rows (1-17) on the entries, scrolled as the selection leaves it (all
; its rows drawn again, sel the first or the last); the MouseText arrows ($4B, $4A: the alternate
; charset, which &M switches on: demo.bas switches it off) in column 39 of its first and last rows
; tell of entries above and below. The cursor too: a MouseText open apple ($41). Old 0 starts the window at entry 1, sel shown.
; A move is one statement: Applesoft's evaluation, some 600 instructions an argument, was the cost.
;
; Without the card's colours, a background (bg not 0) is inverse, lower case shown in capitals.
; The text page written by STA: the card, watching it (COLOURS TRACK, the console's), colours each
; cell with the pen, set here through its CHAR port ($CnF9: Ctrl-F / Ctrl-B and a hex digit); the
; pen left white on black. Nothing printed: the screen never scrolls (row 23's 40th cell too).
;
; SLOTHI ($2400): $C0 + the card's slot, set by demo.bas (POKE 9216); 0 without the card's
; console: the colours left out. The & vector ($3F5): JMP $2401. $2400-$2BFF: demo.bas' LOMEM is
; $2C00, its program below $2400.
;
; Making it: at the BASIC prompt, drop this file on the emulator: it assembles at $2400; then
; BSAVE MENU.FX,A$2400,L<the length the assembler reports> in the disk's EXAMPLES folder.
; Rebuild MENU.FX on disks that still have the old Applesoft2 Workspace selector ($12).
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
; Applesoft2's text pointer and the stub service that locates its private workspace fields
:TXTPTR   EQU $B8
:DISPATCH EQU $BD00
:WORKSPACE EQU 1             ; BASIC registers its Workspace service under this id
:WORKBANK EQU 0
:WORKHDR  EQU 1
:WORKINT  EQU 2
:WORKSTR  EQU 3
:WORKARR  EQU 4
:RDALTZP  EQU $C016
:BASL     EQU $28
; Zero page, Applesoft's free bytes: the column, the width, the colours (BG's bit 7: inverse), the
; length, an index, a pointer in the arrays
:COL      EQU $06
:WID      EQU $07
:FG       EQU $08
:BG       EQU $09
:LEN      EQU $D9
:IX       EQU $D7
:P        EQU $DC
; The menu's colours: a name, a title, the chosen row (white on blue), the description (white on
; dark grey), its keys' line (yellow on dark grey)
:CNAME    EQU 13
:CTITLE   EQU 10
:CSEL     EQU $6F
:CDESC    EQU $5F
:CKEYS    EQU $5D
; The list's window: WH rows (screen rows 1-17) on the entries; WH1 = WH - 1
:SETALT   EQU $C00F
:WH       EQU 17
:WH1      EQU 16
;
:SLOTHI .DB 0
; Which Applesoft runs (the ROM's or Applesoft2, ../../applesoft2/docs/APPLESOFT2.md): Applesoft2 runs its runtime in the aux zero page
; and card ($C016, bit 7: ALTZP), where the ROM's routines (GETBYT, FRMEVL...) are not: the :X... entries below do
; their work on the & text themselves (:A2...: a number, a simple variable or a string for an expression: all the arguments
; here are), its variables found in the fast form's declaration table. Returns A = 0 or an ERRNUM error code to Applesoft2.
:AMPER  LDA :RDALTZP
        STA :MODE
        TSX
        STX :SPSAVE
        JSR :CHRGOT
        CMP #$4D
        BNE :GEN
        JMP :MENU
:GEN    JSR :XGETBYT
        TXA
        JSR :BASCALC
        JSR :XCOMBYTE
        STX :COL
        ; A segment: colour, width, string
:SEG    JSR :XCOMBYTE
        STX :CA
        JSR :XCOMBYTE
        STX :WID
        JSR :XCHKCOM
        JSR :XFRMEVL
        JSR :XFRESTR
        STA :LEN
        LDA :CA
        JSR :DRAW
        JSR :CHRGOT
        CMP #$2C
        BEQ :SEG
        ; The pen back: white on black
:DONE   LDA #15
        JSR :COLOUR
        LDA #0
        RTS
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
:MENU   STA :SETALT
        JSR :CURSOR
        JSR :CHRGET
        JSR :XGETBYT
        STX :SEL
        JSR :XCOMBYTE
        STX :OLD
        LDA #$46
        JSR :XFINDARR
        LDX :D1
        DEX
        STX :NROWS
        LDX #0
        JSR :KEEP
        LDA #$54
        JSR :XFINDARR
        LDX #2
        JSR :KEEP
        LDA #$4C
        JSR :XFINDARR
        LDX #4
        JSR :KEEP
        ; The window: old 0 starts it at entry 1; sel above it or below it moves it (sel the first or
        ; the last row shown) and all its rows are drawn; else only rows old and sel
        LDA :OLD
        BNE :HAVE
        LDA #1
        STA :TOP
:HAVE   LDA :SEL
        CMP :TOP
        BCS :BELOW
        STA :TOP
        BRA :FULL
:BELOW  SEC
        SBC :TOP
        CMP #:WH
        BCC :INWIN
        LDA :SEL
        SEC
        SBC #:WH1
        STA :TOP
        BRA :FULL
:INWIN  LDA :OLD
        BEQ :FULL
        JSR :ROW
        LDA :SEL
        JSR :ROW
        BRA :DESC
        ; All the rows of the window: TOP to the smaller of TOP + WH - 1 and F$'s last
:FULL   LDA :TOP
        CLC
        ADC #:WH1
        CMP :NROWS
        BCC :FU1
        LDA :NROWS
:FU1    STA :LAST
        LDA :TOP
:AL1    STA :J
        JSR :ROW
        LDA :J
        CMP :LAST
        BCS :ARROWS
        INC
        BRA :AL1
        ; Column 39 of the window's first and last rows: MouseText ($4B up: entries above, $4A down: below)
:ARROWS LDX #2
        LDA :TOP
        CMP #2
        BCC :AR1
        LDX #0
:AR1    LDA #1
        JSR :ARROW
        LDX #2
        LDA :TOP
        CLC
        ADC #:WH1
        CMP :NROWS
        BCS :AR2
        LDX #1
:AR2    LDA #:WH
        JSR :ARROW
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
        ; The cursor: the row of sel in the window, column 0
        LDA :SEL
        SEC
        SBC :TOP
        INC
        STA :CV
        STZ :CH
        JSR :VTAB
        JMP :DONE
;
; The console's cursor: steady, in the cell's place, the MouseText open apple ($41, a screen code: the
; port takes it as it is, where PRINT would set its bit 7). Ctrl-C, the flags 2, the glyph. Not
; without the card
:CURSOR LDY :SLOTHI
        BEQ :CU1
        STY :CHAR+2
        LDA #$83
        JSR :CHAR
        LDA #$32
        JSR :CHAR
        LDA #$41
        JSR :CHAR
:CU1    RTS
;
; Entry A, on the screen row A - TOP + 1: 2 spaces, F$(A) in 16 columns, T$(A) in 21; chosen
; (sel), all white on blue
:ROW    STA :RI
        SEC
        SBC :TOP
        INC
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
        LDA #21
        STA :WID
        LDA :RI
        LDX #2
        JSR :ELEM
        LDA :CB
        JMP :DRAW
;
; Column 39 of screen row A: the screen code X of ARR, yellow on dark grey (a space: white on black)
:ARROW  PHX
        JSR :BASCALC
        PLX
        LDA #15
        CPX #2
        BEQ :AW1
        LDA #:CKEYS
:AW1    JSR :COLOUR
        LDY #39
        LDA :ARR,X
        STA (:BASL),Y
        RTS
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
:FAERR  JMP :XSYNERR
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
:ARR    .DB $4B, $4A, $A0
; The variables: the chosen row, the old one, the colours, the row drawn, a counter, L$'s first
; size, F$'s last row, the name looked for, a product, the arrays' elements (F$, T$, L$), the
; window's first entry, its last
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
:TOP    .DB 1
:LAST   .DB 0

;
; ---- Applesoft2: what the ROM's routines do, on the & text ----
; The ROM's or Applesoft2's, by :MODE (bit 7: Applesoft2)
:XGETBYT BIT :MODE
        BPL :RGB
        JMP :A2BYTE
:RGB    JMP :GETBYT
:XCOMBYTE BIT :MODE
        BPL :RCB
        JSR :A2COMMA
        JMP :A2BYTE
:RCB    JMP :COMBYTE
:XCHKCOM BIT :MODE
        BPL :RCC
        JMP :A2COMMA
:RCC    JMP :CHKCOM
:XFRMEVL BIT :MODE
        BPL :RFE
        JMP :A2VAL
:RFE    JMP :FRMEVL
:XFRESTR BIT :MODE
        BPL :RFS
        JMP :A2STR
:RFS    JMP :FRESTR
:XFINDARR BIT :MODE
        BPL :RFA
        JMP :A2FIND
:RFA    JMP :FINDARR
:XSYNERR BIT :MODE
        BPL :RSE
        LDA #16
        BRA :A2ERR
:RSE    JMP :SYNERR
;
; Return the ERRNUM code in A after restoring the stack as & found it.
:A2ERR  LDX :SPSAVE
        TXS
        RTS
;
; A comma, then the next character
:A2COMMA JSR :CHRGOT
        CMP #$2C
        BNE :A2SYN
        JMP :CHRGET
:A2SYN  LDA #16
        BRA :A2ERR
;
; A byte's expression in A and X (a string: ?TYPE MISMATCH, 163; over 255: ?ILLEGAL QUANTITY, 53)
:A2BYTE JSR :A2VAL
        LDA :VT
        BEQ :AB1
        LDA #163
        BRA :A2ERR
:AB1    LDA :VN+1
        BEQ :AB2
:A2QTY  LDA #53
        BRA :A2ERR
:AB2    LDX :VN
        TXA
        RTS
;
; A string's expression: its length in A, its address at INDEX
:A2STR  LDA :VT
        BNE :AS1
        LDA #163
        BRA :A2ERR
:AS1    LDA :VA
        STA :INDEX
        LDA :VA+1
        STA :INDEX+1
        LDA :VL
        RTS
;
; An expression: a number (decimal digits), a string literal, or a simple variable (A, A%, A$). Its type in VT (0
; number, 1 string), the number in VN, the string's length in VL and address in VA
:A2VAL  JSR :CHRGOT
        BCC :NUM
        CMP #$22
        BEQ :STRLIT
        CMP #$41
        BCC :A2SYN
        CMP #$5B
        BCS :A2SYN
        JMP :VAR
;
:NUM    STZ :VT
        STZ :VN
        STZ :VN+1
:NU1    AND #15
        PHA
        ASL :VN
        ROL :VN+1
        LDA :VN
        STA :T
        LDA :VN+1
        STA :T+1
        ASL :VN
        ROL :VN+1
        ASL :VN
        ROL :VN+1
        CLC
        LDA :VN
        ADC :T
        STA :VN
        LDA :VN+1
        ADC :T+1
        STA :VN+1
        PLA
        CLC
        ADC :VN
        STA :VN
        BCC :NU2
        INC :VN+1
:NU2    JSR :CHRGET
        BCC :NU1
        RTS
;
; "text": read in place, up to the closing quote (or the end of the statement's text)
:STRLIT LDA #1
        STA :VT
        INC :TXTPTR
        BNE :SL1
        INC :TXTPTR+1
:SL1    LDA :TXTPTR
        STA :VA
        LDA :TXTPTR+1
        STA :VA+1
        LDY #0
:SL2    LDA (:TXTPTR),Y
        BEQ :SL3
        CMP #$22
        BEQ :SL4
        INY
        BNE :SL2
:SL3    STY :VL
        BRA :SL5
:SL4    STY :VL
        INY
:SL5    TYA
        CLC
        ADC :TXTPTR
        STA :TXTPTR
        BCC :SL6
        INC :TXTPTR+1
:SL6    RTS
;
; A variable: its name (2 characters count), its class from the suffix ($ string, % integer), its slot from the
; declaration table, its value. One not in the table (the program never names it outside the & text): 0, ""
:VAR    STA :NM1
        STZ :NM2
:VA1    JSR :CHRGET
        BCC :VA2
        CMP #$41
        BCC :VA3
        CMP #$5B
        BCS :VA3
:VA2    LDX :NM2
        BNE :VA1
        STA :NM2
        BRA :VA1
:VA3    LDX #0
        CMP #$24
        BNE :VA4
        LDX #2
        BRA :VA5
:VA4    CMP #$25
        BNE :VA6
        LDX #1
:VA5    JSR :CHRGET
:VA6    STX :CLS
        STZ :VN
        STZ :VN+1
        STZ :VL
        STZ :VA
        STZ :VA+1
        LDA #0
        CPX #2
        BNE :VA7
        INC
:VA7    STA :VT
        JSR :LOOKUP
        BCC :VADONE
        LDX :CLS
        BEQ :VREAL
        CPX #1
        BEQ :VINT
        STA :K1
        LDY #:WORKSTR
        JSR :A2WORKPTR
        STA :B
        STX :B+1
        LDA :K1
        LDX #3
        JSR :PTRK
        LDY #0
        LDA (:P),Y
        STA :VL
        INY
        LDA (:P),Y
        STA :VA
        INY
        LDA (:P),Y
        STA :VA+1
:VADONE RTS
:VINT   STA :K1
        LDY #:WORKINT
        JSR :A2WORKPTR
        STA :B
        STX :B+1
        LDA :K1
        LDX #2
        JSR :PTRK
        LDY #0
        LDA (:P),Y
        STA :VN
        INY
        LDA (:P),Y
        STA :VN+1
        RTS
        ; A real: the packed float (exponent, then the mantissa's 4 bytes, its sign in bit 7 of the first), as the
        ; integer under 65536 it holds: its top E bits (E = exponent - $80); under 1: 0; negative or over: ?ILLEGAL QUANTITY
:VREAL  STA :K1
        LDY #:WORKBANK
        JSR :A2WORKPTR
        STA :B
        STX :B+1
        LDA :K1
        LDX #5
        JSR :PTRK
        LDY #0
        LDA (:P),Y
        CMP #$81
        BCC :VADONE
        CMP #$91
        BCS :VRQ
        SEC
        SBC #$80
        STA :T
        INY
        LDA (:P),Y
        BMI :VRQ
        ORA #$80
        STA :VN+1
        INY
        LDA (:P),Y
        STA :VN
        LDA #16
        SEC
        SBC :T
        TAX
        BEQ :VADONE
:VR1    LSR :VN+1
        ROR :VN
        DEX
        BNE :VR1
        RTS
:VRQ    JMP :A2QTY
;
; Read the workspace pointer selected by Y into A/X and P.
:A2WORKPTR JSR :DISPATCH
        .DB :WORKSPACE
        STA :P
        STX :P+1
        LDY #1
        LDA (:P),Y
        TAX
        LDA (:P)
        STA :P
        STX :P+1
        RTS
;
; The declaration table's entry (class CLS, name NM1 NM2): carry set, A its slot; else carry clear. Entries are 4 bytes
; (class, 2 characters, slot) from the address in the header's byte 6, ended by $FF
:LOOKUP LDY #:WORKHDR
        JSR :A2WORKPTR
        LDY #6
        LDA (:P),Y
        TAX
        INY
        LDA (:P),Y
        STA :P+1
        STX :P
:LK1    LDY #0
        LDA (:P),Y
        CMP #$FF
        BEQ :LKNO
        CMP :CLS
        BNE :LKNEXT
        INY
        LDA (:P),Y
        CMP :NM1
        BNE :LKNEXT
        INY
        LDA (:P),Y
        CMP :NM2
        BNE :LKNEXT
        INY
        LDA (:P),Y
        SEC
        RTS
:LKNEXT CLC
        LDA :P
        ADC #4
        STA :P
        BCC :LK1
        INC :P+1
        BRA :LK1
:LKNO   CLC
        RTS
;
; P = B + A * X (a slot's address in a bank: X bytes a slot)
:PTRK   TAY
        STX :T
        LDA :B
        STA :P
        LDA :B+1
        STA :P+1
:PK1    CPY #0
        BEQ :PK3
        CLC
        LDA :P
        ADC :T
        STA :P
        BCC :PK2
        INC :P+1
:PK2    DEY
        BRA :PK1
:PK3    RTS
;
; The string array named A (:FINDARR's job): P its elements, D1 its first subscript's size. The cell is ARRB's, after the
; real and integer arrays' cells (header bytes 11, 12); the block: the dimensions' count, their largest subscripts
; (2 bytes each, the first subscript's the first), then the elements. Not there or not dimensioned: ?SYNTAX ERROR
:A2FIND STA :NM1
        STZ :NM2
        LDA #5
        STA :CLS
        JSR :LOOKUP
        BCS :AF1
:AF0    JMP :A2SYN
:AF1    PHA
        LDY #:WORKHDR
        JSR :A2WORKPTR
        LDY #11
        LDA (:P),Y
        INY
        CLC
        ADC (:P),Y
        STA :K1
        PLA
        CLC
        ADC :K1
        STA :T
        STZ :T+1
        ASL :T
        ROL :T+1
        LDY #:WORKARR
        JSR :A2WORKPTR
        CLC
        ADC :T
        STA :P
        TXA
        ADC :T+1
        STA :P+1
        LDY #0
        LDA (:P),Y
        TAX
        INY
        LDA (:P),Y
        STA :P+1
        STX :P
        ORA :P
        BEQ :AF0
        LDY #1
        LDA (:P),Y
        INC
        STA :D1
        LDY #0
        LDA (:P),Y
        ASL
        INC
        TAY
        TYA
        CLC
        ADC :P
        STA :P
        BCC :AF2
        INC :P+1
:AF2    RTS
;
; The variables of the above: the BASIC running, the stack as & found it, the type and value of an expression, a name's characters, its class, a counter, a
; base address, a product
:MODE   .DB 0
:SPSAVE .DB 0
:VT     .DB 0
:VN     .DB 0, 0
:VL     .DB 0
:VA     .DB 0, 0
:NM1    .DB 0
:NM2    .DB 0
:CLS    .DB 0
:K1     .DB 0
:B      .DB 0, 0
:T      .DB 0, 0
.
