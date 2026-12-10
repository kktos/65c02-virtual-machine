; Expressions: one operand so far (a constant, a variable), its value in TYPE and V0-V2.

EVAL:                   ; TP at the operand: TYPE and V0-V2 are its value, TP is past it
    ldy #0
    lda (TP),y
    cmp #$EB
    beq :int8
    cmp #$EC
    beq :int16
    cmp #$EF
    beq :ivar
    cmp #$F0
    beq :svar
    cmp #$F5
    beq :lit
    jmp E_SYNTAX
:int8
    jsr INCTP
    lda (TP),y
    sta V0
    stz V1
    bra :int
:int16
    jsr INCTP
    lda (TP),y
    sta V0
    jsr INCTP
    lda (TP),y
    sta V1
:int
    jsr INCTP           ; past the constant's last byte
    stz TYPE
    rts
:ivar
    jsr :slot           ; (TP is already past the variable)
    lda (PTR),y
    sta V0
    iny
    lda (PTR),y
    sta V1
    stz TYPE
    rts
:svar
    jsr :slot
    lda (PTR),y
    sta V0
    iny
    lda (PTR),y
    sta V1
    iny
    lda (PTR),y
    sta V2
    bra :string
:lit
    jsr INCTP
    lda (TP),y
    sta V0
    jsr INCTP
    lda TP
    sta V1
    lda TP+1
    sta V2
    clc                 ; past the bytes
    lda TP
    adc V0
    sta TP
    bcc :string
    inc TP+1
:string
    lda #1
    sta TYPE
    rts
:slot                   ; at the marker (in A): PTR = the slot's variable, TP past the slot, Y = 0
    tax
    jsr INCTP
    ldy #0
    lda (TP),y
    jsr VARADR
    jsr INCTP
    ldy #0
    rts
