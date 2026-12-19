/*
 * Applesoft2's stub, in main RAM (it stays visible whichever of the ROM and the card is mapped):
 *   DISPATCHADDR   JSR followed by a selector for ROM, RAM and language-card services
 *   LCENTERADDR    JSR with A/X = the fast program address. Switches to the aux zero page, stack and card for the runtime.
 *                  Interrupts are masked while it runs because ProDOS' handler is in the main card.
 * The monitor's zero page ($20-$39: window, cursor, CSW, KSW) is the caller's: copied to the aux zero page on entry
 * and back on exit. The rest of the aux zero page is the runtime's own and lasts between calls (CONT).
 * The ROM routines raise no error of their own here (the hi-res graphics): a routine that can goes in guarded.
 */

				.segment	STUBHELPERS

STACK			.equ	$0100

				.if		VM_MEMORY_MAP
/* The region names are in aux bank 2. Restore the main stack and ROM before entering ProDOS. */
QUITCMD:
					php
					sei
					io::useAuxZPLC
					io::useLCBank2
					delRegions	regions::MAP_SHELL, regions::MAP_STUB, regions::MAP_STUBDATA, regions::MAP_SHELLARGS, regions::MAP_DIRBUF, regions::MAP_IOBUF, regions::MAP_RUNTIME, regions::MAP_LISTER, regions::MAP_MONITOR, MAP_HIMEM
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
/* The commands call these two entries by address (DISPATCHADDR, LCENTERADDR in shell/includes/stubcalls.asm): the dispatcher
 * is first, the runtime entry right behind its JMP. */
				jmp		DISPATCH
				.assert	.pc == .segment("STUB").start+3, "LCENTERADDR (shell/includes/stubcalls.asm) is the stub's second entry"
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
				ldx		#STACK-1
				txs
				io::useLCBank1
				lda		ARGA
				ldx		ARGX
				jsr		RUNTIME_ORG		; START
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
