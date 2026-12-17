/*
 * ASOFT2.SYSTEM (docs/APPLESOFT2.md): Applesoft2 in one ProDOS system file. Each part is assembled at the
 * address it runs at, in a segment; the linker script (asoft2.linker.asm) lays them out in the file, and the loader
 * (system/asoft2.system.asm) copies them to their places.
 *
 *   LOADER    prodos::SYSTEM_ORG  the loader: ProDOS reads the file there and jumps to it
 *   CLI       CMDLINE    the command line (cli/cli.asm), main RAM, out of the hi-res pages
 *   LISTER    LISTER     LIST from the fast form (lister/lister.asm), aux language card bank 2
 *   STUB      STUB       the entry and the service dispatcher (stub/stub.asm), main RAM just under ProDOS' global page
 *   STUBDATA  STUBVARS   the stub's variables, the page after it: reserved, not in the file
 *   WORKSPACE $9D00      runtime scratch in main RAM, reserved by the linker
 *   RUNTIME   LC_ORG     the runtime (runtime.asm), the aux language card, bank 1
 *
 * Build: `pnpm build` in this folder writes build/ASOFT2.SYSTEM.
 */
HIGHBIT			.equ	$80
				.fn		coutChar(c) = c | HIGHBIT

; Source text defaults to COUT encoding. Parsers and mixed-format tables opt out locally.
				.option	charmap coutChar
				.macro	line msg
					.text	msg + "\r"
				.end

				.macro	cline msg
					.cstr	msg + "\r"
				.end

				.include	"includes/firmware.asm"
				.include	"includes/io.asm"
				.include	"includes/prodos.asm"
				.include	"core/stubcalls.asm"
				.include	"float/defs.asm"
				.include	"core/defs.asm"
				.include	"core/tokens.asm"

				.include	"segments.asm"

				.segment	WORKSPACE
				.include	"core/workspace.asm"

				.segment	CLI
				.include	"cli/cli.asm"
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
