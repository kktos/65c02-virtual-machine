; HLIN a,b AT y.

S_HLIN:                 ; HLIN a,b AT y
    jsr GETSPAN         ; A = the right column, Y = the left, X = the row
    sta H2
    cmp #LORES_COLS
    bcc :ok
    jmp E_QUANT
:ok
    txa
    jsr HLINEM
    jmp ENDSTMT
