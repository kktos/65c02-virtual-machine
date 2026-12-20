

/* LOAD "path": a fast-form program into memory, at its own address (the one RUN and LIST use after it) */
LOAD:
				ldx		parser::ARG_OFFSET
				jsr		resident::GETPATH
				bne		LOADNAMED

				errorout	resident::MSGSYNTAX

LOADNAMED:								; PATHBUF is set, C set on failure
				stz		resident::ADDRSET
				stz		resident::BINMODE
				lda		#>sys::PROGSTART
				sta		resident::LOWPAGE
				lda		#>resident::LIMIT
				sta		resident::LIMITPAGE
				jsr		resident::LOADFILE
				bcs		:out

				lda		(resident::PTR)
				cmp		#MAGIC0
				bne		:notprog

				ldy		#FastHeader.Version
				lda		(resident::PTR),y
				cmp		#MAGIC1
				bne		:notprog

				lda		resident::DEST			; the program's address, for RUN and LIST
				sta		resident::LOADAT
				lda		resident::DEST+1
				sta		resident::LOADAT+1
				stz		resident::READY
				lda		#1
				sta		resident::LOADED
				clc
:out
				rts
:notprog
				printerror	resident::MSGNOTPROG
				sec
				rts

