; Expressions. A value is TYPE and V0-V2; TYPE 2 is an integer constant above 32767 (it can be printed, not computed).
; EVAL is the whole expression (operators by priority, on the expression stack ESTK); ATOM is one operand.

EVAL:                   ; TP at the expression: its value in TYPE and V0-V2, TP at the first token that is not part of it
    stz ES
:operand
    lda (TP)
    cmp #TOK_MINUS
    beq :neg
    cmp #TOK_PLUS
    beq :plus
    cmp #TOK_NOT
    beq :not
    cmp #'('
    beq :open
    jsr ATOM
    bra :operator
:plus
    jsr INCTP
    bra :operand
:neg
    lda #OP_NEG
    ldx #7
    bra :prefix
:not
    lda #OP_NOT
    ldx #3
    bra :prefix
:open
    lda #OP_PAREN
    ldx #0
:prefix
    sta OP
    stx PRI
    jsr INCTP
    jmp :push
:operator
    lda (TP)
    cmp #')'
    beq :close
    sta OP
    jsr PRIO
    bne :isop
    jmp :end
:isop
    sta PRI
    lda OP
    cmp #$CF
    bcc :simple
    stz MSK             ; > = < (and their pairs, <= >= <>): one comparison, its bits gathered
:cmps
    lda (TP)
    cmp #$CF
    bcc :cdone
    cmp #$D2
    bcs :cdone
    sec
    sbc #$CF
    tax
    lda MASKS,x
    ora MSK
    sta MSK
    jsr INCTP
    bra :cmps
:cdone
    lda MSK
    ora #$10
    sta OP
    bra :left
:simple
    jsr INCTP
:left
    jsr NUMCHK          ; the left operand must be a number
:reduce                 ; what is stacked at the same priority or above goes first
    ldx ES
    beq :push
    lda ESTK-3,x
    cmp PRI
    bcc :push
    jsr APPLY
    bra :reduce
:push
    ldx ES
    cpx #248
    bcc :room
    jmp E_FORMULA
:room
    lda OP
    sta ESTK,x
    lda PRI
    sta ESTK+1,x
    lda V0
    sta ESTK+2,x
    lda V1
    sta ESTK+3,x
    txa
    clc
    adc #4
    sta ES
    jmp :operand
:close
    ldx ES
    bne :c1
    jmp E_SYNTAX        ; a ')' with no '('
:c1
    lda ESTK-4,x
    cmp #OP_PAREN
    beq :closed
    jsr APPLY
    bra :close
:closed
    sec
    lda ES
    sbc #4
    sta ES
    jsr INCTP
    jmp :operator
:end                    ; the expression is over: everything stacked is applied
    ldx ES
    beq :done
    lda ESTK-4,x
    cmp #OP_PAREN
    bne :apply
    jmp E_SYNTAX        ; a '(' with no ')'
:apply
    jsr APPLY
    bra :end
:done
    rts

PRIO:                   ; A = a token: its priority as a binary operator, 0 if it is not one
    cmp #$C8
    bcc :no
    cmp #$D2
    bcs :no
    sec
    sbc #$C8
    tax
    lda PRIOS,x
    rts
:no
    lda #0
    rts
PRIOS: .db 5, 5, 6, 6, 8, 2, 1, 4, 4, 4     ; + - * / ^ AND OR > = <  (NOT is 3, a unary minus 7)
MASKS: .db 4, 2, 1                          ; > = <

NUMCHK:                 ; TYPE must be a number
    lda TYPE
    beq :ok
    cmp #2
    bne :type
    jmp E_OVER          ; above 32767: a real, not written yet
:type
    jmp E_TYPE
:ok
    rts

ATOM:                   ; TP at the operand: TYPE and V0-V2 are its value, TP is past it
    lda (TP)
    cmp #$EB
    beq :int8
    cmp #$EC
    beq :int16
    cmp #$EF
    beq :ivar
    cmp #$F0
    beq :svar
    cmp #$F5
    beq :lit
    jmp E_SYNTAX
:int8
    jsr INCTP
    lda (TP)
    sta V0
    stz V1
    bra :int
:int16
    jsr INCTP
    lda (TP)
    sta V0
    jsr INCTP
    lda (TP)
    sta V1
:int
    jsr INCTP           ; past the constant's last byte
    stz TYPE
    lda V1
    bpl :small
    lda #2
    sta TYPE
:small
    rts
:ivar
    jsr :slot           ; (TP is already past the variable)
    lda (PTR),y
    sta V0
    iny
    lda (PTR),y
    sta V1
    stz TYPE
    rts
:svar
    jsr :slot
    lda (PTR),y
    sta V0
    iny
    lda (PTR),y
    sta V1
    iny
    lda (PTR),y
    sta V2
    bra :string
:lit
    jsr INCTP
    lda (TP)
    sta V0
    jsr INCTP
    lda TP
    sta V1
    lda TP+1
    sta V2
    clc                 ; past the bytes
    lda TP
    adc V0
    sta TP
    bcc :string
    inc TP+1
:string
    lda #1
    sta TYPE
    rts
:slot                   ; at the marker (in A): PTR = the slot's variable, TP past the slot, Y = 0
    tax
    jsr INCTP
    lda (TP)
    jsr VARADR
    jsr INCTP
    ldy #0
    rts
