# Applesoft2 fast-form program

Load address `$0801` · 2555 bytes · 41 lines · 3 DATA statements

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
| `$000F`     | `$0810` | `FC 11` | Program end (exclusive)    | `$11FC`   |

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
| `$005A`     | `$085B` | `01 10 88 04` | DATA pointer | `$1001` (file offset `$0800`), line 1160, token at `$0FFE` |
| `$005E`     | `$085F` | `5E 10 92 04` | DATA pointer | `$105E` (file offset `$085D`), line 1170, token at `$105B` |
| `$0062`     | `$0863` | `B0 10 9C 04` | DATA pointer | `$10B0` (file offset `$08AF`), line 1180, token at `$10AD` |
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

| File offset | Address | Bytes                                                                                                                                                                                                                                                                  | Field           | Value                                                                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------------------------------------------------------- |
| `$00AA`     | `$08AB` | `08 09`                                                                                                                                                                                                                                                                | Next line       | `$0908`                                                                                     |
| `$00AC`     | `$08AD` | `0A 00`                                                                                                                                                                                                                                                                | Line number     | 10                                                                                          |
| `$00AE`     | `$08AF` | `AA`                                                                                                                                                                                                                                                                   | Keyword         | `REM`                                                                                       |
| `$00AF`     | `$08B0` | `20 56 49 44 45 4F 20 43 41 52 44 3A 20 54 48 45 20 2F 2F 45 27 53 20 54 45 58 54 20 49 4E 20 43 4F 4C 4F 55 52 53 2C 20 34 30 20 43 4F 4C 55 4D 4E 53 20 28 53 45 45 20 44 4F 43 53 2F 56 49 44 45 4F 43 41 52 44 2E 4D 44 2C 20 54 48 45 20 43 4F 4E 53 4F 4C 45 29` | Comment text    | `" VIDEO CARD: THE //E'S TEXT IN COLOURS, 40 COLUMNS (SEE DOCS/VIDEOCARD.MD, THE CONSOLE)"` |
| `$0106`     | `$0907` | `00`                                                                                                                                                                                                                                                                   | Line terminator | `$00`                                                                                       |

### Line 20

| File offset | Address | Bytes                                                                                                                                                                                                                                                                                                                                    | Field           | Value                                                                                                             |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------------------------------------------------------------------------------- |
| `$0107`     | `$0908` | `7B 09`                                                                                                                                                                                                                                                                                                                                  | Next line       | `$097B`                                                                                                           |
| `$0109`     | `$090A` | `14 00`                                                                                                                                                                                                                                                                                                                                  | Line number     | 20                                                                                                                |
| `$010B`     | `$090C` | `AA`                                                                                                                                                                                                                                                                                                                                     | Keyword         | `REM`                                                                                                             |
| `$010C`     | `$090D` | `20 50 52 23 4E 20 48 4F 4F 4B 53 20 54 48 45 20 43 41 52 44 27 53 20 43 4F 4E 53 4F 4C 45 3B 20 43 54 52 4C 2D 46 20 2B 20 41 20 48 45 58 20 44 49 47 49 54 20 53 45 54 53 20 54 48 45 20 46 4F 52 45 47 52 4F 55 4E 44 2C 20 43 54 52 4C 2D 42 20 2B 20 41 20 48 45 58 20 44 49 47 49 54 20 54 48 45 20 42 41 43 4B 47 52 4F 55 4E 44` | Comment text    | `" PR#N HOOKS THE CARD'S CONSOLE; CTRL-F + A HEX DIGIT SETS THE FOREGROUND, CTRL-B + A HEX DIGIT THE BACKGROUND"` |
| `$0179`     | `$097A` | `00`                                                                                                                                                                                                                                                                                                                                     | Line terminator | `$00`                                                                                                             |

### Line 30

| File offset | Address | Bytes                                                                                                                                                                                                                                                                                 | Field           | Value                                                                                            |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------------------------------------------------------------ |
| `$017A`     | `$097B` | `DD 09`                                                                                                                                                                                                                                                                               | Next line       | `$09DD`                                                                                          |
| `$017C`     | `$097D` | `1E 00`                                                                                                                                                                                                                                                                               | Line number     | 30                                                                                               |
| `$017E`     | `$097F` | `AA`                                                                                                                                                                                                                                                                                  | Keyword         | `REM`                                                                                            |
| `$017F`     | `$0980` | `20 54 48 45 20 4D 4F 4E 49 54 4F 52 20 4F 4E 20 54 48 45 20 43 41 52 44 27 53 20 4F 55 54 50 55 54 2E 20 44 52 4F 50 20 54 48 49 53 20 46 49 4C 45 20 4F 4E 20 54 48 45 20 45 4D 55 4C 41 54 4F 52 3A 20 54 59 50 45 44 20 41 46 54 45 52 20 4E 45 57 2C 20 54 48 45 4E 20 52 55 4E` | Comment text    | `" THE MONITOR ON THE CARD'S OUTPUT. DROP THIS FILE ON THE EMULATOR: TYPED AFTER NEW, THEN RUN"` |
| `$01DB`     | `$09DC` | `00`                                                                                                                                                                                                                                                                                  | Line terminator | `$00`                                                                                            |

### Line 40

| File offset | Address | Bytes                                                                  | Field               | Value                       |
| ----------- | ------- | ---------------------------------------------------------------------- | ------------------- | --------------------------- |
| `$01DC`     | `$09DD` | `00 0A`                                                                | Next line           | `$0A00`                     |
| `$01DE`     | `$09DF` | `28 00`                                                                | Line number         | 40                          |
| `$01E0`     | `$09E1` | `A8`                                                                   | Keyword             | `GOSUB`                     |
| `$01E1`     | `$09E2` | `1F 0E E8 03`                                                          | Line target         | Line 1000 → `$0E1F`         |
| `$01E5`     | `$09E6` | `3A`                                                                   | Statement separator | `:`                         |
| `$01E6`     | `$09E7` | `AA`                                                                   | Keyword             | `REM`                       |
| `$01E7`     | `$09E8` | `20 46 49 4E 44 20 54 48 45 20 43 41 52 44 3A 20 53 4C 4F 54 20 53 4C` | Comment text        | `" FIND THE CARD: SLOT SL"` |
| `$01FE`     | `$09FF` | `00`                                                                   | Line terminator     | `$00`                       |

### Line 50

| File offset | Address | Bytes                                                                                          | Field               | Value                               |
| ----------- | ------- | ---------------------------------------------------------------------------------------------- | ------------------- | ----------------------------------- |
| `$01FF`     | `$0A00` | `37 0A`                                                                                        | Next line           | `$0A37`                             |
| `$0201`     | `$0A02` | `32 00`                                                                                        | Line number         | 50                                  |
| `$0203`     | `$0A04` | `A5`                                                                                           | Keyword             | `IF`                                |
| `$0204`     | `$0A05` | `D6`                                                                                           | Keyword             | `PEEK`                              |
| `$0205`     | `$0A06` | `28`                                                                                           | Character           | `"("`                               |
| `$0206`     | `$0A07` | `EE 1F C0`                                                                                     | 16-bit integer      | 49183                               |
| `$0209`     | `$0A0A` | `29`                                                                                           | Character           | `")"`                               |
| `$020A`     | `$0A0B` | `C4`                                                                                           | Keyword             | `>`                                 |
| `$020B`     | `$0A0C` | `EC 7F`                                                                                        | 8-bit integer       | 127                                 |
| `$020D`     | `$0A0E` | `B9`                                                                                           | Keyword             | `THEN`                              |
| `$020E`     | `$0A0F` | `B0`                                                                                           | Keyword             | `PRINT`                             |
| `$020F`     | `$0A10` | `DB`                                                                                           | Keyword             | `CHR$`                              |
| `$0210`     | `$0A11` | `28`                                                                                           | Character           | `"("`                               |
| `$0211`     | `$0A12` | `EC 15`                                                                                        | 8-bit integer       | 21                                  |
| `$0213`     | `$0A14` | `29`                                                                                           | Character           | `")"`                               |
| `$0214`     | `$0A15` | `3A`                                                                                           | Statement separator | `:`                                 |
| `$0215`     | `$0A16` | `AA`                                                                                           | Keyword             | `REM`                               |
| `$0216`     | `$0A17` | `20 38 30 20 43 4F 4C 55 4D 4E 53 3A 20 43 54 52 4C 2D 55 2C 20 42 41 43 4B 20 54 4F 20 34 30` | Comment text        | `" 80 COLUMNS: CTRL-U, BACK TO 40"` |
| `$0235`     | `$0A36` | `00`                                                                                           | Line terminator     | `$00`                               |

### Line 60

| File offset | Address | Bytes                                                                        | Field               | Value                         |
| ----------- | ------- | ---------------------------------------------------------------------------- | ------------------- | ----------------------------- |
| `$0236`     | `$0A37` | `5C 0A`                                                                      | Next line           | `$0A5C`                       |
| `$0238`     | `$0A39` | `3C 00`                                                                      | Line number         | 60                            |
| `$023A`     | `$0A3B` | `A8`                                                                         | Keyword             | `GOSUB`                       |
| `$023B`     | `$0A3C` | `1A 0F 4C 04`                                                                | Line target         | Line 1100 → `$0F1A`           |
| `$023F`     | `$0A40` | `3A`                                                                         | Statement separator | `:`                           |
| `$0240`     | `$0A41` | `AA`                                                                         | Keyword             | `REM`                         |
| `$0241`     | `$0A42` | `20 54 48 45 20 43 4F 4E 53 4F 4C 45 20 4F 4E 2C 20 54 48 45 20 50 45 4E 53` | Comment text        | `" THE CONSOLE ON, THE PENS"` |
| `$025A`     | `$0A5B` | `00`                                                                         | Line terminator     | `$00`                         |

### Line 100

| File offset | Address | Bytes   | Field               | Value                   |
| ----------- | ------- | ------- | ------------------- | ----------------------- |
| `$025B`     | `$0A5C` | `71 0A` | Next line           | `$0A71`                 |
| `$025D`     | `$0A5E` | `64 00` | Line number         | 100                     |
| `$025F`     | `$0A60` | `B0`    | Keyword             | `PRINT`                 |
| `$0260`     | `$0A61` | `F7 01` | Variable reference  | STR array slot 1 (`F$`) |
| `$0262`     | `$0A63` | `28`    | Character           | `"("`                   |
| `$0263`     | `$0A64` | `EC 0F` | 8-bit integer       | 15                      |
| `$0265`     | `$0A66` | `29`    | Character           | `")"`                   |
| `$0266`     | `$0A67` | `F7 00` | Variable reference  | STR array slot 0 (`B$`) |
| `$0268`     | `$0A69` | `28`    | Character           | `"("`                   |
| `$0269`     | `$0A6A` | `EC 00` | 8-bit integer       | 0                       |
| `$026B`     | `$0A6C` | `29`    | Character           | `")"`                   |
| `$026C`     | `$0A6D` | `3B`    | Character           | `";"`                   |
| `$026D`     | `$0A6E` | `3A`    | Statement separator | `:`                     |
| `$026E`     | `$0A6F` | `96`    | Keyword             | `HOME`                  |
| `$026F`     | `$0A70` | `00`    | Line terminator     | `$00`                   |

### Line 110

| File offset | Address | Bytes                                                                                                                     | Field               | Value                                                |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | ------------------- | ---------------------------------------------------- |
| `$0270`     | `$0A71` | `BC 0A`                                                                                                                   | Next line           | `$0ABC`                                              |
| `$0272`     | `$0A73` | `6E 00`                                                                                                                   | Line number         | 110                                                  |
| `$0274`     | `$0A75` | `B0`                                                                                                                      | Keyword             | `PRINT`                                              |
| `$0275`     | `$0A76` | `F7 01`                                                                                                                   | Variable reference  | STR array slot 1 (`F$`)                              |
| `$0277`     | `$0A78` | `28`                                                                                                                      | Character           | `"("`                                                |
| `$0278`     | `$0A79` | `EC 0F`                                                                                                                   | 8-bit integer       | 15                                                   |
| `$027A`     | `$0A7B` | `29`                                                                                                                      | Character           | `")"`                                                |
| `$027B`     | `$0A7C` | `F7 00`                                                                                                                   | Variable reference  | STR array slot 0 (`B$`)                              |
| `$027D`     | `$0A7E` | `28`                                                                                                                      | Character           | `"("`                                                |
| `$027E`     | `$0A7F` | `EC 02`                                                                                                                   | 8-bit integer       | 2                                                    |
| `$0280`     | `$0A81` | `29`                                                                                                                      | Character           | `")"`                                                |
| `$0281`     | `$0A82` | `3B`                                                                                                                      | Character           | `";"`                                                |
| `$0282`     | `$0A83` | `3A`                                                                                                                      | Statement separator | `:`                                                  |
| `$0283`     | `$0A84` | `F4 00`                                                                                                                   | Variable reference  | STR slot 0 (`T$`)                                    |
| `$0285`     | `$0A86` | `C5`                                                                                                                      | Keyword             | `=`                                                  |
| `$0286`     | `$0A87` | `F1 26 20 56 49 44 45 4F 20 43 41 52 44 3A 20 54 48 45 20 2F 2F 45 27 53 20 54 45 58 54 20 49 4E 20 43 4F 4C 4F 55 52 53` | String literal      | 38 bytes, `" VIDEO CARD: THE //E'S TEXT IN COLOURS"` |
| `$02AE`     | `$0AAF` | `3A`                                                                                                                      | Statement separator | `:`                                                  |
| `$02AF`     | `$0AB0` | `F3 02`                                                                                                                   | Variable reference  | INT slot 2 (`W%`)                                    |
| `$02B1`     | `$0AB2` | `C5`                                                                                                                      | Keyword             | `=`                                                  |
| `$02B2`     | `$0AB3` | `EC 28`                                                                                                                   | 8-bit integer       | 40                                                   |
| `$02B4`     | `$0AB5` | `3A`                                                                                                                      | Statement separator | `:`                                                  |
| `$02B5`     | `$0AB6` | `A8`                                                                                                                      | Keyword             | `GOSUB`                                              |
| `$02B6`     | `$0AB7` | `C2 10 B0 04`                                                                                                             | Line target         | Line 1200 → `$10C2`                                  |
| `$02BA`     | `$0ABB` | `00`                                                                                                                      | Line terminator     | `$00`                                                |

### Line 120

| File offset | Address | Bytes   | Field              | Value                   |
| ----------- | ------- | ------- | ------------------ | ----------------------- |
| `$02BB`     | `$0ABC` | `C8 0A` | Next line          | `$0AC8`                 |
| `$02BD`     | `$0ABE` | `78 00` | Line number        | 120                     |
| `$02BF`     | `$0AC0` | `B0`    | Keyword            | `PRINT`                 |
| `$02C0`     | `$0AC1` | `F7 00` | Variable reference | STR array slot 0 (`B$`) |
| `$02C2`     | `$0AC3` | `28`    | Character          | `"("`                   |
| `$02C3`     | `$0AC4` | `EC 00` | 8-bit integer      | 0                       |
| `$02C5`     | `$0AC6` | `29`    | Character          | `")"`                   |
| `$02C6`     | `$0AC7` | `00`    | Line terminator    | `$00`                   |

### Line 130

| File offset | Address | Bytes         | Field               | Value               |
| ----------- | ------- | ------------- | ------------------- | ------------------- |
| `$02C7`     | `$0AC8` | `F3 0A`       | Next line           | `$0AF3`             |
| `$02C9`     | `$0ACA` | `82 00`       | Line number         | 130                 |
| `$02CB`     | `$0ACC` | `81`          | Keyword             | `FOR`               |
| `$02CC`     | `$0ACD` | `F3 00`       | Variable reference  | INT slot 0 (`I%`)   |
| `$02CE`     | `$0ACF` | `C5`          | Keyword             | `=`                 |
| `$02CF`     | `$0AD0` | `EC 00`       | 8-bit integer       | 0                   |
| `$02D1`     | `$0AD2` | `B6`          | Keyword             | `TO`                |
| `$02D2`     | `$0AD3` | `EC 07`       | 8-bit integer       | 7                   |
| `$02D4`     | `$0AD5` | `3A`          | Statement separator | `:`                 |
| `$02D5`     | `$0AD6` | `F3 01`       | Variable reference  | INT slot 1 (`K%`)   |
| `$02D7`     | `$0AD8` | `C5`          | Keyword             | `=`                 |
| `$02D8`     | `$0AD9` | `F3 00`       | Variable reference  | INT slot 0 (`I%`)   |
| `$02DA`     | `$0ADB` | `3A`          | Statement separator | `:`                 |
| `$02DB`     | `$0ADC` | `A8`          | Keyword             | `GOSUB`             |
| `$02DC`     | `$0ADD` | `29 11 14 05` | Line target         | Line 1300 → `$1129` |
| `$02E0`     | `$0AE1` | `3A`          | Statement separator | `:`                 |
| `$02E1`     | `$0AE2` | `F3 01`       | Variable reference  | INT slot 1 (`K%`)   |
| `$02E3`     | `$0AE4` | `C5`          | Keyword             | `=`                 |
| `$02E4`     | `$0AE5` | `F3 00`       | Variable reference  | INT slot 0 (`I%`)   |
| `$02E6`     | `$0AE7` | `BD`          | Keyword             | `+`                 |
| `$02E7`     | `$0AE8` | `EC 08`       | 8-bit integer       | 8                   |
| `$02E9`     | `$0AEA` | `3A`          | Statement separator | `:`                 |
| `$02EA`     | `$0AEB` | `A8`          | Keyword             | `GOSUB`             |
| `$02EB`     | `$0AEC` | `29 11 14 05` | Line target         | Line 1300 → `$1129` |
| `$02EF`     | `$0AF0` | `3A`          | Statement separator | `:`                 |
| `$02F0`     | `$0AF1` | `82`          | Keyword             | `NEXT`              |
| `$02F1`     | `$0AF2` | `00`          | Line terminator     | `$00`               |

### Line 140

| File offset | Address | Bytes                                                               | Field               | Value                              |
| ----------- | ------- | ------------------------------------------------------------------- | ------------------- | ---------------------------------- |
| `$02F2`     | `$0AF3` | `1D 0B`                                                             | Next line           | `$0B1D`                            |
| `$02F4`     | `$0AF5` | `8C 00`                                                             | Line number         | 140                                |
| `$02F6`     | `$0AF7` | `B0`                                                                | Keyword             | `PRINT`                            |
| `$02F7`     | `$0AF8` | `F7 00`                                                             | Variable reference  | STR array slot 0 (`B$`)            |
| `$02F9`     | `$0AFA` | `28`                                                                | Character           | `"("`                              |
| `$02FA`     | `$0AFB` | `EC 00`                                                             | 8-bit integer       | 0                                  |
| `$02FC`     | `$0AFD` | `29`                                                                | Character           | `")"`                              |
| `$02FD`     | `$0AFE` | `3A`                                                                | Statement separator | `:`                                |
| `$02FE`     | `$0AFF` | `B0`                                                                | Keyword             | `PRINT`                            |
| `$02FF`     | `$0B00` | `F7 01`                                                             | Variable reference  | STR array slot 1 (`F$`)            |
| `$0301`     | `$0B02` | `28`                                                                | Character           | `"("`                              |
| `$0302`     | `$0B03` | `EC 0A`                                                             | 8-bit integer       | 10                                 |
| `$0304`     | `$0B05` | `29`                                                                | Character           | `")"`                              |
| `$0305`     | `$0B06` | `F1 14 41 20 50 45 4E 20 50 45 52 20 43 48 41 52 41 43 54 45 52 3A` | String literal      | 20 bytes, `"A PEN PER CHARACTER:"` |
| `$031B`     | `$0B1C` | `00`                                                                | Line terminator     | `$00`                              |

### Line 150

| File offset | Address | Bytes                                                                                                                  | Field               | Value                                               |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | ------------------- | --------------------------------------------------- |
| `$031C`     | `$0B1D` | `81 0B`                                                                                                                | Next line           | `$0B81`                                             |
| `$031E`     | `$0B1F` | `96 00`                                                                                                                | Line number         | 150                                                 |
| `$0320`     | `$0B21` | `F4 00`                                                                                                                | Variable reference  | STR slot 0 (`T$`)                                   |
| `$0322`     | `$0B23` | `C5`                                                                                                                   | Keyword             | `=`                                                 |
| `$0323`     | `$0B24` | `F1 25 53 49 58 54 45 45 4E 20 50 45 4E 53 2C 20 41 4E 59 20 43 48 41 52 41 43 54 45 52 2C 20 41 4E 59 20 43 45 4C 4C` | String literal      | 37 bytes, `"SIXTEEN PENS, ANY CHARACTER, ANY CELL"` |
| `$034A`     | `$0B4B` | `3A`                                                                                                                   | Statement separator | `:`                                                 |
| `$034B`     | `$0B4C` | `81`                                                                                                                   | Keyword             | `FOR`                                               |
| `$034C`     | `$0B4D` | `F3 00`                                                                                                                | Variable reference  | INT slot 0 (`I%`)                                   |
| `$034E`     | `$0B4F` | `C5`                                                                                                                   | Keyword             | `=`                                                 |
| `$034F`     | `$0B50` | `EC 01`                                                                                                                | 8-bit integer       | 1                                                   |
| `$0351`     | `$0B52` | `B6`                                                                                                                   | Keyword             | `TO`                                                |
| `$0352`     | `$0B53` | `D7`                                                                                                                   | Keyword             | `LEN`                                               |
| `$0353`     | `$0B54` | `28`                                                                                                                   | Character           | `"("`                                               |
| `$0354`     | `$0B55` | `F4 00`                                                                                                                | Variable reference  | STR slot 0 (`T$`)                                   |
| `$0356`     | `$0B57` | `29`                                                                                                                   | Character           | `")"`                                               |
| `$0357`     | `$0B58` | `3A`                                                                                                                   | Statement separator | `:`                                                 |
| `$0358`     | `$0B59` | `B0`                                                                                                                   | Keyword             | `PRINT`                                             |
| `$0359`     | `$0B5A` | `F7 01`                                                                                                                | Variable reference  | STR array slot 1 (`F$`)                             |
| `$035B`     | `$0B5C` | `28`                                                                                                                   | Character           | `"("`                                               |
| `$035C`     | `$0B5D` | `F6 00`                                                                                                                | Variable reference  | INT array slot 0 (`R%`)                             |
| `$035E`     | `$0B5F` | `28`                                                                                                                   | Character           | `"("`                                               |
| `$035F`     | `$0B60` | `F3 00`                                                                                                                | Variable reference  | INT slot 0 (`I%`)                                   |
| `$0361`     | `$0B62` | `BE`                                                                                                                   | Keyword             | `-`                                                 |
| `$0362`     | `$0B63` | `C8`                                                                                                                   | Keyword             | `INT`                                               |
| `$0363`     | `$0B64` | `28`                                                                                                                   | Character           | `"("`                                               |
| `$0364`     | `$0B65` | `F3 00`                                                                                                                | Variable reference  | INT slot 0 (`I%`)                                   |
| `$0366`     | `$0B67` | `C0`                                                                                                                   | Keyword             | `/`                                                 |
| `$0367`     | `$0B68` | `EC 08`                                                                                                                | 8-bit integer       | 8                                                   |
| `$0369`     | `$0B6A` | `29`                                                                                                                   | Character           | `")"`                                               |
| `$036A`     | `$0B6B` | `BF`                                                                                                                   | Keyword             | `*`                                                 |
| `$036B`     | `$0B6C` | `EC 08`                                                                                                                | 8-bit integer       | 8                                                   |
| `$036D`     | `$0B6E` | `29`                                                                                                                   | Character           | `")"`                                               |
| `$036E`     | `$0B6F` | `29`                                                                                                                   | Character           | `")"`                                               |
| `$036F`     | `$0B70` | `DF`                                                                                                                   | Keyword             | `MID$`                                              |
| `$0370`     | `$0B71` | `28`                                                                                                                   | Character           | `"("`                                               |
| `$0371`     | `$0B72` | `F4 00`                                                                                                                | Variable reference  | STR slot 0 (`T$`)                                   |
| `$0373`     | `$0B74` | `2C`                                                                                                                   | Character           | `","`                                               |
| `$0374`     | `$0B75` | `F3 00`                                                                                                                | Variable reference  | INT slot 0 (`I%`)                                   |
| `$0376`     | `$0B77` | `2C`                                                                                                                   | Character           | `","`                                               |
| `$0377`     | `$0B78` | `EC 01`                                                                                                                | 8-bit integer       | 1                                                   |
| `$0379`     | `$0B7A` | `29`                                                                                                                   | Character           | `")"`                                               |
| `$037A`     | `$0B7B` | `3B`                                                                                                                   | Character           | `";"`                                               |
| `$037B`     | `$0B7C` | `3A`                                                                                                                   | Statement separator | `:`                                                 |
| `$037C`     | `$0B7D` | `82`                                                                                                                   | Keyword             | `NEXT`                                              |
| `$037D`     | `$0B7E` | `3A`                                                                                                                   | Statement separator | `:`                                                 |
| `$037E`     | `$0B7F` | `B0`                                                                                                                   | Keyword             | `PRINT`                                             |
| `$037F`     | `$0B80` | `00`                                                                                                                   | Line terminator     | `$00`                                               |

### Line 160

| File offset | Address | Bytes                                                                     | Field               | Value                                |
| ----------- | ------- | ------------------------------------------------------------------------- | ------------------- | ------------------------------------ |
| `$0380`     | `$0B81` | `A7 0B`                                                                   | Next line           | `$0BA7`                              |
| `$0382`     | `$0B83` | `A0 00`                                                                   | Line number         | 160                                  |
| `$0384`     | `$0B85` | `B0`                                                                      | Keyword             | `PRINT`                              |
| `$0385`     | `$0B86` | `3A`                                                                      | Statement separator | `:`                                  |
| `$0386`     | `$0B87` | `B0`                                                                      | Keyword             | `PRINT`                              |
| `$0387`     | `$0B88` | `F7 01`                                                                   | Variable reference  | STR array slot 1 (`F$`)              |
| `$0389`     | `$0B8A` | `28`                                                                      | Character           | `"("`                                |
| `$038A`     | `$0B8B` | `EC 0A`                                                                   | 8-bit integer       | 10                                   |
| `$038C`     | `$0B8D` | `29`                                                                      | Character           | `")"`                                |
| `$038D`     | `$0B8E` | `F1 16 41 20 42 41 43 4B 47 52 4F 55 4E 44 20 50 45 52 20 43 45 4C 4C 3A` | String literal      | 22 bytes, `"A BACKGROUND PER CELL:"` |
| `$03A5`     | `$0BA6` | `00`                                                                      | Line terminator     | `$00`                                |

### Line 170

| File offset | Address | Bytes                     | Field              | Value                   |
| ----------- | ------- | ------------------------- | ------------------ | ----------------------- |
| `$03A6`     | `$0BA7` | `1E 0C`                   | Next line          | `$0C1E`                 |
| `$03A8`     | `$0BA9` | `AA 00`                   | Line number        | 170                     |
| `$03AA`     | `$0BAB` | `B0`                      | Keyword            | `PRINT`                 |
| `$03AB`     | `$0BAC` | `F7 01`                   | Variable reference | STR array slot 1 (`F$`) |
| `$03AD`     | `$0BAE` | `28`                      | Character          | `"("`                   |
| `$03AE`     | `$0BAF` | `EC 0F`                   | 8-bit integer      | 15                      |
| `$03B0`     | `$0BB1` | `29`                      | Character          | `")"`                   |
| `$03B1`     | `$0BB2` | `F7 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$03B3`     | `$0BB4` | `28`                      | Character          | `"("`                   |
| `$03B4`     | `$0BB5` | `EC 04`                   | 8-bit integer      | 4                       |
| `$03B6`     | `$0BB7` | `29`                      | Character          | `")"`                   |
| `$03B7`     | `$0BB8` | `F1 06 20 50 41 53 53 20` | String literal     | 6 bytes, `" PASS "`     |
| `$03BF`     | `$0BC0` | `F7 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$03C1`     | `$0BC2` | `28`                      | Character          | `"("`                   |
| `$03C2`     | `$0BC3` | `EC 00`                   | 8-bit integer      | 0                       |
| `$03C4`     | `$0BC5` | `29`                      | Character          | `")"`                   |
| `$03C5`     | `$0BC6` | `F1 01 20`                | String literal     | 1 bytes, `" "`          |
| `$03C8`     | `$0BC9` | `F7 01`                   | Variable reference | STR array slot 1 (`F$`) |
| `$03CA`     | `$0BCB` | `28`                      | Character          | `"("`                   |
| `$03CB`     | `$0BCC` | `EC 00`                   | 8-bit integer      | 0                       |
| `$03CD`     | `$0BCE` | `29`                      | Character          | `")"`                   |
| `$03CE`     | `$0BCF` | `F7 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$03D0`     | `$0BD1` | `28`                      | Character          | `"("`                   |
| `$03D1`     | `$0BD2` | `EC 0D`                   | 8-bit integer      | 13                      |
| `$03D3`     | `$0BD4` | `29`                      | Character          | `")"`                   |
| `$03D4`     | `$0BD5` | `F1 06 20 57 41 52 4E 20` | String literal     | 6 bytes, `" WARN "`     |
| `$03DC`     | `$0BDD` | `F7 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$03DE`     | `$0BDF` | `28`                      | Character          | `"("`                   |
| `$03DF`     | `$0BE0` | `EC 00`                   | 8-bit integer      | 0                       |
| `$03E1`     | `$0BE2` | `29`                      | Character          | `")"`                   |
| `$03E2`     | `$0BE3` | `F1 01 20`                | String literal     | 1 bytes, `" "`          |
| `$03E5`     | `$0BE6` | `F7 01`                   | Variable reference | STR array slot 1 (`F$`) |
| `$03E7`     | `$0BE8` | `28`                      | Character          | `"("`                   |
| `$03E8`     | `$0BE9` | `EC 0F`                   | 8-bit integer      | 15                      |
| `$03EA`     | `$0BEB` | `29`                      | Character          | `")"`                   |
| `$03EB`     | `$0BEC` | `F7 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$03ED`     | `$0BEE` | `28`                      | Character          | `"("`                   |
| `$03EE`     | `$0BEF` | `EC 01`                   | 8-bit integer      | 1                       |
| `$03F0`     | `$0BF1` | `29`                      | Character          | `")"`                   |
| `$03F1`     | `$0BF2` | `F1 06 20 46 41 49 4C 20` | String literal     | 6 bytes, `" FAIL "`     |
| `$03F9`     | `$0BFA` | `F7 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$03FB`     | `$0BFC` | `28`                      | Character          | `"("`                   |
| `$03FC`     | `$0BFD` | `EC 00`                   | 8-bit integer      | 0                       |
| `$03FE`     | `$0BFF` | `29`                      | Character          | `")"`                   |
| `$03FF`     | `$0C00` | `F1 01 20`                | String literal     | 1 bytes, `" "`          |
| `$0402`     | `$0C03` | `F7 01`                   | Variable reference | STR array slot 1 (`F$`) |
| `$0404`     | `$0C05` | `28`                      | Character          | `"("`                   |
| `$0405`     | `$0C06` | `EC 0F`                   | 8-bit integer      | 15                      |
| `$0407`     | `$0C08` | `29`                      | Character          | `")"`                   |
| `$0408`     | `$0C09` | `F7 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$040A`     | `$0C0B` | `28`                      | Character          | `"("`                   |
| `$040B`     | `$0C0C` | `EC 06`                   | 8-bit integer      | 6                       |
| `$040D`     | `$0C0E` | `29`                      | Character          | `")"`                   |
| `$040E`     | `$0C0F` | `F1 06 20 49 4E 46 4F 20` | String literal     | 6 bytes, `" INFO "`     |
| `$0416`     | `$0C17` | `F7 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$0418`     | `$0C19` | `28`                      | Character          | `"("`                   |
| `$0419`     | `$0C1A` | `EC 00`                   | 8-bit integer      | 0                       |
| `$041B`     | `$0C1C` | `29`                      | Character          | `")"`                   |
| `$041C`     | `$0C1D` | `00`                      | Line terminator    | `$00`                   |

### Line 180

| File offset | Address | Bytes                                                                                             | Field               | Value                                        |
| ----------- | ------- | ------------------------------------------------------------------------------------------------- | ------------------- | -------------------------------------------- |
| `$041D`     | `$0C1E` | `4C 0C`                                                                                           | Next line           | `$0C4C`                                      |
| `$041F`     | `$0C20` | `B4 00`                                                                                           | Line number         | 180                                          |
| `$0421`     | `$0C22` | `B0`                                                                                              | Keyword             | `PRINT`                                      |
| `$0422`     | `$0C23` | `3A`                                                                                              | Statement separator | `:`                                          |
| `$0423`     | `$0C24` | `B0`                                                                                              | Keyword             | `PRINT`                                      |
| `$0424`     | `$0C25` | `F7 01`                                                                                           | Variable reference  | STR array slot 1 (`F$`)                      |
| `$0426`     | `$0C27` | `28`                                                                                              | Character           | `"("`                                        |
| `$0427`     | `$0C28` | `EC 0A`                                                                                           | 8-bit integer       | 10                                           |
| `$0429`     | `$0C2A` | `29`                                                                                              | Character           | `")"`                                        |
| `$042A`     | `$0C2B` | `F1 1E 49 4E 56 45 52 53 45 20 53 57 41 50 53 20 54 48 45 4D 2C 20 46 4C 41 53 48 20 54 4F 4F 3A` | String literal      | 30 bytes, `"INVERSE SWAPS THEM, FLASH TOO:"` |
| `$044A`     | `$0C4B` | `00`                                                                                              | Line terminator     | `$00`                                        |

### Line 190

| File offset | Address | Bytes                              | Field               | Value                   |
| ----------- | ------- | ---------------------------------- | ------------------- | ----------------------- |
| `$044B`     | `$0C4C` | `AB 0C`                            | Next line           | `$0CAB`                 |
| `$044D`     | `$0C4E` | `BE 00`                            | Line number         | 190                     |
| `$044F`     | `$0C50` | `B0`                               | Keyword             | `PRINT`                 |
| `$0450`     | `$0C51` | `F7 01`                            | Variable reference  | STR array slot 1 (`F$`) |
| `$0452`     | `$0C53` | `28`                               | Character           | `"("`                   |
| `$0453`     | `$0C54` | `EC 0D`                            | 8-bit integer       | 13                      |
| `$0455`     | `$0C56` | `29`                               | Character           | `")"`                   |
| `$0456`     | `$0C57` | `F7 00`                            | Variable reference  | STR array slot 0 (`B$`) |
| `$0458`     | `$0C59` | `28`                               | Character           | `"("`                   |
| `$0459`     | `$0C5A` | `EC 02`                            | 8-bit integer       | 2                       |
| `$045B`     | `$0C5C` | `29`                               | Character           | `")"`                   |
| `$045C`     | `$0C5D` | `F1 08 20 4E 4F 52 4D 41 4C 20`    | String literal      | 8 bytes, `" NORMAL "`   |
| `$0466`     | `$0C67` | `3B`                               | Character           | `";"`                   |
| `$0467`     | `$0C68` | `3A`                               | Statement separator | `:`                     |
| `$0468`     | `$0C69` | `9A`                               | Keyword             | `INVERSE`               |
| `$0469`     | `$0C6A` | `3A`                               | Statement separator | `:`                     |
| `$046A`     | `$0C6B` | `B0`                               | Keyword             | `PRINT`                 |
| `$046B`     | `$0C6C` | `F1 09 20 49 4E 56 45 52 53 45 20` | String literal      | 9 bytes, `" INVERSE "`  |
| `$0476`     | `$0C77` | `3B`                               | Character           | `";"`                   |
| `$0477`     | `$0C78` | `3A`                               | Statement separator | `:`                     |
| `$0478`     | `$0C79` | `99`                               | Keyword             | `NORMAL`                |
| `$0479`     | `$0C7A` | `3A`                               | Statement separator | `:`                     |
| `$047A`     | `$0C7B` | `B0`                               | Keyword             | `PRINT`                 |
| `$047B`     | `$0C7C` | `F7 00`                            | Variable reference  | STR array slot 0 (`B$`) |
| `$047D`     | `$0C7E` | `28`                               | Character           | `"("`                   |
| `$047E`     | `$0C7F` | `EC 00`                            | 8-bit integer       | 0                       |
| `$0480`     | `$0C81` | `29`                               | Character           | `")"`                   |
| `$0481`     | `$0C82` | `F1 01 20`                         | String literal      | 1 bytes, `" "`          |
| `$0484`     | `$0C85` | `F7 00`                            | Variable reference  | STR array slot 0 (`B$`) |
| `$0486`     | `$0C87` | `28`                               | Character           | `"("`                   |
| `$0487`     | `$0C88` | `EC 02`                            | 8-bit integer       | 2                       |
| `$0489`     | `$0C8A` | `29`                               | Character           | `")"`                   |
| `$048A`     | `$0C8B` | `3B`                               | Character           | `";"`                   |
| `$048B`     | `$0C8C` | `3A`                               | Statement separator | `:`                     |
| `$048C`     | `$0C8D` | `9B`                               | Keyword             | `FLASH`                 |
| `$048D`     | `$0C8E` | `3A`                               | Statement separator | `:`                     |
| `$048E`     | `$0C8F` | `B0`                               | Keyword             | `PRINT`                 |
| `$048F`     | `$0C90` | `F1 07 20 46 4C 41 53 48 20`       | String literal      | 7 bytes, `" FLASH "`    |
| `$0498`     | `$0C99` | `3B`                               | Character           | `";"`                   |
| `$0499`     | `$0C9A` | `3A`                               | Statement separator | `:`                     |
| `$049A`     | `$0C9B` | `99`                               | Keyword             | `NORMAL`                |
| `$049B`     | `$0C9C` | `3A`                               | Statement separator | `:`                     |
| `$049C`     | `$0C9D` | `B0`                               | Keyword             | `PRINT`                 |
| `$049D`     | `$0C9E` | `F7 01`                            | Variable reference  | STR array slot 1 (`F$`) |
| `$049F`     | `$0CA0` | `28`                               | Character           | `"("`                   |
| `$04A0`     | `$0CA1` | `EC 0F`                            | 8-bit integer       | 15                      |
| `$04A2`     | `$0CA3` | `29`                               | Character           | `")"`                   |
| `$04A3`     | `$0CA4` | `F7 00`                            | Variable reference  | STR array slot 0 (`B$`) |
| `$04A5`     | `$0CA6` | `28`                               | Character           | `"("`                   |
| `$04A6`     | `$0CA7` | `EC 00`                            | 8-bit integer       | 0                       |
| `$04A8`     | `$0CA9` | `29`                               | Character           | `")"`                   |
| `$04A9`     | `$0CAA` | `00`                               | Line terminator     | `$00`                   |

### Line 195

| File offset | Address | Bytes                                                                                                                                                                                                                                                                                 | Field           | Value                                                                                            |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------------------------------------------------------------ |
| `$04AA`     | `$0CAB` | `0D 0D`                                                                                                                                                                                                                                                                               | Next line       | `$0D0D`                                                                                          |
| `$04AC`     | `$0CAD` | `C3 00`                                                                                                                                                                                                                                                                               | Line number     | 195                                                                                              |
| `$04AE`     | `$0CAF` | `AA`                                                                                                                                                                                                                                                                                  | Keyword         | `REM`                                                                                            |
| `$04AF`     | `$0CB0` | `20 54 48 45 20 52 4F 57 53 20 4D 41 44 45 20 4F 4E 43 45 2C 20 53 4C 49 43 45 53 20 4F 46 20 4F 4E 45 20 53 54 52 49 4E 47 3A 20 41 50 50 4C 45 53 4F 46 54 27 53 20 41 52 49 54 48 4D 45 54 49 43 20 49 53 20 53 4C 4F 57 20 28 44 4F 43 53 2F 50 52 4F 46 49 4C 45 52 2E 4D 44 29` | Comment text    | `" THE ROWS MADE ONCE, SLICES OF ONE STRING: APPLESOFT'S ARITHMETIC IS SLOW (DOCS/PROFILER.MD)"` |
| `$050B`     | `$0D0C` | `00`                                                                                                                                                                                                                                                                                  | Line terminator | `$00`                                                                                            |

### Line 196

| File offset | Address | Bytes            | Field               | Value                   |
| ----------- | ------- | ---------------- | ------------------- | ----------------------- |
| `$050C`     | `$0D0D` | `67 0D`          | Next line           | `$0D67`                 |
| `$050E`     | `$0D0F` | `C4 00`          | Line number         | 196                     |
| `$0510`     | `$0D11` | `F4 01`          | Variable reference  | STR slot 1 (`L$`)       |
| `$0512`     | `$0D13` | `C5`             | Keyword             | `=`                     |
| `$0513`     | `$0D14` | `F1 00`          | String literal      | 0 bytes, `""`           |
| `$0515`     | `$0D16` | `3A`             | Statement separator | `:`                     |
| `$0516`     | `$0D17` | `81`             | Keyword             | `FOR`                   |
| `$0517`     | `$0D18` | `F3 04`          | Variable reference  | INT slot 4 (`J%`)       |
| `$0519`     | `$0D1A` | `C5`             | Keyword             | `=`                     |
| `$051A`     | `$0D1B` | `EC 00`          | 8-bit integer       | 0                       |
| `$051C`     | `$0D1D` | `B6`             | Keyword             | `TO`                    |
| `$051D`     | `$0D1E` | `EC 1B`          | 8-bit integer       | 27                      |
| `$051F`     | `$0D20` | `3A`             | Statement separator | `:`                     |
| `$0520`     | `$0D21` | `F4 01`          | Variable reference  | STR slot 1 (`L$`)       |
| `$0522`     | `$0D23` | `C5`             | Keyword             | `=`                     |
| `$0523`     | `$0D24` | `F4 01`          | Variable reference  | STR slot 1 (`L$`)       |
| `$0525`     | `$0D26` | `BD`             | Keyword             | `+`                     |
| `$0526`     | `$0D27` | `F7 00`          | Variable reference  | STR array slot 0 (`B$`) |
| `$0528`     | `$0D29` | `28`             | Character           | `"("`                   |
| `$0529`     | `$0D2A` | `F3 04`          | Variable reference  | INT slot 4 (`J%`)       |
| `$052B`     | `$0D2C` | `BE`             | Keyword             | `-`                     |
| `$052C`     | `$0D2D` | `C8`             | Keyword             | `INT`                   |
| `$052D`     | `$0D2E` | `28`             | Character           | `"("`                   |
| `$052E`     | `$0D2F` | `F3 04`          | Variable reference  | INT slot 4 (`J%`)       |
| `$0530`     | `$0D31` | `C0`             | Keyword             | `/`                     |
| `$0531`     | `$0D32` | `EC 10`          | 8-bit integer       | 16                      |
| `$0533`     | `$0D34` | `29`             | Character           | `")"`                   |
| `$0534`     | `$0D35` | `BF`             | Keyword             | `*`                     |
| `$0535`     | `$0D36` | `EC 10`          | 8-bit integer       | 16                      |
| `$0537`     | `$0D38` | `29`             | Character           | `")"`                   |
| `$0538`     | `$0D39` | `BD`             | Keyword             | `+`                     |
| `$0539`     | `$0D3A` | `F1 03 20 20 20` | String literal      | 3 bytes, `"   "`        |
| `$053E`     | `$0D3F` | `3A`             | Statement separator | `:`                     |
| `$053F`     | `$0D40` | `82`             | Keyword             | `NEXT`                  |
| `$0540`     | `$0D41` | `3A`             | Statement separator | `:`                     |
| `$0541`     | `$0D42` | `81`             | Keyword             | `FOR`                   |
| `$0542`     | `$0D43` | `F3 00`          | Variable reference  | INT slot 0 (`I%`)       |
| `$0544`     | `$0D45` | `C5`             | Keyword             | `=`                     |
| `$0545`     | `$0D46` | `EC 00`          | 8-bit integer       | 0                       |
| `$0547`     | `$0D48` | `B6`             | Keyword             | `TO`                    |
| `$0548`     | `$0D49` | `EC 0F`          | 8-bit integer       | 15                      |
| `$054A`     | `$0D4B` | `3A`             | Statement separator | `:`                     |
| `$054B`     | `$0D4C` | `F7 03`          | Variable reference  | STR array slot 3 (`R$`) |
| `$054D`     | `$0D4E` | `28`             | Character           | `"("`                   |
| `$054E`     | `$0D4F` | `F3 00`          | Variable reference  | INT slot 0 (`I%`)       |
| `$0550`     | `$0D51` | `29`             | Character           | `")"`                   |
| `$0551`     | `$0D52` | `C5`             | Keyword             | `=`                     |
| `$0552`     | `$0D53` | `DF`             | Keyword             | `MID$`                  |
| `$0553`     | `$0D54` | `28`             | Character           | `"("`                   |
| `$0554`     | `$0D55` | `F4 01`          | Variable reference  | STR slot 1 (`L$`)       |
| `$0556`     | `$0D57` | `2C`             | Character           | `","`                   |
| `$0557`     | `$0D58` | `F3 00`          | Variable reference  | INT slot 0 (`I%`)       |
| `$0559`     | `$0D5A` | `BF`             | Keyword             | `*`                     |
| `$055A`     | `$0D5B` | `EC 05`          | 8-bit integer       | 5                       |
| `$055C`     | `$0D5D` | `BD`             | Keyword             | `+`                     |
| `$055D`     | `$0D5E` | `EC 01`          | 8-bit integer       | 1                       |
| `$055F`     | `$0D60` | `2C`             | Character           | `","`                   |
| `$0560`     | `$0D61` | `EC 41`          | 8-bit integer       | 65                      |
| `$0562`     | `$0D63` | `29`             | Character           | `")"`                   |
| `$0563`     | `$0D64` | `3A`             | Statement separator | `:`                     |
| `$0564`     | `$0D65` | `82`             | Keyword             | `NEXT`                  |
| `$0565`     | `$0D66` | `00`             | Line terminator     | `$00`                   |

### Line 200

| File offset | Address | Bytes                                                                                                                        | Field               | Value                                                 |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | ------------------- | ----------------------------------------------------- |
| `$0566`     | `$0D67` | `A5 0D`                                                                                                                      | Next line           | `$0DA5`                                               |
| `$0568`     | `$0D69` | `C8 00`                                                                                                                      | Line number         | 200                                                   |
| `$056A`     | `$0D6B` | `B0`                                                                                                                         | Keyword             | `PRINT`                                               |
| `$056B`     | `$0D6C` | `3A`                                                                                                                         | Statement separator | `:`                                                   |
| `$056C`     | `$0D6D` | `B0`                                                                                                                         | Keyword             | `PRINT`                                               |
| `$056D`     | `$0D6E` | `F7 01`                                                                                                                      | Variable reference  | STR array slot 1 (`F$`)                               |
| `$056F`     | `$0D70` | `28`                                                                                                                         | Character           | `"("`                                                 |
| `$0570`     | `$0D71` | `EC 07`                                                                                                                      | 8-bit integer       | 7                                                     |
| `$0572`     | `$0D73` | `29`                                                                                                                         | Character           | `")"`                                                 |
| `$0573`     | `$0D74` | `F1 27 50 52 45 53 53 20 41 20 4B 45 59 3A 20 54 48 45 20 43 4F 4C 4F 55 52 53 20 53 43 52 4F 4C 4C 20 57 49 54 48 20 49 54` | String literal      | 39 bytes, `"PRESS A KEY: THE COLOURS SCROLL WITH IT"` |
| `$059C`     | `$0D9D` | `3B`                                                                                                                         | Character           | `";"`                                                 |
| `$059D`     | `$0D9E` | `3A`                                                                                                                         | Statement separator | `:`                                                   |
| `$059E`     | `$0D9F` | `B3`                                                                                                                         | Keyword             | `GET`                                                 |
| `$059F`     | `$0DA0` | `F4 03`                                                                                                                      | Variable reference  | STR slot 3 (`A$`)                                     |
| `$05A1`     | `$0DA2` | `3A`                                                                                                                         | Statement separator | `:`                                                   |
| `$05A2`     | `$0DA3` | `B0`                                                                                                                         | Keyword             | `PRINT`                                               |
| `$05A3`     | `$0DA4` | `00`                                                                                                                         | Line terminator     | `$00`                                                 |

### Line 210

| File offset | Address | Bytes   | Field               | Value                   |
| ----------- | ------- | ------- | ------------------- | ----------------------- |
| `$05A4`     | `$0DA5` | `CF 0D` | Next line           | `$0DCF`                 |
| `$05A6`     | `$0DA7` | `D2 00` | Line number         | 210                     |
| `$05A8`     | `$0DA9` | `81`    | Keyword             | `FOR`                   |
| `$05A9`     | `$0DAA` | `F3 00` | Variable reference  | INT slot 0 (`I%`)       |
| `$05AB`     | `$0DAC` | `C5`    | Keyword             | `=`                     |
| `$05AC`     | `$0DAD` | `EC 00` | 8-bit integer       | 0                       |
| `$05AE`     | `$0DAF` | `B6`    | Keyword             | `TO`                    |
| `$05AF`     | `$0DB0` | `EC 27` | 8-bit integer       | 39                      |
| `$05B1`     | `$0DB2` | `3A`    | Statement separator | `:`                     |
| `$05B2`     | `$0DB3` | `B0`    | Keyword             | `PRINT`                 |
| `$05B3`     | `$0DB4` | `F7 03` | Variable reference  | STR array slot 3 (`R$`) |
| `$05B5`     | `$0DB6` | `28`    | Character           | `"("`                   |
| `$05B6`     | `$0DB7` | `F3 00` | Variable reference  | INT slot 0 (`I%`)       |
| `$05B8`     | `$0DB9` | `BE`    | Keyword             | `-`                     |
| `$05B9`     | `$0DBA` | `C8`    | Keyword             | `INT`                   |
| `$05BA`     | `$0DBB` | `28`    | Character           | `"("`                   |
| `$05BB`     | `$0DBC` | `F3 00` | Variable reference  | INT slot 0 (`I%`)       |
| `$05BD`     | `$0DBE` | `C0`    | Keyword             | `/`                     |
| `$05BE`     | `$0DBF` | `EC 10` | 8-bit integer       | 16                      |
| `$05C0`     | `$0DC1` | `29`    | Character           | `")"`                   |
| `$05C1`     | `$0DC2` | `BF`    | Keyword             | `*`                     |
| `$05C2`     | `$0DC3` | `EC 10` | 8-bit integer       | 16                      |
| `$05C4`     | `$0DC5` | `29`    | Character           | `")"`                   |
| `$05C5`     | `$0DC6` | `F7 00` | Variable reference  | STR array slot 0 (`B$`) |
| `$05C7`     | `$0DC8` | `28`    | Character           | `"("`                   |
| `$05C8`     | `$0DC9` | `EC 00` | 8-bit integer       | 0                       |
| `$05CA`     | `$0DCB` | `29`    | Character           | `")"`                   |
| `$05CB`     | `$0DCC` | `3A`    | Statement separator | `:`                     |
| `$05CC`     | `$0DCD` | `82`    | Keyword             | `NEXT`                  |
| `$05CD`     | `$0DCE` | `00`    | Line terminator     | `$00`                   |

### Line 220

| File offset | Address | Bytes                                                                                                            | Field              | Value                                             |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | ------------------ | ------------------------------------------------- |
| `$05CE`     | `$0DCF` | `19 0E`                                                                                                          | Next line          | `$0E19`                                           |
| `$05D0`     | `$0DD1` | `DC 00`                                                                                                          | Line number        | 220                                               |
| `$05D2`     | `$0DD3` | `B0`                                                                                                             | Keyword            | `PRINT`                                           |
| `$05D3`     | `$0DD4` | `F7 01`                                                                                                          | Variable reference | STR array slot 1 (`F$`)                           |
| `$05D5`     | `$0DD6` | `28`                                                                                                             | Character          | `"("`                                             |
| `$05D6`     | `$0DD7` | `EC 0C`                                                                                                          | 8-bit integer      | 12                                                |
| `$05D8`     | `$0DD9` | `29`                                                                                                             | Character          | `")"`                                             |
| `$05D9`     | `$0DDA` | `F7 00`                                                                                                          | Variable reference | STR array slot 0 (`B$`)                           |
| `$05DB`     | `$0DDC` | `28`                                                                                                             | Character          | `"("`                                             |
| `$05DC`     | `$0DDD` | `EC 00`                                                                                                          | 8-bit integer      | 0                                                 |
| `$05DE`     | `$0DDF` | `29`                                                                                                             | Character          | `")"`                                             |
| `$05DF`     | `$0DE0` | `F1 23 54 48 45 20 43 4F 4E 53 4F 4C 45 20 53 54 41 59 53 20 4F 4E 3A 20 50 52 49 4E 54 20 43 48 52 24 28 36 29` | String literal     | 35 bytes, `"THE CONSOLE STAYS ON: PRINT CHR$(6)"` |
| `$0604`     | `$0E05` | `DB`                                                                                                             | Keyword            | `CHR$`                                            |
| `$0605`     | `$0E06` | `28`                                                                                                             | Character          | `"("`                                             |
| `$0606`     | `$0E07` | `EC 22`                                                                                                          | 8-bit integer      | 34                                                |
| `$0608`     | `$0E09` | `29`                                                                                                             | Character          | `")"`                                             |
| `$0609`     | `$0E0A` | `F1 01 44`                                                                                                       | String literal     | 1 bytes, `"D"`                                    |
| `$060C`     | `$0E0D` | `DB`                                                                                                             | Keyword            | `CHR$`                                            |
| `$060D`     | `$0E0E` | `28`                                                                                                             | Character          | `"("`                                             |
| `$060E`     | `$0E0F` | `EC 22`                                                                                                          | 8-bit integer      | 34                                                |
| `$0610`     | `$0E11` | `29`                                                                                                             | Character          | `")"`                                             |
| `$0611`     | `$0E12` | `F7 01`                                                                                                          | Variable reference | STR array slot 1 (`F$`)                           |
| `$0613`     | `$0E14` | `28`                                                                                                             | Character          | `"("`                                             |
| `$0614`     | `$0E15` | `EC 0F`                                                                                                          | 8-bit integer      | 15                                                |
| `$0616`     | `$0E17` | `29`                                                                                                             | Character          | `")"`                                             |
| `$0617`     | `$0E18` | `00`                                                                                                             | Line terminator    | `$00`                                             |

### Line 230

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0618`     | `$0E19` | `1F 0E` | Next line       | `$0E1F` |
| `$061A`     | `$0E1B` | `E6 00` | Line number     | 230     |
| `$061C`     | `$0E1D` | `80`    | Keyword         | `END`   |
| `$061D`     | `$0E1E` | `00`    | Line terminator | `$00`   |

### Line 1000

| File offset | Address | Bytes                                                                                                                                                                                                                                                                                       | Field           | Value                                                                                                |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------- | ---------------------------------------------------------------------------------------------------- |
| `$061E`     | `$0E1F` | `83 0E`                                                                                                                                                                                                                                                                                     | Next line       | `$0E83`                                                                                              |
| `$0620`     | `$0E21` | `E8 03`                                                                                                                                                                                                                                                                                     | Line number     | 1000                                                                                                 |
| `$0622`     | `$0E23` | `AA`                                                                                                                                                                                                                                                                                        | Keyword         | `REM`                                                                                                |
| `$0623`     | `$0E24` | `20 46 49 4E 44 20 54 48 45 20 56 49 44 45 4F 20 43 41 52 44 3A 20 22 56 43 22 20 41 54 20 24 43 4E 46 30 2C 20 49 54 53 20 56 45 52 53 49 4F 4E 20 41 54 20 24 43 4E 46 32 20 28 34 3A 20 54 48 45 20 43 4F 4E 53 4F 4C 45 29 2E 20 53 4C 4F 54 43 58 52 4F 4D 20 4F 4E 20 46 49 52 53 54` | Comment text    | `" FIND THE VIDEO CARD: \"VC\" AT $CNF0, ITS VERSION AT $CNF2 (4: THE CONSOLE). SLOTCXROM ON FIRST"` |
| `$0681`     | `$0E82` | `00`                                                                                                                                                                                                                                                                                        | Line terminator | `$00`                                                                                                |

### Line 1010

| File offset | Address | Bytes      | Field               | Value              |
| ----------- | ------- | ---------- | ------------------- | ------------------ |
| `$0682`     | `$0E83` | `D8 0E`    | Next line           | `$0ED8`            |
| `$0684`     | `$0E85` | `F2 03`    | Line number         | 1010               |
| `$0686`     | `$0E87` | `AF`       | Keyword             | `POKE`             |
| `$0687`     | `$0E88` | `EE 06 C0` | 16-bit integer      | 49158              |
| `$068A`     | `$0E8B` | `2C`       | Character           | `","`              |
| `$068B`     | `$0E8C` | `EC 00`    | 8-bit integer       | 0                  |
| `$068D`     | `$0E8E` | `3A`       | Statement separator | `:`                |
| `$068E`     | `$0E8F` | `F3 03`    | Variable reference  | INT slot 3 (`SL%`) |
| `$0690`     | `$0E91` | `C5`       | Keyword             | `=`                |
| `$0691`     | `$0E92` | `EC 00`    | 8-bit integer       | 0                  |
| `$0693`     | `$0E94` | `3A`       | Statement separator | `:`                |
| `$0694`     | `$0E95` | `81`       | Keyword             | `FOR`              |
| `$0695`     | `$0E96` | `F3 00`    | Variable reference  | INT slot 0 (`I%`)  |
| `$0697`     | `$0E98` | `C5`       | Keyword             | `=`                |
| `$0698`     | `$0E99` | `EC 01`    | 8-bit integer       | 1                  |
| `$069A`     | `$0E9B` | `B6`       | Keyword             | `TO`               |
| `$069B`     | `$0E9C` | `EC 07`    | 8-bit integer       | 7                  |
| `$069D`     | `$0E9E` | `3A`       | Statement separator | `:`                |
| `$069E`     | `$0E9F` | `F2 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$06A0`     | `$0EA1` | `C5`       | Keyword             | `=`                |
| `$06A1`     | `$0EA2` | `EE 00 C0` | 16-bit integer      | 49152              |
| `$06A4`     | `$0EA5` | `BD`       | Keyword             | `+`                |
| `$06A5`     | `$0EA6` | `F3 00`    | Variable reference  | INT slot 0 (`I%`)  |
| `$06A7`     | `$0EA8` | `BF`       | Keyword             | `*`                |
| `$06A8`     | `$0EA9` | `EE 00 01` | 16-bit integer      | 256                |
| `$06AB`     | `$0EAC` | `3A`       | Statement separator | `:`                |
| `$06AC`     | `$0EAD` | `A5`       | Keyword             | `IF`               |
| `$06AD`     | `$0EAE` | `D6`       | Keyword             | `PEEK`             |
| `$06AE`     | `$0EAF` | `28`       | Character           | `"("`              |
| `$06AF`     | `$0EB0` | `F2 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$06B1`     | `$0EB2` | `BD`       | Keyword             | `+`                |
| `$06B2`     | `$0EB3` | `EC F0`    | 8-bit integer       | 240                |
| `$06B4`     | `$0EB5` | `29`       | Character           | `")"`              |
| `$06B5`     | `$0EB6` | `C5`       | Keyword             | `=`                |
| `$06B6`     | `$0EB7` | `EC 56`    | 8-bit integer       | 86                 |
| `$06B8`     | `$0EB9` | `C2`       | Keyword             | `AND`              |
| `$06B9`     | `$0EBA` | `D6`       | Keyword             | `PEEK`             |
| `$06BA`     | `$0EBB` | `28`       | Character           | `"("`              |
| `$06BB`     | `$0EBC` | `F2 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$06BD`     | `$0EBE` | `BD`       | Keyword             | `+`                |
| `$06BE`     | `$0EBF` | `EC F1`    | 8-bit integer       | 241                |
| `$06C0`     | `$0EC1` | `29`       | Character           | `")"`              |
| `$06C1`     | `$0EC2` | `C5`       | Keyword             | `=`                |
| `$06C2`     | `$0EC3` | `EC 43`    | 8-bit integer       | 67                 |
| `$06C4`     | `$0EC5` | `C2`       | Keyword             | `AND`              |
| `$06C5`     | `$0EC6` | `D6`       | Keyword             | `PEEK`             |
| `$06C6`     | `$0EC7` | `28`       | Character           | `"("`              |
| `$06C7`     | `$0EC8` | `F2 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$06C9`     | `$0ECA` | `BD`       | Keyword             | `+`                |
| `$06CA`     | `$0ECB` | `EC F2`    | 8-bit integer       | 242                |
| `$06CC`     | `$0ECD` | `29`       | Character           | `")"`              |
| `$06CD`     | `$0ECE` | `C4`       | Keyword             | `>`                |
| `$06CE`     | `$0ECF` | `EC 03`    | 8-bit integer       | 3                  |
| `$06D0`     | `$0ED1` | `B9`       | Keyword             | `THEN`             |
| `$06D1`     | `$0ED2` | `F3 03`    | Variable reference  | INT slot 3 (`SL%`) |
| `$06D3`     | `$0ED4` | `C5`       | Keyword             | `=`                |
| `$06D4`     | `$0ED5` | `F3 00`    | Variable reference  | INT slot 0 (`I%`)  |
| `$06D6`     | `$0ED7` | `00`       | Line terminator     | `$00`              |

### Line 1020

| File offset | Address | Bytes   | Field               | Value              |
| ----------- | ------- | ------- | ------------------- | ------------------ |
| `$06D7`     | `$0ED8` | `E4 0E` | Next line           | `$0EE4`            |
| `$06D9`     | `$0EDA` | `FC 03` | Line number         | 1020               |
| `$06DB`     | `$0EDC` | `82`    | Keyword             | `NEXT`             |
| `$06DC`     | `$0EDD` | `3A`    | Statement separator | `:`                |
| `$06DD`     | `$0EDE` | `A5`    | Keyword             | `IF`               |
| `$06DE`     | `$0EDF` | `F3 03` | Variable reference  | INT slot 3 (`SL%`) |
| `$06E0`     | `$0EE1` | `B9`    | Keyword             | `THEN`             |
| `$06E1`     | `$0EE2` | `A9`    | Keyword             | `RETURN`           |
| `$06E2`     | `$0EE3` | `00`    | Line terminator     | `$00`              |

### Line 1030

| File offset | Address | Bytes                                                                                                                                       | Field               | Value                                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------- | ------------------- | ---------------------------------------------------------- |
| `$06E3`     | `$0EE4` | `1A 0F`                                                                                                                                     | Next line           | `$0F1A`                                                    |
| `$06E5`     | `$0EE6` | `06 04`                                                                                                                                     | Line number         | 1030                                                       |
| `$06E7`     | `$0EE8` | `B0`                                                                                                                                        | Keyword             | `PRINT`                                                    |
| `$06E8`     | `$0EE9` | `F1 2C 4E 4F 20 56 49 44 45 4F 20 43 41 52 44 20 28 56 45 52 53 49 4F 4E 20 34 20 4F 52 20 4C 41 54 45 52 29 20 49 4E 20 41 20 53 4C 4F 54` | String literal      | 44 bytes, `"NO VIDEO CARD (VERSION 4 OR LATER) IN A SLOT"` |
| `$0716`     | `$0F17` | `3A`                                                                                                                                        | Statement separator | `:`                                                        |
| `$0717`     | `$0F18` | `80`                                                                                                                                        | Keyword             | `END`                                                      |
| `$0718`     | `$0F19` | `00`                                                                                                                                        | Line terminator     | `$00`                                                      |

### Line 1100

| File offset | Address | Bytes            | Field              | Value              |
| ----------- | ------- | ---------------- | ------------------ | ------------------ |
| `$0719`     | `$0F1A` | `2C 0F`          | Next line          | `$0F2C`            |
| `$071B`     | `$0F1C` | `4C 04`          | Line number        | 1100               |
| `$071D`     | `$0F1E` | `B0`             | Keyword            | `PRINT`            |
| `$071E`     | `$0F1F` | `DB`             | Keyword            | `CHR$`             |
| `$071F`     | `$0F20` | `28`             | Character          | `"("`              |
| `$0720`     | `$0F21` | `EC 04`          | 8-bit integer      | 4                  |
| `$0722`     | `$0F23` | `29`             | Character          | `")"`              |
| `$0723`     | `$0F24` | `F1 03 50 52 23` | String literal     | 3 bytes, `"PR#"`   |
| `$0728`     | `$0F29` | `F3 03`          | Variable reference | INT slot 3 (`SL%`) |
| `$072A`     | `$0F2B` | `00`             | Line terminator    | `$00`              |

### Line 1130

| File offset | Address | Bytes                                                   | Field               | Value                          |
| ----------- | ------- | ------------------------------------------------------- | ------------------- | ------------------------------ |
| `$072B`     | `$0F2C` | `78 0F`                                                 | Next line           | `$0F78`                        |
| `$072D`     | `$0F2E` | `6A 04`                                                 | Line number         | 1130                           |
| `$072F`     | `$0F30` | `F4 02`                                                 | Variable reference  | STR slot 2 (`H$`)              |
| `$0731`     | `$0F32` | `C5`                                                    | Keyword             | `=`                            |
| `$0732`     | `$0F33` | `F1 10 30 31 32 33 34 35 36 37 38 39 41 42 43 44 45 46` | String literal      | 16 bytes, `"0123456789ABCDEF"` |
| `$0744`     | `$0F45` | `3A`                                                    | Statement separator | `:`                            |
| `$0745`     | `$0F46` | `85`                                                    | Keyword             | `DIM`                          |
| `$0746`     | `$0F47` | `F7 01`                                                 | Variable reference  | STR array slot 1 (`F$`)        |
| `$0748`     | `$0F49` | `28`                                                    | Character           | `"("`                          |
| `$0749`     | `$0F4A` | `EC 0F`                                                 | 8-bit integer       | 15                             |
| `$074B`     | `$0F4C` | `29`                                                    | Character           | `")"`                          |
| `$074C`     | `$0F4D` | `2C`                                                    | Character           | `","`                          |
| `$074D`     | `$0F4E` | `F7 00`                                                 | Variable reference  | STR array slot 0 (`B$`)        |
| `$074F`     | `$0F50` | `28`                                                    | Character           | `"("`                          |
| `$0750`     | `$0F51` | `EC 0F`                                                 | 8-bit integer       | 15                             |
| `$0752`     | `$0F53` | `29`                                                    | Character           | `")"`                          |
| `$0753`     | `$0F54` | `2C`                                                    | Character           | `","`                          |
| `$0754`     | `$0F55` | `F7 04`                                                 | Variable reference  | STR array slot 4 (`N$`)        |
| `$0756`     | `$0F57` | `28`                                                    | Character           | `"("`                          |
| `$0757`     | `$0F58` | `EC 0F`                                                 | 8-bit integer       | 15                             |
| `$0759`     | `$0F5A` | `29`                                                    | Character           | `")"`                          |
| `$075A`     | `$0F5B` | `2C`                                                    | Character           | `","`                          |
| `$075B`     | `$0F5C` | `F6 00`                                                 | Variable reference  | INT array slot 0 (`R%`)        |
| `$075D`     | `$0F5E` | `28`                                                    | Character           | `"("`                          |
| `$075E`     | `$0F5F` | `EC 07`                                                 | 8-bit integer       | 7                              |
| `$0760`     | `$0F61` | `29`                                                    | Character           | `")"`                          |
| `$0761`     | `$0F62` | `2C`                                                    | Character           | `","`                          |
| `$0762`     | `$0F63` | `F7 02`                                                 | Variable reference  | STR array slot 2 (`D$`)        |
| `$0764`     | `$0F65` | `28`                                                    | Character           | `"("`                          |
| `$0765`     | `$0F66` | `EC 0F`                                                 | 8-bit integer       | 15                             |
| `$0767`     | `$0F68` | `29`                                                    | Character           | `")"`                          |
| `$0768`     | `$0F69` | `2C`                                                    | Character           | `","`                          |
| `$0769`     | `$0F6A` | `F7 05`                                                 | Variable reference  | STR array slot 5 (`E$`)        |
| `$076B`     | `$0F6C` | `28`                                                    | Character           | `"("`                          |
| `$076C`     | `$0F6D` | `EC 0F`                                                 | 8-bit integer       | 15                             |
| `$076E`     | `$0F6F` | `29`                                                    | Character           | `")"`                          |
| `$076F`     | `$0F70` | `2C`                                                    | Character           | `","`                          |
| `$0770`     | `$0F71` | `F7 03`                                                 | Variable reference  | STR array slot 3 (`R$`)        |
| `$0772`     | `$0F73` | `28`                                                    | Character           | `"("`                          |
| `$0773`     | `$0F74` | `EC 0F`                                                 | 8-bit integer       | 15                             |
| `$0775`     | `$0F76` | `29`                                                    | Character           | `")"`                          |
| `$0776`     | `$0F77` | `00`                                                    | Line terminator     | `$00`                          |

### Line 1140

| File offset | Address | Bytes      | Field               | Value                   |
| ----------- | ------- | ---------- | ------------------- | ----------------------- |
| `$0777`     | `$0F78` | `E0 0F`    | Next line           | `$0FE0`                 |
| `$0779`     | `$0F7A` | `74 04`    | Line number         | 1140                    |
| `$077B`     | `$0F7C` | `81`       | Keyword             | `FOR`                   |
| `$077C`     | `$0F7D` | `F3 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$077E`     | `$0F7F` | `C5`       | Keyword             | `=`                     |
| `$077F`     | `$0F80` | `EC 00`    | 8-bit integer       | 0                       |
| `$0781`     | `$0F82` | `B6`       | Keyword             | `TO`                    |
| `$0782`     | `$0F83` | `EC 0F`    | 8-bit integer       | 15                      |
| `$0784`     | `$0F85` | `3A`       | Statement separator | `:`                     |
| `$0785`     | `$0F86` | `F7 02`    | Variable reference  | STR array slot 2 (`D$`) |
| `$0787`     | `$0F88` | `28`       | Character           | `"("`                   |
| `$0788`     | `$0F89` | `F3 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$078A`     | `$0F8B` | `29`       | Character           | `")"`                   |
| `$078B`     | `$0F8C` | `C5`       | Keyword             | `=`                     |
| `$078C`     | `$0F8D` | `DF`       | Keyword             | `MID$`                  |
| `$078D`     | `$0F8E` | `28`       | Character           | `"("`                   |
| `$078E`     | `$0F8F` | `F4 02`    | Variable reference  | STR slot 2 (`H$`)       |
| `$0790`     | `$0F91` | `2C`       | Character           | `","`                   |
| `$0791`     | `$0F92` | `F3 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$0793`     | `$0F94` | `BD`       | Keyword             | `+`                     |
| `$0794`     | `$0F95` | `EC 01`    | 8-bit integer       | 1                       |
| `$0796`     | `$0F97` | `2C`       | Character           | `","`                   |
| `$0797`     | `$0F98` | `EC 01`    | 8-bit integer       | 1                       |
| `$0799`     | `$0F9A` | `29`       | Character           | `")"`                   |
| `$079A`     | `$0F9B` | `3A`       | Statement separator | `:`                     |
| `$079B`     | `$0F9C` | `F7 05`    | Variable reference  | STR array slot 5 (`E$`) |
| `$079D`     | `$0F9E` | `28`       | Character           | `"("`                   |
| `$079E`     | `$0F9F` | `F3 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$07A0`     | `$0FA1` | `29`       | Character           | `")"`                   |
| `$07A1`     | `$0FA2` | `C5`       | Keyword             | `=`                     |
| `$07A2`     | `$0FA3` | `F1 01 20` | String literal      | 1 bytes, `" "`          |
| `$07A5`     | `$0FA6` | `BD`       | Keyword             | `+`                     |
| `$07A6`     | `$0FA7` | `F7 02`    | Variable reference  | STR array slot 2 (`D$`) |
| `$07A8`     | `$0FA9` | `28`       | Character           | `"("`                   |
| `$07A9`     | `$0FAA` | `F3 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$07AB`     | `$0FAC` | `29`       | Character           | `")"`                   |
| `$07AC`     | `$0FAD` | `3A`       | Statement separator | `:`                     |
| `$07AD`     | `$0FAE` | `F7 01`    | Variable reference  | STR array slot 1 (`F$`) |
| `$07AF`     | `$0FB0` | `28`       | Character           | `"("`                   |
| `$07B0`     | `$0FB1` | `F3 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$07B2`     | `$0FB3` | `29`       | Character           | `")"`                   |
| `$07B3`     | `$0FB4` | `C5`       | Keyword             | `=`                     |
| `$07B4`     | `$0FB5` | `DB`       | Keyword             | `CHR$`                  |
| `$07B5`     | `$0FB6` | `28`       | Character           | `"("`                   |
| `$07B6`     | `$0FB7` | `EC 06`    | 8-bit integer       | 6                       |
| `$07B8`     | `$0FB9` | `29`       | Character           | `")"`                   |
| `$07B9`     | `$0FBA` | `BD`       | Keyword             | `+`                     |
| `$07BA`     | `$0FBB` | `F7 02`    | Variable reference  | STR array slot 2 (`D$`) |
| `$07BC`     | `$0FBD` | `28`       | Character           | `"("`                   |
| `$07BD`     | `$0FBE` | `F3 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$07BF`     | `$0FC0` | `29`       | Character           | `")"`                   |
| `$07C0`     | `$0FC1` | `3A`       | Statement separator | `:`                     |
| `$07C1`     | `$0FC2` | `F7 00`    | Variable reference  | STR array slot 0 (`B$`) |
| `$07C3`     | `$0FC4` | `28`       | Character           | `"("`                   |
| `$07C4`     | `$0FC5` | `F3 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$07C6`     | `$0FC7` | `29`       | Character           | `")"`                   |
| `$07C7`     | `$0FC8` | `C5`       | Keyword             | `=`                     |
| `$07C8`     | `$0FC9` | `DB`       | Keyword             | `CHR$`                  |
| `$07C9`     | `$0FCA` | `28`       | Character           | `"("`                   |
| `$07CA`     | `$0FCB` | `EC 02`    | 8-bit integer       | 2                       |
| `$07CC`     | `$0FCD` | `29`       | Character           | `")"`                   |
| `$07CD`     | `$0FCE` | `BD`       | Keyword             | `+`                     |
| `$07CE`     | `$0FCF` | `F7 02`    | Variable reference  | STR array slot 2 (`D$`) |
| `$07D0`     | `$0FD1` | `28`       | Character           | `"("`                   |
| `$07D1`     | `$0FD2` | `F3 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$07D3`     | `$0FD4` | `29`       | Character           | `")"`                   |
| `$07D4`     | `$0FD5` | `3A`       | Statement separator | `:`                     |
| `$07D5`     | `$0FD6` | `86`       | Keyword             | `READ`                  |
| `$07D6`     | `$0FD7` | `F7 04`    | Variable reference  | STR array slot 4 (`N$`) |
| `$07D8`     | `$0FD9` | `28`       | Character           | `"("`                   |
| `$07D9`     | `$0FDA` | `F3 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$07DB`     | `$0FDC` | `29`       | Character           | `")"`                   |
| `$07DC`     | `$0FDD` | `3A`       | Statement separator | `:`                     |
| `$07DD`     | `$0FDE` | `82`       | Keyword             | `NEXT`                  |
| `$07DE`     | `$0FDF` | `00`       | Line terminator     | `$00`                   |

### Line 1150

| File offset | Address | Bytes   | Field               | Value                   |
| ----------- | ------- | ------- | ------------------- | ----------------------- |
| `$07DF`     | `$0FE0` | `FA 0F` | Next line           | `$0FFA`                 |
| `$07E1`     | `$0FE2` | `7E 04` | Line number         | 1150                    |
| `$07E3`     | `$0FE4` | `81`    | Keyword             | `FOR`                   |
| `$07E4`     | `$0FE5` | `F3 00` | Variable reference  | INT slot 0 (`I%`)       |
| `$07E6`     | `$0FE7` | `C5`    | Keyword             | `=`                     |
| `$07E7`     | `$0FE8` | `EC 00` | 8-bit integer       | 0                       |
| `$07E9`     | `$0FEA` | `B6`    | Keyword             | `TO`                    |
| `$07EA`     | `$0FEB` | `EC 07` | 8-bit integer       | 7                       |
| `$07EC`     | `$0FED` | `3A`    | Statement separator | `:`                     |
| `$07ED`     | `$0FEE` | `86`    | Keyword             | `READ`                  |
| `$07EE`     | `$0FEF` | `F6 00` | Variable reference  | INT array slot 0 (`R%`) |
| `$07F0`     | `$0FF1` | `28`    | Character           | `"("`                   |
| `$07F1`     | `$0FF2` | `F3 00` | Variable reference  | INT slot 0 (`I%`)       |
| `$07F3`     | `$0FF4` | `29`    | Character           | `")"`                   |
| `$07F4`     | `$0FF5` | `3A`    | Statement separator | `:`                     |
| `$07F5`     | `$0FF6` | `82`    | Keyword             | `NEXT`                  |
| `$07F6`     | `$0FF7` | `3A`    | Statement separator | `:`                     |
| `$07F7`     | `$0FF8` | `A9`    | Keyword             | `RETURN`                |
| `$07F8`     | `$0FF9` | `00`    | Line terminator     | `$00`                   |

### Line 1160

| File offset | Address | Bytes                                    | Field           | Value           |
| ----------- | ------- | ---------------------------------------- | --------------- | --------------- |
| `$07F9`     | `$0FFA` | `57 10`                                  | Next line       | `$1057`         |
| `$07FB`     | `$0FFC` | `88 04`                                  | Line number     | 1160            |
| `$07FD`     | `$0FFE` | `83 56 10`                               | DATA            | Ends at `$1056` |
| `$0800`     | `$1001` | `02 05 42 4C 41 43 4B`                   | DATA item       | `"BLACK"`       |
| `$0807`     | `$1008` | `02 08 44 45 45 50 20 52 45 44`          | DATA item       | `"DEEP RED"`    |
| `$0811`     | `$1012` | `02 09 44 41 52 4B 20 42 4C 55 45`       | DATA item       | `"DARK BLUE"`   |
| `$081C`     | `$101D` | `02 06 50 55 52 50 4C 45`                | DATA item       | `"PURPLE"`      |
| `$0824`     | `$1025` | `02 0A 44 41 52 4B 20 47 52 45 45 4E`    | DATA item       | `"DARK GREEN"`  |
| `$0830`     | `$1031` | `02 09 44 41 52 4B 20 47 52 41 59`       | DATA item       | `"DARK GRAY"`   |
| `$083B`     | `$103C` | `02 0B 4D 45 44 49 55 4D 20 42 4C 55 45` | DATA item       | `"MEDIUM BLUE"` |
| `$0848`     | `$1049` | `02 0A 4C 49 47 48 54 20 42 4C 55 45`    | DATA item       | `"LIGHT BLUE"`  |
| `$0854`     | `$1055` | `00`                                     | DATA terminator | `$00`           |
| `$0855`     | `$1056` | `00`                                     | Line terminator | `$00`           |

### Line 1170

| File offset | Address | Bytes                                    | Field           | Value           |
| ----------- | ------- | ---------------------------------------- | --------------- | --------------- |
| `$0856`     | `$1057` | `A9 10`                                  | Next line       | `$10A9`         |
| `$0858`     | `$1059` | `92 04`                                  | Line number     | 1170            |
| `$085A`     | `$105B` | `83 A8 10`                               | DATA            | Ends at `$10A8` |
| `$085D`     | `$105E` | `02 05 42 52 4F 57 4E`                   | DATA item       | `"BROWN"`       |
| `$0864`     | `$1065` | `02 06 4F 52 41 4E 47 45`                | DATA item       | `"ORANGE"`      |
| `$086C`     | `$106D` | `02 0A 4C 49 47 48 54 20 47 52 41 59`    | DATA item       | `"LIGHT GRAY"`  |
| `$0878`     | `$1079` | `02 04 50 49 4E 4B`                      | DATA item       | `"PINK"`        |
| `$087E`     | `$107F` | `02 0B 4C 49 47 48 54 20 47 52 45 45 4E` | DATA item       | `"LIGHT GREEN"` |
| `$088B`     | `$108C` | `02 06 59 45 4C 4C 4F 57`                | DATA item       | `"YELLOW"`      |
| `$0893`     | `$1094` | `02 0A 41 51 55 41 4D 41 52 49 4E 45`    | DATA item       | `"AQUAMARINE"`  |
| `$089F`     | `$10A0` | `02 05 57 48 49 54 45`                   | DATA item       | `"WHITE"`       |
| `$08A6`     | `$10A7` | `00`                                     | DATA terminator | `$00`           |
| `$08A7`     | `$10A8` | `00`                                     | Line terminator | `$00`           |

### Line 1180

| File offset | Address | Bytes      | Field           | Value           |
| ----------- | ------- | ---------- | --------------- | --------------- |
| `$08A8`     | `$10A9` | `C2 10`    | Next line       | `$10C2`         |
| `$08AA`     | `$10AB` | `9C 04`    | Line number     | 1180            |
| `$08AC`     | `$10AD` | `83 C1 10` | DATA            | Ends at `$10C1` |
| `$08AF`     | `$10B0` | `EB 01`    | DATA item       | 1               |
| `$08B1`     | `$10B2` | `EB 09`    | DATA item       | 9               |
| `$08B3`     | `$10B4` | `EB 0D`    | DATA item       | 13              |
| `$08B5`     | `$10B6` | `EB 0C`    | DATA item       | 12              |
| `$08B7`     | `$10B8` | `EB 0E`    | DATA item       | 14              |
| `$08B9`     | `$10BA` | `EB 07`    | DATA item       | 7               |
| `$08BB`     | `$10BC` | `EB 06`    | DATA item       | 6               |
| `$08BD`     | `$10BE` | `EB 03`    | DATA item       | 3               |
| `$08BF`     | `$10C0` | `00`       | DATA terminator | `$00`           |
| `$08C0`     | `$10C1` | `00`       | Line terminator | `$00`           |

### Line 1200

| File offset | Address | Bytes                                                                                                                                                                              | Field           | Value                                                           |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------------------------------- |
| `$08C1`     | `$10C2` | `03 11`                                                                                                                                                                            | Next line       | `$1103`                                                         |
| `$08C3`     | `$10C4` | `B0 04`                                                                                                                                                                            | Line number     | 1200                                                            |
| `$08C5`     | `$10C6` | `AA`                                                                                                                                                                               | Keyword         | `REM`                                                           |
| `$08C6`     | `$10C7` | `20 50 52 49 4E 54 20 54 24 20 49 4E 20 57 20 43 4F 4C 55 4D 4E 53 20 28 54 48 45 20 50 45 4E 27 53 20 43 4F 4C 4F 55 52 53 29 2C 20 53 50 41 43 45 53 20 41 46 54 45 52 20 49 54` | Comment text    | `" PRINT T$ IN W COLUMNS (THE PEN'S COLOURS), SPACES AFTER IT"` |
| `$0901`     | `$1102` | `00`                                                                                                                                                                               | Line terminator | `$00`                                                           |

### Line 1210

| File offset | Address | Bytes   | Field               | Value             |
| ----------- | ------- | ------- | ------------------- | ----------------- |
| `$0902`     | `$1103` | `23 11` | Next line           | `$1123`           |
| `$0904`     | `$1105` | `BA 04` | Line number         | 1210              |
| `$0906`     | `$1107` | `B0`    | Keyword             | `PRINT`           |
| `$0907`     | `$1108` | `F4 00` | Variable reference  | STR slot 0 (`T$`) |
| `$0909`     | `$110A` | `3B`    | Character           | `";"`             |
| `$090A`     | `$110B` | `3A`    | Statement separator | `:`               |
| `$090B`     | `$110C` | `A5`    | Keyword             | `IF`              |
| `$090C`     | `$110D` | `D7`    | Keyword             | `LEN`             |
| `$090D`     | `$110E` | `28`    | Character           | `"("`             |
| `$090E`     | `$110F` | `F4 00` | Variable reference  | STR slot 0 (`T$`) |
| `$0910`     | `$1111` | `29`    | Character           | `")"`             |
| `$0911`     | `$1112` | `C6`    | Keyword             | `<`               |
| `$0912`     | `$1113` | `F3 02` | Variable reference  | INT slot 2 (`W%`) |
| `$0914`     | `$1115` | `B9`    | Keyword             | `THEN`            |
| `$0915`     | `$1116` | `B0`    | Keyword             | `PRINT`           |
| `$0916`     | `$1117` | `B8`    | Keyword             | `SPC(`            |
| `$0917`     | `$1118` | `F3 02` | Variable reference  | INT slot 2 (`W%`) |
| `$0919`     | `$111A` | `BE`    | Keyword             | `-`               |
| `$091A`     | `$111B` | `D7`    | Keyword             | `LEN`             |
| `$091B`     | `$111C` | `28`    | Character           | `"("`             |
| `$091C`     | `$111D` | `F4 00` | Variable reference  | STR slot 0 (`T$`) |
| `$091E`     | `$111F` | `29`    | Character           | `")"`             |
| `$091F`     | `$1120` | `29`    | Character           | `")"`             |
| `$0920`     | `$1121` | `3B`    | Character           | `";"`             |
| `$0921`     | `$1122` | `00`    | Line terminator     | `$00`             |

### Line 1220

| File offset | Address | Bytes   | Field           | Value    |
| ----------- | ------- | ------- | --------------- | -------- |
| `$0922`     | `$1123` | `29 11` | Next line       | `$1129`  |
| `$0924`     | `$1125` | `C4 04` | Line number     | 1220     |
| `$0926`     | `$1127` | `A9`    | Keyword         | `RETURN` |
| `$0927`     | `$1128` | `00`    | Line terminator | `$00`    |

### Line 1300

| File offset | Address | Bytes                                                                                                                                                                                                                                                                     | Field           | Value                                                                                        |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------- | -------------------------------------------------------------------------------------------- |
| `$0928`     | `$1129` | `87 11`                                                                                                                                                                                                                                                                   | Next line       | `$1187`                                                                                      |
| `$092A`     | `$112B` | `14 05`                                                                                                                                                                                                                                                                   | Line number     | 1300                                                                                         |
| `$092C`     | `$112D` | `AA`                                                                                                                                                                                                                                                                      | Keyword         | `REM`                                                                                        |
| `$092D`     | `$112E` | `20 41 20 50 41 4C 45 54 54 45 20 45 4E 54 52 59 20 4B 2C 20 32 30 20 43 4F 4C 55 4D 4E 53 3A 20 49 54 53 20 53 57 41 54 43 48 20 28 44 41 52 4B 20 54 45 58 54 20 4F 4E 20 54 48 45 20 4C 49 47 48 54 20 4F 4E 45 53 29 2C 20 49 54 53 20 4E 41 4D 45 20 49 4E 20 49 54` | Comment text    | `" A PALETTE ENTRY K, 20 COLUMNS: ITS SWATCH (DARK TEXT ON THE LIGHT ONES), ITS NAME IN IT"` |
| `$0985`     | `$1186` | `00`                                                                                                                                                                                                                                                                      | Line terminator | `$00`                                                                                        |

### Line 1310

| File offset | Address | Bytes   | Field               | Value             |
| ----------- | ------- | ------- | ------------------- | ----------------- |
| `$0986`     | `$1187` | `A4 11` | Next line           | `$11A4`           |
| `$0988`     | `$1189` | `1E 05` | Line number         | 1310              |
| `$098A`     | `$118B` | `F3 05` | Variable reference  | INT slot 5 (`C%`) |
| `$098C`     | `$118D` | `C5`    | Keyword             | `=`               |
| `$098D`     | `$118E` | `EC 0F` | 8-bit integer       | 15                |
| `$098F`     | `$1190` | `3A`    | Statement separator | `:`               |
| `$0990`     | `$1191` | `A5`    | Keyword             | `IF`              |
| `$0991`     | `$1192` | `F3 01` | Variable reference  | INT slot 1 (`K%`) |
| `$0993`     | `$1194` | `C5`    | Keyword             | `=`               |
| `$0994`     | `$1195` | `EC 07` | 8-bit integer       | 7                 |
| `$0996`     | `$1197` | `C3`    | Keyword             | `OR`              |
| `$0997`     | `$1198` | `F3 01` | Variable reference  | INT slot 1 (`K%`) |
| `$0999`     | `$119A` | `C4`    | Keyword             | `>`               |
| `$099A`     | `$119B` | `EC 08` | 8-bit integer       | 8                 |
| `$099C`     | `$119D` | `B9`    | Keyword             | `THEN`            |
| `$099D`     | `$119E` | `F3 05` | Variable reference  | INT slot 5 (`C%`) |
| `$099F`     | `$11A0` | `C5`    | Keyword             | `=`               |
| `$09A0`     | `$11A1` | `EC 00` | 8-bit integer       | 0                 |
| `$09A2`     | `$11A3` | `00`    | Line terminator     | `$00`             |

### Line 1320

| File offset | Address | Bytes      | Field               | Value                   |
| ----------- | ------- | ---------- | ------------------- | ----------------------- |
| `$09A3`     | `$11A4` | `DC 11`    | Next line           | `$11DC`                 |
| `$09A5`     | `$11A6` | `28 05`    | Line number         | 1320                    |
| `$09A7`     | `$11A8` | `B0`       | Keyword             | `PRINT`                 |
| `$09A8`     | `$11A9` | `F7 01`    | Variable reference  | STR array slot 1 (`F$`) |
| `$09AA`     | `$11AB` | `28`       | Character           | `"("`                   |
| `$09AB`     | `$11AC` | `F3 05`    | Variable reference  | INT slot 5 (`C%`)       |
| `$09AD`     | `$11AE` | `29`       | Character           | `")"`                   |
| `$09AE`     | `$11AF` | `F7 00`    | Variable reference  | STR array slot 0 (`B$`) |
| `$09B0`     | `$11B1` | `28`       | Character           | `"("`                   |
| `$09B1`     | `$11B2` | `F3 01`    | Variable reference  | INT slot 1 (`K%`)       |
| `$09B3`     | `$11B4` | `29`       | Character           | `")"`                   |
| `$09B4`     | `$11B5` | `F7 05`    | Variable reference  | STR array slot 5 (`E$`) |
| `$09B6`     | `$11B7` | `28`       | Character           | `"("`                   |
| `$09B7`     | `$11B8` | `F3 01`    | Variable reference  | INT slot 1 (`K%`)       |
| `$09B9`     | `$11BA` | `29`       | Character           | `")"`                   |
| `$09BA`     | `$11BB` | `F1 01 20` | String literal      | 1 bytes, `" "`          |
| `$09BD`     | `$11BE` | `F7 01`    | Variable reference  | STR array slot 1 (`F$`) |
| `$09BF`     | `$11C0` | `28`       | Character           | `"("`                   |
| `$09C0`     | `$11C1` | `F3 01`    | Variable reference  | INT slot 1 (`K%`)       |
| `$09C2`     | `$11C3` | `29`       | Character           | `")"`                   |
| `$09C3`     | `$11C4` | `F7 00`    | Variable reference  | STR array slot 0 (`B$`) |
| `$09C5`     | `$11C6` | `28`       | Character           | `"("`                   |
| `$09C6`     | `$11C7` | `EC 00`    | 8-bit integer       | 0                       |
| `$09C8`     | `$11C9` | `29`       | Character           | `")"`                   |
| `$09C9`     | `$11CA` | `3B`       | Character           | `";"`                   |
| `$09CA`     | `$11CB` | `3A`       | Statement separator | `:`                     |
| `$09CB`     | `$11CC` | `A5`       | Keyword             | `IF`                    |
| `$09CC`     | `$11CD` | `F3 01`    | Variable reference  | INT slot 1 (`K%`)       |
| `$09CE`     | `$11CF` | `C5`       | Keyword             | `=`                     |
| `$09CF`     | `$11D0` | `EC 00`    | 8-bit integer       | 0                       |
| `$09D1`     | `$11D2` | `B9`       | Keyword             | `THEN`                  |
| `$09D2`     | `$11D3` | `B0`       | Keyword             | `PRINT`                 |
| `$09D3`     | `$11D4` | `F7 00`    | Variable reference  | STR array slot 0 (`B$`) |
| `$09D5`     | `$11D6` | `28`       | Character           | `"("`                   |
| `$09D6`     | `$11D7` | `EC 05`    | 8-bit integer       | 5                       |
| `$09D8`     | `$11D9` | `29`       | Character           | `")"`                   |
| `$09D9`     | `$11DA` | `3B`       | Character           | `";"`                   |
| `$09DA`     | `$11DB` | `00`       | Line terminator     | `$00`                   |

### Line 1330

| File offset | Address | Bytes         | Field               | Value                   |
| ----------- | ------- | ------------- | ------------------- | ----------------------- |
| `$09DB`     | `$11DC` | `00 00`       | Next line           | `$0000` (last line)     |
| `$09DD`     | `$11DE` | `32 05`       | Line number         | 1330                    |
| `$09DF`     | `$11E0` | `F4 00`       | Variable reference  | STR slot 0 (`T$`)       |
| `$09E1`     | `$11E2` | `C5`          | Keyword             | `=`                     |
| `$09E2`     | `$11E3` | `F1 01 20`    | String literal      | 1 bytes, `" "`          |
| `$09E5`     | `$11E6` | `BD`          | Keyword             | `+`                     |
| `$09E6`     | `$11E7` | `F7 04`       | Variable reference  | STR array slot 4 (`N$`) |
| `$09E8`     | `$11E9` | `28`          | Character           | `"("`                   |
| `$09E9`     | `$11EA` | `F3 01`       | Variable reference  | INT slot 1 (`K%`)       |
| `$09EB`     | `$11EC` | `29`          | Character           | `")"`                   |
| `$09EC`     | `$11ED` | `3A`          | Statement separator | `:`                     |
| `$09ED`     | `$11EE` | `F3 02`       | Variable reference  | INT slot 2 (`W%`)       |
| `$09EF`     | `$11F0` | `C5`          | Keyword             | `=`                     |
| `$09F0`     | `$11F1` | `EC 11`       | 8-bit integer       | 17                      |
| `$09F2`     | `$11F3` | `3A`          | Statement separator | `:`                     |
| `$09F3`     | `$11F4` | `A8`          | Keyword             | `GOSUB`                 |
| `$09F4`     | `$11F5` | `C2 10 B0 04` | Line target         | Line 1200 → `$10C2`     |
| `$09F8`     | `$11F9` | `3A`          | Statement separator | `:`                     |
| `$09F9`     | `$11FA` | `A9`          | Keyword             | `RETURN`                |
| `$09FA`     | `$11FB` | `00`          | Line terminator     | `$00`                   |
