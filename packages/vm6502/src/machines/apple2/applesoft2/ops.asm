; The operators on 16-bit signed integers (-32767..32767). A result outside that is ?OVERFLOW (a real, step 5), a
; division with a remainder is ?SYNTAX for now (a real too). Comparisons and AND/OR/NOT give 1 or 0, as Applesoft.

APPLY:                  ; reduce the top entry of ESTK with V as its right operand: V = left op V, the entry is popped
    ldx ES
    lda ESTK-4,x
    cmp #OP_NEG
    beq :neg
    cmp #OP_NOT
    beq :not
    jsr NUMCHK
    ldx ES
    lda ESTK-2,x
    sta L
    lda ESTK-1,x
    sta L+1
    lda ESTK-4,x
    cmp #TOK_PLUS
    beq :add
    cmp #TOK_MINUS
    beq :sub
    cmp #$CA
    bne :n1
    jmp :mul
:n1
    cmp #$CB
    bne :n2
    jmp :div
:n2
    cmp #$CD
    bne :n3
    jmp :and
:n3
    cmp #$CE
    bne :n4
    jmp :or
:n4
    cmp #$CC
    bne :n5
    jmp E_SYNTAX        ; ^: a real, not written yet
:n5
    jmp :cmp
:add
    clc
    lda L
    adc V0
    sta V0
    lda L+1
    adc V1
    sta V1
    bvs :over
    bra :chk
:sub
    sec
    lda L
    sbc V0
    sta V0
    lda L+1
    sbc V1
    sta V1
    bvs :over
:chk                    ; -32768 is out of the range too
    lda V1
    cmp #$80
    bne :ok
    lda V0
    beq :over
:ok
    jmp :pop
:over
    jmp E_OVER
:neg
    jsr NUMCHK
    jsr NEGV
    jmp :pop
:not
    jsr NUMCHK
    lda V0
    ora V1
    beq :one
    bra :zero
:and
    lda L
    ora L+1
    beq :zero
    lda V0
    ora V1
    beq :zero
:one
    lda #1
    bra :bool
:or
    lda L
    ora L+1
    bne :one
    lda V0
    ora V1
    bne :one
:zero
    lda #0
:bool
    sta V0
    stz V1
    jmp :pop
:cmp
    jsr CMP16
    ldx ES
    and ESTK-4,x        ; the entry holds $10 + the bits it accepts
    beq :bool
    lda #1
    bra :bool
:mul                    ; |L| * |V| by shift and add, then the sign
    jsr ABSL
    jsr ABSV
    stz TMP
    stz TMP+1
:ml
    lda L
    ora L+1
    beq :md
    lsr L+1
    ror L
    bcc :ms
    clc
    lda TMP
    adc V0
    sta TMP
    lda TMP+1
    adc V1
    sta TMP+1
    bcs :mo
:ms
    asl V0
    rol V1
    bcc :ml
    lda L               ; a bit lost: fine only if no multiplier bit is left
    ora L+1
    bne :mo
:md
    lda TMP
    sta V0
    lda TMP+1
    sta V1
    bmi :mo
    bra :sign
:mo
    jmp E_OVER
:div
    lda V0
    ora V1
    bne :dv
    jmp E_DIV
:dv
    jsr ABSL
    jsr ABSV
    stz TMP             ; the remainder
    stz TMP+1
    ldx #16
:dl
    asl L
    rol L+1
    rol TMP
    rol TMP+1
    sec
    lda TMP
    sbc V0
    tay
    lda TMP+1
    sbc V1
    bcc :dn
    sta TMP+1
    sty TMP
    inc L
:dn
    dex
    bne :dl
    lda TMP
    ora TMP+1
    beq :q
    jmp E_SYNTAX        ; a fraction: a real, not written yet
:q
    lda L
    sta V0
    lda L+1
    sta V1
:sign
    lda MSK
    bpl :sd
    jsr NEGV
:sd
    jmp :pop

:pop
    sec
    lda ES
    sbc #4
    sta ES
    stz TYPE
    rts

NEGV:
    sec
    lda #0
    sbc V0
    sta V0
    lda #0
    sbc V1
    sta V1
    rts

ABSL:                   ; L = |L|, MSK's sign bit = L's
    stz MSK
    lda L+1
    bpl :done
    sec
    lda #0
    sbc L
    sta L
    lda #0
    sbc L+1
    sta L+1
    lda #$80
    sta MSK
:done
    rts

ABSV:                   ; V = |V|, MSK's sign bit flipped if V was negative
    lda V1
    bpl :done
    jsr NEGV
    lda MSK
    eor #$80
    sta MSK
:done
    rts

CMP16:                  ; L against V, signed: A = 1 (L < V), 2 (equal), 4 (L > V)
    lda L
    cmp V0
    bne :ne
    lda L+1
    cmp V1
    bne :ne
    lda #2
    rts
:ne
    sec
    lda L
    sbc V0
    lda L+1
    sbc V1
    bvc :nv
    eor #$80
:nv
    bmi :lt
    lda #4
    rts
:lt
    lda #1
    rts
