/*
 * Fixed entry addresses and selectors for the main-RAM stub.
 * The banked services use the runtime's aux zero page and stack.
 */
				.once
STUBBASE		.equ	$BC00			; the stub's first page: shell helpers
STUB			.equ	STUBBASE+$100	; the stub's code: the second of three pages below ProDOS' global page $BF00
MODE_LIST		.equ	1
MODE_DIRECT		.equ	2

DISPATCHADDR	.equ	STUB			; JSR followed by a one-byte selector
LCENTERADDR		.equ	STUB+3			; JSR with A/X holding the fast program address

; Y selectors for Service::Workspace. Keep their order in the address table in resident/resident.asm.
				.enum	WorkspaceField { Banks = 0, Header, IntegerBank, StringBank, ArrayBank }

/* Call the runtime with the program address in A/X, optionally loaded from a 16-bit pointer. */
				.macro	callstub ...pointer
					.assert	.len(pointer) <= 1, "callstub takes at most one program pointer"
					.if		.len(pointer) == 1
						lda		pointer[0]
						ldx		pointer[0]+1
					.end
					jsr		LCENTERADDR
				.end

; Machine-code extensions use $12 for workspace lookup.
				.enum	Service {
					HGR1 = 0, HGR2, HPOSN, HPLOT0, HGLIN, DRAW0, XDRAW0,
					LOG, SQR, EXP, RND, COS, SIN, TAN, ATN, FOUT,
					ListFout, List, Workspace = $12, RomGet
				}

				.macro	dispatch selector
					jsr		DISPATCHADDR
					.db		selector
				.end
