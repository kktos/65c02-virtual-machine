/* Relocatable BLOAD and BRUN share the same argument parser. */
				.include	"../../../includes/firmware.asm"
				.include	"../../../includes/abi.asm"
				.include	"../../../includes/prodos.asm"
				.include	"../../../includes/charmap.asm"
				.include	"../../../includes/resident.macros.asm"
				.include	"../../includes/stub.calls.asm"
				.include	"../../../includes/shell.intf.asm"
				.include	"../../../../build/binload.imports.asm"
				.option	charmap coutChar

				.segment	BINLOAD { reloc: true }
				.segment	BINLOAD
BINLOADARGS:
				/* The pathname and suffix parsers read the monitor input line. */
				stx		resident::PTR
				sty		resident::PTR+1
				ldy		#0
:copyargs
				lda		(resident::PTR),y
				jsr		resident::UPPER
				sta		sys::IBUF,y
				iny
				cmp		#sys::CR
				bne		:copyargs

				ldx		#0
				lda		sys::IBUF,x
				cmp		#'-'
				bne		:load
				inx
				lda		sys::IBUF,x
				cmp		#'H'
				bne		:load
				jsr		resident::NEXT_NONSPACE
				cmp		#sys::CR
				bne		:load
				say		MSGUSAGE
				bra		:done

:load
				ldx		#0
				jsr		resident::GETPATH
				beq		:syntax
				jsr		GETADDR
				bcs		:done
				jsr		resident::FILEINFO
				bcs		:done
				/* Normalize the optional address before handing off to resident code.
				   A zero high byte must never select automatic placement. */
				lda		ADDRSET
				beq		:bounds
				lda		resident::NUM
				sta		resident::INFOPARMS+prodos::FileInfoParams.auxType
				lda		resident::NUM+1
				sta		resident::INFOPARMS+prodos::FileInfoParams.auxType+1
:bounds
				lda		#>resident::BINFIRST
				sta		resident::LOWPAGE
				lda		CMD_HIMEM
				sta		resident::LIMITPAGE
				lda		resident::INFOPARMS+prodos::FileInfoParams.auxType+1
				cmp		resident::LOWPAGE
				bcc		:outside
				cmp		resident::LIMITPAGE
				bcs		:outside
				.if		RUN_BINARY
					jmp		stub::BINRUN
				.else
					jmp		stub::BINLOAD
				.end
:outside
				jsr		resident::BADADDR
				bra		:done
:syntax
				printerror	resident::MSGSYNTAX
:done
				lda		#0
				rts

/* Parse the optional ,A addr suffix. On a syntax error, print the message and return with C set. */
GETADDR:
				stz		ADDRSET
				ldx		resident::AFTER
				lda		sys::IBUF,x
				cmp		#'"'
				bne		:tail
				inx
:tail
				jsr		resident::SPACES
				cmp		#sys::CR
				beq		:ok				; none
				cmp		#','
				bne		:bad
				jsr		resident::NEXT_NONSPACE
				cmp		#'A'
				bne		:bad
				jsr		resident::NEXT_NONSPACE
				cmp		#'='
				bne		:value
				jsr		resident::NEXT_NONSPACE
:value
				lda		#<sys::IBUF
				sta		PATH_ARGS
				lda		#>sys::IBUF
				sta		PATH_ARGS+1
				txa
				tay
				readInt
				bcs		:bad
				stx		resident::NUM
				sta		resident::NUM+1
				atEnd
				bne		:bad
				inc		ADDRSET
:ok
				clc
				rts
:bad
				printerror	resident::MSGSYNTAX
				sec
				rts

ADDRSET:		.db		0
MSGUSAGE:
				.if		RUN_BINARY
					.cstr	'BRUN "PATH"[,A ADDR]' + "\r"
				.else
					.cstr	'BLOAD "PATH"[,A ADDR]' + "\r"
				.end
