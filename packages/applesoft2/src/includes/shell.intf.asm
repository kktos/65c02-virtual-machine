				.once
				.include	"stub.intf.asm"

				.enum	ShellService { ReadPath = $1E }

				.enum	PathMode {
					Remainder = 0, Upper = $40, Single = $80
				}

PATH_ARGS		.equ	$06				; pointer to the command arguments
PATH_DEST		.equ	$08				; pointer to the caller's PATHMAX+1 byte buffer

/* ReadPath takes the mode in A and the starting offset in Y. It returns C clear,
   the ProDOS pathname in PATH_DEST's buffer, its length in X and the stopping offset in Y.
   Remainder trims trailing spaces and stops at a quote, CR or the length limit.
   Single preserves spaces within quotes and stops at a closing quote, an unquoted
   space or CR. In Single mode A returns the stopping character with bit 7 set.
   C is set if a single path exceeds PATHMAX. */
				.macro	readPath mode, destination
					ldx		#<destination
					stx		PATH_DEST
					ldx		#>destination
					stx		PATH_DEST+1
					lda		#mode
					dispatch	ShellService::ReadPath
				.end
