asm $6000
; Video card example: EXPAND, 1bpp from the //e's memory to 8bpp in VRAM (see docs/apple2/VIDEOCARD.md).
; One command list: an EXPAND, a blue frame (opaque, its inside drawn black), then a TEXT,
; "Apple //e VideoCard" in white inside it, in the card's ROM font (TRANSPARENT: only the
; glyphs' dots drawn).
;
; Drop this file on the emulator or paste it in the debugger console (it assembles at $6000
; with the mini-assembler), then 6000G in the console, CALL 24576 from BASIC or 6000G from
; the Monitor.
; It finds the card's slot (its ROM's ID bytes); without one, it beeps and returns.
; It leaves the card in 320x200x8: a reset gives the //e's modes back.
;
; Mini-assembler: comments on lines of their own, labels local (":") so none is saved
; as a symbol.
;
; Registers, at $C080 + slot * $10 + offset: X holds slot * $10
:MODE     EQU $C080
:CMD_LO   EQU $C08A
:CMD_HI   EQU $C08B
:GO       EQU $C08C
; INTCXROM: read (bit 7 set: the //e's internal ROM at $C100-$CFFF), off, on
:RDCXROM  EQU $C015
:SLOTCX   EQU $C006
:INTCX    EQU $C007
;
; The frame: 176x24 (22 bytes a row), 2 dots thick, centred on the 320x200 screen
; (528 bytes: $6200-$640F)
:FRAME    EQU $6200
:FRAME_W  EQU 22
:FRAME_H  EQU 24
; The text's length
:LEN      EQU 19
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
        JSR :DRAWFRAME
        LDX :SLOT16
        ; 320x200x8
        LDA #1
        STA :MODE,X
        ; Run the list: the card reads it, then the frame's bitmap and the text, by DMA
        LDA #<:LIST
        STA :CMD_LO,X
        LDA #>:LIST
        STA :CMD_HI,X
        STA :GO,X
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
; The frame's bitmap at FRAME: rows 0-1 and 22-23 full,
; the others a dot pair at each end ($C0 ... $03)
:DRAWFRAME
        LDA #<:FRAME
        STA :PTR
        LDA #>:FRAME
        STA :PTR+1
        LDX #0
:FROW   LDY #:FRAME_W-1
        LDA #$FF
        CPX #2
        BCC :FULL
        CPX #:FRAME_H-2
        BCS :FULL
        ; A middle row: the right edge, zeros, then the left edge
        LDA #$03
        STA (:PTR),Y
        LDA #$00
:MID    DEY
        STA (:PTR),Y
        BNE :MID
        LDA #$C0
        STA (:PTR),Y
        BNE :FNEXT
:FULL   STA (:PTR),Y
        DEY
        BPL :FULL
        ; The next row: PTR += FRAME_W
:FNEXT  CLC
        LDA :PTR
        ADC #:FRAME_W
        STA :PTR
        BCC :FNC
        INC :PTR+1
:FNC    INX
        CPX #:FRAME_H
        BCC :FROW
        RTS
;
; The command list
; EXPAND: the frame, centred: blue (IIgs colour 6) on black, opaque
:LIST   .DB 5
        .DW 72, 88, :FRAME_W*8, :FRAME_H
        .DW :FRAME, :FRAME_W
        .DB 6, 0, 0
; TEXT: the text inside, 12 dots from the frame's left, 8 from its top: its LEN characters,
; the ROM's font ($FF), 8 dots a character, white (15), TRANSPARENT ($80): the frame's black left
; as it is
        .DB 12
        .DW 84, 96, :TEXT
        .DB :LEN, $FF, 8, 15, 0, $80
; END
        .DB 0
;
:TEXT   .STR "Apple //e VideoCard"
.
