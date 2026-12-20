

/* LIST [first][-|,][last]: the loaded program's lines (the runtime's LIST, through the stub, with the range in DIRECT) */
LIST:
				lda		resident::LOADED
				bne		:loaded
				lda		#BasicError::NoProgram
				jmp		errors::REPORT_BASIC
:loaded
				jsr		parser::POINT_AT_ARGS
				stz		resident::DIRECT_FIRST	; from the first line, to the last one
				stz		resident::DIRECT_FIRST+1
				lda		#LIST_END_FILL
				sta		resident::DIRECT_LAST
				sta		resident::DIRECT_LAST+1
				readInt							; a number alone is that line
				bcs		:separator

				stx		resident::DIRECT_FIRST
				stx		resident::DIRECT_LAST
				sta		resident::DIRECT_FIRST+1
				sta		resident::DIRECT_LAST+1
:separator
				atEnd
				beq		:list
				lda		sys::IBUF,y
				cmp		#'-'
				beq		:range

				cmp		#','
				bne		:syntax
:range
				iny						; to the end, or to the number that follows
				lda		#LIST_END_FILL
				sta		resident::DIRECT_LAST
				sta		resident::DIRECT_LAST+1
				readInt
				bcs		:end

				stx		resident::DIRECT_LAST
				sta		resident::DIRECT_LAST+1
:end
				atEnd
				beq		:list
:syntax
				lda		#BasicError::Syntax	; something else after the range
				jmp		errors::REPORT_BASIC
:list
				lda		#MODE_LIST
				sta		resident::DIRECT
				callstub	resident::LOADAT
				stz		resident::DIRECT
				jmp		sys::SETTXT
