/* BIN/EDIT: the shell command, relocatable. */
.OUTPUT "../../../../build/EDIT#f00000"
.include "../../../includes/relocs.linker.asm"
WRITE_RELOC_COMMAND "EDIT"

/* BIN/EDIT.AUX: the editor's image, which BIN/EDIT copies to aux RAM at its start a page at a time. */
.OUTPUT "../../../../build/EDIT.AUX#060800"
.WRITE SEGMENT "EDITAUX"
