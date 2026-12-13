/*
 * Applesoft2's command line (docs/apple2/APPLESOFT2.md, stage 4 step 2): the `]` prompt ASOFT2.SYSTEM jumps to once the
 * runtime is installed. Main RAM, the ROM mapped, ProDOS through the MLI; the runtime is entered through the stub.
 *
 *   LOAD "path"     loads a fast-form file (bas2tok --fast: ProDOS type $06, aux type = its load address)
 *   BLOAD "path"[,A addr]  a binary file (ProDOS type $06) at its own address, or at addr ($hex or decimal)
 *   BRUN "path"[,A addr]   the same, then JSR to it
 *   RUN ["path"]    runs the program: loaded from the path, or the one LOAD (or an earlier RUN) left
 *   LIST [n[-|,][m]] the lines of the loaded program, listed back from the fast form (the lister, main RAM, through the runtime)
 *   PR# slot        the output goes to the card in that slot (0: the screen)
 *   CATALOG [path]  the names in a directory (the prefix by default; a directory ends with /)
 *   PREFIX [path]   shows, or sets, the prefix
 *   HELP            the list
 *   QUIT            back to ProDOS
 *
 * It sits at CMDLINE ($AA00, above what a program can take, packed under the lister, the buffers and the stub): the system file's own place, $2000, is
 * the hi-res page 1 and the first `HGR` would wipe it. The CLI segment of asoft2.asm.
 */

/* what is not in the file, packed down from the stub (STUB, $BD00): the path's page, ProDOS' buffer, the directory's block, then the lister, then this */
PATHBUF    .equ STUB-$100     ; a pathname, its length first (a page of its own: the last before the stub)
IOBUF      .equ PATHBUF-$400  ; ProDOS' buffer for the open file: 1K, on a page boundary ($B800)
DIRBUF     .equ IOBUF-$200    ; one directory block, 512 bytes
PATHMAX    .equ 64
MLI        .equ $BF00
LIMIT      .equ $8000         ; a program ends below the variable banks
FIRSTADDR  .equ $0801         ; and starts above the standard program's start
BINFIRST   .equ $0300         ; BLOAD: above the zero page, the stack and the input line
MAGIC0     .equ $A2           ; a fast form's first bytes (tools/applesoft-compiler.ts MAGIC)
MAGIC1     .equ $01
FT_BIN     .equ $06           ; the file type of a program
SLOT_MAX   .equ 7
DIGIT_0    .equ '0'
RADIX      .equ 10
STORAGE_DIR .equ $D0          ; a subdirectory's entry, storage type in the high nibble
NAME_LEN   .equ $0F
TYPE_MASK  .equ $F0
ENTRY_SIZE .equ $27
ENTRIES    .equ 13            ; a directory block holds 13 entries (its header, in the first block, is the first)
FIRST_ENTRY .equ 4            ; after the block's two links
EOF_ERROR  .equ $4C
ERR_BADPATH .equ $40
ERR_NOPATH .equ $44
ERR_NODIR  .equ $45
ERR_NOFILE .equ $46
CR         .equ $0D
SPACE      .equ $20
QUOTE      .equ $22
COMMA      .equ ','
DOLLAR     .equ '$'
HEX_DIGITS .equ 6             ; A-F
HEX_A      .equ 10
NIBBLE_BITS .equ 4
HIGHBIT    .equ $80
LOWER_A    .equ 'a'
LOWER_Z    .equ 'z'
CASE_MASK  .equ $5F           ; lower case to upper
ASCII_MASK .equ $7F
PROMPT_CH  .equ $DD           ; ']'
PROMPT     .equ $33           ; the monitor's prompt character
CH         .equ $24           ; the cursor's column
IBUF       .equ $0200
GETLN      .equ $FD6A
COUT       .equ $FDED
CROUT      .equ $FD8E
PRBYTE     .equ $FDDA
SETTXT     .equ $FB39         ; text mode, the whole window
HOME       .equ $FC58         ; clears the window, the cursor at its top left
PTR        .equ $06           ; free in the main zero page: a string, a directory entry
VEC        .equ $08           ; the command's handler
LS         .equ $0A           ; where the arguments start in IBUF
ROMRD      .equ $C082
OUTPORT    .equ $FE95         ; PR#: A = the slot
/* the MLI's calls */
QUIT       .equ $65
GET_FILE_INFO .equ $C4
SET_PREFIX .equ $C6
GET_PREFIX .equ $C7
OPEN       .equ $C8
READ       .equ $CA
CLOSE      .equ $CC

.macro callmli call, parms
    jsr MLI
    .db call
    .dw parms
.end

.macro say msg
    lda #<msg
    ldx #>msg
    jsr PRINT
.end

START:
    cld
    ldx #$FF
    txs
    bit ROMRD
    jsr HOME            ; a clean screen under the banner
    say MSGBANNER
LOOP:
    lda #PROMPT_CH
    sta PROMPT
    jsr GETLN
    /* upper case, the high bit off: the line ends with CR */
    ldx #0
:norm
    lda IBUF,x
    and #ASCII_MASK
    cmp #LOWER_A
    bcc :keep
    cmp #LOWER_Z+1
    bcs :keep
    and #CASE_MASK
:keep
    sta IBUF,x
    inx
    cmp #CR
    bne :norm
    ldx #0
:blank
    lda IBUF,x
    cmp #SPACE
    bne :word
    inx
    bra :blank
:word
    cmp #CR
    beq LOOP
    /* the command: each name of the table against the line, ended by a space, a quote or the end */
    lda #<COMMANDS
    sta PTR
    lda #>COMMANDS
    sta PTR+1
    stx LS
:next
    lda (PTR)
    beq :unknown
    ldx LS
    ldy #0
:cmp
    lda (PTR),y
    beq :named
    cmp IBUF,x
    bne :skip
    inx
    iny
    bra :cmp
:named
    lda IBUF,x
    cmp #CR
    beq :hit
    cmp #SPACE
    beq :hit
    cmp #QUOTE
    beq :hit
    dey                 ; a name ending with # (PR#) takes its argument right after
    lda (PTR),y
    iny
    cmp #'#'
    beq :hit
:skip
    ldy #0              ; to this entry's end: the name, its 0, then the handler's 2 bytes
:end
    lda (PTR),y
    iny
    cmp #0
    bne :end
    iny
    iny
    tya
    clc
    adc PTR
    sta PTR
    bcc :next
    inc PTR+1
    bra :next
:hit
    stx LS
    iny                 ; past the name's 0
    lda (PTR),y
    sta VEC
    iny
    lda (PTR),y
    sta VEC+1
    jsr :call
    jmp LOOP
:call
    jmp (VEC)
:unknown
    say MSGSYNTAX
    jmp LOOP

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

/* the argument of a command (after LS) as a pathname in PATHBUF, its length first: A = the length (0: none) */
GETPATH:
    ldx LS
:space
    lda IBUF,x
    cmp #SPACE
    bne :quote
    inx
    bra :space
:quote
    cmp #QUOTE
    bne :start
    inx
:start
    ldy #0
:copy
    lda IBUF,x
    cmp #CR
    beq :done
    cmp #QUOTE
    beq :done
    cmp #COMMA          ; (a pathname has none: BLOAD's ,A follows)
    beq :done
    cpy #PATHMAX
    bcs :done
    iny
    sta PATHBUF,y
    inx
    bra :copy
:done
    stx AFTER
:trim
    cpy #0
    beq :end
    lda PATHBUF,y
    cmp #SPACE
    bne :end
    dey
    bra :trim
:end
    sty PATHBUF
    tya
    rts

/* A = a ProDOS error: its message, or its code */
FAIL:
    cmp #ERR_BADPATH
    bne :nopath
    say MSGBADPATH
    rts
:nopath
    cmp #ERR_NOPATH
    beq :notfound
    cmp #ERR_NODIR
    bne :nofile
:notfound
    say MSGNOPATH
    rts
:nofile
    cmp #ERR_NOFILE
    bne :code
    say MSGNOFILE
    rts
:code
    pha
    say MSGERROR
    pla
    jsr PRBYTE
    jmp CROUT

HELP:
    say MSGHELP
    rts

QUITCMD:
    callmli QUIT, QUITPARMS
    brk                     ; (QUIT does not return)

/* LOAD "path": a fast-form program into memory, at its own address (the one RUN and LIST use after it) */
LOAD:
    jsr GETPATH
    bne :named
    say MSGSYNTAX
    rts
:named
    stz LOADED          ; (what was there is gone, even if this fails)
    stz ADDRSET
    stz BINMODE
    lda #>FIRSTADDR
    sta LOWPAGE
    lda #<LIMIT
    sta LIMITW
    lda #>LIMIT
    sta LIMITW+1
    lda #FT_BIN
    jsr LOADFILE
    bcs :out
    lda DEST            ; the program's address, for RUN and LIST
    sta LOADAT
    lda DEST+1
    sta LOADAT+1
    ldy #0
    lda (PTR),y
    cmp #MAGIC0
    bne :notprog
    iny
    lda (PTR),y
    cmp #MAGIC1
    bne :notprog
    inc LOADED
:out
    rts
:notprog
    say MSGNOTPROG
    rts

/* BLOAD "path"[,A addr]: a binary file into memory, at its own address or at addr (DEST); C set if it failed */
BLOAD:
    jsr GETPATH
    bne :named
    say MSGSYNTAX
    sec
    rts
:named
    jsr GETADDR
    bcs :out
    lda #1
    sta BINMODE
    lda #>BINFIRST
    sta LOWPAGE
    stz LIMITW          ; up to the command line
    lda #>CMDLINE
    sta LIMITW+1
    lda #FT_BIN
    jmp LOADFILE
:out
    rts

/* BRUN "path"[,A addr]: BLOAD, then a JSR to where it went; what returns finds the ROM mapped again */
BRUN:
    jsr BLOAD
    bcs :out
    jsr :call
    bit ROMRD
:out
    rts
:call
    jmp (DEST)

/* The ,A addr after a path (X from GETPATH: AFTER): ADDRSET and USERADDR; C set (after the message) if it is not that */
GETADDR:
    stz ADDRSET
    ldx AFTER
    lda IBUF,x
    cmp #QUOTE
    bne :tail
    inx
:tail
    jsr SPACES
    lda IBUF,x
    cmp #CR
    beq :ok             ; none
    cmp #COMMA
    bne :bad
    inx
    jsr SPACES
    lda IBUF,x
    cmp #'A'
    bne :bad
    inx
    jsr SPACES
    lda IBUF,x
    cmp #'='
    bne :value
    inx
    jsr SPACES
:value
    jsr ADDRNUM
    bcc :bad
    jsr SPACES
    lda IBUF,x
    cmp #CR
    bne :bad
    lda NUM
    sta USERADDR
    lda NUM+1
    sta USERADDR+1
    lda #1
    sta ADDRSET
:ok
    clc
    rts
:bad
    say MSGSYNTAX
    sec
    rts

/* X = in IBUF: $hex or decimal into NUM, C set; C clear if there is none */
ADDRNUM:
    lda IBUF,x
    cmp #DOLLAR
    beq :hex
    jmp NUMBER
:hex
    inx
    stz NUM
    stz NUM+1
    stz DIGITS          ; the digits seen
:digit
    lda IBUF,x
    sec
    sbc #DIGIT_0
    cmp #RADIX
    bcc :got
    sbc #'A'-DIGIT_0    ; (C is set)
    bcc :end
    cmp #HEX_DIGITS
    bcs :end
    clc
    adc #HEX_A
:got
    pha
    ldy #NIBBLE_BITS
:shift
    asl NUM
    rol NUM+1
    dey
    bne :shift
    pla
    ora NUM
    sta NUM
    inc DIGITS
    inx
    bra :digit
:end
    lda DIGITS
    beq :none
    sec
    rts
:none
    clc
    rts

/* RUN ["path"]: the program (loaded now from the path, else the one LOAD left) through the runtime */
RUN:
    jsr GETPATH
    beq :loaded
    jsr LOAD
    lda LOADED
    bne :run
    rts                 ; (LOAD said why)
:loaded
    lda LOADED
    bne :run
    say MSGNOPROG
    rts
:run
    stz DIRECT          ; a run, not a LIST
    lda LOADAT
    ldx LOADAT+1
    jsr STUB
    jsr SETTXT          ; a program may leave the hi-res on
    lda CH
    beq :out
    jsr CROUT
:out
    rts

/* The file named in PATHBUF, of the type in A, read at its own load address (or USERADDR if ADDRSET) between LOWPAGE and
   LIMITW: C clear, PTR = DEST = its first byte; or the message is printed and C is set */
LOADFILE:
    sta WANTTYPE
    callmli GET_FILE_INFO, INFOPARMS
    bcc :info
    jmp :fail
:info
    lda INFOPARMS+4
    cmp WANTTYPE
    beq :isbin
    jmp :notprog
:isbin
    lda ADDRSET
    bne :given
    lda INFOPARMS+5     ; its own address: the aux type
    sta DEST
    lda INFOPARMS+6
    sta DEST+1
    bra :placed
:given
    lda USERADDR
    sta DEST
    lda USERADDR+1
    sta DEST+1
:placed
    lda DEST
    sta READPARMS+2
    lda DEST+1
    sta READPARMS+3
    cmp LOWPAGE
    bcc :far
    cmp LIMITW+1
    bcc :inrange
:far
    jmp :badaddr
:inrange
    sec                 ; what the file may take: up to LIMIT
    lda LIMITW
    sbc DEST
    sta READPARMS+4
    lda LIMITW+1
    sbc DEST+1
    sta READPARMS+5
    callmli OPEN, OPENPARMS
    bcc :opened
    jmp :fail
:opened
    lda OPENPARMS+5
    sta READPARMS+1
    sta CLOSEPARMS+1
    callmli READ, READPARMS
    stz READERR
    bcc :read
    sta READERR
:read
    callmli CLOSE, CLOSEPARMS
    lda READERR
    cmp #EOF_ERROR
    beq :loaded         ; nothing left to read
    cmp #0
    bne :failed
    /* ProDOS reports a short read with no error: the end of the file is in what fits when fewer bytes came than asked */
    lda READPARMS+7
    cmp READPARMS+5
    bcc :loaded
    bne :toobig
    lda READPARMS+6
    cmp READPARMS+4
    bcc :loaded
    jmp :toobig         ; the whole request came back: the file goes on
:failed
    jmp :fail
:loaded
    lda DEST
    sta PTR
    lda DEST+1
    sta PTR+1
    clc
    rts
:fail
    jsr FAIL
    sec
    rts
:notprog
    lda BINMODE
    bne :notbin
    say MSGNOTPROG
    sec
    rts
:notbin
    say MSGNOTBIN
    sec
    rts
:badaddr
    say MSGBADADDR
    sec
    rts
:toobig
    say MSGTOOBIG
    sec
    rts

/* LIST [first][-|,][last]: the loaded program's lines (the runtime's LIST, through the stub, with the range in DIRECT) */
LIST:
    lda LOADED
    bne :loaded
    say MSGNOPROG
    rts
:loaded
    ldx LS
    stz DIRECT+1        ; from the first line, to the last one
    stz DIRECT+2
    lda #$FF
    sta DIRECT+3
    sta DIRECT+4
    jsr NUMBER          ; a number alone is that line
    bcc :nofirst
    jsr :first
    jsr SPACES
    lda IBUF,x
    cmp #'-'
    beq :range
    cmp #','
    beq :range
    jmp :go
:nofirst
    lda IBUF,x
    cmp #'-'
    beq :range
    cmp #','
    beq :range
    jmp :go
:first
    lda NUM
    sta DIRECT+1
    sta DIRECT+3
    lda NUM+1
    sta DIRECT+2
    sta DIRECT+4
    rts
:range
    inx                 ; to the end, or to the number that follows
    lda #$FF
    sta DIRECT+3
    sta DIRECT+4
    jsr NUMBER
    bcc :go
    lda NUM
    sta DIRECT+3
    lda NUM+1
    sta DIRECT+4
:go
    jsr SPACES
    lda IBUF,x
    cmp #CR
    beq :list
    say MSGSYNTAX       ; (something else after the range)
    rts
:list
    lda #1
    sta DIRECT
    lda LOADAT
    ldx LOADAT+1
    jsr STUB
    stz DIRECT
    jsr SETTXT
    rts

/* X = in IBUF: skips the spaces */
SPACES:
    lda IBUF,x
    cmp #SPACE
    bne :done
    inx
    bra SPACES
:done
    rts

/* X = in IBUF: a decimal number (spaces first) into NUM, C set; C clear and X where it was if there is none. A line number
   above LINE_MAX is a syntax error: the lister would print it as it is (a 16 bits one), but no line has it. */
NUMBER:
    jsr SPACES
    lda IBUF,x
    cmp #DIGIT_0
    bcc :none
    cmp #DIGIT_0+RADIX
    bcs :none
    stz NUM
    stz NUM+1
:digit
    lda IBUF,x
    sec
    sbc #DIGIT_0
    cmp #RADIX
    bcs :end
    pha
    /* NUM * 10 + digit: (NUM*4 + NUM)*2 */
    lda NUM+1
    sta TEN+1
    lda NUM
    sta TEN
    asl NUM
    rol NUM+1
    asl NUM
    rol NUM+1
    clc
    lda NUM
    adc TEN
    sta NUM
    lda NUM+1
    adc TEN+1
    sta NUM+1
    asl NUM
    rol NUM+1
    pla
    clc
    adc NUM
    sta NUM
    bcc :next
    inc NUM+1
:next
    inx
    bra :digit
:end
    sec
    rts
:none
    clc
    rts

/* PR# slot: the output to the card in that slot (0 is the screen) */
PRNUM:
    ldx LS
:space
    lda IBUF,x
    cmp #SPACE
    bne :digits
    inx
    bra :space
:digits
    lda IBUF,x
    sec
    sbc #DIGIT_0
    cmp #SLOT_MAX+1
    bcs :bad            ; one digit, 0 to 7, and nothing after it
    pha
    inx
    lda IBUF,x
    cmp #CR
    beq :ok
    cmp #SPACE
    beq :ok
    pla
:bad
    say MSGSYNTAX
    rts
:ok
    pla
    jmp OUTPORT

/* PREFIX [path] */
PREFIX:
    jsr GETPATH
    beq :show
    callmli SET_PREFIX, PATHPARMS
    bcc :ok
    jmp FAIL
:ok
    rts
:show
    callmli GET_PREFIX, PREFIXPARMS
    bcc :got
    jmp FAIL
:got
    ldy #0
:char
    cpy PATHBUF
    beq :end
    iny
    lda PATHBUF,y
    ora #HIGHBIT
    jsr COUT
    bra :char
:end
    jmp CROUT

/* CATALOG [path]: the names in a directory file, a block (512 bytes) at a time */
CATALOG:
    jsr GETPATH
    bne :open
    callmli GET_PREFIX, PREFIXPARMS
    bcc :prefix
    jmp FAIL
:prefix
    ldy PATHBUF         ; the prefix ends with a /, which a path to open does not
    beq :open
    lda PATHBUF,y
    cmp #'/'
    bne :open
    dec PATHBUF
:open
    callmli OPEN, OPENPARMS
    bcc :opened
    jmp FAIL
:opened
    lda OPENPARMS+5
    sta CLOSEPARMS+1
    sta DIRPARMS+1
    lda #1
    sta HEADER
:block
    callmli READ, DIRPARMS
    bcs :done
    lda DIRPARMS+6
    ora DIRPARMS+7
    beq :done
    lda #<(DIRBUF+FIRST_ENTRY)
    sta PTR
    lda #>(DIRBUF+FIRST_ENTRY)
    sta PTR+1
    ldx #ENTRIES
:entry
    lda HEADER          ; the first entry of the first block is the directory's own header
    beq :used
    stz HEADER
    bra :step
:used
    lda (PTR)
    and #TYPE_MASK
    beq :step           ; deleted
    lda (PTR)
    and #NAME_LEN
    sta NAMELEN
    ldy #1
:name
    cpy NAMELEN
    beq :last
    bcs :named
:last
    lda (PTR),y
    ora #HIGHBIT
    jsr COUT
    iny
    bra :name
:named
    lda (PTR)
    and #TYPE_MASK
    cmp #STORAGE_DIR
    bne :eol
    lda #'/'+HIGHBIT
    jsr COUT
:eol
    jsr CROUT
:step
    clc
    lda PTR
    adc #ENTRY_SIZE
    sta PTR
    bcc :more
    inc PTR+1
:more
    dex
    bne :entry
    bra :block
:done
    callmli CLOSE, CLOSEPARMS
    rts

COMMANDS:
    .db "RUN", 0
    .dw RUN
    .db "LOAD", 0
    .dw LOAD
    .db "LIST", 0
    .dw LIST
    .db "BLOAD", 0
    .dw BLOAD
    .db "BRUN", 0
    .dw BRUN
    .db "PR#", 0
    .dw PRNUM
    .db "CATALOG", 0
    .dw CATALOG
    .db "CAT", 0
    .dw CATALOG
    .db "PREFIX", 0
    .dw PREFIX
    .db "HELP", 0
    .dw HELP
    .db "QUIT", 0
    .dw QUITCMD
    .db 0

MSGBANNER:  .db "APPLESOFT2", CR, "HELP FOR THE COMMANDS", CR, 0
MSGHELP:    .db "LOAD ", QUOTE, "PATH", QUOTE, CR, "RUN [", QUOTE, "PATH", QUOTE, "]", CR, "LIST [FIRST-LAST]", CR, "BLOAD ", QUOTE, "PATH", QUOTE, "[,A ADDR]", CR, "BRUN ", QUOTE, "PATH", QUOTE, "[,A ADDR]", CR, "PR# SLOT", CR, "CATALOG [PATH]", CR, "PREFIX [PATH]", CR, "HELP", CR, "QUIT", CR, 0
MSGSYNTAX:  .db "?SYNTAX ERROR", CR, 0
MSGBADPATH: .db "BAD PATHNAME", CR, 0
MSGNOPATH:  .db "PATH NOT FOUND", CR, 0
MSGNOFILE:  .db "FILE NOT FOUND", CR, 0
MSGERROR:   .db "ERROR $", 0
MSGNOPROG:  .db "NO PROGRAM", CR, 0
MSGNOTPROG: .db "NOT AN APPLESOFT2 PROGRAM", CR, 0
MSGNOTBIN:  .db "NOT A BINARY FILE", CR, 0
MSGBADADDR: .db "LOADS OUTSIDE $0801-$7FFF", CR, 0
MSGTOOBIG:  .db "PROGRAM TOO BIG", CR, 0

QUITPARMS:
    .db 4, 0
    .dw 0
    .db 0
    .dw 0
/* the MLI's parameter blocks (their counts first) */
INFOPARMS:  .db 10
            .dw PATHBUF
            .ds 15
OPENPARMS:  .db 3
            .dw PATHBUF, IOBUF
            .db 0                   ; the reference number
READPARMS:  .db 4, 0
            .dw 0, 0, 0             ; the buffer, the request, what was read
DIRPARMS:   .db 4, 0
            .dw DIRBUF, $200, 0
CLOSEPARMS: .db 1, 0
PATHPARMS:  .db 1
            .dw PATHBUF
PREFIXPARMS: .db 1
            .dw PATHBUF
LOADAT:     .dw 0                   ; the program's address (LOAD)
DEST:       .dw 0                   ; where the last file went (LOAD, BLOAD)
USERADDR:   .dw 0                   ; the ,A addr
ADDRSET:    .db 0
BINMODE:    .db 0                   ; BLOAD's messages
LOWPAGE:    .db 0                   ; the first page a file may take
DIGITS:     .db 0                   ; hex digits read
LIMITW:     .dw 0                   ; and the end of what it may take
AFTER:      .db 0                   ; where GETPATH stopped in IBUF
READERR:    .db 0
HEADER:     .db 0
WANTTYPE:   .db 0
LOADED:     .db 0                   ; a program is loaded (at LOADAT)
NUM:        .dw 0                   ; a number read from the line
TEN:        .dw 0
QUOTED:     .db 0
NAMELEN:    .db 0
CLIEND:
    .assert CLIEND <= LISTER, "the command line runs into the lister"
