				.once

/* BASIC-owned services, available while the BASIC command is active. */
				.enum	Service { Workspace = 1, RomGet, CallMain, ListForEdit }
				.enum	WorkspaceField { Banks = 0, Header, IntegerBank, StringBank, ArrayBank }
				.enum	EditListing { Ready = 0, NeedPrompt }

/*
 * ListForEdit lists the loaded program from the BASIC prompt. With no program it emits nothing.
 * A/X = the main-RAM output routine (low/high), called with aux zero page and stack and interrupts masked.
 * The routine accepts a high-bit-set character in A, preserves X and Y, and sets carry to stop after the line.
 * On return C is clear and A is EditListing. The dispatcher sets C if BASIC is inactive.
 */

/* BASIC's runtime entry and the system's region names in auxiliary language-card RAM. */
RUNTIME_ORG		.equ	$D000			; bank 1
MAPNAMES_ORG	.equ	$DF00			; bank 2

/* Compiled program format version, also shown in the system's startup banner. */
				.define	fastFormat as JSON from "../shell/commands/basic/runtime/core/fast-format.json"
MAGIC1			.equ	fastFormat.version
