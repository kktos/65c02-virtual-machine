/* Write one command file: the header, code, and relocation table. */
RELOC_MAX_STEP	= .symbol("RELOC_MAX_STEP")

DEFERRED_SEGMENT = ""

/**
 * Leave references to a separately bound segment for the command's own linker pass.
 * @param seg - Command segment.
 */
.macro WRITE_RELOC_COMMAND seg
	code = .segment(seg)
	header = .symbol("RELOC_HEADER")
	.WRITE BYTE .symbol("RELOC_TRAP")
	.WRITE BYTE .symbol("RELOC_VERSION")
	.WRITE WORD header + code.size
	.WRITE SEGMENT seg

	prev = 0
	.FOR r OF code.relocs
		.if r.segment != DEFERRED_SEGMENT
			/* Labels are relative to the code's start. The loader uses the file's start as its base. */
			pos = header + r.offset
			target = header + r.targetOffset
			.if r.segment != seg
				.error "The relocation of ", seg, " at ", pos, " points outside the command segment."
			.end
			.if r.size == 2 && r.shift == 0
				.WRITE WORD target AT pos
				pos = pos + 1
			.else
				.if r.size != 1 || (r.shift != 0 && r.shift != 8)
					.error "Unsupported relocation of ", seg, " at ", pos, "."
				.end
				.WRITE BYTE (target >> r.shift) & $FF AT pos
			.end

			/* The load address is page aligned, so only high bytes need runtime fixups. */
			.if r.size == 2 || r.shift == 8
				.if pos <= prev || pos - prev > RELOC_MAX_STEP
					.error "The relocation of ", seg, " at ", pos, " is out of order or too far from the one before."
				.end
				.WRITE BYTE pos - prev
				prev = pos
			.end
		.end
	.END
	.WRITE BYTE 0
.end
