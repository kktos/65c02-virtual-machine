VM_MAIN_BANK	.equ	0
/* VM memory map banks are 64K banks. Both aux language card banks are in aux RAM. */
VM_AUX_BANK		.equ	1

ADD_REGION_ADDR	.equ	2
ADD_REGION_LEN	.equ	4

				.macro	addMemRegion(filename, addr= 0, len= 0, bank= 0) {
					BRK
					.db		$03
					.dw		addr
					.dw		len
					.dw		filename
					.dw		bank
				}
				.macro	delRegions(...list) {
					brk
					.db		$04
					.db		.len(list)

					.for	name of list as idx {
						.if		.type(name) == "string"
							.dw		.label("region" + .str(idx))
						.else
							.dw		name
						.end
					}

					bra		:+

					.for	name of list as idx {
						.if		.type(name) == "string"
							.let	"region" + .str(idx) = *
							.cstr	name
						.end
					}

:
				}

				.macro	delRegion(name) {
					brk
					.db		$05
					.dw		name
				}
