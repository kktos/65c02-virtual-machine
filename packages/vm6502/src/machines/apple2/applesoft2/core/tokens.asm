; The keywords, by token ($80 END ... $EA MID$): 7-bit text, the last character with its high bit set, as the ROM keeps them.
; LIST prints them. Order: the tokenizer's (TOKENS in src/lib/disk/applesoft.utils.ts).
.macro kw name
    chars = .split(name, "")
    last = .len(name) - 1
    .repeat .len(name) AS i FROM 0
        .db .iif(i == last, chars[i] | $80, chars[i])
    .end
.end
; (applesoft2Runtime.test.ts checks this file against TOKENS)
.define keywords from "keywords.json" as json
TOKEN_COUNT .equ .len(keywords)

TOKNAMES:
    .for word of keywords AS idx
        kw word
    .end
