/* Main RAM after the stub code. The installer copies this page to initialize the dispatch table. */
				.segment	STUBDATA
STUBVARS:
				.namespace	stub
ARGA:			.ds		1				; the program's address, kept while the stacks change
ARGX:			.ds		1
MAINS:			.ds		1				; the caller's stack pointer
AUXS:			.ds		1				; the runtime's stack pointer while CALLMAIN runs
ZBUF:			.ds		sys::ZP_LEN		; the zero page's copy, in transit

				.include	"dispatch-table.asm"

				.end	namespace

				.if		VM_MEMORY_MAP
					.assert	.pc <= shell::MAP_COMMAND, "stub data runs into the command name"
				.else
					.assert	.pc <= resident::PENDLEN, "stub data runs into pending input"
				.end

LIST_LINE_SIZE	.equ	2

/* TODO: Only BASIC uses DIRECT and the LIST range. Find a way to keep them out of STUBDATA. */
DIRECT:			.ds		1				; the mode the caller sets before LCENTERADDR (zero for RUN)
DIRECT_FIRST:	.ds		LIST_LINE_SIZE	; the first line number in the LIST range
DIRECT_LAST:	.ds		LIST_LINE_SIZE	; the last line number in the LIST range

				.if		VM_MEMORY_MAP
HIMEM_MARK_PAGE		.equ	ADD_REGION_ADDR+1	; the marker's page: the address' high byte

/* HIMEM on the memory map: a marker (size 0) at HIMEMPAGE, moved each time it is set again. Keeps X and Y. */
MARKHIMEM:
					lda		resident::HIMEMPAGE
					sta		:mark+HIMEM_MARK_PAGE
:mark
					addMemRegion	MAP_HIMEM, 0, 0, VM_MAIN_BANK
					rts
MAP_HIMEM:			.cstr	"HIMEM"

					.assert	.pc <= shell::MAP_COMMAND, "stub data runs into the command name"
				.end
