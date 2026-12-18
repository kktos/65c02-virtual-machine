/*
 * ASOFT2.SYSTEM (docs/APPLESOFT2.md): Applesoft2 in one ProDOS system file. Each part is assembled at the
 * address it runs at, in a segment; the linker script (asoft2.linker.asm) lays them out in the file, and the relocator
 * (system/asoft2.system.asm) copies them to their places.
 *
 *   RELOCATOR prodos::SYSTEM_ORG  relocates the images after ProDOS loads the file
 *   RESIDENT  SHELL_ORG  the resident shell and shared services in main RAM
 *   BASIC     BASIC_ORG  the BASIC prompt and compiler, linked separately as BIN/BASIC
 *   LISTER    LISTER     LIST from the fast form (lister/lister.asm), aux language card bank 2
 *   STUB      STUB       the entry and the service dispatcher (stub/stub.asm), main RAM just under ProDOS' global page
 *   STUBDATA  STUBVARS   the stub's variables, the page after it: reserved, not in the file
 *   WORKSPACE            runtime scratch and state within the stub data page
 *   RUNTIME   LC_ORG     the runtime (runtime.asm), the aux language card, bank 1
 *
 * Build: `pnpm build` in this folder writes build/ASOFT2.SYSTEM and the disk commands.
 */
				.include	"src/includes/prelude.asm"
; Source text defaults to COUT encoding. Parsers and mixed-format tables opt out locally.
				.option	charmap coutChar
				.macro	line msg
					.text	msg + "\r"
				.end

				.macro	cline msg
					.cstr	msg + "\r"
				.end

				.include	"src/includes/firmware.asm"
				.include	"src/includes/io.asm"
				.include	"src/includes/prodos.asm"
				.include	"src/includes/hypercalls.macro.asm"
				.include	"src/core/stubcalls.asm"
				.include	"src/float/defs.asm"
				.include	"src/core/defs.asm"
				.include	"src/core/tokens.asm"

				.include	"segments.asm"
				.include	"build/basic.exports.asm"

				.segment	WORKSPACE
				.include	"src/core/workspace.asm"

				.segment	RESIDENT
				.include	"src/resident/resident.asm"
				.segment	LISTER
				.namespace	lister
				.include	"src/lister/lister.asm"
				.end	namespace

				.assert	lister::LISTEREND <= LC_SHARED, "the lister exceeds language card bank 2"

				.segment	STUB
				.namespace	stub
				.include	"src/stub/stub.asm"
				.end	namespace

				.segment	RUNTIME
				.namespace	runtime
				.include	"runtime.asm"
				.end	namespace

				.segment	RELOCATOR
				.include	"src/system/asoft2.system.asm"
