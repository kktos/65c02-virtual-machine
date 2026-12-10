; LET, with or without the keyword: an integer or a string variable = a value.

LETVAR:                 ; TP at the variable's marker: var = expression
    ldy #0
    lda (TP),y
    sta DCLS
    cmp #$EF
    beq :ok
    cmp #$F0
    beq :ok2
    jmp E_SYNTAX        ; a real: not written yet
:ok2
:ok
    jsr INCTP
    ldy #0
    lda (TP),y
    ldx DCLS
    jsr VARADR
    lda PTR
    sta DST
    lda PTR+1
    sta DST+1
    jsr INCTP
    ldy #0
    lda (TP),y
    cmp #EQ
    beq :ok3
    jmp E_SYNTAX
:ok3
    jsr INCTP
    jsr EVAL
    ldy #0
    lda (TP),y          ; nothing may follow the expression
    beq :end
    cmp #':'
    beq :ok4
    jmp E_SYNTAX
:ok4
:end
    lda DCLS
    cmp #$F0
    beq :str
    lda TYPE            ; an integer variable
    beq :ok5
    jmp E_TYPE
:ok5
    lda V1
    bpl :ok6
    jmp E_QUANT         ; above 32767
:ok6
    lda V0
    sta (DST)
    ldy #1
    lda V1
    sta (DST),y
    jmp STMT
:str
    lda TYPE
    bne :ok7
    jmp E_TYPE
:ok7
    lda V0
    sta (DST)
    ldy #1
    lda V1
    sta (DST),y
    iny
    lda V2
    sta (DST),y
    jmp STMT

S_LET:
    jmp LETVAR
