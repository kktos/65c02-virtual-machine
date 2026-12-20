
				.segment	RELOCATOR { start: $2000, size: 0 }
				.segment	MAPNAMES { start: MAPNAMES_ORG, size: 0 }
				.segment	SHELL { start: $AC00, size: 0 }
				.segment	RESIDENT { start: $B000, size: 0 }
				.segment	ALIASOVERLAY { start: $B600, size: 0 }
				.segment	STUBHELPERS { start: $BC00, size: 0, banksize: $100 }
				.segment	STUB { start: $BD00, size: 0, banksize: $100 }
				.segment	STUBDATA { start: $BE00, size: 0, banksize: $100 }
