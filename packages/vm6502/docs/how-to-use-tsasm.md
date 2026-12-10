# How to use tsAsm (notes for Claude)

tsAsm is a multi-CPU assembler (6502, 65C02, 65816, 6809, RV32I). Full syntax: `REFERENCE.md` in the tsAsm repo (https://github.com/kktos/tsAsm). Read the relevant section of it before using a directive you are unsure of.

## Run

```shell
tsasm project.yaml [-l false] [-O listing.data=expand] [-D SYMBOL=value]   # or: node path/to/tsAsm/dist/tsasm project.yaml
tsasm fmt project.yaml [--check | --init]                                   # formatter (columns come from .editorconfig)
```

- Always driven by a **project file** (YAML); paths in it are relative to it. Run from its directory.
- Errors print as `file:line:column: error: message`, with the source line. Exit code is non-zero on error. Read the message: it says what is wrong.
- `-l false` assembles without linking or writing the output (a quick syntax check).
- `-D` overrides `input.symbols` for one run; `-O` overrides `input.options`.

## Project file

```yaml
input:
    cpu: 65C02 # 6502 (default), 65C02, 65816, 6809, RV32I. `.cpu` in source can switch.
    source: src/main.asm # required
    segments:
        - { name: CODE, start: 0x0800, size: 0, resizable: true } # size 0 + resizable: grows with the code
    symbols: { DISK_KB: 800 } # constants the source starts with (as .equ)
    options: { local.prefix: "@" }
output:
    object: { path: build/out.bin }
    listing: { path: build/out.lst, pass2: true } # pass1 / pass2 / linker; a listing that lists nothing is a warning
    symbols: { enabled: true } # YAML symbol file
    segments: { enabled: true } # segment map
    linker: { script: build/x.linker.asm } # optional, instead of writing segments directly
```

Without a linker script the output runs from the lowest segment to the highest, gaps filled with zeros (max 1 MB by default, `input.linker.maxSize`).

## Source cheat sheet

```as
        .org $0800              ; set PC (prefer over `* = $0800`)
start:  lda #<table             ; < low byte, > high byte, ^ bank byte
        jsr print
        rts
:       dex                     ; anonymous label; :- previous, :+ next
        bne :-
clear:
:loop   dex                     ; local label (':' prefix): only visible between two regular labels
        bne :loop

HEIGHT .equ 25                  ; constant (labels are constants too)
count  = 1                      ; variable, reassignable (`.let` assigns out of a macro's scope)
table: .db 1, 2, "A"            ; .db/.byte .dw/.word .dl/.long .fill/.ds/.res n,v .align n,v .hex .incbin "f"
       .dw ...list              ; spread an array
       .text "AB"              ; strings: .text, .cstr (+0), .pstr (length byte first), .pstrl (16-bit length)
```

- Numbers: `$FF`, `0xFF`, `%1010`, `0b1010`, `1_000`. A one-char string is its code: `lda #"A"`. `/` is **not** integer division (`.floor()`).
- Names are case-insensitive. Comments: `;`, `//`, `/* */`.
- Directives start with a glued dot. Blocks end with `.end` or use braces `{ }`.
- Includes: `.include "f.asm"` (relative to the file it is in), `.once` at the top of a definitions file.
- Conditionals: `.if` / `.elseif` / `.else` / `.end`. Skipped branches are still syntax-checked.
- Loops: `.repeat 3 AS i [FROM 0]`, `.for x of array AS idx`, `.break`. **Loops are line generators, not scopes**: a label in a body run twice is a redefinition, so use anonymous labels.
- Macros: `.macro name a, b … .end`, called by name. Each call has its own scope (labels inside are fine to repeat).
- `.proc name … .end`: scope of its own; `.namespace ns … .end namespace`, reach with `ns::sym`.
- Functions (values, not code): `.function sq(x) = x * x`, or a `{ }` body with `.return`; call as `sq(3)`. Use `.proc` for routines.
- Structured data: `.define` blocks (YAML/JSON), `.struct Name … .end` (fields `x .byte`, `tile .word`, `.size(Name)`). See REFERENCE.md.
- Segments in source: `.segment NAME { start: $2000, size: $100, pad: $FF }`.
- Messages: `.log`, `.warning`, `.error`, `.assert cond [, warn] [, msg…]` (checked in pass 2, so forward labels are fine).
- System functions (dot and `(` glued): `.len .def .undef .hex .str .pad .iif .array .push .pop .range .map .split .join .lobyte .hibyte .floor .ceil .round .label .size .type .has .json`. System variables: `.pc .pass .segment .namespace .filename`.

- the use of .proc, like .namespace, allow to compartmentalize the source and the labels
- the use of .macro could help a lot the readability
- the use of .struct help readability and allow grouping things of the same domain

## Rules that surprise

- Anything the assembler doesn't understand is an **error**, never ignored: an unknown character (even in a skipped `.if` branch), an unknown directive, an empty expression (`lda #`), a number running into a letter (`123abc`), an address outside the CPU's space (no wrap-around).
- A variable assigned more than once can't be used before its assignment (ambiguous); a constant can be used before its definition.
- `.org` needs its address known where it's read: no symbol defined after it.
- `.dw` is little-endian except on the 6809 (big-endian).
- 65816: `.cpu 65816`; widths and mode follow `clc`/`xce`, `rep`/`sep`; instructions can't cross a bank.

## Outputs to look at

- `*.lst` listing (address, bytes, source) to check the generated code.
- `*.sym` symbol file: `name: kind type = $value ;file:line:col`, grouped by namespace. Handy to find an address.
- When changing a project, rebuild and diff the output binary to confirm byte-exact results.

## Editor

VS Code extension (`editors/vscode` in the tsAsm repo): colouring, diagnostics, go to definition, hover with values and addresses, formatting. Configure columns in `.editorconfig` (`tsasm_opcode_column`, `tsasm_operand_column`, `tsasm_comment_column`, `tsasm_indent_blocks`, all required).
