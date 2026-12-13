/*
 * Applesoft2's stub, in main RAM (it stays visible whichever of the ROM and the card is mapped):
 *   LCENTER    JSR LCENTER with A/X = the fast program: switches to the aux zero page, stack and card, runs the runtime,
 *              switches back, RTS. Interrupts are masked while the runtime runs (ProDOS' handler is in the main card).
 *   ROMGET     A = the ROM's byte at (SA),y (the error messages, the keywords)
 *   thunks     one per ROM routine the runtime calls (core/romthunks.asm gives their addresses)
 * The monitor's zero page ($20-$39: window, cursor, CSW, KSW) is the caller's: copied to the aux zero page on entry
 * and back on exit. The rest of the aux zero page is the runtime's own and lasts between calls (CONT).
 * The ROM routines raise no error of their own here (the hi-res graphics): a routine that can goes in guarded.
 */

.macro romcall target
    bit ROMON
    jsr target
    jmp LCBACK
.end

LCENTER:
    php
    sei
    sta ARGA
    stx ARGX
    ldx #ZP_LEN-1
:in
    lda ZP_FIRST,x
    sta ZBUF,x
    dex
    bpl :in
    tsx
    stx MAINS
    sta SETALTZP
    ldx #ZP_LEN-1
:zp
    lda ZBUF,x
    sta ZP_FIRST,x
    dex
    bpl :zp
    ldx #STACKTOP
    txs
    bit LCON
    bit LCON
    lda ARGA
    ldx ARGX
    jsr LC_ORG          ; START
    bit ROMON
    ldx #ZP_LEN-1
:save
    lda ZP_FIRST,x
    sta ZBUF,x
    dex
    bpl :save
    sta CLRALTZP
    ldx #ZP_LEN-1
:back
    lda ZBUF,x
    sta ZP_FIRST,x
    dex
    bpl :back
    ldx MAINS
    txs
    plp
    rts

    .assert .pc <= ROMGET, "LCENTER grew over ROMGET"
    .org ROMGET
    bit ROMON
    lda (SA),y
    .assert .pc == LCBACK, "LCBACK moved"
    bit LCON
    bit LCON
    rts

    .assert .pc <= ROMGETOD
    .org ROMGETOD
    bit ROMON
    lda (OD),y
    jmp LCBACK

    .org T_FIRST
    .assert .pc == T_HGR1
    romcall $F3E2         ; HGR: page 1, mixed, cleared
    .assert .pc == T_HGR2
    romcall $F3D8         ; HGR2
    .assert .pc == T_HPOSN
    romcall $F411
    .assert .pc == T_HPLOT0
    romcall $F457
    .assert .pc == T_HGLIN
    romcall $F53A
    .assert .pc == T_DRAW0
    romcall $F605
    .assert .pc == T_XDRAW0
    romcall $F661
    .assert .pc == T_LOG
    romcall $E941
    .assert .pc == T_SQR
    romcall $EE8D
    .assert .pc == T_EXP
    romcall $EF09
    .assert .pc == T_RND
    romcall $EFAE
    .assert .pc == T_COS
    romcall $EFEA
    .assert .pc == T_SIN
    romcall $EFF1
    .assert .pc == T_TAN
    romcall $F03A
    .assert .pc == T_ATN
    romcall $F09E
    .assert .pc == T_FOUT
    romcall $ED34
    .assert .pc <= STUBVARS, "the thunks run into the variables"
STUBEND:

/* the variables: the page after the code, in main RAM. The segment is not in the file (the linker script leaves it out) */
    .segment STUBDATA
ARGA:  .ds 1                ; the program's address, kept while the stacks change
ARGX:  .ds 1
MAINS: .ds 1                ; the caller's stack pointer
AUXS:  .ds 1                ; the runtime's, while the command line's hook is in the main world (cli.asm, CALLMAIN)
ZBUF:  .ds ZP_LEN           ; the zero page's copy, in transit
    .org DIRECT             ; (the command line's LIST range: core/romthunks.asm)
    .ds 4
