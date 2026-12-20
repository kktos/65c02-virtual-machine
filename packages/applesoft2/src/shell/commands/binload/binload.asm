/* Relocatable BLOAD and BRUN share the same argument parser. */
				.include	"../../../includes/firmware.asm"
				.include	"../../../includes/abi.asm"
				.include	"../../../includes/charmap.asm"
				.include	"../../../includes/resident.macros.asm"
				.include	"../../../includes/shell.intf.asm"
				.include	"../../../../build/binload.imports.asm"
				.option	charmap coutChar

				.segment	BINLOAD { reloc: true }
				.segment	BINLOAD
BINLOADARGS:
				/* The shared pathname and address parsers read the monitor input line. */
				stx		resident::PTR
				sty		resident::PTR+1
				stz		resident::LS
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
				jsr		resident::GETPATH
				beq		:syntax
				jsr		GETADDR
				bcs		:done
				lda		#1
				sta		resident::BINMODE
				lda		#>resident::BINFIRST
				sta		resident::LOWPAGE
				/* The resident loader can reuse the command image after parsing the arguments. */
				lda		CMD_HIMEM
				sta		resident::HIMEMPAGE
				sta		resident::LIMITPAGE
				.if		RUN_BINARY
					jmp		stub::BINRUN
				.else
					jmp		stub::BINLOAD
				.end
:syntax
				printerror	resident::MSGSYNTAX
:done
				lda		#0
				rts

/* Parse the optional ,A addr suffix. On a syntax error, print the message and return with C set. */
GETADDR:
				stz		resident::ADDRSET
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
				jsr		ADDRNUM
				bcc		:bad
				jsr		resident::SPACES
				cmp		#sys::CR
				bne		:bad
				inc		resident::ADDRSET
:ok
				clc
				rts
:bad
				printerror	resident::MSGSYNTAX
				sec
				rts

/* Read a hexadecimal or decimal address from IBUF. Carry is set when a number was read. */
ADDRNUM:
				lda		sys::IBUF,x
				cmp		#'$'
				beq		:hex
				jmp		resident::NUMBER
:hex
				inx
				stz		resident::NUM
				stz		resident::NUM+1
				stz		DIGITS			; the digits seen
:digit
				lda		sys::IBUF,x
				sec
				sbc		#'0'
				cmp		#resident::RADIX
				bcc		:got
				sbc		#'A'-'0'		; (C is set)
				bcc		:end
				cmp		#resident::HEX_DIGITS
				bcs		:end
				clc
				adc		#resident::HEX_A
:got
				pha
				ldy		#resident::NIBBLE_BITS
:shift
				asl		resident::NUM
				rol		resident::NUM+1
				dey
				bne		:shift
				pla
				ora		resident::NUM
				sta		resident::NUM
				inc		DIGITS
				inx
				bra		:digit
:end
				lda		DIGITS
				beq		:none
				sec
				rts
:none
				clc
				rts

DIGITS:			.db		0

MSGUSAGE:
				.if		RUN_BINARY
					.cstr	'BRUN "PATH"[,A ADDR]' + "\r"
				.else
					.cstr	'BLOAD "PATH"[,A ADDR]' + "\r"
				.end
