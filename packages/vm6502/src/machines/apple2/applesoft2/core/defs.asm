; Applesoft2's runtime: the names (the monitor's entries, the zero page, the tokens). Included first by runtime.asm.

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
ESTK   .equ $9E00          ; the expression stack: 8-byte entries (operator, priority, left type, left value: 2 or 5 bytes)
CSTK   .equ $9F00          ; the control stack: FOR and GOSUB frames, their tag last
CH     .equ $24            ; the cursor's column (the monitor's)

TOK_GOTO  .equ $AB
TOK_GOSUB .equ $B0
TOK_TAB   .equ $C0
TOK_TO    .equ $C1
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
