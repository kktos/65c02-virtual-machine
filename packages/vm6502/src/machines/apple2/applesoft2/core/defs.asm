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
