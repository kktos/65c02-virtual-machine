; VTAB n.

S_VTAB:
    jsr EVBYTE
    dex                 ; 0 gives $FF: ?ILLEGAL QUANTITY
    txa
    cmp #TEXT_ROWS
    bcc :ok
    jmp E_QUANT
:ok
    jsr VTABZ
    jmp ENDSTMT
