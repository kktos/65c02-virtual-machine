asm $4000
; French AZERTY keyboard of the enhanced Apple //e, drawn in 320x200x8
; with the vm6502 video card. Drop this listing on vm6502 or paste it into
; the console, then CALL 16384 from BASIC or enter 4000G in the console.
;
; The //e latch supplies character codes, so the active host keyboard layout
; determines which characters reach the program. The French ROM's ASCII
; equivalents and vm6502's digit fallbacks for accented keys are accepted.
; A key with two legends shows the one typed in yellow: + or = on the +=
; key. A control code lights Control, its letter and its own key, if any:
; Return is Control-M and RETURN. A shifted character (Q, %, 1...) lights
; both Shift keys: the code doesn't say which one is down. Caps Lock and
; Reset are drawn for reference: they have no latch code. The Apple keys are read at $C061 and
; $C062.
;
:MODE     EQU $C080
:PAL_IX   EQU $C088
:PAL_DAT  EQU $C089
:CMD_LO   EQU $C08A
:CMD_HI   EQU $C08B
:GO       EQU $C08C
:RDCXROM  EQU $C015
:SLOTCX   EQU $C006
:INTCX    EQU $C007
:KBD      EQU $C000
:KSTRB    EQU $C010
:VBL      EQU $C019
:BUTTON   EQU $C061
:RECORD   EQU $06
:NONE     EQU $FF
:ESC      EQU $1B
:KEYROWS  EQU 20
:KEYBASE  EQU 64
:BG       EQU 128
:CASE     EQU 129
:SHADOW   EQU 130
:INK      EQU 131
:ACCENT   EQU 132
:ACTIVE   EQU 133
:TOPROW   EQU 4
:BOTTOMROW EQU 5
:CTRLKEY  EQU 29
:LETTERS  EQU $40
:LITKEYS  EQU 3
:SPACE    EQU $20
:LSHIFT   EQU 42
:RSHIFT   EQU 54
:BITINDEX EQU 7
:PALBYTES EQU (:ACTIVE+1-:KEYBASE)*3
:THEMEBYTES EQU (:ACTIVE+1-:BG)*3

:MAIN   PHP
        CLD
        LDA :RECORD
        PHA
        LDA :RECORD+1
        PHA
        JSR :FINDCARD
        BCC :FOUND
        JSR $FF3A
        JMP :RETURN
:FOUND  TXA
        ASL
        ASL
        ASL
        ASL
        STA :SLOT16
        TAX
        LDA #:KEYBASE
        STA :PAL_IX,X
        LDY #0
:SAVE   LDA :PAL_DAT,X
        STA :PALSAVE,Y
        INY
        CPY #:PALBYTES
        BCC :SAVE

        LDA #:BG
        STA :PAL_IX,X
        LDY #0
:THEME  LDA :PALETTE,Y
        STA :PAL_DAT,X
        INY
        CPY #:THEMEBYTES
        BCC :THEME
        LDA #1
        STA :MODE,X
        LDA #<:SETUP
        LDY #>:SETUP
        JSR :RUN

        STZ :INDEX
:DRAW   LDA :INDEX
        LDY #0
        JSR :KEYCOLOR
        JSR :DRAWKEY
        INC :INDEX
        LDA :INDEX
        CMP #:COUNT
        BCC :DRAW

        LDA #:NONE
        STA :LIT
        STA :LIT+1
        STA :LIT+2
        STA :MARK
        STZ :ARMED
        STZ :ESCHELD
        STZ :APPLESTATE
        STZ :APPLESTATE+1
        STZ :FLASH
        STZ :LASTVBL
        STA :KSTRB

:POLL   LDA :KBD
        BPL :IDLE
        STA :KSTRB
:INPUT  AND #$7F
        CMP #:ESC
        BNE :OTHER
        ; Accept a second ESC only after AKD went low.
        LDX :ESCHELD
        BNE :POLL
        LDX :ARMED
        BEQ :FIRSTESC
        JMP :QUIT
:FIRSTESC
        INC :ARMED
        INC :ESCHELD
        BRA :LOOKUP
:OTHER  STZ :ARMED
        STZ :ESCHELD
:LOOKUP TAX
        CMP #:SPACE
        BCS :PRINTABLE
        ; A control code: Control, the letter it's typed with, its own key.
        LDA #:CTRLKEY
        STA :NEWLIT
        LDA :KEYMAP+:LETTERS,X
        STA :NEWLIT+1
        LDA :KEYMAP,X
        STA :NEWLIT+2
        LDA #:NONE
        STA :NEWMARK
        BRA :SHOW
:PRINTABLE
        LDA :KEYMAP,X
        JSR :ONEKEY
        JSR :SHIFTS
:SHOW   JSR :LIGHT
        LDA #8
        STA :FLASH
        BRA :POLL

:IDLE   STA :SAMPLE
        LDA :ESCHELD
        BNE :CHECKUP
        LDA :FLASH
        BNE :VBLANK
        LDA :LIT
        BMI :VBLANK
        ; Reading AKD also clears the strobe. Check for a changed latch
        ; in case a key arrived between the strobe poll and this read.
:CHECKUP
        LDA :KSTRB
        TAX
        AND #$7F
        CMP :SAMPLE
        BNE :INPUT
        TXA
        BMI :VBLANK
        STZ :ESCHELD
        LDA :FLASH
        BNE :VBLANK
        LDA #:NONE
        JSR :ONEKEY
        JSR :LIGHT
:VBLANK LDA :VBL
        AND #$80
        TAX
        EOR :LASTVBL
        BEQ :APPLES
        STX :LASTVBL
        CPX #0
        BNE :APPLES
        LDA :FLASH
        BEQ :APPLES
        DEC :FLASH
:APPLES LDX #1
:APPLE  LDY #0
        LDA :BUTTON,X
        AND #$80
        CMP :APPLESTATE,X
        BEQ :NEXTAPPLE
        STA :APPLESTATE,X
        CMP #$80
        BCC :APPLECOLOR
        STZ :ARMED
        LDY #3
:APPLECOLOR
        LDA :APPLEKEYS,X
        PHX
        JSR :KEYCOLOR
        PLX
:NEXTAPPLE
        DEX
        BPL :APPLE
        JMP :POLL

:QUIT   LDX :SLOT16
        STZ :MODE,X
        LDA #:KEYBASE
        STA :PAL_IX,X
        LDY #0
:RESTPAL
        LDA :PALSAVE,Y
        STA :PAL_DAT,X
        INY
        CPY #:PALBYTES
        BCC :RESTPAL
:RETURN PLA
        STA :RECORD+1
        PLA
        STA :RECORD
        PLP
        RTS

; Ask for key A alone (NONE: no key) as the next keys to light, its
; bottom legend the one typed.
:ONEKEY STA :NEWLIT
        STA :NEWMARK
        LDY #:BOTTOMROW
        STY :NEWHALF
        LDA #:NONE
        STA :NEWLIT+1
        STA :NEWLIT+2
        RTS

; Add the Shift keys to NEWLIT if code X is typed with Shift.
:SHIFTS TXA
        AND #:BITINDEX
        TAY
        LDA :BITS,Y
        STA :MASK
        TXA
        LSR
        LSR
        LSR
        TAY
        LDA :SHIFTED,Y
        AND :MASK
        BEQ :UNSHIFTED
        LDA #:TOPROW
        STA :NEWHALF
        LDA #:LSHIFT
        STA :NEWLIT+1
        LDA #:RSHIFT
        STA :NEWLIT+2
:UNSHIFTED
        RTS

; Light the NEWLIT keys in place of the LIT ones, Apple buttons apart.
:LIGHT  JSR :REMARK
        LDX #:LITKEYS-1
:SAME   LDA :NEWLIT,X
        CMP :LIT,X
        BNE :CHANGE
        DEX
        BPL :SAME
        RTS
:CHANGE LDX #:LITKEYS-1
:OFF    LDA :LIT,X
        BMI :OFFNEXT
        PHX
        LDY #0
        JSR :KEYCOLOR
        PLX
:OFFNEXT
        DEX
        BPL :OFF
        LDX #:LITKEYS-1
:ON     LDA :NEWLIT,X
        STA :LIT,X
        BMI :ONNEXT
        PHX
        LDY #3
        JSR :KEYCOLOR
        PLX
:ONNEXT DEX
        BPL :ON
        RTS

; Give key A its normal (Y=0) or pressed (Y=3) RGB triplet.
:KEYCOLOR
        LDX :SLOT16
        CLC
        ADC #:KEYBASE
        STA :PAL_IX,X
        LDA :KEYRGB,Y
        STA :PAL_DAT,X
        LDA :KEYRGB+1,Y
        STA :PAL_DAT,X
        LDA :KEYRGB+2,Y
        STA :PAL_DAT,X
        RTS

; Redraw the typed legend: NEWMARK's NEWHALF row in place of MARK's.
:REMARK LDA :NEWMARK
        CMP :MARK
        BNE :MOVEMARK
        LDA :NEWHALF
        CMP :MARKHALF
        BEQ :MARKED
:MOVEMARK
        LDA :MARK
        BMI :NEWMARKED
        LDY :MARKHALF
        LDX #:INK
        JSR :LEGEND
:NEWMARKED
        LDY :NEWHALF
        STY :MARKHALF
        LDA :NEWMARK
        STA :MARK
        BMI :MARKED
        LDX #:ACTIVE
        JMP :LEGEND
:MARKED RTS

; Draw row Y (TOPROW, BOTTOMROW) of key A's stacked legend in colour X.
; A key with a single legend is left alone.
:LEGEND STA :INDEX
        STY :HALF
        STX :TEXT+10
        STX :EXPAND+13
        JSR :LOCATE
        LDY #6
        LDA (:RECORD),Y
        CMP #$FF
        BNE :PLAIN
        LDA #1
        JSR :CENTERX
        LDA :FACE+3
        INC
        LDY :HALF
        CPY #:TOPROW
        BEQ :ROWY
        CLC
        ADC #8
:ROWY   STA :GY
        LDA (:RECORD),Y
        JSR :DRAWCHAR
:PLAIN  LDA #:INK
        STA :TEXT+10
        STA :EXPAND+13
        RTS

; Draw key INDEX: its base, its face, its legend.
:DRAWKEY
        JSR :LOCATE
        LDA #<:BASE
        LDY #>:BASE
        JSR :RUN
        JMP :DRAWLABEL

; Point RECORD at key INDEX's record and fill BASE and FACE from it: two
; FILLs, the dark base and the palette-indexed face.
:LOCATE LDA :INDEX
        STZ :RECORD+1
        ASL
        ASL
        ROL :RECORD+1
        ASL
        ROL :RECORD+1
        CLC
        ADC #<:KEYS
        STA :RECORD
        LDA :RECORD+1
        ADC #>:KEYS
        STA :RECORD+1
        LDY #0
        LDA (:RECORD),Y
        ASL
        ASL
        ASL
        STA :BASE+1
        STA :FACE+1
        LDA #0
        ROL
        STA :BASE+2
        STA :FACE+2
        INY
        LDA (:RECORD),Y
        STA :BASE+3
        STA :FACE+3
        INY
        LDA (:RECORD),Y
        ASL
        ASL
        ASL
        DEC
        DEC
        STA :BASE+5
        STA :FACE+5
        INY
        LDA (:RECORD),Y
        STA :BASE+7
        DEC
        DEC
        DEC
        STA :FACE+7
        LDA :INDEX
        CLC
        ADC #:KEYBASE
        STA :FACE+9
        RTS

:DRAWLABEL
        LDY #6
        LDA (:RECORD),Y
        CMP #$FF
        BEQ :STACKED

        ; Count the glyphs in a single-row legend, then centre it on the face.
        LDY #4
:COUNTCH LDA (:RECORD),Y
        BEQ :CENTER
        INY
        CPY #8
        BCC :COUNTCH
:CENTER TYA
        SEC
        SBC #4
        BEQ :DRAWEND
        STY :LABELEND
        JSR :CENTERX
        LDA :FACE+7
        SEC
        SBC #8
        LSR
        CLC
        ADC :FACE+3
        STA :GY
        LDY #4
:LETTER LDA (:RECORD),Y
        PHY
        JSR :DRAWCHAR
        PLY
        LDA :GX
        CLC
        ADC #7
        STA :GX
        BCC :NEXTCHAR
        INC :GX+1
:NEXTCHAR
        INY
        CPY :LABELEND
        BCC :LETTER
:DRAWEND
        RTS

:STACKED
        LDA #1
        JSR :CENTERX
        LDA :FACE+3
        INC
        STA :GY
        LDY #4
        LDA (:RECORD),Y
        JSR :DRAWCHAR
        LDA :GY
        CLC
        ADC #8
        STA :GY
        LDY #5
        LDA (:RECORD),Y
        JMP :DRAWCHAR

; Centre a legend A characters wide, using the face's width and its 16-bit X.
:CENTERX
        STA :GX
        ASL
        ASL
        ASL
        SEC
        SBC :GX
        STA :GX
        LDA :FACE+5
        SEC
        SBC :GX
        LSR
        CLC
        ADC :FACE+1
        STA :GX
        LDA :FACE+2
        ADC #0
        STA :GX+1
        RTS

; ASCII uses the card ROM via TEXT. EXPAND supplies the French glyphs and icons.
:DRAWCHAR
        CMP #$80
        BCS :CUSTOM
        STA :CHAR
        LDA :GX
        STA :TEXT+1
        LDA :GX+1
        STA :TEXT+2
        LDA :GY
        STA :TEXT+3
        LDA #<:TEXT
        LDY #>:TEXT
        JMP :RUN
:CUSTOM AND #$7F
        ASL
        ASL
        ASL
        CLC
        ADC #<:GLYPHS
        STA :EXPAND+9
        LDA #>:GLYPHS
        ADC #0
        STA :EXPAND+10
        LDA :GX
        STA :EXPAND+1
        LDA :GX+1
        STA :EXPAND+2
        LDA :GY
        STA :EXPAND+3
        LDA #<:EXPAND
        LDY #>:EXPAND
        JMP :RUN

; Execute a DMA list at YA.
:RUN    LDX :SLOT16
        STA :CMD_LO,X
        TYA
        STA :CMD_HI,X
        STA :GO,X
        RTS

; Find the video card's slot in X, or return carry set if absent.
:FINDCARD
        LDA :RDCXROM
        PHA
        STA :SLOTCX
        JSR :SCAN
        PLA
        BPL :SCANEND
        STA :INTCX
:SCANEND
        RTS
:SCAN   LDX #7
:SLOT   TXA
        ORA #$C0
        STA :RECORD+1
        STZ :RECORD
        LDY #5
:CHECK  STY :CHECKID
        LDA :IDOFS,Y
        TAY
        LDA (:RECORD),Y
        LDY :CHECKID
        CMP :IDVALS,Y
        BNE :NOTIT
        DEY
        BPL :CHECK
        LDA $CFFF
        LDY #0
        LDA (:RECORD),Y
        CLC
        RTS
:NOTIT  DEX
        BNE :SLOT
        SEC
        RTS
:IDOFS  .DB $05,$07,$0B,$0C,$F0,$F1
:IDVALS .DB $38,$18,$01,$A1,$56,$43

:SETUP  .DB 7
        .DW 0, 0
        .DB 1
        .DW 0, 0, 320, 200
        .DB :BG
        .DB 1
        .DW 24, 33, 296, 125
        .DB :CASE
        .DB 12
        .DW 96, 17, :TITLE
        .DB 0, $FF, 8, :INK, 0, $80
        .DB 12
        .DW 72, 173, :PROMPT
        .DB 0, $FF, 8, :ACCENT, 0, $80
        .DB 0
:BASE   .DB 1
        .DW 0, 0, 0, 0
        .DB :SHADOW
:FACE   .DB 1
        .DW 0, 0, 0, 0
        .DB 0, 0
:TEXT   .DB 12
        .DW 0, 0, :CHAR
        .DB 1, $FF, 8, :INK, 0, $80, 0
:EXPAND .DB 5
        .DW 0, 0, 8, 8, :GLYPHS, 1
        .DB :INK, 0, $80, 0

:TITLE  .DB "Apple //e AZERTY", 0
:PROMPT .DB "Press twice ESC to quit", 0
:PALETTE
        .DB 12, 19, 32
        .DB 31, 44, 64
        .DB 16, 25, 39
        .DB 245, 248, 255
        .DB 122, 224, 214
        .DB 255, 214, 80
:KEYRGB .DB 64, 82, 110, 0, 130, 123

:SLOT16     .DB 0
:CHECKID    .DB 0
:INDEX      .DB 0
:LIT        .DB 0, 0, 0
:NEWLIT     .DB 0, 0, 0
:ARMED      .DB 0
:ESCHELD    .DB 0
:APPLESTATE .DB 0, 0
:FLASH      .DB 0
:LASTVBL    .DB 0
:SAMPLE     .DB 0
:MASK       .DB 0
:MARK       .DB 0
:MARKHALF   .DB 0
:NEWMARK    .DB 0
:NEWHALF    .DB 0
:HALF       .DB 0
:LABELEND   .DB 0
:GX         .DW 0
:GY         .DB 0
:CHAR       .DB 0

; Key positions follow figure 2-1 of Apple's French Apple //e user guide.
; Each record: left byte column, top scanline, width, height, four label bytes.
; The two symbols on a stacked label are in shifted, unshifted order.
:COUNT     EQU 64
:APPLEKEYS .DB 57, 59
:KEYS
; Row 1
        .DB 4, 39, 3, :KEYROWS, "Esc", 0           ;  0  Esc
        .DB 7, 39, 2, :KEYROWS, 49, 38, 255, 0     ;  1  1&
        .DB 9, 39, 2, :KEYROWS, 50, 128, 255, 0    ;  2  2é
        .DB 11, 39, 2, :KEYROWS, 51, 34, 255, 0     ;  3  3"
        .DB 13, 39, 2, :KEYROWS, 52, 39, 255, 0     ;  4  4'
        .DB 15, 39, 2, :KEYROWS, 53, 40, 255, 0     ;  5  5(
        .DB 17, 39, 2, :KEYROWS, 54, 133, 255, 0    ;  6  6§
        .DB 19, 39, 2, :KEYROWS, 55, 129, 255, 0    ;  7  7è
        .DB 21, 39, 2, :KEYROWS, 56, 33, 255, 0     ;  8  8!
        .DB 23, 39, 2, :KEYROWS, 57, 130, 255, 0    ;  9  9ç
        .DB 25, 39, 2, :KEYROWS, 48, 131, 255, 0    ; 10  0à
        .DB 27, 39, 2, :KEYROWS, 134, 41, 255, 0    ; 11  °)
        .DB 29, 39, 2, :KEYROWS, 95, 45, 255, 0     ; 12  _-
        .DB 31, 39, 4, :KEYROWS, "Del", 0           ; 13  Del
        .DB 35, 38, 4, :KEYROWS, "RSET"             ; 14  RSET
; Row 2
        .DB 4, 62, 4, :KEYROWS, "Tab", 0           ; 15  Tab
        .DB 8, 62, 2, :KEYROWS, "A", 0, 0, 0       ; 16  A
        .DB 10, 62, 2, :KEYROWS, "Z", 0, 0, 0       ; 17  Z
        .DB 12, 62, 2, :KEYROWS, "E", 0, 0, 0       ; 18  E
        .DB 14, 62, 2, :KEYROWS, "R", 0, 0, 0       ; 19  R
        .DB 16, 62, 2, :KEYROWS, "T", 0, 0, 0       ; 20  T
        .DB 18, 62, 2, :KEYROWS, "Y", 0, 0, 0       ; 21  Y
        .DB 20, 62, 2, :KEYROWS, "U", 0, 0, 0       ; 22  U
        .DB 22, 62, 2, :KEYROWS, "I", 0, 0, 0       ; 23  I
        .DB 24, 62, 2, :KEYROWS, "O", 0, 0, 0       ; 24  O
        .DB 26, 62, 2, :KEYROWS, "P", 0, 0, 0       ; 25  P
        .DB 28, 62, 2, :KEYROWS, 135, 94, 255, 0    ; 26  ¨^
        .DB 30, 62, 2, :KEYROWS, 42, 36, 255, 0     ; 27  *$
        .DB 32, 62, 3, 43, 142, 0, 0, 0       ; 28  ↵
; Row 3
        .DB 4, 85, 4, :KEYROWS, "Ctrl"             ; 29  Ctrl
        .DB 8, 85, 2, :KEYROWS, "Q", 0, 0, 0       ; 30  Q
        .DB 10, 85, 2, :KEYROWS, "S", 0, 0, 0       ; 31  S
        .DB 12, 85, 2, :KEYROWS, "D", 0, 0, 0       ; 32  D
        .DB 14, 85, 2, :KEYROWS, "F", 0, 0, 0       ; 33  F
        .DB 16, 85, 2, :KEYROWS, "G", 0, 0, 0       ; 34  G
        .DB 18, 85, 2, :KEYROWS, "H", 0, 0, 0       ; 35  H
        .DB 20, 85, 2, :KEYROWS, "J", 0, 0, 0       ; 36  J
        .DB 22, 85, 2, :KEYROWS, "K", 0, 0, 0       ; 37  K
        .DB 24, 85, 2, :KEYROWS, "L", 0, 0, 0       ; 38  L
        .DB 26, 85, 2, :KEYROWS, "M", 0, 0, 0       ; 39  M
        .DB 28, 85, 2, :KEYROWS, 37, 132, 255, 0    ; 40  %ù
        .DB 30, 85, 2, :KEYROWS, 136, 137, 255, 0   ; 41  £µ
; Row 4
        .DB 4, 108, 3, :KEYROWS, 141, 0, 0, 0       ; 42  ↑
        .DB 7, 108, 2, :KEYROWS, 62, 60, 255, 0     ; 43  ><
        .DB 9, 108, 2, :KEYROWS, "W", 0, 0, 0       ; 44  W
        .DB 11, 108, 2, :KEYROWS, "X", 0, 0, 0       ; 45  X
        .DB 13, 108, 2, :KEYROWS, "C", 0, 0, 0       ; 46  C
        .DB 15, 108, 2, :KEYROWS, "V", 0, 0, 0       ; 47  V
        .DB 17, 108, 2, :KEYROWS, "B", 0, 0, 0       ; 48  B
        .DB 19, 108, 2, :KEYROWS, "N", 0, 0, 0       ; 49  N
        .DB 21, 108, 2, :KEYROWS, 63, 44, 255, 0     ; 50  ?,
        .DB 23, 108, 2, :KEYROWS, 46, 59, 255, 0     ; 51  .;
        .DB 25, 108, 2, :KEYROWS, 47, 58, 255, 0     ; 52  /:
        .DB 27, 108, 2, :KEYROWS, 43, 61, 255, 0     ; 53  +=
        .DB 29, 108, 6, :KEYROWS, 141, 0, 0, 0       ; 54  ↑
; Row 5
        .DB 4, 131, 5, :KEYROWS, "Caps"             ; 55  Caps
        .DB 9, 131, 2, :KEYROWS, 145, 0, 0, 0       ; 56  •
        .DB 11, 131, 2, :KEYROWS, 143, 0, 0, 0       ; 57  open apple
        .DB 13, 131, 12, :KEYROWS, 0, 0, 0, 0         ; 58  Space
        .DB 25, 131, 2, :KEYROWS, 144, 0, 0, 0       ; 59  solid apple
        .DB 27, 131, 2, :KEYROWS, 138, 0, 0, 0       ; 60  ←
        .DB 29, 131, 2, :KEYROWS, 139, 0, 0, 0       ; 61  →
        .DB 31, 131, 2, :KEYROWS, 140, 0, 0, 0       ; 62  ↓
        .DB 33, 131, 2, :KEYROWS, 141, 0, 0, 0       ; 63  ↑

; $C000 bits 0-6 to key indices above. $FF is an unassigned code.
; The French video ROM equivalents include { (é), } (è), \ (ç), @ (à),
; | (ù), ] (§), [ (°), # (£), ` (µ) and ~ (¨). vm6502 gives these codes
; for the host's ù, £, °, ^, ¨ and ` keys, and digit codes for accented host
; number keys. ASCII punctuation follows the drawn legends.
:KEYMAP
        .DB 255, 255, 255, 255, 255, 255, 255, 255, 60, 15, 62, 63, 255, 28, 255, 255 ; $00-$0F
        .DB 255, 255, 255, 255, 255, 61, 255, 255, 255, 255, 255, 0, 255, 255, 255, 255 ; $10-$1F
        .DB 58, 8, 3, 41, 27, 40, 1, 4, 5, 11, 27, 53, 50, 12, 51, 52 ; $20-$2F
        .DB 10, 1, 2, 3, 4, 5, 6, 7, 8, 9, 52, 51, 43, 53, 43, 50 ; $30-$3F
        .DB 10, 16, 48, 46, 32, 18, 33, 34, 35, 23, 36, 37, 38, 39, 49, 24 ; $40-$4F
        .DB 25, 30, 19, 31, 20, 22, 47, 44, 45, 21, 17, 11, 9, 6, 26, 12 ; $50-$5F
        .DB 41, 16, 48, 46, 32, 18, 33, 34, 35, 23, 36, 37, 38, 39, 49, 24 ; $60-$6F
        .DB 25, 30, 19, 31, 20, 22, 47, 44, 45, 21, 17, 2, 40, 7, 26, 13 ; $70-$7F

; The codes typed with Shift, one bit each (bit n of byte c/8 for code c):
; the stacked legends' tops (£ % * + . / the digits > ? ° _ ¨), the capitals.
:SHIFTED
        .DB $00, $00, $00, $00, $28, $CC, $FF, $C3 ; $00-$3F
        .DB $FE, $FF, $FF, $8F, $00, $00, $00, $40 ; $40-$7F
:BITS   .DB $01, $02, $04, $08, $10, $20, $40, $80

; EXPAND glyphs $80 and up. Bit 7 is the leftmost pixel.
:GLYPHS
        .DB $08, $10, $38, $44, $7C, $40, $38, $00 ; é
        .DB $20, $10, $38, $44, $7C, $40, $38, $00 ; è
        .DB $00, $00, $3C, $40, $40, $40, $3C, $10 ; ç
        .DB $20, $10, $38, $04, $3C, $44, $3C, $00 ; à
        .DB $20, $10, $44, $44, $44, $44, $3C, $00 ; ù
        .DB $38, $40, $38, $44, $38, $04, $38, $00 ; §
        .DB $30, $48, $48, $30, $00, $00, $00, $00 ; °
        .DB $00, $28, $28, $00, $00, $00, $00, $00 ; ¨
        .DB $18, $24, $20, $78, $20, $20, $7C, $00 ; £
        .DB $00, $00, $44, $44, $44, $3C, $40, $40 ; µ
        .DB $00, $00, $10, $20, $7C, $20, $10, $00 ; ←
        .DB $00, $00, $10, $08, $7C, $08, $10, $00 ; →
        .DB $00, $10, $10, $10, $10, $54, $38, $10 ; ↓
        .DB $10, $38, $54, $10, $10, $10, $10, $00 ; ↑
        .DB $00, $04, $04, $14, $24, $7C, $20, $10 ; ↵
        .DB $08, $10, $6C, $82, $84, $84, $52, $6C ; open apple (MouseText $41)
        .DB $08, $10, $6C, $FE, $FC, $FC, $7E, $6C ; solid apple (MouseText $40)
        .DB $00, $00, $00, $10, $38, $10, $00, $00 ; •

; The next PALBYTES bytes after the listing are scratch for the palette backup.
:PALSAVE
.
