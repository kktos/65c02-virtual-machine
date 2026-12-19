; POKE, CALL, WAIT, &, PR#, IN# and the helpers they share (args.asm: EVBYTE, EVADDR...). POP is in return.statement.asm.

				.option	charmap none

				.include	"args.asm"
				.include	"poke.statement.asm"
				.include	"call.statement.asm"
				.include	"wait.statement.asm"
				.include	"amp.statement.asm"
				.include	"prnum.statement.asm"
				.include	"innum.statement.asm"
				.include	"memory.statement.asm"
				.include	"shell.statement.asm"
