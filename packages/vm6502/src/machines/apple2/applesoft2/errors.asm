; Errors: the message, then back to the caller.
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
ERROR:
    lda MESSAGES,x
    beq FAIL
    ora #$80
    jsr COUT
    inx
    bra ERROR
FAIL:
    lda #$8D
    jsr COUT
    rts

MESSAGES:
MSG_SYNTAX: .cstr "?SYNTAX ERROR"
MSG_UNDEF:  .cstr "?UNDEF'D STATEMENT ERROR"
MSG_TYPE:   .cstr "?TYPE MISMATCH ERROR"
MSG_QUANT:  .cstr "?ILLEGAL QUANTITY ERROR"
MESSAGES_END:
    .assert MESSAGES_END-MESSAGES < 256, "the error messages must fit one 256-byte block"
