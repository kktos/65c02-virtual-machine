; VLIN a,b AT x.

S_VLIN:                 ; VLIN a,b AT x
    jsr GETSPAN         ; A = the bottom row, Y = the top, X = the column
    sta VBOT
    cpx #LORES_COLS
    bcc :ok
    jmp E_QUANT
:ok
    sty TMP
    txa
    tay                 ; the column
    lda TMP
    jsr VLINEM
    jmp ENDSTMT
