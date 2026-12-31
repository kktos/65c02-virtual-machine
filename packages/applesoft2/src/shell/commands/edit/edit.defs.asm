/* What BIN/EDIT and EDIT.AUX share. */

/* The editor's zero page: main RAM's (ALTZP stays off in aux), saved by BIN/EDIT around the editor and restored. */
EDIT_ZP			.equ	$E0
EDIT_ZP_SIZE	.equ	$20

/* Aux RAM: EDIT.AUX's code and data from the segment's start, then the gap buffer up to the compiler's scratch. */
AUX_SCRATCH		.equ	$9000			; the compiler's (phase 3), up to the stub's pages (STUB_FIRST_PAGE)
				.assert	AUX_SCRATCH < STUB_FIRST_PAGE, "the scratch area ends under the stub's pages"

/* EDIT.AUX returns a request to BIN/EDIT in Y through the stub. */
				.enum	EditRequest { Exit, Save }
