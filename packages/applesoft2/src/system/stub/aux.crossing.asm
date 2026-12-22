				.segment	STUBHELPERS

/*
 * The crossing between main and aux RAM. Its code runs in both: after the switch on RAMRD, the next instruction is read
 * from the aux copy, at the next address. ALTZP stays off: the zero page and the stack are main's, for both sides, so
 * the RTS after the crossing back returns from the caller's JSR. The interrupts are masked in between, as ProDOS'
 * handler is in main RAM.
 */
AUXENTER:
				php
				sei
				sta		io::RAMWRTON	; the writes go to aux, the code is still read from main
				sta		AUXVEC
				stx		AUXVEC+1
				sta		io::RAMRDON		; (in aux from here)
				jmp		(AUXVEC)

AUXLEAVE:
				sta		io::RAMWRTOFF
				sta		io::RAMRDOFF	; (in main from here)
				plp
				rts
AUXEND:
