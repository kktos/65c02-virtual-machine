/* BIN/BASIC: the prompt, compiler, and language card installer. */
.OUTPUT "../../../../build/BASIC#f00000"
.include "../../../includes/relocs.linker.asm"
WRITE_RELOC_COMMAND "BASIC"

/* After the command's relocation table, list the runtime bytes to rebase when BASIC reserves its workspace.
   The workspace moves by whole pages, so only high operands need patching. */
runtime = .segment("RUNTIME")
.FOR r OF runtime.relocs
	.if r.segment != "WORKSPACE"
		.error "Unexpected runtime relocation at ", r.offset, "."
	.end
	.if r.size == 2 && r.shift == 0
		.WRITE WORD runtime.start + r.offset + 1
	.else
		.if r.size == 1 && r.shift == 8
			.WRITE WORD runtime.start + r.offset
		.else
			.if r.size != 1 || r.shift != 0
				.error "Unsupported workspace relocation at ", r.offset, "."
			.end
		.end
	.end
.END
.WRITE WORD 0

/* BASIC.LC: the images BASIC's relocator installs in the aux language card (relocator.asm), a page at a time, the
   lister first: the lister and API are bank 2 and the runtime bank 1. The file is whole pages. */
.OUTPUT "../../../../build/BASIC.LC#06d000"
.WRITE SEGMENT "LISTER"
.ALIGN 256
.WRITE SEGMENT "RUNTIME"
.ALIGN 256
.WRITE SEGMENT "RUNTIMEAPI"
.ALIGN 256
