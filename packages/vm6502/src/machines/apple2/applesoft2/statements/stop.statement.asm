S_STOP:                 ; "BREAK IN n"; CONT goes on after it
    jmp E_BREAK

CONTINUE:               ; the entry for CONT: JSR here after a STOP, as START (the stack is unwound to this caller)
    tsx
    stx SP0
    lda CONTLP+1
    bne :ok
    jmp E_CANT
:ok
    sta LP+1
    lda CONTLP
    sta LP
    ldy #2
    lda (LP),y
    sta CURLIN
    iny
    lda (LP),y
    sta CURLIN+1
    lda CONTTP
    sta TP
    lda CONTTP+1
    sta TP+1
    stz ES
    stz BASE
    stz CONTLP+1        ; one CONT per STOP
    jmp STMT
