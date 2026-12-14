# Applesoft2 fast-form program

Load address `$0801` · 1947 bytes · 42 lines · 3 DATA statements

## Header

| File offset | Address | Bytes   | Field                      | Value     |
| ----------- | ------- | ------- | -------------------------- | --------- |
| `$0000`     | `$0801` | `A2 03` | Magic / version            | `$A2` / 3 |
| `$0002`     | `$0803` | `71 08` | First line                 | `$0871`   |
| `$0004`     | `$0805` | `63 08` | DATA table                 | `$0863`   |
| `$0006`     | `$0807` | `12 08` | Variable declaration table | `$0812`   |
| `$0008`     | `$0809` | `01`    | REAL slots                 | 1         |
| `$0009`     | `$080A` | `06`    | INT slots                  | 6         |
| `$000A`     | `$080B` | `06`    | STR slots                  | 6         |
| `$000B`     | `$080C` | `00`    | REAL array slots           | 0         |
| `$000C`     | `$080D` | `01`    | INT array slots            | 1         |
| `$000D`     | `$080E` | `06`    | STR array slots            | 6         |
| `$000E`     | `$080F` | `00`    | FN slots                   | 0         |
| `$000F`     | `$0810` | `9C 0F` | Program end (exclusive)    | `$0F9C`   |

## Variable declarations

| File offset | Address | Bytes         | Field      | Value         |
| ----------- | ------- | ------------- | ---------- | ------------- |
| `$0011`     | `$0812` | `00 42 00 00` | REAL       | `B`, slot 0   |
| `$0015`     | `$0816` | `01 49 00 00` | INT        | `I%`, slot 0  |
| `$0019`     | `$081A` | `01 4A 00 01` | INT        | `J%`, slot 1  |
| `$001D`     | `$081E` | `01 4B 00 02` | INT        | `K%`, slot 2  |
| `$0021`     | `$0822` | `01 57 00 03` | INT        | `W%`, slot 3  |
| `$0025`     | `$0826` | `01 53 4C 04` | INT        | `SL%`, slot 4 |
| `$0029`     | `$082A` | `01 43 00 05` | INT        | `C%`, slot 5  |
| `$002D`     | `$082E` | `02 54 00 00` | STR        | `T$`, slot 0  |
| `$0031`     | `$0832` | `02 4C 00 01` | STR        | `L$`, slot 1  |
| `$0035`     | `$0836` | `02 43 00 02` | STR        | `C$`, slot 2  |
| `$0039`     | `$083A` | `02 53 00 03` | STR        | `S$`, slot 3  |
| `$003D`     | `$083E` | `02 48 00 04` | STR        | `H$`, slot 4  |
| `$0041`     | `$0842` | `02 41 00 05` | STR        | `A$`, slot 5  |
| `$0045`     | `$0846` | `04 52 00 00` | INT array  | `R%`, slot 0  |
| `$0049`     | `$084A` | `05 42 00 00` | STR array  | `B$`, slot 0  |
| `$004D`     | `$084E` | `05 46 00 01` | STR array  | `F$`, slot 1  |
| `$0051`     | `$0852` | `05 44 00 02` | STR array  | `D$`, slot 2  |
| `$0055`     | `$0856` | `05 45 00 03` | STR array  | `E$`, slot 3  |
| `$0059`     | `$085A` | `05 52 00 04` | STR array  | `R$`, slot 4  |
| `$005D`     | `$085E` | `05 4E 00 05` | STR array  | `N$`, slot 5  |
| `$0061`     | `$0862` | `FF`          | Terminator | `$FF`         |

## DATA table

| File offset | Address | Bytes         | Field        | Value                                                      |
| ----------- | ------- | ------------- | ------------ | ---------------------------------------------------------- |
| `$0062`     | `$0863` | `36 0E 88 04` | DATA pointer | `$0E36` (file offset `$0635`), line 1160, token at `$0E33` |
| `$0066`     | `$0867` | `93 0E 92 04` | DATA pointer | `$0E93` (file offset `$0692`), line 1170, token at `$0E90` |
| `$006A`     | `$086B` | `E5 0E 9C 04` | DATA pointer | `$0EE5` (file offset `$06E4`), line 1180, token at `$0EE2` |
| `$006E`     | `$086F` | `00 00`       | Terminator   | `$0000`                                                    |

## Lines

### Line 5

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0070`     | `$0871` | `83 08` | Next line       | `$0883` |
| `$0072`     | `$0873` | `05 00` | Line number     | 5       |
| `$0074`     | `$0875` | `B8`    | Keyword         | `DEF`   |
| `$0075`     | `$0876` | `D3`    | Keyword         | `INT`   |
| `$0076`     | `$0877` | `43`    | Character       | `"C"`   |
| `$0077`     | `$0878` | `2C`    | Character       | `","`   |
| `$0078`     | `$0879` | `49`    | Character       | `"I"`   |
| `$0079`     | `$087A` | `C9`    | Keyword         | `-`     |
| `$007A`     | `$087B` | `4B`    | Character       | `"K"`   |
| `$007B`     | `$087C` | `2C`    | Character       | `","`   |
| `$007C`     | `$087D` | `52`    | Character       | `"R"`   |
| `$007D`     | `$087E` | `2C`    | Character       | `","`   |
| `$007E`     | `$087F` | `53`    | Character       | `"S"`   |
| `$007F`     | `$0880` | `2C`    | Character       | `","`   |
| `$0080`     | `$0881` | `57`    | Character       | `"W"`   |
| `$0081`     | `$0882` | `00`    | Line terminator | `$00`   |

### Line 10

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0082`     | `$0883` | `88 08` | Next line       | `$0888` |
| `$0084`     | `$0885` | `0A 00` | Line number     | 10      |
| `$0086`     | `$0887` | `00`    | Line terminator | `$00`   |

### Line 20

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0087`     | `$0888` | `8D 08` | Next line       | `$088D` |
| `$0089`     | `$088A` | `14 00` | Line number     | 20      |
| `$008B`     | `$088C` | `00`    | Line terminator | `$00`   |

### Line 30

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$008C`     | `$088D` | `92 08` | Next line       | `$0892` |
| `$008E`     | `$088F` | `1E 00` | Line number     | 30      |
| `$0090`     | `$0891` | `00`    | Line terminator | `$00`   |

### Line 40

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0091`     | `$0892` | `97 08` | Next line       | `$0897` |
| `$0093`     | `$0894` | `28 00` | Line number     | 40      |
| `$0095`     | `$0896` | `00`    | Line terminator | `$00`   |

### Line 50

| File offset | Address | Bytes         | Field           | Value               |
| ----------- | ------- | ------------- | --------------- | ------------------- |
| `$0096`     | `$0897` | `A1 08`       | Next line       | `$08A1`             |
| `$0098`     | `$0899` | `32 00`       | Line number     | 50                  |
| `$009A`     | `$089B` | `B0`          | Keyword         | `GOSUB`             |
| `$009B`     | `$089C` | `A3 0C E8 03` | Line target     | Line 1000 → `$0CA3` |
| `$009F`     | `$08A0` | `00`          | Line terminator | `$00`               |

### Line 60

| File offset | Address | Bytes         | Field           | Value               |
| ----------- | ------- | ------------- | --------------- | ------------------- |
| `$00A0`     | `$08A1` | `AB 08`       | Next line       | `$08AB`             |
| `$00A2`     | `$08A3` | `3C 00`       | Line number     | 60                  |
| `$00A4`     | `$08A5` | `B0`          | Keyword         | `GOSUB`             |
| `$00A5`     | `$08A6` | `3F 0D 4C 04` | Line target     | Line 1100 → `$0D3F` |
| `$00A9`     | `$08AA` | `00`          | Line terminator | `$00`               |

### Line 100

| File offset | Address | Bytes   | Field               | Value                   |
| ----------- | ------- | ------- | ------------------- | ----------------------- |
| `$00AA`     | `$08AB` | `C0 08` | Next line           | `$08C0`                 |
| `$00AC`     | `$08AD` | `64 00` | Line number         | 100                     |
| `$00AE`     | `$08AF` | `BA`    | Keyword             | `PRINT`                 |
| `$00AF`     | `$08B0` | `F3 01` | Variable reference  | STR array slot 1 (`F$`) |
| `$00B1`     | `$08B2` | `28`    | Character           | `"("`                   |
| `$00B2`     | `$08B3` | `EB 0F` | 8-bit integer       | 15                      |
| `$00B4`     | `$08B5` | `29`    | Character           | `")"`                   |
| `$00B5`     | `$08B6` | `F3 00` | Variable reference  | STR array slot 0 (`B$`) |
| `$00B7`     | `$08B8` | `28`    | Character           | `"("`                   |
| `$00B8`     | `$08B9` | `EB 00` | 8-bit integer       | 0                       |
| `$00BA`     | `$08BB` | `29`    | Character           | `")"`                   |
| `$00BB`     | `$08BC` | `3B`    | Character           | `";"`                   |
| `$00BC`     | `$08BD` | `3A`    | Statement separator | `:`                     |
| `$00BD`     | `$08BE` | `97`    | Keyword             | `HOME`                  |
| `$00BE`     | `$08BF` | `00`    | Line terminator     | `$00`                   |

### Line 110

| File offset | Address | Bytes                                                                                                                                                         | Field               | Value                                                            |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------- | ---------------------------------------------------------------- |
| `$00BF`     | `$08C0` | `17 09`                                                                                                                                                       | Next line           | `$0917`                                                          |
| `$00C1`     | `$08C2` | `6E 00`                                                                                                                                                       | Line number         | 110                                                              |
| `$00C3`     | `$08C4` | `BA`                                                                                                                                                          | Keyword             | `PRINT`                                                          |
| `$00C4`     | `$08C5` | `F3 01`                                                                                                                                                       | Variable reference  | STR array slot 1 (`F$`)                                          |
| `$00C6`     | `$08C7` | `28`                                                                                                                                                          | Character           | `"("`                                                            |
| `$00C7`     | `$08C8` | `EB 0F`                                                                                                                                                       | 8-bit integer       | 15                                                               |
| `$00C9`     | `$08CA` | `29`                                                                                                                                                          | Character           | `")"`                                                            |
| `$00CA`     | `$08CB` | `F3 00`                                                                                                                                                       | Variable reference  | STR array slot 0 (`B$`)                                          |
| `$00CC`     | `$08CD` | `28`                                                                                                                                                          | Character           | `"("`                                                            |
| `$00CD`     | `$08CE` | `EB 02`                                                                                                                                                       | 8-bit integer       | 2                                                                |
| `$00CF`     | `$08D0` | `29`                                                                                                                                                          | Character           | `")"`                                                            |
| `$00D0`     | `$08D1` | `3B`                                                                                                                                                          | Character           | `";"`                                                            |
| `$00D1`     | `$08D2` | `3A`                                                                                                                                                          | Statement separator | `:`                                                              |
| `$00D2`     | `$08D3` | `F0 00`                                                                                                                                                       | Variable reference  | STR slot 0 (`T$`)                                                |
| `$00D4`     | `$08D5` | `D0`                                                                                                                                                          | Keyword             | `=`                                                              |
| `$00D5`     | `$08D6` | `F5 32 20 56 69 64 65 6F 20 63 61 72 64 3A 20 74 68 65 20 2F 2F 65 27 73 20 74 65 78 74 20 69 6E 20 63 6F 6C 6F 75 72 73 2C 20 38 30 20 63 6F 6C 75 6D 6E 73` | String literal      | 50 bytes, `" Video card: the //e's text in colours, 80 columns"` |
| `$0109`     | `$090A` | `3A`                                                                                                                                                          | Statement separator | `:`                                                              |
| `$010A`     | `$090B` | `EF 03`                                                                                                                                                       | Variable reference  | INT slot 3 (`W%`)                                                |
| `$010C`     | `$090D` | `D0`                                                                                                                                                          | Keyword             | `=`                                                              |
| `$010D`     | `$090E` | `EB 50`                                                                                                                                                       | 8-bit integer       | 80                                                               |
| `$010F`     | `$0910` | `3A`                                                                                                                                                          | Statement separator | `:`                                                              |
| `$0110`     | `$0911` | `B0`                                                                                                                                                          | Keyword             | `GOSUB`                                                          |
| `$0111`     | `$0912` | `F7 0E B0 04`                                                                                                                                                 | Line target         | Line 1200 → `$0EF7`                                              |
| `$0115`     | `$0916` | `00`                                                                                                                                                          | Line terminator     | `$00`                                                            |

### Line 120

| File offset | Address | Bytes   | Field              | Value                   |
| ----------- | ------- | ------- | ------------------ | ----------------------- |
| `$0116`     | `$0917` | `23 09` | Next line          | `$0923`                 |
| `$0118`     | `$0919` | `78 00` | Line number        | 120                     |
| `$011A`     | `$091B` | `BA`    | Keyword            | `PRINT`                 |
| `$011B`     | `$091C` | `F3 00` | Variable reference | STR array slot 0 (`B$`) |
| `$011D`     | `$091E` | `28`    | Character          | `"("`                   |
| `$011E`     | `$091F` | `EB 00` | 8-bit integer      | 0                       |
| `$0120`     | `$0921` | `29`    | Character          | `")"`                   |
| `$0121`     | `$0922` | `00`    | Line terminator    | `$00`                   |

### Line 130

| File offset | Address | Bytes         | Field               | Value               |
| ----------- | ------- | ------------- | ------------------- | ------------------- |
| `$0122`     | `$0923` | `51 09`       | Next line           | `$0951`             |
| `$0124`     | `$0925` | `82 00`       | Line number         | 130                 |
| `$0126`     | `$0927` | `81`          | Keyword             | `FOR`               |
| `$0127`     | `$0928` | `EF 00`       | Variable reference  | INT slot 0 (`I%`)   |
| `$0129`     | `$092A` | `D0`          | Keyword             | `=`                 |
| `$012A`     | `$092B` | `EB 00`       | 8-bit integer       | 0                   |
| `$012C`     | `$092D` | `C1`          | Keyword             | `TO`                |
| `$012D`     | `$092E` | `EB 03`       | 8-bit integer       | 3                   |
| `$012F`     | `$0930` | `3A`          | Statement separator | `:`                 |
| `$0130`     | `$0931` | `81`          | Keyword             | `FOR`               |
| `$0131`     | `$0932` | `EF 01`       | Variable reference  | INT slot 1 (`J%`)   |
| `$0133`     | `$0934` | `D0`          | Keyword             | `=`                 |
| `$0134`     | `$0935` | `EB 00`       | 8-bit integer       | 0                   |
| `$0136`     | `$0937` | `C1`          | Keyword             | `TO`                |
| `$0137`     | `$0938` | `EB 0C`       | 8-bit integer       | 12                  |
| `$0139`     | `$093A` | `C7`          | Keyword             | `STEP`              |
| `$013A`     | `$093B` | `EB 04`       | 8-bit integer       | 4                   |
| `$013C`     | `$093D` | `3A`          | Statement separator | `:`                 |
| `$013D`     | `$093E` | `EF 02`       | Variable reference  | INT slot 2 (`K%`)   |
| `$013F`     | `$0940` | `D0`          | Keyword             | `=`                 |
| `$0140`     | `$0941` | `EF 00`       | Variable reference  | INT slot 0 (`I%`)   |
| `$0142`     | `$0943` | `C8`          | Keyword             | `+`                 |
| `$0143`     | `$0944` | `EF 01`       | Variable reference  | INT slot 1 (`J%`)   |
| `$0145`     | `$0946` | `3A`          | Statement separator | `:`                 |
| `$0146`     | `$0947` | `B0`          | Keyword             | `GOSUB`             |
| `$0147`     | `$0948` | `22 0F 14 05` | Line target         | Line 1300 → `$0F22` |
| `$014B`     | `$094C` | `3A`          | Statement separator | `:`                 |
| `$014C`     | `$094D` | `82`          | Keyword             | `NEXT`              |
| `$014D`     | `$094E` | `3A`          | Statement separator | `:`                 |
| `$014E`     | `$094F` | `82`          | Keyword             | `NEXT`              |
| `$014F`     | `$0950` | `00`          | Line terminator     | `$00`               |

### Line 140

| File offset | Address | Bytes                                                                                                                                                                                                      | Field              | Value                                                                           |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------ | ------------------------------------------------------------------------------- |
| `$0150`     | `$0951` | `A6 09`                                                                                                                                                                                                    | Next line          | `$09A6`                                                                         |
| `$0152`     | `$0953` | `8C 00`                                                                                                                                                                                                    | Line number        | 140                                                                             |
| `$0154`     | `$0955` | `BA`                                                                                                                                                                                                       | Keyword            | `PRINT`                                                                         |
| `$0155`     | `$0956` | `F3 01`                                                                                                                                                                                                    | Variable reference | STR array slot 1 (`F$`)                                                         |
| `$0157`     | `$0958` | `28`                                                                                                                                                                                                       | Character          | `"("`                                                                           |
| `$0158`     | `$0959` | `EB 0A`                                                                                                                                                                                                    | 8-bit integer      | 10                                                                              |
| `$015A`     | `$095B` | `29`                                                                                                                                                                                                       | Character          | `")"`                                                                           |
| `$015B`     | `$095C` | `F3 00`                                                                                                                                                                                                    | Variable reference | STR array slot 0 (`B$`)                                                         |
| `$015D`     | `$095E` | `28`                                                                                                                                                                                                       | Character          | `"("`                                                                           |
| `$015E`     | `$095F` | `EB 00`                                                                                                                                                                                                    | 8-bit integer      | 0                                                                               |
| `$0160`     | `$0961` | `29`                                                                                                                                                                                                       | Character          | `")"`                                                                           |
| `$0161`     | `$0962` | `F5 41 54 68 65 20 32 35 36 20 70 61 69 72 73 3A 20 74 68 65 20 66 6F 72 65 67 72 6F 75 6E 64 20 61 63 72 6F 73 73 2C 20 74 68 65 20 62 61 63 6B 67 72 6F 75 6E 64 20 64 6F 77 6E 20 28 66 67 2F 62 67 29` | String literal     | 65 bytes, `"The 256 pairs: the foreground across, the background down (fg/bg)"` |
| `$01A4`     | `$09A5` | `00`                                                                                                                                                                                                       | Line terminator    | `$00`                                                                           |

### Line 145

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$01A5`     | `$09A6` | `AB 09` | Next line       | `$09AB` |
| `$01A7`     | `$09A8` | `91 00` | Line number     | 145     |
| `$01A9`     | `$09AA` | `00`    | Line terminator | `$00`   |

### Line 150

| File offset | Address | Bytes      | Field               | Value                   |
| ----------- | ------- | ---------- | ------------------- | ----------------------- |
| `$01AA`     | `$09AB` | `F6 09`    | Next line           | `$09F6`                 |
| `$01AC`     | `$09AD` | `96 00`    | Line number         | 150                     |
| `$01AE`     | `$09AF` | `81`       | Keyword             | `FOR`                   |
| `$01AF`     | `$09B0` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$01B1`     | `$09B2` | `D0`       | Keyword             | `=`                     |
| `$01B2`     | `$09B3` | `EB 00`    | 8-bit integer       | 0                       |
| `$01B4`     | `$09B5` | `C1`       | Keyword             | `TO`                    |
| `$01B5`     | `$09B6` | `EB 0F`    | 8-bit integer       | 15                      |
| `$01B7`     | `$09B8` | `3A`       | Statement separator | `:`                     |
| `$01B8`     | `$09B9` | `F0 02`    | Variable reference  | STR slot 2 (`C$`)       |
| `$01BA`     | `$09BB` | `D0`       | Keyword             | `=`                     |
| `$01BB`     | `$09BC` | `F3 00`    | Variable reference  | STR array slot 0 (`B$`) |
| `$01BD`     | `$09BE` | `28`       | Character           | `"("`                   |
| `$01BE`     | `$09BF` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$01C0`     | `$09C1` | `29`       | Character           | `")"`                   |
| `$01C1`     | `$09C2` | `3A`       | Statement separator | `:`                     |
| `$01C2`     | `$09C3` | `F0 03`    | Variable reference  | STR slot 3 (`S$`)       |
| `$01C4`     | `$09C5` | `D0`       | Keyword             | `=`                     |
| `$01C5`     | `$09C6` | `F5 01 2F` | String literal      | 1 bytes, `"/"`          |
| `$01C8`     | `$09C9` | `C8`       | Keyword             | `+`                     |
| `$01C9`     | `$09CA` | `F3 02`    | Variable reference  | STR array slot 2 (`D$`) |
| `$01CB`     | `$09CC` | `28`       | Character           | `"("`                   |
| `$01CC`     | `$09CD` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$01CE`     | `$09CF` | `29`       | Character           | `")"`                   |
| `$01CF`     | `$09D0` | `C8`       | Keyword             | `+`                     |
| `$01D0`     | `$09D1` | `F5 01 20` | String literal      | 1 bytes, `" "`          |
| `$01D3`     | `$09D4` | `3A`       | Statement separator | `:`                     |
| `$01D4`     | `$09D5` | `81`       | Keyword             | `FOR`                   |
| `$01D5`     | `$09D6` | `EF 01`    | Variable reference  | INT slot 1 (`J%`)       |
| `$01D7`     | `$09D8` | `D0`       | Keyword             | `=`                     |
| `$01D8`     | `$09D9` | `EB 00`    | 8-bit integer       | 0                       |
| `$01DA`     | `$09DB` | `C1`       | Keyword             | `TO`                    |
| `$01DB`     | `$09DC` | `EB 0F`    | 8-bit integer       | 15                      |
| `$01DD`     | `$09DE` | `3A`       | Statement separator | `:`                     |
| `$01DE`     | `$09DF` | `BA`       | Keyword             | `PRINT`                 |
| `$01DF`     | `$09E0` | `F3 01`    | Variable reference  | STR array slot 1 (`F$`) |
| `$01E1`     | `$09E2` | `28`       | Character           | `"("`                   |
| `$01E2`     | `$09E3` | `EF 01`    | Variable reference  | INT slot 1 (`J%`)       |
| `$01E4`     | `$09E5` | `29`       | Character           | `")"`                   |
| `$01E5`     | `$09E6` | `F0 02`    | Variable reference  | STR slot 2 (`C$`)       |
| `$01E7`     | `$09E8` | `F3 03`    | Variable reference  | STR array slot 3 (`E$`) |
| `$01E9`     | `$09EA` | `28`       | Character           | `"("`                   |
| `$01EA`     | `$09EB` | `EF 01`    | Variable reference  | INT slot 1 (`J%`)       |
| `$01EC`     | `$09ED` | `29`       | Character           | `")"`                   |
| `$01ED`     | `$09EE` | `F0 03`    | Variable reference  | STR slot 3 (`S$`)       |
| `$01EF`     | `$09F0` | `3B`       | Character           | `";"`                   |
| `$01F0`     | `$09F1` | `3A`       | Statement separator | `:`                     |
| `$01F1`     | `$09F2` | `82`       | Keyword             | `NEXT`                  |
| `$01F2`     | `$09F3` | `3A`       | Statement separator | `:`                     |
| `$01F3`     | `$09F4` | `82`       | Keyword             | `NEXT`                  |
| `$01F4`     | `$09F5` | `00`       | Line terminator     | `$00`                   |

### Line 155

| File offset | Address | Bytes            | Field               | Value                   |
| ----------- | ------- | ---------------- | ------------------- | ----------------------- |
| `$01F5`     | `$09F6` | `50 0A`          | Next line           | `$0A50`                 |
| `$01F7`     | `$09F8` | `9B 00`          | Line number         | 155                     |
| `$01F9`     | `$09FA` | `F0 01`          | Variable reference  | STR slot 1 (`L$`)       |
| `$01FB`     | `$09FC` | `D0`             | Keyword             | `=`                     |
| `$01FC`     | `$09FD` | `F5 00`          | String literal      | 0 bytes, `""`           |
| `$01FE`     | `$09FF` | `3A`             | Statement separator | `:`                     |
| `$01FF`     | `$0A00` | `81`             | Keyword             | `FOR`                   |
| `$0200`     | `$0A01` | `EF 01`          | Variable reference  | INT slot 1 (`J%`)       |
| `$0202`     | `$0A03` | `D0`             | Keyword             | `=`                     |
| `$0203`     | `$0A04` | `EB 00`          | 8-bit integer       | 0                       |
| `$0205`     | `$0A06` | `C1`             | Keyword             | `TO`                    |
| `$0206`     | `$0A07` | `EB 28`          | 8-bit integer       | 40                      |
| `$0208`     | `$0A09` | `3A`             | Statement separator | `:`                     |
| `$0209`     | `$0A0A` | `F0 01`          | Variable reference  | STR slot 1 (`L$`)       |
| `$020B`     | `$0A0C` | `D0`             | Keyword             | `=`                     |
| `$020C`     | `$0A0D` | `F0 01`          | Variable reference  | STR slot 1 (`L$`)       |
| `$020E`     | `$0A0F` | `C8`             | Keyword             | `+`                     |
| `$020F`     | `$0A10` | `F3 00`          | Variable reference  | STR array slot 0 (`B$`) |
| `$0211`     | `$0A12` | `28`             | Character           | `"("`                   |
| `$0212`     | `$0A13` | `EF 01`          | Variable reference  | INT slot 1 (`J%`)       |
| `$0214`     | `$0A15` | `C9`             | Keyword             | `-`                     |
| `$0215`     | `$0A16` | `D3`             | Keyword             | `INT`                   |
| `$0216`     | `$0A17` | `28`             | Character           | `"("`                   |
| `$0217`     | `$0A18` | `EF 01`          | Variable reference  | INT slot 1 (`J%`)       |
| `$0219`     | `$0A1A` | `CB`             | Keyword             | `/`                     |
| `$021A`     | `$0A1B` | `EB 10`          | 8-bit integer       | 16                      |
| `$021C`     | `$0A1D` | `29`             | Character           | `")"`                   |
| `$021D`     | `$0A1E` | `CA`             | Keyword             | `*`                     |
| `$021E`     | `$0A1F` | `EB 10`          | 8-bit integer       | 16                      |
| `$0220`     | `$0A21` | `29`             | Character           | `")"`                   |
| `$0221`     | `$0A22` | `C8`             | Keyword             | `+`                     |
| `$0222`     | `$0A23` | `F5 03 20 20 20` | String literal      | 3 bytes, `"   "`        |
| `$0227`     | `$0A28` | `3A`             | Statement separator | `:`                     |
| `$0228`     | `$0A29` | `82`             | Keyword             | `NEXT`                  |
| `$0229`     | `$0A2A` | `3A`             | Statement separator | `:`                     |
| `$022A`     | `$0A2B` | `81`             | Keyword             | `FOR`                   |
| `$022B`     | `$0A2C` | `EF 00`          | Variable reference  | INT slot 0 (`I%`)       |
| `$022D`     | `$0A2E` | `D0`             | Keyword             | `=`                     |
| `$022E`     | `$0A2F` | `EB 00`          | 8-bit integer       | 0                       |
| `$0230`     | `$0A31` | `C1`             | Keyword             | `TO`                    |
| `$0231`     | `$0A32` | `EB 0F`          | 8-bit integer       | 15                      |
| `$0233`     | `$0A34` | `3A`             | Statement separator | `:`                     |
| `$0234`     | `$0A35` | `F3 04`          | Variable reference  | STR array slot 4 (`R$`) |
| `$0236`     | `$0A37` | `28`             | Character           | `"("`                   |
| `$0237`     | `$0A38` | `EF 00`          | Variable reference  | INT slot 0 (`I%`)       |
| `$0239`     | `$0A3A` | `29`             | Character           | `")"`                   |
| `$023A`     | `$0A3B` | `D0`             | Keyword             | `=`                     |
| `$023B`     | `$0A3C` | `EA`             | Keyword             | `MID$`                  |
| `$023C`     | `$0A3D` | `28`             | Character           | `"("`                   |
| `$023D`     | `$0A3E` | `F0 01`          | Variable reference  | STR slot 1 (`L$`)       |
| `$023F`     | `$0A40` | `2C`             | Character           | `","`                   |
| `$0240`     | `$0A41` | `EF 00`          | Variable reference  | INT slot 0 (`I%`)       |
| `$0242`     | `$0A43` | `CA`             | Keyword             | `*`                     |
| `$0243`     | `$0A44` | `EB 05`          | 8-bit integer       | 5                       |
| `$0245`     | `$0A46` | `C8`             | Keyword             | `+`                     |
| `$0246`     | `$0A47` | `EB 01`          | 8-bit integer       | 1                       |
| `$0248`     | `$0A49` | `2C`             | Character           | `","`                   |
| `$0249`     | `$0A4A` | `EB 82`          | 8-bit integer       | 130                     |
| `$024B`     | `$0A4C` | `29`             | Character           | `")"`                   |
| `$024C`     | `$0A4D` | `3A`             | Statement separator | `:`                     |
| `$024D`     | `$0A4E` | `82`             | Keyword             | `NEXT`                  |
| `$024E`     | `$0A4F` | `00`             | Line terminator     | `$00`                   |

### Line 160

| File offset | Address | Bytes                                                                                                                                          | Field               | Value                                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------------------------- | ------------------- | ----------------------------------------------------------- |
| `$024F`     | `$0A50` | `98 0A`                                                                                                                                        | Next line           | `$0A98`                                                     |
| `$0251`     | `$0A52` | `A0 00`                                                                                                                                        | Line number         | 160                                                         |
| `$0253`     | `$0A54` | `BA`                                                                                                                                           | Keyword             | `PRINT`                                                     |
| `$0254`     | `$0A55` | `F3 01`                                                                                                                                        | Variable reference  | STR array slot 1 (`F$`)                                     |
| `$0256`     | `$0A57` | `28`                                                                                                                                           | Character           | `"("`                                                       |
| `$0257`     | `$0A58` | `EB 07`                                                                                                                                        | 8-bit integer       | 7                                                           |
| `$0259`     | `$0A5A` | `29`                                                                                                                                           | Character           | `")"`                                                       |
| `$025A`     | `$0A5B` | `F3 00`                                                                                                                                        | Variable reference  | STR array slot 0 (`B$`)                                     |
| `$025C`     | `$0A5D` | `28`                                                                                                                                           | Character           | `"("`                                                       |
| `$025D`     | `$0A5E` | `EB 00`                                                                                                                                        | 8-bit integer       | 0                                                           |
| `$025F`     | `$0A60` | `29`                                                                                                                                           | Character           | `")"`                                                       |
| `$0260`     | `$0A61` | `F5 2D 50 72 65 73 73 20 61 20 6B 65 79 3A 20 74 68 65 20 63 6F 6C 6F 75 72 73 20 73 63 72 6F 6C 6C 20 77 69 74 68 20 74 68 65 20 74 65 78 74` | String literal      | 45 bytes, `"Press a key: the colours scroll with the text"` |
| `$028F`     | `$0A90` | `3B`                                                                                                                                           | Character           | `";"`                                                       |
| `$0290`     | `$0A91` | `3A`                                                                                                                                           | Statement separator | `:`                                                         |
| `$0291`     | `$0A92` | `BE`                                                                                                                                           | Keyword             | `GET`                                                       |
| `$0292`     | `$0A93` | `F0 05`                                                                                                                                        | Variable reference  | STR slot 5 (`A$`)                                           |
| `$0294`     | `$0A95` | `3A`                                                                                                                                           | Statement separator | `:`                                                         |
| `$0295`     | `$0A96` | `BA`                                                                                                                                           | Keyword             | `PRINT`                                                     |
| `$0296`     | `$0A97` | `00`                                                                                                                                           | Line terminator     | `$00`                                                       |

### Line 170

| File offset | Address | Bytes   | Field               | Value                   |
| ----------- | ------- | ------- | ------------------- | ----------------------- |
| `$0297`     | `$0A98` | `C2 0A` | Next line           | `$0AC2`                 |
| `$0299`     | `$0A9A` | `AA 00` | Line number         | 170                     |
| `$029B`     | `$0A9C` | `81`    | Keyword             | `FOR`                   |
| `$029C`     | `$0A9D` | `EF 00` | Variable reference  | INT slot 0 (`I%`)       |
| `$029E`     | `$0A9F` | `D0`    | Keyword             | `=`                     |
| `$029F`     | `$0AA0` | `EB 00` | 8-bit integer       | 0                       |
| `$02A1`     | `$0AA2` | `C1`    | Keyword             | `TO`                    |
| `$02A2`     | `$0AA3` | `EB 27` | 8-bit integer       | 39                      |
| `$02A4`     | `$0AA5` | `3A`    | Statement separator | `:`                     |
| `$02A5`     | `$0AA6` | `BA`    | Keyword             | `PRINT`                 |
| `$02A6`     | `$0AA7` | `F3 04` | Variable reference  | STR array slot 4 (`R$`) |
| `$02A8`     | `$0AA9` | `28`    | Character           | `"("`                   |
| `$02A9`     | `$0AAA` | `EF 00` | Variable reference  | INT slot 0 (`I%`)       |
| `$02AB`     | `$0AAC` | `C9`    | Keyword             | `-`                     |
| `$02AC`     | `$0AAD` | `D3`    | Keyword             | `INT`                   |
| `$02AD`     | `$0AAE` | `28`    | Character           | `"("`                   |
| `$02AE`     | `$0AAF` | `EF 00` | Variable reference  | INT slot 0 (`I%`)       |
| `$02B0`     | `$0AB1` | `CB`    | Keyword             | `/`                     |
| `$02B1`     | `$0AB2` | `EB 10` | 8-bit integer       | 16                      |
| `$02B3`     | `$0AB4` | `29`    | Character           | `")"`                   |
| `$02B4`     | `$0AB5` | `CA`    | Keyword             | `*`                     |
| `$02B5`     | `$0AB6` | `EB 10` | 8-bit integer       | 16                      |
| `$02B7`     | `$0AB8` | `29`    | Character           | `")"`                   |
| `$02B8`     | `$0AB9` | `F3 00` | Variable reference  | STR array slot 0 (`B$`) |
| `$02BA`     | `$0ABB` | `28`    | Character           | `"("`                   |
| `$02BB`     | `$0ABC` | `EB 00` | 8-bit integer       | 0                       |
| `$02BD`     | `$0ABE` | `29`    | Character           | `")"`                   |
| `$02BE`     | `$0ABF` | `3A`    | Statement separator | `:`                     |
| `$02BF`     | `$0AC0` | `82`    | Keyword             | `NEXT`                  |
| `$02C0`     | `$0AC1` | `00`    | Line terminator     | `$00`                   |

### Line 180

| File offset | Address | Bytes                                                               | Field              | Value                              |
| ----------- | ------- | ------------------------------------------------------------------- | ------------------ | ---------------------------------- |
| `$02C1`     | `$0AC2` | `E4 0A`                                                             | Next line          | `$0AE4`                            |
| `$02C3`     | `$0AC4` | `B4 00`                                                             | Line number        | 180                                |
| `$02C5`     | `$0AC6` | `BA`                                                                | Keyword            | `PRINT`                            |
| `$02C6`     | `$0AC7` | `F3 01`                                                             | Variable reference | STR array slot 1 (`F$`)            |
| `$02C8`     | `$0AC9` | `28`                                                                | Character          | `"("`                              |
| `$02C9`     | `$0ACA` | `EB 0A`                                                             | 8-bit integer      | 10                                 |
| `$02CB`     | `$0ACC` | `29`                                                                | Character          | `")"`                              |
| `$02CC`     | `$0ACD` | `F5 14 41 20 70 65 6E 20 70 65 72 20 63 68 61 72 61 63 74 65 72 3A` | String literal     | 20 bytes, `"A pen per character:"` |
| `$02E2`     | `$0AE3` | `00`                                                                | Line terminator    | `$00`                              |

### Line 190

| File offset | Address | Bytes                                                                                                                                                                                          | Field               | Value                                                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------- | --------------------------------------------------------------------------- |
| `$02E3`     | `$0AE4` | `60 0B`                                                                                                                                                                                        | Next line           | `$0B60`                                                                     |
| `$02E5`     | `$0AE6` | `BE 00`                                                                                                                                                                                        | Line number         | 190                                                                         |
| `$02E7`     | `$0AE8` | `F0 00`                                                                                                                                                                                        | Variable reference  | STR slot 0 (`T$`)                                                           |
| `$02E9`     | `$0AEA` | `D0`                                                                                                                                                                                           | Keyword             | `=`                                                                         |
| `$02EA`     | `$0AEB` | `F5 3D 53 69 78 74 65 65 6E 20 70 65 6E 73 2C 20 61 6E 79 20 63 68 61 72 61 63 74 65 72 2C 20 61 6E 79 20 63 65 6C 6C 2C 20 69 6E 20 38 30 20 63 6F 6C 75 6D 6E 73 20 61 73 20 69 6E 20 34 30` | String literal      | 61 bytes, `"Sixteen pens, any character, any cell, in 80 columns as in 40"` |
| `$0329`     | `$0B2A` | `3A`                                                                                                                                                                                           | Statement separator | `:`                                                                         |
| `$032A`     | `$0B2B` | `81`                                                                                                                                                                                           | Keyword             | `FOR`                                                                       |
| `$032B`     | `$0B2C` | `EF 00`                                                                                                                                                                                        | Variable reference  | INT slot 0 (`I%`)                                                           |
| `$032D`     | `$0B2E` | `D0`                                                                                                                                                                                           | Keyword             | `=`                                                                         |
| `$032E`     | `$0B2F` | `EB 01`                                                                                                                                                                                        | 8-bit integer       | 1                                                                           |
| `$0330`     | `$0B31` | `C1`                                                                                                                                                                                           | Keyword             | `TO`                                                                        |
| `$0331`     | `$0B32` | `E3`                                                                                                                                                                                           | Keyword             | `LEN`                                                                       |
| `$0332`     | `$0B33` | `28`                                                                                                                                                                                           | Character           | `"("`                                                                       |
| `$0333`     | `$0B34` | `F0 00`                                                                                                                                                                                        | Variable reference  | STR slot 0 (`T$`)                                                           |
| `$0335`     | `$0B36` | `29`                                                                                                                                                                                           | Character           | `")"`                                                                       |
| `$0336`     | `$0B37` | `3A`                                                                                                                                                                                           | Statement separator | `:`                                                                         |
| `$0337`     | `$0B38` | `BA`                                                                                                                                                                                           | Keyword             | `PRINT`                                                                     |
| `$0338`     | `$0B39` | `F3 01`                                                                                                                                                                                        | Variable reference  | STR array slot 1 (`F$`)                                                     |
| `$033A`     | `$0B3B` | `28`                                                                                                                                                                                           | Character           | `"("`                                                                       |
| `$033B`     | `$0B3C` | `F2 00`                                                                                                                                                                                        | Variable reference  | INT array slot 0 (`R%`)                                                     |
| `$033D`     | `$0B3E` | `28`                                                                                                                                                                                           | Character           | `"("`                                                                       |
| `$033E`     | `$0B3F` | `EF 00`                                                                                                                                                                                        | Variable reference  | INT slot 0 (`I%`)                                                           |
| `$0340`     | `$0B41` | `C9`                                                                                                                                                                                           | Keyword             | `-`                                                                         |
| `$0341`     | `$0B42` | `D3`                                                                                                                                                                                           | Keyword             | `INT`                                                                       |
| `$0342`     | `$0B43` | `28`                                                                                                                                                                                           | Character           | `"("`                                                                       |
| `$0343`     | `$0B44` | `EF 00`                                                                                                                                                                                        | Variable reference  | INT slot 0 (`I%`)                                                           |
| `$0345`     | `$0B46` | `CB`                                                                                                                                                                                           | Keyword             | `/`                                                                         |
| `$0346`     | `$0B47` | `EB 08`                                                                                                                                                                                        | 8-bit integer       | 8                                                                           |
| `$0348`     | `$0B49` | `29`                                                                                                                                                                                           | Character           | `")"`                                                                       |
| `$0349`     | `$0B4A` | `CA`                                                                                                                                                                                           | Keyword             | `*`                                                                         |
| `$034A`     | `$0B4B` | `EB 08`                                                                                                                                                                                        | 8-bit integer       | 8                                                                           |
| `$034C`     | `$0B4D` | `29`                                                                                                                                                                                           | Character           | `")"`                                                                       |
| `$034D`     | `$0B4E` | `29`                                                                                                                                                                                           | Character           | `")"`                                                                       |
| `$034E`     | `$0B4F` | `EA`                                                                                                                                                                                           | Keyword             | `MID$`                                                                      |
| `$034F`     | `$0B50` | `28`                                                                                                                                                                                           | Character           | `"("`                                                                       |
| `$0350`     | `$0B51` | `F0 00`                                                                                                                                                                                        | Variable reference  | STR slot 0 (`T$`)                                                           |
| `$0352`     | `$0B53` | `2C`                                                                                                                                                                                           | Character           | `","`                                                                       |
| `$0353`     | `$0B54` | `EF 00`                                                                                                                                                                                        | Variable reference  | INT slot 0 (`I%`)                                                           |
| `$0355`     | `$0B56` | `2C`                                                                                                                                                                                           | Character           | `","`                                                                       |
| `$0356`     | `$0B57` | `EB 01`                                                                                                                                                                                        | 8-bit integer       | 1                                                                           |
| `$0358`     | `$0B59` | `29`                                                                                                                                                                                           | Character           | `")"`                                                                       |
| `$0359`     | `$0B5A` | `3B`                                                                                                                                                                                           | Character           | `";"`                                                                       |
| `$035A`     | `$0B5B` | `3A`                                                                                                                                                                                           | Statement separator | `:`                                                                         |
| `$035B`     | `$0B5C` | `82`                                                                                                                                                                                           | Keyword             | `NEXT`                                                                      |
| `$035C`     | `$0B5D` | `3A`                                                                                                                                                                                           | Statement separator | `:`                                                                         |
| `$035D`     | `$0B5E` | `BA`                                                                                                                                                                                           | Keyword             | `PRINT`                                                                     |
| `$035E`     | `$0B5F` | `00`                                                                                                                                                                                           | Line terminator     | `$00`                                                                       |

### Line 200

| File offset | Address | Bytes                                                                                                                                          | Field               | Value                                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------------------------- | ------------------- | ----------------------------------------------------------- |
| `$035F`     | `$0B60` | `9D 0B`                                                                                                                                        | Next line           | `$0B9D`                                                     |
| `$0361`     | `$0B62` | `C8 00`                                                                                                                                        | Line number         | 200                                                         |
| `$0363`     | `$0B64` | `BA`                                                                                                                                           | Keyword             | `PRINT`                                                     |
| `$0364`     | `$0B65` | `3A`                                                                                                                                           | Statement separator | `:`                                                         |
| `$0365`     | `$0B66` | `BA`                                                                                                                                           | Keyword             | `PRINT`                                                     |
| `$0366`     | `$0B67` | `F3 01`                                                                                                                                        | Variable reference  | STR array slot 1 (`F$`)                                     |
| `$0368`     | `$0B69` | `28`                                                                                                                                           | Character           | `"("`                                                       |
| `$0369`     | `$0B6A` | `EB 0A`                                                                                                                                        | 8-bit integer       | 10                                                          |
| `$036B`     | `$0B6C` | `29`                                                                                                                                           | Character           | `")"`                                                       |
| `$036C`     | `$0B6D` | `F5 2D 41 20 62 61 63 6B 67 72 6F 75 6E 64 20 70 65 72 20 63 65 6C 6C 2C 20 69 6E 76 65 72 73 65 20 73 77 61 70 70 69 6E 67 20 74 68 65 6D 3A` | String literal      | 45 bytes, `"A background per cell, inverse swapping them:"` |
| `$039B`     | `$0B9C` | `00`                                                                                                                                           | Line terminator     | `$00`                                                       |

### Line 210

| File offset | Address | Bytes                     | Field              | Value                   |
| ----------- | ------- | ------------------------- | ------------------ | ----------------------- |
| `$039C`     | `$0B9D` | `1A 0C`                   | Next line          | `$0C1A`                 |
| `$039E`     | `$0B9F` | `D2 00`                   | Line number        | 210                     |
| `$03A0`     | `$0BA1` | `BA`                      | Keyword            | `PRINT`                 |
| `$03A1`     | `$0BA2` | `F3 01`                   | Variable reference | STR array slot 1 (`F$`) |
| `$03A3`     | `$0BA4` | `28`                      | Character          | `"("`                   |
| `$03A4`     | `$0BA5` | `EB 0F`                   | 8-bit integer      | 15                      |
| `$03A6`     | `$0BA7` | `29`                      | Character          | `")"`                   |
| `$03A7`     | `$0BA8` | `F3 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$03A9`     | `$0BAA` | `28`                      | Character          | `"("`                   |
| `$03AA`     | `$0BAB` | `EB 04`                   | 8-bit integer      | 4                       |
| `$03AC`     | `$0BAD` | `29`                      | Character          | `")"`                   |
| `$03AD`     | `$0BAE` | `F5 06 20 50 41 53 53 20` | String literal     | 6 bytes, `" PASS "`     |
| `$03B5`     | `$0BB6` | `F3 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$03B7`     | `$0BB8` | `28`                      | Character          | `"("`                   |
| `$03B8`     | `$0BB9` | `EB 00`                   | 8-bit integer      | 0                       |
| `$03BA`     | `$0BBB` | `29`                      | Character          | `")"`                   |
| `$03BB`     | `$0BBC` | `F5 01 20`                | String literal     | 1 bytes, `" "`          |
| `$03BE`     | `$0BBF` | `F3 01`                   | Variable reference | STR array slot 1 (`F$`) |
| `$03C0`     | `$0BC1` | `28`                      | Character          | `"("`                   |
| `$03C1`     | `$0BC2` | `EB 00`                   | 8-bit integer      | 0                       |
| `$03C3`     | `$0BC4` | `29`                      | Character          | `")"`                   |
| `$03C4`     | `$0BC5` | `F3 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$03C6`     | `$0BC7` | `28`                      | Character          | `"("`                   |
| `$03C7`     | `$0BC8` | `EB 0D`                   | 8-bit integer      | 13                      |
| `$03C9`     | `$0BCA` | `29`                      | Character          | `")"`                   |
| `$03CA`     | `$0BCB` | `F5 06 20 57 41 52 4E 20` | String literal     | 6 bytes, `" WARN "`     |
| `$03D2`     | `$0BD3` | `F3 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$03D4`     | `$0BD5` | `28`                      | Character          | `"("`                   |
| `$03D5`     | `$0BD6` | `EB 00`                   | 8-bit integer      | 0                       |
| `$03D7`     | `$0BD8` | `29`                      | Character          | `")"`                   |
| `$03D8`     | `$0BD9` | `F5 01 20`                | String literal     | 1 bytes, `" "`          |
| `$03DB`     | `$0BDC` | `F3 01`                   | Variable reference | STR array slot 1 (`F$`) |
| `$03DD`     | `$0BDE` | `28`                      | Character          | `"("`                   |
| `$03DE`     | `$0BDF` | `EB 0F`                   | 8-bit integer      | 15                      |
| `$03E0`     | `$0BE1` | `29`                      | Character          | `")"`                   |
| `$03E1`     | `$0BE2` | `F3 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$03E3`     | `$0BE4` | `28`                      | Character          | `"("`                   |
| `$03E4`     | `$0BE5` | `EB 01`                   | 8-bit integer      | 1                       |
| `$03E6`     | `$0BE7` | `29`                      | Character          | `")"`                   |
| `$03E7`     | `$0BE8` | `F5 06 20 46 41 49 4C 20` | String literal     | 6 bytes, `" FAIL "`     |
| `$03EF`     | `$0BF0` | `F3 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$03F1`     | `$0BF2` | `28`                      | Character          | `"("`                   |
| `$03F2`     | `$0BF3` | `EB 00`                   | 8-bit integer      | 0                       |
| `$03F4`     | `$0BF5` | `29`                      | Character          | `")"`                   |
| `$03F5`     | `$0BF6` | `F5 01 20`                | String literal     | 1 bytes, `" "`          |
| `$03F8`     | `$0BF9` | `F3 01`                   | Variable reference | STR array slot 1 (`F$`) |
| `$03FA`     | `$0BFB` | `28`                      | Character          | `"("`                   |
| `$03FB`     | `$0BFC` | `EB 0F`                   | 8-bit integer      | 15                      |
| `$03FD`     | `$0BFE` | `29`                      | Character          | `")"`                   |
| `$03FE`     | `$0BFF` | `F3 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$0400`     | `$0C01` | `28`                      | Character          | `"("`                   |
| `$0401`     | `$0C02` | `EB 06`                   | 8-bit integer      | 6                       |
| `$0403`     | `$0C04` | `29`                      | Character          | `")"`                   |
| `$0404`     | `$0C05` | `F5 06 20 49 4E 46 4F 20` | String literal     | 6 bytes, `" INFO "`     |
| `$040C`     | `$0C0D` | `F3 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$040E`     | `$0C0F` | `28`                      | Character          | `"("`                   |
| `$040F`     | `$0C10` | `EB 00`                   | 8-bit integer      | 0                       |
| `$0411`     | `$0C12` | `29`                      | Character          | `")"`                   |
| `$0412`     | `$0C13` | `F5 03 20 20 20`          | String literal     | 3 bytes, `"   "`        |
| `$0417`     | `$0C18` | `3B`                      | Character          | `";"`                   |
| `$0418`     | `$0C19` | `00`                      | Line terminator    | `$00`                   |

### Line 220

| File offset | Address | Bytes                              | Field               | Value                   |
| ----------- | ------- | ---------------------------------- | ------------------- | ----------------------- |
| `$0419`     | `$0C1A` | `57 0C`                            | Next line           | `$0C57`                 |
| `$041B`     | `$0C1C` | `DC 00`                            | Line number         | 220                     |
| `$041D`     | `$0C1E` | `BA`                               | Keyword             | `PRINT`                 |
| `$041E`     | `$0C1F` | `F3 01`                            | Variable reference  | STR array slot 1 (`F$`) |
| `$0420`     | `$0C21` | `28`                               | Character           | `"("`                   |
| `$0421`     | `$0C22` | `EB 0D`                            | 8-bit integer       | 13                      |
| `$0423`     | `$0C24` | `29`                               | Character           | `")"`                   |
| `$0424`     | `$0C25` | `F3 00`                            | Variable reference  | STR array slot 0 (`B$`) |
| `$0426`     | `$0C27` | `28`                               | Character           | `"("`                   |
| `$0427`     | `$0C28` | `EB 02`                            | 8-bit integer       | 2                       |
| `$0429`     | `$0C2A` | `29`                               | Character           | `")"`                   |
| `$042A`     | `$0C2B` | `F5 08 20 6E 6F 72 6D 61 6C 20`    | String literal      | 8 bytes, `" normal "`   |
| `$0434`     | `$0C35` | `3B`                               | Character           | `";"`                   |
| `$0435`     | `$0C36` | `3A`                               | Statement separator | `:`                     |
| `$0436`     | `$0C37` | `9E`                               | Keyword             | `INVERSE`               |
| `$0437`     | `$0C38` | `3A`                               | Statement separator | `:`                     |
| `$0438`     | `$0C39` | `BA`                               | Keyword             | `PRINT`                 |
| `$0439`     | `$0C3A` | `F5 09 20 69 6E 76 65 72 73 65 20` | String literal      | 9 bytes, `" inverse "`  |
| `$0444`     | `$0C45` | `3B`                               | Character           | `";"`                   |
| `$0445`     | `$0C46` | `3A`                               | Statement separator | `:`                     |
| `$0446`     | `$0C47` | `9D`                               | Keyword             | `NORMAL`                |
| `$0447`     | `$0C48` | `3A`                               | Statement separator | `:`                     |
| `$0448`     | `$0C49` | `BA`                               | Keyword             | `PRINT`                 |
| `$0449`     | `$0C4A` | `F3 01`                            | Variable reference  | STR array slot 1 (`F$`) |
| `$044B`     | `$0C4C` | `28`                               | Character           | `"("`                   |
| `$044C`     | `$0C4D` | `EB 0F`                            | 8-bit integer       | 15                      |
| `$044E`     | `$0C4F` | `29`                               | Character           | `")"`                   |
| `$044F`     | `$0C50` | `F3 00`                            | Variable reference  | STR array slot 0 (`B$`) |
| `$0451`     | `$0C52` | `28`                               | Character           | `"("`                   |
| `$0452`     | `$0C53` | `EB 00`                            | 8-bit integer       | 0                       |
| `$0454`     | `$0C55` | `29`                               | Character           | `")"`                   |
| `$0455`     | `$0C56` | `00`                               | Line terminator     | `$00`                   |

### Line 230

| File offset | Address | Bytes                                                                                                            | Field               | Value                                             |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | ------------------- | ------------------------------------------------- |
| `$0456`     | `$0C57` | `9D 0C`                                                                                                          | Next line           | `$0C9D`                                           |
| `$0458`     | `$0C59` | `E6 00`                                                                                                          | Line number         | 230                                               |
| `$045A`     | `$0C5B` | `BA`                                                                                                             | Keyword             | `PRINT`                                           |
| `$045B`     | `$0C5C` | `3A`                                                                                                             | Statement separator | `:`                                               |
| `$045C`     | `$0C5D` | `BA`                                                                                                             | Keyword             | `PRINT`                                           |
| `$045D`     | `$0C5E` | `F3 01`                                                                                                          | Variable reference  | STR array slot 1 (`F$`)                           |
| `$045F`     | `$0C60` | `28`                                                                                                             | Character           | `"("`                                             |
| `$0460`     | `$0C61` | `EB 0C`                                                                                                          | 8-bit integer       | 12                                                |
| `$0462`     | `$0C63` | `29`                                                                                                             | Character           | `")"`                                             |
| `$0463`     | `$0C64` | `F5 23 54 68 65 20 63 6F 6E 73 6F 6C 65 20 73 74 61 79 73 20 6F 6E 3A 20 50 52 49 4E 54 20 43 48 52 24 28 36 29` | String literal      | 35 bytes, `"The console stays on: PRINT CHR$(6)"` |
| `$0488`     | `$0C89` | `E7`                                                                                                             | Keyword             | `CHR$`                                            |
| `$0489`     | `$0C8A` | `28`                                                                                                             | Character           | `"("`                                             |
| `$048A`     | `$0C8B` | `EB 22`                                                                                                          | 8-bit integer       | 34                                                |
| `$048C`     | `$0C8D` | `29`                                                                                                             | Character           | `")"`                                             |
| `$048D`     | `$0C8E` | `F5 01 44`                                                                                                       | String literal      | 1 bytes, `"D"`                                    |
| `$0490`     | `$0C91` | `E7`                                                                                                             | Keyword             | `CHR$`                                            |
| `$0491`     | `$0C92` | `28`                                                                                                             | Character           | `"("`                                             |
| `$0492`     | `$0C93` | `EB 22`                                                                                                          | 8-bit integer       | 34                                                |
| `$0494`     | `$0C95` | `29`                                                                                                             | Character           | `")"`                                             |
| `$0495`     | `$0C96` | `F3 01`                                                                                                          | Variable reference  | STR array slot 1 (`F$`)                           |
| `$0497`     | `$0C98` | `28`                                                                                                             | Character           | `"("`                                             |
| `$0498`     | `$0C99` | `EB 0F`                                                                                                          | 8-bit integer       | 15                                                |
| `$049A`     | `$0C9B` | `29`                                                                                                             | Character           | `")"`                                             |
| `$049B`     | `$0C9C` | `00`                                                                                                             | Line terminator     | `$00`                                             |

### Line 240

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$049C`     | `$0C9D` | `A3 0C` | Next line       | `$0CA3` |
| `$049E`     | `$0C9F` | `F0 00` | Line number     | 240     |
| `$04A0`     | `$0CA1` | `80`    | Keyword         | `END`   |
| `$04A1`     | `$0CA2` | `00`    | Line terminator | `$00`   |

### Line 1000

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$04A2`     | `$0CA3` | `A8 0C` | Next line       | `$0CA8` |
| `$04A4`     | `$0CA5` | `E8 03` | Line number     | 1000    |
| `$04A6`     | `$0CA7` | `00`    | Line terminator | `$00`   |

### Line 1010

| File offset | Address | Bytes      | Field               | Value              |
| ----------- | ------- | ---------- | ------------------- | ------------------ |
| `$04A7`     | `$0CA8` | `FD 0C`    | Next line           | `$0CFD`            |
| `$04A9`     | `$0CAA` | `F2 03`    | Line number         | 1010               |
| `$04AB`     | `$0CAC` | `B9`       | Keyword             | `POKE`             |
| `$04AC`     | `$0CAD` | `EC 06 C0` | 16-bit integer      | 49158              |
| `$04AF`     | `$0CB0` | `2C`       | Character           | `","`              |
| `$04B0`     | `$0CB1` | `EB 00`    | 8-bit integer       | 0                  |
| `$04B2`     | `$0CB3` | `3A`       | Statement separator | `:`                |
| `$04B3`     | `$0CB4` | `EF 04`    | Variable reference  | INT slot 4 (`SL%`) |
| `$04B5`     | `$0CB6` | `D0`       | Keyword             | `=`                |
| `$04B6`     | `$0CB7` | `EB 00`    | 8-bit integer       | 0                  |
| `$04B8`     | `$0CB9` | `3A`       | Statement separator | `:`                |
| `$04B9`     | `$0CBA` | `81`       | Keyword             | `FOR`              |
| `$04BA`     | `$0CBB` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)  |
| `$04BC`     | `$0CBD` | `D0`       | Keyword             | `=`                |
| `$04BD`     | `$0CBE` | `EB 01`    | 8-bit integer       | 1                  |
| `$04BF`     | `$0CC0` | `C1`       | Keyword             | `TO`               |
| `$04C0`     | `$0CC1` | `EB 07`    | 8-bit integer       | 7                  |
| `$04C2`     | `$0CC3` | `3A`       | Statement separator | `:`                |
| `$04C3`     | `$0CC4` | `EE 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$04C5`     | `$0CC6` | `D0`       | Keyword             | `=`                |
| `$04C6`     | `$0CC7` | `EC 00 C0` | 16-bit integer      | 49152              |
| `$04C9`     | `$0CCA` | `C8`       | Keyword             | `+`                |
| `$04CA`     | `$0CCB` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)  |
| `$04CC`     | `$0CCD` | `CA`       | Keyword             | `*`                |
| `$04CD`     | `$0CCE` | `EC 00 01` | 16-bit integer      | 256                |
| `$04D0`     | `$0CD1` | `3A`       | Statement separator | `:`                |
| `$04D1`     | `$0CD2` | `AD`       | Keyword             | `IF`               |
| `$04D2`     | `$0CD3` | `E2`       | Keyword             | `PEEK`             |
| `$04D3`     | `$0CD4` | `28`       | Character           | `"("`              |
| `$04D4`     | `$0CD5` | `EE 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$04D6`     | `$0CD7` | `C8`       | Keyword             | `+`                |
| `$04D7`     | `$0CD8` | `EB F0`    | 8-bit integer       | 240                |
| `$04D9`     | `$0CDA` | `29`       | Character           | `")"`              |
| `$04DA`     | `$0CDB` | `D0`       | Keyword             | `=`                |
| `$04DB`     | `$0CDC` | `EB 56`    | 8-bit integer       | 86                 |
| `$04DD`     | `$0CDE` | `CD`       | Keyword             | `AND`              |
| `$04DE`     | `$0CDF` | `E2`       | Keyword             | `PEEK`             |
| `$04DF`     | `$0CE0` | `28`       | Character           | `"("`              |
| `$04E0`     | `$0CE1` | `EE 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$04E2`     | `$0CE3` | `C8`       | Keyword             | `+`                |
| `$04E3`     | `$0CE4` | `EB F1`    | 8-bit integer       | 241                |
| `$04E5`     | `$0CE6` | `29`       | Character           | `")"`              |
| `$04E6`     | `$0CE7` | `D0`       | Keyword             | `=`                |
| `$04E7`     | `$0CE8` | `EB 43`    | 8-bit integer       | 67                 |
| `$04E9`     | `$0CEA` | `CD`       | Keyword             | `AND`              |
| `$04EA`     | `$0CEB` | `E2`       | Keyword             | `PEEK`             |
| `$04EB`     | `$0CEC` | `28`       | Character           | `"("`              |
| `$04EC`     | `$0CED` | `EE 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$04EE`     | `$0CEF` | `C8`       | Keyword             | `+`                |
| `$04EF`     | `$0CF0` | `EB F2`    | 8-bit integer       | 242                |
| `$04F1`     | `$0CF2` | `29`       | Character           | `")"`              |
| `$04F2`     | `$0CF3` | `CF`       | Keyword             | `>`                |
| `$04F3`     | `$0CF4` | `EB 03`    | 8-bit integer       | 3                  |
| `$04F5`     | `$0CF6` | `C4`       | Keyword             | `THEN`             |
| `$04F6`     | `$0CF7` | `EF 04`    | Variable reference  | INT slot 4 (`SL%`) |
| `$04F8`     | `$0CF9` | `D0`       | Keyword             | `=`                |
| `$04F9`     | `$0CFA` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)  |
| `$04FB`     | `$0CFC` | `00`       | Line terminator     | `$00`              |

### Line 1020

| File offset | Address | Bytes   | Field               | Value              |
| ----------- | ------- | ------- | ------------------- | ------------------ |
| `$04FC`     | `$0CFD` | `09 0D` | Next line           | `$0D09`            |
| `$04FE`     | `$0CFF` | `FC 03` | Line number         | 1020               |
| `$0500`     | `$0D01` | `82`    | Keyword             | `NEXT`             |
| `$0501`     | `$0D02` | `3A`    | Statement separator | `:`                |
| `$0502`     | `$0D03` | `AD`    | Keyword             | `IF`               |
| `$0503`     | `$0D04` | `EF 04` | Variable reference  | INT slot 4 (`SL%`) |
| `$0505`     | `$0D06` | `C4`    | Keyword             | `THEN`             |
| `$0506`     | `$0D07` | `B1`    | Keyword             | `RETURN`           |
| `$0507`     | `$0D08` | `00`    | Line terminator     | `$00`              |

### Line 1030

| File offset | Address | Bytes                                                                                                                                       | Field               | Value                                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------- | ------------------- | ---------------------------------------------------------- |
| `$0508`     | `$0D09` | `3F 0D`                                                                                                                                     | Next line           | `$0D3F`                                                    |
| `$050A`     | `$0D0B` | `06 04`                                                                                                                                     | Line number         | 1030                                                       |
| `$050C`     | `$0D0D` | `BA`                                                                                                                                        | Keyword             | `PRINT`                                                    |
| `$050D`     | `$0D0E` | `F5 2C 4E 4F 20 56 49 44 45 4F 20 43 41 52 44 20 28 56 45 52 53 49 4F 4E 20 34 20 4F 52 20 4C 41 54 45 52 29 20 49 4E 20 41 20 53 4C 4F 54` | String literal      | 44 bytes, `"NO VIDEO CARD (VERSION 4 OR LATER) IN A SLOT"` |
| `$053B`     | `$0D3C` | `3A`                                                                                                                                        | Statement separator | `:`                                                        |
| `$053C`     | `$0D3D` | `80`                                                                                                                                        | Keyword             | `END`                                                      |
| `$053D`     | `$0D3E` | `00`                                                                                                                                        | Line terminator     | `$00`                                                      |

### Line 1100

| File offset | Address | Bytes               | Field               | Value              |
| ----------- | ------- | ------------------- | ------------------- | ------------------ |
| `$053E`     | `$0D3F` | `61 0D`             | Next line           | `$0D61`            |
| `$0540`     | `$0D41` | `4C 04`             | Line number         | 1100               |
| `$0542`     | `$0D43` | `BA`                | Keyword             | `PRINT`            |
| `$0543`     | `$0D44` | `E7`                | Keyword             | `CHR$`             |
| `$0544`     | `$0D45` | `28`                | Character           | `"("`              |
| `$0545`     | `$0D46` | `EB 04`             | 8-bit integer       | 4                  |
| `$0547`     | `$0D48` | `29`                | Character           | `")"`              |
| `$0548`     | `$0D49` | `F5 04 50 52 23 33` | String literal      | 4 bytes, `"PR#3"`  |
| `$054E`     | `$0D4F` | `3A`                | Statement separator | `:`                |
| `$054F`     | `$0D50` | `BA`                | Keyword             | `PRINT`            |
| `$0550`     | `$0D51` | `3A`                | Statement separator | `:`                |
| `$0551`     | `$0D52` | `BA`                | Keyword             | `PRINT`            |
| `$0552`     | `$0D53` | `E7`                | Keyword             | `CHR$`             |
| `$0553`     | `$0D54` | `28`                | Character           | `"("`              |
| `$0554`     | `$0D55` | `EB 04`             | 8-bit integer       | 4                  |
| `$0556`     | `$0D57` | `29`                | Character           | `")"`              |
| `$0557`     | `$0D58` | `F5 03 50 52 23`    | String literal      | 3 bytes, `"PR#"`   |
| `$055C`     | `$0D5D` | `EF 04`             | Variable reference  | INT slot 4 (`SL%`) |
| `$055E`     | `$0D5F` | `3A`                | Statement separator | `:`                |
| `$055F`     | `$0D60` | `00`                | Line terminator     | `$00`              |

### Line 1130

| File offset | Address | Bytes                                                   | Field               | Value                          |
| ----------- | ------- | ------------------------------------------------------- | ------------------- | ------------------------------ |
| `$0560`     | `$0D61` | `AD 0D`                                                 | Next line           | `$0DAD`                        |
| `$0562`     | `$0D63` | `6A 04`                                                 | Line number         | 1130                           |
| `$0564`     | `$0D65` | `F0 04`                                                 | Variable reference  | STR slot 4 (`H$`)              |
| `$0566`     | `$0D67` | `D0`                                                    | Keyword             | `=`                            |
| `$0567`     | `$0D68` | `F5 10 30 31 32 33 34 35 36 37 38 39 41 42 43 44 45 46` | String literal      | 16 bytes, `"0123456789ABCDEF"` |
| `$0579`     | `$0D7A` | `3A`                                                    | Statement separator | `:`                            |
| `$057A`     | `$0D7B` | `86`                                                    | Keyword             | `DIM`                          |
| `$057B`     | `$0D7C` | `F3 01`                                                 | Variable reference  | STR array slot 1 (`F$`)        |
| `$057D`     | `$0D7E` | `28`                                                    | Character           | `"("`                          |
| `$057E`     | `$0D7F` | `EB 0F`                                                 | 8-bit integer       | 15                             |
| `$0580`     | `$0D81` | `29`                                                    | Character           | `")"`                          |
| `$0581`     | `$0D82` | `2C`                                                    | Character           | `","`                          |
| `$0582`     | `$0D83` | `F3 00`                                                 | Variable reference  | STR array slot 0 (`B$`)        |
| `$0584`     | `$0D85` | `28`                                                    | Character           | `"("`                          |
| `$0585`     | `$0D86` | `EB 0F`                                                 | 8-bit integer       | 15                             |
| `$0587`     | `$0D88` | `29`                                                    | Character           | `")"`                          |
| `$0588`     | `$0D89` | `2C`                                                    | Character           | `","`                          |
| `$0589`     | `$0D8A` | `F3 05`                                                 | Variable reference  | STR array slot 5 (`N$`)        |
| `$058B`     | `$0D8C` | `28`                                                    | Character           | `"("`                          |
| `$058C`     | `$0D8D` | `EB 0F`                                                 | 8-bit integer       | 15                             |
| `$058E`     | `$0D8F` | `29`                                                    | Character           | `")"`                          |
| `$058F`     | `$0D90` | `2C`                                                    | Character           | `","`                          |
| `$0590`     | `$0D91` | `F2 00`                                                 | Variable reference  | INT array slot 0 (`R%`)        |
| `$0592`     | `$0D93` | `28`                                                    | Character           | `"("`                          |
| `$0593`     | `$0D94` | `EB 07`                                                 | 8-bit integer       | 7                              |
| `$0595`     | `$0D96` | `29`                                                    | Character           | `")"`                          |
| `$0596`     | `$0D97` | `2C`                                                    | Character           | `","`                          |
| `$0597`     | `$0D98` | `F3 02`                                                 | Variable reference  | STR array slot 2 (`D$`)        |
| `$0599`     | `$0D9A` | `28`                                                    | Character           | `"("`                          |
| `$059A`     | `$0D9B` | `EB 0F`                                                 | 8-bit integer       | 15                             |
| `$059C`     | `$0D9D` | `29`                                                    | Character           | `")"`                          |
| `$059D`     | `$0D9E` | `2C`                                                    | Character           | `","`                          |
| `$059E`     | `$0D9F` | `F3 03`                                                 | Variable reference  | STR array slot 3 (`E$`)        |
| `$05A0`     | `$0DA1` | `28`                                                    | Character           | `"("`                          |
| `$05A1`     | `$0DA2` | `EB 0F`                                                 | 8-bit integer       | 15                             |
| `$05A3`     | `$0DA4` | `29`                                                    | Character           | `")"`                          |
| `$05A4`     | `$0DA5` | `2C`                                                    | Character           | `","`                          |
| `$05A5`     | `$0DA6` | `F3 04`                                                 | Variable reference  | STR array slot 4 (`R$`)        |
| `$05A7`     | `$0DA8` | `28`                                                    | Character           | `"("`                          |
| `$05A8`     | `$0DA9` | `EB 0F`                                                 | 8-bit integer       | 15                             |
| `$05AA`     | `$0DAB` | `29`                                                    | Character           | `")"`                          |
| `$05AB`     | `$0DAC` | `00`                                                    | Line terminator     | `$00`                          |

### Line 1140

| File offset | Address | Bytes      | Field               | Value                   |
| ----------- | ------- | ---------- | ------------------- | ----------------------- |
| `$05AC`     | `$0DAD` | `15 0E`    | Next line           | `$0E15`                 |
| `$05AE`     | `$0DAF` | `74 04`    | Line number         | 1140                    |
| `$05B0`     | `$0DB1` | `81`       | Keyword             | `FOR`                   |
| `$05B1`     | `$0DB2` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$05B3`     | `$0DB4` | `D0`       | Keyword             | `=`                     |
| `$05B4`     | `$0DB5` | `EB 00`    | 8-bit integer       | 0                       |
| `$05B6`     | `$0DB7` | `C1`       | Keyword             | `TO`                    |
| `$05B7`     | `$0DB8` | `EB 0F`    | 8-bit integer       | 15                      |
| `$05B9`     | `$0DBA` | `3A`       | Statement separator | `:`                     |
| `$05BA`     | `$0DBB` | `F3 02`    | Variable reference  | STR array slot 2 (`D$`) |
| `$05BC`     | `$0DBD` | `28`       | Character           | `"("`                   |
| `$05BD`     | `$0DBE` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$05BF`     | `$0DC0` | `29`       | Character           | `")"`                   |
| `$05C0`     | `$0DC1` | `D0`       | Keyword             | `=`                     |
| `$05C1`     | `$0DC2` | `EA`       | Keyword             | `MID$`                  |
| `$05C2`     | `$0DC3` | `28`       | Character           | `"("`                   |
| `$05C3`     | `$0DC4` | `F0 04`    | Variable reference  | STR slot 4 (`H$`)       |
| `$05C5`     | `$0DC6` | `2C`       | Character           | `","`                   |
| `$05C6`     | `$0DC7` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$05C8`     | `$0DC9` | `C8`       | Keyword             | `+`                     |
| `$05C9`     | `$0DCA` | `EB 01`    | 8-bit integer       | 1                       |
| `$05CB`     | `$0DCC` | `2C`       | Character           | `","`                   |
| `$05CC`     | `$0DCD` | `EB 01`    | 8-bit integer       | 1                       |
| `$05CE`     | `$0DCF` | `29`       | Character           | `")"`                   |
| `$05CF`     | `$0DD0` | `3A`       | Statement separator | `:`                     |
| `$05D0`     | `$0DD1` | `F3 03`    | Variable reference  | STR array slot 3 (`E$`) |
| `$05D2`     | `$0DD3` | `28`       | Character           | `"("`                   |
| `$05D3`     | `$0DD4` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$05D5`     | `$0DD6` | `29`       | Character           | `")"`                   |
| `$05D6`     | `$0DD7` | `D0`       | Keyword             | `=`                     |
| `$05D7`     | `$0DD8` | `F5 01 20` | String literal      | 1 bytes, `" "`          |
| `$05DA`     | `$0DDB` | `C8`       | Keyword             | `+`                     |
| `$05DB`     | `$0DDC` | `F3 02`    | Variable reference  | STR array slot 2 (`D$`) |
| `$05DD`     | `$0DDE` | `28`       | Character           | `"("`                   |
| `$05DE`     | `$0DDF` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$05E0`     | `$0DE1` | `29`       | Character           | `")"`                   |
| `$05E1`     | `$0DE2` | `3A`       | Statement separator | `:`                     |
| `$05E2`     | `$0DE3` | `F3 01`    | Variable reference  | STR array slot 1 (`F$`) |
| `$05E4`     | `$0DE5` | `28`       | Character           | `"("`                   |
| `$05E5`     | `$0DE6` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$05E7`     | `$0DE8` | `29`       | Character           | `")"`                   |
| `$05E8`     | `$0DE9` | `D0`       | Keyword             | `=`                     |
| `$05E9`     | `$0DEA` | `E7`       | Keyword             | `CHR$`                  |
| `$05EA`     | `$0DEB` | `28`       | Character           | `"("`                   |
| `$05EB`     | `$0DEC` | `EB 06`    | 8-bit integer       | 6                       |
| `$05ED`     | `$0DEE` | `29`       | Character           | `")"`                   |
| `$05EE`     | `$0DEF` | `C8`       | Keyword             | `+`                     |
| `$05EF`     | `$0DF0` | `F3 02`    | Variable reference  | STR array slot 2 (`D$`) |
| `$05F1`     | `$0DF2` | `28`       | Character           | `"("`                   |
| `$05F2`     | `$0DF3` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$05F4`     | `$0DF5` | `29`       | Character           | `")"`                   |
| `$05F5`     | `$0DF6` | `3A`       | Statement separator | `:`                     |
| `$05F6`     | `$0DF7` | `F3 00`    | Variable reference  | STR array slot 0 (`B$`) |
| `$05F8`     | `$0DF9` | `28`       | Character           | `"("`                   |
| `$05F9`     | `$0DFA` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$05FB`     | `$0DFC` | `29`       | Character           | `")"`                   |
| `$05FC`     | `$0DFD` | `D0`       | Keyword             | `=`                     |
| `$05FD`     | `$0DFE` | `E7`       | Keyword             | `CHR$`                  |
| `$05FE`     | `$0DFF` | `28`       | Character           | `"("`                   |
| `$05FF`     | `$0E00` | `EB 02`    | 8-bit integer       | 2                       |
| `$0601`     | `$0E02` | `29`       | Character           | `")"`                   |
| `$0602`     | `$0E03` | `C8`       | Keyword             | `+`                     |
| `$0603`     | `$0E04` | `F3 02`    | Variable reference  | STR array slot 2 (`D$`) |
| `$0605`     | `$0E06` | `28`       | Character           | `"("`                   |
| `$0606`     | `$0E07` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$0608`     | `$0E09` | `29`       | Character           | `")"`                   |
| `$0609`     | `$0E0A` | `3A`       | Statement separator | `:`                     |
| `$060A`     | `$0E0B` | `87`       | Keyword             | `READ`                  |
| `$060B`     | `$0E0C` | `F3 05`    | Variable reference  | STR array slot 5 (`N$`) |
| `$060D`     | `$0E0E` | `28`       | Character           | `"("`                   |
| `$060E`     | `$0E0F` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$0610`     | `$0E11` | `29`       | Character           | `")"`                   |
| `$0611`     | `$0E12` | `3A`       | Statement separator | `:`                     |
| `$0612`     | `$0E13` | `82`       | Keyword             | `NEXT`                  |
| `$0613`     | `$0E14` | `00`       | Line terminator     | `$00`                   |

### Line 1150

| File offset | Address | Bytes   | Field               | Value                   |
| ----------- | ------- | ------- | ------------------- | ----------------------- |
| `$0614`     | `$0E15` | `2F 0E` | Next line           | `$0E2F`                 |
| `$0616`     | `$0E17` | `7E 04` | Line number         | 1150                    |
| `$0618`     | `$0E19` | `81`    | Keyword             | `FOR`                   |
| `$0619`     | `$0E1A` | `EF 00` | Variable reference  | INT slot 0 (`I%`)       |
| `$061B`     | `$0E1C` | `D0`    | Keyword             | `=`                     |
| `$061C`     | `$0E1D` | `EB 00` | 8-bit integer       | 0                       |
| `$061E`     | `$0E1F` | `C1`    | Keyword             | `TO`                    |
| `$061F`     | `$0E20` | `EB 07` | 8-bit integer       | 7                       |
| `$0621`     | `$0E22` | `3A`    | Statement separator | `:`                     |
| `$0622`     | `$0E23` | `87`    | Keyword             | `READ`                  |
| `$0623`     | `$0E24` | `F2 00` | Variable reference  | INT array slot 0 (`R%`) |
| `$0625`     | `$0E26` | `28`    | Character           | `"("`                   |
| `$0626`     | `$0E27` | `EF 00` | Variable reference  | INT slot 0 (`I%`)       |
| `$0628`     | `$0E29` | `29`    | Character           | `")"`                   |
| `$0629`     | `$0E2A` | `3A`    | Statement separator | `:`                     |
| `$062A`     | `$0E2B` | `82`    | Keyword             | `NEXT`                  |
| `$062B`     | `$0E2C` | `3A`    | Statement separator | `:`                     |
| `$062C`     | `$0E2D` | `B1`    | Keyword             | `RETURN`                |
| `$062D`     | `$0E2E` | `00`    | Line terminator     | `$00`                   |

### Line 1160

| File offset | Address | Bytes                                    | Field           | Value           |
| ----------- | ------- | ---------------------------------------- | --------------- | --------------- |
| `$062E`     | `$0E2F` | `8C 0E`                                  | Next line       | `$0E8C`         |
| `$0630`     | `$0E31` | `88 04`                                  | Line number     | 1160            |
| `$0632`     | `$0E33` | `83 8B 0E`                               | DATA            | Ends at `$0E8B` |
| `$0635`     | `$0E36` | `02 05 42 4C 41 43 4B`                   | DATA item       | `"BLACK"`       |
| `$063C`     | `$0E3D` | `02 08 44 45 45 50 20 52 45 44`          | DATA item       | `"DEEP RED"`    |
| `$0646`     | `$0E47` | `02 09 44 41 52 4B 20 42 4C 55 45`       | DATA item       | `"DARK BLUE"`   |
| `$0651`     | `$0E52` | `02 06 50 55 52 50 4C 45`                | DATA item       | `"PURPLE"`      |
| `$0659`     | `$0E5A` | `02 0A 44 41 52 4B 20 47 52 45 45 4E`    | DATA item       | `"DARK GREEN"`  |
| `$0665`     | `$0E66` | `02 09 44 41 52 4B 20 47 52 41 59`       | DATA item       | `"DARK GRAY"`   |
| `$0670`     | `$0E71` | `02 0B 4D 45 44 49 55 4D 20 42 4C 55 45` | DATA item       | `"MEDIUM BLUE"` |
| `$067D`     | `$0E7E` | `02 0A 4C 49 47 48 54 20 42 4C 55 45`    | DATA item       | `"LIGHT BLUE"`  |
| `$0689`     | `$0E8A` | `00`                                     | DATA terminator | `$00`           |
| `$068A`     | `$0E8B` | `00`                                     | Line terminator | `$00`           |

### Line 1170

| File offset | Address | Bytes                                    | Field           | Value           |
| ----------- | ------- | ---------------------------------------- | --------------- | --------------- |
| `$068B`     | `$0E8C` | `DE 0E`                                  | Next line       | `$0EDE`         |
| `$068D`     | `$0E8E` | `92 04`                                  | Line number     | 1170            |
| `$068F`     | `$0E90` | `83 DD 0E`                               | DATA            | Ends at `$0EDD` |
| `$0692`     | `$0E93` | `02 05 42 52 4F 57 4E`                   | DATA item       | `"BROWN"`       |
| `$0699`     | `$0E9A` | `02 06 4F 52 41 4E 47 45`                | DATA item       | `"ORANGE"`      |
| `$06A1`     | `$0EA2` | `02 0A 4C 49 47 48 54 20 47 52 41 59`    | DATA item       | `"LIGHT GRAY"`  |
| `$06AD`     | `$0EAE` | `02 04 50 49 4E 4B`                      | DATA item       | `"PINK"`        |
| `$06B3`     | `$0EB4` | `02 0B 4C 49 47 48 54 20 47 52 45 45 4E` | DATA item       | `"LIGHT GREEN"` |
| `$06C0`     | `$0EC1` | `02 06 59 45 4C 4C 4F 57`                | DATA item       | `"YELLOW"`      |
| `$06C8`     | `$0EC9` | `02 0A 41 51 55 41 4D 41 52 49 4E 45`    | DATA item       | `"AQUAMARINE"`  |
| `$06D4`     | `$0ED5` | `02 05 57 48 49 54 45`                   | DATA item       | `"WHITE"`       |
| `$06DB`     | `$0EDC` | `00`                                     | DATA terminator | `$00`           |
| `$06DC`     | `$0EDD` | `00`                                     | Line terminator | `$00`           |

### Line 1180

| File offset | Address | Bytes      | Field           | Value           |
| ----------- | ------- | ---------- | --------------- | --------------- |
| `$06DD`     | `$0EDE` | `F7 0E`    | Next line       | `$0EF7`         |
| `$06DF`     | `$0EE0` | `9C 04`    | Line number     | 1180            |
| `$06E1`     | `$0EE2` | `83 F6 0E` | DATA            | Ends at `$0EF6` |
| `$06E4`     | `$0EE5` | `EB 01`    | DATA item       | 1               |
| `$06E6`     | `$0EE7` | `EB 09`    | DATA item       | 9               |
| `$06E8`     | `$0EE9` | `EB 0D`    | DATA item       | 13              |
| `$06EA`     | `$0EEB` | `EB 0C`    | DATA item       | 12              |
| `$06EC`     | `$0EED` | `EB 0E`    | DATA item       | 14              |
| `$06EE`     | `$0EEF` | `EB 07`    | DATA item       | 7               |
| `$06F0`     | `$0EF1` | `EB 06`    | DATA item       | 6               |
| `$06F2`     | `$0EF3` | `EB 03`    | DATA item       | 3               |
| `$06F4`     | `$0EF5` | `00`       | DATA terminator | `$00`           |
| `$06F5`     | `$0EF6` | `00`       | Line terminator | `$00`           |

### Line 1200

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$06F6`     | `$0EF7` | `FC 0E` | Next line       | `$0EFC` |
| `$06F8`     | `$0EF9` | `B0 04` | Line number     | 1200    |
| `$06FA`     | `$0EFB` | `00`    | Line terminator | `$00`   |

### Line 1210

| File offset | Address | Bytes   | Field               | Value             |
| ----------- | ------- | ------- | ------------------- | ----------------- |
| `$06FB`     | `$0EFC` | `1C 0F` | Next line           | `$0F1C`           |
| `$06FD`     | `$0EFE` | `BA 04` | Line number         | 1210              |
| `$06FF`     | `$0F00` | `BA`    | Keyword             | `PRINT`           |
| `$0700`     | `$0F01` | `F0 00` | Variable reference  | STR slot 0 (`T$`) |
| `$0702`     | `$0F03` | `3B`    | Character           | `";"`             |
| `$0703`     | `$0F04` | `3A`    | Statement separator | `:`               |
| `$0704`     | `$0F05` | `AD`    | Keyword             | `IF`              |
| `$0705`     | `$0F06` | `E3`    | Keyword             | `LEN`             |
| `$0706`     | `$0F07` | `28`    | Character           | `"("`             |
| `$0707`     | `$0F08` | `F0 00` | Variable reference  | STR slot 0 (`T$`) |
| `$0709`     | `$0F0A` | `29`    | Character           | `")"`             |
| `$070A`     | `$0F0B` | `D1`    | Keyword             | `<`               |
| `$070B`     | `$0F0C` | `EF 03` | Variable reference  | INT slot 3 (`W%`) |
| `$070D`     | `$0F0E` | `C4`    | Keyword             | `THEN`            |
| `$070E`     | `$0F0F` | `BA`    | Keyword             | `PRINT`           |
| `$070F`     | `$0F10` | `C3`    | Keyword             | `SPC(`            |
| `$0710`     | `$0F11` | `EF 03` | Variable reference  | INT slot 3 (`W%`) |
| `$0712`     | `$0F13` | `C9`    | Keyword             | `-`               |
| `$0713`     | `$0F14` | `E3`    | Keyword             | `LEN`             |
| `$0714`     | `$0F15` | `28`    | Character           | `"("`             |
| `$0715`     | `$0F16` | `F0 00` | Variable reference  | STR slot 0 (`T$`) |
| `$0717`     | `$0F18` | `29`    | Character           | `")"`             |
| `$0718`     | `$0F19` | `29`    | Character           | `")"`             |
| `$0719`     | `$0F1A` | `3B`    | Character           | `";"`             |
| `$071A`     | `$0F1B` | `00`    | Line terminator     | `$00`             |

### Line 1220

| File offset | Address | Bytes   | Field           | Value    |
| ----------- | ------- | ------- | --------------- | -------- |
| `$071B`     | `$0F1C` | `22 0F` | Next line       | `$0F22`  |
| `$071D`     | `$0F1E` | `C4 04` | Line number     | 1220     |
| `$071F`     | `$0F20` | `B1`    | Keyword         | `RETURN` |
| `$0720`     | `$0F21` | `00`    | Line terminator | `$00`    |

### Line 1300

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0721`     | `$0F22` | `27 0F` | Next line       | `$0F27` |
| `$0723`     | `$0F24` | `14 05` | Line number     | 1300    |
| `$0725`     | `$0F26` | `00`    | Line terminator | `$00`   |

### Line 1310

| File offset | Address | Bytes   | Field               | Value             |
| ----------- | ------- | ------- | ------------------- | ----------------- |
| `$0726`     | `$0F27` | `44 0F` | Next line           | `$0F44`           |
| `$0728`     | `$0F29` | `1E 05` | Line number         | 1310              |
| `$072A`     | `$0F2B` | `EF 05` | Variable reference  | INT slot 5 (`C%`) |
| `$072C`     | `$0F2D` | `D0`    | Keyword             | `=`               |
| `$072D`     | `$0F2E` | `EB 0F` | 8-bit integer       | 15                |
| `$072F`     | `$0F30` | `3A`    | Statement separator | `:`               |
| `$0730`     | `$0F31` | `AD`    | Keyword             | `IF`              |
| `$0731`     | `$0F32` | `EF 02` | Variable reference  | INT slot 2 (`K%`) |
| `$0733`     | `$0F34` | `D0`    | Keyword             | `=`               |
| `$0734`     | `$0F35` | `EB 07` | 8-bit integer       | 7                 |
| `$0736`     | `$0F37` | `CE`    | Keyword             | `OR`              |
| `$0737`     | `$0F38` | `EF 02` | Variable reference  | INT slot 2 (`K%`) |
| `$0739`     | `$0F3A` | `CF`    | Keyword             | `>`               |
| `$073A`     | `$0F3B` | `EB 08` | 8-bit integer       | 8                 |
| `$073C`     | `$0F3D` | `C4`    | Keyword             | `THEN`            |
| `$073D`     | `$0F3E` | `EF 05` | Variable reference  | INT slot 5 (`C%`) |
| `$073F`     | `$0F40` | `D0`    | Keyword             | `=`               |
| `$0740`     | `$0F41` | `EB 00` | 8-bit integer       | 0                 |
| `$0742`     | `$0F43` | `00`    | Line terminator     | `$00`             |

### Line 1320

| File offset | Address | Bytes      | Field               | Value                   |
| ----------- | ------- | ---------- | ------------------- | ----------------------- |
| `$0743`     | `$0F44` | `7C 0F`    | Next line           | `$0F7C`                 |
| `$0745`     | `$0F46` | `28 05`    | Line number         | 1320                    |
| `$0747`     | `$0F48` | `BA`       | Keyword             | `PRINT`                 |
| `$0748`     | `$0F49` | `F3 01`    | Variable reference  | STR array slot 1 (`F$`) |
| `$074A`     | `$0F4B` | `28`       | Character           | `"("`                   |
| `$074B`     | `$0F4C` | `EF 05`    | Variable reference  | INT slot 5 (`C%`)       |
| `$074D`     | `$0F4E` | `29`       | Character           | `")"`                   |
| `$074E`     | `$0F4F` | `F3 00`    | Variable reference  | STR array slot 0 (`B$`) |
| `$0750`     | `$0F51` | `28`       | Character           | `"("`                   |
| `$0751`     | `$0F52` | `EF 02`    | Variable reference  | INT slot 2 (`K%`)       |
| `$0753`     | `$0F54` | `29`       | Character           | `")"`                   |
| `$0754`     | `$0F55` | `F3 03`    | Variable reference  | STR array slot 3 (`E$`) |
| `$0756`     | `$0F57` | `28`       | Character           | `"("`                   |
| `$0757`     | `$0F58` | `EF 02`    | Variable reference  | INT slot 2 (`K%`)       |
| `$0759`     | `$0F5A` | `29`       | Character           | `")"`                   |
| `$075A`     | `$0F5B` | `F5 01 20` | String literal      | 1 bytes, `" "`          |
| `$075D`     | `$0F5E` | `F3 01`    | Variable reference  | STR array slot 1 (`F$`) |
| `$075F`     | `$0F60` | `28`       | Character           | `"("`                   |
| `$0760`     | `$0F61` | `EF 02`    | Variable reference  | INT slot 2 (`K%`)       |
| `$0762`     | `$0F63` | `29`       | Character           | `")"`                   |
| `$0763`     | `$0F64` | `F3 00`    | Variable reference  | STR array slot 0 (`B$`) |
| `$0765`     | `$0F66` | `28`       | Character           | `"("`                   |
| `$0766`     | `$0F67` | `EB 00`    | 8-bit integer       | 0                       |
| `$0768`     | `$0F69` | `29`       | Character           | `")"`                   |
| `$0769`     | `$0F6A` | `3B`       | Character           | `";"`                   |
| `$076A`     | `$0F6B` | `3A`       | Statement separator | `:`                     |
| `$076B`     | `$0F6C` | `AD`       | Keyword             | `IF`                    |
| `$076C`     | `$0F6D` | `EF 02`    | Variable reference  | INT slot 2 (`K%`)       |
| `$076E`     | `$0F6F` | `D0`       | Keyword             | `=`                     |
| `$076F`     | `$0F70` | `EB 00`    | 8-bit integer       | 0                       |
| `$0771`     | `$0F72` | `C4`       | Keyword             | `THEN`                  |
| `$0772`     | `$0F73` | `BA`       | Keyword             | `PRINT`                 |
| `$0773`     | `$0F74` | `F3 00`    | Variable reference  | STR array slot 0 (`B$`) |
| `$0775`     | `$0F76` | `28`       | Character           | `"("`                   |
| `$0776`     | `$0F77` | `EB 05`    | 8-bit integer       | 5                       |
| `$0778`     | `$0F79` | `29`       | Character           | `")"`                   |
| `$0779`     | `$0F7A` | `3B`       | Character           | `";"`                   |
| `$077A`     | `$0F7B` | `00`       | Line terminator     | `$00`                   |

### Line 1330

| File offset | Address | Bytes         | Field               | Value                   |
| ----------- | ------- | ------------- | ------------------- | ----------------------- |
| `$077B`     | `$0F7C` | `00 00`       | Next line           | `$0000` (last line)     |
| `$077D`     | `$0F7E` | `32 05`       | Line number         | 1330                    |
| `$077F`     | `$0F80` | `F0 00`       | Variable reference  | STR slot 0 (`T$`)       |
| `$0781`     | `$0F82` | `D0`          | Keyword             | `=`                     |
| `$0782`     | `$0F83` | `F5 01 20`    | String literal      | 1 bytes, `" "`          |
| `$0785`     | `$0F86` | `C8`          | Keyword             | `+`                     |
| `$0786`     | `$0F87` | `F3 05`       | Variable reference  | STR array slot 5 (`N$`) |
| `$0788`     | `$0F89` | `28`          | Character           | `"("`                   |
| `$0789`     | `$0F8A` | `EF 02`       | Variable reference  | INT slot 2 (`K%`)       |
| `$078B`     | `$0F8C` | `29`          | Character           | `")"`                   |
| `$078C`     | `$0F8D` | `3A`          | Statement separator | `:`                     |
| `$078D`     | `$0F8E` | `EF 03`       | Variable reference  | INT slot 3 (`W%`)       |
| `$078F`     | `$0F90` | `D0`          | Keyword             | `=`                     |
| `$0790`     | `$0F91` | `EB 11`       | 8-bit integer       | 17                      |
| `$0792`     | `$0F93` | `3A`          | Statement separator | `:`                     |
| `$0793`     | `$0F94` | `B0`          | Keyword             | `GOSUB`                 |
| `$0794`     | `$0F95` | `F7 0E B0 04` | Line target         | Line 1200 → `$0EF7`     |
| `$0798`     | `$0F99` | `3A`          | Statement separator | `:`                     |
| `$0799`     | `$0F9A` | `B1`          | Keyword             | `RETURN`                |
| `$079A`     | `$0F9B` | `00`          | Line terminator     | `$00`                   |
