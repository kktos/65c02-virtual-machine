; The dispatch: a token's handler, $80-$EA, two tables (lo, hi) the statement loop indexes by the token.
; The tokens' order is the tokenizer's (TOKENS in src/lib/disk/applesoft.utils.ts): END FOR NEXT DATA ...
handlers		=		[]
handlers		=		.push(handlers, S_END, S_FOR, S_NEXT, S_DATA, S_INPUT, S_SYNTAX, S_DIM, S_READ)
handlers		=		.push(handlers, S_GR, S_TEXT, S_PRNUM, S_INNUM, S_CALL, S_PLOT, S_HLIN, S_VLIN)
handlers		=		.push(handlers, S_HGR2, S_HGR, S_HCOLOR, S_HPLOT, S_DRAW, S_XDRAW, S_HTAB, S_HOME)
handlers		=		.push(handlers, S_ROT, S_SCALE, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_NORMAL, S_INVERSE, S_FLASH)
handlers		=		.push(handlers, S_COLOR, S_POP, S_VTAB, S_HIMEM, S_LOMEM, S_ONERR, S_RESUME, S_SYNTAX)
handlers		=		.push(handlers, S_SYNTAX, S_SYNTAX, S_LET, S_GOTO, S_SYNTAX, S_IF, S_RESTORE, S_AMP)
handlers		=		.push(handlers, S_GOSUB, S_RETURN, S_REM, S_STOP, S_ON, S_WAIT, S_SYNTAX, S_SYNTAX)
handlers		=		.push(handlers, S_DEF, S_POKE, S_PRINT, S_SYNTAX, S_LIST, S_CLEAR, S_GET, S_SYNTAX)
handlers		=		.push(handlers, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX)
handlers		=		.push(handlers, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX)
handlers		=		.push(handlers, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX)
handlers		=		.push(handlers, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX)
handlers		=		.push(handlers, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX, S_SYNTAX)
handlers		=		.push(handlers, S_SYNTAX, S_SYNTAX, S_SYNTAX)
JLO:			.db		... .map(handlers, .lobyte)
JHI:			.db		... .map(handlers, .hibyte)

; The functions ($D2 SGN .. $EA MID$): the handlers FUNC jumps to, by the token.
fns				=		[]
fns				=		.push(fns, F_SGN, F_INT, F_ABS, F_USR, F_FRE, F_SYNTAX, F_PDL, F_POS)
fns				=		.push(fns, F_SQR, F_RND, F_LOG, F_EXP, F_COS, F_SIN, F_TAN, F_ATN)
fns				=		.push(fns, F_PEEK, F_LEN, F_STR, F_VAL, F_ASC, F_CHR, F_SYNTAX, F_SYNTAX, F_SYNTAX)
FNLO:			.db		... .map(fns, .lobyte)
FNHI:			.db		... .map(fns, .hibyte)
