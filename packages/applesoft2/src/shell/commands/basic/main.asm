/* The BASIC command (BIN/BASIC), assembled on its own at BASIC_ORG. What it uses of the resident shell and of the
   runtime comes from the headers below and from the symbols of ASOFT2.SYSTEM (build/asoft2.imports.asm, made by
   tools/basic-link.mjs). What ASOFT2.SYSTEM uses of it goes the other way (build/basic.exports.asm). */
				.include	"../../../includes/charmap.asm"
; Source text defaults to COUT encoding. Parsers and mixed-format tables opt out locally.
				.option	charmap coutChar
				.macro	line msg
					.text	msg + "\r"
				.end

				.macro	cline msg
					.cstr	msg + "\r"
				.end

LC_SHARED		.equ	$E000			; both banks share RAM from here on

				.include	"../../../includes/firmware.asm"
				.include	"../../../includes/io.asm"
				.include	"../../../includes/prodos.asm"
				.include	"../../../includes/hypercalls.macro.asm"
				.include	"../../../includes/abi.asm"
				.include	"../../includes/stubcalls.asm"
				.include	"float/defs.asm"
				.include	"expressions/defs.asm"
				.include	"core/defs.asm"
				.include	"core/workspace.asm"
				.include	"core/tokens.asm"
				.include	"../../../../build/asoft2.imports.asm"

				.segment	BASICWORKSPACE { start: BASIC_WORKSPACE, size: 0 }
				.segment	BASIC { start: BASIC_ORG, size: 0 }
				.namespace	resident
				.include	"../../../system/resident/macros.asm"
				.include	"../../../system/resident/defs.asm"
				.include	"basic.asm"
				.end	namespace

/* The runtime and the lister, assembled at the addresses they run at in the aux language card: BASIC's relocator
   installs them. They are written to their own file (BASIC.LC, in basic.linker.asm). */
				.segment	LISTER { start: LISTER_ORG, size: 0 }
				.segment	LISTER
				.include	"lister/lister.asm"
				.assert	lister::LISTEREND <= MAPNAMES_ORG, "the lister runs into the region names (language card bank 2)"

				.segment	RUNTIME { start: RUNTIME_ORG, size: 0 }
				.segment	RUNTIME
				.namespace	runtime
				.include	"runtime.asm"
				.end	namespace

/* Like the stacks, this storage is outside the disk image so reloading BASIC preserves its state. */
				.segment	BASICWORKSPACE
				.res	RuntimeWorkspace

				.include	"relocator.asm"
