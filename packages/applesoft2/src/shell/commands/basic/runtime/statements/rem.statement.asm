S_REM:									; after ':' or THEN: its text, to the line's end, is never read
										; (at a line's start, a $00 before REM ends the line in STMT)
				jmp		EOL

