S_RETURN:
    ldx CS
:r
    beq :err
    lda CSTK-1,x
    cmp #TAG_GOSUB
    beq :found
    jsr FSIZE           ; a FOR left open inside the subroutine: dropped
    sta TMP
    txa
    sec
    sbc TMP
    tax
    bra :r
:err
    ldx #MSG_RETURN-MESSAGES
    jmp ERROR
:found
    jsr RESTORE
    txa
    sec
    sbc #5
    sta CS
    jmp STMT

