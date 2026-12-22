				.once
				.include	"shell.abi.asm"

/*
 * Execute: run a command as if entered at the shell prompt.
 * A/X = low/high address of a CR-terminated line in main RAM (at most one page including CR).
 * Call with main zero page and stack selected and the monitor ROM mapped.
 * The shell copies the line into IBUF. The buffer may be a suffix of the current IBUF line.
 * Active child-command memory bounds and restrictions apply. The shell reports errors.
 */

				.enum	PathMode {
					Remainder = 0, Upper = $40, Single = $80
				}

CMD_PTR			.equ	$06				; main zero-page scratch pointer for commands
PATH_ARGS		.equ	CMD_PTR			; pointer to the command arguments

/* The memory ceiling (a page) from before the running command loaded: the shell sets it before it calls a command
   and restores the outer command's value when it returns, so it holds for the invocation, nested commands included. */
CMD_HIMEM		.equ	$05

/**
 * Prints "USAGE: ", the text and a CR.
 * @param text - Address of the usage text.
 * @out A - 0.
 */
				.macro	usage text
					lda		#<text
					ldx		#>text
					dispatch	ShellService::Usage
				.end

/**
 * Skips the spaces and tests whether the next character is CR.
 * @in Y - Starting offset.
 * @out Z - Set if the next character is CR.
 * @out Y - Offset of that character.
 */
				.macro	atEnd
					dispatch	ShellService::AtEnd
				.end

/**
 * Skips the spaces and reads an unsigned decimal or $-prefixed hexadecimal number.
 * @in Y - Starting offset.
 * @out C - Clear on success; set if there is no digit or the value exceeds 65535.
 * @out X - Value, low byte.
 * @out A - Value, high byte.
 * @out Y - Offset after the last digit on success, or at the first non-space character on failure.
 */
				.macro	readInt
					dispatch	ShellService::ReadInt
				.end

/**
 * Reads a ProDOS pathname into the destination buffer (PATHMAX+1 bytes, via PATH_DEST).
 * Remainder trims trailing spaces and stops at a quote, CR or the length limit.
 * Single preserves spaces within quotes and stops at a closing quote, an unquoted space or CR.
 * @param mode - A PathMode value.
 * @param destination - Buffer address.
 * @in Y - Starting offset.
 * @out C - Clear on success; set if a single path exceeds PATHMAX.
 * @out X - Pathname length.
 * @out Y - Stopping offset.
 * @out A - In Single mode, the stopping character with bit 7 set.
 */
				.macro	readPath mode, destination
					ldx		#<destination
					stx		PATH_DEST
					ldx		#>destination
					stx		PATH_DEST+1
					lda		#mode
					dispatch	ShellService::ReadPath
				.end

/**
 * Skips the spaces and reads a bare word up to a space, CR or "=".
 * The upper-cased word is stored as a length-prefixed string.
 * @param destination - Buffer address.
 * @in Y - Starting offset.
 * @out C - Clear on success; set if the word is empty or longer than PATHMAX.
 * @out X - Word length.
 * @out A - Stopping character with bit 7 set.
 * @out Y - Stopping offset.
 */
				.macro	readWord destination
					ldx		#<destination
					stx		PATH_DEST
					ldx		#>destination
					stx		PATH_DEST+1
					dispatch	ShellService::ReadWord
				.end

/**
 * Prints an unsigned 24-bit number in decimal, right-aligned in a field of spaces.
 * A number wider than the field is printed whole. Keeps A, X and Y.
 * @param width - Minimum field width (0 for none).
 * @in A - Value, low byte.
 * @in X - Value, middle byte.
 * @in Y - Value, high byte.
 */
				.macro	printNumber width
					pha
					lda		#width
					sta		PATH_DEST
					pla
					dispatch	ShellService::PrintNumber
				.end

/**
 * Copies the path of the shell's BIN directory, where the disk commands are, as a length-prefixed string ending in "/".
 * @param destination - Buffer address (PATHMAX+1 bytes, via PATH_DEST).
 * @out C - Clear on success; set if the shell has no BIN directory (no prefix at startup).
 * @out X - Path length.
 * @out Y - Clobbered.
 */
				.macro	binDir destination
					ldx		#<destination
					stx		PATH_DEST
					ldx		#>destination
					stx		PATH_DEST+1
					dispatch	ShellService::BinDir
				.end

/**
 * Calls a routine by its address, with no slot in the dispatch table. The four bytes after the call are the selector,
 * the address and the bank flags, so the registers reach the routine as the caller set them.
 * @param address - The routine.
 * @param flags - A MAP_* bank (with RETURN_LC2 for a bank 2 return).
 */
				.macro	callTo address, flags
					dispatch	ShellService::Call
					.dw		address
					.db		flags
				.end
