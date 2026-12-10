; Errors: the message, then back to the caller (START's: the stack is unwound to where START found it).
; The messages share one block under 256 bytes, so an error is an offset in it (X): no address, no high byte.

E_SYNTAX:
S_SYNTAX:
    ldx #MSG_SYNTAX-MESSAGES
    bra ERROR
E_UNDEF:
    ldx #MSG_UNDEF-MESSAGES
    bra ERROR
E_TYPE:
    ldx #MSG_TYPE-MESSAGES
    bra ERROR
E_QUANT:
    ldx #MSG_QUANT-MESSAGES
    bra ERROR
E_OVER:
    ldx #MSG_OVER-MESSAGES
    bra ERROR
E_DIV:
    ldx #MSG_DIV-MESSAGES
    bra ERROR
E_FORMULA:
    ldx #MSG_FORMULA-MESSAGES
    bra ERROR
E_LONG:
    ldx #MSG_LONG-MESSAGES
    bra ERROR
E_MEM:
    ldx #MSG_MEM-MESSAGES
ERROR:
    lda CH              ; a new line, unless the cursor is at the start of one
    beq :msg
    phx
    lda #$8D
    jsr COUT
    plx
:msg
    lda MESSAGES,x
    beq FAIL
    ora #$80
    jsr COUT
    inx
    bra :msg
FAIL:
    lda #$8D
    jsr COUT
    ldx SP0             ; back to START's caller, from whatever depth
    txs
    rts

MESSAGES:
MSG_SYNTAX: .cstr "?SYNTAX ERROR"
MSG_UNDEF:  .cstr "?UNDEF'D STATEMENT ERROR"
MSG_TYPE:   .cstr "?TYPE MISMATCH ERROR"
MSG_QUANT:  .cstr "?ILLEGAL QUANTITY ERROR"
MSG_OVER:    .cstr "?OVERFLOW ERROR"
MSG_DIV:     .cstr "?DIVISION BY ZERO ERROR"
MSG_FORMULA: .cstr "?FORMULA TOO COMPLEX ERROR"
MSG_MEM:     .cstr "?OUT OF MEMORY ERROR"
MSG_LONG:    .cstr "?STRING TOO LONG ERROR"
MSG_NEXT:    .cstr "?NEXT WITHOUT FOR ERROR"
MSG_RETURN:  .cstr "?RETURN WITHOUT GOSUB ERROR"
MESSAGES_END:
    .assert MESSAGES_END-MESSAGES < 256, "the error messages must fit one 256-byte block"
