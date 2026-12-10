; LET, with or without the keyword: an integer or a string variable = a value.

LETVAR:                 ; TP at the variable's marker: var = expression
    lda (TP)
    sta DCLS
    cmp #$EE
    beq :ok
    cmp #$EF
    beq :ok
    cmp #$F0
    beq :ok
    jmp E_SYNTAX
:ok
    jsr INCTP
    lda (TP)
    ldx DCLS
    jsr VARADR
    lda PTR
    sta DST
    lda PTR+1
    sta DST+1
    jsr INCTP
    lda (TP)
    cmp #EQ
    beq :ok3
    jmp E_SYNTAX
:ok3
    jsr INCTP
    jsr EVAL
    lda (TP)          ; nothing may follow the expression
    beq :end
    cmp #':'
    beq :ok4
    jmp E_SYNTAX
:ok4
:end
    lda DCLS
    cmp #$F0
    beq :str
    cmp #$EE
    beq :real
    jsr INTCHK          ; an integer variable: a number up to 32767

    lda V0
    sta (DST)
    ldy #1
    lda V1
    sta (DST),y
    jmp STMT
:real                   ; a real variable: an integer or a real
    jsr TOFAC
    ldx DST
    ldy DST+1
    jsr MOVMF
    jmp STMT
:str
    lda TYPE
    cmp #1
    beq :ok7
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
