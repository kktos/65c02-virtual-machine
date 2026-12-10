; LET, with or without the keyword: an integer or a string variable = a value.

LETVAR:                 ; TP at the variable's marker: var = expression
    lda (TP)
    cmp #M_AREAL
    bcc :simple
    cmp #M_ASTR+1
    bcs :simple
    jsr ARRELEM         ; an array element: PTR (it stays where it is, whatever the expression does)
    lda AMK
    sec
    sbc #M_AREAL-M_REAL ; its class as a simple variable's marker
    sta DCLS
    lda PTR
    sta DST
    lda PTR+1
    sta DST+1
    bra :eq
:simple
    sta DCLS
    cmp #M_REAL
    beq :ok
    cmp #M_INT
    beq :ok
    cmp #M_STR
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
:eq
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
    cmp #M_STR
    beq :str
    cmp #M_REAL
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
    jsr ASSIGNSTR
    jmp STMT

S_LET:
    jmp LETVAR
