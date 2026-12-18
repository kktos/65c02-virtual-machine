				.segment	RELOCATOR { start: prodos::SYSTEM_ORG, size: 0 }
				.segment	BASIC { start: BASIC_ORG, size: 0 }
				.segment	RESIDENT { start: SHELL_ORG, size: 0 }
				.segment	LISTER { start: LISTER, size: 0 }
				.segment	RUNTIME { start: LC_ORG, size: 0 }
				.segment	STUB { start: STUB, size: 0, banksize: $100 }
				.segment	STUBTABLE { start: STUBBASE, size: 0, banksize: $100 }	; the stub's service table, the page before its code
				.segment	STUBDATA { start: STUB+PAGE_SIZE, size: 0, banksize: $100 }	; stub variables and runtime workspace
