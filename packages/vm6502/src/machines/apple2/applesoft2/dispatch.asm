; The dispatch: a token's handler, $80-$EA, two tables (lo, hi) the statement loop indexes by the token.
; The tokens' order is the tokenizer's (TOKENS in src/lib/disk/applesoft.utils.ts): END FOR NEXT DATA ...
handlers = []
handlers = .push(handlers, S_END, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX)
handlers = .push(handlers, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX)
handlers = .push(handlers, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX)
handlers = .push(handlers, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX)
handlers = .push(handlers, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX)
handlers = .push(handlers, S_SYNTAX, S_SYNTAX, S_LET, S_GOTO, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX)
handlers = .push(handlers, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX)
handlers = .push(handlers, S_SYNTAX, S_SYNTAX, S_PRINT, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX)
handlers = .push(handlers, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX)
handlers = .push(handlers, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX)
handlers = .push(handlers, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX)
handlers = .push(handlers, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX)
handlers = .push(handlers, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX)
handlers = .push(handlers, S_SYNTAX, S_SYNTAX, S_SYNTAX)
JLO: .db ... .map(handlers, .lobyte)
JHI: .db ... .map(handlers, .hibyte)
