/* Where a disk command is loaded and run: the Directory and String Scratch buffer, free while the shell runs. */
SHELL_COMMAND_ORG	.equ	$B600

/* A page at the same address in main and aux RAM, for the code that crosses from one to the other (EDIT's trampoline):
   ASOFT2.SYSTEM reserves it in main RAM, right under the shell, and the memory free for programs and commands ends
   below it. */
CROSSING_PAGE	.equ	$A800

/* A relocatable command (aux type $0000), loaded where it fits: its header is a BRK, so the code never runs unrelocated,
   a version, and the offset of the relocation table; the entry follows. */
RELOC_TRAP		.equ	$00				; BRK
RELOC_VERSION	.equ	1
RELOC_VERSION_AT	.equ	1
RELOC_TABLE_AT	.equ	2				; a word: from the file's start to the table
RELOC_HEADER	.equ	4				; the entry's offset
RELOC_MAX_STEP	.equ	254				; largest distance between fixups
