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


/* Call the runtime with the program address in A/X, optionally loaded from a 16-bit pointer. */
				.macro	callstub ...pointer
					.assert	.len(pointer) <= 1, "callstub takes at most one program pointer"
					.if		.len(pointer) == 1
						lda		pointer[0]
						ldx		pointer[0]+1
					.end
					jsr		LCENTERADDR
				.end
