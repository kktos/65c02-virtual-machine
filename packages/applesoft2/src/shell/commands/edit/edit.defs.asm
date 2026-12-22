/* What BIN/EDIT and EDIT.AUX share. */

/* The editor's zero page: main RAM's (ALTZP stays off in aux), saved by BIN/EDIT around the editor and restored. */
EDIT_ZP			.equ	$E0
EDIT_ZP_SIZE	.equ	$10

/* Aux RAM: EDIT.AUX's code and data from the segment's start, then the gap buffer up to the compiler's scratch. */
AUX_SCRATCH		.equ	$9000			; the compiler's (phase 3), up to $BFFF, but for the crossing page
				.assert	CROSSING_PAGE >= AUX_SCRATCH, "the crossing page is in the scratch area, out of the gap buffer"
