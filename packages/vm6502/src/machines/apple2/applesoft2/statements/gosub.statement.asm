S_GOSUB:                ; TP at the target (4 bytes)
    clc
    lda TP
    adc #4
    sta TMP
    lda TP+1
    adc #0
    sta TMP+1
    jsr PUSHGO
    jmp S_GOTO

