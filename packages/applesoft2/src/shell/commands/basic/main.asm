/* The BASIC command (BIN/BASIC), assembled on its own in a relocatable segment (cli/cli.segments.asm). Its references to the resident shell come
   from the headers below and from the symbols of ASOFT2.SYSTEM (build/asoft2.imports.asm). */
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
				.include	"../../../includes/basic.abi.asm"
				.include	"../../../includes/shell.intf.asm"
				.include	"../../../includes/kernel.intf.asm"
				.include	"../../../includes/basic.image.asm"
				.include	"../../includes/stub.calls.asm"
				.include	"services.asm"
				.include	"../../../lib/float/defs.asm"
				.include	"runtime/expressions/defs.asm"
				.include	"runtime/core/defs.asm"
				.include	"runtime/core/workspace.asm"
				.include	"../../../lib/fast-form/tokens.asm"
				.include	"../../../../build/asoft2.imports.asm"
				.include	"runtime/runtime.segments.asm"
				.include	"session.asm"
				.include	"cli/cli.asm"
				.include	"runtime/runtime.asm"
