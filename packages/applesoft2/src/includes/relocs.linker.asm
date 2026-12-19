/* The relocation table of a relocatable segment (reloc: true), written after its code. Each fixup of an address
   (size 2) patches its high byte, offset+1; one of a high byte (>label, size 1, shift 8) patches itself; a low byte
   (<label) is left alone, a segment's base being a page's. Distances are 1 to 254, ascending; 0 ends the table. */
RELOC_MAX_STEP	= 254

.macro RELOC_TABLE seg
	code = .segment(seg)
	prev = 0
	.FOR r OF code.relocs
		.if r.size == 2
			pos = r.offset + 1
		.else
			pos = r.offset
		.end
		.if r.size == 2 || r.shift == 8
			.if pos <= prev || pos - prev > RELOC_MAX_STEP
				.error "The relocation of ", seg, " at ", pos, " is out of order or too far from the one before."
			.end
			.WRITE BYTE pos - prev
			prev = pos
		.end
	.END
	.WRITE BYTE 0
.end
