; &: the machine code at the & vector reads the rest of the statement with CHRGET.

S_AMP:                  ; &: the machine code at the & vector reads the rest of the statement with CHRGET
    lda TP
    sta TXTPTR
    lda TP+1
    sta TXTPTR+1
    jsr CHRGOT
    jsr AMPVEC
    lda TXTPTR
    sta TP
    lda TXTPTR+1
    sta TP+1
    jmp STMT
