# Applesoft2: to do

Ideas and open questions, not yet planned.

## String literals: constants and variables

Today a string literal is stored inline in the line: `$F1`, its length, its bytes, the quotes dropped
(`APPLESOFT2.md`, Tokens). The runtime treats it as a constant: a variable assigned a literal shares it, and
the heap only holds strings built at run time.

So the token defines a constant, while what the program often means is the initial value of a variable. There are
two kinds of strings, and they should be defined differently:

- **Constants**: a text that never changes (`PRINT "HELLO"`, a prompt, a message). It can stay read-only, could be
  shared when two literals are equal, and need not sit inside the line.
- **Variables**: a value the program changes (`A$ = "..."` then `A$ = A$ + B$`). Their storage belongs with the
  other variables (the heap, a slot), not in the code.

To rethink: how the source and the fast form tell the two apart, where each is stored, and what the runtime does
when a variable is assigned a constant (share it, or copy it).
