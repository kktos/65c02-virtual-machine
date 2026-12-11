; The hi-res statements: the ROM's graphics routines do the drawing (core/defs.asm: HGR1..XDRAW0); they keep their state
; in the ROM's zero page ($E0-$EA, $F9), which the runtime does not use.

    .include "hfns.asm"
    .include "hgr.statement.asm"
    .include "hgr2.statement.asm"
    .include "hcolor.statement.asm"
    .include "rot.statement.asm"
    .include "scale.statement.asm"
    .include "hplot.statement.asm"
    .include "draw.statement.asm"
    .include "xdraw.statement.asm"
