; Applesoft2's runtime: the names (the monitor's entries, the zero page, the tokens). Included first by runtime.asm.
;
; THE ZERO PAGE, as of step 8 (keep it up to date: a new byte is taken from "free" and moved here).
;   $00-$05            the ROM's, not ours (the USR jump is $0A-$0C: Level 2, keep); float reaches $01-$04 with an X offset
;   $06                NOCR (PRINT)
;   $0D                INTLO (float: INT)
;   $20-$4F            the monitor's (CH $24 is the cursor's column), DOS's CSW/KSW $36-$39: never touch
;   $50-$5D            ours: FRETOP STREND SA DA OD GN ARGN ARGP RC
;   $5E-$65            float: INDEX INDEX2 RES (RES is also MUL16's product, MULR)
;   $66                FREE
;   $67-$6E            the ROM's TXTTAB VARTAB ARYTAB STREND: DOS reads and writes them (Level 2). TXTTAB is read by LIST
;   $6F-$72            the ROM's FRETOP, FRESPC: not read by DOS (FREE if a step needs them)
;   $73-$76            the ROM's HIMEM ($73), CURLIN ($75): Level 2, keep
;   $77-$82            ours since step 8: ARRB FNB ACELL ACC AMUL AMK ADIM (see below)
;   $83                float: POWIDX
;   $84                FREE
;   $85                float: FORPNT (MOVVF only: unused; its high byte $86 is also GP's low one)
;   $86-$91            ours: GP DT NW ND GF ALN TOKF OFF (the collector, ALLOC, MID$...)
; $93-$98 (TEMP2, TEMP3) are reached through X or Y, not by name: they are not free
;   $92-$AD            float: SAVEXT TEMP2 TEMP3 DPNT EXPON DPFLG EXPSGN FAC FACS SGNFLG SHIFTIN ARG ARGS SGNCPR FACEXT OUTLEN
;   $AE                float's (the ROM's FACEXT neighbours: referenced in float.asm)
;   $AF-$B0            FREE (2 bytes)
;   $B1-$C8            the ROM's CHRGET, copied there (FIN reads its text through it), TXTPTR $B8/$B9
;   $C9-$CD            RNDSEED (RND's last value, 5 bytes, the ROM's place)
;   $CE-$D7            FREE (10 bytes; the ROM's HGR/graphics scratch: take them only when no graphics statement is written)
;   $D8,$DA/$DB,$DE    Level 2: ONERR flag, ERRLIN, ERRNUM (step 11)
;   $D9,$DC/$DD,$DF    FREE until step 11 (ONERR's ERRPOS, ERRSTK... the ROM keeps its own there)
;   $E0-$FF            ours, all of it: TYPE V0-V2 PTR DST DCLS INTB STRB HDR BASE TMP L ES CS OP PRI MSK SP0 LP TP VEC
; Shared by name, not by use: LIST works with LSTART = ACC, LEND = AMUL (the line range), LPT = SA (its pointer in the
; standard program) and QF = GF (the quote flag); MUL16's product is RES.

COUT   .equ $FDED          ; the monitor's, through CSW (what DOS hooks)
CURLIN .equ $75            ; the line running, as programs read it (Level 2)
NOCR   .equ $06            ; PRINT: a ';' ended it, no carriage return
LP     .equ $FA            ; the line running (its address in the fast form)
TP     .equ $FC            ; the statement pointer
VEC    .equ $FE            ; the handler a token dispatches to
TYPE   .equ $E0            ; the value just evaluated: 0 integer (V0/V1), 1 string (V0-V2), 3 real (the FAC)
V0     .equ $E1            ; integer low, or string length
V1     .equ $E2            ; integer high, or string address low
V2     .equ $E3            ; string address high
PTR    .equ $E4            ; a variable's address (VARADR)
DST    .equ $E6            ; the variable LET assigns
DCLS   .equ $E8            ; its marker: $EF integer, $F0 string
INTB   .equ $E9            ; the integer bank
STRB   .equ $EB            ; the string bank (length, address: 3 bytes a slot)
HDR    .equ $ED            ; the fast program's header
BASE   .equ $EF            ; where this EVAL's entries start in ESTK (a function's argument is an EVAL inside one)
TMP    .equ $F0

TXTTAB .equ $67            ; the standard program's start (the ROM's, DOS's): LIST reads it
ARRB   .equ $77            ; the arrays' cells: 2 bytes a slot, the address of its block (0 = not dimensioned yet)
FNB    .equ $79            ; the FN slots: 3 bytes a slot (body address, parameter's slot), 0 = not defined yet
ACELL  .equ $7B            ; the array being used: its cell,
ACC    .equ $7D            ; an accumulator, 16 bits (the element count, the offset; LIST's first line),
AMUL   .equ $7F            ; its multiplier (LIST's last line),
AMK    .equ $81            ; the array's marker ($F1-$F3: its class, so the element's size),
ADIM   .equ $82            ; and its number of subscripts

FRETOP .equ $50            ; the string heap's lowest block (it grows down from HIMEM)
STREND .equ $52            ; the end of the variable banks: the heap's floor
SA     .equ $54            ; a source / a block (strings)
DA     .equ $56            ; a destination / an owner
OD     .equ $58            ; a block's bytes
GN     .equ $5A            ; a block's length (the collector)
ARGN   .equ $5B            ; the second argument of LEFT$, RIGHT$, MID$
ARGP   .equ $5C            ; MID$'s length
RC     .equ $5D            ; the collector's roots, 2 bytes each
GP     .equ $86            ; the collector: the end of the block looked at,
DT     .equ $88            ; where the live ones end,
NW     .equ $8A            ; the new start of a block,
ND     .equ $8C            ; and its bytes
GF     .equ $8E            ; the block has an owner
ALN    .equ $8F            ; ALLOC's length
OFF    .equ $91            ; where a substring starts
TOKF   .equ $90            ; the function being read (LEFT$, RIGHT$, MID$)

HIMEM  .equ $9C00          ; the heap's top, for now; SBUF above it, 256 bytes: VAL's text, the collector's roots
SBUF   .equ $9C00
BANKS  .equ $8000          ; where the variable banks sit, for now (the spec puts them after the fast form)
EQ     .equ $D0            ; the '=' token
L      .equ $F2            ; an operand (the left one), 16 bits
ES     .equ $F4            ; the expression stack's top (an index in ESTK)
CS     .equ $F5            ; the control stack's top (an index in CSTK)
OP     .equ $F6            ; the operator being read
PRI    .equ $F7            ; its priority
MSK    .equ $F8            ; comparison bits; a sign
SP0    .equ $F9            ; the hardware stack as START found it: an error unwinds to it

RTMP   .equ $9D00          ; a real kept aside (5 bytes)
RV     .equ $9D05          ; the right operand of an integer operation, kept in case it turns into a real (2 bytes)
SUBB   .equ $9D10          ; the subscripts of the array element being found: 16 bits each, MAX_DIMS of them
DIMB   .equ $9D30          ; the dimensions DIM gives (the same layout)
MAX_DIMS .equ 16
ESTK   .equ $9E00          ; the expression stack: 8-byte entries (operator, priority, left type, left value: 2 or 5 bytes)
CSTK   .equ $9F00          ; the control stack: FOR and GOSUB frames, their tag last
CH     .equ $24            ; the cursor's column (the monitor's)
PROMPT .equ $33            ; the monitor's: the character GETLN prints before the line
RDKEY  .equ $FD0C          ; the monitor's: a key, waited for (with the cursor)
GETLN  .equ $FD6A          ; a line into the buffer at $0200 (the prompt character first): X = its length
GETLN1 .equ $FD6F          ; the same, no prompt
IBUF   .equ $0200          ; the monitor's input buffer: INPUT's line, GET's key
PROMPT_Q .equ $BF          ; '?'

; DATA/READ and INPUT's state, in the page of the scratch values (RTMP, SUBB, DIMB are before it)
RDTAB  .equ $9D50          ; READ: the next entry of the DATA table (2),
RDEND  .equ $9D52          ; the end of the DATA text being read (2),
RDPTR  .equ $9D54          ; where its next item starts (2),
RDMORE .equ $9D56          ; and 1 when an item remains in it
PEND   .equ $9D57          ; PARSEITEM: the end of the text it reads (2)
IFIRST .equ $9D59          ; its first character (INPUT: an empty number is ?REENTER)
IPTR   .equ $9D5A          ; INPUT: where the next item starts in the line (2),
IEND   .equ $9D5C          ; the end of the line (2),
INMORE .equ $9D5E          ; 1 when an item remains in it,
ISTART .equ $9D5F          ; where the statement starts, for ?REENTER (2),
IPROMPT .equ $9D61         ; 1 if it has a prompt string,
ILINES .equ $9D62          ; and the lines read so far
M_LIT  .equ $F5            ; a string literal in the fast form: length, bytes

TOK_GOTO  .equ $AB
TOK_GOSUB .equ $B0
TOK_TAB   .equ $C0
TOK_TO    .equ $C1
TOK_FN    .equ $C2
TOK_SPC   .equ $C3
TOK_THEN  .equ $C4
TOK_NOT   .equ $C6
TOK_STEP  .equ $C7
TOK_PLUS  .equ $C8
TOK_MINUS .equ $C9
TOK_AND   .equ $CD
TOK_OR    .equ $CE

OP_NEG    .equ $01         ; entries of the expression stack that are not a token: the prefix operators,
OP_NOT    .equ $02         ; a parenthesis, and $10 + the comparison bits (1 <, 2 =, 4 >)
OP_PAREN  .equ $03
TAG_FOR   .equ $81         ; a frame's tag: FOR on an integer (11 bytes: var, limit, step, TP, LP, tag),
TAG_FORR  .equ $82         ; FOR on a real (17: var 2, limit 5, step 5, TP, LP, tag) or GOSUB (5: TP, LP, tag)
TAG_GOSUB .equ $B0

T_INT     .equ 0           ; TYPE: an integer, a string, a real
T_STR     .equ 1
T_REAL    .equ 3
M_REAL    .equ $EE         ; a variable's marker in the fast form: real, integer, string
M_INT     .equ $EF
M_STR     .equ $F0
M_AREAL   .equ $F1         ; the arrays' markers: real, integer, string
M_AINT    .equ $F2
M_ASTR    .equ $F3
M_FN      .equ $F6         ; an FN's name
TOK_GT    .equ $CF         ; the comparison tokens: > = <
TOK_FIRSTFN .equ $D2       ; SGN, the first function
TOK_LEFT  .equ $E8         ; LEFT$ RIGHT$ MID$: the functions of more than one argument
TOK_RIGHT .equ $E9
TOK_MID   .equ $EA

OP_CMP       .equ $10      ; a comparison in ESTK: $10 + its bits
OP_CMP_FIRST .equ $11      ; the range of them
OP_CMP_END   .equ $18
CMP_LT    .equ 1           ; a comparison's answer: left below, equal, left above (also the operator's bits)
CMP_EQ    .equ 2
CMP_GT    .equ 4
ENTRY     .equ 8           ; an ESTK entry: its size,
ENT_TYPE  .equ 2           ; where the left operand's type is,
ENT_VAL   .equ 3           ; and its value (a string: length, address)
ESTK_FULL .equ 248         ; the last entry that fits is at 240

D_ADDR    .equ 1           ; a string descriptor: the length at 0, the address from 1
BLOCK_HEAD     .equ 3      ; a heap block: owner (2), length, then the bytes
BLOCK_OVERHEAD .equ 4      ; and the length again after them
B_OWNER   .equ 0
B_LEN     .equ 2
STR_MAX   .equ 255         ; a string's longest, MID$'s default length
Y_WRAP    .equ $FF         ; Y after a count down past 0
CHR_LEN   .equ 1           ; CHR$'s string
FIRST_CHAR .equ 1          ; MID$'s first position

; Names for what another one holds (defined after it: a forward name would make the code absolute)
LSTART .equ ACC            ; LIST: the first line, the last
LEND   .equ AMUL
LPT    .equ SA             ; LIST: the line being printed, in the standard program
QF     .equ GF             ; LIST: inside quotes
