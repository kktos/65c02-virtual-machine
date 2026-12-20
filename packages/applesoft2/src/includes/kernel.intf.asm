				.once
				.include	"stub.intf.asm"

				.enum	KernelService { LoadProgram = $20 }

/*
 * LoadProgram loads a ProDOS BIN at its file address in the BASIC program area.
 * A/X = low/high address of a length-prefixed pathname in main RAM.
 * C clear: A/X = low/high address of the loaded file.
 * C set: an error was printed. The previous program is invalidated if a read could overwrite it.
 * Call with main zero page and stack selected and the monitor ROM mapped.
 */
