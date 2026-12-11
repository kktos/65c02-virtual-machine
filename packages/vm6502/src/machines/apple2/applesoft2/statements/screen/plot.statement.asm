; PLOT x,y.

S_PLOT:
    jsr GETXY           ; Y = column, X = row
    cpy #LORES_COLS
    bcc :ok
    jmp E_QUANT
:ok
    txa
    jsr PLOTM
    jmp ENDSTMT
