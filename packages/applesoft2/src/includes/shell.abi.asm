				.once
				.include	"stub.intf.asm"

/* What the stub and the resident kernel know of the shell: its service ids and the zero-page cells they share with it.
   The shell's macros and the other zero-page cells of its commands are in shell.intf.asm. */
				.enum	ShellService {
					Usage = SYSTEM_ID,
					AtEnd,
					ReadInt,
					ReadPath,
					ReadWord,
					Execute,
					PrintNumber,
					Call,
					BinDir
				}

PATH_DEST		.equ	$08				; pointer to the caller's PATHMAX+1 byte buffer

/* Exclusive MAIN ceiling before the current disk command loaded. The shell
   saves and restores it across nested commands. */
CMD_HIMEM		.equ	$05

/* Main zero page: address of the shell's scratch buffer for relocatable commands.
   The buffer is shared with the shell, so its contents do not survive a shell call. */
CMD_SCRATCH		.equ	$0E
