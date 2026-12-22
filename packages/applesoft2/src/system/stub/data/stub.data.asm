/* Main RAM after the stub code. The installer copies this page to initialize the dispatch table. */
				.segment	STUBDATA
ARGA:			.ds		1				; the program's address, kept while the stacks change
ARGX:			.ds		1
MAINS:			.ds		1				; the caller's stack pointer
AUXS:			.ds		1				; the runtime's stack pointer while CALLMAIN runs
AUXVEC:			.dw		0				; the aux code's address, written and read in the aux copy
ZBUF:			.ds		sys::ZP_LEN		; the zero page's copy, in transit

				.include	"dispatch-table.asm"

				.if		VM_MEMORY_MAP
					.assert	.pc <= shell::MAP_COMMAND, "stub data runs into the command name"
				.else
					.assert	.pc <= resident::PENDLEN, "stub data runs into pending input"
				.end
