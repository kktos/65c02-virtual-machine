				.segment	RELOCATOR { start: prodos::SYSTEM_ORG, size: 0 }
				.segment	CLI { start: $A000, size: 0 }
				.segment	LISTER { start: LISTER, size: 0 }
				.segment	STUB { start: STUB, size: 0, banksize: $100 }
				.segment	RUNTIME { start: LC_ORG, size: 0 }
				.segment	STUBDATA { start: STUBVARS, size: 0, banksize: $100 }	; the stub's variables: main RAM, not in the file
				.segment	WORKSPACE { start: ESTK-PAGE_SIZE, size: PAGE_SIZE }
