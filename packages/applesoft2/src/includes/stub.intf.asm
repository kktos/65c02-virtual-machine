				.once
SHELL_SERVICES	.equ	10				; the shell's own slots (selectors 0 to 9)
COMMAND_SERVICES	.equ	6			; the slots after them, free for the services the commands register
SERVICE_COUNT	.equ	SHELL_SERVICES+COMMAND_SERVICES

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

/* The dispatch table, one member per slot, in the order of the IDS array that gives each slot's id. The shell's
   services come first, then the slots the commands register into. Call is the slot the dispatcher fills from the
   inline operands of ShellService::Call. */
				.struct	ServiceTable {
					Usage			.res	ServiceEntry
					AtEnd			.res	ServiceEntry
					ReadInt			.res	ServiceEntry
					ReadPath		.res	ServiceEntry
					ReadWord		.res	ServiceEntry
					LoadProgram		.res	ServiceEntry
					MarkFailed		.res	ServiceEntry
					Execute			.res	ServiceEntry
					PrintNumber		.res	ServiceEntry
					Call			.res	ServiceEntry
					Free			.res	ServiceEntry[SERVICE_COUNT-SHELL_SERVICES]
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
