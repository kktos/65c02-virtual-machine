; The stub in main RAM (stub/stub.asm, built apart: tsasm stub/stub.yaml) and its entries. The runtime sits in the
; language card (bank 1, from LC_ORG), where the ROM is not mapped: a ROM routine is reached through a thunk that maps the
; ROM, calls it, and maps the card back. A, X, Y and the carry go through both ways (only N, V, Z are lost).
; The thunks' order here is the stub's (it asserts the addresses).
.once
STUB      .equ $BE00       ; the stub: LCENTER first (high in main RAM: this constant, stub.yaml's start and the tests' STUB move it)
LC_ORG    .equ $D000       ; the runtime's origin (START)
LC_END    .equ $F800       ; the monitor's copy takes $F800-$FFFF
THUNKLEN  .equ 9           ; BIT $C082 / JSR routine / JMP LCBACK
T_FIRST   .equ STUB+$28    ; the first thunk (after ENTRY, LCBACK and ROMGET)
T_HGR1    .equ T_FIRST+0*THUNKLEN
T_HGR2    .equ T_FIRST+1*THUNKLEN
T_HPOSN   .equ T_FIRST+2*THUNKLEN
T_HPLOT0  .equ T_FIRST+3*THUNKLEN
T_HGLIN   .equ T_FIRST+4*THUNKLEN
T_DRAW0   .equ T_FIRST+5*THUNKLEN
T_XDRAW0  .equ T_FIRST+6*THUNKLEN
ROMGET    .equ STUB+$0D    ; A = the ROM's byte at (SA),y
ROMGETOD  .equ STUB+$1A    ; A = the ROM's byte at (OD),y
LCBACK    .equ STUB+$12    ; maps the card back and returns (the thunks jump here)
LCON      .equ $C08B       ; the card: bank 1, read and write RAM (read twice to enable the write)
ROMON     .equ $C082       ; the ROM read, the card write-protected
T_LOG     .equ T_FIRST+7*THUNKLEN
T_SQR     .equ T_FIRST+8*THUNKLEN
T_EXP     .equ T_FIRST+9*THUNKLEN
T_RND     .equ T_FIRST+10*THUNKLEN
T_COS     .equ T_FIRST+11*THUNKLEN
T_SIN     .equ T_FIRST+12*THUNKLEN
T_TAN     .equ T_FIRST+13*THUNKLEN
T_ATN     .equ T_FIRST+14*THUNKLEN
T_FOUT    .equ T_FIRST+15*THUNKLEN
FOUT      .equ T_FOUT      ; the FAC as text at $0100, ended by 0; A = 0, Y = 1
