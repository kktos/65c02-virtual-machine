# Applesoft2 fast-form program

Load address `$0801` · 1793 bytes · 41 lines · 3 DATA statements

## Header

| File offset | Address | Bytes   | Field                      | Value     |
| ----------- | ------- | ------- | -------------------------- | --------- |
| `$0000`     | `$0801` | `A2 06` | Magic / version            | `$A2` / 6 |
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
| `$000F`     | `$0810` | `02 0F` | Program end (exclusive)    | `$0F02`   |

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
| `$005A`     | `$085B` | `9C 0D 88 04` | DATA pointer | `$0D9C` (file offset `$059B`), line 1160, token at `$0D99` |
| `$005E`     | `$085F` | `F9 0D 92 04` | DATA pointer | `$0DF9` (file offset `$05F8`), line 1170, token at `$0DF6` |
| `$0062`     | `$0863` | `4B 0E 9C 04` | DATA pointer | `$0E4B` (file offset `$064A`), line 1180, token at `$0E48` |
| `$0066`     | `$0867` | `00 00`       | Terminator   | `$0000`                                                    |

## Lines

### Line 5

| File offset | Address | Bytes   | Field           | Value    |
| ----------- | ------- | ------- | --------------- | -------- |
| `$0068`     | `$0869` | `7A 08` | Next line       | `$087A`  |
| `$006A`     | `$086B` | `05 00` | Line number     | 5        |
| `$006C`     | `$086D` | `B4`    | Keyword         | `DEFINT` |
| `$006D`     | `$086E` | `43`    | Character       | `"C"`    |
| `$006E`     | `$086F` | `2C`    | Character       | `","`    |
| `$006F`     | `$0870` | `49`    | Character       | `"I"`    |
| `$0070`     | `$0871` | `BE`    | Keyword         | `-`      |
| `$0071`     | `$0872` | `4B`    | Character       | `"K"`    |
| `$0072`     | `$0873` | `2C`    | Character       | `","`    |
| `$0073`     | `$0874` | `52`    | Character       | `"R"`    |
| `$0074`     | `$0875` | `2C`    | Character       | `","`    |
| `$0075`     | `$0876` | `53`    | Character       | `"S"`    |
| `$0076`     | `$0877` | `2C`    | Character       | `","`    |
| `$0077`     | `$0878` | `57`    | Character       | `"W"`    |
| `$0078`     | `$0879` | `00`    | Line terminator | `$00`    |

### Line 10

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0079`     | `$087A` | `7F 08` | Next line       | `$087F` |
| `$007B`     | `$087C` | `0A 00` | Line number     | 10      |
| `$007D`     | `$087E` | `00`    | Line terminator | `$00`   |

### Line 20

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$007E`     | `$087F` | `84 08` | Next line       | `$0884` |
| `$0080`     | `$0881` | `14 00` | Line number     | 20      |
| `$0082`     | `$0883` | `00`    | Line terminator | `$00`   |

### Line 30

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0083`     | `$0884` | `89 08` | Next line       | `$0889` |
| `$0085`     | `$0886` | `1E 00` | Line number     | 30      |
| `$0087`     | `$0888` | `00`    | Line terminator | `$00`   |

### Line 40

| File offset | Address | Bytes         | Field           | Value               |
| ----------- | ------- | ------------- | --------------- | ------------------- |
| `$0088`     | `$0889` | `93 08`       | Next line       | `$0893`             |
| `$008A`     | `$088B` | `28 00`       | Line number     | 40                  |
| `$008C`     | `$088D` | `A8`          | Keyword         | `GOSUB`             |
| `$008D`     | `$088E` | `19 0C E8 03` | Line target     | Line 1000 → `$0C19` |
| `$0091`     | `$0892` | `00`          | Line terminator | `$00`               |

### Line 50

| File offset | Address | Bytes      | Field           | Value   |
| ----------- | ------- | ---------- | --------------- | ------- |
| `$0092`     | `$0893` | `A9 08`    | Next line       | `$08A9` |
| `$0094`     | `$0895` | `32 00`    | Line number     | 50      |
| `$0096`     | `$0897` | `A5`       | Keyword         | `IF`    |
| `$0097`     | `$0898` | `D6`       | Keyword         | `PEEK`  |
| `$0098`     | `$0899` | `28`       | Character       | `"("`   |
| `$0099`     | `$089A` | `EC 1F C0` | 16-bit integer  | 49183   |
| `$009C`     | `$089D` | `29`       | Character       | `")"`   |
| `$009D`     | `$089E` | `C4`       | Keyword         | `>`     |
| `$009E`     | `$089F` | `F7 7F`    | 8-bit integer   | 127     |
| `$00A0`     | `$08A1` | `B9`       | Keyword         | `THEN`  |
| `$00A1`     | `$08A2` | `B0`       | Keyword         | `PRINT` |
| `$00A2`     | `$08A3` | `DB`       | Keyword         | `CHR$`  |
| `$00A3`     | `$08A4` | `28`       | Character       | `"("`   |
| `$00A4`     | `$08A5` | `F7 15`    | 8-bit integer   | 21      |
| `$00A6`     | `$08A7` | `29`       | Character       | `")"`   |
| `$00A7`     | `$08A8` | `00`       | Line terminator | `$00`   |

### Line 60

| File offset | Address | Bytes         | Field           | Value               |
| ----------- | ------- | ------------- | --------------- | ------------------- |
| `$00A8`     | `$08A9` | `B3 08`       | Next line       | `$08B3`             |
| `$00AA`     | `$08AB` | `3C 00`       | Line number     | 60                  |
| `$00AC`     | `$08AD` | `A8`          | Keyword         | `GOSUB`             |
| `$00AD`     | `$08AE` | `B5 0C 4C 04` | Line target     | Line 1100 → `$0CB5` |
| `$00B1`     | `$08B2` | `00`          | Line terminator | `$00`               |

### Line 100

| File offset | Address | Bytes   | Field               | Value                   |
| ----------- | ------- | ------- | ------------------- | ----------------------- |
| `$00B2`     | `$08B3` | `C8 08` | Next line           | `$08C8`                 |
| `$00B4`     | `$08B5` | `64 00` | Line number         | 100                     |
| `$00B6`     | `$08B7` | `B0`    | Keyword             | `PRINT`                 |
| `$00B7`     | `$08B8` | `F3 01` | Variable reference  | STR array slot 1 (`F$`) |
| `$00B9`     | `$08BA` | `28`    | Character           | `"("`                   |
| `$00BA`     | `$08BB` | `F7 0F` | 8-bit integer       | 15                      |
| `$00BC`     | `$08BD` | `29`    | Character           | `")"`                   |
| `$00BD`     | `$08BE` | `F3 00` | Variable reference  | STR array slot 0 (`B$`) |
| `$00BF`     | `$08C0` | `28`    | Character           | `"("`                   |
| `$00C0`     | `$08C1` | `F7 00` | 8-bit integer       | 0                       |
| `$00C2`     | `$08C3` | `29`    | Character           | `")"`                   |
| `$00C3`     | `$08C4` | `3B`    | Character           | `";"`                   |
| `$00C4`     | `$08C5` | `3A`    | Statement separator | `:`                     |
| `$00C5`     | `$08C6` | `96`    | Keyword             | `HOME`                  |
| `$00C6`     | `$08C7` | `00`    | Line terminator     | `$00`                   |

### Line 110

| File offset | Address | Bytes                                                                                                                     | Field               | Value                                                |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | ------------------- | ---------------------------------------------------- |
| `$00C7`     | `$08C8` | `13 09`                                                                                                                   | Next line           | `$0913`                                              |
| `$00C9`     | `$08CA` | `6E 00`                                                                                                                   | Line number         | 110                                                  |
| `$00CB`     | `$08CC` | `B0`                                                                                                                      | Keyword             | `PRINT`                                              |
| `$00CC`     | `$08CD` | `F3 01`                                                                                                                   | Variable reference  | STR array slot 1 (`F$`)                              |
| `$00CE`     | `$08CF` | `28`                                                                                                                      | Character           | `"("`                                                |
| `$00CF`     | `$08D0` | `F7 0F`                                                                                                                   | 8-bit integer       | 15                                                   |
| `$00D1`     | `$08D2` | `29`                                                                                                                      | Character           | `")"`                                                |
| `$00D2`     | `$08D3` | `F3 00`                                                                                                                   | Variable reference  | STR array slot 0 (`B$`)                              |
| `$00D4`     | `$08D5` | `28`                                                                                                                      | Character           | `"("`                                                |
| `$00D5`     | `$08D6` | `F7 02`                                                                                                                   | 8-bit integer       | 2                                                    |
| `$00D7`     | `$08D8` | `29`                                                                                                                      | Character           | `")"`                                                |
| `$00D8`     | `$08D9` | `3B`                                                                                                                      | Character           | `";"`                                                |
| `$00D9`     | `$08DA` | `3A`                                                                                                                      | Statement separator | `:`                                                  |
| `$00DA`     | `$08DB` | `F0 00`                                                                                                                   | Variable reference  | STR slot 0 (`T$`)                                    |
| `$00DC`     | `$08DD` | `C5`                                                                                                                      | Keyword             | `=`                                                  |
| `$00DD`     | `$08DE` | `F5 26 20 56 49 44 45 4F 20 43 41 52 44 3A 20 54 48 45 20 2F 2F 45 27 53 20 54 45 58 54 20 49 4E 20 43 4F 4C 4F 55 52 53` | String literal      | 38 bytes, `" VIDEO CARD: THE //E'S TEXT IN COLOURS"` |
| `$0105`     | `$0906` | `3A`                                                                                                                      | Statement separator | `:`                                                  |
| `$0106`     | `$0907` | `EF 02`                                                                                                                   | Variable reference  | INT slot 2 (`W%`)                                    |
| `$0108`     | `$0909` | `C5`                                                                                                                      | Keyword             | `=`                                                  |
| `$0109`     | `$090A` | `F7 28`                                                                                                                   | 8-bit integer       | 40                                                   |
| `$010B`     | `$090C` | `3A`                                                                                                                      | Statement separator | `:`                                                  |
| `$010C`     | `$090D` | `A8`                                                                                                                      | Keyword             | `GOSUB`                                              |
| `$010D`     | `$090E` | `5D 0E B0 04`                                                                                                             | Line target         | Line 1200 → `$0E5D`                                  |
| `$0111`     | `$0912` | `00`                                                                                                                      | Line terminator     | `$00`                                                |

### Line 120

| File offset | Address | Bytes   | Field              | Value                   |
| ----------- | ------- | ------- | ------------------ | ----------------------- |
| `$0112`     | `$0913` | `1F 09` | Next line          | `$091F`                 |
| `$0114`     | `$0915` | `78 00` | Line number        | 120                     |
| `$0116`     | `$0917` | `B0`    | Keyword            | `PRINT`                 |
| `$0117`     | `$0918` | `F3 00` | Variable reference | STR array slot 0 (`B$`) |
| `$0119`     | `$091A` | `28`    | Character          | `"("`                   |
| `$011A`     | `$091B` | `F7 00` | 8-bit integer      | 0                       |
| `$011C`     | `$091D` | `29`    | Character          | `")"`                   |
| `$011D`     | `$091E` | `00`    | Line terminator    | `$00`                   |

### Line 130

| File offset | Address | Bytes         | Field               | Value               |
| ----------- | ------- | ------------- | ------------------- | ------------------- |
| `$011E`     | `$091F` | `4A 09`       | Next line           | `$094A`             |
| `$0120`     | `$0921` | `82 00`       | Line number         | 130                 |
| `$0122`     | `$0923` | `81`          | Keyword             | `FOR`               |
| `$0123`     | `$0924` | `EF 00`       | Variable reference  | INT slot 0 (`I%`)   |
| `$0125`     | `$0926` | `C5`          | Keyword             | `=`                 |
| `$0126`     | `$0927` | `F7 00`       | 8-bit integer       | 0                   |
| `$0128`     | `$0929` | `B6`          | Keyword             | `TO`                |
| `$0129`     | `$092A` | `F7 07`       | 8-bit integer       | 7                   |
| `$012B`     | `$092C` | `3A`          | Statement separator | `:`                 |
| `$012C`     | `$092D` | `EF 01`       | Variable reference  | INT slot 1 (`K%`)   |
| `$012E`     | `$092F` | `C5`          | Keyword             | `=`                 |
| `$012F`     | `$0930` | `EF 00`       | Variable reference  | INT slot 0 (`I%`)   |
| `$0131`     | `$0932` | `3A`          | Statement separator | `:`                 |
| `$0132`     | `$0933` | `A8`          | Keyword             | `GOSUB`             |
| `$0133`     | `$0934` | `88 0E 14 05` | Line target         | Line 1300 → `$0E88` |
| `$0137`     | `$0938` | `3A`          | Statement separator | `:`                 |
| `$0138`     | `$0939` | `EF 01`       | Variable reference  | INT slot 1 (`K%`)   |
| `$013A`     | `$093B` | `C5`          | Keyword             | `=`                 |
| `$013B`     | `$093C` | `EF 00`       | Variable reference  | INT slot 0 (`I%`)   |
| `$013D`     | `$093E` | `BD`          | Keyword             | `+`                 |
| `$013E`     | `$093F` | `F7 08`       | 8-bit integer       | 8                   |
| `$0140`     | `$0941` | `3A`          | Statement separator | `:`                 |
| `$0141`     | `$0942` | `A8`          | Keyword             | `GOSUB`             |
| `$0142`     | `$0943` | `88 0E 14 05` | Line target         | Line 1300 → `$0E88` |
| `$0146`     | `$0947` | `3A`          | Statement separator | `:`                 |
| `$0147`     | `$0948` | `82`          | Keyword             | `NEXT`              |
| `$0148`     | `$0949` | `00`          | Line terminator     | `$00`               |

### Line 140

| File offset | Address | Bytes                                                               | Field               | Value                              |
| ----------- | ------- | ------------------------------------------------------------------- | ------------------- | ---------------------------------- |
| `$0149`     | `$094A` | `74 09`                                                             | Next line           | `$0974`                            |
| `$014B`     | `$094C` | `8C 00`                                                             | Line number         | 140                                |
| `$014D`     | `$094E` | `B0`                                                                | Keyword             | `PRINT`                            |
| `$014E`     | `$094F` | `F3 00`                                                             | Variable reference  | STR array slot 0 (`B$`)            |
| `$0150`     | `$0951` | `28`                                                                | Character           | `"("`                              |
| `$0151`     | `$0952` | `F7 00`                                                             | 8-bit integer       | 0                                  |
| `$0153`     | `$0954` | `29`                                                                | Character           | `")"`                              |
| `$0154`     | `$0955` | `3A`                                                                | Statement separator | `:`                                |
| `$0155`     | `$0956` | `B0`                                                                | Keyword             | `PRINT`                            |
| `$0156`     | `$0957` | `F3 01`                                                             | Variable reference  | STR array slot 1 (`F$`)            |
| `$0158`     | `$0959` | `28`                                                                | Character           | `"("`                              |
| `$0159`     | `$095A` | `F7 0A`                                                             | 8-bit integer       | 10                                 |
| `$015B`     | `$095C` | `29`                                                                | Character           | `")"`                              |
| `$015C`     | `$095D` | `F5 14 41 20 50 45 4E 20 50 45 52 20 43 48 41 52 41 43 54 45 52 3A` | String literal      | 20 bytes, `"A PEN PER CHARACTER:"` |
| `$0172`     | `$0973` | `00`                                                                | Line terminator     | `$00`                              |

### Line 150

| File offset | Address | Bytes                                                                                                                  | Field               | Value                                               |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | ------------------- | --------------------------------------------------- |
| `$0173`     | `$0974` | `D8 09`                                                                                                                | Next line           | `$09D8`                                             |
| `$0175`     | `$0976` | `96 00`                                                                                                                | Line number         | 150                                                 |
| `$0177`     | `$0978` | `F0 00`                                                                                                                | Variable reference  | STR slot 0 (`T$`)                                   |
| `$0179`     | `$097A` | `C5`                                                                                                                   | Keyword             | `=`                                                 |
| `$017A`     | `$097B` | `F5 25 53 49 58 54 45 45 4E 20 50 45 4E 53 2C 20 41 4E 59 20 43 48 41 52 41 43 54 45 52 2C 20 41 4E 59 20 43 45 4C 4C` | String literal      | 37 bytes, `"SIXTEEN PENS, ANY CHARACTER, ANY CELL"` |
| `$01A1`     | `$09A2` | `3A`                                                                                                                   | Statement separator | `:`                                                 |
| `$01A2`     | `$09A3` | `81`                                                                                                                   | Keyword             | `FOR`                                               |
| `$01A3`     | `$09A4` | `EF 00`                                                                                                                | Variable reference  | INT slot 0 (`I%`)                                   |
| `$01A5`     | `$09A6` | `C5`                                                                                                                   | Keyword             | `=`                                                 |
| `$01A6`     | `$09A7` | `F7 01`                                                                                                                | 8-bit integer       | 1                                                   |
| `$01A8`     | `$09A9` | `B6`                                                                                                                   | Keyword             | `TO`                                                |
| `$01A9`     | `$09AA` | `D7`                                                                                                                   | Keyword             | `LEN`                                               |
| `$01AA`     | `$09AB` | `28`                                                                                                                   | Character           | `"("`                                               |
| `$01AB`     | `$09AC` | `F0 00`                                                                                                                | Variable reference  | STR slot 0 (`T$`)                                   |
| `$01AD`     | `$09AE` | `29`                                                                                                                   | Character           | `")"`                                               |
| `$01AE`     | `$09AF` | `3A`                                                                                                                   | Statement separator | `:`                                                 |
| `$01AF`     | `$09B0` | `B0`                                                                                                                   | Keyword             | `PRINT`                                             |
| `$01B0`     | `$09B1` | `F3 01`                                                                                                                | Variable reference  | STR array slot 1 (`F$`)                             |
| `$01B2`     | `$09B3` | `28`                                                                                                                   | Character           | `"("`                                               |
| `$01B3`     | `$09B4` | `F2 00`                                                                                                                | Variable reference  | INT array slot 0 (`R%`)                             |
| `$01B5`     | `$09B6` | `28`                                                                                                                   | Character           | `"("`                                               |
| `$01B6`     | `$09B7` | `EF 00`                                                                                                                | Variable reference  | INT slot 0 (`I%`)                                   |
| `$01B8`     | `$09B9` | `BE`                                                                                                                   | Keyword             | `-`                                                 |
| `$01B9`     | `$09BA` | `C8`                                                                                                                   | Keyword             | `INT`                                               |
| `$01BA`     | `$09BB` | `28`                                                                                                                   | Character           | `"("`                                               |
| `$01BB`     | `$09BC` | `EF 00`                                                                                                                | Variable reference  | INT slot 0 (`I%`)                                   |
| `$01BD`     | `$09BE` | `C0`                                                                                                                   | Keyword             | `/`                                                 |
| `$01BE`     | `$09BF` | `F7 08`                                                                                                                | 8-bit integer       | 8                                                   |
| `$01C0`     | `$09C1` | `29`                                                                                                                   | Character           | `")"`                                               |
| `$01C1`     | `$09C2` | `BF`                                                                                                                   | Keyword             | `*`                                                 |
| `$01C2`     | `$09C3` | `F7 08`                                                                                                                | 8-bit integer       | 8                                                   |
| `$01C4`     | `$09C5` | `29`                                                                                                                   | Character           | `")"`                                               |
| `$01C5`     | `$09C6` | `29`                                                                                                                   | Character           | `")"`                                               |
| `$01C6`     | `$09C7` | `DF`                                                                                                                   | Keyword             | `MID$`                                              |
| `$01C7`     | `$09C8` | `28`                                                                                                                   | Character           | `"("`                                               |
| `$01C8`     | `$09C9` | `F0 00`                                                                                                                | Variable reference  | STR slot 0 (`T$`)                                   |
| `$01CA`     | `$09CB` | `2C`                                                                                                                   | Character           | `","`                                               |
| `$01CB`     | `$09CC` | `EF 00`                                                                                                                | Variable reference  | INT slot 0 (`I%`)                                   |
| `$01CD`     | `$09CE` | `2C`                                                                                                                   | Character           | `","`                                               |
| `$01CE`     | `$09CF` | `F7 01`                                                                                                                | 8-bit integer       | 1                                                   |
| `$01D0`     | `$09D1` | `29`                                                                                                                   | Character           | `")"`                                               |
| `$01D1`     | `$09D2` | `3B`                                                                                                                   | Character           | `";"`                                               |
| `$01D2`     | `$09D3` | `3A`                                                                                                                   | Statement separator | `:`                                                 |
| `$01D3`     | `$09D4` | `82`                                                                                                                   | Keyword             | `NEXT`                                              |
| `$01D4`     | `$09D5` | `3A`                                                                                                                   | Statement separator | `:`                                                 |
| `$01D5`     | `$09D6` | `B0`                                                                                                                   | Keyword             | `PRINT`                                             |
| `$01D6`     | `$09D7` | `00`                                                                                                                   | Line terminator     | `$00`                                               |

### Line 160

| File offset | Address | Bytes                                                                     | Field               | Value                                |
| ----------- | ------- | ------------------------------------------------------------------------- | ------------------- | ------------------------------------ |
| `$01D7`     | `$09D8` | `FE 09`                                                                   | Next line           | `$09FE`                              |
| `$01D9`     | `$09DA` | `A0 00`                                                                   | Line number         | 160                                  |
| `$01DB`     | `$09DC` | `B0`                                                                      | Keyword             | `PRINT`                              |
| `$01DC`     | `$09DD` | `3A`                                                                      | Statement separator | `:`                                  |
| `$01DD`     | `$09DE` | `B0`                                                                      | Keyword             | `PRINT`                              |
| `$01DE`     | `$09DF` | `F3 01`                                                                   | Variable reference  | STR array slot 1 (`F$`)              |
| `$01E0`     | `$09E1` | `28`                                                                      | Character           | `"("`                                |
| `$01E1`     | `$09E2` | `F7 0A`                                                                   | 8-bit integer       | 10                                   |
| `$01E3`     | `$09E4` | `29`                                                                      | Character           | `")"`                                |
| `$01E4`     | `$09E5` | `F5 16 41 20 42 41 43 4B 47 52 4F 55 4E 44 20 50 45 52 20 43 45 4C 4C 3A` | String literal      | 22 bytes, `"A BACKGROUND PER CELL:"` |
| `$01FC`     | `$09FD` | `00`                                                                      | Line terminator     | `$00`                                |

### Line 170

| File offset | Address | Bytes                     | Field              | Value                   |
| ----------- | ------- | ------------------------- | ------------------ | ----------------------- |
| `$01FD`     | `$09FE` | `75 0A`                   | Next line          | `$0A75`                 |
| `$01FF`     | `$0A00` | `AA 00`                   | Line number        | 170                     |
| `$0201`     | `$0A02` | `B0`                      | Keyword            | `PRINT`                 |
| `$0202`     | `$0A03` | `F3 01`                   | Variable reference | STR array slot 1 (`F$`) |
| `$0204`     | `$0A05` | `28`                      | Character          | `"("`                   |
| `$0205`     | `$0A06` | `F7 0F`                   | 8-bit integer      | 15                      |
| `$0207`     | `$0A08` | `29`                      | Character          | `")"`                   |
| `$0208`     | `$0A09` | `F3 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$020A`     | `$0A0B` | `28`                      | Character          | `"("`                   |
| `$020B`     | `$0A0C` | `F7 04`                   | 8-bit integer      | 4                       |
| `$020D`     | `$0A0E` | `29`                      | Character          | `")"`                   |
| `$020E`     | `$0A0F` | `F5 06 20 50 41 53 53 20` | String literal     | 6 bytes, `" PASS "`     |
| `$0216`     | `$0A17` | `F3 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$0218`     | `$0A19` | `28`                      | Character          | `"("`                   |
| `$0219`     | `$0A1A` | `F7 00`                   | 8-bit integer      | 0                       |
| `$021B`     | `$0A1C` | `29`                      | Character          | `")"`                   |
| `$021C`     | `$0A1D` | `F5 01 20`                | String literal     | 1 bytes, `" "`          |
| `$021F`     | `$0A20` | `F3 01`                   | Variable reference | STR array slot 1 (`F$`) |
| `$0221`     | `$0A22` | `28`                      | Character          | `"("`                   |
| `$0222`     | `$0A23` | `F7 00`                   | 8-bit integer      | 0                       |
| `$0224`     | `$0A25` | `29`                      | Character          | `")"`                   |
| `$0225`     | `$0A26` | `F3 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$0227`     | `$0A28` | `28`                      | Character          | `"("`                   |
| `$0228`     | `$0A29` | `F7 0D`                   | 8-bit integer      | 13                      |
| `$022A`     | `$0A2B` | `29`                      | Character          | `")"`                   |
| `$022B`     | `$0A2C` | `F5 06 20 57 41 52 4E 20` | String literal     | 6 bytes, `" WARN "`     |
| `$0233`     | `$0A34` | `F3 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$0235`     | `$0A36` | `28`                      | Character          | `"("`                   |
| `$0236`     | `$0A37` | `F7 00`                   | 8-bit integer      | 0                       |
| `$0238`     | `$0A39` | `29`                      | Character          | `")"`                   |
| `$0239`     | `$0A3A` | `F5 01 20`                | String literal     | 1 bytes, `" "`          |
| `$023C`     | `$0A3D` | `F3 01`                   | Variable reference | STR array slot 1 (`F$`) |
| `$023E`     | `$0A3F` | `28`                      | Character          | `"("`                   |
| `$023F`     | `$0A40` | `F7 0F`                   | 8-bit integer      | 15                      |
| `$0241`     | `$0A42` | `29`                      | Character          | `")"`                   |
| `$0242`     | `$0A43` | `F3 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$0244`     | `$0A45` | `28`                      | Character          | `"("`                   |
| `$0245`     | `$0A46` | `F7 01`                   | 8-bit integer      | 1                       |
| `$0247`     | `$0A48` | `29`                      | Character          | `")"`                   |
| `$0248`     | `$0A49` | `F5 06 20 46 41 49 4C 20` | String literal     | 6 bytes, `" FAIL "`     |
| `$0250`     | `$0A51` | `F3 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$0252`     | `$0A53` | `28`                      | Character          | `"("`                   |
| `$0253`     | `$0A54` | `F7 00`                   | 8-bit integer      | 0                       |
| `$0255`     | `$0A56` | `29`                      | Character          | `")"`                   |
| `$0256`     | `$0A57` | `F5 01 20`                | String literal     | 1 bytes, `" "`          |
| `$0259`     | `$0A5A` | `F3 01`                   | Variable reference | STR array slot 1 (`F$`) |
| `$025B`     | `$0A5C` | `28`                      | Character          | `"("`                   |
| `$025C`     | `$0A5D` | `F7 0F`                   | 8-bit integer      | 15                      |
| `$025E`     | `$0A5F` | `29`                      | Character          | `")"`                   |
| `$025F`     | `$0A60` | `F3 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$0261`     | `$0A62` | `28`                      | Character          | `"("`                   |
| `$0262`     | `$0A63` | `F7 06`                   | 8-bit integer      | 6                       |
| `$0264`     | `$0A65` | `29`                      | Character          | `")"`                   |
| `$0265`     | `$0A66` | `F5 06 20 49 4E 46 4F 20` | String literal     | 6 bytes, `" INFO "`     |
| `$026D`     | `$0A6E` | `F3 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$026F`     | `$0A70` | `28`                      | Character          | `"("`                   |
| `$0270`     | `$0A71` | `F7 00`                   | 8-bit integer      | 0                       |
| `$0272`     | `$0A73` | `29`                      | Character          | `")"`                   |
| `$0273`     | `$0A74` | `00`                      | Line terminator    | `$00`                   |

### Line 180

| File offset | Address | Bytes                                                                                             | Field               | Value                                        |
| ----------- | ------- | ------------------------------------------------------------------------------------------------- | ------------------- | -------------------------------------------- |
| `$0274`     | `$0A75` | `A3 0A`                                                                                           | Next line           | `$0AA3`                                      |
| `$0276`     | `$0A77` | `B4 00`                                                                                           | Line number         | 180                                          |
| `$0278`     | `$0A79` | `B0`                                                                                              | Keyword             | `PRINT`                                      |
| `$0279`     | `$0A7A` | `3A`                                                                                              | Statement separator | `:`                                          |
| `$027A`     | `$0A7B` | `B0`                                                                                              | Keyword             | `PRINT`                                      |
| `$027B`     | `$0A7C` | `F3 01`                                                                                           | Variable reference  | STR array slot 1 (`F$`)                      |
| `$027D`     | `$0A7E` | `28`                                                                                              | Character           | `"("`                                        |
| `$027E`     | `$0A7F` | `F7 0A`                                                                                           | 8-bit integer       | 10                                           |
| `$0280`     | `$0A81` | `29`                                                                                              | Character           | `")"`                                        |
| `$0281`     | `$0A82` | `F5 1E 49 4E 56 45 52 53 45 20 53 57 41 50 53 20 54 48 45 4D 2C 20 46 4C 41 53 48 20 54 4F 4F 3A` | String literal      | 30 bytes, `"INVERSE SWAPS THEM, FLASH TOO:"` |
| `$02A1`     | `$0AA2` | `00`                                                                                              | Line terminator     | `$00`                                        |

### Line 190

| File offset | Address | Bytes                              | Field               | Value                   |
| ----------- | ------- | ---------------------------------- | ------------------- | ----------------------- |
| `$02A2`     | `$0AA3` | `02 0B`                            | Next line           | `$0B02`                 |
| `$02A4`     | `$0AA5` | `BE 00`                            | Line number         | 190                     |
| `$02A6`     | `$0AA7` | `B0`                               | Keyword             | `PRINT`                 |
| `$02A7`     | `$0AA8` | `F3 01`                            | Variable reference  | STR array slot 1 (`F$`) |
| `$02A9`     | `$0AAA` | `28`                               | Character           | `"("`                   |
| `$02AA`     | `$0AAB` | `F7 0D`                            | 8-bit integer       | 13                      |
| `$02AC`     | `$0AAD` | `29`                               | Character           | `")"`                   |
| `$02AD`     | `$0AAE` | `F3 00`                            | Variable reference  | STR array slot 0 (`B$`) |
| `$02AF`     | `$0AB0` | `28`                               | Character           | `"("`                   |
| `$02B0`     | `$0AB1` | `F7 02`                            | 8-bit integer       | 2                       |
| `$02B2`     | `$0AB3` | `29`                               | Character           | `")"`                   |
| `$02B3`     | `$0AB4` | `F5 08 20 4E 4F 52 4D 41 4C 20`    | String literal      | 8 bytes, `" NORMAL "`   |
| `$02BD`     | `$0ABE` | `3B`                               | Character           | `";"`                   |
| `$02BE`     | `$0ABF` | `3A`                               | Statement separator | `:`                     |
| `$02BF`     | `$0AC0` | `9A`                               | Keyword             | `INVERSE`               |
| `$02C0`     | `$0AC1` | `3A`                               | Statement separator | `:`                     |
| `$02C1`     | `$0AC2` | `B0`                               | Keyword             | `PRINT`                 |
| `$02C2`     | `$0AC3` | `F5 09 20 49 4E 56 45 52 53 45 20` | String literal      | 9 bytes, `" INVERSE "`  |
| `$02CD`     | `$0ACE` | `3B`                               | Character           | `";"`                   |
| `$02CE`     | `$0ACF` | `3A`                               | Statement separator | `:`                     |
| `$02CF`     | `$0AD0` | `99`                               | Keyword             | `NORMAL`                |
| `$02D0`     | `$0AD1` | `3A`                               | Statement separator | `:`                     |
| `$02D1`     | `$0AD2` | `B0`                               | Keyword             | `PRINT`                 |
| `$02D2`     | `$0AD3` | `F3 00`                            | Variable reference  | STR array slot 0 (`B$`) |
| `$02D4`     | `$0AD5` | `28`                               | Character           | `"("`                   |
| `$02D5`     | `$0AD6` | `F7 00`                            | 8-bit integer       | 0                       |
| `$02D7`     | `$0AD8` | `29`                               | Character           | `")"`                   |
| `$02D8`     | `$0AD9` | `F5 01 20`                         | String literal      | 1 bytes, `" "`          |
| `$02DB`     | `$0ADC` | `F3 00`                            | Variable reference  | STR array slot 0 (`B$`) |
| `$02DD`     | `$0ADE` | `28`                               | Character           | `"("`                   |
| `$02DE`     | `$0ADF` | `F7 02`                            | 8-bit integer       | 2                       |
| `$02E0`     | `$0AE1` | `29`                               | Character           | `")"`                   |
| `$02E1`     | `$0AE2` | `3B`                               | Character           | `";"`                   |
| `$02E2`     | `$0AE3` | `3A`                               | Statement separator | `:`                     |
| `$02E3`     | `$0AE4` | `9B`                               | Keyword             | `FLASH`                 |
| `$02E4`     | `$0AE5` | `3A`                               | Statement separator | `:`                     |
| `$02E5`     | `$0AE6` | `B0`                               | Keyword             | `PRINT`                 |
| `$02E6`     | `$0AE7` | `F5 07 20 46 4C 41 53 48 20`       | String literal      | 7 bytes, `" FLASH "`    |
| `$02EF`     | `$0AF0` | `3B`                               | Character           | `";"`                   |
| `$02F0`     | `$0AF1` | `3A`                               | Statement separator | `:`                     |
| `$02F1`     | `$0AF2` | `99`                               | Keyword             | `NORMAL`                |
| `$02F2`     | `$0AF3` | `3A`                               | Statement separator | `:`                     |
| `$02F3`     | `$0AF4` | `B0`                               | Keyword             | `PRINT`                 |
| `$02F4`     | `$0AF5` | `F3 01`                            | Variable reference  | STR array slot 1 (`F$`) |
| `$02F6`     | `$0AF7` | `28`                               | Character           | `"("`                   |
| `$02F7`     | `$0AF8` | `F7 0F`                            | 8-bit integer       | 15                      |
| `$02F9`     | `$0AFA` | `29`                               | Character           | `")"`                   |
| `$02FA`     | `$0AFB` | `F3 00`                            | Variable reference  | STR array slot 0 (`B$`) |
| `$02FC`     | `$0AFD` | `28`                               | Character           | `"("`                   |
| `$02FD`     | `$0AFE` | `F7 00`                            | 8-bit integer       | 0                       |
| `$02FF`     | `$0B00` | `29`                               | Character           | `")"`                   |
| `$0300`     | `$0B01` | `00`                               | Line terminator     | `$00`                   |

### Line 195

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0301`     | `$0B02` | `07 0B` | Next line       | `$0B07` |
| `$0303`     | `$0B04` | `C3 00` | Line number     | 195     |
| `$0305`     | `$0B06` | `00`    | Line terminator | `$00`   |

### Line 196

| File offset | Address | Bytes            | Field               | Value                   |
| ----------- | ------- | ---------------- | ------------------- | ----------------------- |
| `$0306`     | `$0B07` | `61 0B`          | Next line           | `$0B61`                 |
| `$0308`     | `$0B09` | `C4 00`          | Line number         | 196                     |
| `$030A`     | `$0B0B` | `F0 01`          | Variable reference  | STR slot 1 (`L$`)       |
| `$030C`     | `$0B0D` | `C5`             | Keyword             | `=`                     |
| `$030D`     | `$0B0E` | `F5 00`          | String literal      | 0 bytes, `""`           |
| `$030F`     | `$0B10` | `3A`             | Statement separator | `:`                     |
| `$0310`     | `$0B11` | `81`             | Keyword             | `FOR`                   |
| `$0311`     | `$0B12` | `EF 04`          | Variable reference  | INT slot 4 (`J%`)       |
| `$0313`     | `$0B14` | `C5`             | Keyword             | `=`                     |
| `$0314`     | `$0B15` | `F7 00`          | 8-bit integer       | 0                       |
| `$0316`     | `$0B17` | `B6`             | Keyword             | `TO`                    |
| `$0317`     | `$0B18` | `F7 1B`          | 8-bit integer       | 27                      |
| `$0319`     | `$0B1A` | `3A`             | Statement separator | `:`                     |
| `$031A`     | `$0B1B` | `F0 01`          | Variable reference  | STR slot 1 (`L$`)       |
| `$031C`     | `$0B1D` | `C5`             | Keyword             | `=`                     |
| `$031D`     | `$0B1E` | `F0 01`          | Variable reference  | STR slot 1 (`L$`)       |
| `$031F`     | `$0B20` | `BD`             | Keyword             | `+`                     |
| `$0320`     | `$0B21` | `F3 00`          | Variable reference  | STR array slot 0 (`B$`) |
| `$0322`     | `$0B23` | `28`             | Character           | `"("`                   |
| `$0323`     | `$0B24` | `EF 04`          | Variable reference  | INT slot 4 (`J%`)       |
| `$0325`     | `$0B26` | `BE`             | Keyword             | `-`                     |
| `$0326`     | `$0B27` | `C8`             | Keyword             | `INT`                   |
| `$0327`     | `$0B28` | `28`             | Character           | `"("`                   |
| `$0328`     | `$0B29` | `EF 04`          | Variable reference  | INT slot 4 (`J%`)       |
| `$032A`     | `$0B2B` | `C0`             | Keyword             | `/`                     |
| `$032B`     | `$0B2C` | `F7 10`          | 8-bit integer       | 16                      |
| `$032D`     | `$0B2E` | `29`             | Character           | `")"`                   |
| `$032E`     | `$0B2F` | `BF`             | Keyword             | `*`                     |
| `$032F`     | `$0B30` | `F7 10`          | 8-bit integer       | 16                      |
| `$0331`     | `$0B32` | `29`             | Character           | `")"`                   |
| `$0332`     | `$0B33` | `BD`             | Keyword             | `+`                     |
| `$0333`     | `$0B34` | `F5 03 20 20 20` | String literal      | 3 bytes, `"   "`        |
| `$0338`     | `$0B39` | `3A`             | Statement separator | `:`                     |
| `$0339`     | `$0B3A` | `82`             | Keyword             | `NEXT`                  |
| `$033A`     | `$0B3B` | `3A`             | Statement separator | `:`                     |
| `$033B`     | `$0B3C` | `81`             | Keyword             | `FOR`                   |
| `$033C`     | `$0B3D` | `EF 00`          | Variable reference  | INT slot 0 (`I%`)       |
| `$033E`     | `$0B3F` | `C5`             | Keyword             | `=`                     |
| `$033F`     | `$0B40` | `F7 00`          | 8-bit integer       | 0                       |
| `$0341`     | `$0B42` | `B6`             | Keyword             | `TO`                    |
| `$0342`     | `$0B43` | `F7 0F`          | 8-bit integer       | 15                      |
| `$0344`     | `$0B45` | `3A`             | Statement separator | `:`                     |
| `$0345`     | `$0B46` | `F3 03`          | Variable reference  | STR array slot 3 (`R$`) |
| `$0347`     | `$0B48` | `28`             | Character           | `"("`                   |
| `$0348`     | `$0B49` | `EF 00`          | Variable reference  | INT slot 0 (`I%`)       |
| `$034A`     | `$0B4B` | `29`             | Character           | `")"`                   |
| `$034B`     | `$0B4C` | `C5`             | Keyword             | `=`                     |
| `$034C`     | `$0B4D` | `DF`             | Keyword             | `MID$`                  |
| `$034D`     | `$0B4E` | `28`             | Character           | `"("`                   |
| `$034E`     | `$0B4F` | `F0 01`          | Variable reference  | STR slot 1 (`L$`)       |
| `$0350`     | `$0B51` | `2C`             | Character           | `","`                   |
| `$0351`     | `$0B52` | `EF 00`          | Variable reference  | INT slot 0 (`I%`)       |
| `$0353`     | `$0B54` | `BF`             | Keyword             | `*`                     |
| `$0354`     | `$0B55` | `F7 05`          | 8-bit integer       | 5                       |
| `$0356`     | `$0B57` | `BD`             | Keyword             | `+`                     |
| `$0357`     | `$0B58` | `F7 01`          | 8-bit integer       | 1                       |
| `$0359`     | `$0B5A` | `2C`             | Character           | `","`                   |
| `$035A`     | `$0B5B` | `F7 41`          | 8-bit integer       | 65                      |
| `$035C`     | `$0B5D` | `29`             | Character           | `")"`                   |
| `$035D`     | `$0B5E` | `3A`             | Statement separator | `:`                     |
| `$035E`     | `$0B5F` | `82`             | Keyword             | `NEXT`                  |
| `$035F`     | `$0B60` | `00`             | Line terminator     | `$00`                   |

### Line 200

| File offset | Address | Bytes                                                                                                                        | Field               | Value                                                 |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | ------------------- | ----------------------------------------------------- |
| `$0360`     | `$0B61` | `9F 0B`                                                                                                                      | Next line           | `$0B9F`                                               |
| `$0362`     | `$0B63` | `C8 00`                                                                                                                      | Line number         | 200                                                   |
| `$0364`     | `$0B65` | `B0`                                                                                                                         | Keyword             | `PRINT`                                               |
| `$0365`     | `$0B66` | `3A`                                                                                                                         | Statement separator | `:`                                                   |
| `$0366`     | `$0B67` | `B0`                                                                                                                         | Keyword             | `PRINT`                                               |
| `$0367`     | `$0B68` | `F3 01`                                                                                                                      | Variable reference  | STR array slot 1 (`F$`)                               |
| `$0369`     | `$0B6A` | `28`                                                                                                                         | Character           | `"("`                                                 |
| `$036A`     | `$0B6B` | `F7 07`                                                                                                                      | 8-bit integer       | 7                                                     |
| `$036C`     | `$0B6D` | `29`                                                                                                                         | Character           | `")"`                                                 |
| `$036D`     | `$0B6E` | `F5 27 50 52 45 53 53 20 41 20 4B 45 59 3A 20 54 48 45 20 43 4F 4C 4F 55 52 53 20 53 43 52 4F 4C 4C 20 57 49 54 48 20 49 54` | String literal      | 39 bytes, `"PRESS A KEY: THE COLOURS SCROLL WITH IT"` |
| `$0396`     | `$0B97` | `3B`                                                                                                                         | Character           | `";"`                                                 |
| `$0397`     | `$0B98` | `3A`                                                                                                                         | Statement separator | `:`                                                   |
| `$0398`     | `$0B99` | `B3`                                                                                                                         | Keyword             | `GET`                                                 |
| `$0399`     | `$0B9A` | `F0 03`                                                                                                                      | Variable reference  | STR slot 3 (`A$`)                                     |
| `$039B`     | `$0B9C` | `3A`                                                                                                                         | Statement separator | `:`                                                   |
| `$039C`     | `$0B9D` | `B0`                                                                                                                         | Keyword             | `PRINT`                                               |
| `$039D`     | `$0B9E` | `00`                                                                                                                         | Line terminator     | `$00`                                                 |

### Line 210

| File offset | Address | Bytes   | Field               | Value                   |
| ----------- | ------- | ------- | ------------------- | ----------------------- |
| `$039E`     | `$0B9F` | `C9 0B` | Next line           | `$0BC9`                 |
| `$03A0`     | `$0BA1` | `D2 00` | Line number         | 210                     |
| `$03A2`     | `$0BA3` | `81`    | Keyword             | `FOR`                   |
| `$03A3`     | `$0BA4` | `EF 00` | Variable reference  | INT slot 0 (`I%`)       |
| `$03A5`     | `$0BA6` | `C5`    | Keyword             | `=`                     |
| `$03A6`     | `$0BA7` | `F7 00` | 8-bit integer       | 0                       |
| `$03A8`     | `$0BA9` | `B6`    | Keyword             | `TO`                    |
| `$03A9`     | `$0BAA` | `F7 27` | 8-bit integer       | 39                      |
| `$03AB`     | `$0BAC` | `3A`    | Statement separator | `:`                     |
| `$03AC`     | `$0BAD` | `B0`    | Keyword             | `PRINT`                 |
| `$03AD`     | `$0BAE` | `F3 03` | Variable reference  | STR array slot 3 (`R$`) |
| `$03AF`     | `$0BB0` | `28`    | Character           | `"("`                   |
| `$03B0`     | `$0BB1` | `EF 00` | Variable reference  | INT slot 0 (`I%`)       |
| `$03B2`     | `$0BB3` | `BE`    | Keyword             | `-`                     |
| `$03B3`     | `$0BB4` | `C8`    | Keyword             | `INT`                   |
| `$03B4`     | `$0BB5` | `28`    | Character           | `"("`                   |
| `$03B5`     | `$0BB6` | `EF 00` | Variable reference  | INT slot 0 (`I%`)       |
| `$03B7`     | `$0BB8` | `C0`    | Keyword             | `/`                     |
| `$03B8`     | `$0BB9` | `F7 10` | 8-bit integer       | 16                      |
| `$03BA`     | `$0BBB` | `29`    | Character           | `")"`                   |
| `$03BB`     | `$0BBC` | `BF`    | Keyword             | `*`                     |
| `$03BC`     | `$0BBD` | `F7 10` | 8-bit integer       | 16                      |
| `$03BE`     | `$0BBF` | `29`    | Character           | `")"`                   |
| `$03BF`     | `$0BC0` | `F3 00` | Variable reference  | STR array slot 0 (`B$`) |
| `$03C1`     | `$0BC2` | `28`    | Character           | `"("`                   |
| `$03C2`     | `$0BC3` | `F7 00` | 8-bit integer       | 0                       |
| `$03C4`     | `$0BC5` | `29`    | Character           | `")"`                   |
| `$03C5`     | `$0BC6` | `3A`    | Statement separator | `:`                     |
| `$03C6`     | `$0BC7` | `82`    | Keyword             | `NEXT`                  |
| `$03C7`     | `$0BC8` | `00`    | Line terminator     | `$00`                   |

### Line 220

| File offset | Address | Bytes                                                                                                            | Field              | Value                                             |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | ------------------ | ------------------------------------------------- |
| `$03C8`     | `$0BC9` | `13 0C`                                                                                                          | Next line          | `$0C13`                                           |
| `$03CA`     | `$0BCB` | `DC 00`                                                                                                          | Line number        | 220                                               |
| `$03CC`     | `$0BCD` | `B0`                                                                                                             | Keyword            | `PRINT`                                           |
| `$03CD`     | `$0BCE` | `F3 01`                                                                                                          | Variable reference | STR array slot 1 (`F$`)                           |
| `$03CF`     | `$0BD0` | `28`                                                                                                             | Character          | `"("`                                             |
| `$03D0`     | `$0BD1` | `F7 0C`                                                                                                          | 8-bit integer      | 12                                                |
| `$03D2`     | `$0BD3` | `29`                                                                                                             | Character          | `")"`                                             |
| `$03D3`     | `$0BD4` | `F3 00`                                                                                                          | Variable reference | STR array slot 0 (`B$`)                           |
| `$03D5`     | `$0BD6` | `28`                                                                                                             | Character          | `"("`                                             |
| `$03D6`     | `$0BD7` | `F7 00`                                                                                                          | 8-bit integer      | 0                                                 |
| `$03D8`     | `$0BD9` | `29`                                                                                                             | Character          | `")"`                                             |
| `$03D9`     | `$0BDA` | `F5 23 54 48 45 20 43 4F 4E 53 4F 4C 45 20 53 54 41 59 53 20 4F 4E 3A 20 50 52 49 4E 54 20 43 48 52 24 28 36 29` | String literal     | 35 bytes, `"THE CONSOLE STAYS ON: PRINT CHR$(6)"` |
| `$03FE`     | `$0BFF` | `DB`                                                                                                             | Keyword            | `CHR$`                                            |
| `$03FF`     | `$0C00` | `28`                                                                                                             | Character          | `"("`                                             |
| `$0400`     | `$0C01` | `F7 22`                                                                                                          | 8-bit integer      | 34                                                |
| `$0402`     | `$0C03` | `29`                                                                                                             | Character          | `")"`                                             |
| `$0403`     | `$0C04` | `F5 01 44`                                                                                                       | String literal     | 1 bytes, `"D"`                                    |
| `$0406`     | `$0C07` | `DB`                                                                                                             | Keyword            | `CHR$`                                            |
| `$0407`     | `$0C08` | `28`                                                                                                             | Character          | `"("`                                             |
| `$0408`     | `$0C09` | `F7 22`                                                                                                          | 8-bit integer      | 34                                                |
| `$040A`     | `$0C0B` | `29`                                                                                                             | Character          | `")"`                                             |
| `$040B`     | `$0C0C` | `F3 01`                                                                                                          | Variable reference | STR array slot 1 (`F$`)                           |
| `$040D`     | `$0C0E` | `28`                                                                                                             | Character          | `"("`                                             |
| `$040E`     | `$0C0F` | `F7 0F`                                                                                                          | 8-bit integer      | 15                                                |
| `$0410`     | `$0C11` | `29`                                                                                                             | Character          | `")"`                                             |
| `$0411`     | `$0C12` | `00`                                                                                                             | Line terminator    | `$00`                                             |

### Line 230

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0412`     | `$0C13` | `19 0C` | Next line       | `$0C19` |
| `$0414`     | `$0C15` | `E6 00` | Line number     | 230     |
| `$0416`     | `$0C17` | `80`    | Keyword         | `END`   |
| `$0417`     | `$0C18` | `00`    | Line terminator | `$00`   |

### Line 1000

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0418`     | `$0C19` | `1E 0C` | Next line       | `$0C1E` |
| `$041A`     | `$0C1B` | `E8 03` | Line number     | 1000    |
| `$041C`     | `$0C1D` | `00`    | Line terminator | `$00`   |

### Line 1010

| File offset | Address | Bytes      | Field               | Value              |
| ----------- | ------- | ---------- | ------------------- | ------------------ |
| `$041D`     | `$0C1E` | `73 0C`    | Next line           | `$0C73`            |
| `$041F`     | `$0C20` | `F2 03`    | Line number         | 1010               |
| `$0421`     | `$0C22` | `AF`       | Keyword             | `POKE`             |
| `$0422`     | `$0C23` | `EC 06 C0` | 16-bit integer      | 49158              |
| `$0425`     | `$0C26` | `2C`       | Character           | `","`              |
| `$0426`     | `$0C27` | `F7 00`    | 8-bit integer       | 0                  |
| `$0428`     | `$0C29` | `3A`       | Statement separator | `:`                |
| `$0429`     | `$0C2A` | `EF 03`    | Variable reference  | INT slot 3 (`SL%`) |
| `$042B`     | `$0C2C` | `C5`       | Keyword             | `=`                |
| `$042C`     | `$0C2D` | `F7 00`    | 8-bit integer       | 0                  |
| `$042E`     | `$0C2F` | `3A`       | Statement separator | `:`                |
| `$042F`     | `$0C30` | `81`       | Keyword             | `FOR`              |
| `$0430`     | `$0C31` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)  |
| `$0432`     | `$0C33` | `C5`       | Keyword             | `=`                |
| `$0433`     | `$0C34` | `F7 01`    | 8-bit integer       | 1                  |
| `$0435`     | `$0C36` | `B6`       | Keyword             | `TO`               |
| `$0436`     | `$0C37` | `F7 07`    | 8-bit integer       | 7                  |
| `$0438`     | `$0C39` | `3A`       | Statement separator | `:`                |
| `$0439`     | `$0C3A` | `EE 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$043B`     | `$0C3C` | `C5`       | Keyword             | `=`                |
| `$043C`     | `$0C3D` | `EC 00 C0` | 16-bit integer      | 49152              |
| `$043F`     | `$0C40` | `BD`       | Keyword             | `+`                |
| `$0440`     | `$0C41` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)  |
| `$0442`     | `$0C43` | `BF`       | Keyword             | `*`                |
| `$0443`     | `$0C44` | `EC 00 01` | 16-bit integer      | 256                |
| `$0446`     | `$0C47` | `3A`       | Statement separator | `:`                |
| `$0447`     | `$0C48` | `A5`       | Keyword             | `IF`               |
| `$0448`     | `$0C49` | `D6`       | Keyword             | `PEEK`             |
| `$0449`     | `$0C4A` | `28`       | Character           | `"("`              |
| `$044A`     | `$0C4B` | `EE 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$044C`     | `$0C4D` | `BD`       | Keyword             | `+`                |
| `$044D`     | `$0C4E` | `F7 F0`    | 8-bit integer       | 240                |
| `$044F`     | `$0C50` | `29`       | Character           | `")"`              |
| `$0450`     | `$0C51` | `C5`       | Keyword             | `=`                |
| `$0451`     | `$0C52` | `F7 56`    | 8-bit integer       | 86                 |
| `$0453`     | `$0C54` | `C2`       | Keyword             | `AND`              |
| `$0454`     | `$0C55` | `D6`       | Keyword             | `PEEK`             |
| `$0455`     | `$0C56` | `28`       | Character           | `"("`              |
| `$0456`     | `$0C57` | `EE 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$0458`     | `$0C59` | `BD`       | Keyword             | `+`                |
| `$0459`     | `$0C5A` | `F7 F1`    | 8-bit integer       | 241                |
| `$045B`     | `$0C5C` | `29`       | Character           | `")"`              |
| `$045C`     | `$0C5D` | `C5`       | Keyword             | `=`                |
| `$045D`     | `$0C5E` | `F7 43`    | 8-bit integer       | 67                 |
| `$045F`     | `$0C60` | `C2`       | Keyword             | `AND`              |
| `$0460`     | `$0C61` | `D6`       | Keyword             | `PEEK`             |
| `$0461`     | `$0C62` | `28`       | Character           | `"("`              |
| `$0462`     | `$0C63` | `EE 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$0464`     | `$0C65` | `BD`       | Keyword             | `+`                |
| `$0465`     | `$0C66` | `F7 F2`    | 8-bit integer       | 242                |
| `$0467`     | `$0C68` | `29`       | Character           | `")"`              |
| `$0468`     | `$0C69` | `C4`       | Keyword             | `>`                |
| `$0469`     | `$0C6A` | `F7 03`    | 8-bit integer       | 3                  |
| `$046B`     | `$0C6C` | `B9`       | Keyword             | `THEN`             |
| `$046C`     | `$0C6D` | `EF 03`    | Variable reference  | INT slot 3 (`SL%`) |
| `$046E`     | `$0C6F` | `C5`       | Keyword             | `=`                |
| `$046F`     | `$0C70` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)  |
| `$0471`     | `$0C72` | `00`       | Line terminator     | `$00`              |

### Line 1020

| File offset | Address | Bytes   | Field               | Value              |
| ----------- | ------- | ------- | ------------------- | ------------------ |
| `$0472`     | `$0C73` | `7F 0C` | Next line           | `$0C7F`            |
| `$0474`     | `$0C75` | `FC 03` | Line number         | 1020               |
| `$0476`     | `$0C77` | `82`    | Keyword             | `NEXT`             |
| `$0477`     | `$0C78` | `3A`    | Statement separator | `:`                |
| `$0478`     | `$0C79` | `A5`    | Keyword             | `IF`               |
| `$0479`     | `$0C7A` | `EF 03` | Variable reference  | INT slot 3 (`SL%`) |
| `$047B`     | `$0C7C` | `B9`    | Keyword             | `THEN`             |
| `$047C`     | `$0C7D` | `A9`    | Keyword             | `RETURN`           |
| `$047D`     | `$0C7E` | `00`    | Line terminator     | `$00`              |

### Line 1030

| File offset | Address | Bytes                                                                                                                                       | Field               | Value                                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------- | ------------------- | ---------------------------------------------------------- |
| `$047E`     | `$0C7F` | `B5 0C`                                                                                                                                     | Next line           | `$0CB5`                                                    |
| `$0480`     | `$0C81` | `06 04`                                                                                                                                     | Line number         | 1030                                                       |
| `$0482`     | `$0C83` | `B0`                                                                                                                                        | Keyword             | `PRINT`                                                    |
| `$0483`     | `$0C84` | `F5 2C 4E 4F 20 56 49 44 45 4F 20 43 41 52 44 20 28 56 45 52 53 49 4F 4E 20 34 20 4F 52 20 4C 41 54 45 52 29 20 49 4E 20 41 20 53 4C 4F 54` | String literal      | 44 bytes, `"NO VIDEO CARD (VERSION 4 OR LATER) IN A SLOT"` |
| `$04B1`     | `$0CB2` | `3A`                                                                                                                                        | Statement separator | `:`                                                        |
| `$04B2`     | `$0CB3` | `80`                                                                                                                                        | Keyword             | `END`                                                      |
| `$04B3`     | `$0CB4` | `00`                                                                                                                                        | Line terminator     | `$00`                                                      |

### Line 1100

| File offset | Address | Bytes            | Field              | Value              |
| ----------- | ------- | ---------------- | ------------------ | ------------------ |
| `$04B4`     | `$0CB5` | `C7 0C`          | Next line          | `$0CC7`            |
| `$04B6`     | `$0CB7` | `4C 04`          | Line number        | 1100               |
| `$04B8`     | `$0CB9` | `B0`             | Keyword            | `PRINT`            |
| `$04B9`     | `$0CBA` | `DB`             | Keyword            | `CHR$`             |
| `$04BA`     | `$0CBB` | `28`             | Character          | `"("`              |
| `$04BB`     | `$0CBC` | `F7 04`          | 8-bit integer      | 4                  |
| `$04BD`     | `$0CBE` | `29`             | Character          | `")"`              |
| `$04BE`     | `$0CBF` | `F5 03 50 52 23` | String literal     | 3 bytes, `"PR#"`   |
| `$04C3`     | `$0CC4` | `EF 03`          | Variable reference | INT slot 3 (`SL%`) |
| `$04C5`     | `$0CC6` | `00`             | Line terminator    | `$00`              |

### Line 1130

| File offset | Address | Bytes                                                   | Field               | Value                          |
| ----------- | ------- | ------------------------------------------------------- | ------------------- | ------------------------------ |
| `$04C6`     | `$0CC7` | `13 0D`                                                 | Next line           | `$0D13`                        |
| `$04C8`     | `$0CC9` | `6A 04`                                                 | Line number         | 1130                           |
| `$04CA`     | `$0CCB` | `F0 02`                                                 | Variable reference  | STR slot 2 (`H$`)              |
| `$04CC`     | `$0CCD` | `C5`                                                    | Keyword             | `=`                            |
| `$04CD`     | `$0CCE` | `F5 10 30 31 32 33 34 35 36 37 38 39 41 42 43 44 45 46` | String literal      | 16 bytes, `"0123456789ABCDEF"` |
| `$04DF`     | `$0CE0` | `3A`                                                    | Statement separator | `:`                            |
| `$04E0`     | `$0CE1` | `85`                                                    | Keyword             | `DIM`                          |
| `$04E1`     | `$0CE2` | `F3 01`                                                 | Variable reference  | STR array slot 1 (`F$`)        |
| `$04E3`     | `$0CE4` | `28`                                                    | Character           | `"("`                          |
| `$04E4`     | `$0CE5` | `F7 0F`                                                 | 8-bit integer       | 15                             |
| `$04E6`     | `$0CE7` | `29`                                                    | Character           | `")"`                          |
| `$04E7`     | `$0CE8` | `2C`                                                    | Character           | `","`                          |
| `$04E8`     | `$0CE9` | `F3 00`                                                 | Variable reference  | STR array slot 0 (`B$`)        |
| `$04EA`     | `$0CEB` | `28`                                                    | Character           | `"("`                          |
| `$04EB`     | `$0CEC` | `F7 0F`                                                 | 8-bit integer       | 15                             |
| `$04ED`     | `$0CEE` | `29`                                                    | Character           | `")"`                          |
| `$04EE`     | `$0CEF` | `2C`                                                    | Character           | `","`                          |
| `$04EF`     | `$0CF0` | `F3 04`                                                 | Variable reference  | STR array slot 4 (`N$`)        |
| `$04F1`     | `$0CF2` | `28`                                                    | Character           | `"("`                          |
| `$04F2`     | `$0CF3` | `F7 0F`                                                 | 8-bit integer       | 15                             |
| `$04F4`     | `$0CF5` | `29`                                                    | Character           | `")"`                          |
| `$04F5`     | `$0CF6` | `2C`                                                    | Character           | `","`                          |
| `$04F6`     | `$0CF7` | `F2 00`                                                 | Variable reference  | INT array slot 0 (`R%`)        |
| `$04F8`     | `$0CF9` | `28`                                                    | Character           | `"("`                          |
| `$04F9`     | `$0CFA` | `F7 07`                                                 | 8-bit integer       | 7                              |
| `$04FB`     | `$0CFC` | `29`                                                    | Character           | `")"`                          |
| `$04FC`     | `$0CFD` | `2C`                                                    | Character           | `","`                          |
| `$04FD`     | `$0CFE` | `F3 02`                                                 | Variable reference  | STR array slot 2 (`D$`)        |
| `$04FF`     | `$0D00` | `28`                                                    | Character           | `"("`                          |
| `$0500`     | `$0D01` | `F7 0F`                                                 | 8-bit integer       | 15                             |
| `$0502`     | `$0D03` | `29`                                                    | Character           | `")"`                          |
| `$0503`     | `$0D04` | `2C`                                                    | Character           | `","`                          |
| `$0504`     | `$0D05` | `F3 05`                                                 | Variable reference  | STR array slot 5 (`E$`)        |
| `$0506`     | `$0D07` | `28`                                                    | Character           | `"("`                          |
| `$0507`     | `$0D08` | `F7 0F`                                                 | 8-bit integer       | 15                             |
| `$0509`     | `$0D0A` | `29`                                                    | Character           | `")"`                          |
| `$050A`     | `$0D0B` | `2C`                                                    | Character           | `","`                          |
| `$050B`     | `$0D0C` | `F3 03`                                                 | Variable reference  | STR array slot 3 (`R$`)        |
| `$050D`     | `$0D0E` | `28`                                                    | Character           | `"("`                          |
| `$050E`     | `$0D0F` | `F7 0F`                                                 | 8-bit integer       | 15                             |
| `$0510`     | `$0D11` | `29`                                                    | Character           | `")"`                          |
| `$0511`     | `$0D12` | `00`                                                    | Line terminator     | `$00`                          |

### Line 1140

| File offset | Address | Bytes      | Field               | Value                   |
| ----------- | ------- | ---------- | ------------------- | ----------------------- |
| `$0512`     | `$0D13` | `7B 0D`    | Next line           | `$0D7B`                 |
| `$0514`     | `$0D15` | `74 04`    | Line number         | 1140                    |
| `$0516`     | `$0D17` | `81`       | Keyword             | `FOR`                   |
| `$0517`     | `$0D18` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$0519`     | `$0D1A` | `C5`       | Keyword             | `=`                     |
| `$051A`     | `$0D1B` | `F7 00`    | 8-bit integer       | 0                       |
| `$051C`     | `$0D1D` | `B6`       | Keyword             | `TO`                    |
| `$051D`     | `$0D1E` | `F7 0F`    | 8-bit integer       | 15                      |
| `$051F`     | `$0D20` | `3A`       | Statement separator | `:`                     |
| `$0520`     | `$0D21` | `F3 02`    | Variable reference  | STR array slot 2 (`D$`) |
| `$0522`     | `$0D23` | `28`       | Character           | `"("`                   |
| `$0523`     | `$0D24` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$0525`     | `$0D26` | `29`       | Character           | `")"`                   |
| `$0526`     | `$0D27` | `C5`       | Keyword             | `=`                     |
| `$0527`     | `$0D28` | `DF`       | Keyword             | `MID$`                  |
| `$0528`     | `$0D29` | `28`       | Character           | `"("`                   |
| `$0529`     | `$0D2A` | `F0 02`    | Variable reference  | STR slot 2 (`H$`)       |
| `$052B`     | `$0D2C` | `2C`       | Character           | `","`                   |
| `$052C`     | `$0D2D` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$052E`     | `$0D2F` | `BD`       | Keyword             | `+`                     |
| `$052F`     | `$0D30` | `F7 01`    | 8-bit integer       | 1                       |
| `$0531`     | `$0D32` | `2C`       | Character           | `","`                   |
| `$0532`     | `$0D33` | `F7 01`    | 8-bit integer       | 1                       |
| `$0534`     | `$0D35` | `29`       | Character           | `")"`                   |
| `$0535`     | `$0D36` | `3A`       | Statement separator | `:`                     |
| `$0536`     | `$0D37` | `F3 05`    | Variable reference  | STR array slot 5 (`E$`) |
| `$0538`     | `$0D39` | `28`       | Character           | `"("`                   |
| `$0539`     | `$0D3A` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$053B`     | `$0D3C` | `29`       | Character           | `")"`                   |
| `$053C`     | `$0D3D` | `C5`       | Keyword             | `=`                     |
| `$053D`     | `$0D3E` | `F5 01 20` | String literal      | 1 bytes, `" "`          |
| `$0540`     | `$0D41` | `BD`       | Keyword             | `+`                     |
| `$0541`     | `$0D42` | `F3 02`    | Variable reference  | STR array slot 2 (`D$`) |
| `$0543`     | `$0D44` | `28`       | Character           | `"("`                   |
| `$0544`     | `$0D45` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$0546`     | `$0D47` | `29`       | Character           | `")"`                   |
| `$0547`     | `$0D48` | `3A`       | Statement separator | `:`                     |
| `$0548`     | `$0D49` | `F3 01`    | Variable reference  | STR array slot 1 (`F$`) |
| `$054A`     | `$0D4B` | `28`       | Character           | `"("`                   |
| `$054B`     | `$0D4C` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$054D`     | `$0D4E` | `29`       | Character           | `")"`                   |
| `$054E`     | `$0D4F` | `C5`       | Keyword             | `=`                     |
| `$054F`     | `$0D50` | `DB`       | Keyword             | `CHR$`                  |
| `$0550`     | `$0D51` | `28`       | Character           | `"("`                   |
| `$0551`     | `$0D52` | `F7 06`    | 8-bit integer       | 6                       |
| `$0553`     | `$0D54` | `29`       | Character           | `")"`                   |
| `$0554`     | `$0D55` | `BD`       | Keyword             | `+`                     |
| `$0555`     | `$0D56` | `F3 02`    | Variable reference  | STR array slot 2 (`D$`) |
| `$0557`     | `$0D58` | `28`       | Character           | `"("`                   |
| `$0558`     | `$0D59` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$055A`     | `$0D5B` | `29`       | Character           | `")"`                   |
| `$055B`     | `$0D5C` | `3A`       | Statement separator | `:`                     |
| `$055C`     | `$0D5D` | `F3 00`    | Variable reference  | STR array slot 0 (`B$`) |
| `$055E`     | `$0D5F` | `28`       | Character           | `"("`                   |
| `$055F`     | `$0D60` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$0561`     | `$0D62` | `29`       | Character           | `")"`                   |
| `$0562`     | `$0D63` | `C5`       | Keyword             | `=`                     |
| `$0563`     | `$0D64` | `DB`       | Keyword             | `CHR$`                  |
| `$0564`     | `$0D65` | `28`       | Character           | `"("`                   |
| `$0565`     | `$0D66` | `F7 02`    | 8-bit integer       | 2                       |
| `$0567`     | `$0D68` | `29`       | Character           | `")"`                   |
| `$0568`     | `$0D69` | `BD`       | Keyword             | `+`                     |
| `$0569`     | `$0D6A` | `F3 02`    | Variable reference  | STR array slot 2 (`D$`) |
| `$056B`     | `$0D6C` | `28`       | Character           | `"("`                   |
| `$056C`     | `$0D6D` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$056E`     | `$0D6F` | `29`       | Character           | `")"`                   |
| `$056F`     | `$0D70` | `3A`       | Statement separator | `:`                     |
| `$0570`     | `$0D71` | `86`       | Keyword             | `READ`                  |
| `$0571`     | `$0D72` | `F3 04`    | Variable reference  | STR array slot 4 (`N$`) |
| `$0573`     | `$0D74` | `28`       | Character           | `"("`                   |
| `$0574`     | `$0D75` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$0576`     | `$0D77` | `29`       | Character           | `")"`                   |
| `$0577`     | `$0D78` | `3A`       | Statement separator | `:`                     |
| `$0578`     | `$0D79` | `82`       | Keyword             | `NEXT`                  |
| `$0579`     | `$0D7A` | `00`       | Line terminator     | `$00`                   |

### Line 1150

| File offset | Address | Bytes   | Field               | Value                   |
| ----------- | ------- | ------- | ------------------- | ----------------------- |
| `$057A`     | `$0D7B` | `95 0D` | Next line           | `$0D95`                 |
| `$057C`     | `$0D7D` | `7E 04` | Line number         | 1150                    |
| `$057E`     | `$0D7F` | `81`    | Keyword             | `FOR`                   |
| `$057F`     | `$0D80` | `EF 00` | Variable reference  | INT slot 0 (`I%`)       |
| `$0581`     | `$0D82` | `C5`    | Keyword             | `=`                     |
| `$0582`     | `$0D83` | `F7 00` | 8-bit integer       | 0                       |
| `$0584`     | `$0D85` | `B6`    | Keyword             | `TO`                    |
| `$0585`     | `$0D86` | `F7 07` | 8-bit integer       | 7                       |
| `$0587`     | `$0D88` | `3A`    | Statement separator | `:`                     |
| `$0588`     | `$0D89` | `86`    | Keyword             | `READ`                  |
| `$0589`     | `$0D8A` | `F2 00` | Variable reference  | INT array slot 0 (`R%`) |
| `$058B`     | `$0D8C` | `28`    | Character           | `"("`                   |
| `$058C`     | `$0D8D` | `EF 00` | Variable reference  | INT slot 0 (`I%`)       |
| `$058E`     | `$0D8F` | `29`    | Character           | `")"`                   |
| `$058F`     | `$0D90` | `3A`    | Statement separator | `:`                     |
| `$0590`     | `$0D91` | `82`    | Keyword             | `NEXT`                  |
| `$0591`     | `$0D92` | `3A`    | Statement separator | `:`                     |
| `$0592`     | `$0D93` | `A9`    | Keyword             | `RETURN`                |
| `$0593`     | `$0D94` | `00`    | Line terminator     | `$00`                   |

### Line 1160

| File offset | Address | Bytes                                    | Field           | Value           |
| ----------- | ------- | ---------------------------------------- | --------------- | --------------- |
| `$0594`     | `$0D95` | `F2 0D`                                  | Next line       | `$0DF2`         |
| `$0596`     | `$0D97` | `88 04`                                  | Line number     | 1160            |
| `$0598`     | `$0D99` | `83 F1 0D`                               | DATA            | Ends at `$0DF1` |
| `$059B`     | `$0D9C` | `02 05 42 4C 41 43 4B`                   | DATA item       | `"BLACK"`       |
| `$05A2`     | `$0DA3` | `02 08 44 45 45 50 20 52 45 44`          | DATA item       | `"DEEP RED"`    |
| `$05AC`     | `$0DAD` | `02 09 44 41 52 4B 20 42 4C 55 45`       | DATA item       | `"DARK BLUE"`   |
| `$05B7`     | `$0DB8` | `02 06 50 55 52 50 4C 45`                | DATA item       | `"PURPLE"`      |
| `$05BF`     | `$0DC0` | `02 0A 44 41 52 4B 20 47 52 45 45 4E`    | DATA item       | `"DARK GREEN"`  |
| `$05CB`     | `$0DCC` | `02 09 44 41 52 4B 20 47 52 41 59`       | DATA item       | `"DARK GRAY"`   |
| `$05D6`     | `$0DD7` | `02 0B 4D 45 44 49 55 4D 20 42 4C 55 45` | DATA item       | `"MEDIUM BLUE"` |
| `$05E3`     | `$0DE4` | `02 0A 4C 49 47 48 54 20 42 4C 55 45`    | DATA item       | `"LIGHT BLUE"`  |
| `$05EF`     | `$0DF0` | `00`                                     | DATA terminator | `$00`           |
| `$05F0`     | `$0DF1` | `00`                                     | Line terminator | `$00`           |

### Line 1170

| File offset | Address | Bytes                                    | Field           | Value           |
| ----------- | ------- | ---------------------------------------- | --------------- | --------------- |
| `$05F1`     | `$0DF2` | `44 0E`                                  | Next line       | `$0E44`         |
| `$05F3`     | `$0DF4` | `92 04`                                  | Line number     | 1170            |
| `$05F5`     | `$0DF6` | `83 43 0E`                               | DATA            | Ends at `$0E43` |
| `$05F8`     | `$0DF9` | `02 05 42 52 4F 57 4E`                   | DATA item       | `"BROWN"`       |
| `$05FF`     | `$0E00` | `02 06 4F 52 41 4E 47 45`                | DATA item       | `"ORANGE"`      |
| `$0607`     | `$0E08` | `02 0A 4C 49 47 48 54 20 47 52 41 59`    | DATA item       | `"LIGHT GRAY"`  |
| `$0613`     | `$0E14` | `02 04 50 49 4E 4B`                      | DATA item       | `"PINK"`        |
| `$0619`     | `$0E1A` | `02 0B 4C 49 47 48 54 20 47 52 45 45 4E` | DATA item       | `"LIGHT GREEN"` |
| `$0626`     | `$0E27` | `02 06 59 45 4C 4C 4F 57`                | DATA item       | `"YELLOW"`      |
| `$062E`     | `$0E2F` | `02 0A 41 51 55 41 4D 41 52 49 4E 45`    | DATA item       | `"AQUAMARINE"`  |
| `$063A`     | `$0E3B` | `02 05 57 48 49 54 45`                   | DATA item       | `"WHITE"`       |
| `$0641`     | `$0E42` | `00`                                     | DATA terminator | `$00`           |
| `$0642`     | `$0E43` | `00`                                     | Line terminator | `$00`           |

### Line 1180

| File offset | Address | Bytes      | Field           | Value           |
| ----------- | ------- | ---------- | --------------- | --------------- |
| `$0643`     | `$0E44` | `5D 0E`    | Next line       | `$0E5D`         |
| `$0645`     | `$0E46` | `9C 04`    | Line number     | 1180            |
| `$0647`     | `$0E48` | `83 5C 0E` | DATA            | Ends at `$0E5C` |
| `$064A`     | `$0E4B` | `EB 01`    | DATA item       | 1               |
| `$064C`     | `$0E4D` | `EB 09`    | DATA item       | 9               |
| `$064E`     | `$0E4F` | `EB 0D`    | DATA item       | 13              |
| `$0650`     | `$0E51` | `EB 0C`    | DATA item       | 12              |
| `$0652`     | `$0E53` | `EB 0E`    | DATA item       | 14              |
| `$0654`     | `$0E55` | `EB 07`    | DATA item       | 7               |
| `$0656`     | `$0E57` | `EB 06`    | DATA item       | 6               |
| `$0658`     | `$0E59` | `EB 03`    | DATA item       | 3               |
| `$065A`     | `$0E5B` | `00`       | DATA terminator | `$00`           |
| `$065B`     | `$0E5C` | `00`       | Line terminator | `$00`           |

### Line 1200

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$065C`     | `$0E5D` | `62 0E` | Next line       | `$0E62` |
| `$065E`     | `$0E5F` | `B0 04` | Line number     | 1200    |
| `$0660`     | `$0E61` | `00`    | Line terminator | `$00`   |

### Line 1210

| File offset | Address | Bytes   | Field               | Value             |
| ----------- | ------- | ------- | ------------------- | ----------------- |
| `$0661`     | `$0E62` | `82 0E` | Next line           | `$0E82`           |
| `$0663`     | `$0E64` | `BA 04` | Line number         | 1210              |
| `$0665`     | `$0E66` | `B0`    | Keyword             | `PRINT`           |
| `$0666`     | `$0E67` | `F0 00` | Variable reference  | STR slot 0 (`T$`) |
| `$0668`     | `$0E69` | `3B`    | Character           | `";"`             |
| `$0669`     | `$0E6A` | `3A`    | Statement separator | `:`               |
| `$066A`     | `$0E6B` | `A5`    | Keyword             | `IF`              |
| `$066B`     | `$0E6C` | `D7`    | Keyword             | `LEN`             |
| `$066C`     | `$0E6D` | `28`    | Character           | `"("`             |
| `$066D`     | `$0E6E` | `F0 00` | Variable reference  | STR slot 0 (`T$`) |
| `$066F`     | `$0E70` | `29`    | Character           | `")"`             |
| `$0670`     | `$0E71` | `C6`    | Keyword             | `<`               |
| `$0671`     | `$0E72` | `EF 02` | Variable reference  | INT slot 2 (`W%`) |
| `$0673`     | `$0E74` | `B9`    | Keyword             | `THEN`            |
| `$0674`     | `$0E75` | `B0`    | Keyword             | `PRINT`           |
| `$0675`     | `$0E76` | `B8`    | Keyword             | `SPC(`            |
| `$0676`     | `$0E77` | `EF 02` | Variable reference  | INT slot 2 (`W%`) |
| `$0678`     | `$0E79` | `BE`    | Keyword             | `-`               |
| `$0679`     | `$0E7A` | `D7`    | Keyword             | `LEN`             |
| `$067A`     | `$0E7B` | `28`    | Character           | `"("`             |
| `$067B`     | `$0E7C` | `F0 00` | Variable reference  | STR slot 0 (`T$`) |
| `$067D`     | `$0E7E` | `29`    | Character           | `")"`             |
| `$067E`     | `$0E7F` | `29`    | Character           | `")"`             |
| `$067F`     | `$0E80` | `3B`    | Character           | `";"`             |
| `$0680`     | `$0E81` | `00`    | Line terminator     | `$00`             |

### Line 1220

| File offset | Address | Bytes   | Field           | Value    |
| ----------- | ------- | ------- | --------------- | -------- |
| `$0681`     | `$0E82` | `88 0E` | Next line       | `$0E88`  |
| `$0683`     | `$0E84` | `C4 04` | Line number     | 1220     |
| `$0685`     | `$0E86` | `A9`    | Keyword         | `RETURN` |
| `$0686`     | `$0E87` | `00`    | Line terminator | `$00`    |

### Line 1300

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0687`     | `$0E88` | `8D 0E` | Next line       | `$0E8D` |
| `$0689`     | `$0E8A` | `14 05` | Line number     | 1300    |
| `$068B`     | `$0E8C` | `00`    | Line terminator | `$00`   |

### Line 1310

| File offset | Address | Bytes   | Field               | Value             |
| ----------- | ------- | ------- | ------------------- | ----------------- |
| `$068C`     | `$0E8D` | `AA 0E` | Next line           | `$0EAA`           |
| `$068E`     | `$0E8F` | `1E 05` | Line number         | 1310              |
| `$0690`     | `$0E91` | `EF 05` | Variable reference  | INT slot 5 (`C%`) |
| `$0692`     | `$0E93` | `C5`    | Keyword             | `=`               |
| `$0693`     | `$0E94` | `F7 0F` | 8-bit integer       | 15                |
| `$0695`     | `$0E96` | `3A`    | Statement separator | `:`               |
| `$0696`     | `$0E97` | `A5`    | Keyword             | `IF`              |
| `$0697`     | `$0E98` | `EF 01` | Variable reference  | INT slot 1 (`K%`) |
| `$0699`     | `$0E9A` | `C5`    | Keyword             | `=`               |
| `$069A`     | `$0E9B` | `F7 07` | 8-bit integer       | 7                 |
| `$069C`     | `$0E9D` | `C3`    | Keyword             | `OR`              |
| `$069D`     | `$0E9E` | `EF 01` | Variable reference  | INT slot 1 (`K%`) |
| `$069F`     | `$0EA0` | `C4`    | Keyword             | `>`               |
| `$06A0`     | `$0EA1` | `F7 08` | 8-bit integer       | 8                 |
| `$06A2`     | `$0EA3` | `B9`    | Keyword             | `THEN`            |
| `$06A3`     | `$0EA4` | `EF 05` | Variable reference  | INT slot 5 (`C%`) |
| `$06A5`     | `$0EA6` | `C5`    | Keyword             | `=`               |
| `$06A6`     | `$0EA7` | `F7 00` | 8-bit integer       | 0                 |
| `$06A8`     | `$0EA9` | `00`    | Line terminator     | `$00`             |

### Line 1320

| File offset | Address | Bytes      | Field               | Value                   |
| ----------- | ------- | ---------- | ------------------- | ----------------------- |
| `$06A9`     | `$0EAA` | `E2 0E`    | Next line           | `$0EE2`                 |
| `$06AB`     | `$0EAC` | `28 05`    | Line number         | 1320                    |
| `$06AD`     | `$0EAE` | `B0`       | Keyword             | `PRINT`                 |
| `$06AE`     | `$0EAF` | `F3 01`    | Variable reference  | STR array slot 1 (`F$`) |
| `$06B0`     | `$0EB1` | `28`       | Character           | `"("`                   |
| `$06B1`     | `$0EB2` | `EF 05`    | Variable reference  | INT slot 5 (`C%`)       |
| `$06B3`     | `$0EB4` | `29`       | Character           | `")"`                   |
| `$06B4`     | `$0EB5` | `F3 00`    | Variable reference  | STR array slot 0 (`B$`) |
| `$06B6`     | `$0EB7` | `28`       | Character           | `"("`                   |
| `$06B7`     | `$0EB8` | `EF 01`    | Variable reference  | INT slot 1 (`K%`)       |
| `$06B9`     | `$0EBA` | `29`       | Character           | `")"`                   |
| `$06BA`     | `$0EBB` | `F3 05`    | Variable reference  | STR array slot 5 (`E$`) |
| `$06BC`     | `$0EBD` | `28`       | Character           | `"("`                   |
| `$06BD`     | `$0EBE` | `EF 01`    | Variable reference  | INT slot 1 (`K%`)       |
| `$06BF`     | `$0EC0` | `29`       | Character           | `")"`                   |
| `$06C0`     | `$0EC1` | `F5 01 20` | String literal      | 1 bytes, `" "`          |
| `$06C3`     | `$0EC4` | `F3 01`    | Variable reference  | STR array slot 1 (`F$`) |
| `$06C5`     | `$0EC6` | `28`       | Character           | `"("`                   |
| `$06C6`     | `$0EC7` | `EF 01`    | Variable reference  | INT slot 1 (`K%`)       |
| `$06C8`     | `$0EC9` | `29`       | Character           | `")"`                   |
| `$06C9`     | `$0ECA` | `F3 00`    | Variable reference  | STR array slot 0 (`B$`) |
| `$06CB`     | `$0ECC` | `28`       | Character           | `"("`                   |
| `$06CC`     | `$0ECD` | `F7 00`    | 8-bit integer       | 0                       |
| `$06CE`     | `$0ECF` | `29`       | Character           | `")"`                   |
| `$06CF`     | `$0ED0` | `3B`       | Character           | `";"`                   |
| `$06D0`     | `$0ED1` | `3A`       | Statement separator | `:`                     |
| `$06D1`     | `$0ED2` | `A5`       | Keyword             | `IF`                    |
| `$06D2`     | `$0ED3` | `EF 01`    | Variable reference  | INT slot 1 (`K%`)       |
| `$06D4`     | `$0ED5` | `C5`       | Keyword             | `=`                     |
| `$06D5`     | `$0ED6` | `F7 00`    | 8-bit integer       | 0                       |
| `$06D7`     | `$0ED8` | `B9`       | Keyword             | `THEN`                  |
| `$06D8`     | `$0ED9` | `B0`       | Keyword             | `PRINT`                 |
| `$06D9`     | `$0EDA` | `F3 00`    | Variable reference  | STR array slot 0 (`B$`) |
| `$06DB`     | `$0EDC` | `28`       | Character           | `"("`                   |
| `$06DC`     | `$0EDD` | `F7 05`    | 8-bit integer       | 5                       |
| `$06DE`     | `$0EDF` | `29`       | Character           | `")"`                   |
| `$06DF`     | `$0EE0` | `3B`       | Character           | `";"`                   |
| `$06E0`     | `$0EE1` | `00`       | Line terminator     | `$00`                   |

### Line 1330

| File offset | Address | Bytes         | Field               | Value                   |
| ----------- | ------- | ------------- | ------------------- | ----------------------- |
| `$06E1`     | `$0EE2` | `00 00`       | Next line           | `$0000` (last line)     |
| `$06E3`     | `$0EE4` | `32 05`       | Line number         | 1330                    |
| `$06E5`     | `$0EE6` | `F0 00`       | Variable reference  | STR slot 0 (`T$`)       |
| `$06E7`     | `$0EE8` | `C5`          | Keyword             | `=`                     |
| `$06E8`     | `$0EE9` | `F5 01 20`    | String literal      | 1 bytes, `" "`          |
| `$06EB`     | `$0EEC` | `BD`          | Keyword             | `+`                     |
| `$06EC`     | `$0EED` | `F3 04`       | Variable reference  | STR array slot 4 (`N$`) |
| `$06EE`     | `$0EEF` | `28`          | Character           | `"("`                   |
| `$06EF`     | `$0EF0` | `EF 01`       | Variable reference  | INT slot 1 (`K%`)       |
| `$06F1`     | `$0EF2` | `29`          | Character           | `")"`                   |
| `$06F2`     | `$0EF3` | `3A`          | Statement separator | `:`                     |
| `$06F3`     | `$0EF4` | `EF 02`       | Variable reference  | INT slot 2 (`W%`)       |
| `$06F5`     | `$0EF6` | `C5`          | Keyword             | `=`                     |
| `$06F6`     | `$0EF7` | `F7 11`       | 8-bit integer       | 17                      |
| `$06F8`     | `$0EF9` | `3A`          | Statement separator | `:`                     |
| `$06F9`     | `$0EFA` | `A8`          | Keyword             | `GOSUB`                 |
| `$06FA`     | `$0EFB` | `5D 0E B0 04` | Line target         | Line 1200 → `$0E5D`     |
| `$06FE`     | `$0EFF` | `3A`          | Statement separator | `:`                     |
| `$06FF`     | `$0F00` | `A9`          | Keyword             | `RETURN`                |
| `$0700`     | `$0F01` | `00`          | Line terminator     | `$00`                   |
