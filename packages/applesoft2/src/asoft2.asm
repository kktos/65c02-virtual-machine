/*
 * ASOFT2.SYSTEM (docs/APPLESOFT2.md): Applesoft2 in one ProDOS system file. Each part is assembled at the
 * address it runs at, in a segment; the linker script (asoft2.linker.asm) lays them out in the file, and the relocator
 * (system/asoft2.system.asm) copies them to their places.
 *
 *   RELOCATOR prodos::SYSTEM_ORG  relocates the images after ProDOS loads the file
 *   RESIDENT  SHELL_ORG  the resident kernel: shared services for the shell and BASIC, in main RAM
 *   SHELL     after RESIDENT  the ProDOS shell, which uses the kernel
 *   BASIC     BASIC_ORG  the BASIC prompt and compiler, linked separately as BIN/BASIC
 *   LISTER    LISTER     LIST from the fast form (shell/basic/lister/lister.asm), aux language card bank 2
 *   STUBTABLE STUBBASE   the stub's service table, the page before its code
 *   STUB      STUB       the entry and the service dispatcher (stub/stub.asm), main RAM just under ProDOS' global page
 *   STUBDATA  STUBVARS   stub variables and runtime workspace, in the page after the stub: reserved, not in the file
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

				.include	"includes/firmware.asm"
				.include	"includes/io.asm"
				.include	"includes/prodos.asm"
				.include	"includes/hypercalls.macro.asm"
				.include	"includes/abi.asm"
				.include	"shell/basic/core/stubcalls.asm"
				.include	"shell/basic/float/defs.asm"
				.include	"shell/basic/core/defs.asm"
				.include	"shell/basic/core/tokens.asm"

				.include	"segments.asm"
				.include	"../build/basic.exports.asm"

				.segment	RESIDENT
				.include	"resident/resident.asm"

/* The shell follows the kernel, wherever it ends: its segment starts there, and the file keeps them side by side. */
				.segment	SHELL { start: resident::RESIDENTEND, size: 0 }
				.namespace	shell
				.include	"shell/shell.asm"
				.end	namespace
				.segment	LISTER
				.namespace	lister
				.include	"shell/basic/lister/lister.asm"
				.end	namespace

				.assert	lister::LISTEREND <= LC_SHARED, "the lister exceeds language card bank 2"

				.segment	STUBDATA
STUBVARS:

				.segment	STUB
				.namespace	stub
				.include	"stub/stub.asm"
				.end	namespace

				.segment	STUBDATA
DIRECT_OFFSET	.equ	$40
LIST_LINE_SIZE	.equ	2
				.assert	.pc <= STUBVARS+DIRECT_OFFSET, "stub variables run into the BASIC mode and LIST range"
				.org	STUBVARS+DIRECT_OFFSET
DIRECT:			.ds		1				; the mode the caller sets before LCENTERADDR (zero for RUN)
DIRECT_FIRST:	.ds		LIST_LINE_SIZE	; the first line number in the LIST range
DIRECT_LAST:	.ds		LIST_LINE_SIZE	; the last line number in the LIST range
				.include	"shell/basic/core/workspace.asm"

				.segment	RUNTIME
				.namespace	runtime
				.include	"runtime.asm"
				.end	namespace

				.segment	RELOCATOR
				.include	"system/asoft2.system.asm"
