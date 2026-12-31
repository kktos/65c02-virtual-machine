/*
 * Fixed entry addresses and selectors for the main-RAM stub.
 * Set LCVECTORADDR to the entry address in aux LC bank 1 before calling LCENTERADDR from main RAM.
 * LCENTERADDR passes A/X to the entry with aux zero page and stack and interrupts masked.
 * The entry returns with RTS. The vector is shared, so set it before each entry.
 */
				.once

				.include	"../../includes/stub.entrypoints.asm"
				.include	"../../includes/stub.intf.asm"

StubDispatch	.equ	STUB+StubEntrypoints.Dispatch	; JSR followed by a one-byte selector
LCENTERADDR		.equ	STUB+StubEntrypoints.LCEnter
LCVECTORADDR	.equ	STUB+StubEntrypoints.LCVector
StubRegisterService	.equ	STUB+StubEntrypoints.RegisterService	; JSR with the descriptor pointer in A/X

/*
 * The crossing to aux RAM. The aux code is entered with RAMRD and RAMWRT on, ALTZP off (main's zero page and stack),
 * the interrupts masked. It leaves by a JMP to AUXLEAVEADDR with the stack as it found it, which returns from the
 * JSR to AUXENTERADDR with the caller's flags and the aux code's A, X and Y. The stub owns $BC00-$BEFF in aux RAM too.
 */
AUXENTERADDR	.equ	STUB+StubEntrypoints.AuxEnter	; JSR with A/X holding the aux code's address
AUXLEAVEADDR	.equ	STUB+StubEntrypoints.AuxLeave	; JMP from the aux code
