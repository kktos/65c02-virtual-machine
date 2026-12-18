/*
 Applesoft2's runtime, stage 3: the statement loop over the fast form (docs/APPLESOFT2.md).
 So far: ONERR RESUME STOP (CONT is the entry CONTINUE), END, GOTO, LET, DIM (arrays), DEF FN, LIST, DATA/READ/RESTORE, INPUT, GET, the screen and hi-res statements, POKE CALL WAIT & POP PR# IN#, PEEK USR PDL POS SCRN(, PRINT (`,` TAB( SPC(), IF, FOR/NEXT, GOSUB/RETURN, ON; expressions on integers, reals (the ROM's
 floats, in the FAC) and string values (a constant, a variable); SGN, INT, ABS, ^, SQR, RND, LOG, EXP, COS, SIN, TAN, ATN; strings (+, comparisons, LEN ASC VAL STR$ CHR$ LEFT$ RIGHT$ MID$ FRE) on a heap. The rest is ?SYNTAX ERROR until written.
 A value is TYPE (0 integer, 1 string, 3 real) and V0-V2 or the FAC: an integer in V0/V1, a string as length V0 and
 address V1/V2 (a literal is read in place in the program, a computed one is in the heap).

 It runs from the language card (bank 1, $D000): entered by JSR LCENTERADDR ($BD03, stub/stub.asm: maps the card in, the ROM back),
 the ROM's routines called through the stub dispatcher. Entry: JSR START with A/X = the fast program's address (lo/hi). END, or an error, RTS back to the caller.
 Everything is reached by JMP, so the caller's return address stays on top of the stack.

 The files, by what they hold (START must come first: it is the entry): (core/, statements/, expressions/, float/ are in shell/commands/basic/; includes/ is in src/)
   shell/includes/stubcalls.asm  stub entry addresses and service selectors
   includes/firmware.asm            the Monitor and Applesoft ROM interface (included by asoft2.asm)
   includes/io.asm                  the Apple II soft switches (included by asoft2.asm)
   float/defs.asm                   the floating-point format and arithmetic constants
   core/defs.asm                    the names: zero page, workspace, tokens
   core/loop.asm                    START, the statement loop
   statements/cstack.asm            the control stack helpers (FOR/GOSUB frames)
   statements/<name>.statement.asm  one file per statement: if rem end goto for next gosub return on print let def data input get
   statements/data.statement.asm    DATA, READ, RESTORE, and PARSEITEM (a number or a string out of text)
   statements/input.statement.asm   INPUT
   statements/get.statement.asm     GET
   statements/system/statements.asm POKE CALL WAIT & PR# IN#, one file each; args.asm: EVBYTE/EVADDR (a byte, an address out of an expression)
   statements/screen/statements.asm HOME TEXT GR NORMAL INVERSE FLASH COLOR= PLOT HLIN VLIN HTAB VTAB, one file each
   statements/hires/statements.asm  the hi-res statements, one file each (HGR HGR2 HCOLOR= ROT= SCALE= HPLOT DRAW XDRAW), HFNS
   statements/print.statement.asm   PRINT
   statements/let.statement.asm     LET
   statements/def.statement.asm     DEF FN and the FN call
   core/vars.asm                    the variable banks
   core/heap.asm                    the string heap and its collector
   core/arrays.asm                  arrays: DIM, the elements, the blocks
   expressions/index.asm            the expression evaluator, operators and functions
   float/float.asm                  the floats: FAC/ARG moves, + - * /, FLOAT, INT, FCOMP, FIN, FOUT (the ROM's algorithms)
   float/numout.asm                 integers to text
   float/mathfn.asm                 ^, SQR, RND, LOG, EXP, COS, SIN, TAN, ATN (the ROM's code and constants)
   core/errors.asm                  the error messages
   core/dispatch.asm                the token -> handler tables
*/

				.include	"shell/commands/basic/float/defs.asm"
				.include	"shell/commands/basic/core/defs.asm"
				.include	"shell/commands/basic/core/loop.asm"
				.include	"shell/commands/basic/statements/end.statement.asm"
				.include	"shell/commands/basic/statements/goto.statement.asm"
				.include	"shell/commands/basic/statements/cstack.asm"
				.include	"shell/commands/basic/statements/if.statement.asm"
				.include	"shell/commands/basic/statements/rem.statement.asm"
				.include	"shell/commands/basic/statements/for.statement.asm"
				.include	"shell/commands/basic/statements/next.statement.asm"
				.include	"shell/commands/basic/statements/gosub.statement.asm"
				.include	"shell/commands/basic/statements/return.statement.asm"
				.include	"shell/commands/basic/statements/on.statement.asm"
				.include	"shell/commands/basic/statements/print.statement.asm"
				.include	"shell/commands/basic/statements/let.statement.asm"
				.include	"shell/commands/basic/statements/def.statement.asm"
				.include	"shell/commands/basic/statements/data.statement.asm"
				.include	"shell/commands/basic/statements/input.statement.asm"
				.include	"shell/commands/basic/statements/get.statement.asm"
				.include	"shell/commands/basic/statements/onerr.statement.asm"
				.include	"shell/commands/basic/statements/resume.statement.asm"
				.include	"shell/commands/basic/statements/stop.statement.asm"
				.include	"shell/commands/basic/statements/system/statements.asm"
				.include	"shell/commands/basic/statements/screen/statements.asm"
				.include	"shell/commands/basic/statements/hires/statements.asm"
				.include	"shell/commands/basic/core/vars.asm"
				.include	"shell/commands/basic/core/heap.asm"
				.include	"shell/commands/basic/core/arrays.asm"
				.include	"shell/commands/basic/expressions/index.asm"
				.include	"shell/commands/basic/float/float.asm"
				.include	"shell/commands/basic/float/numout.asm"
				.include	"shell/commands/basic/float/mathfn.asm"
				.include	"shell/commands/basic/core/errors.asm"
				.include	"shell/commands/basic/core/dispatch.asm"

/* Token pointer helpers callable from either language card bank. */
				.assert	.pc >= LC_SHARED, "token pointer helpers must be visible in both banks"
INCTP:
				inc		TP
				bne		:done
				inc		TP+1
:done
				rts

NEXTTP:									; advance TP and load the next byte into A
				inc		TP
				bne		:load
				inc		TP+1
:load
				lda		(TP)
				rts

				.assert	.pc <= sys::MONITOR, "the runtime does not fit the card ($D000-$F7FF)"
RUNTIMEEND:
