				.once

/* BASIC-owned services, available while the BASIC command is active. */
				.enum	Service { Workspace = 1, RomGet, CallMain, ListForEdit, ProgramChanged }
				.enum	WorkspaceField { Banks = 0, Header, IntegerBank, StringBank, ArrayBank }
				.enum	EditListing { Ready = 0, NeedPrompt }
				.enum	ProgramChange { Where = 0, Commit }

/*
 * ListForEdit lists the loaded program from the BASIC prompt. With no program it emits nothing.
 * A/X = the main-RAM output routine (low/high), called with aux zero page and stack and interrupts masked.
 * The routine accepts a high-bit-set character in A, preserves X and Y, and sets carry to stop after the line.
 * On return C is clear and A is EditListing. The dispatcher sets C if BASIC is inactive.
 *
 * ProgramChanged lets a command write the program in place of BASIC's (EDIT's save), Y = a ProgramChange:
 *   - Where: A/X = where the program goes (the loaded one's address, or the default one with none), Y = the page its
 *     end must stay at or below (the variable banks' default base). CMD_PTR holds the existing image handle or zero;
 *   - Commit: a program was written at A/X: it is the loaded one and its variables must be made again (no CONT).
 * Where checks slot and handle capacity for a first save. BASIC commits the extent under the owner of the BASIC invocation.
 * Carry is set for an unsupported request, unavailable capacity, invalid extent or inactive BASIC.
 */

/* The installed runtime, lister and system region names in auxiliary language-card RAM. */
RUNTIME_ORG		.equ	$D000			; bank 1
LISTER_ORG		.equ	$D000			; bank 2, starting with BASIC_RUNTIME_VERSION
MAPNAMES_ORG	.equ	$DF00			; bank 2
BASIC_RUNTIME_VERSION	.equ	6		; installed AUX LC image ABI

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

/* Compiled program format version, also shown in the system's startup banner. */
				.define	fastFormat as JSON from "../lib/fast-form/fast-format.json"
MAGIC0			.equ	$A2				; a fast-form program's first byte
MAGIC1			.equ	fastFormat.version
