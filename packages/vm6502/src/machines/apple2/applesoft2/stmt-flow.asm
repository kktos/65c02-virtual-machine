; Control statements: END, GOTO.

S_END:
    rts

S_GOTO:                 ; address (2), line number (2): the address is 0 for a line that does not exist
    ldy #0
    lda (TP),y
    tax
    iny
    lda (TP),y
    bne :ok1
    jmp E_UNDEF
:ok1
    sta LP+1
    stx LP
    jmp LINE
