				.once
				.include	"stub.intf.asm"

				.enum	KernelService { LoadProgram = $20, MarkCommandFailed }
				.enum	LoadErrorSource { ProDOS = 0, Kernel }
				.enum	LoadError { InvalidPath = 0, NotBinary, AddressOutOfRange, TooLarge }

/*
 * LoadProgram loads a ProDOS BIN at its file address in the BASIC program area.
 * A/X = low/high address of a length-prefixed pathname in main RAM.
 * C clear: A/X = low/high address of the loaded file.
 * C set: A = error code (ProDOS MLI or LoadError), X = LoadErrorSource. No diagnostic is printed.
 * The previous program is invalidated if a read could overwrite it.
 * Call with main zero page and stack selected and the monitor ROM mapped.
 *
 * MarkCommandFailed records a command failure for the active SHELL statement.
 * It takes no arguments and preserves A, X, Y and carry.
 */
