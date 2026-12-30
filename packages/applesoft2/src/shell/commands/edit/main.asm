/*
 * EDIT (PLAN.md): a full-screen editor in 80 columns. One assembly, two files (edit.linker.asm):
 *   - BIN/EDIT (edit.asm), the shell command in main RAM: it checks the display, loads EDIT.AUX in aux RAM and runs
 *     the editor through the stub's crossing (AUXENTERADDR);
 *   - BIN/EDIT.AUX (aux/editor.asm), the editor, in aux RAM.
 * Opens a named AS2 file from the shell, the loaded BASIC program, or an empty buffer.
 */
				.include	"../../../includes/charmap.asm"
				.include	"../../../includes/firmware.asm"
				.include	"../../../includes/io.asm"
				.include	"../../../includes/prodos.asm"
				.include	"../../../includes/abi.asm"
				.include	"../../../includes/basic.abi.asm"
				.include	"../../../includes/hypercalls.macro.asm"
				.include	"../../includes/stub.calls.asm"
				.include	"../../../includes/shell.intf.asm"
				.include	"../../../includes/kernel.intf.asm"
				.include	"../../../includes/basic.image.asm"

				.include	"edit.segments.asm"
				.include	"edit.defs.asm"
				.include	"aux/editor.asm"
				.include	"edit.asm"
