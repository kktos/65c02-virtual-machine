/*
 * Applesoft2's stub, in main RAM (it stays visible whichever of the ROM and the card is mapped):
 *   LCENTER    JSR LCENTER with A/X = the fast program: switches to the aux zero page, stack and card, runs the runtime,
 *              switches back, RTS. Interrupts are masked while the runtime runs (ProDOS' handler is in the main card).
 *   ROMGET     A = the ROM's byte at (SA),y (the error messages)
 *   WORKSPACEADDR  Y = workspace field, returns its address in A/X
 *   DISPATCHENTRY  inline selector for ROM, RAM and language-card services
 * The monitor's zero page ($20-$39: window, cursor, CSW, KSW) is the caller's: copied to the aux zero page on entry
 * and back on exit. The rest of the aux zero page is the runtime's own and lasts between calls (CONT).
 * The ROM routines raise no error of their own here (the hi-res graphics): a routine that can goes in guarded.
 */

LCENTER:
				php
				sei
				sta		ARGA
				stx		ARGX
				ldx		#sys::ZP_LEN-1
:in
				lda		sys::ZP_FIRST,x
				sta		ZBUF,x
				dex
				bpl		:in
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
				ldx		#sys::ZP_LEN-1
:save
				lda		sys::ZP_FIRST,x
				sta		ZBUF,x
				dex
				bpl		:save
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

				.assert	.pc <= ROMGET, "LCENTER grew over ROMGET"
				.org	ROMGET
				io::useROM
				lda		(SA),y
				.assert	.pc == LCBACK, "LCBACK moved"
				io::useLCBank1
				rts

				.assert	.pc <= WORKSPACEADDR, "LCBACK grew over WORKSPACEADDR"
				.org	WORKSPACEADDR
				jmp		cli::GETWORKSPACEADDR
				.assert	.pc <= DISPATCHADDR, "WORKSPACEADDR grew over the dispatcher"
				.org	DISPATCHADDR
				.include	"dispatcher.asm"
STUBEND:

/* the variables: the page after the code, in main RAM. The segment is not in the file (the linker script leaves it out) */
				.segment	STUBDATA
ARGA:			.ds		1				; the program's address, kept while the stacks change
ARGX:			.ds		1
MAINS:			.ds		1				; the caller's stack pointer
AUXS:			.ds		1				; the runtime's, while the command line's hook is in the main world (cli.asm, CALLMAIN)
ZBUF:			.ds		sys::ZP_LEN		; the zero page's copy, in transit
				.org	DIRECT			; (the command line's LIST range: core/stubcalls.asm)
				.ds		4
