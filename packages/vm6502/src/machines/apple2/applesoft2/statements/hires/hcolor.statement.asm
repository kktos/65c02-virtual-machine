; HCOLOR=n (0-7): the ROM's colour byte.

S_HCOLOR:
    jsr EVBYTE
    cpx #HCOLORS
    bcc :ok
    jmp E_QUANT
:ok
    lda HCOLORTAB,x
    sta HCOLORZ
    jmp ENDSTMT
