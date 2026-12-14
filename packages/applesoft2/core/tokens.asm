				.once
; LIST's standard keywords in token order ($80 END ... $EA MID$).
; kw emits 7-bit text with the high bit set on the last character.
				.macro	kw name
chars				=		.split(name, "")
last				=		.len(name) - 1
					.repeat	.len(name) AS i FROM 0
						.db		.iif(i == last, chars[i] | $80, chars[i])
					.end
				.end
; (applesoft2Runtime.test.ts checks this file against TOKENS)
				.define	keywords from "keywords.json" as json
TOKEN_COUNT		.equ	.len(keywords)

