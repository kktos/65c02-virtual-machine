				.once
				.include	"../lib/fast-form/version.asm"

/* BASIC-owned services, available while the BASIC command is active. */
				.enum	Service { Workspace = 1, RomGet, CallMain, ListForEdit, ProgramChanged }
				.enum	WorkspaceField { Banks = 0, Header, IntegerBank, StringBank, ArrayBank }
				.enum	EditListing { Ready = 0, NeedPrompt }
				.enum	ProgramChange { Where = 0, Resize = 2 }	; selector 1 was the legacy post-write commit

/*
 * ListForEdit lists the loaded program from the BASIC prompt. With no program it emits nothing.
 * A/X = the main-RAM output routine (low/high), called with aux zero page and stack and interrupts masked.
 * The routine accepts a high-bit-set character in A, preserves X and Y, and sets carry to stop after the line.
 * On return C is clear and A is EditListing. The dispatcher sets C if BASIC is inactive.
 *
 * ProgramChanged lets EDIT replace BASIC's program while BASIC is at its prompt. Y selects:
 *   - Where: A/X = the target byte address (current program or the default).
 *   - Resize: A/X = the measured byte size. BASIC claims or resizes the program under its own owner.
 * On Resize success EDIT must immediately emit the measured program. BASIC resets its continuation.
 * Carry is set on failure, preserving the previous program, claim and continuation.
 */

/* The installed runtime and lister in auxiliary language-card RAM. */
RUNTIME_ORG		.equ	$D000			; bank 1
LISTER_ORG		.equ	$D000			; bank 2, starting with BASIC_RUNTIME_VERSION
BASIC_RUNTIME_COMPONENT	.equ	1		; slot zero was used by kernels without the public LC vector
BASIC_RUNTIME_VERSION	.equ	7		; installed AUX LC image ABI

/* The public entry is in the shared part of the auxiliary language card. */
BASIC_RUNTIME_MLI	.equ	$F7F3
				.enum	BasicRuntimeCall { ListText = 0 }
				.enum	BasicRuntimeError { BadCall = 1, BadParamCount, OutputFull }

/* ListText lists the whole compiled program at Program to Sink. Both addresses are in main RAM.
   The sink receives a high-bit-set character in A, preserves X/Y and sets C when full. */
BASIC_LIST_TEXT_PARAM_COUNT	.equ	2
				.struct	BasicListTextParams {
					Count			.byte	BASIC_LIST_TEXT_PARAM_COUNT
					Program			.word	0
					Sink			.word	0
				}

/**
 * Calls the installed BASIC runtime. The inline operands and parameter block use the caller's RAMRD mapping.
 * Select aux zero page, stack and LC RAM, and mask interrupts before calling. Call only when the BASIC runtime
 * is idle, since the functions use its aux zero page as scratch. The runtime restores the RAMRD, RAMWRT and LC
 * bank selections. The LC write latch is unspecified on return.
 * @param function - A BasicRuntimeCall selector.
 * @param params - Address of the parameter block.
 * @out C - Clear on success or set on error.
 * @out A - Zero on success or a BasicRuntimeError code.
 */
				.macro	basicRuntimeCall function, params
					jsr		BASIC_RUNTIME_MLI
					.db		function
					.dw		params
				.end
