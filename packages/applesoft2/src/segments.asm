
				.segment	RELOCATOR { start: prodos::SYSTEM_ORG, size: 0 }
				.segment	BASIC { start: BASIC_ORG, size: 0 }
				.segment	RESIDENT { start: SHELL_ORG, size: 0 }
				.segment	LISTER { start: $D000, size: 0 }
				.segment	RUNTIME { start: $D000, size: 0 }
				.segment	STUB { start: $BD00, size: 0, banksize: $100 }
				.segment	STUBHELPERS { start: $BC00, size: 0, banksize: $100 }
				.segment	STUBDATA { start: $BE00, size: 0, banksize: PAGE_SIZE }
