; Applesoft2's runtime, stage 3: the statement loop over the fast form (docs/apple2/APPLESOFT2.md).
; So far: END, GOTO, LET and PRINT on integer and string values (a constant, a variable). The rest is ?SYNTAX ERROR
; until written. A value is TYPE (0 integer, 1 string) and V0-V2: an integer in V0/V1, a string as length V0 and
; address V1/V2 (a literal is read in place in the program: no copy yet).
;
; Entry: JSR START with A/X = the fast program's address (lo/hi). END, or an error, RTS back to the caller.
; Everything is reached by JMP, so the caller's return address stays on top of the stack.
;
; The files, by what they hold (START must come first: it is the entry):
;   defs.asm        the names: monitor entries, zero page, tokens
;   loop.asm        START, the statement loop
;   stmt-flow.asm   END, GOTO
;   stmt-print.asm  PRINT
;   stmt-let.asm    LET
;   vars.asm        the variable banks
;   expr.asm        expressions
;   numout.asm      numbers to text
;   errors.asm      the error messages
;   dispatch.asm    the token -> handler tables

    .include "defs.asm"
    .include "loop.asm"
    .include "stmt-flow.asm"
    .include "stmt-print.asm"
    .include "stmt-let.asm"
    .include "vars.asm"
    .include "expr.asm"
    .include "numout.asm"
    .include "errors.asm"
    .include "dispatch.asm"
