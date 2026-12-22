/*
 * Fixed entry addresses and selectors for the main-RAM stub.
 * The banked services use the runtime's aux zero page and stack.
 */
				.once

				.include	"../../includes/stub.entrypoints.asm"
				.include	"../../includes/stub.intf.asm"

StubDispatch	.equ	STUB+StubEntrypoints.Dispatch	; JSR followed by a one-byte selector
LCENTERADDR		.equ	STUB+StubEntrypoints.LCEnter	; JSR with A/X holding the fast program address
StubRegisterService	.equ	STUB+StubEntrypoints.RegisterService	; JSR with the descriptor pointer in A/X

/*
 * The crossing to aux RAM. The aux code is entered with RAMRD and RAMWRT on, ALTZP off (main's zero page and stack),
 * the interrupts masked. It leaves by a JMP to AUXLEAVEADDR with the stack as it found it, which returns from the
 * JSR to AUXENTERADDR with the caller's flags and the aux code's A, X and Y. The stub owns $BC00-$BEFF in aux RAM too.
 */
AUXENTERADDR	.equ	STUB+StubEntrypoints.AuxEnter	; JSR with A/X holding the aux code's address
AUXLEAVEADDR	.equ	STUB+StubEntrypoints.AuxLeave	; JMP from the aux code


/* Call the runtime with the program address in A/X, optionally loaded from a 16-bit pointer. */
				.macro	callstub ...pointer
					.assert	.len(pointer) <= 1, "callstub takes at most one program pointer"
					.if		.len(pointer) == 1
						lda		pointer[0]
						ldx		pointer[0]+1
					.end
					jsr		LCENTERADDR
				.end
