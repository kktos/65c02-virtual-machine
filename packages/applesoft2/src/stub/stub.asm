/*
 * Applesoft2's stub, in main RAM (it stays visible whichever of the ROM and the card is mapped):
 *   DISPATCHADDR   JSR followed by a selector for ROM, RAM and language-card services
 *   LCENTERADDR    JSR with A/X = the fast program address. Switches to the aux zero page, stack and card for the runtime.
 *                  Interrupts are masked while it runs because ProDOS' handler is in the main card.
 * The monitor's zero page ($20-$39: window, cursor, CSW, KSW) is the caller's: copied to the aux zero page on entry
 * and back on exit. The rest of the aux zero page is the runtime's own and lasts between calls (CONT).
 * The ROM routines raise no error of their own here (the hi-res graphics): a routine that can goes in guarded.
 */

				.segment	STUBTABLE
				.include	"dispatch-table.asm"

				.if		VM_MEMORY_MAP
/* The region names are in aux bank 2. Restore the main stack and ROM before entering ProDOS. */
QUITCMD:
					php
					sei
					io::useAuxZPLC
					io::useLCBank2
					delRegions	lister::MAP_SHELL, lister::MAP_STUB, lister::MAP_STUBDATA, lister::MAP_SHELLARGS, lister::MAP_DIRBUF, lister::MAP_IOBUF, lister::MAP_RUNTIME, lister::MAP_LISTER, lister::MAP_MONITOR
					io::useROM
					io::useMainZPLC
					plp
					jmp		resident::QUITCMD
				.end

/* Disk loads can use the BASIC command's memory while it is inactive. */
READFILEDATA:
				stz		resident::READPARMS.transferred
				stz		resident::READPARMS.transferred+1
				prodos::READ	resident::READPARMS
				stz		resident::READERR
				bcc		:check
				sta		resident::READERR
:check
				lda		resident::DEST+1
				cmp		#>ESTK
				bcs		:done
				lda		resident::READPARMS.transferred
				ora		resident::READPARMS.transferred+1
				beq		:done
				clc
				lda		resident::DEST
				adc		resident::READPARMS.transferred
				tax
				lda		resident::DEST+1
				adc		resident::READPARMS.transferred+1
				cmp		#>BASIC_WORKSPACE
				bcc		:done
				bne		:invalidate
				cpx		#<BASIC_WORKSPACE
				beq		:done
				bcc		:done
:invalidate
				stz		resident::READY
:done
				rts

				.segment	STUB
				.assert	.pc == DISPATCHADDR
				jmp		DISPATCH
				.assert	.pc == LCENTERADDR
				jmp		LCENTER

LCENTER:
				php
				sei
				sta		ARGA
				stx		ARGX
				jsr		:saveZP
				tsx
				stx		MAINS
				io::useAuxZPLC
				ldx		#sys::ZP_LEN-1
:zp
				lda		ZBUF,x
				sta		sys::ZP_FIRST,x
				dex
				bpl		:zp
				ldx		#STACKTOP
				txs
				io::useLCBank1
				lda		ARGA
				ldx		ARGX
				jsr		LC_ORG			; START
				io::useROM
				jsr		:saveZP
				io::useMainZPLC
				ldx		#sys::ZP_LEN-1
:back
				lda		ZBUF,x
				sta		sys::ZP_FIRST,x
				dex
				bpl		:back
				ldx		MAINS
				txs
				plp
				rts

:saveZP
				ldx		#sys::ZP_LEN-1
:copy
				lda		sys::ZP_FIRST,x
				sta		ZBUF,x
				dex
				bpl		:copy
				rts

; Service::RomGet runs this RAM routine with the ROM mapped.
ROMGET:
				lda		(SA),y
				rts

				.include	"dispatcher.asm"
STUBEND:

/* the variables: the page after the code, in main RAM. The segment is not in the file (the linker script leaves it out) */
				.segment	STUBDATA
ARGA:			.ds		1				; the program's address, kept while the stacks change
ARGX:			.ds		1
MAINS:			.ds		1				; the caller's stack pointer
AUXS:			.ds		1				; the runtime's, while the command line's hook is in the main world (resident.asm, CALLMAIN)
ZBUF:			.ds		sys::ZP_LEN		; the zero page's copy, in transit
