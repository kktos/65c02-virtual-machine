; Applesoft2's runtime: the names (the monitor's entries, the zero page, the tokens). Included first by runtime.asm.

COUT   .equ $FDED          ; the monitor's, through CSW (what DOS hooks)
CURLIN .equ $75            ; the line running, as programs read it (Level 2)
NOCR   .equ $06            ; PRINT: a ';' ended it, no carriage return
LP     .equ $FA            ; the line running (its address in the fast form)
TP     .equ $FC            ; the statement pointer
VEC    .equ $FE            ; the handler a token dispatches to
TYPE   .equ $E0            ; the value just evaluated: 0 integer, 1 string
V0     .equ $E1            ; integer low, or string length
V1     .equ $E2            ; integer high, or string address low
V2     .equ $E3            ; string address high
PTR    .equ $E4            ; a variable's address (VARADR)
DST    .equ $E6            ; the variable LET assigns
DCLS   .equ $E8            ; its marker: $EF integer, $F0 string
INTB   .equ $E9            ; the integer bank
STRB   .equ $EB            ; the string bank (length, address: 3 bytes a slot)
HDR    .equ $ED            ; the fast program's header
TMP    .equ $F0

BANKS  .equ $8000          ; where the variable banks sit, for now (the spec puts them after the fast form)
EQ     .equ $D0            ; the '=' token
