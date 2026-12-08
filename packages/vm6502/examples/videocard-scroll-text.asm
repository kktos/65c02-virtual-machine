asm $6000
; Video card example: DISPLAY, the //e's text scrolled by the card (see docs/apple2/VIDEOCARD.md).
; The text page as it is (a listing, a catalog, the prompt), 40 or 80 columns, moved a dot at a
; time in any direction: its 192 lines wrap at the bottom, its columns at the right. No IRQ: the
; 6502 polls the VBL register, then sends a DISPLAY for the next frame.
;
; The arrows push the text that way (up to 4 dots a frame), space stops it, Esc returns with the
; text back in place. It starts moving down and to the right.
; Drop this file on the emulator or paste it in the debugger console (it assembles at $6000
; with the mini-assembler), then 6000G in the console, CALL 24576 from BASIC or 6000G from
; the Monitor. It finds the card's slot (its ROM's ID bytes); without one, it beeps and returns.
;
; Mini-assembler: comments on lines of their own, labels local (":") so none is saved
; as a symbol.
;
; Registers, at $C080 + slot * $10 + offset: X holds slot * $10
:VBL      EQU $C087
:CMD_LO   EQU $C08A
:CMD_HI   EQU $C08B
:GO       EQU $C08C
; INTCXROM: read (bit 7 set: the //e's internal ROM at $C100-$CFFF), off, on
:RDCXROM  EQU $C015
:SLOTCX   EQU $C006
:INTCX    EQU $C007
; The keyboard: the last key (bit 7 a new one), its strobe
:KBD      EQU $C000
:KBDSTRB  EQU $C010
; The keys: <- -> down up, space, Esc
:K_LEFT   EQU $88
:K_RIGHT  EQU $95
:K_DOWN   EQU $8A
:K_UP     EQU $8B
:K_SPACE  EQU $A0
:K_ESC    EQU $9B
; The text's lines (24 rows of 8), its columns (320: a 40-column dot, two 80-column ones)
:LINES    EQU 192
; Fastest: dots a frame
:MAXV     EQU 4
:MINV     EQU $FC
; Zero page: a pointer, a counter, slot * $10
:PTR      EQU $06
:CNT      EQU $08
:SLOT16   EQU $09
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
;
; A frame: wait for the VBL's start (its interrupt pending, enabled or not: the IRQ stays off),
; then the keys read, the display start moved and sent, shown from the next VBL
:FRAME  LDA :VBL,X
        BPL :FRAME
        ; Cleared, the interrupt kept off
        LDA #$80
        STA :VBL,X
        JSR :KEYS
        BCS :QUIT
        JSR :MOVE
        JSR :SEND
        JMP :FRAME
;
; Esc: the text back in place
:QUIT   LDA #0
        STA :ROW
        STA :COL
        STA :COL+1
:SEND   LDA #<:DLIST
        STA :CMD_LO,X
        LDA #>:DLIST
        STA :CMD_HI,X
        STA :GO,X
        RTS
;
; The keys: Esc (a new key), carry set. An arrow, the speed that way; space, stopped.
; The text moving right is the display start moving left: DX down
:KEYS   LDA :KBD
        BPL :NOKEY
        STA :KBDSTRB
        CMP #:K_ESC
        BEQ :ESC
        CMP #:K_RIGHT
        BNE :K1
        LDA :DX
        CMP #:MINV
        BEQ :NOKEY
        DEC :DX
        CLC
        RTS
:K1     CMP #:K_LEFT
        BNE :K2
        LDA :DX
        CMP #:MAXV
        BEQ :NOKEY
        INC :DX
        CLC
        RTS
:K2     CMP #:K_DOWN
        BNE :K3
        LDA :DY
        CMP #:MINV
        BEQ :NOKEY
        DEC :DY
        CLC
        RTS
:K3     CMP #:K_UP
        BNE :K4
        LDA :DY
        CMP #:MAXV
        BEQ :NOKEY
        INC :DY
        CLC
        RTS
:K4     CMP #:K_SPACE
        BNE :NOKEY
        LDA #0
        STA :DX
        STA :DY
:NOKEY  CLC
        RTS
:ESC    SEC
        RTS
;
; The display start moved by DX, DY: the row wrapping at 192, the column at 320
:MOVE   CLC
        LDA :ROW
        ADC :DY
        CMP #:LINES
        BCC :ROWOK
        ; Past 191 or below 0 (a byte: 252-255): back by 192 or on by 192
        LDY :DY
        BMI :ROWUP
        SBC #:LINES
        JMP :ROWOK
:ROWUP  CLC
        ADC #:LINES
:ROWOK  STA :ROW
        ; The column, 16 bits: DX sign-extended
        LDY #0
        LDA :DX
        BPL :DXPOS
        DEY
:DXPOS  CLC
        ADC :COL
        STA :COL
        TYA
        ADC :COL+1
        STA :COL+1
        ; Below 0: on by 320
        BPL :COLHI
        CLC
        LDA :COL
        ADC #<320
        STA :COL
        LDA :COL+1
        ADC #>320
        STA :COL+1
        RTS
        ; 320 or more: back by 320
:COLHI  CMP #>320
        BCC :COLOK
        LDA :COL
        CMP #<320
        BCC :COLOK
        SBC #<320
        STA :COL
        LDA :COL+1
        SBC #>320
        STA :COL+1
:COLOK  RTS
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
; The speed, dots a frame (signed): the display start's column, its row
:DX     .DB 1
:DY     .DB 1
; The command list: DISPLAY, the display start (row 0-191, column 0-319), then END
:DLIST  .DB 7
:ROW    .DW 0
:COL    .DW 0
        .DB 0
.
