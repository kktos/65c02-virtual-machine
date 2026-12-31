/*
 * Applesoft2's stub, in main RAM (it stays visible whichever of the ROM and the card is mapped):
 *   DISPATCHADDR   JSR followed by a selector for ROM, RAM and language-card services
 *   LCENTERADDR    JSR with client arguments in A/X. Switches to aux zero page, stack and language-card bank 1.
 *                  Interrupts are masked while it runs because ProDOS' handler is in the main card.
 *   REGISTERSERVICEADDR  JSR with A/X = a ServiceDescriptor's address (low/high): registers the service under its id.
 *   AUXENTERADDR   JSR with A/X = code in aux RAM ($0200-$BBFF): runs it, RAMRD and RAMWRT on. It ends by a JMP to
 *                  AUXLEAVEADDR, which returns from the JSR. The relocator copies the stub's pages to aux RAM too, so
 *                  that both halves of the crossing are at the same address in main and aux.
 * The monitor's zero page ($20-$39: window, cursor, CSW, KSW) is the caller's: copied to the aux zero page on entry
 * and back on exit. The rest of the aux zero page is the client's own and lasts between calls.
 * The ROM routines raise no error of their own here (the hi-res graphics): a routine that can goes in guarded.
 */
				.namespace	stub

				.segment	STUB

/* Fixed entries (shell/includes/stub.calls.asm). */
ENTRYPOINTS
				.res	StubEntrypoints {
					Dispatch:		{ Target: DISPATCH },
					LCEnter:		{ Target: LCENTER },
					RegisterService: { Target: resident::REGISTER_SERVICE },
					AuxEnter:		{ Target: AUXENTER },
					AuxLeave:		{ Target: AUXLEAVE },
					LCVector:		LC_IDLE
				}
				.assert	ENTRYPOINTS == STUB, "the entrypoints must sit at STUB"

/** Returns when LCEnter is called with the boot vector. */
LC_IDLE:
				rts

/**
 * Calls the client entry in aux language-card bank 1 with aux zero page and stack.
 * @in A,X - Client arguments, passed through to the entry.
 */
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
				jsr		:enter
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

:enter
				jmp		(ENTRYPOINTS+StubEntrypoints.LCVector)

:saveZP
				ldx		#sys::ZP_LEN-1
:copy
				lda		sys::ZP_FIRST,x
				sta		ZBUF,x
				dex
				bpl		:copy
				rts

				.include	"dispatcher.asm"

				.include	"data/stub.data.asm"
				.include	"stub.helpers.asm"
				.include	"aux.crossing.asm"

STUBEND:
				.end	namespace
