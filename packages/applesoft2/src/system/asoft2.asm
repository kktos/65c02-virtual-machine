/*
 * ASOFT2.SYSTEM (docs/APPLESOFT2.md): Applesoft2 in one ProDOS system file. Each part is assembled at the
 * address it runs at, in a segment; the linker script (asoft2.linker.asm) lays them out in the file, and the relocator
 * (system/relocator.asm) copies them to their places.
 *
 *   RELOCATOR $2000             relocates the images after ProDOS loads the file
 *   SHELL     (segment)  the ProDOS shell, which uses the kernel
 *   RESIDENT  (segment)  the resident kernel: shared services for the shell and BASIC, in main RAM, above the shell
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

				.include	"../includes/shell.intf.asm"
				.include	"../includes/kernel.intf.asm"

				.include	"../includes/basic.abi.asm"

				.include	"segments.asm"

STUBVARS		.equ	.segment("STUBDATA").start	; the stub variables begin the STUBDATA segment

				.include	"resident/resident.asm"

/* The shell sits right under the kernel, and the file keeps them side by side. */
				.include	"../shell/aliases.defs.asm"

				.include	"../shell/shell.asm"

				.segment	RESIDENT
				.namespace	resident
RESIDENTEND:
				.assert	RESIDENTEND <= DIRBUF, "the kernel runs into the directory buffer"
				.end	namespace

				.include	"../shell/aliases.asm"

				.include	"regions.asm"

				.include	"stub/stub.asm"

				.include	"relocator.asm"
