				.once

/* BASIC's runtime entry and the system's region names in auxiliary language-card RAM. */
RUNTIME_ORG		.equ	$D000			; bank 1
MAPNAMES_ORG	.equ	$DF00			; bank 2

/* Compiled program format version, also shown in the system's startup banner. */
				.define	fastFormat as JSON from "../shell/commands/basic/runtime/core/fast-format.json"
MAGIC1			.equ	fastFormat.version
