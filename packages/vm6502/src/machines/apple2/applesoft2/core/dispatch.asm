; The dispatch: a token's handler, $80-$EA, two tables (lo, hi) the statement loop indexes by the token.
; The tokens' order is the tokenizer's (TOKENS in src/lib/disk/applesoft.utils.ts): END FOR NEXT DATA ...
handlers = []
handlers = .push(handlers, S_END, S_FOR, S_NEXT, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX)
handlers = .push(handlers, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX)
handlers = .push(handlers, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX)
handlers = .push(handlers, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX)
handlers = .push(handlers, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX)
handlers = .push(handlers, S_SYNTAX, S_SYNTAX, S_LET, S_GOTO, S_SYNTAX, S_IF, S_SYNTAX, S_SYNTAX)
handlers = .push(handlers, S_GOSUB, S_RETURN, S_REM, S_SYNTAX, S_ON, S_SYNTAX, S_SYNTAX, S_SYNTAX)
handlers = .push(handlers, S_SYNTAX, S_SYNTAX, S_PRINT, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX)
handlers = .push(handlers, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX)
handlers = .push(handlers, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX)
handlers = .push(handlers, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX)
handlers = .push(handlers, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX)
handlers = .push(handlers, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX)
handlers = .push(handlers, S_SYNTAX, S_SYNTAX, S_SYNTAX)
JLO: .db ... .map(handlers, .lobyte)
JHI: .db ... .map(handlers, .hibyte)

; The functions ($D2 SGN .. $EA MID$): the handlers FUNC jumps to, by the token.
fns = []
fns = .push(fns, F_SGN, F_INT, F_ABS, F_SYNTAX, F_SYNTAX, F_SYNTAX, F_SYNTAX, F_SYNTAX)
fns = .push(fns, F_SYNTAX, F_SYNTAX, F_SYNTAX, F_SYNTAX, F_SYNTAX, F_SYNTAX, F_SYNTAX, F_SYNTAX)
fns = .push(fns, F_SYNTAX, F_SYNTAX, F_SYNTAX, F_SYNTAX, F_SYNTAX, F_SYNTAX, F_SYNTAX, F_SYNTAX, F_SYNTAX)
FNLO: .db ... .map(fns, .lobyte)
FNHI: .db ... .map(fns, .hibyte)
