

/* LIST [first][-|,][last]: the loaded program's lines (the runtime's LIST, through the stub, with the range in DIRECT) */
LIST:
				lda		session::LOADED
				bne		:loaded
				lda		#BasicError::NoProgram
				jmp		errors::REPORT_BASIC
:loaded
				jsr		parser::POINT_AT_ARGS
				stz		session::DIRECT_FIRST	; from the first line, to the last one
				stz		session::DIRECT_FIRST+1
				lda		#LIST_END_FILL
				sta		session::DIRECT_LAST
				sta		session::DIRECT_LAST+1
				readInt							; a number alone is that line
				bcs		:separator

				stx		session::DIRECT_FIRST
				stx		session::DIRECT_LAST
				sta		session::DIRECT_FIRST+1
				sta		session::DIRECT_LAST+1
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
				sta		session::DIRECT_LAST
				sta		session::DIRECT_LAST+1
				readInt
				bcs		:end

				stx		session::DIRECT_LAST
				sta		session::DIRECT_LAST+1
:end
				atEnd
				beq		:list
:syntax
				lda		#BasicError::Syntax	; something else after the range
				jmp		errors::REPORT_BASIC
:list
				lda		#MODE_LIST
				sta		session::DIRECT
				callstub	session::LOADAT
				stz		session::DIRECT
				jmp		sys::SETTXT

/**
 * Lists the loaded program to the caller's character sink from the BASIC prompt.
 * @in A,X - The sink address, low/high.
 * @out C - Clear.
 * @out A - An EditListing status.
 */
LISTFOREDIT:
				ldy		session::LOADED
				beq		:ready
				bit		resident::HOOKSTATE
				bmi		:busy			; a running program already owns the aux stack

				ldy		sys::CSW
				phy
				ldy		sys::CSW+1
				phy
				sta		sys::CSW
				stx		sys::CSW+1
				lda		#MODE_EDIT
				sta		session::DIRECT
				callstub	session::LOADAT
				stz		session::DIRECT
				ply
				sty		sys::CSW+1
				ply
				sty		sys::CSW
:ready
				lda		#EditListing::Ready
				clc
				rts
:busy
				lda		#EditListing::NeedPrompt
				clc
				rts
