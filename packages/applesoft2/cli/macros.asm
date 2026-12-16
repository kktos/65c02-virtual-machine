				.macro	say msg
					lda		#<msg
					ldx		#>msg
					jsr		PRINT
				.end

/* say, then return to the caller: PRINT's RTS is ours (JMP instead of JSR + RTS) */
				.macro	sayandleave msg
					lda		#<msg
					ldx		#>msg
					jmp		PRINT
				.end

				.macro	command name, handler
					.cstr	name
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
