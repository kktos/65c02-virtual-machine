/*
 * ASOFT2.SYSTEM, step 1 of stage 4 (docs/apple2/APPLESOFT2.md): a ProDOS system program (file type $FF, loaded at $2000)
 * that installs Applesoft2's runtime and its stub, then gives the command line (RUN, CATALOG, PREFIX, QUIT).
 *
 *   - the machine: an enhanced //e or a //c, with the aux 64K
 *   - the stub (the STUB segment) goes to STUB, just under ProDOS' global page: the pages are checked free in the
 *     BITMAP, then marked taken
 *   - the runtime (the RUNTIME segment) goes to the AUX language card, bank 1 at $D000, with the monitor's ROM copied
 *     under it ($F800-$FFFF): ProDOS keeps its kernel, interrupt handlers and drivers in the whole main card
 *   - the aux zero page gets what the runtime reads and no ProDOS start leaves there: the ROM's CHRGET and its seed
 *     (BASIC.SYSTEM's cold start does it for the ROM's Applesoft), TXTTAB
 *
 * Then it moves the lister (the LISTER segment, lister/lister.asm: LIST, which the runtime's card has no room for) to LISTER and
 * the command line (the CLI segment, cli/cli.asm) to CMDLINE, and jumps to it.
 *
 * The loader is the LOADER segment. Build: `tsasm asoft2.yaml`: asoft2.asm assembles every part in its segment, asoft2.linker.asm
 * writes the file (this one first, then the images, each on a page boundary) and their addresses in t_* below.
 */
MLI        .equ $BF00         ; ProDOS' entry
QUIT       .equ $65           ; its call number
BITMAP     .equ $BF58         ; the system bit map: a bit a page, page 0 the high bit of the first byte
COUT       .equ $FDED
IDMODEL    .equ $FBB3         ; the ROM's identity: $06 on a //e and a //c
IDMODEL_E  .equ $06
IDLEVEL    .equ $FBC0         ; $E0 an enhanced //e, $00 a //c
IDLEVEL_EE .equ $E0
IDLEVEL_C  .equ $00
ROMRD_RAMWR .equ $C081        ; the ROM read, the card written (read twice)
ROMRD      .equ $C082         ; the ROM read, the card protected
CR   .equ $0D
HIGHBIT    .equ $80
CHRGET     .equ $B1           ; the ROM's character reader, copied in the zero page,
CHRGET_END .equ $CD           ; and the random seed after it ($C9-$CD)
TXTTAB     .equ $67           ; the standard program's start
PROGSTART  .equ $0801
PROBE      .equ $FC           ; a zero page byte for the aux test
PTR        .equ $FE           ; the message being printed
PROBE_MAIN .equ $A5
PROBE_AUX  .equ $5A
STUBBYTE   .equ BITMAP+(STUB>>11)                  ; the BITMAP byte of the stub's first page
STUBBIT    .equ (STUB>>8)&7                         ; and the first page's bit in it (from the high end)
STUBMASK   .equ ((($FF00>>STUBPAGES)&$FF)>>STUBBIT)  ; the bits of the stub's pages
    .assert STUBBIT+STUBPAGES <= 8, "the stub's pages cross a BITMAP byte"
STUBCODELEN .equ $100         ; the stub's code: one page (the next one holds its variables)
    .assert stub::STUBEND-STUB <= STUBCODELEN, "the stub is one page of code"
MONITOR    .equ $F800         ; the ROM's monitor, copied under the runtime
MONITORPAGES .equ ($10000-MONITOR)>>8
RUNTIMEPAGES .equ (runtime::RUNTIMEEND-LC_ORG+255)>>8   ; (the installer copies whole pages)

CLIPAGES   .equ (cli::CLIEND-CMDLINE+255)>>8
LISTERPAGES .equ (lister::LISTEREND-LISTER+255)>>8

/* whole pages to `dst`, from the page in A (main RAM or ROM); to the aux card when ALTZP is on */
.macro copypages dst, pages
    sta :read+2
    lda #>dst
    sta :write+2
    ldx #pages
:page
    ldy #0
:read
    lda $FF00,y
:write
    sta dst,y
    iny
    bne :read
    inc :read+2
    inc :write+2
    dex
    bne :page
.end

SYSTEM:
    cld
    bit ROMRD
    lda #<MSGHELLO
    ldx #>MSGHELLO
    jsr PRINT
    /* the machine */
    lda IDMODEL
    cmp #IDMODEL_E
    bne :wrong
    lda IDLEVEL
    cmp #IDLEVEL_EE
    beq :aux
    cmp #IDLEVEL_C
    bne :wrong
:aux
    lda PROBE
    tax
    lda #PROBE_MAIN
    sta PROBE
    sta SETALTZP
    lda #PROBE_AUX
    sta PROBE
    sta CLRALTZP
    lda PROBE
    stx PROBE
    cmp #PROBE_MAIN         ; still the main one: the write went to the aux page, which exists
    beq :stub
:wrong
    lda #<MSGMACHINE
    ldx #>MSGMACHINE
    jmp FAIL
    /* the stub's pages */
:stub
    lda STUBBYTE
    and #STUBMASK
    beq :free
    lda #<MSGBUSY
    ldx #>MSGBUSY
    jmp FAIL
:free
    lda STUBBYTE
    ora #STUBMASK
    sta STUBBYTE
    lda t_stub+1
    copypages STUB, STUBCODELEN>>8
    /* the runtime and the monitor, in the aux card */
    php
    sei
    sta SETALTZP
    bit ROMRD_RAMWR
    bit ROMRD_RAMWR
    lda #>MONITOR
    copypages MONITOR, MONITORPAGES
    bit LCON
    bit LCON
    lda t_runtime+1
    copypages LC_ORG, RUNTIMEPAGES
    /* the aux zero page */
    ldx #CHRGET_END-CHRGET
:zp
    lda CHRGETIMG,x
    sta CHRGET,x
    dex
    bpl :zp
    lda #<PROGSTART
    sta TXTTAB
    lda #>PROGSTART
    sta TXTTAB+1
    /* the card as it was written? (a card absent or write protected reads back what is not ours) */
    ldx #1
    lda t_runtime+1
    sta :first+2
    clc
    adc #RUNTIMEPAGES-1
    sta :last+2
    lda LC_ORG
:first
    cmp $FF00               ; (the operand is the image's first byte, set above)
    bne :checked
    lda LC_ORG+RUNTIMEPAGES*256-1
:last
    cmp $FFFF               ; and its last
    bne :checked
    dex
:checked
    bit ROMRD
    sta CLRALTZP
    plp
    txa
    beq :done
    lda #<MSGCARD
    ldx #>MSGCARD
    jmp FAIL
:done
    lda #<MSGDONE
    ldx #>MSGDONE
    jsr PRINT
    /* the command line, moved out of the way: $2000 is the hi-res page 1 */
    lda t_lister+1
    copypages LISTER, LISTERPAGES
    lda t_cli+1
    copypages CMDLINE, CLIPAGES
    jmp CMDLINE

/* A/X = a message: shown, then back to ProDOS */
FAIL:
    jsr PRINT
EXIT:
    jsr MLI
    .db QUIT
    .dw QUITPARMS
    brk                     ; (QUIT does not return)

/* A/X = a message, ended by 0, printed through COUT */
PRINT:
    sta PTR
    stx PTR+1
    ldy #0
:char
    lda (PTR),y
    beq :end
    ora #HIGHBIT
    jsr COUT
    iny
    bne :char
:end
    rts

QUITPARMS:
    .db 4, 0                ; 4 parameters, the quit type 0
    .dw 0
    .db 0
    .dw 0

MSGHELLO:   .db "ASOFT2.SYSTEM", CR, 0
MSGDONE:    .db "RUNTIME INSTALLED", CR, 0
MSGMACHINE: .db "NEEDS AN ENHANCED //E OR //C, 128K", CR, 0
MSGBUSY:    .db "NO ROOM UNDER PRODOS", CR, 0
MSGCARD:    .db "THE AUX LANGUAGE CARD IS NOT THERE", CR, 0

/* the ROM's CHRGET in the zero page ($B1-$C8, TXTPTR inside it) and the random seed after it */
CHRGETIMG:
    .db $E6, $B8, $D0, $02, $E6, $B9, $AD, $00, $08, $C9, $3A, $B0, $0A, $C9, $20, $F0
    .db $EF, $38, $E9, $30, $38, $E9, $D0, $60
    .db $80, $4F, $C7, $52, $00
    .assert .pc-CHRGETIMG == CHRGET_END-CHRGET+1, "the CHRGET image's length"

/*
 * Where the images are in the file, once it is loaded: the linker script writes each one's address here (the images are
 * aligned on a page, only the high byte is read). The loader's own size and the images' lengths are the assembler's.
 */
t_stub:     .dw 0
t_runtime:  .dw 0
t_cli:      .dw 0
t_lister:   .dw 0
