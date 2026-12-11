S_RETURN:
    jsr FINDGO
    jsr RESTORE
    txa
    sec
    sbc #5
    sta CS
    jmp STMT

S_POP:                  ; RETURN without the jump
    jsr FINDGO
    txa
    sec
    sbc #5
    sta CS
    jmp STMT

FINDGO:                 ; X = the end of the innermost GOSUB frame (a FOR left open inside it is dropped), or ?RETURN WITHOUT GOSUB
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
    rts
