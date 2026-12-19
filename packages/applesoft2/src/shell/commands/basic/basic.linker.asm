/* BIN/BASIC: the command and, behind it, its relocator (relocator.asm). The runtime and the lister are BASIC.LC's. */
.OUTPUT "../../../../build/BASIC#069e00"
.WRITE SEGMENT "BASIC"
.WRITE SEGMENT "BASICRELOC"

/* BASIC.LC: the images BASIC's relocator installs in the aux language card (relocator.asm), a page at a time, the
   lister first: the lister is bank 2 and the runtime bank 1. The file is whole pages. */
.OUTPUT "../../../../build/BASIC.LC#06d000"
.WRITE SEGMENT "LISTER"
.ALIGN 256
.WRITE SEGMENT "RUNTIME"
.ALIGN 256
