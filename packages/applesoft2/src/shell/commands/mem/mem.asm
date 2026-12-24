				.include	"../../../includes/firmware.asm"
				.include	"../../../includes/abi.asm"
				.include	"../../../includes/charmap.asm"
				.include	"../../includes/stub.calls.asm"
				.include	"../../../includes/shell.intf.asm"
				.include	"../../../includes/kernel.intf.asm"
				.option	charmap coutChar

				.segment	MEM { reloc: true }
				.segment	MEM

/**
 * Prints a zero-terminated COUT string.
 * @param message - Address of the string.
 */
				.macro	printText message
					lda		#<message
					ldx		#>message
					jsr		PRINT_TEXT
				.end

/**
 * Prints the installed RAM and the expansion bank ranges.
 * @in A - Argument length.
 * @out A - Shell status.
 */
				.proc	MEM {
BIT_INDEX_MASK		.equ	7

ENTRY:
					cmp		#0
					beq		:readInfo
					usage	USAGE_TEXT
					rts
:readInfo
					getRamInfo
					bcs		:unavailable
					sta		CMD_PTR
					stx		CMD_PTR+1
					ldy		#RamInfo.TotalKiB+1
					lda		(CMD_PTR),y
					tax
					lda		(CMD_PTR)
					ldy		#0
					printNumber	0
					printText	HEADINGS

					stz		RANGE_START
					stz		COLUMN
					ldx		#0
:bank
					txa
					and		#BIT_INDEX_MASK
					bne		:bit
					txa
					lsr
					lsr
					lsr
					clc
					adc		#RamInfo.AuxBanks
					tay
					lda		(CMD_PTR),y
					sta		BANK_BITS
:bit
					lsr		BANK_BITS
					bcc		:gap
					cpx		#0			; skip the bank used by Applesoft2
					beq		:next
					lda		RANGE_START
					bne		:next
					stx		RANGE_START
					bra		:next
:gap
					jsr		PRINT_RANGE
:next
					inx
					bne		:bank
					jsr		PRINT_RANGE	; a range reaching $FF ends when X wraps to zero
					lda		COLUMN
					beq		:none
					jsr		sys::CROUT
					bra		:done
:none
					printText	NO_BANKS
:done
					lda		#0
					rts
:unavailable
					printText	NO_INFO
					dispatch	KernelService::MarkCommandFailed
					bra		:done

BANK_BITS:			.db		0
				}

/**
 * Prints the pending range and clears it. An empty range produces no output.
 * @in X - First selector after the range (zero after $FF).
 * @out X - Preserved.
 */
				.proc	PRINT_RANGE {
SCREEN_COLUMNS		.equ	40
SINGLE_WIDTH		.equ	.len("$00")
RANGE_WIDTH			.equ	.len("$00-$00")

ENTRY:
					lda		RANGE_START
					beq		:done
					phx
					dex
					stx		RANGE_END
					ldy		#SINGLE_WIDTH
					cpx		RANGE_START
					beq		:measure
					ldy		#RANGE_WIDTH
:measure
					lda		COLUMN
					beq		:newLine
					tya
					sec					; count the separating space
					adc		COLUMN
					cmp		#SCREEN_COLUMNS
					bcc		:fits
					phy
					jsr		sys::CROUT
					ply
:newLine
					sty		COLUMN
					bra		:write
:fits
					sta		COLUMN
					lda		#' '
					jsr		sys::COUT
:write
					lda		#'$'
					jsr		sys::COUT
					lda		RANGE_START
					jsr		sys::PRBYTE
					lda		RANGE_START
					cmp		RANGE_END
					beq		:printed
					lda		#'-'
					jsr		sys::COUT
					lda		#'$'
					jsr		sys::COUT
					lda		RANGE_END
					jsr		sys::PRBYTE
:printed
					stz		RANGE_START
					plx
:done
					rts

RANGE_END:			.db		0
				}

/**
 * Prints a zero-terminated COUT string.
 * @in A,X - String address, low and high bytes.
 */
PRINT_TEXT:
				sta		PATH_DEST
				stx		PATH_DEST+1
				ldy		#0
:char
				lda		(PATH_DEST),y
				beq		:done
				jsr		sys::COUT
				iny
				bra		:char
:done
				rts

RANGE_START:	.db		0
COLUMN:			.db		0
USAGE_TEXT:		.cstr	"MEM"
HEADINGS:		.cstr	"K RAM\rAUX BANK $00 USED BY APPLESOFT2\rEXPANSION BANKS\r"
NO_BANKS:		.cstr	"NONE\r"
NO_INFO:		.cstr	"?RAM INFORMATION UNAVAILABLE\r"
