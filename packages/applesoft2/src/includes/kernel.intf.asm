				.once
				.include	"stub.intf.asm"

				.enum	KernelService { LoadProgram = SYSTEM_ID + $20, MarkCommandFailed, GetComponent, SetComponent }
				.enum	KernelComponent { BasicRuntime }
COMPONENT_ABSENT	.equ	0
				.enum	LoadErrorSource { ProDOS = 0, Kernel }
				.enum	LoadError { InvalidPath = 0, NotBinary, AddressOutOfRange, TooLarge }

/*
 * LoadProgram loads a ProDOS BIN at its file address in the BASIC program area.
 * A/X = low/high address of a length-prefixed pathname in main RAM.
 * C clear: A/X = low/high address of the loaded file.
 * C set: A = error code (ProDOS MLI or LoadError), X = LoadErrorSource. No diagnostic is printed.
 * C and V set: the file was opened, so the read may have overwritten the program area (the caller invalidates its program).
 * Call with main zero page and stack selected and the monitor ROM mapped.
 *
 * MarkCommandFailed records a command failure for the active SHELL statement.
 * It takes no arguments and preserves A, X, Y and carry.
 *
 * GetComponent reads the registered version for component X (a KernelComponent ID) and preserves X and Y.
 * C clear: A is the version, or COMPONENT_ABSENT if the component is absent.
 * C set: unknown component ID.
 *
 * SetComponent stores A as the version for component X, or clears it if A is COMPONENT_ABSENT.
 * C clear on success, set for an unknown component ID.
 * Component versions are reset on system startup and persist across command invocations.
 */
