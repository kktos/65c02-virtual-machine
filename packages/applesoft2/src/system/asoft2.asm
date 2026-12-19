/*
 * ASOFT2.SYSTEM (docs/APPLESOFT2.md): Applesoft2 in one ProDOS system file. Each part is assembled at the
 * address it runs at, in a segment; the linker script (asoft2.linker.asm) lays them out in the file, and the relocator
 * (system/relocator.asm) copies them to their places.
 *
 *   RELOCATOR $2000             relocates the images after ProDOS loads the file
 *   RESIDENT  SHELL_ORG  the resident kernel: shared services for the shell and BASIC, in main RAM
 *   SHELL     after RESIDENT  the ProDOS shell, which uses the kernel
 *   BASIC     (segment)  the BASIC prompt and compiler, linked separately as BIN/BASIC. That command carries the
 *                        runtime and the lister (the LISTER and RUNTIME segments of its own assembly) and installs them
 *                        in the aux language card itself, with its own relocator (shell/commands/basic/relocator.asm)
 *   MAPNAMES  MAPNAMES_ORG  the VM memory map's region names, aux language card bank 2
 *   STUBHELPERS STUBBASE the shell's quit and file-read helpers, in the page before the stub code
 *   STUB      STUB       the entry and the service dispatcher (stub/stub.asm), main RAM just under ProDOS' global page
 *   STUBDATA  STUBVARS   stub variables and service table, in the page after the stub code
 *
 * Build: `pnpm build` in this folder writes build/ASOFT2.SYSTEM and the disk commands.
 */
				.include	"../includes/charmap.asm"
; Source text defaults to COUT encoding. Parsers and mixed-format tables opt out locally.
				.option	charmap coutChar
				.macro	line msg
					.text	msg + "\r"
				.end

				.macro	cline msg
					.cstr	msg + "\r"
				.end

				.include	"../includes/firmware.asm"
				.include	"../includes/io.asm"
				.include	"../includes/prodos.asm"
				.include	"../includes/hypercalls.macro.asm"
				.include	"../includes/abi.asm"

				.include	"../includes/stub.intf.asm"

				.include	"../shell/commands/basic/runtime/float/defs.asm"
				.include	"../shell/commands/basic/runtime/core/defs.asm"
				.include	"../shell/commands/basic/runtime/core/workspace.asm"
				.include	"../shell/commands/basic/runtime/core/tokens.asm"
				.include	"segments.asm"
				.include	"../../build/basic.exports.asm"

				.segment	RESIDENT
				.include	"resident/resident.asm"

/* The shell follows the kernel, wherever it ends: its segment starts there, and the file keeps them side by side. */
				.include	"../shell/aliases.defs.asm"
				.segment	SHELL { start: resident::RESIDENTEND, size: 0 }
				.namespace	shell
				.include	"../shell/shell.asm"
				.end	namespace
				.segment	ALIASOVERLAY { start: resident::DIRBUF, size: 0 }
				.segment	ALIASOVERLAY
				.namespace	aliases
				.include	"../shell/aliases.asm"
				.end	namespace
				.segment	MAPNAMES
				.namespace	regions
				.include	"regions.asm"
				.end	namespace

				.include	"stub/stubdata.asm"

				.segment	STUB
				.namespace	stub
				.include	"stub/stub.asm"
				.end	namespace

				.segment	RELOCATOR
				.include	"relocator.asm"
