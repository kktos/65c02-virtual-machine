				.once

/* Compiled program format version, also shown in the system's startup banner. */
				.define	fastFormat as JSON from "fast-format.json"
MAGIC0			.equ	$A2				; a fast-form program's first byte
MAGIC1			.equ	fastFormat.version
