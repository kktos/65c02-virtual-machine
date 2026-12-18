# Applesoft2 shell TODO

## Add `MD <path>`

- [ ] Add `MD` to the built-in command table and `HELP` in [shell.asm](shell.asm) so a new volume can create its command directory with `MD /VOLUME/BIN`.
- [ ] Reuse `GETPATH` in [resident.asm](resident.asm) for relative and absolute paths. Require a pathname and reject extra arguments. Leave the working prefix as it was.
- [ ] Add the ProDOS MLI `CREATE` parameter block in [prodos.asm](../includes/prodos.asm). Set the directory file type and storage type, and use the existing shell error handler for failures such as a duplicate name or missing parent.
- [ ] Check the resident layer size against the expression stack boundary when building.
- [ ] Add system tests for relative and absolute paths, missing arguments, duplicate names, and missing parents. In the emulator, create `BIN` on a volume that lacks it, confirm it with `CATALOG`, install `BIN/ECHO`, and run `ECHO hello`.
- [ ] Update the [shell setup instructions](../../README.md#use-the-prodos-shell) to show how to create `BIN` from the prompt.
