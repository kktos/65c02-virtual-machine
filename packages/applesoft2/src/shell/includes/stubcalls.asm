/*
 * Fixed entry addresses and selectors for the main-RAM stub.
 * The banked services use the runtime's aux zero page and stack.
 */
				.once
STUBBASE		.equ	$BC00			; the stub's first page: shell helpers
STUB			.equ	STUBBASE+$100	; the stub's code: the second of three pages below ProDOS' global page $BF00

				.include	"../../includes/stub.intf.asm"

DISPATCHADDR	.equ	STUB			; JSR followed by a one-byte selector
LCENTERADDR		.equ	STUB+3			; JSR with A/X holding the fast program address
REGISTERSERVICEADDR	.equ	STUB+6		; JSR with slot in Y and descriptor pointer in A/X


/* Call the runtime with the program address in A/X, optionally loaded from a 16-bit pointer. */
				.macro	callstub ...pointer
					.assert	.len(pointer) <= 1, "callstub takes at most one program pointer"
					.if		.len(pointer) == 1
						lda		pointer[0]
						ldx		pointer[0]+1
					.end
					jsr		LCENTERADDR
				.end
