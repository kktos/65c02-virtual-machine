; The coordinates PLOT, HLIN, VLIN and SCRN( read (the ROM's F1EC: two bytes below 48).

GETXY:                  ; two bytes below 48 (x, y): Y = the first, X = the second
    jsr EVBYTE
    cpx #LORES_ROWS
    bcc :a
    jmp E_QUANT
:a
    phx
    jsr COMMA
    jsr EVBYTE
    cpx #LORES_ROWS
    bcc :b
    jmp E_QUANT
:b
    ply
    rts

GETSPAN:                ; a,b AT c: A = the larger of a and b, Y = the smaller, X = c (below 48)
    jsr GETXY           ; Y = a, X = b
    stx TMP
    cpy TMP
    bcc :ordered
    beq :ordered
    phx                 ; b is the smaller
    phy
    bra :at
:ordered
    phy
    phx
:at
    lda #TOK_AT
    jsr EXPECT
    jsr EVBYTE
    cpx #LORES_ROWS
    bcc :ok
    jmp E_QUANT
:ok
    pla                 ; the larger
    ply                 ; the smaller
    rts
