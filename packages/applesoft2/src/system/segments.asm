
				.include	"../includes/stub.entrypoints.asm"
				.segment	RELOCATOR { start: $2000, size: 0 }
				.segment	MAPNAMES { start: MAPNAMES_ORG, size: 0 }
				.segment	SHELL { start: $A900, size: 0 }
				.segment	RESIDENT { start: $B100, size: 0 }
				.segment	ALIASOVERLAY { start: $B600, size: 0 }
				.segment	STUBHELPERS { start: $BC00, size: 0, banksize: $100 }
				// STUB start should be a label as it is shared with the commands
				.segment	STUB { start: STUB, size: 0, banksize: $100 }
				.segment	STUBDATA { start: $BE00, size: 0, banksize: $100 }
