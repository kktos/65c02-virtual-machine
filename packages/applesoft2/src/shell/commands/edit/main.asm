/*
 * EDIT (PLAN.md): a full-screen editor in 80 columns. One assembly, two files (edit.linker.asm):
 *   - BIN/EDIT (edit.asm), the shell command in main RAM: it checks the display, loads EDIT.AUX in aux RAM, installs
 *     the crossing (crossing.asm) and runs the editor through it;
 *   - BIN/EDIT.AUX (aux/editor.asm), the editor, in aux RAM.
 * Phase 1: a text editor on its own, on an empty buffer.
 */
				.include	"../../../includes/charmap.asm"
				.include	"../../../includes/firmware.asm"
				.include	"../../../includes/io.asm"
				.include	"../../../includes/prodos.asm"
				.include	"../../../includes/abi.asm"
				.include	"../../includes/stub.calls.asm"
				.include	"../../../includes/shell.intf.asm"
				.include	"../../../includes/kernel.intf.asm"

				.include	"edit.segments.asm"
				.include	"edit.defs.asm"
				.include	"edit.asm"
				.include	"crossing.asm"
				.include	"aux/editor.asm"
