; PRINT: a list of values, ';' keeps the cursor where it is.

S_PRINT:
    stz NOCR
:item
    lda (TP)
    beq :end
    cmp #':'
    beq :end
    cmp #';'
    beq :semi
    jsr EVAL
    stz NOCR            ; an item after a ';' brings the carriage return back
    lda TYPE
    cmp #1
    beq :str
    cmp #2
    beq :big
    jsr PRTSGN
    bra :item
:big
    jsr PRTINT          ; a constant above 32767: unsigned
    bra :item
:str
    ldx V0
:char
    txa
    beq :item
    ldy #0
    lda (V1),y
    ora #$80
    phx
    jsr COUT
    plx
    inc V1
    bne :n
    inc V2
:n
    dex
    bra :char
:semi
    lda #1
    sta NOCR
    jsr INCTP
    bra :item
:end
    lda NOCR
    bne :done
    lda #$8D
    jsr COUT
:done
    jmp STMT
