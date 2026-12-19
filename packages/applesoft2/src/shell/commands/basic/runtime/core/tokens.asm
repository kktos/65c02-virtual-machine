				.once
; Fast keyword numbers and the mapping from ROM tokens used by CRUNCH.
; kw emits 7-bit text with the high bit set on the last character.
				.option	charmap none
				.macro	kw name
chars				=		.split(name, "")
last				=		.len(name) - 1
					.repeat	.len(name) AS i FROM 0
						.db		.iif(i == last, chars[i] | $80, chars[i])
					.end
				.end

				.define	romKeywords from "keywords.json" as json
				.define	keywords from "fast-keywords.json" as json

TOKEN_BASE		.equ	$80
TOKEN_COUNT		.equ	.len(keywords)
TOKEN_END		.equ	TOKEN_BASE+TOKEN_COUNT

				.assert	TOKEN_END <= FastMarker::Int8, "keywords overlap fast operands"

				.function	keywordToken(words, word)
					.repeat	.len(words) AS i FROM 0
						.if		words[i] == word
							.return	TOKEN_BASE+i
						.end
					.end
					.error	"Unknown keyword: ", word
				.end

				.function	fastToken(word) = keywordToken(keywords, word)

/* The ROM's SHLOAD (tape) has no meaning here: its token is SHELL's */
				.function	romToFastToken(word) = fastToken(.iif(word == "SHLOAD", "SHELL", word))

ROM_PLUS		.equ	keywordToken(romKeywords, "+")
ROM_MINUS		.equ	keywordToken(romKeywords, "-")
STMT_TOKEN_END	.equ	fastToken("DEFINT")+1
FN_TOKEN_END	.equ	fastToken("MID$")+1
TOK_GOTO		.equ	fastToken("GOTO")
TOK_GOSUB		.equ	fastToken("GOSUB")
TOK_CONT		.equ	fastToken("CONT")
TOK_TAB			.equ	fastToken("TAB(")
TOK_TO			.equ	fastToken("TO")
TOK_FN			.equ	fastToken("FN")
TOK_SPC			.equ	fastToken("SPC(")
TOK_THEN		.equ	fastToken("THEN")
TOK_NOT			.equ	fastToken("NOT")
TOK_STEP		.equ	fastToken("STEP")
TOK_PLUS		.equ	fastToken("+")
TOK_MINUS		.equ	fastToken("-")
TOK_MUL			.equ	fastToken("*")
TOK_DIV			.equ	fastToken("/")
TOK_POW			.equ	fastToken("^")
TOK_AND			.equ	fastToken("AND")
TOK_OR			.equ	fastToken("OR")
TOK_EQ			.equ	fastToken("=")
TOK_GT			.equ	fastToken(">")
TOK_FIRSTFN		.equ	fastToken("SGN")
TOK_SCRN		.equ	fastToken("SCRN(")
TOK_RIGHT		.equ	fastToken("RIGHT$")
TOK_MID			.equ	fastToken("MID$")
TOK_AT			.equ	fastToken("AT")
TOK_FOR			.equ	fastToken("FOR")
TOK_DATA		.equ	fastToken("DATA")
TOK_LET			.equ	fastToken("LET")
TOK_DEF			.equ	fastToken("DEF")
TOK_AMP			.equ	fastToken("&")
TOK_REM			.equ	fastToken("REM")
TOK_SHELL		.equ	fastToken("SHELL")	; the tape's SHLOAD slot: a statement, dispatched apart (STMT: it is past the statement range)
TOK_ON			.equ	fastToken("ON")
