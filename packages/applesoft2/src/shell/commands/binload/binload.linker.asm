.IF .symbol("RUN_BINARY")
    .OUTPUT "../../../../build/BRUN#f00000"
.ELSE
    .OUTPUT "../../../../build/BLOAD#f00000"
.END
.include "../../../includes/relocs.linker.asm"
WRITE_RELOC_COMMAND "BINLOAD"
