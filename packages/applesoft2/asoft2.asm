/*
 * ASOFT2.SYSTEM (docs/APPLESOFT2.md): Applesoft2 in one ProDOS system file. Each part is assembled at the
 * address it runs at, in a segment; the linker script (asoft2.linker.asm) lays them out in the file, and the loader
 * (system/asoft2.system.asm) copies them to their places.
 *
 *   LOADER    SYSTEM_ORG  the loader: ProDOS reads the file there and jumps to it
 *   CLI       CMDLINE    the command line (cli/cli.asm), main RAM, out of the hi-res pages
 *   LISTER    LISTER     LIST from the fast form (lister/lister.asm), aux language card bank 2
 *   STUB      STUB       the entry and the ROM thunks (stub/stub.asm), main RAM just under ProDOS' global page
 *   STUBDATA  STUBVARS   the stub's variables, the page after it: reserved, not in the file
 *   RUNTIME   LC_ORG     the runtime (runtime.asm), the aux language card, bank 1
 *
 * Build: `pnpm build` in this folder writes build/ASOFT2.SYSTEM.
 */
				.include	"includes/firmware.asm"
				.include	"includes/io.asm"
				.include	"core/romthunks.asm"
				.include	"core/defs.asm"
				.include	"float/defs.asm"
				.include	"core/tokens.asm"

SYSTEM_ORG		.equ	$2000			; where ProDOS loads a system file, and jumps
CMDLINE			.equ	$A000			; the command line's place (cli/cli.asm), out of the hi-res pages a program draws on

				.segment	LOADER { start: SYSTEM_ORG, size: 0 }
				.segment	CLI { start: CMDLINE, size: 0 }
				.segment	LISTER { start: LISTER, size: 0 }
				.segment	STUB { start: STUB, size: 0, banksize: $100 }
				.segment	RUNTIME { start: LC_ORG, size: 0 }
				.segment	STUBDATA { start: STUBVARS, size: 0, banksize: $100 }	; the stub's variables: main RAM, not in the file

				.segment	CLI
				.namespace	cli
				.include	"cli/cli.asm"
				.end	namespace

				.segment	LISTER
				.namespace	lister
				.include	"lister/lister.asm"
				.end	namespace
				.assert	lister::LISTEREND <= LC_SHARED, "the lister exceeds language card bank 2"

				.segment	STUB
				.namespace	stub
				.include	"stub/stub.asm"
				.end	namespace

				.segment	RUNTIME
				.namespace	runtime
				.include	"runtime.asm"
				.end	namespace

				.segment	LOADER
				.namespace	system
				.include	"system/asoft2.system.asm"
				.end	namespace
