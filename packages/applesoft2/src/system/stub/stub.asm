/*
 * Applesoft2's stub, in main RAM (it stays visible whichever of the ROM and the card is mapped):
 *   DISPATCHADDR   JSR followed by a selector for ROM, RAM and language-card services
 *   LCENTERADDR    JSR with A/X = the fast program address. Switches to the aux zero page, stack and card for the runtime.
 *                  Interrupts are masked while it runs because ProDOS' handler is in the main card.
 *   REGISTERSERVICEADDR  JSR with Y = slot and A/X = descriptor address (low/high).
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
					delRegions	regions::MAP_SHELL, regions::MAP_STUB, regions::MAP_STUBDATA, regions::MAP_SHELLARGS, regions::MAP_DIRBUF, regions::MAP_IOBUF, regions::MAP_RUNTIME, regions::MAP_LISTER, regions::MAP_MONITOR, shell::MAP_HIMEM
					io::useROM
					io::useMainZPLC
					plp
					jmp		resident::QUITCMD
				.end

READFILEDATA:
				stz		resident::READPARMS.transferred
				stz		resident::READPARMS.transferred+1
				prodos::READ	resident::READPARMS
				stz		resident::READERR
				bcc		:done
				sta		resident::READERR
:done
				rts

/* Check a relocatable command header and compute the table start and file end for the shell. */
RELOCBOUNDS:
				lda		resident::READPARMS.transferred+1
				bne		:header
				lda		resident::READPARMS.transferred
				cmp		#RELOC_HEADER+2	; at least one code byte and the table terminator
				bcc		:bad
:header
				lda		(resident::PTR)
				cmp		#RELOC_TRAP
				bne		:bad

				ldy		#RELOC_VERSION_AT
				lda		(resident::PTR),y
				cmp		#RELOC_VERSION
				bne		:bad

				ldy		#RELOC_TABLE_AT
				lda		(resident::PTR),y
				sta		resident::NUM
				cmp		#RELOC_HEADER+1
				iny
				lda		(resident::PTR),y
				bne		:table
				bcc		:bad
:table
				clc
				adc		resident::DEST+1
				sta		resident::NUM+1	; absolute start of the table
				bcs		:bad

				lda		resident::DEST+1
				adc		resident::READPARMS.transferred+1
				sta		resident::READPARMS.request+1	; page of EOF, using transferred as its low byte
				rts						; EOF is in main RAM, so ADC leaves carry clear
:bad
				sec
				rts

/* Claim slot Y with the descriptor at A/X (low/high), in main RAM. Keeps Y, uses resident::PTR.
 * C is clear on success, set if the slot is occupied or out of range, or the handler is zero.
 */
SET_SERVICE:
				cpy		#SERVICE_COUNT
				bcs		:invalid
				sta		resident::PTR
				stx		resident::PTR+1
				tya
				asl
				asl
				tax
				lda		DISPATCHTABLE+ServiceEntry.Target,x
				ora		DISPATCHTABLE+ServiceEntry.Target+1,x
				bne		:invalid

				phy
				ldy		#ServiceDescriptor.Target+1
				lda		(resident::PTR),y
				ora		(resident::PTR)
				beq		:empty
				lda		CURRENT_OWNER
				sta		DISPATCHTABLE+ServiceEntry.Owner,x
				ldy		#ServiceDescriptor.Flags
				lda		(resident::PTR),y
				sta		DISPATCHTABLE+ServiceEntry.Flags,x
				dey
				lda		(resident::PTR),y
				sta		DISPATCHTABLE+ServiceEntry.Target+1,x
				lda		(resident::PTR)
				sta		DISPATCHTABLE+ServiceEntry.Target,x
				ply
				clc
				rts
:empty
				ply
:invalid
				sec
				rts

/* A child can call its parent's services. Release just the child's slots when it returns. */
CALLCOMMAND:
				inc		CURRENT_OWNER
				lda		shell::SHELLARGLEN
				ldx		#<shell::SHELLARGS
				ldy		#>shell::SHELLARGS
				jsr		resident::BINCALL
				tay
				lda		CURRENT_OWNER
				ldx		#0
:scan
				cmp		DISPATCHTABLE+ServiceEntry.Owner,x
				bne		:next
				stz		DISPATCHTABLE+ServiceEntry.Target,x
				stz		DISPATCHTABLE+ServiceEntry.Target+1,x
				stz		DISPATCHTABLE+ServiceEntry.Flags,x
				stz		DISPATCHTABLE+ServiceEntry.Owner,x
:next
				inx
				inx
				inx
				inx
				cpx		#SERVICE_COUNT*.size(ServiceEntry)
				bcc		:scan
				dec		CURRENT_OWNER
				tya
				rts

/* Finish BLOAD and BRUN outside the command image, which the binary can overwrite. */
BINRUN:
				jsr		resident::LOADFILE
				bcs		BINDONE
				jsr		resident::BINCALL
				bra		BINDONE
BINLOAD:
				jsr		resident::LOADFILE
BINDONE:
				lda		#0
				rts

				.segment	STUB
/* Fixed entries (shell/includes/stubcalls.asm). */
				jmp		DISPATCH
				.assert	.pc == .segment("STUB").start+3, "LCENTERADDR (shell/includes/stubcalls.asm) is the stub's second entry"
				jmp		LCENTER
				.assert	.pc == .segment("STUB").start+6, "REGISTERSERVICEADDR is the stub's third entry"
				jmp		SET_SERVICE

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

				.include	"dispatcher.asm"
STUBEND:
