; WAIT address, mask [, xor].

S_WAIT:                 ; WAIT address, mask [, xor]: until (PEEK(address) EOR xor) AND mask is not 0
    jsr EVADDR
    lda V1
    pha
    lda V0
    pha
    jsr COMMA
    jsr EVBYTE
    phx                 ; the mask (EVAL uses MSK and PRI)
    ldx #0              ; no xor
    lda (TP)
    beq :go
    cmp #':'
    beq :go
    jsr COMMA
    jsr EVBYTE
:go
    stx PRI
    pla
    sta MSK
    pla
    sta MEMP
    pla
    sta MEMP+1
:wait
    lda (MEMP)
    eor PRI
    and MSK
    beq :wait
    jmp ENDSTMT
