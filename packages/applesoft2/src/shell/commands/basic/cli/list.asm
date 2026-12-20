

/* LIST [first][-|,][last]: the loaded program's lines (the runtime's LIST, through the stub, with the range in DIRECT) */
LIST:
				lda		resident::LOADED
				bne		:loaded
				errorout	resident::MSGNOPROG
:loaded
				ldx		parser::ARG_OFFSET
				stz		resident::DIRECT_FIRST	; from the first line, to the last one
				stz		resident::DIRECT_FIRST+1
				lda		#LIST_END_FILL
				sta		resident::DIRECT_LAST
				sta		resident::DIRECT_LAST+1
				jsr		resident::NUMBER			; a number alone is that line
				bcc		:separator

				lda		resident::NUM
				sta		resident::DIRECT_FIRST
				sta		resident::DIRECT_LAST
				lda		resident::NUM+1
				sta		resident::DIRECT_FIRST+1
				sta		resident::DIRECT_LAST+1
				jsr		parser::SKIP_SPACES
:separator
				cmp		#'-'
				beq		:range

				cmp		#resident::COMMA
				bne		:go
:range
				inx						; to the end, or to the number that follows
				lda		#LIST_END_FILL
				sta		resident::DIRECT_LAST
				sta		resident::DIRECT_LAST+1
				jsr		resident::NUMBER
				bcc		:go

				lda		resident::NUM
				sta		resident::DIRECT_LAST
				lda		resident::NUM+1
				sta		resident::DIRECT_LAST+1
:go
				jsr		parser::SKIP_SPACES
				cmp		#sys::CR
				beq		:list

				errorout	resident::MSGSYNTAX	; (something else after the range)
:list
				lda		#MODE_LIST
				sta		resident::DIRECT
				callstub	resident::LOADAT
				stz		resident::DIRECT
				jmp		sys::SETTXT
