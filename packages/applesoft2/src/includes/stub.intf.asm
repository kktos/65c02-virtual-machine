				.once
MAP_KEEP		.equ	%0000_0000
MAP_ROM			.equ	%1000_0000
MAP_LC1			.equ	%0100_0000
MAP_LC2			.equ	%1100_0000
RETURN_LC2		.equ	%0000_0010

/* A service is called by its id, a byte: 0 is a free slot, $01-$7F are for the commands and extensions that register
   services, $80-$FF are the kernel's and the shell's own (the ShellService and KernelService enums). The dispatch
   table's slots are the stub's business: nobody knows or chooses one. */
FREE_ID			.equ	0
SYSTEM_ID		.equ	$80

/* What a command registers: the id of the service it provides, its handler and the bank it runs in. */
				.struct	ServiceDescriptor {
					Id				.byte
					Target			.word
					Flags			.byte
				}

/* A slot of the dispatch table: the descriptor, and the command that owns it (0 for the shell's own services). */
				.struct	ServiceEntry {
					Target			.word
					Flags			.byte
					Owner			.byte
				}

/* JSR to the stub's dispatcher, followed by a one-byte selector. The commands know its address (DISPATCHADDR, defined
   before they include this file); the image, which has the segments, takes it from the STUB segment. */
				.macro	dispatch selector
					.if		.def(DISPATCHADDR)
						jsr		StubDispatch
					.else
						jsr		STUB
					.end
					.db		selector
				.end
