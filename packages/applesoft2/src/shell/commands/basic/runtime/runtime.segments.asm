				.segment	LISTER { start: LISTER_ORG, size: 0 }
				.segment	RUNTIME { start: RUNTIME_ORG, size: 0 }
				.segment	RUNTIMEAPI { start: $DC00, size: 0 }

RUNTIME_API_ORG	.equ	.segment("RUNTIMEAPI").start

WORKPTR			.equ	$DC				; aux zero-page pointer to BASIC's workspace in main RAM

				.segment	WORKSPACE { reloc: true }
				.segment	WORKSPACE
BASIC_WORKSPACE:	.res	PAGE_SIZE
ESTK:			.res	PAGE_SIZE
CSTK:			.res	PAGE_SIZE
				.assert	.pc-BASIC_WORKSPACE == WORKSPACE_PAGES*PAGE_SIZE

RDTAB			.equ	BASIC_WORKSPACE+RuntimeWorkspace.RDTAB
RDREC			.equ	BASIC_WORKSPACE+RuntimeWorkspace.RDREC
RDLINE			.equ	BASIC_WORKSPACE+RuntimeWorkspace.RDLINE
RDMORE			.equ	BASIC_WORKSPACE+RuntimeWorkspace.RDMORE
PEND			.equ	BASIC_WORKSPACE+RuntimeWorkspace.PEND
IFIRST			.equ	BASIC_WORKSPACE+RuntimeWorkspace.IFIRST
IPTR			.equ	BASIC_WORKSPACE+RuntimeWorkspace.IPTR
IEND			.equ	BASIC_WORKSPACE+RuntimeWorkspace.IEND
INMORE			.equ	BASIC_WORKSPACE+RuntimeWorkspace.INMORE
ISTART			.equ	BASIC_WORKSPACE+RuntimeWorkspace.ISTART
IPROMPT			.equ	BASIC_WORKSPACE+RuntimeWorkspace.IPROMPT
ILINES			.equ	BASIC_WORKSPACE+RuntimeWorkspace.ILINES
STMTP			.equ	BASIC_WORKSPACE+RuntimeWorkspace.STMTP
HIMEMV			.equ	BASIC_WORKSPACE+RuntimeWorkspace.HIMEMV
BANKS_VARS_BASE	.equ	BASIC_WORKSPACE+RuntimeWorkspace.BANKS_VARS_BASE
