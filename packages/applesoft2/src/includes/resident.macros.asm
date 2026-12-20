				.macro	say msg
					lda		#<msg
					ldx		#>msg
					jsr		resident::PRINT
				.end

				.macro	printerror msg
					lda		#<msg
					ldx		#>msg
					jsr		resident::ERRMSG
				.end

/* Report the error and return directly to the caller. */
				.macro	errorout msg
					lda		#<msg
					ldx		#>msg
					jmp		resident::ERRMSG
				.end

/**
	*/
				.macro	command name, handler
					.for	ch of .split(name, "") as position from 1
						.db		ch ^ .iif(position == .len(name), HIGHBIT, 0)
					.end
					.dw		handler
				.end
/**
@param offset The offset of the help message in the help table.
@param suffix The argument suffix to append to the help message.
	*/
				.macro	helpentry offset, suffix
					.assert	offset < HIGHBIT, "help offset overlaps the argument suffix"
					.db		offset
					.text	suffix
				.end
