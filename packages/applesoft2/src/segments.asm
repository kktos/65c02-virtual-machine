				.segment	RELOCATOR { start: prodos::SYSTEM_ORG, size: 0 }
				.segment	BASIC { start: BASIC_ORG, size: 0 }
				.segment	RESIDENT { start: SHELL_ORG, size: 0 }
				.segment	LISTER { start: LISTER, size: 0 }
				.segment	STUBTABLE { start: STUBBASE, size: 0, banksize: $100 }	; the stub's service table, the page before its code
				.segment	STUB { start: STUB, size: 0, banksize: $100 }
				.segment	RUNTIME { start: LC_ORG, size: 0 }
				.segment	STUBDATA { start: STUBVARS, size: 0, banksize: $100 }	; the stub's variables: main RAM, not in the file
				.segment	WORKSPACE { start: DIRECT_LAST+2, size: 0 }	; between the LIST range and pending input
