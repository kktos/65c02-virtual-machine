				.once

AS2_FIRST		.equ	sys::PROGSTART
AS2_LIMIT		.equ	$8000
				.assert	.lobyte(AS2_LIMIT) == 0, "the EDIT save ceiling must be page-aligned"

; Fast-form program header (see docs/APPLESOFT2.md).
				.struct	FastHeader {
					Magic			.byte	MAGIC0
					Version			.byte	MAGIC1
					FirstLine		.word	0
					DataTable		.word
					NameTable		.word
					RealSlots		.byte
					IntSlots		.byte
					StrSlots		.byte
					RealArraySlots	.byte
					IntArraySlots	.byte
					StrArraySlots	.byte
					FnSlots			.byte
					End				.word	sys::PROGSTART
				}

/* The ProDOS types accepted for a compiled image, including older binary files. */
				.macro	as2FileTypes
					.db		3, prodos::FT_AS2, prodos::FT_BIN, prodos::FT_CMD
				.end
