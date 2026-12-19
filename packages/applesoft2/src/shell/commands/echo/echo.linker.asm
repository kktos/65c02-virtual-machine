/* A relocatable command: the file is the code, linked at offset 0, then the table of what the shell patches when it loads
   the code at a page: the distance from one byte to the next one holding the high byte of an address in the code, and 0
   at the end. The shell adds the load page to each (the low byte of a page-aligned address is its offset). */
.OUTPUT "../../../../build/ECHO#060000"
.WRITE SEGMENT "ECHO"
.include "../../../includes/relocs.linker.asm"
RELOC_TABLE "ECHO"
