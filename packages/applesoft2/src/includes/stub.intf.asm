				.once
SERVICE_COUNT	.equ	32

MAP_KEEP		.equ	%0000_0000
MAP_ROM			.equ	%1000_0000
MAP_LC1			.equ	%0100_0000
MAP_LC2			.equ	%1100_0000
RETURN_LC2		.equ	%0000_0010

				.struct	ServiceDescriptor {
					Target			.word
					Flags			.byte
				}

/* JSR to the stub's dispatcher, followed by a one-byte selector. The commands know its address (DISPATCHADDR, defined
   before they include this file); the image, which has the segments, takes it from the STUB segment. */
				.macro	dispatch selector
					.if		.def(DISPATCHADDR)
						jsr		DISPATCHADDR
					.else
						jsr		.segment("STUB").start
					.end
					.db		selector
				.end
