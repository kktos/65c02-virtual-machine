# Expression dispatch

- [ ] Benchmark a jump table for `ATOM` in [expr.asm](expr.asm). Compare total expression-evaluation cycles on representative BASIC programs, including integer-heavy loops, variable lookups, and function calls. Prioritize speed when choosing a layout.
- [ ] Explore renumbering [`FastMarker`](../core/defs.asm). Group markers that share a handler, such as `Int8` with `Hex8` and `Int16` with `Hex16`. Put direct `ATOM` operands in a compact range and keep the three array markers contiguous for `ATOMX`. A layout chosen for indexing could reduce duplicate entries and simplify the range checks or index calculation. Marker values are part of the compiled fast format, so account for existing compiled programs and coordinate changes across the compiler, readers, and runtime.

## Guarded jump table with the current markers

The scratch build used 47 bytes for dispatch, compared with 44 bytes for the current cascade. The measurements below are 65C02 dispatch cycle counts from `LDA (TP)` up to entry into the handler or `ATOMX`. They exclude handler execution.

| Operand | Cascade | Jump table |
| --- | ---: | ---: |
| `Int8` | 10 | 23 |
| `Hex8` | 14 | 23 |
| `Int16` | 18 | 23 |
| `Hex16` | 22 | 23 |
| Real literal | 26 | 23 |
| Real variable | 30 | 23 |
| Integer variable | 34 | 23 |
| String variable | 38 | 23 |
| String literal | 44 | 23 |
| Array → `ATOMX` | 45 | 31 |
| `FN` or function → `ATOMX` | 45 | 10 |

Also benchmark keeping the current `Int8` check ahead of the table. That preserves the 10-cycle path for small decimal literals, takes 27 cycles for the other direct handlers, and uses 51 bytes for dispatch.

Replace the `ATOM` dispatch through the line before `:int8` with this prototype. `ASL` produces a two-byte index modulo 256. The table base is adjusted so `Int16` selects the first entry. The fallback reloads the marker for `ATOMX`.

```asm
ATOM:
                lda     (TP)
                cmp     #FastMarker::Int16
                bcc     ATOMX
                cmp     #FastMarker::Hex8+1
                bcs     ATOMX
                asl
                tax
                jmp     (:table-(FastMarker::Int16 & $7F)*2,x)
:table
                .dw     :int16      ; Int16
                .dw     :real       ; RealLiteral
                .dw     :rvar       ; RealVar
                .dw     :ivar       ; IntVar
                .dw     :svar       ; StringVar
                .dw     :fallback   ; RealArray
                .dw     :fallback   ; IntArray
                .dw     :fallback   ; StringArray
                .dw     :fallback   ; ExtendedVar
                .dw     :lit        ; StringLiteral
                .dw     :fallback   ; FnName
                .dw     :int8       ; Int8
                .dw     :int16      ; Hex16
                .dw     :int8       ; Hex8
:fallback
                lda     (TP)
                bra     ATOMX
```
