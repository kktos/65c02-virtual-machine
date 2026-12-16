				.macro	say msg
					lda		#<msg
					ldx		#>msg
					jsr		PRINT
				.end

				.macro	printerror msg
					lda		#<msg
					ldx		#>msg
					jsr		ERRMSG
				.end

/* Report the error and return directly to the caller. */
				.macro	errorout msg
					lda		#<msg
					ldx		#>msg
					jmp		ERRMSG
				.end

				.macro	command name, handler
					.for	ch of .split(name, "") as position from 1
						.db		ch | .iif(position == .len(name), HIGHBIT, 0)
					.end
					.dw		handler
				.end

				.macro	helpentry name, suffix
					.db		name-HELP_NAME_BASE
					.text	suffix
				.end

				.macro	line msg
					.text	msg + "\r"
				.end

				.macro	cline msg
					.cstr	msg + "\r"
				.end
