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
 * Prints the RAM inventory or the live reservation map.
 * @in A - Argument length.
 * @in X,Y - Argument address, low and high bytes.
 * @out A - Shell status.
 */
				.proc	MEM {
BIT_INDEX_MASK		.equ	7
CASE_MASK			.equ	$DF

ENTRY:
					cmp		#0
					beq		:readInfo
					stx		PATH_ARGS
					sty		PATH_ARGS+1
					ldy		#0
:match
					lda		(PATH_ARGS),y
					ora		#HIGHBIT
					and		#CASE_MASK
					cmp		KEYWORD,y
					bne		:usage
					iny
					cpy		#.len("MAP")
					bne		:match
					atEnd
					bne		:usage
					memoryService	MemoryOp::GetRegions
					bcs		:unavailable
					jmp		SHOW_MAP
:usage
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

KEYWORD:			.text	"MAP"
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
USAGE_TEXT:		.cstr	"MEM [MAP]"
HEADINGS:		.cstr	"K RAM\rAUX BANK $00 USED BY APPLESOFT2\rEXPANSION BANKS\r"
NO_BANKS:		.cstr	"NONE\r"
NO_INFO:		.cstr	"?RAM INFORMATION UNAVAILABLE\r"

/**
 * Walks the live table once without allocating or issuing another command.
 * @in A,X - Table address, low and high bytes.
 * @in Y - Slot count.
 * @out A - Zero.
 */
				.proc	SHOW_MAP {
ENTRY:
					sta		CMD_PTR
					stx		CMD_PTR+1
					sty		LEFT
					printText	HEADER
					lda		LEFT
					beq		:done
:slot
					lda		(CMD_PTR)
					beq		:next
					jsr		PRINT_REGION
:next
					clc
					lda		CMD_PTR
					adc		#.size(MemoryRegion)
					sta		CMD_PTR
					bcc		:count
					inc		CMD_PTR+1
:count
					dec		LEFT
					bne		:slot
:done
					printText	NOTE
					lda		#0
					rts

LEFT:				.db		0
HEADER:				.cstr	"SPACE    SEL PAGES   BYTES OWNER\r"
NOTE:				.cstr	"UNLISTED MEMORY IS UNCLASSIFIED\r"
				}

/**
 * Prints one reservation with inclusive page numbers and a decimal byte count.
 * @in A - Nonzero MemorySpace.
 * @in CMD_PTR - Current record.
 */
				.proc	PRINT_REGION {
NAME_WIDTH			.equ	8
BYTE_WIDTH			.equ	5
ENTRY:
					cmp		#MemorySpace::AuxBank+1
					bcc		:known
					lda		#0
:known
					asl
					asl
					asl
					tax
					ldy		#NAME_WIDTH
:name
					lda		NAMES,x
					jsr		sys::COUT
					inx
					dey
					bne		:name
					ldy		#MemoryRegion.Bank
					lda		(CMD_PTR),y
					jsr		HEX_FIELD
					lda		(CMD_PTR)
					cmp		#MemorySpace::AuxBank
					beq		:whole
					ldy		#MemoryRegion.FirstPage
					lda		(CMD_PTR),y
					jsr		HEX_FIELD
					lda		#'-'
					jsr		sys::COUT
					lda		#'$'
					jsr		sys::COUT
					ldy		#MemoryRegion.FirstPage
					lda		(CMD_PTR),y
					ldy		#MemoryRegion.PageCount
					clc
					adc		(CMD_PTR),y
					dec
					jsr		sys::PRBYTE
					ldy		#MemoryRegion.PageCount
					lda		(CMD_PTR),y
					tax
					ldy		#0
					bra		:size
:whole
					printText	WHOLE_BANK
					ldx		#0
					ldy		#1
:size
					lda		#0
					printNumber	BYTE_WIDTH+1
					ldy		#MemoryRegion.Owner
					lda		(CMD_PTR),y
					beq		:system
					jsr		HEX_FIELD
					lda		(CMD_PTR)
					cmp		#MemorySpace::Main
					bne		:end
					ldy		#MemoryRegion.FirstPage
					lda		(CMD_PTR),y
					cmp		#>MEM
					bne		:end
					printText	SELF
					bra		:end
:system
					printText	SYSTEM
:end
					jmp		sys::CROUT

/* Indexed by MemorySpace. Slot zero is the fallback for a newer kernel. */
NAMES:				.text	"UNKNOWN "
					.text	"MAIN    "
					.text	"AUX     "
					.text	"MAIN LC1"
					.text	"MAIN LC2"
					.text	"MAIN LC*"
					.text	"AUX LC1 "
					.text	"AUX LC2 "
					.text	"AUX LC* "
					.text	"AUX BANK"
					.assert	.pc-NAMES == (MemorySpace::AuxBank+1)*NAME_WIDTH
WHOLE_BANK:			.cstr	" ALL    "
SYSTEM:				.cstr	" SYSTEM"
SELF:				.cstr	" MEM"
				}

/**
 * Prints a space and a dollar-prefixed byte.
 * @in A - Value to print.
 */
HEX_FIELD:
				pha
				lda		#' '
				jsr		sys::COUT
				lda		#'$'
				jsr		sys::COUT
				pla
				jmp		sys::PRBYTE
