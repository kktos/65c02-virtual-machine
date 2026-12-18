/*
GET var[,var...]: a key, no echo, no Return. A string variable gets the character; a number reads it as a number
(?SYNTAX ERROR for a letter). Ctrl-C interrupts a GET already waiting for a key.
*/

				.option	charmap none

S_GET:
:var
				jsr		VARTARGET
				jsr		sys::RDKEY
				and		#$7F
				cmp		#CTRL_C
				bne		:key
				jmp		BREAKKEY		; RDKEY has already cleared the strobe
:key
				sta		sys::IBUF
				stz		sys::IBUF+1
				lda		DCLS
				cmp		#FastMarker::StringVar
				beq		:str
				lda		#<(sys::IBUF+1)
				sta		PEND
				lda		#>(sys::IBUF+1)
				sta		PEND+1
				lda		#<sys::IBUF
				ldx		#>sys::IBUF
				jsr		TXFROM
				jsr		PARSEITEM
				bcc		:store
				jmp		E_SYNTAX
:str
				lda		#ValueType::String
				sta		TYPE
				lda		#1
				sta		V0
				lda		#<sys::IBUF
				sta		V1
				lda		#>sys::IBUF
				sta		V2
				jsr		MKTEMP
:store
				jsr		STOREVAL
				lda		(TP)
				cmp		#','
				bne		:end
				jsr		INCTP
				bra		:var
:end
				jsr		ENDCHK
				jmp		STMT
