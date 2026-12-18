; Statement handlers in fast-token order, from END through DEFINT.
handlers		=		[]
handlers		=		.push(handlers, S_END, S_FOR, S_NEXT, S_DATA, S_INPUT, S_DIM, S_READ)
handlers		=		.push(handlers, S_GR, S_TEXT, S_PRNUM, S_INNUM, S_CALL, S_PLOT, S_HLIN, S_VLIN)
handlers		=		.push(handlers, S_HGR2, S_HGR, S_HCOLOR, S_HPLOT, S_DRAW, S_XDRAW, S_HTAB, S_HOME)
handlers		=		.push(handlers, S_ROT, S_SCALE, S_NORMAL, S_INVERSE, S_FLASH)
handlers		=		.push(handlers, S_COLOR, S_POP, S_VTAB, S_HIMEM, S_LOMEM, S_ONERR, S_RESUME)
handlers		=		.push(handlers, S_LET, S_GOTO, S_IF, S_RESTORE, S_AMP)
handlers		=		.push(handlers, S_GOSUB, S_RETURN, S_REM, S_STOP, S_ON, S_WAIT)
handlers		=		.push(handlers, S_DEF, S_POKE, S_PRINT, S_LIST, S_CLEAR, S_GET, S_DEFINT)

				.assert	.len(handlers) == STMT_TOKEN_END-TOKEN_BASE, "statement dispatch size"

JLO:			.db		... .map(handlers, .lobyte)
JHI:			.db		... .map(handlers, .hibyte)

; Function handlers in fast-token order, from SGN through MID$.
fns				=		[]
fns				=		.push(fns, F_SGN, F_INT, F_ABS, F_USR, F_FRE, F_PDL, F_POS)
fns				=		.push(fns, F_SQR, F_RND, F_LOG, F_EXP, F_COS, F_SIN, F_TAN, F_ATN)
fns				=		.push(fns, F_PEEK, F_LEN, F_STR, F_VAL, F_ASC, F_CHR)
fns				=		.push(fns, F_SCRN, FUNCS, FUNCS, FUNCS)

				.assert	.len(fns) == FN_TOKEN_END-TOK_FIRSTFN, "function dispatch size"

FNLO:			.db		... .map(fns, .lobyte)
FNHI:			.db		... .map(fns, .hibyte)
