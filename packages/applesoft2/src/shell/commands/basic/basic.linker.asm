/* BIN/BASIC: the prompt, compiler, and language card installer. */
.OUTPUT "../../../../build/BASIC#f00000"
.include "../../../includes/relocs.linker.asm"
DEFERRED_SEGMENT = "WORKSPACE"
WRITE_RELOC_COMMAND "BASIC"

/* CLI operands address the first workspace page. Emit file offsets of their high bytes. */
.FOR r OF .segment("BASIC").relocs
	.if r.segment == "WORKSPACE"
		.if r.size != 2 || r.shift != 0 || r.targetOffset >= .symbol("PAGE_SIZE")
			.error "Unsupported CLI workspace operand at ", r.offset, "."
		.end
		.WRITE WORD .symbol("RELOC_HEADER") + r.offset + 1
	.end
.END
.WRITE WORD 0

/* After the CLI offsets, list the runtime bytes to rebase when BASIC reserves its workspace.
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

/* Bank 2 is never patched. Its lister must use WORKPTR for workspace fields. */
.FOR r OF .segment("LISTER").relocs
	.error "Unexpected lister relocation at ", r.offset, "."
.END

/* BASIC.LC: the images BASIC's relocator installs in the aux language card (relocator.asm), a page at a time, the
   lister first: the lister and API are bank 2 and the runtime bank 1. The file is whole pages. */
.OUTPUT "../../../../build/BASIC.LC#06d000"
.WRITE SEGMENT "LISTER"
.ALIGN 256
.WRITE SEGMENT "RUNTIME"
.ALIGN 256
.WRITE SEGMENT "RUNTIMEAPI"
.ALIGN 256
