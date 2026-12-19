.IF .symbol("RUN_BINARY")
    .OUTPUT "../../../../build/BRUN#060000"
.ELSE
    .OUTPUT "../../../../build/BLOAD#060000"
.END
.include "../../../includes/relocs.linker.asm"
WRITE_RELOC_COMMAND "BINLOAD"
