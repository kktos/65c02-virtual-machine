# The profiler

Where the cycles go: which BASIC line, which routine, which part of memory.

## Using it

- **Console**: `PROFILE ON` (recording, cleared), run, `PROFILE` (the report, 15 of each list; `PROFILE 40`),
  `PROFILE OFF` (stops, keeps it), `PROFILE CLEAR`.
- **MCP**: `profile` (`action`: `start`, `stop`, `clear`, `report`). To profile a run from one point to another:
  `run_until ST_RUN` (Applesoft's RUN), `profile start`, `run_until ST_GET` (or `ST_END`), `profile`.
- **A timing alone**: `CYCLES` (the cycles run since power-on) in the console's expressions: `CYCLES = 0`, run,
  `PRINT CYCLES`. The MCP's `run_until` and `step` give the cycles they ran, `elapsed_cycles`.

It costs a little speed while on (an add per instruction, a read of the line word); off, nothing.

## The report

- **Regions** (`MachineConfig.profileRegions`): who the time goes to. On the //e: the zero page (Applesoft's
  CHRGET runs there), the program's RAM, BASIC.SYSTEM above HIMEM, the slots' and 80-column firmware ($C100-$CFFF),
  the Applesoft ROM, the Monitor ROM. $D000-$FFFF is the ROM or the language card, whichever ran.
- **Lines**: by the line Applesoft was running (CURLIN, $75-$76, read before each instruction:
  `MachineConfig.profileLine`). `direct` is direct mode, the prompt included.
- **Routines**: self time. An address's cycles go to the nearest label at or before it (256 bytes back at most,
  its page `$C3xx` otherwise), not to its callers: COUT's time is in the firmware it goes to. Applesoft's ROM is
  labelled (namespace APPLESOFT, `scripts/labels.applesoft.ts`): `ST_xxx` its statements, `FN_xxx` its functions,
  and the internal routines (PTRGET, FRMEVL, FIN, the float and string routines). Their labels are the scope's
  as the machine maps memory when the report is made.
- **Addresses**: the busiest instructions.

## A case: `examples/videocard-colours-80.bas`

32.8M cycles from RUN to END, 32 s at 1.023 MHz (the GET's wait apart). By region, 74% in Applesoft's
interpreting, 8% in BASIC.SYSTEM's output hook, 8-12% in the 80-column firmware: the time is the interpreter's,
not the printing's.

| Line                       | Before |                                                                    | After |
| -------------------------- | -----: | ------------------------------------------------------------------ | ----: |
| 150, the 256 pairs         |   6.6M | the hex digits and what doesn't change made once, out of the loops |  3.8M |
| 170, the colours scrolling |  22.1M | the 16 rows made once (line 155: 1.1M), slices of one string       |  4.7M |
| the whole run              |  32.8M |                                                                    | 13.8M |

What Applesoft spends its time on, as the routines show it:

- **Arithmetic**: every number is a 5-byte float. `I + J - INT((I + J) / 16) * 16`, a modulo per cell, is a float
  divide (FDIVT), a multiply, INT, adds, each normalized bit by bit (SHIFT_RIGHT, ZERO_FAC). An array index is
  converted to an integer (AYINT) and multiplied by the element size (MULTIPLY_SUBSCRIPT, 16 shifts).
- **Constants**: a number in the program's text is parsed each time it is run (FIN: MUL10, FADD for each digit).
- **Variables**: each one looked up by name, through all of them in the order they were made (PTRGET2, ISLETC).
- **Strings**: each `+` copies both strings to a new one (MOVSTR); `MID$` makes a temporary one (FRETMP).

Line 190's modulo (a pen per character) is not worth a change: its time is in printing two codes a character.

So, in a loop: what doesn't change from one turn to the next, computed before it; strings built once and
printed; a modulo replaced by a table or a second loop; constants used often in variables, made first.

What's left, in line 170, is the output: each character through BASIC.SYSTEM's hook ($9Axx-$9Exx), the //e's
80-column firmware ($C3xx, $C8xx-$CExx) and the card's console; each scroll ~38,700 cycles in the firmware's loop
($CC45-$CC5E: 23 lines of 80 columns moved in both banks).

## Fast math

`FASTMATH ON` (off by default): Applesoft's float routines run in JS (native traps, `cpu/nativeTraps.ts`,
`machines/apple2/native/applesoft.traps.ts`): the arithmetic (FADD, FSUB, FMULT, FDIV, MUL10, DIV10), the moves between
FAC, ARG and memory (MOVFM, MOVMF, MOVAF, MOVFA, CONUPK), FLOAT, QINT, INT, SGN, FCOMP, ROUND, NORMALIZE, and FIN's
digit (ADDACC). 6 cycles a call (its RTS) instead of a few dozen (a move) to thousands (a divide). The same results
bit for bit: a port of the ROM's code, checked against it on random states. The timing is no longer the //e's;
breakpoints and the trace inside those routines don't see them. In the report, a trapped call's cycles go to its
entry (`FMULT`, `MOVFM`...).

FIN itself stays on the 6502 (it reads the program through CHRGET, which programs patch); its calls a digit (MUL10,
ADDACC) are trapped.

```basic
10 X = 0: FOR I = 1 TO 500: X = X + I * 1.5 / 3.7 - I / 2: Y = SQR(I) * SIN(I): NEXT
20 PRINT X, Y
```

48.9M cycles from RUN to END, 5.0M with it, the same `-11847.973 -10.4596966`.

```basic
10 S = 0: FOR I = 1 TO 1000: M = I - INT(I / 16) * 16: S = S + M * 0.1 + SGN(M - 7) + ABS(-I) / 1E3: NEXT
```

31.0M, 11.2M with it. What's left is the interpreter's: FRMEVL, CHRGET, PTRGET (the variables), FIN, the series of
EXP / SIN.
