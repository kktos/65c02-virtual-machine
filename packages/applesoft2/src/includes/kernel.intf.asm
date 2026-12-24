				.once
				.include	"stub.intf.asm"

				.enum	KernelService { LoadProgram = SYSTEM_ID + $20, MarkCommandFailed, GetComponent, SetComponent, GetRamInfo }
				.enum	KernelComponent { BasicRuntime }
COMPONENT_ABSENT	.equ	0
				.enum	LoadErrorSource { ProDOS = 0, Kernel }
				.enum	LoadError { InvalidPath = 0, NotBinary, AddressOutOfRange, TooLarge }

RAM_AUX_SELECTORS	.equ	$100
RAM_AUX_BITMAP_BYTES	.equ	RAM_AUX_SELECTORS/8

				.struct	RamInfo {
					TotalKiB		.word
					AuxBanks		.res	RAM_AUX_BITMAP_BYTES
				}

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

/**
 * Returns the RAM inventory measured at startup. Call with main RAM, zero page and stack selected.
 * The block remains valid until Applesoft2 exits. Treat it as read-only.
 * TotalKiB includes main RAM. In AuxBanks, selector n is bit (n & 7) of byte (n >> 3), low bit first.
 * The bitmap holds one selector per physical aux bank, including bank 0, which Applesoft2 uses.
 * @out C - Clear on success, set by the dispatcher on older systems without this service.
 * @out A,X - Main RAM pointer to RamInfo, low and high bytes.
 */
				.macro	getRamInfo
					dispatch	KernelService::GetRamInfo
				.end
