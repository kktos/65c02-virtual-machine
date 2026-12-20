				.segment	ALIASOVERLAY
				.namespace	aliases

/* Runs in the shell's directory scratch space. Search the cache in aux LC bank 2
   without using BASIC's aux stack or zero page. C set rejects an overlong line. */
EXPAND:
				lda		shell::ALIASSTATE
				bne		:cached
				jsr		LOAD
:cached
				bit		shell::ALIASSTATE
				bmi		:search
				clc
				rts
:search
				ldx		resident::LS
:word
				lda		sys::IBUF,x
				cmp		#sys::CR
				beq		:tail
				cmp		#resident::QUOTE
				beq		:tail
				cmp		#resident::SPACE
				beq		:tail
				inx
				bra		:word
:tail
				stx		TAIL
				ldx		#0
:record
				ldy		resident::LS
:compare
				jsr		NEXT
				beq		:miss
				cmp		#aliasfile::CR
				beq		:record
				cmp		#aliasfile::LF
				beq		:record
				cpy		TAIL
				beq		:separator
				ora		#aliasfile::HIGH
				jsr		resident::UPPER
				sta		CHAR
				lda		sys::IBUF,y
				jsr		resident::UPPER
				cmp		CHAR
				bne		:skip
				iny
				bra		:compare
:separator
				cmp		#'=' & aliasfile::MASK
				beq		REPLACE
:skip
				jsr		NEXT
				beq		:miss
				cmp		#aliasfile::CR
				beq		:record
				cmp		#aliasfile::LF
				bne		:skip
				bra		:record

:miss
				clc
				rts

REPLACE:
				ldy		#0
:trim
				jsr		NEXT
				cmp		#' ' & aliasfile::MASK
				beq		:trim
:copy
				cmp		#0
				beq		:tail
				cmp		#aliasfile::CR
				beq		:tail
				cmp		#aliasfile::LF
				beq		:tail
				ora		#aliasfile::HIGH
				sta		shell::SHELLARGS,y
				iny
				beq		:long
				jsr		NEXT
				bra		:copy
:tail
				cpy		#0
				beq		MISS
				ldx		TAIL
				jsr		resident::SPACES
				cmp		#sys::CR
				beq		:finish
				lda		#resident::SPACE
				sta		shell::SHELLARGS,y
				iny
				beq		:long
:args
				lda		sys::IBUF,x
				cmp		#sys::CR
				beq		:finish
				sta		shell::SHELLARGS,y
				inx
				iny
				bne		:args
:long
				printerror	MSGLONG
				sec
				rts
:finish
				sta		shell::SHELLARGS,y
				ldx		#0
:restore
				lda		shell::SHELLARGS,x
				sta		sys::IBUF,x
				inx
				cmp		#sys::CR
				bne		:restore
MISS:
				clc
				rts

/* X = offset on the current page; NEXT advances even across page boundaries.
   A zero byte and the address after the final cache page both terminate the scan. */
NEXT:
				lda		:read+2
				cmp		#>(aliasfile::CACHE+aliasfile::CACHE_SIZE)
				bcs		:eof
				php
				sei
				io::useAuxZPLC
				io::useLCBank2
:read
				lda		aliasfile::CACHE,x
				io::useROM
				io::useMainZPLC
				plp
				inx
				bne		:byte
				inc		:read+2
:byte
				and		#aliasfile::MASK
				rts
:eof
				lda		#0
				rts

/* ProDOS may clobber IBUF. Save it before OPEN and restore after CLOSE.
   Read up to four pages, plus one probe to distinguish an exact fit from overflow. */
LOAD:
				php
				sei
				io::useAuxZPLC
				io::useLCBank2
				ldx		#0
:save
				lda		sys::IBUF,x
				sta		aliasfile::INPUT_SAVE,x
				inx
				bne		:save
				io::useROM
				io::useMainZPLC
				plp
				jsr		shell::ALIASPATH
				lda		#aliasfile::EMPTY
				sta		shell::ALIASSTATE
				prodos::OPEN	resident::OPENPARMS
				bcs		:openfail
				stz		resident::READPARMS.buffer
				stz		resident::READPARMS.request
				lda		#>shell::SHELLARGS
				sta		resident::READPARMS.buffer+1
				lda		#>PAGE_SIZE
				sta		resident::READPARMS.request+1
				lda		resident::OPENPARMS.refNum
				sta		resident::READPARMS.refNum
				sta		resident::CLOSEPARMS.refNum
:page
				prodos::READ	resident::READPARMS
				bcc		:read
				cmp		#prodos::EOF_ERROR
				bne		:close
				stz		resident::READPARMS.transferred
				stz		resident::READPARMS.transferred+1
:read
				ldx		resident::READPARMS.transferred+1
				beq		:short
				lda		WRITEPAGE+2
				cmp		#>(aliasfile::CACHE+aliasfile::CACHE_SIZE)
				bcs		:big
				jsr		PUTPAGE
				inc		WRITEPAGE+2
				bra		:page
:short
				ldx		resident::READPARMS.transferred
				lda		WRITEPAGE+2
				cmp		#>(aliasfile::CACHE+aliasfile::CACHE_SIZE)
				bcc		:last
				cpx		#0
				bne		:big
				bra		:loaded
:last
				stz		shell::SHELLARGS,x
				jsr		PUTPAGE
:loaded
				lda		#0
:close
				pha
				prodos::CLOSE	resident::CLOSEPARMS
				tax
				pla
				bne		:failed
				txa
				bne		:failed
				lda		#aliasfile::READY
				sta		shell::ALIASSTATE
				bra		:restore
:big
				lda		#prodos::ERR_STORAGE
				bra		:close
:openfail
				cmp		#prodos::ERR_NOFILE
				beq		:restore
:failed
				jsr		REPORT
:restore
				php
				sei
				io::useAuxZPLC
				io::useLCBank2
				ldx		#0
:line
				lda		aliasfile::INPUT_SAVE,x
				sta		sys::IBUF,x
				inx
				bne		:line
				io::useROM
				io::useMainZPLC
				plp
				rts

REPORT:
				pha
				lda		#<MSGREAD
				ldx		#>MSGREAD
				jmp		resident::PRINTERRORCODE

PUTPAGE:
				php
				sei
				io::useAuxZPLC
				io::useLCBank2
				ldx		#0
PUTBYTE:
				lda		shell::SHELLARGS,x
WRITEPAGE:
				sta		aliasfile::CACHE,x
				inx
				bne		PUTBYTE
				io::useROM
				io::useMainZPLC
				plp
				rts

TAIL:			.db		0
CHAR:			.db		0
MSGLONG:		cline	"ALIAS LINE TOO LONG"
MSGREAD:		.cstr	"ALIASES READ $"
				.assert	.pc <= resident::DIRBUF+prodos::BLOCK_SIZE, "alias overlay exceeds the directory buffer"
				.res	resident::DIRBUF+prodos::BLOCK_SIZE-.pc

				.end	namespace
