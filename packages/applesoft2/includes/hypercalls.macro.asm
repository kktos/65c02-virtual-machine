				.macro	addMemRegion(filename, addr, len, bank) {
					BRK
					.db		$03
					.dw		addr
					.dw		len
					.dw		filename
					.dw		bank
				}
