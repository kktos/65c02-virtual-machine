				.once
				.include	"stub.intf.asm"

				.enum	ShellService { Usage = $1B, AtEnd, ReadInt, ReadPath, ReadWord }

				.enum	PathMode {
					Remainder = 0, Upper = $40, Single = $80
				}

PATH_ARGS		.equ	$06				; pointer to the command arguments
PATH_DEST		.equ	$08				; pointer to the caller's PATHMAX+1 byte buffer

/* Usage takes the text address in A (low) and X (high), prints "USAGE: ", the text and a CR, and returns A = 0. */
				.macro	usage text
					lda		#<text
					ldx		#>text
					dispatch	ShellService::Usage
				.end

/* AtEnd takes the offset in Y, skips the spaces and returns Z set if the next character is CR, with Y at it. */
				.macro	atEnd
					dispatch	ShellService::AtEnd
				.end

/* ReadInt takes the starting offset in Y, skips the spaces and reads an unsigned decimal number.
   It returns C clear, the value in X (low) and A (high), and the offset after the last digit in Y.
   C is set if there is no digit or if the value exceeds 65535. */
				.macro	readInt
					dispatch	ShellService::ReadInt
				.end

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

/* ReadWord takes the starting offset in Y, skips the spaces and reads a bare word up to a space, CR or "=".
   It returns C clear, the upper-cased word in PATH_DEST's buffer as a length-prefixed string,
   its length in X, the stopping character with bit 7 set in A and its offset in Y.
   C is set if the word is empty or longer than PATHMAX. */
				.macro	readWord destination
					ldx		#<destination
					stx		PATH_DEST
					ldx		#>destination
					stx		PATH_DEST+1
					dispatch	ShellService::ReadWord
				.end
