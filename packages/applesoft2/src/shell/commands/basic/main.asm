/* The BASIC command (BIN/BASIC), assembled on its own at BASIC_ORG. What it uses of the resident shell and of the
   runtime comes from the headers below and from the symbols of ASOFT2.SYSTEM (build/asoft2.imports.asm, made by
   tools/basic-link.mjs). What ASOFT2.SYSTEM uses of it goes the other way (build/basic.exports.asm). */
				.include	"../../../includes/charmap.asm"
; Source text defaults to COUT encoding. Parsers and mixed-format tables opt out locally.
				.option	charmap coutChar

				.include	"../../../includes/firmware.asm"
				.include	"../../../includes/io.asm"
				.include	"../../../includes/prodos.asm"
				.include	"../../../includes/hypercalls.macro.asm"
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

/* Like the stacks, this storage is outside the disk image so reloading BASIC preserves its state. */
				.segment	BASICWORKSPACE
				.res	RuntimeWorkspace
