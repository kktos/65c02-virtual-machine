# Applesoft2 fast-form program

Load address `$0801` · 2562 bytes · 41 lines · 3 DATA statements

## Header

| File offset | Address | Bytes   | Field                      | Value     |
| ----------- | ------- | ------- | -------------------------- | --------- |
| `$0000`     | `$0801` | `A2 08` | Magic / version            | `$A2` / 8 |
| `$0002`     | `$0803` | `69 08` | First line                 | `$0869`   |
| `$0004`     | `$0805` | `5B 08` | DATA table                 | `$085B`   |
| `$0006`     | `$0807` | `12 08` | Variable declaration table | `$0812`   |
| `$0008`     | `$0809` | `01`    | REAL slots                 | 1         |
| `$0009`     | `$080A` | `06`    | INT slots                  | 6         |
| `$000A`     | `$080B` | `04`    | STR slots                  | 4         |
| `$000B`     | `$080C` | `00`    | REAL array slots           | 0         |
| `$000C`     | `$080D` | `01`    | INT array slots            | 1         |
| `$000D`     | `$080E` | `06`    | STR array slots            | 6         |
| `$000E`     | `$080F` | `00`    | FN slots                   | 0         |
| `$000F`     | `$0810` | `03 12` | Program end (exclusive)    | `$1203`   |

## Variable declarations

| File offset | Address | Bytes         | Field      | Value         |
| ----------- | ------- | ------------- | ---------- | ------------- |
| `$0011`     | `$0812` | `00 42 00 00` | REAL       | `B`, slot 0   |
| `$0015`     | `$0816` | `01 49 00 00` | INT        | `I%`, slot 0  |
| `$0019`     | `$081A` | `01 4B 00 01` | INT        | `K%`, slot 1  |
| `$001D`     | `$081E` | `01 57 00 02` | INT        | `W%`, slot 2  |
| `$0021`     | `$0822` | `01 53 4C 03` | INT        | `SL%`, slot 3 |
| `$0025`     | `$0826` | `01 4A 00 04` | INT        | `J%`, slot 4  |
| `$0029`     | `$082A` | `01 43 00 05` | INT        | `C%`, slot 5  |
| `$002D`     | `$082E` | `02 54 00 00` | STR        | `T$`, slot 0  |
| `$0031`     | `$0832` | `02 4C 00 01` | STR        | `L$`, slot 1  |
| `$0035`     | `$0836` | `02 48 00 02` | STR        | `H$`, slot 2  |
| `$0039`     | `$083A` | `02 41 00 03` | STR        | `A$`, slot 3  |
| `$003D`     | `$083E` | `04 52 00 00` | INT array  | `R%`, slot 0  |
| `$0041`     | `$0842` | `05 42 00 00` | STR array  | `B$`, slot 0  |
| `$0045`     | `$0846` | `05 46 00 01` | STR array  | `F$`, slot 1  |
| `$0049`     | `$084A` | `05 44 00 02` | STR array  | `D$`, slot 2  |
| `$004D`     | `$084E` | `05 52 00 03` | STR array  | `R$`, slot 3  |
| `$0051`     | `$0852` | `05 4E 00 04` | STR array  | `N$`, slot 4  |
| `$0055`     | `$0856` | `05 45 00 05` | STR array  | `E$`, slot 5  |
| `$0059`     | `$085A` | `FF`          | Terminator | `$FF`         |

## DATA table

| File offset | Address | Bytes         | Field        | Value                                                      |
| ----------- | ------- | ------------- | ------------ | ---------------------------------------------------------- |
| `$005A`     | `$085B` | `06 10 88 04` | DATA pointer | `$1006` (file offset `$0805`), line 1160, token at `$1003` |
| `$005E`     | `$085F` | `63 10 92 04` | DATA pointer | `$1063` (file offset `$0862`), line 1170, token at `$1060` |
| `$0062`     | `$0863` | `B5 10 9C 04` | DATA pointer | `$10B5` (file offset `$08B4`), line 1180, token at `$10B2` |
| `$0066`     | `$0867` | `00 00`       | Terminator   | `$0000`                                                    |

## Lines

### Line 5

| File offset | Address | Bytes                                                                                                                                          | Field               | Value                                               |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------------------------- | ------------------- | --------------------------------------------------- |
| `$0068`     | `$0869` | `AB 08`                                                                                                                                        | Next line           | `$08AB`                                             |
| `$006A`     | `$086B` | `05 00`                                                                                                                                        | Line number         | 5                                                   |
| `$006C`     | `$086D` | `B4`                                                                                                                                           | Keyword             | `DEFINT`                                            |
| `$006D`     | `$086E` | `43`                                                                                                                                           | Character           | `"C"`                                               |
| `$006E`     | `$086F` | `2C`                                                                                                                                           | Character           | `","`                                               |
| `$006F`     | `$0870` | `49`                                                                                                                                           | Character           | `"I"`                                               |
| `$0070`     | `$0871` | `BE`                                                                                                                                           | Keyword             | `-`                                                 |
| `$0071`     | `$0872` | `4B`                                                                                                                                           | Character           | `"K"`                                               |
| `$0072`     | `$0873` | `2C`                                                                                                                                           | Character           | `","`                                               |
| `$0073`     | `$0874` | `52`                                                                                                                                           | Character           | `"R"`                                               |
| `$0074`     | `$0875` | `2C`                                                                                                                                           | Character           | `","`                                               |
| `$0075`     | `$0876` | `53`                                                                                                                                           | Character           | `"S"`                                               |
| `$0076`     | `$0877` | `2C`                                                                                                                                           | Character           | `","`                                               |
| `$0077`     | `$0878` | `57`                                                                                                                                           | Character           | `"W"`                                               |
| `$0078`     | `$0879` | `3A`                                                                                                                                           | Statement separator | `:`                                                 |
| `$0079`     | `$087A` | `AA`                                                                                                                                           | Keyword             | `REM`                                               |
| `$007A`     | `$087B` | `20 49 4E 54 45 47 45 52 53 20 28 42 20 53 54 41 59 53 20 52 45 41 4C 3A 20 49 54 20 48 4F 4C 44 53 20 24 43 30 30 30 20 41 4E 44 20 55 50 29` | Comment text        | `" INTEGERS (B STAYS REAL: IT HOLDS $C000 AND UP)"` |
| `$00A9`     | `$08AA` | `00`                                                                                                                                           | Line terminator     | `$00`                                               |

### Line 10

| File offset | Address | Bytes                                                                                                                                                                                                                                                                  | Field                               | Value                                                                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------- | ------------------------------------------------------------------------------------------- |
| `$00AA`     | `$08AB` | `09 09`                                                                                                                                                                                                                                                                | Next line                           | `$0909`                                                                                     |
| `$00AC`     | `$08AD` | `0A 00`                                                                                                                                                                                                                                                                | Line number                         | 10                                                                                          |
| `$00AE`     | `$08AF` | `00`                                                                                                                                                                                                                                                                   | Comment line (the runtime skips it) | `$00`                                                                                       |
| `$00AF`     | `$08B0` | `AA`                                                                                                                                                                                                                                                                   | Keyword                             | `REM`                                                                                       |
| `$00B0`     | `$08B1` | `20 56 49 44 45 4F 20 43 41 52 44 3A 20 54 48 45 20 2F 2F 45 27 53 20 54 45 58 54 20 49 4E 20 43 4F 4C 4F 55 52 53 2C 20 34 30 20 43 4F 4C 55 4D 4E 53 20 28 53 45 45 20 44 4F 43 53 2F 56 49 44 45 4F 43 41 52 44 2E 4D 44 2C 20 54 48 45 20 43 4F 4E 53 4F 4C 45 29` | Comment text                        | `" VIDEO CARD: THE //E'S TEXT IN COLOURS, 40 COLUMNS (SEE DOCS/VIDEOCARD.MD, THE CONSOLE)"` |
| `$0107`     | `$0908` | `00`                                                                                                                                                                                                                                                                   | Line terminator                     | `$00`                                                                                       |

### Line 20

| File offset | Address | Bytes                                                                                                                                                                                                                                                                                                                                    | Field                               | Value                                                                                                             |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------- | ----------------------------------------------------------------------------------------------------------------- |
| `$0108`     | `$0909` | `7D 09`                                                                                                                                                                                                                                                                                                                                  | Next line                           | `$097D`                                                                                                           |
| `$010A`     | `$090B` | `14 00`                                                                                                                                                                                                                                                                                                                                  | Line number                         | 20                                                                                                                |
| `$010C`     | `$090D` | `00`                                                                                                                                                                                                                                                                                                                                     | Comment line (the runtime skips it) | `$00`                                                                                                             |
| `$010D`     | `$090E` | `AA`                                                                                                                                                                                                                                                                                                                                     | Keyword                             | `REM`                                                                                                             |
| `$010E`     | `$090F` | `20 50 52 23 4E 20 48 4F 4F 4B 53 20 54 48 45 20 43 41 52 44 27 53 20 43 4F 4E 53 4F 4C 45 3B 20 43 54 52 4C 2D 46 20 2B 20 41 20 48 45 58 20 44 49 47 49 54 20 53 45 54 53 20 54 48 45 20 46 4F 52 45 47 52 4F 55 4E 44 2C 20 43 54 52 4C 2D 42 20 2B 20 41 20 48 45 58 20 44 49 47 49 54 20 54 48 45 20 42 41 43 4B 47 52 4F 55 4E 44` | Comment text                        | `" PR#N HOOKS THE CARD'S CONSOLE; CTRL-F + A HEX DIGIT SETS THE FOREGROUND, CTRL-B + A HEX DIGIT THE BACKGROUND"` |
| `$017B`     | `$097C` | `00`                                                                                                                                                                                                                                                                                                                                     | Line terminator                     | `$00`                                                                                                             |

### Line 30

| File offset | Address | Bytes                                                                                                                                                                                                                                                                                 | Field                               | Value                                                                                            |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------- | ------------------------------------------------------------------------------------------------ |
| `$017C`     | `$097D` | `E0 09`                                                                                                                                                                                                                                                                               | Next line                           | `$09E0`                                                                                          |
| `$017E`     | `$097F` | `1E 00`                                                                                                                                                                                                                                                                               | Line number                         | 30                                                                                               |
| `$0180`     | `$0981` | `00`                                                                                                                                                                                                                                                                                  | Comment line (the runtime skips it) | `$00`                                                                                            |
| `$0181`     | `$0982` | `AA`                                                                                                                                                                                                                                                                                  | Keyword                             | `REM`                                                                                            |
| `$0182`     | `$0983` | `20 54 48 45 20 4D 4F 4E 49 54 4F 52 20 4F 4E 20 54 48 45 20 43 41 52 44 27 53 20 4F 55 54 50 55 54 2E 20 44 52 4F 50 20 54 48 49 53 20 46 49 4C 45 20 4F 4E 20 54 48 45 20 45 4D 55 4C 41 54 4F 52 3A 20 54 59 50 45 44 20 41 46 54 45 52 20 4E 45 57 2C 20 54 48 45 4E 20 52 55 4E` | Comment text                        | `" THE MONITOR ON THE CARD'S OUTPUT. DROP THIS FILE ON THE EMULATOR: TYPED AFTER NEW, THEN RUN"` |
| `$01DE`     | `$09DF` | `00`                                                                                                                                                                                                                                                                                  | Line terminator                     | `$00`                                                                                            |

### Line 40

| File offset | Address | Bytes                                                                  | Field               | Value                       |
| ----------- | ------- | ---------------------------------------------------------------------- | ------------------- | --------------------------- |
| `$01DF`     | `$09E0` | `03 0A`                                                                | Next line           | `$0A03`                     |
| `$01E1`     | `$09E2` | `28 00`                                                                | Line number         | 40                          |
| `$01E3`     | `$09E4` | `A8`                                                                   | Keyword             | `GOSUB`                     |
| `$01E4`     | `$09E5` | `23 0E E8 03`                                                          | Line target         | Line 1000 → `$0E23`         |
| `$01E8`     | `$09E9` | `3A`                                                                   | Statement separator | `:`                         |
| `$01E9`     | `$09EA` | `AA`                                                                   | Keyword             | `REM`                       |
| `$01EA`     | `$09EB` | `20 46 49 4E 44 20 54 48 45 20 43 41 52 44 3A 20 53 4C 4F 54 20 53 4C` | Comment text        | `" FIND THE CARD: SLOT SL"` |
| `$0201`     | `$0A02` | `00`                                                                   | Line terminator     | `$00`                       |

### Line 50

| File offset | Address | Bytes                                                                                          | Field               | Value                               |
| ----------- | ------- | ---------------------------------------------------------------------------------------------- | ------------------- | ----------------------------------- |
| `$0202`     | `$0A03` | `3A 0A`                                                                                        | Next line           | `$0A3A`                             |
| `$0204`     | `$0A05` | `32 00`                                                                                        | Line number         | 50                                  |
| `$0206`     | `$0A07` | `A5`                                                                                           | Keyword             | `IF`                                |
| `$0207`     | `$0A08` | `D6`                                                                                           | Keyword             | `PEEK`                              |
| `$0208`     | `$0A09` | `28`                                                                                           | Character           | `"("`                               |
| `$0209`     | `$0A0A` | `EE 1F C0`                                                                                     | 16-bit integer      | 49183                               |
| `$020C`     | `$0A0D` | `29`                                                                                           | Character           | `")"`                               |
| `$020D`     | `$0A0E` | `C4`                                                                                           | Keyword             | `>`                                 |
| `$020E`     | `$0A0F` | `EC 7F`                                                                                        | 8-bit integer       | 127                                 |
| `$0210`     | `$0A11` | `B9`                                                                                           | Keyword             | `THEN`                              |
| `$0211`     | `$0A12` | `B0`                                                                                           | Keyword             | `PRINT`                             |
| `$0212`     | `$0A13` | `DB`                                                                                           | Keyword             | `CHR$`                              |
| `$0213`     | `$0A14` | `28`                                                                                           | Character           | `"("`                               |
| `$0214`     | `$0A15` | `EC 15`                                                                                        | 8-bit integer       | 21                                  |
| `$0216`     | `$0A17` | `29`                                                                                           | Character           | `")"`                               |
| `$0217`     | `$0A18` | `3A`                                                                                           | Statement separator | `:`                                 |
| `$0218`     | `$0A19` | `AA`                                                                                           | Keyword             | `REM`                               |
| `$0219`     | `$0A1A` | `20 38 30 20 43 4F 4C 55 4D 4E 53 3A 20 43 54 52 4C 2D 55 2C 20 42 41 43 4B 20 54 4F 20 34 30` | Comment text        | `" 80 COLUMNS: CTRL-U, BACK TO 40"` |
| `$0238`     | `$0A39` | `00`                                                                                           | Line terminator     | `$00`                               |

### Line 60

| File offset | Address | Bytes                                                                        | Field               | Value                         |
| ----------- | ------- | ---------------------------------------------------------------------------- | ------------------- | ----------------------------- |
| `$0239`     | `$0A3A` | `5F 0A`                                                                      | Next line           | `$0A5F`                       |
| `$023B`     | `$0A3C` | `3C 00`                                                                      | Line number         | 60                            |
| `$023D`     | `$0A3E` | `A8`                                                                         | Keyword             | `GOSUB`                       |
| `$023E`     | `$0A3F` | `1F 0F 4C 04`                                                                | Line target         | Line 1100 → `$0F1F`           |
| `$0242`     | `$0A43` | `3A`                                                                         | Statement separator | `:`                           |
| `$0243`     | `$0A44` | `AA`                                                                         | Keyword             | `REM`                         |
| `$0244`     | `$0A45` | `20 54 48 45 20 43 4F 4E 53 4F 4C 45 20 4F 4E 2C 20 54 48 45 20 50 45 4E 53` | Comment text        | `" THE CONSOLE ON, THE PENS"` |
| `$025D`     | `$0A5E` | `00`                                                                         | Line terminator     | `$00`                         |

### Line 100

| File offset | Address | Bytes   | Field               | Value                   |
| ----------- | ------- | ------- | ------------------- | ----------------------- |
| `$025E`     | `$0A5F` | `74 0A` | Next line           | `$0A74`                 |
| `$0260`     | `$0A61` | `64 00` | Line number         | 100                     |
| `$0262`     | `$0A63` | `B0`    | Keyword             | `PRINT`                 |
| `$0263`     | `$0A64` | `F7 01` | Variable reference  | STR array slot 1 (`F$`) |
| `$0265`     | `$0A66` | `28`    | Character           | `"("`                   |
| `$0266`     | `$0A67` | `EC 0F` | 8-bit integer       | 15                      |
| `$0268`     | `$0A69` | `29`    | Character           | `")"`                   |
| `$0269`     | `$0A6A` | `F7 00` | Variable reference  | STR array slot 0 (`B$`) |
| `$026B`     | `$0A6C` | `28`    | Character           | `"("`                   |
| `$026C`     | `$0A6D` | `EC 00` | 8-bit integer       | 0                       |
| `$026E`     | `$0A6F` | `29`    | Character           | `")"`                   |
| `$026F`     | `$0A70` | `3B`    | Character           | `";"`                   |
| `$0270`     | `$0A71` | `3A`    | Statement separator | `:`                     |
| `$0271`     | `$0A72` | `96`    | Keyword             | `HOME`                  |
| `$0272`     | `$0A73` | `00`    | Line terminator     | `$00`                   |

### Line 110

| File offset | Address | Bytes                                                                                                                     | Field               | Value                                                |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | ------------------- | ---------------------------------------------------- |
| `$0273`     | `$0A74` | `BF 0A`                                                                                                                   | Next line           | `$0ABF`                                              |
| `$0275`     | `$0A76` | `6E 00`                                                                                                                   | Line number         | 110                                                  |
| `$0277`     | `$0A78` | `B0`                                                                                                                      | Keyword             | `PRINT`                                              |
| `$0278`     | `$0A79` | `F7 01`                                                                                                                   | Variable reference  | STR array slot 1 (`F$`)                              |
| `$027A`     | `$0A7B` | `28`                                                                                                                      | Character           | `"("`                                                |
| `$027B`     | `$0A7C` | `EC 0F`                                                                                                                   | 8-bit integer       | 15                                                   |
| `$027D`     | `$0A7E` | `29`                                                                                                                      | Character           | `")"`                                                |
| `$027E`     | `$0A7F` | `F7 00`                                                                                                                   | Variable reference  | STR array slot 0 (`B$`)                              |
| `$0280`     | `$0A81` | `28`                                                                                                                      | Character           | `"("`                                                |
| `$0281`     | `$0A82` | `EC 02`                                                                                                                   | 8-bit integer       | 2                                                    |
| `$0283`     | `$0A84` | `29`                                                                                                                      | Character           | `")"`                                                |
| `$0284`     | `$0A85` | `3B`                                                                                                                      | Character           | `";"`                                                |
| `$0285`     | `$0A86` | `3A`                                                                                                                      | Statement separator | `:`                                                  |
| `$0286`     | `$0A87` | `F4 00`                                                                                                                   | Variable reference  | STR slot 0 (`T$`)                                    |
| `$0288`     | `$0A89` | `C5`                                                                                                                      | Keyword             | `=`                                                  |
| `$0289`     | `$0A8A` | `F1 26 20 56 49 44 45 4F 20 43 41 52 44 3A 20 54 48 45 20 2F 2F 45 27 53 20 54 45 58 54 20 49 4E 20 43 4F 4C 4F 55 52 53` | String literal      | 38 bytes, `" VIDEO CARD: THE //E'S TEXT IN COLOURS"` |
| `$02B1`     | `$0AB2` | `3A`                                                                                                                      | Statement separator | `:`                                                  |
| `$02B2`     | `$0AB3` | `F3 02`                                                                                                                   | Variable reference  | INT slot 2 (`W%`)                                    |
| `$02B4`     | `$0AB5` | `C5`                                                                                                                      | Keyword             | `=`                                                  |
| `$02B5`     | `$0AB6` | `EC 28`                                                                                                                   | 8-bit integer       | 40                                                   |
| `$02B7`     | `$0AB8` | `3A`                                                                                                                      | Statement separator | `:`                                                  |
| `$02B8`     | `$0AB9` | `A8`                                                                                                                      | Keyword             | `GOSUB`                                              |
| `$02B9`     | `$0ABA` | `C7 10 B0 04`                                                                                                             | Line target         | Line 1200 → `$10C7`                                  |
| `$02BD`     | `$0ABE` | `00`                                                                                                                      | Line terminator     | `$00`                                                |

### Line 120

| File offset | Address | Bytes   | Field              | Value                   |
| ----------- | ------- | ------- | ------------------ | ----------------------- |
| `$02BE`     | `$0ABF` | `CB 0A` | Next line          | `$0ACB`                 |
| `$02C0`     | `$0AC1` | `78 00` | Line number        | 120                     |
| `$02C2`     | `$0AC3` | `B0`    | Keyword            | `PRINT`                 |
| `$02C3`     | `$0AC4` | `F7 00` | Variable reference | STR array slot 0 (`B$`) |
| `$02C5`     | `$0AC6` | `28`    | Character          | `"("`                   |
| `$02C6`     | `$0AC7` | `EC 00` | 8-bit integer      | 0                       |
| `$02C8`     | `$0AC9` | `29`    | Character          | `")"`                   |
| `$02C9`     | `$0ACA` | `00`    | Line terminator    | `$00`                   |

### Line 130

| File offset | Address | Bytes         | Field               | Value               |
| ----------- | ------- | ------------- | ------------------- | ------------------- |
| `$02CA`     | `$0ACB` | `F6 0A`       | Next line           | `$0AF6`             |
| `$02CC`     | `$0ACD` | `82 00`       | Line number         | 130                 |
| `$02CE`     | `$0ACF` | `81`          | Keyword             | `FOR`               |
| `$02CF`     | `$0AD0` | `F3 00`       | Variable reference  | INT slot 0 (`I%`)   |
| `$02D1`     | `$0AD2` | `C5`          | Keyword             | `=`                 |
| `$02D2`     | `$0AD3` | `EC 00`       | 8-bit integer       | 0                   |
| `$02D4`     | `$0AD5` | `B6`          | Keyword             | `TO`                |
| `$02D5`     | `$0AD6` | `EC 07`       | 8-bit integer       | 7                   |
| `$02D7`     | `$0AD8` | `3A`          | Statement separator | `:`                 |
| `$02D8`     | `$0AD9` | `F3 01`       | Variable reference  | INT slot 1 (`K%`)   |
| `$02DA`     | `$0ADB` | `C5`          | Keyword             | `=`                 |
| `$02DB`     | `$0ADC` | `F3 00`       | Variable reference  | INT slot 0 (`I%`)   |
| `$02DD`     | `$0ADE` | `3A`          | Statement separator | `:`                 |
| `$02DE`     | `$0ADF` | `A8`          | Keyword             | `GOSUB`             |
| `$02DF`     | `$0AE0` | `2F 11 14 05` | Line target         | Line 1300 → `$112F` |
| `$02E3`     | `$0AE4` | `3A`          | Statement separator | `:`                 |
| `$02E4`     | `$0AE5` | `F3 01`       | Variable reference  | INT slot 1 (`K%`)   |
| `$02E6`     | `$0AE7` | `C5`          | Keyword             | `=`                 |
| `$02E7`     | `$0AE8` | `F3 00`       | Variable reference  | INT slot 0 (`I%`)   |
| `$02E9`     | `$0AEA` | `BD`          | Keyword             | `+`                 |
| `$02EA`     | `$0AEB` | `EC 08`       | 8-bit integer       | 8                   |
| `$02EC`     | `$0AED` | `3A`          | Statement separator | `:`                 |
| `$02ED`     | `$0AEE` | `A8`          | Keyword             | `GOSUB`             |
| `$02EE`     | `$0AEF` | `2F 11 14 05` | Line target         | Line 1300 → `$112F` |
| `$02F2`     | `$0AF3` | `3A`          | Statement separator | `:`                 |
| `$02F3`     | `$0AF4` | `82`          | Keyword             | `NEXT`              |
| `$02F4`     | `$0AF5` | `00`          | Line terminator     | `$00`               |

### Line 140

| File offset | Address | Bytes                                                               | Field               | Value                              |
| ----------- | ------- | ------------------------------------------------------------------- | ------------------- | ---------------------------------- |
| `$02F5`     | `$0AF6` | `20 0B`                                                             | Next line           | `$0B20`                            |
| `$02F7`     | `$0AF8` | `8C 00`                                                             | Line number         | 140                                |
| `$02F9`     | `$0AFA` | `B0`                                                                | Keyword             | `PRINT`                            |
| `$02FA`     | `$0AFB` | `F7 00`                                                             | Variable reference  | STR array slot 0 (`B$`)            |
| `$02FC`     | `$0AFD` | `28`                                                                | Character           | `"("`                              |
| `$02FD`     | `$0AFE` | `EC 00`                                                             | 8-bit integer       | 0                                  |
| `$02FF`     | `$0B00` | `29`                                                                | Character           | `")"`                              |
| `$0300`     | `$0B01` | `3A`                                                                | Statement separator | `:`                                |
| `$0301`     | `$0B02` | `B0`                                                                | Keyword             | `PRINT`                            |
| `$0302`     | `$0B03` | `F7 01`                                                             | Variable reference  | STR array slot 1 (`F$`)            |
| `$0304`     | `$0B05` | `28`                                                                | Character           | `"("`                              |
| `$0305`     | `$0B06` | `EC 0A`                                                             | 8-bit integer       | 10                                 |
| `$0307`     | `$0B08` | `29`                                                                | Character           | `")"`                              |
| `$0308`     | `$0B09` | `F1 14 41 20 50 45 4E 20 50 45 52 20 43 48 41 52 41 43 54 45 52 3A` | String literal      | 20 bytes, `"A PEN PER CHARACTER:"` |
| `$031E`     | `$0B1F` | `00`                                                                | Line terminator     | `$00`                              |

### Line 150

| File offset | Address | Bytes                                                                                                                  | Field               | Value                                               |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | ------------------- | --------------------------------------------------- |
| `$031F`     | `$0B20` | `84 0B`                                                                                                                | Next line           | `$0B84`                                             |
| `$0321`     | `$0B22` | `96 00`                                                                                                                | Line number         | 150                                                 |
| `$0323`     | `$0B24` | `F4 00`                                                                                                                | Variable reference  | STR slot 0 (`T$`)                                   |
| `$0325`     | `$0B26` | `C5`                                                                                                                   | Keyword             | `=`                                                 |
| `$0326`     | `$0B27` | `F1 25 53 49 58 54 45 45 4E 20 50 45 4E 53 2C 20 41 4E 59 20 43 48 41 52 41 43 54 45 52 2C 20 41 4E 59 20 43 45 4C 4C` | String literal      | 37 bytes, `"SIXTEEN PENS, ANY CHARACTER, ANY CELL"` |
| `$034D`     | `$0B4E` | `3A`                                                                                                                   | Statement separator | `:`                                                 |
| `$034E`     | `$0B4F` | `81`                                                                                                                   | Keyword             | `FOR`                                               |
| `$034F`     | `$0B50` | `F3 00`                                                                                                                | Variable reference  | INT slot 0 (`I%`)                                   |
| `$0351`     | `$0B52` | `C5`                                                                                                                   | Keyword             | `=`                                                 |
| `$0352`     | `$0B53` | `EC 01`                                                                                                                | 8-bit integer       | 1                                                   |
| `$0354`     | `$0B55` | `B6`                                                                                                                   | Keyword             | `TO`                                                |
| `$0355`     | `$0B56` | `D7`                                                                                                                   | Keyword             | `LEN`                                               |
| `$0356`     | `$0B57` | `28`                                                                                                                   | Character           | `"("`                                               |
| `$0357`     | `$0B58` | `F4 00`                                                                                                                | Variable reference  | STR slot 0 (`T$`)                                   |
| `$0359`     | `$0B5A` | `29`                                                                                                                   | Character           | `")"`                                               |
| `$035A`     | `$0B5B` | `3A`                                                                                                                   | Statement separator | `:`                                                 |
| `$035B`     | `$0B5C` | `B0`                                                                                                                   | Keyword             | `PRINT`                                             |
| `$035C`     | `$0B5D` | `F7 01`                                                                                                                | Variable reference  | STR array slot 1 (`F$`)                             |
| `$035E`     | `$0B5F` | `28`                                                                                                                   | Character           | `"("`                                               |
| `$035F`     | `$0B60` | `F6 00`                                                                                                                | Variable reference  | INT array slot 0 (`R%`)                             |
| `$0361`     | `$0B62` | `28`                                                                                                                   | Character           | `"("`                                               |
| `$0362`     | `$0B63` | `F3 00`                                                                                                                | Variable reference  | INT slot 0 (`I%`)                                   |
| `$0364`     | `$0B65` | `BE`                                                                                                                   | Keyword             | `-`                                                 |
| `$0365`     | `$0B66` | `C8`                                                                                                                   | Keyword             | `INT`                                               |
| `$0366`     | `$0B67` | `28`                                                                                                                   | Character           | `"("`                                               |
| `$0367`     | `$0B68` | `F3 00`                                                                                                                | Variable reference  | INT slot 0 (`I%`)                                   |
| `$0369`     | `$0B6A` | `C0`                                                                                                                   | Keyword             | `/`                                                 |
| `$036A`     | `$0B6B` | `EC 08`                                                                                                                | 8-bit integer       | 8                                                   |
| `$036C`     | `$0B6D` | `29`                                                                                                                   | Character           | `")"`                                               |
| `$036D`     | `$0B6E` | `BF`                                                                                                                   | Keyword             | `*`                                                 |
| `$036E`     | `$0B6F` | `EC 08`                                                                                                                | 8-bit integer       | 8                                                   |
| `$0370`     | `$0B71` | `29`                                                                                                                   | Character           | `")"`                                               |
| `$0371`     | `$0B72` | `29`                                                                                                                   | Character           | `")"`                                               |
| `$0372`     | `$0B73` | `DF`                                                                                                                   | Keyword             | `MID$`                                              |
| `$0373`     | `$0B74` | `28`                                                                                                                   | Character           | `"("`                                               |
| `$0374`     | `$0B75` | `F4 00`                                                                                                                | Variable reference  | STR slot 0 (`T$`)                                   |
| `$0376`     | `$0B77` | `2C`                                                                                                                   | Character           | `","`                                               |
| `$0377`     | `$0B78` | `F3 00`                                                                                                                | Variable reference  | INT slot 0 (`I%`)                                   |
| `$0379`     | `$0B7A` | `2C`                                                                                                                   | Character           | `","`                                               |
| `$037A`     | `$0B7B` | `EC 01`                                                                                                                | 8-bit integer       | 1                                                   |
| `$037C`     | `$0B7D` | `29`                                                                                                                   | Character           | `")"`                                               |
| `$037D`     | `$0B7E` | `3B`                                                                                                                   | Character           | `";"`                                               |
| `$037E`     | `$0B7F` | `3A`                                                                                                                   | Statement separator | `:`                                                 |
| `$037F`     | `$0B80` | `82`                                                                                                                   | Keyword             | `NEXT`                                              |
| `$0380`     | `$0B81` | `3A`                                                                                                                   | Statement separator | `:`                                                 |
| `$0381`     | `$0B82` | `B0`                                                                                                                   | Keyword             | `PRINT`                                             |
| `$0382`     | `$0B83` | `00`                                                                                                                   | Line terminator     | `$00`                                               |

### Line 160

| File offset | Address | Bytes                                                                     | Field               | Value                                |
| ----------- | ------- | ------------------------------------------------------------------------- | ------------------- | ------------------------------------ |
| `$0383`     | `$0B84` | `AA 0B`                                                                   | Next line           | `$0BAA`                              |
| `$0385`     | `$0B86` | `A0 00`                                                                   | Line number         | 160                                  |
| `$0387`     | `$0B88` | `B0`                                                                      | Keyword             | `PRINT`                              |
| `$0388`     | `$0B89` | `3A`                                                                      | Statement separator | `:`                                  |
| `$0389`     | `$0B8A` | `B0`                                                                      | Keyword             | `PRINT`                              |
| `$038A`     | `$0B8B` | `F7 01`                                                                   | Variable reference  | STR array slot 1 (`F$`)              |
| `$038C`     | `$0B8D` | `28`                                                                      | Character           | `"("`                                |
| `$038D`     | `$0B8E` | `EC 0A`                                                                   | 8-bit integer       | 10                                   |
| `$038F`     | `$0B90` | `29`                                                                      | Character           | `")"`                                |
| `$0390`     | `$0B91` | `F1 16 41 20 42 41 43 4B 47 52 4F 55 4E 44 20 50 45 52 20 43 45 4C 4C 3A` | String literal      | 22 bytes, `"A BACKGROUND PER CELL:"` |
| `$03A8`     | `$0BA9` | `00`                                                                      | Line terminator     | `$00`                                |

### Line 170

| File offset | Address | Bytes                     | Field              | Value                   |
| ----------- | ------- | ------------------------- | ------------------ | ----------------------- |
| `$03A9`     | `$0BAA` | `21 0C`                   | Next line          | `$0C21`                 |
| `$03AB`     | `$0BAC` | `AA 00`                   | Line number        | 170                     |
| `$03AD`     | `$0BAE` | `B0`                      | Keyword            | `PRINT`                 |
| `$03AE`     | `$0BAF` | `F7 01`                   | Variable reference | STR array slot 1 (`F$`) |
| `$03B0`     | `$0BB1` | `28`                      | Character          | `"("`                   |
| `$03B1`     | `$0BB2` | `EC 0F`                   | 8-bit integer      | 15                      |
| `$03B3`     | `$0BB4` | `29`                      | Character          | `")"`                   |
| `$03B4`     | `$0BB5` | `F7 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$03B6`     | `$0BB7` | `28`                      | Character          | `"("`                   |
| `$03B7`     | `$0BB8` | `EC 04`                   | 8-bit integer      | 4                       |
| `$03B9`     | `$0BBA` | `29`                      | Character          | `")"`                   |
| `$03BA`     | `$0BBB` | `F1 06 20 50 41 53 53 20` | String literal     | 6 bytes, `" PASS "`     |
| `$03C2`     | `$0BC3` | `F7 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$03C4`     | `$0BC5` | `28`                      | Character          | `"("`                   |
| `$03C5`     | `$0BC6` | `EC 00`                   | 8-bit integer      | 0                       |
| `$03C7`     | `$0BC8` | `29`                      | Character          | `")"`                   |
| `$03C8`     | `$0BC9` | `F1 01 20`                | String literal     | 1 bytes, `" "`          |
| `$03CB`     | `$0BCC` | `F7 01`                   | Variable reference | STR array slot 1 (`F$`) |
| `$03CD`     | `$0BCE` | `28`                      | Character          | `"("`                   |
| `$03CE`     | `$0BCF` | `EC 00`                   | 8-bit integer      | 0                       |
| `$03D0`     | `$0BD1` | `29`                      | Character          | `")"`                   |
| `$03D1`     | `$0BD2` | `F7 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$03D3`     | `$0BD4` | `28`                      | Character          | `"("`                   |
| `$03D4`     | `$0BD5` | `EC 0D`                   | 8-bit integer      | 13                      |
| `$03D6`     | `$0BD7` | `29`                      | Character          | `")"`                   |
| `$03D7`     | `$0BD8` | `F1 06 20 57 41 52 4E 20` | String literal     | 6 bytes, `" WARN "`     |
| `$03DF`     | `$0BE0` | `F7 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$03E1`     | `$0BE2` | `28`                      | Character          | `"("`                   |
| `$03E2`     | `$0BE3` | `EC 00`                   | 8-bit integer      | 0                       |
| `$03E4`     | `$0BE5` | `29`                      | Character          | `")"`                   |
| `$03E5`     | `$0BE6` | `F1 01 20`                | String literal     | 1 bytes, `" "`          |
| `$03E8`     | `$0BE9` | `F7 01`                   | Variable reference | STR array slot 1 (`F$`) |
| `$03EA`     | `$0BEB` | `28`                      | Character          | `"("`                   |
| `$03EB`     | `$0BEC` | `EC 0F`                   | 8-bit integer      | 15                      |
| `$03ED`     | `$0BEE` | `29`                      | Character          | `")"`                   |
| `$03EE`     | `$0BEF` | `F7 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$03F0`     | `$0BF1` | `28`                      | Character          | `"("`                   |
| `$03F1`     | `$0BF2` | `EC 01`                   | 8-bit integer      | 1                       |
| `$03F3`     | `$0BF4` | `29`                      | Character          | `")"`                   |
| `$03F4`     | `$0BF5` | `F1 06 20 46 41 49 4C 20` | String literal     | 6 bytes, `" FAIL "`     |
| `$03FC`     | `$0BFD` | `F7 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$03FE`     | `$0BFF` | `28`                      | Character          | `"("`                   |
| `$03FF`     | `$0C00` | `EC 00`                   | 8-bit integer      | 0                       |
| `$0401`     | `$0C02` | `29`                      | Character          | `")"`                   |
| `$0402`     | `$0C03` | `F1 01 20`                | String literal     | 1 bytes, `" "`          |
| `$0405`     | `$0C06` | `F7 01`                   | Variable reference | STR array slot 1 (`F$`) |
| `$0407`     | `$0C08` | `28`                      | Character          | `"("`                   |
| `$0408`     | `$0C09` | `EC 0F`                   | 8-bit integer      | 15                      |
| `$040A`     | `$0C0B` | `29`                      | Character          | `")"`                   |
| `$040B`     | `$0C0C` | `F7 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$040D`     | `$0C0E` | `28`                      | Character          | `"("`                   |
| `$040E`     | `$0C0F` | `EC 06`                   | 8-bit integer      | 6                       |
| `$0410`     | `$0C11` | `29`                      | Character          | `")"`                   |
| `$0411`     | `$0C12` | `F1 06 20 49 4E 46 4F 20` | String literal     | 6 bytes, `" INFO "`     |
| `$0419`     | `$0C1A` | `F7 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$041B`     | `$0C1C` | `28`                      | Character          | `"("`                   |
| `$041C`     | `$0C1D` | `EC 00`                   | 8-bit integer      | 0                       |
| `$041E`     | `$0C1F` | `29`                      | Character          | `")"`                   |
| `$041F`     | `$0C20` | `00`                      | Line terminator    | `$00`                   |

### Line 180

| File offset | Address | Bytes                                                                                             | Field               | Value                                        |
| ----------- | ------- | ------------------------------------------------------------------------------------------------- | ------------------- | -------------------------------------------- |
| `$0420`     | `$0C21` | `4F 0C`                                                                                           | Next line           | `$0C4F`                                      |
| `$0422`     | `$0C23` | `B4 00`                                                                                           | Line number         | 180                                          |
| `$0424`     | `$0C25` | `B0`                                                                                              | Keyword             | `PRINT`                                      |
| `$0425`     | `$0C26` | `3A`                                                                                              | Statement separator | `:`                                          |
| `$0426`     | `$0C27` | `B0`                                                                                              | Keyword             | `PRINT`                                      |
| `$0427`     | `$0C28` | `F7 01`                                                                                           | Variable reference  | STR array slot 1 (`F$`)                      |
| `$0429`     | `$0C2A` | `28`                                                                                              | Character           | `"("`                                        |
| `$042A`     | `$0C2B` | `EC 0A`                                                                                           | 8-bit integer       | 10                                           |
| `$042C`     | `$0C2D` | `29`                                                                                              | Character           | `")"`                                        |
| `$042D`     | `$0C2E` | `F1 1E 49 4E 56 45 52 53 45 20 53 57 41 50 53 20 54 48 45 4D 2C 20 46 4C 41 53 48 20 54 4F 4F 3A` | String literal      | 30 bytes, `"INVERSE SWAPS THEM, FLASH TOO:"` |
| `$044D`     | `$0C4E` | `00`                                                                                              | Line terminator     | `$00`                                        |

### Line 190

| File offset | Address | Bytes                              | Field               | Value                   |
| ----------- | ------- | ---------------------------------- | ------------------- | ----------------------- |
| `$044E`     | `$0C4F` | `AE 0C`                            | Next line           | `$0CAE`                 |
| `$0450`     | `$0C51` | `BE 00`                            | Line number         | 190                     |
| `$0452`     | `$0C53` | `B0`                               | Keyword             | `PRINT`                 |
| `$0453`     | `$0C54` | `F7 01`                            | Variable reference  | STR array slot 1 (`F$`) |
| `$0455`     | `$0C56` | `28`                               | Character           | `"("`                   |
| `$0456`     | `$0C57` | `EC 0D`                            | 8-bit integer       | 13                      |
| `$0458`     | `$0C59` | `29`                               | Character           | `")"`                   |
| `$0459`     | `$0C5A` | `F7 00`                            | Variable reference  | STR array slot 0 (`B$`) |
| `$045B`     | `$0C5C` | `28`                               | Character           | `"("`                   |
| `$045C`     | `$0C5D` | `EC 02`                            | 8-bit integer       | 2                       |
| `$045E`     | `$0C5F` | `29`                               | Character           | `")"`                   |
| `$045F`     | `$0C60` | `F1 08 20 4E 4F 52 4D 41 4C 20`    | String literal      | 8 bytes, `" NORMAL "`   |
| `$0469`     | `$0C6A` | `3B`                               | Character           | `";"`                   |
| `$046A`     | `$0C6B` | `3A`                               | Statement separator | `:`                     |
| `$046B`     | `$0C6C` | `9A`                               | Keyword             | `INVERSE`               |
| `$046C`     | `$0C6D` | `3A`                               | Statement separator | `:`                     |
| `$046D`     | `$0C6E` | `B0`                               | Keyword             | `PRINT`                 |
| `$046E`     | `$0C6F` | `F1 09 20 49 4E 56 45 52 53 45 20` | String literal      | 9 bytes, `" INVERSE "`  |
| `$0479`     | `$0C7A` | `3B`                               | Character           | `";"`                   |
| `$047A`     | `$0C7B` | `3A`                               | Statement separator | `:`                     |
| `$047B`     | `$0C7C` | `99`                               | Keyword             | `NORMAL`                |
| `$047C`     | `$0C7D` | `3A`                               | Statement separator | `:`                     |
| `$047D`     | `$0C7E` | `B0`                               | Keyword             | `PRINT`                 |
| `$047E`     | `$0C7F` | `F7 00`                            | Variable reference  | STR array slot 0 (`B$`) |
| `$0480`     | `$0C81` | `28`                               | Character           | `"("`                   |
| `$0481`     | `$0C82` | `EC 00`                            | 8-bit integer       | 0                       |
| `$0483`     | `$0C84` | `29`                               | Character           | `")"`                   |
| `$0484`     | `$0C85` | `F1 01 20`                         | String literal      | 1 bytes, `" "`          |
| `$0487`     | `$0C88` | `F7 00`                            | Variable reference  | STR array slot 0 (`B$`) |
| `$0489`     | `$0C8A` | `28`                               | Character           | `"("`                   |
| `$048A`     | `$0C8B` | `EC 02`                            | 8-bit integer       | 2                       |
| `$048C`     | `$0C8D` | `29`                               | Character           | `")"`                   |
| `$048D`     | `$0C8E` | `3B`                               | Character           | `";"`                   |
| `$048E`     | `$0C8F` | `3A`                               | Statement separator | `:`                     |
| `$048F`     | `$0C90` | `9B`                               | Keyword             | `FLASH`                 |
| `$0490`     | `$0C91` | `3A`                               | Statement separator | `:`                     |
| `$0491`     | `$0C92` | `B0`                               | Keyword             | `PRINT`                 |
| `$0492`     | `$0C93` | `F1 07 20 46 4C 41 53 48 20`       | String literal      | 7 bytes, `" FLASH "`    |
| `$049B`     | `$0C9C` | `3B`                               | Character           | `";"`                   |
| `$049C`     | `$0C9D` | `3A`                               | Statement separator | `:`                     |
| `$049D`     | `$0C9E` | `99`                               | Keyword             | `NORMAL`                |
| `$049E`     | `$0C9F` | `3A`                               | Statement separator | `:`                     |
| `$049F`     | `$0CA0` | `B0`                               | Keyword             | `PRINT`                 |
| `$04A0`     | `$0CA1` | `F7 01`                            | Variable reference  | STR array slot 1 (`F$`) |
| `$04A2`     | `$0CA3` | `28`                               | Character           | `"("`                   |
| `$04A3`     | `$0CA4` | `EC 0F`                            | 8-bit integer       | 15                      |
| `$04A5`     | `$0CA6` | `29`                               | Character           | `")"`                   |
| `$04A6`     | `$0CA7` | `F7 00`                            | Variable reference  | STR array slot 0 (`B$`) |
| `$04A8`     | `$0CA9` | `28`                               | Character           | `"("`                   |
| `$04A9`     | `$0CAA` | `EC 00`                            | 8-bit integer       | 0                       |
| `$04AB`     | `$0CAC` | `29`                               | Character           | `")"`                   |
| `$04AC`     | `$0CAD` | `00`                               | Line terminator     | `$00`                   |

### Line 195

| File offset | Address | Bytes                                                                                                                                                                                                                                                                                 | Field                               | Value                                                                                            |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------- | ------------------------------------------------------------------------------------------------ |
| `$04AD`     | `$0CAE` | `11 0D`                                                                                                                                                                                                                                                                               | Next line                           | `$0D11`                                                                                          |
| `$04AF`     | `$0CB0` | `C3 00`                                                                                                                                                                                                                                                                               | Line number                         | 195                                                                                              |
| `$04B1`     | `$0CB2` | `00`                                                                                                                                                                                                                                                                                  | Comment line (the runtime skips it) | `$00`                                                                                            |
| `$04B2`     | `$0CB3` | `AA`                                                                                                                                                                                                                                                                                  | Keyword                             | `REM`                                                                                            |
| `$04B3`     | `$0CB4` | `20 54 48 45 20 52 4F 57 53 20 4D 41 44 45 20 4F 4E 43 45 2C 20 53 4C 49 43 45 53 20 4F 46 20 4F 4E 45 20 53 54 52 49 4E 47 3A 20 41 50 50 4C 45 53 4F 46 54 27 53 20 41 52 49 54 48 4D 45 54 49 43 20 49 53 20 53 4C 4F 57 20 28 44 4F 43 53 2F 50 52 4F 46 49 4C 45 52 2E 4D 44 29` | Comment text                        | `" THE ROWS MADE ONCE, SLICES OF ONE STRING: APPLESOFT'S ARITHMETIC IS SLOW (DOCS/PROFILER.MD)"` |
| `$050F`     | `$0D10` | `00`                                                                                                                                                                                                                                                                                  | Line terminator                     | `$00`                                                                                            |

### Line 196

| File offset | Address | Bytes            | Field               | Value                   |
| ----------- | ------- | ---------------- | ------------------- | ----------------------- |
| `$0510`     | `$0D11` | `6B 0D`          | Next line           | `$0D6B`                 |
| `$0512`     | `$0D13` | `C4 00`          | Line number         | 196                     |
| `$0514`     | `$0D15` | `F4 01`          | Variable reference  | STR slot 1 (`L$`)       |
| `$0516`     | `$0D17` | `C5`             | Keyword             | `=`                     |
| `$0517`     | `$0D18` | `F1 00`          | String literal      | 0 bytes, `""`           |
| `$0519`     | `$0D1A` | `3A`             | Statement separator | `:`                     |
| `$051A`     | `$0D1B` | `81`             | Keyword             | `FOR`                   |
| `$051B`     | `$0D1C` | `F3 04`          | Variable reference  | INT slot 4 (`J%`)       |
| `$051D`     | `$0D1E` | `C5`             | Keyword             | `=`                     |
| `$051E`     | `$0D1F` | `EC 00`          | 8-bit integer       | 0                       |
| `$0520`     | `$0D21` | `B6`             | Keyword             | `TO`                    |
| `$0521`     | `$0D22` | `EC 1B`          | 8-bit integer       | 27                      |
| `$0523`     | `$0D24` | `3A`             | Statement separator | `:`                     |
| `$0524`     | `$0D25` | `F4 01`          | Variable reference  | STR slot 1 (`L$`)       |
| `$0526`     | `$0D27` | `C5`             | Keyword             | `=`                     |
| `$0527`     | `$0D28` | `F4 01`          | Variable reference  | STR slot 1 (`L$`)       |
| `$0529`     | `$0D2A` | `BD`             | Keyword             | `+`                     |
| `$052A`     | `$0D2B` | `F7 00`          | Variable reference  | STR array slot 0 (`B$`) |
| `$052C`     | `$0D2D` | `28`             | Character           | `"("`                   |
| `$052D`     | `$0D2E` | `F3 04`          | Variable reference  | INT slot 4 (`J%`)       |
| `$052F`     | `$0D30` | `BE`             | Keyword             | `-`                     |
| `$0530`     | `$0D31` | `C8`             | Keyword             | `INT`                   |
| `$0531`     | `$0D32` | `28`             | Character           | `"("`                   |
| `$0532`     | `$0D33` | `F3 04`          | Variable reference  | INT slot 4 (`J%`)       |
| `$0534`     | `$0D35` | `C0`             | Keyword             | `/`                     |
| `$0535`     | `$0D36` | `EC 10`          | 8-bit integer       | 16                      |
| `$0537`     | `$0D38` | `29`             | Character           | `")"`                   |
| `$0538`     | `$0D39` | `BF`             | Keyword             | `*`                     |
| `$0539`     | `$0D3A` | `EC 10`          | 8-bit integer       | 16                      |
| `$053B`     | `$0D3C` | `29`             | Character           | `")"`                   |
| `$053C`     | `$0D3D` | `BD`             | Keyword             | `+`                     |
| `$053D`     | `$0D3E` | `F1 03 20 20 20` | String literal      | 3 bytes, `"   "`        |
| `$0542`     | `$0D43` | `3A`             | Statement separator | `:`                     |
| `$0543`     | `$0D44` | `82`             | Keyword             | `NEXT`                  |
| `$0544`     | `$0D45` | `3A`             | Statement separator | `:`                     |
| `$0545`     | `$0D46` | `81`             | Keyword             | `FOR`                   |
| `$0546`     | `$0D47` | `F3 00`          | Variable reference  | INT slot 0 (`I%`)       |
| `$0548`     | `$0D49` | `C5`             | Keyword             | `=`                     |
| `$0549`     | `$0D4A` | `EC 00`          | 8-bit integer       | 0                       |
| `$054B`     | `$0D4C` | `B6`             | Keyword             | `TO`                    |
| `$054C`     | `$0D4D` | `EC 0F`          | 8-bit integer       | 15                      |
| `$054E`     | `$0D4F` | `3A`             | Statement separator | `:`                     |
| `$054F`     | `$0D50` | `F7 03`          | Variable reference  | STR array slot 3 (`R$`) |
| `$0551`     | `$0D52` | `28`             | Character           | `"("`                   |
| `$0552`     | `$0D53` | `F3 00`          | Variable reference  | INT slot 0 (`I%`)       |
| `$0554`     | `$0D55` | `29`             | Character           | `")"`                   |
| `$0555`     | `$0D56` | `C5`             | Keyword             | `=`                     |
| `$0556`     | `$0D57` | `DF`             | Keyword             | `MID$`                  |
| `$0557`     | `$0D58` | `28`             | Character           | `"("`                   |
| `$0558`     | `$0D59` | `F4 01`          | Variable reference  | STR slot 1 (`L$`)       |
| `$055A`     | `$0D5B` | `2C`             | Character           | `","`                   |
| `$055B`     | `$0D5C` | `F3 00`          | Variable reference  | INT slot 0 (`I%`)       |
| `$055D`     | `$0D5E` | `BF`             | Keyword             | `*`                     |
| `$055E`     | `$0D5F` | `EC 05`          | 8-bit integer       | 5                       |
| `$0560`     | `$0D61` | `BD`             | Keyword             | `+`                     |
| `$0561`     | `$0D62` | `EC 01`          | 8-bit integer       | 1                       |
| `$0563`     | `$0D64` | `2C`             | Character           | `","`                   |
| `$0564`     | `$0D65` | `EC 41`          | 8-bit integer       | 65                      |
| `$0566`     | `$0D67` | `29`             | Character           | `")"`                   |
| `$0567`     | `$0D68` | `3A`             | Statement separator | `:`                     |
| `$0568`     | `$0D69` | `82`             | Keyword             | `NEXT`                  |
| `$0569`     | `$0D6A` | `00`             | Line terminator     | `$00`                   |

### Line 200

| File offset | Address | Bytes                                                                                                                        | Field               | Value                                                 |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | ------------------- | ----------------------------------------------------- |
| `$056A`     | `$0D6B` | `A9 0D`                                                                                                                      | Next line           | `$0DA9`                                               |
| `$056C`     | `$0D6D` | `C8 00`                                                                                                                      | Line number         | 200                                                   |
| `$056E`     | `$0D6F` | `B0`                                                                                                                         | Keyword             | `PRINT`                                               |
| `$056F`     | `$0D70` | `3A`                                                                                                                         | Statement separator | `:`                                                   |
| `$0570`     | `$0D71` | `B0`                                                                                                                         | Keyword             | `PRINT`                                               |
| `$0571`     | `$0D72` | `F7 01`                                                                                                                      | Variable reference  | STR array slot 1 (`F$`)                               |
| `$0573`     | `$0D74` | `28`                                                                                                                         | Character           | `"("`                                                 |
| `$0574`     | `$0D75` | `EC 07`                                                                                                                      | 8-bit integer       | 7                                                     |
| `$0576`     | `$0D77` | `29`                                                                                                                         | Character           | `")"`                                                 |
| `$0577`     | `$0D78` | `F1 27 50 52 45 53 53 20 41 20 4B 45 59 3A 20 54 48 45 20 43 4F 4C 4F 55 52 53 20 53 43 52 4F 4C 4C 20 57 49 54 48 20 49 54` | String literal      | 39 bytes, `"PRESS A KEY: THE COLOURS SCROLL WITH IT"` |
| `$05A0`     | `$0DA1` | `3B`                                                                                                                         | Character           | `";"`                                                 |
| `$05A1`     | `$0DA2` | `3A`                                                                                                                         | Statement separator | `:`                                                   |
| `$05A2`     | `$0DA3` | `B3`                                                                                                                         | Keyword             | `GET`                                                 |
| `$05A3`     | `$0DA4` | `F4 03`                                                                                                                      | Variable reference  | STR slot 3 (`A$`)                                     |
| `$05A5`     | `$0DA6` | `3A`                                                                                                                         | Statement separator | `:`                                                   |
| `$05A6`     | `$0DA7` | `B0`                                                                                                                         | Keyword             | `PRINT`                                               |
| `$05A7`     | `$0DA8` | `00`                                                                                                                         | Line terminator     | `$00`                                                 |

### Line 210

| File offset | Address | Bytes   | Field               | Value                   |
| ----------- | ------- | ------- | ------------------- | ----------------------- |
| `$05A8`     | `$0DA9` | `D3 0D` | Next line           | `$0DD3`                 |
| `$05AA`     | `$0DAB` | `D2 00` | Line number         | 210                     |
| `$05AC`     | `$0DAD` | `81`    | Keyword             | `FOR`                   |
| `$05AD`     | `$0DAE` | `F3 00` | Variable reference  | INT slot 0 (`I%`)       |
| `$05AF`     | `$0DB0` | `C5`    | Keyword             | `=`                     |
| `$05B0`     | `$0DB1` | `EC 00` | 8-bit integer       | 0                       |
| `$05B2`     | `$0DB3` | `B6`    | Keyword             | `TO`                    |
| `$05B3`     | `$0DB4` | `EC 27` | 8-bit integer       | 39                      |
| `$05B5`     | `$0DB6` | `3A`    | Statement separator | `:`                     |
| `$05B6`     | `$0DB7` | `B0`    | Keyword             | `PRINT`                 |
| `$05B7`     | `$0DB8` | `F7 03` | Variable reference  | STR array slot 3 (`R$`) |
| `$05B9`     | `$0DBA` | `28`    | Character           | `"("`                   |
| `$05BA`     | `$0DBB` | `F3 00` | Variable reference  | INT slot 0 (`I%`)       |
| `$05BC`     | `$0DBD` | `BE`    | Keyword             | `-`                     |
| `$05BD`     | `$0DBE` | `C8`    | Keyword             | `INT`                   |
| `$05BE`     | `$0DBF` | `28`    | Character           | `"("`                   |
| `$05BF`     | `$0DC0` | `F3 00` | Variable reference  | INT slot 0 (`I%`)       |
| `$05C1`     | `$0DC2` | `C0`    | Keyword             | `/`                     |
| `$05C2`     | `$0DC3` | `EC 10` | 8-bit integer       | 16                      |
| `$05C4`     | `$0DC5` | `29`    | Character           | `")"`                   |
| `$05C5`     | `$0DC6` | `BF`    | Keyword             | `*`                     |
| `$05C6`     | `$0DC7` | `EC 10` | 8-bit integer       | 16                      |
| `$05C8`     | `$0DC9` | `29`    | Character           | `")"`                   |
| `$05C9`     | `$0DCA` | `F7 00` | Variable reference  | STR array slot 0 (`B$`) |
| `$05CB`     | `$0DCC` | `28`    | Character           | `"("`                   |
| `$05CC`     | `$0DCD` | `EC 00` | 8-bit integer       | 0                       |
| `$05CE`     | `$0DCF` | `29`    | Character           | `")"`                   |
| `$05CF`     | `$0DD0` | `3A`    | Statement separator | `:`                     |
| `$05D0`     | `$0DD1` | `82`    | Keyword             | `NEXT`                  |
| `$05D1`     | `$0DD2` | `00`    | Line terminator     | `$00`                   |

### Line 220

| File offset | Address | Bytes                                                                                                            | Field              | Value                                             |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | ------------------ | ------------------------------------------------- |
| `$05D2`     | `$0DD3` | `1D 0E`                                                                                                          | Next line          | `$0E1D`                                           |
| `$05D4`     | `$0DD5` | `DC 00`                                                                                                          | Line number        | 220                                               |
| `$05D6`     | `$0DD7` | `B0`                                                                                                             | Keyword            | `PRINT`                                           |
| `$05D7`     | `$0DD8` | `F7 01`                                                                                                          | Variable reference | STR array slot 1 (`F$`)                           |
| `$05D9`     | `$0DDA` | `28`                                                                                                             | Character          | `"("`                                             |
| `$05DA`     | `$0DDB` | `EC 0C`                                                                                                          | 8-bit integer      | 12                                                |
| `$05DC`     | `$0DDD` | `29`                                                                                                             | Character          | `")"`                                             |
| `$05DD`     | `$0DDE` | `F7 00`                                                                                                          | Variable reference | STR array slot 0 (`B$`)                           |
| `$05DF`     | `$0DE0` | `28`                                                                                                             | Character          | `"("`                                             |
| `$05E0`     | `$0DE1` | `EC 00`                                                                                                          | 8-bit integer      | 0                                                 |
| `$05E2`     | `$0DE3` | `29`                                                                                                             | Character          | `")"`                                             |
| `$05E3`     | `$0DE4` | `F1 23 54 48 45 20 43 4F 4E 53 4F 4C 45 20 53 54 41 59 53 20 4F 4E 3A 20 50 52 49 4E 54 20 43 48 52 24 28 36 29` | String literal     | 35 bytes, `"THE CONSOLE STAYS ON: PRINT CHR$(6)"` |
| `$0608`     | `$0E09` | `DB`                                                                                                             | Keyword            | `CHR$`                                            |
| `$0609`     | `$0E0A` | `28`                                                                                                             | Character          | `"("`                                             |
| `$060A`     | `$0E0B` | `EC 22`                                                                                                          | 8-bit integer      | 34                                                |
| `$060C`     | `$0E0D` | `29`                                                                                                             | Character          | `")"`                                             |
| `$060D`     | `$0E0E` | `F1 01 44`                                                                                                       | String literal     | 1 bytes, `"D"`                                    |
| `$0610`     | `$0E11` | `DB`                                                                                                             | Keyword            | `CHR$`                                            |
| `$0611`     | `$0E12` | `28`                                                                                                             | Character          | `"("`                                             |
| `$0612`     | `$0E13` | `EC 22`                                                                                                          | 8-bit integer      | 34                                                |
| `$0614`     | `$0E15` | `29`                                                                                                             | Character          | `")"`                                             |
| `$0615`     | `$0E16` | `F7 01`                                                                                                          | Variable reference | STR array slot 1 (`F$`)                           |
| `$0617`     | `$0E18` | `28`                                                                                                             | Character          | `"("`                                             |
| `$0618`     | `$0E19` | `EC 0F`                                                                                                          | 8-bit integer      | 15                                                |
| `$061A`     | `$0E1B` | `29`                                                                                                             | Character          | `")"`                                             |
| `$061B`     | `$0E1C` | `00`                                                                                                             | Line terminator    | `$00`                                             |

### Line 230

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$061C`     | `$0E1D` | `23 0E` | Next line       | `$0E23` |
| `$061E`     | `$0E1F` | `E6 00` | Line number     | 230     |
| `$0620`     | `$0E21` | `80`    | Keyword         | `END`   |
| `$0621`     | `$0E22` | `00`    | Line terminator | `$00`   |

### Line 1000

| File offset | Address | Bytes                                                                                                                                                                                                                                                                                       | Field                               | Value                                                                                                |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------- | ---------------------------------------------------------------------------------------------------- |
| `$0622`     | `$0E23` | `88 0E`                                                                                                                                                                                                                                                                                     | Next line                           | `$0E88`                                                                                              |
| `$0624`     | `$0E25` | `E8 03`                                                                                                                                                                                                                                                                                     | Line number                         | 1000                                                                                                 |
| `$0626`     | `$0E27` | `00`                                                                                                                                                                                                                                                                                        | Comment line (the runtime skips it) | `$00`                                                                                                |
| `$0627`     | `$0E28` | `AA`                                                                                                                                                                                                                                                                                        | Keyword                             | `REM`                                                                                                |
| `$0628`     | `$0E29` | `20 46 49 4E 44 20 54 48 45 20 56 49 44 45 4F 20 43 41 52 44 3A 20 22 56 43 22 20 41 54 20 24 43 4E 46 30 2C 20 49 54 53 20 56 45 52 53 49 4F 4E 20 41 54 20 24 43 4E 46 32 20 28 34 3A 20 54 48 45 20 43 4F 4E 53 4F 4C 45 29 2E 20 53 4C 4F 54 43 58 52 4F 4D 20 4F 4E 20 46 49 52 53 54` | Comment text                        | `" FIND THE VIDEO CARD: \"VC\" AT $CNF0, ITS VERSION AT $CNF2 (4: THE CONSOLE). SLOTCXROM ON FIRST"` |
| `$0686`     | `$0E87` | `00`                                                                                                                                                                                                                                                                                        | Line terminator                     | `$00`                                                                                                |

### Line 1010

| File offset | Address | Bytes      | Field               | Value              |
| ----------- | ------- | ---------- | ------------------- | ------------------ |
| `$0687`     | `$0E88` | `DD 0E`    | Next line           | `$0EDD`            |
| `$0689`     | `$0E8A` | `F2 03`    | Line number         | 1010               |
| `$068B`     | `$0E8C` | `AF`       | Keyword             | `POKE`             |
| `$068C`     | `$0E8D` | `EE 06 C0` | 16-bit integer      | 49158              |
| `$068F`     | `$0E90` | `2C`       | Character           | `","`              |
| `$0690`     | `$0E91` | `EC 00`    | 8-bit integer       | 0                  |
| `$0692`     | `$0E93` | `3A`       | Statement separator | `:`                |
| `$0693`     | `$0E94` | `F3 03`    | Variable reference  | INT slot 3 (`SL%`) |
| `$0695`     | `$0E96` | `C5`       | Keyword             | `=`                |
| `$0696`     | `$0E97` | `EC 00`    | 8-bit integer       | 0                  |
| `$0698`     | `$0E99` | `3A`       | Statement separator | `:`                |
| `$0699`     | `$0E9A` | `81`       | Keyword             | `FOR`              |
| `$069A`     | `$0E9B` | `F3 00`    | Variable reference  | INT slot 0 (`I%`)  |
| `$069C`     | `$0E9D` | `C5`       | Keyword             | `=`                |
| `$069D`     | `$0E9E` | `EC 01`    | 8-bit integer       | 1                  |
| `$069F`     | `$0EA0` | `B6`       | Keyword             | `TO`               |
| `$06A0`     | `$0EA1` | `EC 07`    | 8-bit integer       | 7                  |
| `$06A2`     | `$0EA3` | `3A`       | Statement separator | `:`                |
| `$06A3`     | `$0EA4` | `F2 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$06A5`     | `$0EA6` | `C5`       | Keyword             | `=`                |
| `$06A6`     | `$0EA7` | `EE 00 C0` | 16-bit integer      | 49152              |
| `$06A9`     | `$0EAA` | `BD`       | Keyword             | `+`                |
| `$06AA`     | `$0EAB` | `F3 00`    | Variable reference  | INT slot 0 (`I%`)  |
| `$06AC`     | `$0EAD` | `BF`       | Keyword             | `*`                |
| `$06AD`     | `$0EAE` | `EE 00 01` | 16-bit integer      | 256                |
| `$06B0`     | `$0EB1` | `3A`       | Statement separator | `:`                |
| `$06B1`     | `$0EB2` | `A5`       | Keyword             | `IF`               |
| `$06B2`     | `$0EB3` | `D6`       | Keyword             | `PEEK`             |
| `$06B3`     | `$0EB4` | `28`       | Character           | `"("`              |
| `$06B4`     | `$0EB5` | `F2 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$06B6`     | `$0EB7` | `BD`       | Keyword             | `+`                |
| `$06B7`     | `$0EB8` | `EC F0`    | 8-bit integer       | 240                |
| `$06B9`     | `$0EBA` | `29`       | Character           | `")"`              |
| `$06BA`     | `$0EBB` | `C5`       | Keyword             | `=`                |
| `$06BB`     | `$0EBC` | `EC 56`    | 8-bit integer       | 86                 |
| `$06BD`     | `$0EBE` | `C2`       | Keyword             | `AND`              |
| `$06BE`     | `$0EBF` | `D6`       | Keyword             | `PEEK`             |
| `$06BF`     | `$0EC0` | `28`       | Character           | `"("`              |
| `$06C0`     | `$0EC1` | `F2 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$06C2`     | `$0EC3` | `BD`       | Keyword             | `+`                |
| `$06C3`     | `$0EC4` | `EC F1`    | 8-bit integer       | 241                |
| `$06C5`     | `$0EC6` | `29`       | Character           | `")"`              |
| `$06C6`     | `$0EC7` | `C5`       | Keyword             | `=`                |
| `$06C7`     | `$0EC8` | `EC 43`    | 8-bit integer       | 67                 |
| `$06C9`     | `$0ECA` | `C2`       | Keyword             | `AND`              |
| `$06CA`     | `$0ECB` | `D6`       | Keyword             | `PEEK`             |
| `$06CB`     | `$0ECC` | `28`       | Character           | `"("`              |
| `$06CC`     | `$0ECD` | `F2 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$06CE`     | `$0ECF` | `BD`       | Keyword             | `+`                |
| `$06CF`     | `$0ED0` | `EC F2`    | 8-bit integer       | 242                |
| `$06D1`     | `$0ED2` | `29`       | Character           | `")"`              |
| `$06D2`     | `$0ED3` | `C4`       | Keyword             | `>`                |
| `$06D3`     | `$0ED4` | `EC 03`    | 8-bit integer       | 3                  |
| `$06D5`     | `$0ED6` | `B9`       | Keyword             | `THEN`             |
| `$06D6`     | `$0ED7` | `F3 03`    | Variable reference  | INT slot 3 (`SL%`) |
| `$06D8`     | `$0ED9` | `C5`       | Keyword             | `=`                |
| `$06D9`     | `$0EDA` | `F3 00`    | Variable reference  | INT slot 0 (`I%`)  |
| `$06DB`     | `$0EDC` | `00`       | Line terminator     | `$00`              |

### Line 1020

| File offset | Address | Bytes   | Field               | Value              |
| ----------- | ------- | ------- | ------------------- | ------------------ |
| `$06DC`     | `$0EDD` | `E9 0E` | Next line           | `$0EE9`            |
| `$06DE`     | `$0EDF` | `FC 03` | Line number         | 1020               |
| `$06E0`     | `$0EE1` | `82`    | Keyword             | `NEXT`             |
| `$06E1`     | `$0EE2` | `3A`    | Statement separator | `:`                |
| `$06E2`     | `$0EE3` | `A5`    | Keyword             | `IF`               |
| `$06E3`     | `$0EE4` | `F3 03` | Variable reference  | INT slot 3 (`SL%`) |
| `$06E5`     | `$0EE6` | `B9`    | Keyword             | `THEN`             |
| `$06E6`     | `$0EE7` | `A9`    | Keyword             | `RETURN`           |
| `$06E7`     | `$0EE8` | `00`    | Line terminator     | `$00`              |

### Line 1030

| File offset | Address | Bytes                                                                                                                                       | Field               | Value                                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------- | ------------------- | ---------------------------------------------------------- |
| `$06E8`     | `$0EE9` | `1F 0F`                                                                                                                                     | Next line           | `$0F1F`                                                    |
| `$06EA`     | `$0EEB` | `06 04`                                                                                                                                     | Line number         | 1030                                                       |
| `$06EC`     | `$0EED` | `B0`                                                                                                                                        | Keyword             | `PRINT`                                                    |
| `$06ED`     | `$0EEE` | `F1 2C 4E 4F 20 56 49 44 45 4F 20 43 41 52 44 20 28 56 45 52 53 49 4F 4E 20 34 20 4F 52 20 4C 41 54 45 52 29 20 49 4E 20 41 20 53 4C 4F 54` | String literal      | 44 bytes, `"NO VIDEO CARD (VERSION 4 OR LATER) IN A SLOT"` |
| `$071B`     | `$0F1C` | `3A`                                                                                                                                        | Statement separator | `:`                                                        |
| `$071C`     | `$0F1D` | `80`                                                                                                                                        | Keyword             | `END`                                                      |
| `$071D`     | `$0F1E` | `00`                                                                                                                                        | Line terminator     | `$00`                                                      |

### Line 1100

| File offset | Address | Bytes            | Field              | Value              |
| ----------- | ------- | ---------------- | ------------------ | ------------------ |
| `$071E`     | `$0F1F` | `31 0F`          | Next line          | `$0F31`            |
| `$0720`     | `$0F21` | `4C 04`          | Line number        | 1100               |
| `$0722`     | `$0F23` | `B0`             | Keyword            | `PRINT`            |
| `$0723`     | `$0F24` | `DB`             | Keyword            | `CHR$`             |
| `$0724`     | `$0F25` | `28`             | Character          | `"("`              |
| `$0725`     | `$0F26` | `EC 04`          | 8-bit integer      | 4                  |
| `$0727`     | `$0F28` | `29`             | Character          | `")"`              |
| `$0728`     | `$0F29` | `F1 03 50 52 23` | String literal     | 3 bytes, `"PR#"`   |
| `$072D`     | `$0F2E` | `F3 03`          | Variable reference | INT slot 3 (`SL%`) |
| `$072F`     | `$0F30` | `00`             | Line terminator    | `$00`              |

### Line 1130

| File offset | Address | Bytes                                                   | Field               | Value                          |
| ----------- | ------- | ------------------------------------------------------- | ------------------- | ------------------------------ |
| `$0730`     | `$0F31` | `7D 0F`                                                 | Next line           | `$0F7D`                        |
| `$0732`     | `$0F33` | `6A 04`                                                 | Line number         | 1130                           |
| `$0734`     | `$0F35` | `F4 02`                                                 | Variable reference  | STR slot 2 (`H$`)              |
| `$0736`     | `$0F37` | `C5`                                                    | Keyword             | `=`                            |
| `$0737`     | `$0F38` | `F1 10 30 31 32 33 34 35 36 37 38 39 41 42 43 44 45 46` | String literal      | 16 bytes, `"0123456789ABCDEF"` |
| `$0749`     | `$0F4A` | `3A`                                                    | Statement separator | `:`                            |
| `$074A`     | `$0F4B` | `85`                                                    | Keyword             | `DIM`                          |
| `$074B`     | `$0F4C` | `F7 01`                                                 | Variable reference  | STR array slot 1 (`F$`)        |
| `$074D`     | `$0F4E` | `28`                                                    | Character           | `"("`                          |
| `$074E`     | `$0F4F` | `EC 0F`                                                 | 8-bit integer       | 15                             |
| `$0750`     | `$0F51` | `29`                                                    | Character           | `")"`                          |
| `$0751`     | `$0F52` | `2C`                                                    | Character           | `","`                          |
| `$0752`     | `$0F53` | `F7 00`                                                 | Variable reference  | STR array slot 0 (`B$`)        |
| `$0754`     | `$0F55` | `28`                                                    | Character           | `"("`                          |
| `$0755`     | `$0F56` | `EC 0F`                                                 | 8-bit integer       | 15                             |
| `$0757`     | `$0F58` | `29`                                                    | Character           | `")"`                          |
| `$0758`     | `$0F59` | `2C`                                                    | Character           | `","`                          |
| `$0759`     | `$0F5A` | `F7 04`                                                 | Variable reference  | STR array slot 4 (`N$`)        |
| `$075B`     | `$0F5C` | `28`                                                    | Character           | `"("`                          |
| `$075C`     | `$0F5D` | `EC 0F`                                                 | 8-bit integer       | 15                             |
| `$075E`     | `$0F5F` | `29`                                                    | Character           | `")"`                          |
| `$075F`     | `$0F60` | `2C`                                                    | Character           | `","`                          |
| `$0760`     | `$0F61` | `F6 00`                                                 | Variable reference  | INT array slot 0 (`R%`)        |
| `$0762`     | `$0F63` | `28`                                                    | Character           | `"("`                          |
| `$0763`     | `$0F64` | `EC 07`                                                 | 8-bit integer       | 7                              |
| `$0765`     | `$0F66` | `29`                                                    | Character           | `")"`                          |
| `$0766`     | `$0F67` | `2C`                                                    | Character           | `","`                          |
| `$0767`     | `$0F68` | `F7 02`                                                 | Variable reference  | STR array slot 2 (`D$`)        |
| `$0769`     | `$0F6A` | `28`                                                    | Character           | `"("`                          |
| `$076A`     | `$0F6B` | `EC 0F`                                                 | 8-bit integer       | 15                             |
| `$076C`     | `$0F6D` | `29`                                                    | Character           | `")"`                          |
| `$076D`     | `$0F6E` | `2C`                                                    | Character           | `","`                          |
| `$076E`     | `$0F6F` | `F7 05`                                                 | Variable reference  | STR array slot 5 (`E$`)        |
| `$0770`     | `$0F71` | `28`                                                    | Character           | `"("`                          |
| `$0771`     | `$0F72` | `EC 0F`                                                 | 8-bit integer       | 15                             |
| `$0773`     | `$0F74` | `29`                                                    | Character           | `")"`                          |
| `$0774`     | `$0F75` | `2C`                                                    | Character           | `","`                          |
| `$0775`     | `$0F76` | `F7 03`                                                 | Variable reference  | STR array slot 3 (`R$`)        |
| `$0777`     | `$0F78` | `28`                                                    | Character           | `"("`                          |
| `$0778`     | `$0F79` | `EC 0F`                                                 | 8-bit integer       | 15                             |
| `$077A`     | `$0F7B` | `29`                                                    | Character           | `")"`                          |
| `$077B`     | `$0F7C` | `00`                                                    | Line terminator     | `$00`                          |

### Line 1140

| File offset | Address | Bytes      | Field               | Value                   |
| ----------- | ------- | ---------- | ------------------- | ----------------------- |
| `$077C`     | `$0F7D` | `E5 0F`    | Next line           | `$0FE5`                 |
| `$077E`     | `$0F7F` | `74 04`    | Line number         | 1140                    |
| `$0780`     | `$0F81` | `81`       | Keyword             | `FOR`                   |
| `$0781`     | `$0F82` | `F3 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$0783`     | `$0F84` | `C5`       | Keyword             | `=`                     |
| `$0784`     | `$0F85` | `EC 00`    | 8-bit integer       | 0                       |
| `$0786`     | `$0F87` | `B6`       | Keyword             | `TO`                    |
| `$0787`     | `$0F88` | `EC 0F`    | 8-bit integer       | 15                      |
| `$0789`     | `$0F8A` | `3A`       | Statement separator | `:`                     |
| `$078A`     | `$0F8B` | `F7 02`    | Variable reference  | STR array slot 2 (`D$`) |
| `$078C`     | `$0F8D` | `28`       | Character           | `"("`                   |
| `$078D`     | `$0F8E` | `F3 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$078F`     | `$0F90` | `29`       | Character           | `")"`                   |
| `$0790`     | `$0F91` | `C5`       | Keyword             | `=`                     |
| `$0791`     | `$0F92` | `DF`       | Keyword             | `MID$`                  |
| `$0792`     | `$0F93` | `28`       | Character           | `"("`                   |
| `$0793`     | `$0F94` | `F4 02`    | Variable reference  | STR slot 2 (`H$`)       |
| `$0795`     | `$0F96` | `2C`       | Character           | `","`                   |
| `$0796`     | `$0F97` | `F3 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$0798`     | `$0F99` | `BD`       | Keyword             | `+`                     |
| `$0799`     | `$0F9A` | `EC 01`    | 8-bit integer       | 1                       |
| `$079B`     | `$0F9C` | `2C`       | Character           | `","`                   |
| `$079C`     | `$0F9D` | `EC 01`    | 8-bit integer       | 1                       |
| `$079E`     | `$0F9F` | `29`       | Character           | `")"`                   |
| `$079F`     | `$0FA0` | `3A`       | Statement separator | `:`                     |
| `$07A0`     | `$0FA1` | `F7 05`    | Variable reference  | STR array slot 5 (`E$`) |
| `$07A2`     | `$0FA3` | `28`       | Character           | `"("`                   |
| `$07A3`     | `$0FA4` | `F3 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$07A5`     | `$0FA6` | `29`       | Character           | `")"`                   |
| `$07A6`     | `$0FA7` | `C5`       | Keyword             | `=`                     |
| `$07A7`     | `$0FA8` | `F1 01 20` | String literal      | 1 bytes, `" "`          |
| `$07AA`     | `$0FAB` | `BD`       | Keyword             | `+`                     |
| `$07AB`     | `$0FAC` | `F7 02`    | Variable reference  | STR array slot 2 (`D$`) |
| `$07AD`     | `$0FAE` | `28`       | Character           | `"("`                   |
| `$07AE`     | `$0FAF` | `F3 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$07B0`     | `$0FB1` | `29`       | Character           | `")"`                   |
| `$07B1`     | `$0FB2` | `3A`       | Statement separator | `:`                     |
| `$07B2`     | `$0FB3` | `F7 01`    | Variable reference  | STR array slot 1 (`F$`) |
| `$07B4`     | `$0FB5` | `28`       | Character           | `"("`                   |
| `$07B5`     | `$0FB6` | `F3 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$07B7`     | `$0FB8` | `29`       | Character           | `")"`                   |
| `$07B8`     | `$0FB9` | `C5`       | Keyword             | `=`                     |
| `$07B9`     | `$0FBA` | `DB`       | Keyword             | `CHR$`                  |
| `$07BA`     | `$0FBB` | `28`       | Character           | `"("`                   |
| `$07BB`     | `$0FBC` | `EC 06`    | 8-bit integer       | 6                       |
| `$07BD`     | `$0FBE` | `29`       | Character           | `")"`                   |
| `$07BE`     | `$0FBF` | `BD`       | Keyword             | `+`                     |
| `$07BF`     | `$0FC0` | `F7 02`    | Variable reference  | STR array slot 2 (`D$`) |
| `$07C1`     | `$0FC2` | `28`       | Character           | `"("`                   |
| `$07C2`     | `$0FC3` | `F3 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$07C4`     | `$0FC5` | `29`       | Character           | `")"`                   |
| `$07C5`     | `$0FC6` | `3A`       | Statement separator | `:`                     |
| `$07C6`     | `$0FC7` | `F7 00`    | Variable reference  | STR array slot 0 (`B$`) |
| `$07C8`     | `$0FC9` | `28`       | Character           | `"("`                   |
| `$07C9`     | `$0FCA` | `F3 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$07CB`     | `$0FCC` | `29`       | Character           | `")"`                   |
| `$07CC`     | `$0FCD` | `C5`       | Keyword             | `=`                     |
| `$07CD`     | `$0FCE` | `DB`       | Keyword             | `CHR$`                  |
| `$07CE`     | `$0FCF` | `28`       | Character           | `"("`                   |
| `$07CF`     | `$0FD0` | `EC 02`    | 8-bit integer       | 2                       |
| `$07D1`     | `$0FD2` | `29`       | Character           | `")"`                   |
| `$07D2`     | `$0FD3` | `BD`       | Keyword             | `+`                     |
| `$07D3`     | `$0FD4` | `F7 02`    | Variable reference  | STR array slot 2 (`D$`) |
| `$07D5`     | `$0FD6` | `28`       | Character           | `"("`                   |
| `$07D6`     | `$0FD7` | `F3 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$07D8`     | `$0FD9` | `29`       | Character           | `")"`                   |
| `$07D9`     | `$0FDA` | `3A`       | Statement separator | `:`                     |
| `$07DA`     | `$0FDB` | `86`       | Keyword             | `READ`                  |
| `$07DB`     | `$0FDC` | `F7 04`    | Variable reference  | STR array slot 4 (`N$`) |
| `$07DD`     | `$0FDE` | `28`       | Character           | `"("`                   |
| `$07DE`     | `$0FDF` | `F3 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$07E0`     | `$0FE1` | `29`       | Character           | `")"`                   |
| `$07E1`     | `$0FE2` | `3A`       | Statement separator | `:`                     |
| `$07E2`     | `$0FE3` | `82`       | Keyword             | `NEXT`                  |
| `$07E3`     | `$0FE4` | `00`       | Line terminator     | `$00`                   |

### Line 1150

| File offset | Address | Bytes   | Field               | Value                   |
| ----------- | ------- | ------- | ------------------- | ----------------------- |
| `$07E4`     | `$0FE5` | `FF 0F` | Next line           | `$0FFF`                 |
| `$07E6`     | `$0FE7` | `7E 04` | Line number         | 1150                    |
| `$07E8`     | `$0FE9` | `81`    | Keyword             | `FOR`                   |
| `$07E9`     | `$0FEA` | `F3 00` | Variable reference  | INT slot 0 (`I%`)       |
| `$07EB`     | `$0FEC` | `C5`    | Keyword             | `=`                     |
| `$07EC`     | `$0FED` | `EC 00` | 8-bit integer       | 0                       |
| `$07EE`     | `$0FEF` | `B6`    | Keyword             | `TO`                    |
| `$07EF`     | `$0FF0` | `EC 07` | 8-bit integer       | 7                       |
| `$07F1`     | `$0FF2` | `3A`    | Statement separator | `:`                     |
| `$07F2`     | `$0FF3` | `86`    | Keyword             | `READ`                  |
| `$07F3`     | `$0FF4` | `F6 00` | Variable reference  | INT array slot 0 (`R%`) |
| `$07F5`     | `$0FF6` | `28`    | Character           | `"("`                   |
| `$07F6`     | `$0FF7` | `F3 00` | Variable reference  | INT slot 0 (`I%`)       |
| `$07F8`     | `$0FF9` | `29`    | Character           | `")"`                   |
| `$07F9`     | `$0FFA` | `3A`    | Statement separator | `:`                     |
| `$07FA`     | `$0FFB` | `82`    | Keyword             | `NEXT`                  |
| `$07FB`     | `$0FFC` | `3A`    | Statement separator | `:`                     |
| `$07FC`     | `$0FFD` | `A9`    | Keyword             | `RETURN`                |
| `$07FD`     | `$0FFE` | `00`    | Line terminator     | `$00`                   |

### Line 1160

| File offset | Address | Bytes                                    | Field           | Value           |
| ----------- | ------- | ---------------------------------------- | --------------- | --------------- |
| `$07FE`     | `$0FFF` | `5C 10`                                  | Next line       | `$105C`         |
| `$0800`     | `$1001` | `88 04`                                  | Line number     | 1160            |
| `$0802`     | `$1003` | `83 5B 10`                               | DATA            | Ends at `$105B` |
| `$0805`     | `$1006` | `02 05 42 4C 41 43 4B`                   | DATA item       | `"BLACK"`       |
| `$080C`     | `$100D` | `02 08 44 45 45 50 20 52 45 44`          | DATA item       | `"DEEP RED"`    |
| `$0816`     | `$1017` | `02 09 44 41 52 4B 20 42 4C 55 45`       | DATA item       | `"DARK BLUE"`   |
| `$0821`     | `$1022` | `02 06 50 55 52 50 4C 45`                | DATA item       | `"PURPLE"`      |
| `$0829`     | `$102A` | `02 0A 44 41 52 4B 20 47 52 45 45 4E`    | DATA item       | `"DARK GREEN"`  |
| `$0835`     | `$1036` | `02 09 44 41 52 4B 20 47 52 41 59`       | DATA item       | `"DARK GRAY"`   |
| `$0840`     | `$1041` | `02 0B 4D 45 44 49 55 4D 20 42 4C 55 45` | DATA item       | `"MEDIUM BLUE"` |
| `$084D`     | `$104E` | `02 0A 4C 49 47 48 54 20 42 4C 55 45`    | DATA item       | `"LIGHT BLUE"`  |
| `$0859`     | `$105A` | `00`                                     | DATA terminator | `$00`           |
| `$085A`     | `$105B` | `00`                                     | Line terminator | `$00`           |

### Line 1170

| File offset | Address | Bytes                                    | Field           | Value           |
| ----------- | ------- | ---------------------------------------- | --------------- | --------------- |
| `$085B`     | `$105C` | `AE 10`                                  | Next line       | `$10AE`         |
| `$085D`     | `$105E` | `92 04`                                  | Line number     | 1170            |
| `$085F`     | `$1060` | `83 AD 10`                               | DATA            | Ends at `$10AD` |
| `$0862`     | `$1063` | `02 05 42 52 4F 57 4E`                   | DATA item       | `"BROWN"`       |
| `$0869`     | `$106A` | `02 06 4F 52 41 4E 47 45`                | DATA item       | `"ORANGE"`      |
| `$0871`     | `$1072` | `02 0A 4C 49 47 48 54 20 47 52 41 59`    | DATA item       | `"LIGHT GRAY"`  |
| `$087D`     | `$107E` | `02 04 50 49 4E 4B`                      | DATA item       | `"PINK"`        |
| `$0883`     | `$1084` | `02 0B 4C 49 47 48 54 20 47 52 45 45 4E` | DATA item       | `"LIGHT GREEN"` |
| `$0890`     | `$1091` | `02 06 59 45 4C 4C 4F 57`                | DATA item       | `"YELLOW"`      |
| `$0898`     | `$1099` | `02 0A 41 51 55 41 4D 41 52 49 4E 45`    | DATA item       | `"AQUAMARINE"`  |
| `$08A4`     | `$10A5` | `02 05 57 48 49 54 45`                   | DATA item       | `"WHITE"`       |
| `$08AB`     | `$10AC` | `00`                                     | DATA terminator | `$00`           |
| `$08AC`     | `$10AD` | `00`                                     | Line terminator | `$00`           |

### Line 1180

| File offset | Address | Bytes      | Field           | Value           |
| ----------- | ------- | ---------- | --------------- | --------------- |
| `$08AD`     | `$10AE` | `C7 10`    | Next line       | `$10C7`         |
| `$08AF`     | `$10B0` | `9C 04`    | Line number     | 1180            |
| `$08B1`     | `$10B2` | `83 C6 10` | DATA            | Ends at `$10C6` |
| `$08B4`     | `$10B5` | `EB 01`    | DATA item       | 1               |
| `$08B6`     | `$10B7` | `EB 09`    | DATA item       | 9               |
| `$08B8`     | `$10B9` | `EB 0D`    | DATA item       | 13              |
| `$08BA`     | `$10BB` | `EB 0C`    | DATA item       | 12              |
| `$08BC`     | `$10BD` | `EB 0E`    | DATA item       | 14              |
| `$08BE`     | `$10BF` | `EB 07`    | DATA item       | 7               |
| `$08C0`     | `$10C1` | `EB 06`    | DATA item       | 6               |
| `$08C2`     | `$10C3` | `EB 03`    | DATA item       | 3               |
| `$08C4`     | `$10C5` | `00`       | DATA terminator | `$00`           |
| `$08C5`     | `$10C6` | `00`       | Line terminator | `$00`           |

### Line 1200

| File offset | Address | Bytes                                                                                                                                                                              | Field                               | Value                                                           |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------- | --------------------------------------------------------------- |
| `$08C6`     | `$10C7` | `09 11`                                                                                                                                                                            | Next line                           | `$1109`                                                         |
| `$08C8`     | `$10C9` | `B0 04`                                                                                                                                                                            | Line number                         | 1200                                                            |
| `$08CA`     | `$10CB` | `00`                                                                                                                                                                               | Comment line (the runtime skips it) | `$00`                                                           |
| `$08CB`     | `$10CC` | `AA`                                                                                                                                                                               | Keyword                             | `REM`                                                           |
| `$08CC`     | `$10CD` | `20 50 52 49 4E 54 20 54 24 20 49 4E 20 57 20 43 4F 4C 55 4D 4E 53 20 28 54 48 45 20 50 45 4E 27 53 20 43 4F 4C 4F 55 52 53 29 2C 20 53 50 41 43 45 53 20 41 46 54 45 52 20 49 54` | Comment text                        | `" PRINT T$ IN W COLUMNS (THE PEN'S COLOURS), SPACES AFTER IT"` |
| `$0907`     | `$1108` | `00`                                                                                                                                                                               | Line terminator                     | `$00`                                                           |

### Line 1210

| File offset | Address | Bytes   | Field               | Value             |
| ----------- | ------- | ------- | ------------------- | ----------------- |
| `$0908`     | `$1109` | `29 11` | Next line           | `$1129`           |
| `$090A`     | `$110B` | `BA 04` | Line number         | 1210              |
| `$090C`     | `$110D` | `B0`    | Keyword             | `PRINT`           |
| `$090D`     | `$110E` | `F4 00` | Variable reference  | STR slot 0 (`T$`) |
| `$090F`     | `$1110` | `3B`    | Character           | `";"`             |
| `$0910`     | `$1111` | `3A`    | Statement separator | `:`               |
| `$0911`     | `$1112` | `A5`    | Keyword             | `IF`              |
| `$0912`     | `$1113` | `D7`    | Keyword             | `LEN`             |
| `$0913`     | `$1114` | `28`    | Character           | `"("`             |
| `$0914`     | `$1115` | `F4 00` | Variable reference  | STR slot 0 (`T$`) |
| `$0916`     | `$1117` | `29`    | Character           | `")"`             |
| `$0917`     | `$1118` | `C6`    | Keyword             | `<`               |
| `$0918`     | `$1119` | `F3 02` | Variable reference  | INT slot 2 (`W%`) |
| `$091A`     | `$111B` | `B9`    | Keyword             | `THEN`            |
| `$091B`     | `$111C` | `B0`    | Keyword             | `PRINT`           |
| `$091C`     | `$111D` | `B8`    | Keyword             | `SPC(`            |
| `$091D`     | `$111E` | `F3 02` | Variable reference  | INT slot 2 (`W%`) |
| `$091F`     | `$1120` | `BE`    | Keyword             | `-`               |
| `$0920`     | `$1121` | `D7`    | Keyword             | `LEN`             |
| `$0921`     | `$1122` | `28`    | Character           | `"("`             |
| `$0922`     | `$1123` | `F4 00` | Variable reference  | STR slot 0 (`T$`) |
| `$0924`     | `$1125` | `29`    | Character           | `")"`             |
| `$0925`     | `$1126` | `29`    | Character           | `")"`             |
| `$0926`     | `$1127` | `3B`    | Character           | `";"`             |
| `$0927`     | `$1128` | `00`    | Line terminator     | `$00`             |

### Line 1220

| File offset | Address | Bytes   | Field           | Value    |
| ----------- | ------- | ------- | --------------- | -------- |
| `$0928`     | `$1129` | `2F 11` | Next line       | `$112F`  |
| `$092A`     | `$112B` | `C4 04` | Line number     | 1220     |
| `$092C`     | `$112D` | `A9`    | Keyword         | `RETURN` |
| `$092D`     | `$112E` | `00`    | Line terminator | `$00`    |

### Line 1300

| File offset | Address | Bytes                                                                                                                                                                                                                                                                     | Field                               | Value                                                                                        |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------- | -------------------------------------------------------------------------------------------- |
| `$092E`     | `$112F` | `8E 11`                                                                                                                                                                                                                                                                   | Next line                           | `$118E`                                                                                      |
| `$0930`     | `$1131` | `14 05`                                                                                                                                                                                                                                                                   | Line number                         | 1300                                                                                         |
| `$0932`     | `$1133` | `00`                                                                                                                                                                                                                                                                      | Comment line (the runtime skips it) | `$00`                                                                                        |
| `$0933`     | `$1134` | `AA`                                                                                                                                                                                                                                                                      | Keyword                             | `REM`                                                                                        |
| `$0934`     | `$1135` | `20 41 20 50 41 4C 45 54 54 45 20 45 4E 54 52 59 20 4B 2C 20 32 30 20 43 4F 4C 55 4D 4E 53 3A 20 49 54 53 20 53 57 41 54 43 48 20 28 44 41 52 4B 20 54 45 58 54 20 4F 4E 20 54 48 45 20 4C 49 47 48 54 20 4F 4E 45 53 29 2C 20 49 54 53 20 4E 41 4D 45 20 49 4E 20 49 54` | Comment text                        | `" A PALETTE ENTRY K, 20 COLUMNS: ITS SWATCH (DARK TEXT ON THE LIGHT ONES), ITS NAME IN IT"` |
| `$098C`     | `$118D` | `00`                                                                                                                                                                                                                                                                      | Line terminator                     | `$00`                                                                                        |

### Line 1310

| File offset | Address | Bytes   | Field               | Value             |
| ----------- | ------- | ------- | ------------------- | ----------------- |
| `$098D`     | `$118E` | `AB 11` | Next line           | `$11AB`           |
| `$098F`     | `$1190` | `1E 05` | Line number         | 1310              |
| `$0991`     | `$1192` | `F3 05` | Variable reference  | INT slot 5 (`C%`) |
| `$0993`     | `$1194` | `C5`    | Keyword             | `=`               |
| `$0994`     | `$1195` | `EC 0F` | 8-bit integer       | 15                |
| `$0996`     | `$1197` | `3A`    | Statement separator | `:`               |
| `$0997`     | `$1198` | `A5`    | Keyword             | `IF`              |
| `$0998`     | `$1199` | `F3 01` | Variable reference  | INT slot 1 (`K%`) |
| `$099A`     | `$119B` | `C5`    | Keyword             | `=`               |
| `$099B`     | `$119C` | `EC 07` | 8-bit integer       | 7                 |
| `$099D`     | `$119E` | `C3`    | Keyword             | `OR`              |
| `$099E`     | `$119F` | `F3 01` | Variable reference  | INT slot 1 (`K%`) |
| `$09A0`     | `$11A1` | `C4`    | Keyword             | `>`               |
| `$09A1`     | `$11A2` | `EC 08` | 8-bit integer       | 8                 |
| `$09A3`     | `$11A4` | `B9`    | Keyword             | `THEN`            |
| `$09A4`     | `$11A5` | `F3 05` | Variable reference  | INT slot 5 (`C%`) |
| `$09A6`     | `$11A7` | `C5`    | Keyword             | `=`               |
| `$09A7`     | `$11A8` | `EC 00` | 8-bit integer       | 0                 |
| `$09A9`     | `$11AA` | `00`    | Line terminator     | `$00`             |

### Line 1320

| File offset | Address | Bytes      | Field               | Value                   |
| ----------- | ------- | ---------- | ------------------- | ----------------------- |
| `$09AA`     | `$11AB` | `E3 11`    | Next line           | `$11E3`                 |
| `$09AC`     | `$11AD` | `28 05`    | Line number         | 1320                    |
| `$09AE`     | `$11AF` | `B0`       | Keyword             | `PRINT`                 |
| `$09AF`     | `$11B0` | `F7 01`    | Variable reference  | STR array slot 1 (`F$`) |
| `$09B1`     | `$11B2` | `28`       | Character           | `"("`                   |
| `$09B2`     | `$11B3` | `F3 05`    | Variable reference  | INT slot 5 (`C%`)       |
| `$09B4`     | `$11B5` | `29`       | Character           | `")"`                   |
| `$09B5`     | `$11B6` | `F7 00`    | Variable reference  | STR array slot 0 (`B$`) |
| `$09B7`     | `$11B8` | `28`       | Character           | `"("`                   |
| `$09B8`     | `$11B9` | `F3 01`    | Variable reference  | INT slot 1 (`K%`)       |
| `$09BA`     | `$11BB` | `29`       | Character           | `")"`                   |
| `$09BB`     | `$11BC` | `F7 05`    | Variable reference  | STR array slot 5 (`E$`) |
| `$09BD`     | `$11BE` | `28`       | Character           | `"("`                   |
| `$09BE`     | `$11BF` | `F3 01`    | Variable reference  | INT slot 1 (`K%`)       |
| `$09C0`     | `$11C1` | `29`       | Character           | `")"`                   |
| `$09C1`     | `$11C2` | `F1 01 20` | String literal      | 1 bytes, `" "`          |
| `$09C4`     | `$11C5` | `F7 01`    | Variable reference  | STR array slot 1 (`F$`) |
| `$09C6`     | `$11C7` | `28`       | Character           | `"("`                   |
| `$09C7`     | `$11C8` | `F3 01`    | Variable reference  | INT slot 1 (`K%`)       |
| `$09C9`     | `$11CA` | `29`       | Character           | `")"`                   |
| `$09CA`     | `$11CB` | `F7 00`    | Variable reference  | STR array slot 0 (`B$`) |
| `$09CC`     | `$11CD` | `28`       | Character           | `"("`                   |
| `$09CD`     | `$11CE` | `EC 00`    | 8-bit integer       | 0                       |
| `$09CF`     | `$11D0` | `29`       | Character           | `")"`                   |
| `$09D0`     | `$11D1` | `3B`       | Character           | `";"`                   |
| `$09D1`     | `$11D2` | `3A`       | Statement separator | `:`                     |
| `$09D2`     | `$11D3` | `A5`       | Keyword             | `IF`                    |
| `$09D3`     | `$11D4` | `F3 01`    | Variable reference  | INT slot 1 (`K%`)       |
| `$09D5`     | `$11D6` | `C5`       | Keyword             | `=`                     |
| `$09D6`     | `$11D7` | `EC 00`    | 8-bit integer       | 0                       |
| `$09D8`     | `$11D9` | `B9`       | Keyword             | `THEN`                  |
| `$09D9`     | `$11DA` | `B0`       | Keyword             | `PRINT`                 |
| `$09DA`     | `$11DB` | `F7 00`    | Variable reference  | STR array slot 0 (`B$`) |
| `$09DC`     | `$11DD` | `28`       | Character           | `"("`                   |
| `$09DD`     | `$11DE` | `EC 05`    | 8-bit integer       | 5                       |
| `$09DF`     | `$11E0` | `29`       | Character           | `")"`                   |
| `$09E0`     | `$11E1` | `3B`       | Character           | `";"`                   |
| `$09E1`     | `$11E2` | `00`       | Line terminator     | `$00`                   |

### Line 1330

| File offset | Address | Bytes         | Field               | Value                   |
| ----------- | ------- | ------------- | ------------------- | ----------------------- |
| `$09E2`     | `$11E3` | `00 00`       | Next line           | `$0000` (last line)     |
| `$09E4`     | `$11E5` | `32 05`       | Line number         | 1330                    |
| `$09E6`     | `$11E7` | `F4 00`       | Variable reference  | STR slot 0 (`T$`)       |
| `$09E8`     | `$11E9` | `C5`          | Keyword             | `=`                     |
| `$09E9`     | `$11EA` | `F1 01 20`    | String literal      | 1 bytes, `" "`          |
| `$09EC`     | `$11ED` | `BD`          | Keyword             | `+`                     |
| `$09ED`     | `$11EE` | `F7 04`       | Variable reference  | STR array slot 4 (`N$`) |
| `$09EF`     | `$11F0` | `28`          | Character           | `"("`                   |
| `$09F0`     | `$11F1` | `F3 01`       | Variable reference  | INT slot 1 (`K%`)       |
| `$09F2`     | `$11F3` | `29`          | Character           | `")"`                   |
| `$09F3`     | `$11F4` | `3A`          | Statement separator | `:`                     |
| `$09F4`     | `$11F5` | `F3 02`       | Variable reference  | INT slot 2 (`W%`)       |
| `$09F6`     | `$11F7` | `C5`          | Keyword             | `=`                     |
| `$09F7`     | `$11F8` | `EC 11`       | 8-bit integer       | 17                      |
| `$09F9`     | `$11FA` | `3A`          | Statement separator | `:`                     |
| `$09FA`     | `$11FB` | `A8`          | Keyword             | `GOSUB`                 |
| `$09FB`     | `$11FC` | `C7 10 B0 04` | Line target         | Line 1200 → `$10C7`     |
| `$09FF`     | `$1200` | `3A`          | Statement separator | `:`                     |
| `$0A00`     | `$1201` | `A9`          | Keyword             | `RETURN`                |
| `$0A01`     | `$1202` | `00`          | Line terminator     | `$00`                   |
