# The Apple //e's sound card

Not real hardware either (`src/machines/apple2/slots/soundcard/`, the spec in `docs/apple2/SOUNDCARD.md`): a
Mockingboard (its VIAs and AYs at `$Cn00`/`$Cn80`, `MockingboardCard` inside) and, at `$C080 + slot * $10`, its
own registers: `"SC"` at `$E-$F`, 1M of sample RAM (ADDR/DATA), command lists (CMD/GO, UPLOAD by DMA), its IRQ;
32 voices (SAMPLE, PLAY, SET, STOP, ENDED); MIXER, the levels and each AY channel's pan (`MockingboardCard.pans`).
Its AYs left and right (the audio is stereo). The MOD player runs on the
6502 (the Amiga's way): `examples/soundcard/modplayer.asm`, a library under BASIC.SYSTEM in the aux memory (MODPLAYER,
BRUN at $2000: a stub at main $9000-$99FF, its code at aux $0800, one entry point `JSR $9800` in both banks,
STATUS for a viewer) reading the song from a ProDOS disk through the MLI; its menu `examples/soundcard/play.mod.bas`;
its viewer, TRACKER (`examples/soundcard/tracker.asm`, `docs/apple2/TRACKER.md`): aux $4000, run by XCALL, the
patterns scrolling on the video card's 320x200x8 (a VRAM ring of rows, one COPY a frame); its browser (the
library's CATALOG) opens a song from the disk. Its panel (`soundcard.panel.vue`): voices (mute, solo),
samples' waveforms, the sample RAM's map.
