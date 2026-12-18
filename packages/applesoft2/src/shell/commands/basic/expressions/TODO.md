# Expression dispatch

- [x] Benchmark a jump table for `ATOM` in [expr.asm](expr.asm) against the original cascade.
- [x] Renumber [`FastMarker`](../core/defs.asm) to give direct `ATOM` operands and arrays consecutive ranges.

## Why the markers have these values

- The first fast compiler (`7f16598a`) kept the ROM's keyword numbers. Their range ended at `$EA` (`MID$`), so the operand markers started at `$EB` with `Int8` and ran through `$F6` with `FnName`.
- The version 5 [keyword remap](../core/fast-keywords.json) (`3f1ae643`) put `NEW` at `$EB`. `Int8` moved to `$F7`, which was freed when `DEFINT` joined the keyword table. The other markers stayed at `$EC`–`$F6`, immediately after the 108 keywords at `$80`–`$EB`. The [assembler checks for overlap](../core/tokens.asm#L16).
- Version 6 (`f554cd1e`) appended `Hex16` and `Hex8` at `$F8` and `$F9`. [`LIST`](../lister/lister.asm#L156) uses the separate markers to preserve radix, while [`ATOM`](expr.asm#L258) shares handlers by payload width. Versions 5 and 6 used the same values for their shared markers.
- The six scalar and array markers follow declaration class order (real, integer, string, then arrays in the same order). [Immediate tokenization](../shell/commands/basic/direct.asm#L432) adds the class to `RealVar`, [statement dispatch](../core/loop.asm#L101) recognizes implicit `LET` with one range check, and [assignment](../statements/let.statement.asm#L6) maps an array marker back to its scalar marker by subtracting three. [Array code](../core/arrays.asm#L209) also indexes element sizes by marker.
- Version 7 packs the nine direct operands into `$EC`–`$F4`, with decimal and hex markers adjacent by width. The arrays follow at `$F5`–`$F7`. `FnName` at `$F8` completes the slot-class sequence, and `ExtendedVar` at `$F9` is reserved for extended slots. Typed `DATA` keeps its own tag values. The [loader](../cli/cli.asm#L362) requires version 7, so earlier fast files need recompilation.

## Dispatch benchmark

The jump table with an early `Int8` branch used fewer cycles than the cascade on every workload below. It kept the 10-cycle path for small decimal literals and reduced the runtime by seven bytes. The table without that branch saved nine bytes and sped up the function-heavy workload, but increased whole-program cycles by 0.21% on the integer loop sample.

| Workload | Cascade `EVAL` cycles | Table `EVAL` cycles | Table with `Int8` branch | `EVAL` cycles saved | Whole-program cycles saved |
| --- | ---: | ---: | ---: | ---: | ---: |
| `bench.bas` | 87,488,182 | 87,518,450 | 87,395,107 | 0.106% | 0.113% |
| `bench2.bas` | 87,487,793 | 87,518,208 | 87,394,884 | 0.106% | 0.113% |
| `bench3.bas` | 3,056,763 | 3,076,102 | 3,045,783 | 0.359% | 0.222% |
| `rttest.bas` | 312,282 | 310,808 | 310,399 | 0.603% | 0.256% |
| Functions and arrays | 9,584,429 | 9,436,670 | 9,435,343 | 1.556% | 1.361% |

Savings compare the table with the early `Int8` branch against the cascade. `bench2.bas` repeats the work in `bench.bas` with timing checkpoints. All three builds produced identical screen output and entered `ATOM` the same number of times on each program.

The headless Apple IIe counted emulated 65C02 cycles from the driver that calls the runtime stub through the return to the driver. `EVAL` timings cover each outermost invocation through its return, including nested evaluation and function calls. In `bench3.bas`, the fully integer loop section took 1,664,705 cycles with the cascade, 1,670,741 with the plain table, and 1,660,719 with the early branch. The function workload combines an array read, a user-defined function, and calls to `LEN` and `ABS`.

```basic
10 DEF FN F(X)=X+LEN(S$)+$3A
20 S$="ABC": DIM A%(8): FOR J%=1 TO 8: A%(J%)=J%*7: NEXT J%
30 FOR I%=1 TO 1000: J%=I% AND 7: T=T+FN F(A%(J%+1))+ABS(-J%): NEXT I%
40 PRINT T: END
```
