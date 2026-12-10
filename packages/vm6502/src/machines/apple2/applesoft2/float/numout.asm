; Numbers to text.

PRTSGN:                 ; V0/V1 signed
    lda V1
    bpl PRTINT
    lda #$AD            ; '-'
    jsr COUT
    jsr NEGV

PRTINT:                 ; V0/V1 (0-65535) in decimal
    lda #0
    pha                 ; the end of the digits
:next
    lda #0              ; V / 10: the quotient in V0/V1, the remainder in A
    ldx #16
:bit
    asl V0
    rol V1
    rol
    cmp #10
    bcc :keep
    sbc #10
    inc V0
:keep
    dex
    bne :bit
    clc
    adc #'0'
    pha
    lda V0
    ora V1
    bne :next
:out
    pla
    beq :end
    ora #$80
    jsr COUT
    bra :out
:end
    rts
