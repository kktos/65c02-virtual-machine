/*
 * ASOFT2.SYSTEM (docs/APPLESOFT2.md): Applesoft2 in one ProDOS system file. Each part is assembled at the
 * address it runs at, in a segment; the linker script (asoft2.linker.asm) lays them out in the file, and the relocator
 * (system/asoft2.system.asm) copies them to their places.
 *
 *   RELOCATOR prodos::SYSTEM_ORG  relocates the images after ProDOS loads the file
 *   RESIDENT  SHELL_ORG  the resident kernel: shared services for the shell and BASIC, in main RAM
 *   SHELL     after RESIDENT  the ProDOS shell, which uses the kernel
 *   BASIC     BASIC_ORG  the BASIC prompt and compiler, linked separately as BIN/BASIC
 *   LISTER    LISTER     LIST from the fast form (shell/commands/basic/lister/lister.asm), aux language card bank 2
 *   STUBHELPERS STUBBASE the shell's quit and file-read helpers, in the page before the stub code
 *   STUB      STUB       the entry and the service dispatcher (stub/stub.asm), main RAM just under ProDOS' global page
 *   STUBDATA  STUBVARS   stub variables and service table, in the page after the stub code
 *   RUNTIME   LC_ORG     the runtime (runtime.asm), the aux language card, bank 1
 *
 * Build: `pnpm build` in this folder writes build/ASOFT2.SYSTEM and the disk commands.
 */
				.include	"includes/prelude.asm"
; Source text defaults to COUT encoding. Parsers and mixed-format tables opt out locally.
				.option	charmap coutChar
				.macro	line msg
					.text	msg + "\r"
				.end

				.macro	cline msg
					.cstr	msg + "\r"
				.end

LC_SHARED		.equ	$E000			; both banks share RAM from here on

				.include	"includes/firmware.asm"
				.include	"includes/io.asm"
				.include	"includes/prodos.asm"
				.include	"includes/hypercalls.macro.asm"
				.include	"includes/abi.asm"
				.include	"shell/commands/basic/float/defs.asm"
				.include	"shell/commands/basic/core/defs.asm"
				.include	"shell/commands/basic/core/workspace.asm"
				.include	"shell/commands/basic/core/tokens.asm"

				.include	"segments.asm"
				.include	"../build/basic.exports.asm"
/* The commands, assembled apart, know the stub only by these addresses: they must be the segments'. */
				.assert	.segment("STUBHELPERS").start == STUBBASE, "STUBBASE (shell/includes/stubcalls.asm) is not the STUBHELPERS segment's start"
				.assert	.segment("STUB").start == STUB, "STUB (shell/includes/stubcalls.asm) is not the STUB segment's start"

				.segment	RESIDENT
				.include	"resident/resident.asm"

/* The shell follows the kernel, wherever it ends: its segment starts there, and the file keeps them side by side. */
				.segment	SHELL { start: resident::RESIDENTEND, size: 0 }
				.namespace	shell
				.include	"shell/shell.asm"
				.end	namespace
				.segment	LISTER
				.namespace	lister
				.include	"shell/commands/basic/lister/lister.asm"
				.end	namespace

				.assert	lister::LISTEREND <= LC_SHARED, "the lister exceeds language card bank 2"

				.include	"stub/stubdata.asm"

				.segment	STUB
				.namespace	stub
				.include	"stub/stub.asm"
				.end	namespace

				.segment	RUNTIME
				.namespace	runtime
				.include	"runtime.asm"
				.end	namespace

				.segment	RELOCATOR
				.include	"system/asoft2.system.asm"
