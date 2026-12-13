; DEFINT letters (skipped: the compiler made the variables' classes of it), DEF FN name(param) = expression, and the call
; FN name(argument). An FN slot (3 bytes in the bank at FNB) holds the
; body's address in the fast form and the parameter's slot (a REAL variable); the body's address is 0 until the DEF has run.
; A call evaluates the argument, puts it in the parameter variable (the variable's value waits on the stack), evaluates the
; body where it is in the program, and puts the variable back.

NEXTTP:                 ; TP on, A = the byte there (a call here is 3 bytes: INCTP, LDA (TP) are 5)
    jsr INCTP
    lda (TP)
    rts

.proc S_DEF
    bra begin
syntax:
    jmp E_SYNTAX
begin:
    lda (TP)
    cmp #TOK_INT        ; DEFINT: the compiler used it, nothing to do here
    beq skip
    cmp #TOK_FN
    bne syntax
    jsr NEXTTP
    cmp #M_FN
    bne syntax
    jsr NEXTTP
    jsr FNADR           ; PTR = the slot
    jsr NEXTTP
    cmp #'('
    bne syntax
    jsr NEXTTP
    cmp #M_REAL         ; the parameter: a real variable
    bne syntax
    jsr NEXTTP
    ldy #2
    sta (PTR),y
    jsr NEXTTP
    cmp #')'
    bne syntax
    jsr NEXTTP
    cmp #EQ
    bne syntax
    jsr INCTP
    ldy #0              ; the body starts here
    lda TP
    sta (PTR),y
    iny
    lda TP+1
    sta (PTR),y
skip:                   ; and runs to the end of the statement: not the bytes of a constant, which can hold a ':' or a 0
    lda (TP)
    beq done
    cmp #':'
    beq done
    ldx #1
    cmp #$EB
    bcc step
    beq two
    ldx #3              ; $EC: 2 bytes
    cmp #$EC
    beq step
    ldx #6              ; $ED: 5
    cmp #$ED
    beq step
two:
    ldx #2              ; $EB, $EE-$F3, $F6: 1 byte
    cmp #$F4
    bcc step
    beq escape
    cmp #$F5
    beq literal
    cmp #M_FN
    beq step
    ldx #1
    bra step
escape:
    ldx #4              ; $F4: class, slot (2)
    bra step
literal:                ; $F5: length, the bytes
    ldy #1
    lda (TP),y
    clc
    adc #2
    tax
step:
    txa
    clc
    adc TP
    sta TP
    bcc skip
    inc TP+1
    bra skip
done:
    jmp STMT
.end

.proc FNCALL
    jsr NEXTTP
    cmp #M_FN
    beq named
    jmp E_SYNTAX
named:
    jsr NEXTTP
    jsr FNADR           ; PTR = the slot
    jsr INCTP
    ldy #1
    lda (PTR),y
    bne defined
    jmp E_UNDEFFN
defined:
    lda (TP)
    cmp #'('
    beq open
    jmp E_SYNTAX
open:
    jsr INCTP
    lda PTR+1
    pha
    lda PTR
    pha
    jsr EVAL
    lda (TP)
    cmp #')'
    beq close
    jmp E_SYNTAX
close:
    jsr INCTP
    jsr TOFAC           ; the argument is a number
    pla
    sta PTR
    pla
    sta PTR+1
    ldy #0              ; the body's address waits in SA, the parameter's slot gives its variable
    lda (PTR),y
    sta SA
    iny
    lda (PTR),y
    sta SA+1
    iny
    lda (PTR),y
    ldx #M_REAL
    jsr VARADR          ; PTR = the parameter
    ldy #4              ; its value, to put back
save:
    lda (PTR),y
    pha
    dey
    bpl save
    lda TP+1            ; and where to go on
    pha
    lda TP
    pha
    lda PTR+1
    pha
    lda PTR
    pha
    ldx PTR
    ldy PTR+1
    jsr MOVMF           ; the parameter = the argument
    lda SA
    sta TP
    lda SA+1
    sta TP+1
    jsr EVAL
    pla
    sta PTR
    pla
    sta PTR+1
    pla
    sta TP
    pla
    sta TP+1
    ldy #0
back:
    pla
    sta (PTR),y
    iny
    cpy #5
    bne back
    rts
.end
