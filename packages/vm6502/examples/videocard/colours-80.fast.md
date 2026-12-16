# Applesoft2 fast-form program

Load address `$0801` · 1946 bytes · 42 lines · 3 DATA statements

## Header

| File offset | Address | Bytes   | Field                      | Value     |
| ----------- | ------- | ------- | -------------------------- | --------- |
| `$0000`     | `$0801` | `A2 07` | Magic / version            | `$A2` / 7 |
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
| `$000F`     | `$0810` | `9B 0F` | Program end (exclusive)    | `$0F9B`   |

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
| `$0062`     | `$0863` | `35 0E 88 04` | DATA pointer | `$0E35` (file offset `$0634`), line 1160, token at `$0E32` |
| `$0066`     | `$0867` | `92 0E 92 04` | DATA pointer | `$0E92` (file offset `$0691`), line 1170, token at `$0E8F` |
| `$006A`     | `$086B` | `E4 0E 9C 04` | DATA pointer | `$0EE4` (file offset `$06E3`), line 1180, token at `$0EE1` |
| `$006E`     | `$086F` | `00 00`       | Terminator   | `$0000`                                                    |

## Lines

### Line 5

| File offset | Address | Bytes   | Field           | Value    |
| ----------- | ------- | ------- | --------------- | -------- |
| `$0070`     | `$0871` | `82 08` | Next line       | `$0882`  |
| `$0072`     | `$0873` | `05 00` | Line number     | 5        |
| `$0074`     | `$0875` | `B4`    | Keyword         | `DEFINT` |
| `$0075`     | `$0876` | `43`    | Character       | `"C"`    |
| `$0076`     | `$0877` | `2C`    | Character       | `","`    |
| `$0077`     | `$0878` | `49`    | Character       | `"I"`    |
| `$0078`     | `$0879` | `BE`    | Keyword         | `-`      |
| `$0079`     | `$087A` | `4B`    | Character       | `"K"`    |
| `$007A`     | `$087B` | `2C`    | Character       | `","`    |
| `$007B`     | `$087C` | `52`    | Character       | `"R"`    |
| `$007C`     | `$087D` | `2C`    | Character       | `","`    |
| `$007D`     | `$087E` | `53`    | Character       | `"S"`    |
| `$007E`     | `$087F` | `2C`    | Character       | `","`    |
| `$007F`     | `$0880` | `57`    | Character       | `"W"`    |
| `$0080`     | `$0881` | `00`    | Line terminator | `$00`    |

### Line 10

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0081`     | `$0882` | `87 08` | Next line       | `$0887` |
| `$0083`     | `$0884` | `0A 00` | Line number     | 10      |
| `$0085`     | `$0886` | `00`    | Line terminator | `$00`   |

### Line 20

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0086`     | `$0887` | `8C 08` | Next line       | `$088C` |
| `$0088`     | `$0889` | `14 00` | Line number     | 20      |
| `$008A`     | `$088B` | `00`    | Line terminator | `$00`   |

### Line 30

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$008B`     | `$088C` | `91 08` | Next line       | `$0891` |
| `$008D`     | `$088E` | `1E 00` | Line number     | 30      |
| `$008F`     | `$0890` | `00`    | Line terminator | `$00`   |

### Line 40

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0090`     | `$0891` | `96 08` | Next line       | `$0896` |
| `$0092`     | `$0893` | `28 00` | Line number     | 40      |
| `$0094`     | `$0895` | `00`    | Line terminator | `$00`   |

### Line 50

| File offset | Address | Bytes         | Field           | Value               |
| ----------- | ------- | ------------- | --------------- | ------------------- |
| `$0095`     | `$0896` | `A0 08`       | Next line       | `$08A0`             |
| `$0097`     | `$0898` | `32 00`       | Line number     | 50                  |
| `$0099`     | `$089A` | `A8`          | Keyword         | `GOSUB`             |
| `$009A`     | `$089B` | `A2 0C E8 03` | Line target     | Line 1000 → `$0CA2` |
| `$009E`     | `$089F` | `00`          | Line terminator | `$00`               |

### Line 60

| File offset | Address | Bytes         | Field           | Value               |
| ----------- | ------- | ------------- | --------------- | ------------------- |
| `$009F`     | `$08A0` | `AA 08`       | Next line       | `$08AA`             |
| `$00A1`     | `$08A2` | `3C 00`       | Line number     | 60                  |
| `$00A3`     | `$08A4` | `A8`          | Keyword         | `GOSUB`             |
| `$00A4`     | `$08A5` | `3E 0D 4C 04` | Line target     | Line 1100 → `$0D3E` |
| `$00A8`     | `$08A9` | `00`          | Line terminator | `$00`               |

### Line 100

| File offset | Address | Bytes   | Field               | Value                   |
| ----------- | ------- | ------- | ------------------- | ----------------------- |
| `$00A9`     | `$08AA` | `BF 08` | Next line           | `$08BF`                 |
| `$00AB`     | `$08AC` | `64 00` | Line number         | 100                     |
| `$00AD`     | `$08AE` | `B0`    | Keyword             | `PRINT`                 |
| `$00AE`     | `$08AF` | `F7 01` | Variable reference  | STR array slot 1 (`F$`) |
| `$00B0`     | `$08B1` | `28`    | Character           | `"("`                   |
| `$00B1`     | `$08B2` | `EC 0F` | 8-bit integer       | 15                      |
| `$00B3`     | `$08B4` | `29`    | Character           | `")"`                   |
| `$00B4`     | `$08B5` | `F7 00` | Variable reference  | STR array slot 0 (`B$`) |
| `$00B6`     | `$08B7` | `28`    | Character           | `"("`                   |
| `$00B7`     | `$08B8` | `EC 00` | 8-bit integer       | 0                       |
| `$00B9`     | `$08BA` | `29`    | Character           | `")"`                   |
| `$00BA`     | `$08BB` | `3B`    | Character           | `";"`                   |
| `$00BB`     | `$08BC` | `3A`    | Statement separator | `:`                     |
| `$00BC`     | `$08BD` | `96`    | Keyword             | `HOME`                  |
| `$00BD`     | `$08BE` | `00`    | Line terminator     | `$00`                   |

### Line 110

| File offset | Address | Bytes                                                                                                                                                         | Field               | Value                                                            |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------- | ---------------------------------------------------------------- |
| `$00BE`     | `$08BF` | `16 09`                                                                                                                                                       | Next line           | `$0916`                                                          |
| `$00C0`     | `$08C1` | `6E 00`                                                                                                                                                       | Line number         | 110                                                              |
| `$00C2`     | `$08C3` | `B0`                                                                                                                                                          | Keyword             | `PRINT`                                                          |
| `$00C3`     | `$08C4` | `F7 01`                                                                                                                                                       | Variable reference  | STR array slot 1 (`F$`)                                          |
| `$00C5`     | `$08C6` | `28`                                                                                                                                                          | Character           | `"("`                                                            |
| `$00C6`     | `$08C7` | `EC 0F`                                                                                                                                                       | 8-bit integer       | 15                                                               |
| `$00C8`     | `$08C9` | `29`                                                                                                                                                          | Character           | `")"`                                                            |
| `$00C9`     | `$08CA` | `F7 00`                                                                                                                                                       | Variable reference  | STR array slot 0 (`B$`)                                          |
| `$00CB`     | `$08CC` | `28`                                                                                                                                                          | Character           | `"("`                                                            |
| `$00CC`     | `$08CD` | `EC 02`                                                                                                                                                       | 8-bit integer       | 2                                                                |
| `$00CE`     | `$08CF` | `29`                                                                                                                                                          | Character           | `")"`                                                            |
| `$00CF`     | `$08D0` | `3B`                                                                                                                                                          | Character           | `";"`                                                            |
| `$00D0`     | `$08D1` | `3A`                                                                                                                                                          | Statement separator | `:`                                                              |
| `$00D1`     | `$08D2` | `F4 00`                                                                                                                                                       | Variable reference  | STR slot 0 (`T$`)                                                |
| `$00D3`     | `$08D4` | `C5`                                                                                                                                                          | Keyword             | `=`                                                              |
| `$00D4`     | `$08D5` | `F1 32 20 56 69 64 65 6F 20 63 61 72 64 3A 20 74 68 65 20 2F 2F 65 27 73 20 74 65 78 74 20 69 6E 20 63 6F 6C 6F 75 72 73 2C 20 38 30 20 63 6F 6C 75 6D 6E 73` | String literal      | 50 bytes, `" Video card: the //e's text in colours, 80 columns"` |
| `$0108`     | `$0909` | `3A`                                                                                                                                                          | Statement separator | `:`                                                              |
| `$0109`     | `$090A` | `F3 03`                                                                                                                                                       | Variable reference  | INT slot 3 (`W%`)                                                |
| `$010B`     | `$090C` | `C5`                                                                                                                                                          | Keyword             | `=`                                                              |
| `$010C`     | `$090D` | `EC 50`                                                                                                                                                       | 8-bit integer       | 80                                                               |
| `$010E`     | `$090F` | `3A`                                                                                                                                                          | Statement separator | `:`                                                              |
| `$010F`     | `$0910` | `A8`                                                                                                                                                          | Keyword             | `GOSUB`                                                          |
| `$0110`     | `$0911` | `F6 0E B0 04`                                                                                                                                                 | Line target         | Line 1200 → `$0EF6`                                              |
| `$0114`     | `$0915` | `00`                                                                                                                                                          | Line terminator     | `$00`                                                            |

### Line 120

| File offset | Address | Bytes   | Field              | Value                   |
| ----------- | ------- | ------- | ------------------ | ----------------------- |
| `$0115`     | `$0916` | `22 09` | Next line          | `$0922`                 |
| `$0117`     | `$0918` | `78 00` | Line number        | 120                     |
| `$0119`     | `$091A` | `B0`    | Keyword            | `PRINT`                 |
| `$011A`     | `$091B` | `F7 00` | Variable reference | STR array slot 0 (`B$`) |
| `$011C`     | `$091D` | `28`    | Character          | `"("`                   |
| `$011D`     | `$091E` | `EC 00` | 8-bit integer      | 0                       |
| `$011F`     | `$0920` | `29`    | Character          | `")"`                   |
| `$0120`     | `$0921` | `00`    | Line terminator    | `$00`                   |

### Line 130

| File offset | Address | Bytes         | Field               | Value               |
| ----------- | ------- | ------------- | ------------------- | ------------------- |
| `$0121`     | `$0922` | `50 09`       | Next line           | `$0950`             |
| `$0123`     | `$0924` | `82 00`       | Line number         | 130                 |
| `$0125`     | `$0926` | `81`          | Keyword             | `FOR`               |
| `$0126`     | `$0927` | `F3 00`       | Variable reference  | INT slot 0 (`I%`)   |
| `$0128`     | `$0929` | `C5`          | Keyword             | `=`                 |
| `$0129`     | `$092A` | `EC 00`       | 8-bit integer       | 0                   |
| `$012B`     | `$092C` | `B6`          | Keyword             | `TO`                |
| `$012C`     | `$092D` | `EC 03`       | 8-bit integer       | 3                   |
| `$012E`     | `$092F` | `3A`          | Statement separator | `:`                 |
| `$012F`     | `$0930` | `81`          | Keyword             | `FOR`               |
| `$0130`     | `$0931` | `F3 01`       | Variable reference  | INT slot 1 (`J%`)   |
| `$0132`     | `$0933` | `C5`          | Keyword             | `=`                 |
| `$0133`     | `$0934` | `EC 00`       | 8-bit integer       | 0                   |
| `$0135`     | `$0936` | `B6`          | Keyword             | `TO`                |
| `$0136`     | `$0937` | `EC 0C`       | 8-bit integer       | 12                  |
| `$0138`     | `$0939` | `BC`          | Keyword             | `STEP`              |
| `$0139`     | `$093A` | `EC 04`       | 8-bit integer       | 4                   |
| `$013B`     | `$093C` | `3A`          | Statement separator | `:`                 |
| `$013C`     | `$093D` | `F3 02`       | Variable reference  | INT slot 2 (`K%`)   |
| `$013E`     | `$093F` | `C5`          | Keyword             | `=`                 |
| `$013F`     | `$0940` | `F3 00`       | Variable reference  | INT slot 0 (`I%`)   |
| `$0141`     | `$0942` | `BD`          | Keyword             | `+`                 |
| `$0142`     | `$0943` | `F3 01`       | Variable reference  | INT slot 1 (`J%`)   |
| `$0144`     | `$0945` | `3A`          | Statement separator | `:`                 |
| `$0145`     | `$0946` | `A8`          | Keyword             | `GOSUB`             |
| `$0146`     | `$0947` | `21 0F 14 05` | Line target         | Line 1300 → `$0F21` |
| `$014A`     | `$094B` | `3A`          | Statement separator | `:`                 |
| `$014B`     | `$094C` | `82`          | Keyword             | `NEXT`              |
| `$014C`     | `$094D` | `3A`          | Statement separator | `:`                 |
| `$014D`     | `$094E` | `82`          | Keyword             | `NEXT`              |
| `$014E`     | `$094F` | `00`          | Line terminator     | `$00`               |

### Line 140

| File offset | Address | Bytes                                                                                                                                                                                                      | Field              | Value                                                                           |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------ | ------------------------------------------------------------------------------- |
| `$014F`     | `$0950` | `A5 09`                                                                                                                                                                                                    | Next line          | `$09A5`                                                                         |
| `$0151`     | `$0952` | `8C 00`                                                                                                                                                                                                    | Line number        | 140                                                                             |
| `$0153`     | `$0954` | `B0`                                                                                                                                                                                                       | Keyword            | `PRINT`                                                                         |
| `$0154`     | `$0955` | `F7 01`                                                                                                                                                                                                    | Variable reference | STR array slot 1 (`F$`)                                                         |
| `$0156`     | `$0957` | `28`                                                                                                                                                                                                       | Character          | `"("`                                                                           |
| `$0157`     | `$0958` | `EC 0A`                                                                                                                                                                                                    | 8-bit integer      | 10                                                                              |
| `$0159`     | `$095A` | `29`                                                                                                                                                                                                       | Character          | `")"`                                                                           |
| `$015A`     | `$095B` | `F7 00`                                                                                                                                                                                                    | Variable reference | STR array slot 0 (`B$`)                                                         |
| `$015C`     | `$095D` | `28`                                                                                                                                                                                                       | Character          | `"("`                                                                           |
| `$015D`     | `$095E` | `EC 00`                                                                                                                                                                                                    | 8-bit integer      | 0                                                                               |
| `$015F`     | `$0960` | `29`                                                                                                                                                                                                       | Character          | `")"`                                                                           |
| `$0160`     | `$0961` | `F1 41 54 68 65 20 32 35 36 20 70 61 69 72 73 3A 20 74 68 65 20 66 6F 72 65 67 72 6F 75 6E 64 20 61 63 72 6F 73 73 2C 20 74 68 65 20 62 61 63 6B 67 72 6F 75 6E 64 20 64 6F 77 6E 20 28 66 67 2F 62 67 29` | String literal     | 65 bytes, `"The 256 pairs: the foreground across, the background down (fg/bg)"` |
| `$01A3`     | `$09A4` | `00`                                                                                                                                                                                                       | Line terminator    | `$00`                                                                           |

### Line 145

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$01A4`     | `$09A5` | `AA 09` | Next line       | `$09AA` |
| `$01A6`     | `$09A7` | `91 00` | Line number     | 145     |
| `$01A8`     | `$09A9` | `00`    | Line terminator | `$00`   |

### Line 150

| File offset | Address | Bytes      | Field               | Value                   |
| ----------- | ------- | ---------- | ------------------- | ----------------------- |
| `$01A9`     | `$09AA` | `F5 09`    | Next line           | `$09F5`                 |
| `$01AB`     | `$09AC` | `96 00`    | Line number         | 150                     |
| `$01AD`     | `$09AE` | `81`       | Keyword             | `FOR`                   |
| `$01AE`     | `$09AF` | `F3 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$01B0`     | `$09B1` | `C5`       | Keyword             | `=`                     |
| `$01B1`     | `$09B2` | `EC 00`    | 8-bit integer       | 0                       |
| `$01B3`     | `$09B4` | `B6`       | Keyword             | `TO`                    |
| `$01B4`     | `$09B5` | `EC 0F`    | 8-bit integer       | 15                      |
| `$01B6`     | `$09B7` | `3A`       | Statement separator | `:`                     |
| `$01B7`     | `$09B8` | `F4 02`    | Variable reference  | STR slot 2 (`C$`)       |
| `$01B9`     | `$09BA` | `C5`       | Keyword             | `=`                     |
| `$01BA`     | `$09BB` | `F7 00`    | Variable reference  | STR array slot 0 (`B$`) |
| `$01BC`     | `$09BD` | `28`       | Character           | `"("`                   |
| `$01BD`     | `$09BE` | `F3 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$01BF`     | `$09C0` | `29`       | Character           | `")"`                   |
| `$01C0`     | `$09C1` | `3A`       | Statement separator | `:`                     |
| `$01C1`     | `$09C2` | `F4 03`    | Variable reference  | STR slot 3 (`S$`)       |
| `$01C3`     | `$09C4` | `C5`       | Keyword             | `=`                     |
| `$01C4`     | `$09C5` | `F1 01 2F` | String literal      | 1 bytes, `"/"`          |
| `$01C7`     | `$09C8` | `BD`       | Keyword             | `+`                     |
| `$01C8`     | `$09C9` | `F7 02`    | Variable reference  | STR array slot 2 (`D$`) |
| `$01CA`     | `$09CB` | `28`       | Character           | `"("`                   |
| `$01CB`     | `$09CC` | `F3 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$01CD`     | `$09CE` | `29`       | Character           | `")"`                   |
| `$01CE`     | `$09CF` | `BD`       | Keyword             | `+`                     |
| `$01CF`     | `$09D0` | `F1 01 20` | String literal      | 1 bytes, `" "`          |
| `$01D2`     | `$09D3` | `3A`       | Statement separator | `:`                     |
| `$01D3`     | `$09D4` | `81`       | Keyword             | `FOR`                   |
| `$01D4`     | `$09D5` | `F3 01`    | Variable reference  | INT slot 1 (`J%`)       |
| `$01D6`     | `$09D7` | `C5`       | Keyword             | `=`                     |
| `$01D7`     | `$09D8` | `EC 00`    | 8-bit integer       | 0                       |
| `$01D9`     | `$09DA` | `B6`       | Keyword             | `TO`                    |
| `$01DA`     | `$09DB` | `EC 0F`    | 8-bit integer       | 15                      |
| `$01DC`     | `$09DD` | `3A`       | Statement separator | `:`                     |
| `$01DD`     | `$09DE` | `B0`       | Keyword             | `PRINT`                 |
| `$01DE`     | `$09DF` | `F7 01`    | Variable reference  | STR array slot 1 (`F$`) |
| `$01E0`     | `$09E1` | `28`       | Character           | `"("`                   |
| `$01E1`     | `$09E2` | `F3 01`    | Variable reference  | INT slot 1 (`J%`)       |
| `$01E3`     | `$09E4` | `29`       | Character           | `")"`                   |
| `$01E4`     | `$09E5` | `F4 02`    | Variable reference  | STR slot 2 (`C$`)       |
| `$01E6`     | `$09E7` | `F7 03`    | Variable reference  | STR array slot 3 (`E$`) |
| `$01E8`     | `$09E9` | `28`       | Character           | `"("`                   |
| `$01E9`     | `$09EA` | `F3 01`    | Variable reference  | INT slot 1 (`J%`)       |
| `$01EB`     | `$09EC` | `29`       | Character           | `")"`                   |
| `$01EC`     | `$09ED` | `F4 03`    | Variable reference  | STR slot 3 (`S$`)       |
| `$01EE`     | `$09EF` | `3B`       | Character           | `";"`                   |
| `$01EF`     | `$09F0` | `3A`       | Statement separator | `:`                     |
| `$01F0`     | `$09F1` | `82`       | Keyword             | `NEXT`                  |
| `$01F1`     | `$09F2` | `3A`       | Statement separator | `:`                     |
| `$01F2`     | `$09F3` | `82`       | Keyword             | `NEXT`                  |
| `$01F3`     | `$09F4` | `00`       | Line terminator     | `$00`                   |

### Line 155

| File offset | Address | Bytes            | Field               | Value                   |
| ----------- | ------- | ---------------- | ------------------- | ----------------------- |
| `$01F4`     | `$09F5` | `4F 0A`          | Next line           | `$0A4F`                 |
| `$01F6`     | `$09F7` | `9B 00`          | Line number         | 155                     |
| `$01F8`     | `$09F9` | `F4 01`          | Variable reference  | STR slot 1 (`L$`)       |
| `$01FA`     | `$09FB` | `C5`             | Keyword             | `=`                     |
| `$01FB`     | `$09FC` | `F1 00`          | String literal      | 0 bytes, `""`           |
| `$01FD`     | `$09FE` | `3A`             | Statement separator | `:`                     |
| `$01FE`     | `$09FF` | `81`             | Keyword             | `FOR`                   |
| `$01FF`     | `$0A00` | `F3 01`          | Variable reference  | INT slot 1 (`J%`)       |
| `$0201`     | `$0A02` | `C5`             | Keyword             | `=`                     |
| `$0202`     | `$0A03` | `EC 00`          | 8-bit integer       | 0                       |
| `$0204`     | `$0A05` | `B6`             | Keyword             | `TO`                    |
| `$0205`     | `$0A06` | `EC 28`          | 8-bit integer       | 40                      |
| `$0207`     | `$0A08` | `3A`             | Statement separator | `:`                     |
| `$0208`     | `$0A09` | `F4 01`          | Variable reference  | STR slot 1 (`L$`)       |
| `$020A`     | `$0A0B` | `C5`             | Keyword             | `=`                     |
| `$020B`     | `$0A0C` | `F4 01`          | Variable reference  | STR slot 1 (`L$`)       |
| `$020D`     | `$0A0E` | `BD`             | Keyword             | `+`                     |
| `$020E`     | `$0A0F` | `F7 00`          | Variable reference  | STR array slot 0 (`B$`) |
| `$0210`     | `$0A11` | `28`             | Character           | `"("`                   |
| `$0211`     | `$0A12` | `F3 01`          | Variable reference  | INT slot 1 (`J%`)       |
| `$0213`     | `$0A14` | `BE`             | Keyword             | `-`                     |
| `$0214`     | `$0A15` | `C8`             | Keyword             | `INT`                   |
| `$0215`     | `$0A16` | `28`             | Character           | `"("`                   |
| `$0216`     | `$0A17` | `F3 01`          | Variable reference  | INT slot 1 (`J%`)       |
| `$0218`     | `$0A19` | `C0`             | Keyword             | `/`                     |
| `$0219`     | `$0A1A` | `EC 10`          | 8-bit integer       | 16                      |
| `$021B`     | `$0A1C` | `29`             | Character           | `")"`                   |
| `$021C`     | `$0A1D` | `BF`             | Keyword             | `*`                     |
| `$021D`     | `$0A1E` | `EC 10`          | 8-bit integer       | 16                      |
| `$021F`     | `$0A20` | `29`             | Character           | `")"`                   |
| `$0220`     | `$0A21` | `BD`             | Keyword             | `+`                     |
| `$0221`     | `$0A22` | `F1 03 20 20 20` | String literal      | 3 bytes, `"   "`        |
| `$0226`     | `$0A27` | `3A`             | Statement separator | `:`                     |
| `$0227`     | `$0A28` | `82`             | Keyword             | `NEXT`                  |
| `$0228`     | `$0A29` | `3A`             | Statement separator | `:`                     |
| `$0229`     | `$0A2A` | `81`             | Keyword             | `FOR`                   |
| `$022A`     | `$0A2B` | `F3 00`          | Variable reference  | INT slot 0 (`I%`)       |
| `$022C`     | `$0A2D` | `C5`             | Keyword             | `=`                     |
| `$022D`     | `$0A2E` | `EC 00`          | 8-bit integer       | 0                       |
| `$022F`     | `$0A30` | `B6`             | Keyword             | `TO`                    |
| `$0230`     | `$0A31` | `EC 0F`          | 8-bit integer       | 15                      |
| `$0232`     | `$0A33` | `3A`             | Statement separator | `:`                     |
| `$0233`     | `$0A34` | `F7 04`          | Variable reference  | STR array slot 4 (`R$`) |
| `$0235`     | `$0A36` | `28`             | Character           | `"("`                   |
| `$0236`     | `$0A37` | `F3 00`          | Variable reference  | INT slot 0 (`I%`)       |
| `$0238`     | `$0A39` | `29`             | Character           | `")"`                   |
| `$0239`     | `$0A3A` | `C5`             | Keyword             | `=`                     |
| `$023A`     | `$0A3B` | `DF`             | Keyword             | `MID$`                  |
| `$023B`     | `$0A3C` | `28`             | Character           | `"("`                   |
| `$023C`     | `$0A3D` | `F4 01`          | Variable reference  | STR slot 1 (`L$`)       |
| `$023E`     | `$0A3F` | `2C`             | Character           | `","`                   |
| `$023F`     | `$0A40` | `F3 00`          | Variable reference  | INT slot 0 (`I%`)       |
| `$0241`     | `$0A42` | `BF`             | Keyword             | `*`                     |
| `$0242`     | `$0A43` | `EC 05`          | 8-bit integer       | 5                       |
| `$0244`     | `$0A45` | `BD`             | Keyword             | `+`                     |
| `$0245`     | `$0A46` | `EC 01`          | 8-bit integer       | 1                       |
| `$0247`     | `$0A48` | `2C`             | Character           | `","`                   |
| `$0248`     | `$0A49` | `EC 82`          | 8-bit integer       | 130                     |
| `$024A`     | `$0A4B` | `29`             | Character           | `")"`                   |
| `$024B`     | `$0A4C` | `3A`             | Statement separator | `:`                     |
| `$024C`     | `$0A4D` | `82`             | Keyword             | `NEXT`                  |
| `$024D`     | `$0A4E` | `00`             | Line terminator     | `$00`                   |

### Line 160

| File offset | Address | Bytes                                                                                                                                          | Field               | Value                                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------------------------- | ------------------- | ----------------------------------------------------------- |
| `$024E`     | `$0A4F` | `97 0A`                                                                                                                                        | Next line           | `$0A97`                                                     |
| `$0250`     | `$0A51` | `A0 00`                                                                                                                                        | Line number         | 160                                                         |
| `$0252`     | `$0A53` | `B0`                                                                                                                                           | Keyword             | `PRINT`                                                     |
| `$0253`     | `$0A54` | `F7 01`                                                                                                                                        | Variable reference  | STR array slot 1 (`F$`)                                     |
| `$0255`     | `$0A56` | `28`                                                                                                                                           | Character           | `"("`                                                       |
| `$0256`     | `$0A57` | `EC 07`                                                                                                                                        | 8-bit integer       | 7                                                           |
| `$0258`     | `$0A59` | `29`                                                                                                                                           | Character           | `")"`                                                       |
| `$0259`     | `$0A5A` | `F7 00`                                                                                                                                        | Variable reference  | STR array slot 0 (`B$`)                                     |
| `$025B`     | `$0A5C` | `28`                                                                                                                                           | Character           | `"("`                                                       |
| `$025C`     | `$0A5D` | `EC 00`                                                                                                                                        | 8-bit integer       | 0                                                           |
| `$025E`     | `$0A5F` | `29`                                                                                                                                           | Character           | `")"`                                                       |
| `$025F`     | `$0A60` | `F1 2D 50 72 65 73 73 20 61 20 6B 65 79 3A 20 74 68 65 20 63 6F 6C 6F 75 72 73 20 73 63 72 6F 6C 6C 20 77 69 74 68 20 74 68 65 20 74 65 78 74` | String literal      | 45 bytes, `"Press a key: the colours scroll with the text"` |
| `$028E`     | `$0A8F` | `3B`                                                                                                                                           | Character           | `";"`                                                       |
| `$028F`     | `$0A90` | `3A`                                                                                                                                           | Statement separator | `:`                                                         |
| `$0290`     | `$0A91` | `B3`                                                                                                                                           | Keyword             | `GET`                                                       |
| `$0291`     | `$0A92` | `F4 05`                                                                                                                                        | Variable reference  | STR slot 5 (`A$`)                                           |
| `$0293`     | `$0A94` | `3A`                                                                                                                                           | Statement separator | `:`                                                         |
| `$0294`     | `$0A95` | `B0`                                                                                                                                           | Keyword             | `PRINT`                                                     |
| `$0295`     | `$0A96` | `00`                                                                                                                                           | Line terminator     | `$00`                                                       |

### Line 170

| File offset | Address | Bytes   | Field               | Value                   |
| ----------- | ------- | ------- | ------------------- | ----------------------- |
| `$0296`     | `$0A97` | `C1 0A` | Next line           | `$0AC1`                 |
| `$0298`     | `$0A99` | `AA 00` | Line number         | 170                     |
| `$029A`     | `$0A9B` | `81`    | Keyword             | `FOR`                   |
| `$029B`     | `$0A9C` | `F3 00` | Variable reference  | INT slot 0 (`I%`)       |
| `$029D`     | `$0A9E` | `C5`    | Keyword             | `=`                     |
| `$029E`     | `$0A9F` | `EC 00` | 8-bit integer       | 0                       |
| `$02A0`     | `$0AA1` | `B6`    | Keyword             | `TO`                    |
| `$02A1`     | `$0AA2` | `EC 27` | 8-bit integer       | 39                      |
| `$02A3`     | `$0AA4` | `3A`    | Statement separator | `:`                     |
| `$02A4`     | `$0AA5` | `B0`    | Keyword             | `PRINT`                 |
| `$02A5`     | `$0AA6` | `F7 04` | Variable reference  | STR array slot 4 (`R$`) |
| `$02A7`     | `$0AA8` | `28`    | Character           | `"("`                   |
| `$02A8`     | `$0AA9` | `F3 00` | Variable reference  | INT slot 0 (`I%`)       |
| `$02AA`     | `$0AAB` | `BE`    | Keyword             | `-`                     |
| `$02AB`     | `$0AAC` | `C8`    | Keyword             | `INT`                   |
| `$02AC`     | `$0AAD` | `28`    | Character           | `"("`                   |
| `$02AD`     | `$0AAE` | `F3 00` | Variable reference  | INT slot 0 (`I%`)       |
| `$02AF`     | `$0AB0` | `C0`    | Keyword             | `/`                     |
| `$02B0`     | `$0AB1` | `EC 10` | 8-bit integer       | 16                      |
| `$02B2`     | `$0AB3` | `29`    | Character           | `")"`                   |
| `$02B3`     | `$0AB4` | `BF`    | Keyword             | `*`                     |
| `$02B4`     | `$0AB5` | `EC 10` | 8-bit integer       | 16                      |
| `$02B6`     | `$0AB7` | `29`    | Character           | `")"`                   |
| `$02B7`     | `$0AB8` | `F7 00` | Variable reference  | STR array slot 0 (`B$`) |
| `$02B9`     | `$0ABA` | `28`    | Character           | `"("`                   |
| `$02BA`     | `$0ABB` | `EC 00` | 8-bit integer       | 0                       |
| `$02BC`     | `$0ABD` | `29`    | Character           | `")"`                   |
| `$02BD`     | `$0ABE` | `3A`    | Statement separator | `:`                     |
| `$02BE`     | `$0ABF` | `82`    | Keyword             | `NEXT`                  |
| `$02BF`     | `$0AC0` | `00`    | Line terminator     | `$00`                   |

### Line 180

| File offset | Address | Bytes                                                               | Field              | Value                              |
| ----------- | ------- | ------------------------------------------------------------------- | ------------------ | ---------------------------------- |
| `$02C0`     | `$0AC1` | `E3 0A`                                                             | Next line          | `$0AE3`                            |
| `$02C2`     | `$0AC3` | `B4 00`                                                             | Line number        | 180                                |
| `$02C4`     | `$0AC5` | `B0`                                                                | Keyword            | `PRINT`                            |
| `$02C5`     | `$0AC6` | `F7 01`                                                             | Variable reference | STR array slot 1 (`F$`)            |
| `$02C7`     | `$0AC8` | `28`                                                                | Character          | `"("`                              |
| `$02C8`     | `$0AC9` | `EC 0A`                                                             | 8-bit integer      | 10                                 |
| `$02CA`     | `$0ACB` | `29`                                                                | Character          | `")"`                              |
| `$02CB`     | `$0ACC` | `F1 14 41 20 70 65 6E 20 70 65 72 20 63 68 61 72 61 63 74 65 72 3A` | String literal     | 20 bytes, `"A pen per character:"` |
| `$02E1`     | `$0AE2` | `00`                                                                | Line terminator    | `$00`                              |

### Line 190

| File offset | Address | Bytes                                                                                                                                                                                          | Field               | Value                                                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------- | --------------------------------------------------------------------------- |
| `$02E2`     | `$0AE3` | `5F 0B`                                                                                                                                                                                        | Next line           | `$0B5F`                                                                     |
| `$02E4`     | `$0AE5` | `BE 00`                                                                                                                                                                                        | Line number         | 190                                                                         |
| `$02E6`     | `$0AE7` | `F4 00`                                                                                                                                                                                        | Variable reference  | STR slot 0 (`T$`)                                                           |
| `$02E8`     | `$0AE9` | `C5`                                                                                                                                                                                           | Keyword             | `=`                                                                         |
| `$02E9`     | `$0AEA` | `F1 3D 53 69 78 74 65 65 6E 20 70 65 6E 73 2C 20 61 6E 79 20 63 68 61 72 61 63 74 65 72 2C 20 61 6E 79 20 63 65 6C 6C 2C 20 69 6E 20 38 30 20 63 6F 6C 75 6D 6E 73 20 61 73 20 69 6E 20 34 30` | String literal      | 61 bytes, `"Sixteen pens, any character, any cell, in 80 columns as in 40"` |
| `$0328`     | `$0B29` | `3A`                                                                                                                                                                                           | Statement separator | `:`                                                                         |
| `$0329`     | `$0B2A` | `81`                                                                                                                                                                                           | Keyword             | `FOR`                                                                       |
| `$032A`     | `$0B2B` | `F3 00`                                                                                                                                                                                        | Variable reference  | INT slot 0 (`I%`)                                                           |
| `$032C`     | `$0B2D` | `C5`                                                                                                                                                                                           | Keyword             | `=`                                                                         |
| `$032D`     | `$0B2E` | `EC 01`                                                                                                                                                                                        | 8-bit integer       | 1                                                                           |
| `$032F`     | `$0B30` | `B6`                                                                                                                                                                                           | Keyword             | `TO`                                                                        |
| `$0330`     | `$0B31` | `D7`                                                                                                                                                                                           | Keyword             | `LEN`                                                                       |
| `$0331`     | `$0B32` | `28`                                                                                                                                                                                           | Character           | `"("`                                                                       |
| `$0332`     | `$0B33` | `F4 00`                                                                                                                                                                                        | Variable reference  | STR slot 0 (`T$`)                                                           |
| `$0334`     | `$0B35` | `29`                                                                                                                                                                                           | Character           | `")"`                                                                       |
| `$0335`     | `$0B36` | `3A`                                                                                                                                                                                           | Statement separator | `:`                                                                         |
| `$0336`     | `$0B37` | `B0`                                                                                                                                                                                           | Keyword             | `PRINT`                                                                     |
| `$0337`     | `$0B38` | `F7 01`                                                                                                                                                                                        | Variable reference  | STR array slot 1 (`F$`)                                                     |
| `$0339`     | `$0B3A` | `28`                                                                                                                                                                                           | Character           | `"("`                                                                       |
| `$033A`     | `$0B3B` | `F6 00`                                                                                                                                                                                        | Variable reference  | INT array slot 0 (`R%`)                                                     |
| `$033C`     | `$0B3D` | `28`                                                                                                                                                                                           | Character           | `"("`                                                                       |
| `$033D`     | `$0B3E` | `F3 00`                                                                                                                                                                                        | Variable reference  | INT slot 0 (`I%`)                                                           |
| `$033F`     | `$0B40` | `BE`                                                                                                                                                                                           | Keyword             | `-`                                                                         |
| `$0340`     | `$0B41` | `C8`                                                                                                                                                                                           | Keyword             | `INT`                                                                       |
| `$0341`     | `$0B42` | `28`                                                                                                                                                                                           | Character           | `"("`                                                                       |
| `$0342`     | `$0B43` | `F3 00`                                                                                                                                                                                        | Variable reference  | INT slot 0 (`I%`)                                                           |
| `$0344`     | `$0B45` | `C0`                                                                                                                                                                                           | Keyword             | `/`                                                                         |
| `$0345`     | `$0B46` | `EC 08`                                                                                                                                                                                        | 8-bit integer       | 8                                                                           |
| `$0347`     | `$0B48` | `29`                                                                                                                                                                                           | Character           | `")"`                                                                       |
| `$0348`     | `$0B49` | `BF`                                                                                                                                                                                           | Keyword             | `*`                                                                         |
| `$0349`     | `$0B4A` | `EC 08`                                                                                                                                                                                        | 8-bit integer       | 8                                                                           |
| `$034B`     | `$0B4C` | `29`                                                                                                                                                                                           | Character           | `")"`                                                                       |
| `$034C`     | `$0B4D` | `29`                                                                                                                                                                                           | Character           | `")"`                                                                       |
| `$034D`     | `$0B4E` | `DF`                                                                                                                                                                                           | Keyword             | `MID$`                                                                      |
| `$034E`     | `$0B4F` | `28`                                                                                                                                                                                           | Character           | `"("`                                                                       |
| `$034F`     | `$0B50` | `F4 00`                                                                                                                                                                                        | Variable reference  | STR slot 0 (`T$`)                                                           |
| `$0351`     | `$0B52` | `2C`                                                                                                                                                                                           | Character           | `","`                                                                       |
| `$0352`     | `$0B53` | `F3 00`                                                                                                                                                                                        | Variable reference  | INT slot 0 (`I%`)                                                           |
| `$0354`     | `$0B55` | `2C`                                                                                                                                                                                           | Character           | `","`                                                                       |
| `$0355`     | `$0B56` | `EC 01`                                                                                                                                                                                        | 8-bit integer       | 1                                                                           |
| `$0357`     | `$0B58` | `29`                                                                                                                                                                                           | Character           | `")"`                                                                       |
| `$0358`     | `$0B59` | `3B`                                                                                                                                                                                           | Character           | `";"`                                                                       |
| `$0359`     | `$0B5A` | `3A`                                                                                                                                                                                           | Statement separator | `:`                                                                         |
| `$035A`     | `$0B5B` | `82`                                                                                                                                                                                           | Keyword             | `NEXT`                                                                      |
| `$035B`     | `$0B5C` | `3A`                                                                                                                                                                                           | Statement separator | `:`                                                                         |
| `$035C`     | `$0B5D` | `B0`                                                                                                                                                                                           | Keyword             | `PRINT`                                                                     |
| `$035D`     | `$0B5E` | `00`                                                                                                                                                                                           | Line terminator     | `$00`                                                                       |

### Line 200

| File offset | Address | Bytes                                                                                                                                          | Field               | Value                                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------------------------- | ------------------- | ----------------------------------------------------------- |
| `$035E`     | `$0B5F` | `9C 0B`                                                                                                                                        | Next line           | `$0B9C`                                                     |
| `$0360`     | `$0B61` | `C8 00`                                                                                                                                        | Line number         | 200                                                         |
| `$0362`     | `$0B63` | `B0`                                                                                                                                           | Keyword             | `PRINT`                                                     |
| `$0363`     | `$0B64` | `3A`                                                                                                                                           | Statement separator | `:`                                                         |
| `$0364`     | `$0B65` | `B0`                                                                                                                                           | Keyword             | `PRINT`                                                     |
| `$0365`     | `$0B66` | `F7 01`                                                                                                                                        | Variable reference  | STR array slot 1 (`F$`)                                     |
| `$0367`     | `$0B68` | `28`                                                                                                                                           | Character           | `"("`                                                       |
| `$0368`     | `$0B69` | `EC 0A`                                                                                                                                        | 8-bit integer       | 10                                                          |
| `$036A`     | `$0B6B` | `29`                                                                                                                                           | Character           | `")"`                                                       |
| `$036B`     | `$0B6C` | `F1 2D 41 20 62 61 63 6B 67 72 6F 75 6E 64 20 70 65 72 20 63 65 6C 6C 2C 20 69 6E 76 65 72 73 65 20 73 77 61 70 70 69 6E 67 20 74 68 65 6D 3A` | String literal      | 45 bytes, `"A background per cell, inverse swapping them:"` |
| `$039A`     | `$0B9B` | `00`                                                                                                                                           | Line terminator     | `$00`                                                       |

### Line 210

| File offset | Address | Bytes                     | Field              | Value                   |
| ----------- | ------- | ------------------------- | ------------------ | ----------------------- |
| `$039B`     | `$0B9C` | `19 0C`                   | Next line          | `$0C19`                 |
| `$039D`     | `$0B9E` | `D2 00`                   | Line number        | 210                     |
| `$039F`     | `$0BA0` | `B0`                      | Keyword            | `PRINT`                 |
| `$03A0`     | `$0BA1` | `F7 01`                   | Variable reference | STR array slot 1 (`F$`) |
| `$03A2`     | `$0BA3` | `28`                      | Character          | `"("`                   |
| `$03A3`     | `$0BA4` | `EC 0F`                   | 8-bit integer      | 15                      |
| `$03A5`     | `$0BA6` | `29`                      | Character          | `")"`                   |
| `$03A6`     | `$0BA7` | `F7 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$03A8`     | `$0BA9` | `28`                      | Character          | `"("`                   |
| `$03A9`     | `$0BAA` | `EC 04`                   | 8-bit integer      | 4                       |
| `$03AB`     | `$0BAC` | `29`                      | Character          | `")"`                   |
| `$03AC`     | `$0BAD` | `F1 06 20 50 41 53 53 20` | String literal     | 6 bytes, `" PASS "`     |
| `$03B4`     | `$0BB5` | `F7 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$03B6`     | `$0BB7` | `28`                      | Character          | `"("`                   |
| `$03B7`     | `$0BB8` | `EC 00`                   | 8-bit integer      | 0                       |
| `$03B9`     | `$0BBA` | `29`                      | Character          | `")"`                   |
| `$03BA`     | `$0BBB` | `F1 01 20`                | String literal     | 1 bytes, `" "`          |
| `$03BD`     | `$0BBE` | `F7 01`                   | Variable reference | STR array slot 1 (`F$`) |
| `$03BF`     | `$0BC0` | `28`                      | Character          | `"("`                   |
| `$03C0`     | `$0BC1` | `EC 00`                   | 8-bit integer      | 0                       |
| `$03C2`     | `$0BC3` | `29`                      | Character          | `")"`                   |
| `$03C3`     | `$0BC4` | `F7 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$03C5`     | `$0BC6` | `28`                      | Character          | `"("`                   |
| `$03C6`     | `$0BC7` | `EC 0D`                   | 8-bit integer      | 13                      |
| `$03C8`     | `$0BC9` | `29`                      | Character          | `")"`                   |
| `$03C9`     | `$0BCA` | `F1 06 20 57 41 52 4E 20` | String literal     | 6 bytes, `" WARN "`     |
| `$03D1`     | `$0BD2` | `F7 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$03D3`     | `$0BD4` | `28`                      | Character          | `"("`                   |
| `$03D4`     | `$0BD5` | `EC 00`                   | 8-bit integer      | 0                       |
| `$03D6`     | `$0BD7` | `29`                      | Character          | `")"`                   |
| `$03D7`     | `$0BD8` | `F1 01 20`                | String literal     | 1 bytes, `" "`          |
| `$03DA`     | `$0BDB` | `F7 01`                   | Variable reference | STR array slot 1 (`F$`) |
| `$03DC`     | `$0BDD` | `28`                      | Character          | `"("`                   |
| `$03DD`     | `$0BDE` | `EC 0F`                   | 8-bit integer      | 15                      |
| `$03DF`     | `$0BE0` | `29`                      | Character          | `")"`                   |
| `$03E0`     | `$0BE1` | `F7 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$03E2`     | `$0BE3` | `28`                      | Character          | `"("`                   |
| `$03E3`     | `$0BE4` | `EC 01`                   | 8-bit integer      | 1                       |
| `$03E5`     | `$0BE6` | `29`                      | Character          | `")"`                   |
| `$03E6`     | `$0BE7` | `F1 06 20 46 41 49 4C 20` | String literal     | 6 bytes, `" FAIL "`     |
| `$03EE`     | `$0BEF` | `F7 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$03F0`     | `$0BF1` | `28`                      | Character          | `"("`                   |
| `$03F1`     | `$0BF2` | `EC 00`                   | 8-bit integer      | 0                       |
| `$03F3`     | `$0BF4` | `29`                      | Character          | `")"`                   |
| `$03F4`     | `$0BF5` | `F1 01 20`                | String literal     | 1 bytes, `" "`          |
| `$03F7`     | `$0BF8` | `F7 01`                   | Variable reference | STR array slot 1 (`F$`) |
| `$03F9`     | `$0BFA` | `28`                      | Character          | `"("`                   |
| `$03FA`     | `$0BFB` | `EC 0F`                   | 8-bit integer      | 15                      |
| `$03FC`     | `$0BFD` | `29`                      | Character          | `")"`                   |
| `$03FD`     | `$0BFE` | `F7 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$03FF`     | `$0C00` | `28`                      | Character          | `"("`                   |
| `$0400`     | `$0C01` | `EC 06`                   | 8-bit integer      | 6                       |
| `$0402`     | `$0C03` | `29`                      | Character          | `")"`                   |
| `$0403`     | `$0C04` | `F1 06 20 49 4E 46 4F 20` | String literal     | 6 bytes, `" INFO "`     |
| `$040B`     | `$0C0C` | `F7 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$040D`     | `$0C0E` | `28`                      | Character          | `"("`                   |
| `$040E`     | `$0C0F` | `EC 00`                   | 8-bit integer      | 0                       |
| `$0410`     | `$0C11` | `29`                      | Character          | `")"`                   |
| `$0411`     | `$0C12` | `F1 03 20 20 20`          | String literal     | 3 bytes, `"   "`        |
| `$0416`     | `$0C17` | `3B`                      | Character          | `";"`                   |
| `$0417`     | `$0C18` | `00`                      | Line terminator    | `$00`                   |

### Line 220

| File offset | Address | Bytes                              | Field               | Value                   |
| ----------- | ------- | ---------------------------------- | ------------------- | ----------------------- |
| `$0418`     | `$0C19` | `56 0C`                            | Next line           | `$0C56`                 |
| `$041A`     | `$0C1B` | `DC 00`                            | Line number         | 220                     |
| `$041C`     | `$0C1D` | `B0`                               | Keyword             | `PRINT`                 |
| `$041D`     | `$0C1E` | `F7 01`                            | Variable reference  | STR array slot 1 (`F$`) |
| `$041F`     | `$0C20` | `28`                               | Character           | `"("`                   |
| `$0420`     | `$0C21` | `EC 0D`                            | 8-bit integer       | 13                      |
| `$0422`     | `$0C23` | `29`                               | Character           | `")"`                   |
| `$0423`     | `$0C24` | `F7 00`                            | Variable reference  | STR array slot 0 (`B$`) |
| `$0425`     | `$0C26` | `28`                               | Character           | `"("`                   |
| `$0426`     | `$0C27` | `EC 02`                            | 8-bit integer       | 2                       |
| `$0428`     | `$0C29` | `29`                               | Character           | `")"`                   |
| `$0429`     | `$0C2A` | `F1 08 20 6E 6F 72 6D 61 6C 20`    | String literal      | 8 bytes, `" normal "`   |
| `$0433`     | `$0C34` | `3B`                               | Character           | `";"`                   |
| `$0434`     | `$0C35` | `3A`                               | Statement separator | `:`                     |
| `$0435`     | `$0C36` | `9A`                               | Keyword             | `INVERSE`               |
| `$0436`     | `$0C37` | `3A`                               | Statement separator | `:`                     |
| `$0437`     | `$0C38` | `B0`                               | Keyword             | `PRINT`                 |
| `$0438`     | `$0C39` | `F1 09 20 69 6E 76 65 72 73 65 20` | String literal      | 9 bytes, `" inverse "`  |
| `$0443`     | `$0C44` | `3B`                               | Character           | `";"`                   |
| `$0444`     | `$0C45` | `3A`                               | Statement separator | `:`                     |
| `$0445`     | `$0C46` | `99`                               | Keyword             | `NORMAL`                |
| `$0446`     | `$0C47` | `3A`                               | Statement separator | `:`                     |
| `$0447`     | `$0C48` | `B0`                               | Keyword             | `PRINT`                 |
| `$0448`     | `$0C49` | `F7 01`                            | Variable reference  | STR array slot 1 (`F$`) |
| `$044A`     | `$0C4B` | `28`                               | Character           | `"("`                   |
| `$044B`     | `$0C4C` | `EC 0F`                            | 8-bit integer       | 15                      |
| `$044D`     | `$0C4E` | `29`                               | Character           | `")"`                   |
| `$044E`     | `$0C4F` | `F7 00`                            | Variable reference  | STR array slot 0 (`B$`) |
| `$0450`     | `$0C51` | `28`                               | Character           | `"("`                   |
| `$0451`     | `$0C52` | `EC 00`                            | 8-bit integer       | 0                       |
| `$0453`     | `$0C54` | `29`                               | Character           | `")"`                   |
| `$0454`     | `$0C55` | `00`                               | Line terminator     | `$00`                   |

### Line 230

| File offset | Address | Bytes                                                                                                            | Field               | Value                                             |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | ------------------- | ------------------------------------------------- |
| `$0455`     | `$0C56` | `9C 0C`                                                                                                          | Next line           | `$0C9C`                                           |
| `$0457`     | `$0C58` | `E6 00`                                                                                                          | Line number         | 230                                               |
| `$0459`     | `$0C5A` | `B0`                                                                                                             | Keyword             | `PRINT`                                           |
| `$045A`     | `$0C5B` | `3A`                                                                                                             | Statement separator | `:`                                               |
| `$045B`     | `$0C5C` | `B0`                                                                                                             | Keyword             | `PRINT`                                           |
| `$045C`     | `$0C5D` | `F7 01`                                                                                                          | Variable reference  | STR array slot 1 (`F$`)                           |
| `$045E`     | `$0C5F` | `28`                                                                                                             | Character           | `"("`                                             |
| `$045F`     | `$0C60` | `EC 0C`                                                                                                          | 8-bit integer       | 12                                                |
| `$0461`     | `$0C62` | `29`                                                                                                             | Character           | `")"`                                             |
| `$0462`     | `$0C63` | `F1 23 54 68 65 20 63 6F 6E 73 6F 6C 65 20 73 74 61 79 73 20 6F 6E 3A 20 50 52 49 4E 54 20 43 48 52 24 28 36 29` | String literal      | 35 bytes, `"The console stays on: PRINT CHR$(6)"` |
| `$0487`     | `$0C88` | `DB`                                                                                                             | Keyword             | `CHR$`                                            |
| `$0488`     | `$0C89` | `28`                                                                                                             | Character           | `"("`                                             |
| `$0489`     | `$0C8A` | `EC 22`                                                                                                          | 8-bit integer       | 34                                                |
| `$048B`     | `$0C8C` | `29`                                                                                                             | Character           | `")"`                                             |
| `$048C`     | `$0C8D` | `F1 01 44`                                                                                                       | String literal      | 1 bytes, `"D"`                                    |
| `$048F`     | `$0C90` | `DB`                                                                                                             | Keyword             | `CHR$`                                            |
| `$0490`     | `$0C91` | `28`                                                                                                             | Character           | `"("`                                             |
| `$0491`     | `$0C92` | `EC 22`                                                                                                          | 8-bit integer       | 34                                                |
| `$0493`     | `$0C94` | `29`                                                                                                             | Character           | `")"`                                             |
| `$0494`     | `$0C95` | `F7 01`                                                                                                          | Variable reference  | STR array slot 1 (`F$`)                           |
| `$0496`     | `$0C97` | `28`                                                                                                             | Character           | `"("`                                             |
| `$0497`     | `$0C98` | `EC 0F`                                                                                                          | 8-bit integer       | 15                                                |
| `$0499`     | `$0C9A` | `29`                                                                                                             | Character           | `")"`                                             |
| `$049A`     | `$0C9B` | `00`                                                                                                             | Line terminator     | `$00`                                             |

### Line 240

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$049B`     | `$0C9C` | `A2 0C` | Next line       | `$0CA2` |
| `$049D`     | `$0C9E` | `F0 00` | Line number     | 240     |
| `$049F`     | `$0CA0` | `80`    | Keyword         | `END`   |
| `$04A0`     | `$0CA1` | `00`    | Line terminator | `$00`   |

### Line 1000

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$04A1`     | `$0CA2` | `A7 0C` | Next line       | `$0CA7` |
| `$04A3`     | `$0CA4` | `E8 03` | Line number     | 1000    |
| `$04A5`     | `$0CA6` | `00`    | Line terminator | `$00`   |

### Line 1010

| File offset | Address | Bytes      | Field               | Value              |
| ----------- | ------- | ---------- | ------------------- | ------------------ |
| `$04A6`     | `$0CA7` | `FC 0C`    | Next line           | `$0CFC`            |
| `$04A8`     | `$0CA9` | `F2 03`    | Line number         | 1010               |
| `$04AA`     | `$0CAB` | `AF`       | Keyword             | `POKE`             |
| `$04AB`     | `$0CAC` | `EE 06 C0` | 16-bit integer      | 49158              |
| `$04AE`     | `$0CAF` | `2C`       | Character           | `","`              |
| `$04AF`     | `$0CB0` | `EC 00`    | 8-bit integer       | 0                  |
| `$04B1`     | `$0CB2` | `3A`       | Statement separator | `:`                |
| `$04B2`     | `$0CB3` | `F3 04`    | Variable reference  | INT slot 4 (`SL%`) |
| `$04B4`     | `$0CB5` | `C5`       | Keyword             | `=`                |
| `$04B5`     | `$0CB6` | `EC 00`    | 8-bit integer       | 0                  |
| `$04B7`     | `$0CB8` | `3A`       | Statement separator | `:`                |
| `$04B8`     | `$0CB9` | `81`       | Keyword             | `FOR`              |
| `$04B9`     | `$0CBA` | `F3 00`    | Variable reference  | INT slot 0 (`I%`)  |
| `$04BB`     | `$0CBC` | `C5`       | Keyword             | `=`                |
| `$04BC`     | `$0CBD` | `EC 01`    | 8-bit integer       | 1                  |
| `$04BE`     | `$0CBF` | `B6`       | Keyword             | `TO`               |
| `$04BF`     | `$0CC0` | `EC 07`    | 8-bit integer       | 7                  |
| `$04C1`     | `$0CC2` | `3A`       | Statement separator | `:`                |
| `$04C2`     | `$0CC3` | `F2 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$04C4`     | `$0CC5` | `C5`       | Keyword             | `=`                |
| `$04C5`     | `$0CC6` | `EE 00 C0` | 16-bit integer      | 49152              |
| `$04C8`     | `$0CC9` | `BD`       | Keyword             | `+`                |
| `$04C9`     | `$0CCA` | `F3 00`    | Variable reference  | INT slot 0 (`I%`)  |
| `$04CB`     | `$0CCC` | `BF`       | Keyword             | `*`                |
| `$04CC`     | `$0CCD` | `EE 00 01` | 16-bit integer      | 256                |
| `$04CF`     | `$0CD0` | `3A`       | Statement separator | `:`                |
| `$04D0`     | `$0CD1` | `A5`       | Keyword             | `IF`               |
| `$04D1`     | `$0CD2` | `D6`       | Keyword             | `PEEK`             |
| `$04D2`     | `$0CD3` | `28`       | Character           | `"("`              |
| `$04D3`     | `$0CD4` | `F2 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$04D5`     | `$0CD6` | `BD`       | Keyword             | `+`                |
| `$04D6`     | `$0CD7` | `EC F0`    | 8-bit integer       | 240                |
| `$04D8`     | `$0CD9` | `29`       | Character           | `")"`              |
| `$04D9`     | `$0CDA` | `C5`       | Keyword             | `=`                |
| `$04DA`     | `$0CDB` | `EC 56`    | 8-bit integer       | 86                 |
| `$04DC`     | `$0CDD` | `C2`       | Keyword             | `AND`              |
| `$04DD`     | `$0CDE` | `D6`       | Keyword             | `PEEK`             |
| `$04DE`     | `$0CDF` | `28`       | Character           | `"("`              |
| `$04DF`     | `$0CE0` | `F2 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$04E1`     | `$0CE2` | `BD`       | Keyword             | `+`                |
| `$04E2`     | `$0CE3` | `EC F1`    | 8-bit integer       | 241                |
| `$04E4`     | `$0CE5` | `29`       | Character           | `")"`              |
| `$04E5`     | `$0CE6` | `C5`       | Keyword             | `=`                |
| `$04E6`     | `$0CE7` | `EC 43`    | 8-bit integer       | 67                 |
| `$04E8`     | `$0CE9` | `C2`       | Keyword             | `AND`              |
| `$04E9`     | `$0CEA` | `D6`       | Keyword             | `PEEK`             |
| `$04EA`     | `$0CEB` | `28`       | Character           | `"("`              |
| `$04EB`     | `$0CEC` | `F2 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$04ED`     | `$0CEE` | `BD`       | Keyword             | `+`                |
| `$04EE`     | `$0CEF` | `EC F2`    | 8-bit integer       | 242                |
| `$04F0`     | `$0CF1` | `29`       | Character           | `")"`              |
| `$04F1`     | `$0CF2` | `C4`       | Keyword             | `>`                |
| `$04F2`     | `$0CF3` | `EC 03`    | 8-bit integer       | 3                  |
| `$04F4`     | `$0CF5` | `B9`       | Keyword             | `THEN`             |
| `$04F5`     | `$0CF6` | `F3 04`    | Variable reference  | INT slot 4 (`SL%`) |
| `$04F7`     | `$0CF8` | `C5`       | Keyword             | `=`                |
| `$04F8`     | `$0CF9` | `F3 00`    | Variable reference  | INT slot 0 (`I%`)  |
| `$04FA`     | `$0CFB` | `00`       | Line terminator     | `$00`              |

### Line 1020

| File offset | Address | Bytes   | Field               | Value              |
| ----------- | ------- | ------- | ------------------- | ------------------ |
| `$04FB`     | `$0CFC` | `08 0D` | Next line           | `$0D08`            |
| `$04FD`     | `$0CFE` | `FC 03` | Line number         | 1020               |
| `$04FF`     | `$0D00` | `82`    | Keyword             | `NEXT`             |
| `$0500`     | `$0D01` | `3A`    | Statement separator | `:`                |
| `$0501`     | `$0D02` | `A5`    | Keyword             | `IF`               |
| `$0502`     | `$0D03` | `F3 04` | Variable reference  | INT slot 4 (`SL%`) |
| `$0504`     | `$0D05` | `B9`    | Keyword             | `THEN`             |
| `$0505`     | `$0D06` | `A9`    | Keyword             | `RETURN`           |
| `$0506`     | `$0D07` | `00`    | Line terminator     | `$00`              |

### Line 1030

| File offset | Address | Bytes                                                                                                                                       | Field               | Value                                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------- | ------------------- | ---------------------------------------------------------- |
| `$0507`     | `$0D08` | `3E 0D`                                                                                                                                     | Next line           | `$0D3E`                                                    |
| `$0509`     | `$0D0A` | `06 04`                                                                                                                                     | Line number         | 1030                                                       |
| `$050B`     | `$0D0C` | `B0`                                                                                                                                        | Keyword             | `PRINT`                                                    |
| `$050C`     | `$0D0D` | `F1 2C 4E 4F 20 56 49 44 45 4F 20 43 41 52 44 20 28 56 45 52 53 49 4F 4E 20 34 20 4F 52 20 4C 41 54 45 52 29 20 49 4E 20 41 20 53 4C 4F 54` | String literal      | 44 bytes, `"NO VIDEO CARD (VERSION 4 OR LATER) IN A SLOT"` |
| `$053A`     | `$0D3B` | `3A`                                                                                                                                        | Statement separator | `:`                                                        |
| `$053B`     | `$0D3C` | `80`                                                                                                                                        | Keyword             | `END`                                                      |
| `$053C`     | `$0D3D` | `00`                                                                                                                                        | Line terminator     | `$00`                                                      |

### Line 1100

| File offset | Address | Bytes               | Field               | Value              |
| ----------- | ------- | ------------------- | ------------------- | ------------------ |
| `$053D`     | `$0D3E` | `60 0D`             | Next line           | `$0D60`            |
| `$053F`     | `$0D40` | `4C 04`             | Line number         | 1100               |
| `$0541`     | `$0D42` | `B0`                | Keyword             | `PRINT`            |
| `$0542`     | `$0D43` | `DB`                | Keyword             | `CHR$`             |
| `$0543`     | `$0D44` | `28`                | Character           | `"("`              |
| `$0544`     | `$0D45` | `EC 04`             | 8-bit integer       | 4                  |
| `$0546`     | `$0D47` | `29`                | Character           | `")"`              |
| `$0547`     | `$0D48` | `F1 04 50 52 23 33` | String literal      | 4 bytes, `"PR#3"`  |
| `$054D`     | `$0D4E` | `3A`                | Statement separator | `:`                |
| `$054E`     | `$0D4F` | `B0`                | Keyword             | `PRINT`            |
| `$054F`     | `$0D50` | `3A`                | Statement separator | `:`                |
| `$0550`     | `$0D51` | `B0`                | Keyword             | `PRINT`            |
| `$0551`     | `$0D52` | `DB`                | Keyword             | `CHR$`             |
| `$0552`     | `$0D53` | `28`                | Character           | `"("`              |
| `$0553`     | `$0D54` | `EC 04`             | 8-bit integer       | 4                  |
| `$0555`     | `$0D56` | `29`                | Character           | `")"`              |
| `$0556`     | `$0D57` | `F1 03 50 52 23`    | String literal      | 3 bytes, `"PR#"`   |
| `$055B`     | `$0D5C` | `F3 04`             | Variable reference  | INT slot 4 (`SL%`) |
| `$055D`     | `$0D5E` | `3A`                | Statement separator | `:`                |
| `$055E`     | `$0D5F` | `00`                | Line terminator     | `$00`              |

### Line 1130

| File offset | Address | Bytes                                                   | Field               | Value                          |
| ----------- | ------- | ------------------------------------------------------- | ------------------- | ------------------------------ |
| `$055F`     | `$0D60` | `AC 0D`                                                 | Next line           | `$0DAC`                        |
| `$0561`     | `$0D62` | `6A 04`                                                 | Line number         | 1130                           |
| `$0563`     | `$0D64` | `F4 04`                                                 | Variable reference  | STR slot 4 (`H$`)              |
| `$0565`     | `$0D66` | `C5`                                                    | Keyword             | `=`                            |
| `$0566`     | `$0D67` | `F1 10 30 31 32 33 34 35 36 37 38 39 41 42 43 44 45 46` | String literal      | 16 bytes, `"0123456789ABCDEF"` |
| `$0578`     | `$0D79` | `3A`                                                    | Statement separator | `:`                            |
| `$0579`     | `$0D7A` | `85`                                                    | Keyword             | `DIM`                          |
| `$057A`     | `$0D7B` | `F7 01`                                                 | Variable reference  | STR array slot 1 (`F$`)        |
| `$057C`     | `$0D7D` | `28`                                                    | Character           | `"("`                          |
| `$057D`     | `$0D7E` | `EC 0F`                                                 | 8-bit integer       | 15                             |
| `$057F`     | `$0D80` | `29`                                                    | Character           | `")"`                          |
| `$0580`     | `$0D81` | `2C`                                                    | Character           | `","`                          |
| `$0581`     | `$0D82` | `F7 00`                                                 | Variable reference  | STR array slot 0 (`B$`)        |
| `$0583`     | `$0D84` | `28`                                                    | Character           | `"("`                          |
| `$0584`     | `$0D85` | `EC 0F`                                                 | 8-bit integer       | 15                             |
| `$0586`     | `$0D87` | `29`                                                    | Character           | `")"`                          |
| `$0587`     | `$0D88` | `2C`                                                    | Character           | `","`                          |
| `$0588`     | `$0D89` | `F7 05`                                                 | Variable reference  | STR array slot 5 (`N$`)        |
| `$058A`     | `$0D8B` | `28`                                                    | Character           | `"("`                          |
| `$058B`     | `$0D8C` | `EC 0F`                                                 | 8-bit integer       | 15                             |
| `$058D`     | `$0D8E` | `29`                                                    | Character           | `")"`                          |
| `$058E`     | `$0D8F` | `2C`                                                    | Character           | `","`                          |
| `$058F`     | `$0D90` | `F6 00`                                                 | Variable reference  | INT array slot 0 (`R%`)        |
| `$0591`     | `$0D92` | `28`                                                    | Character           | `"("`                          |
| `$0592`     | `$0D93` | `EC 07`                                                 | 8-bit integer       | 7                              |
| `$0594`     | `$0D95` | `29`                                                    | Character           | `")"`                          |
| `$0595`     | `$0D96` | `2C`                                                    | Character           | `","`                          |
| `$0596`     | `$0D97` | `F7 02`                                                 | Variable reference  | STR array slot 2 (`D$`)        |
| `$0598`     | `$0D99` | `28`                                                    | Character           | `"("`                          |
| `$0599`     | `$0D9A` | `EC 0F`                                                 | 8-bit integer       | 15                             |
| `$059B`     | `$0D9C` | `29`                                                    | Character           | `")"`                          |
| `$059C`     | `$0D9D` | `2C`                                                    | Character           | `","`                          |
| `$059D`     | `$0D9E` | `F7 03`                                                 | Variable reference  | STR array slot 3 (`E$`)        |
| `$059F`     | `$0DA0` | `28`                                                    | Character           | `"("`                          |
| `$05A0`     | `$0DA1` | `EC 0F`                                                 | 8-bit integer       | 15                             |
| `$05A2`     | `$0DA3` | `29`                                                    | Character           | `")"`                          |
| `$05A3`     | `$0DA4` | `2C`                                                    | Character           | `","`                          |
| `$05A4`     | `$0DA5` | `F7 04`                                                 | Variable reference  | STR array slot 4 (`R$`)        |
| `$05A6`     | `$0DA7` | `28`                                                    | Character           | `"("`                          |
| `$05A7`     | `$0DA8` | `EC 0F`                                                 | 8-bit integer       | 15                             |
| `$05A9`     | `$0DAA` | `29`                                                    | Character           | `")"`                          |
| `$05AA`     | `$0DAB` | `00`                                                    | Line terminator     | `$00`                          |

### Line 1140

| File offset | Address | Bytes      | Field               | Value                   |
| ----------- | ------- | ---------- | ------------------- | ----------------------- |
| `$05AB`     | `$0DAC` | `14 0E`    | Next line           | `$0E14`                 |
| `$05AD`     | `$0DAE` | `74 04`    | Line number         | 1140                    |
| `$05AF`     | `$0DB0` | `81`       | Keyword             | `FOR`                   |
| `$05B0`     | `$0DB1` | `F3 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$05B2`     | `$0DB3` | `C5`       | Keyword             | `=`                     |
| `$05B3`     | `$0DB4` | `EC 00`    | 8-bit integer       | 0                       |
| `$05B5`     | `$0DB6` | `B6`       | Keyword             | `TO`                    |
| `$05B6`     | `$0DB7` | `EC 0F`    | 8-bit integer       | 15                      |
| `$05B8`     | `$0DB9` | `3A`       | Statement separator | `:`                     |
| `$05B9`     | `$0DBA` | `F7 02`    | Variable reference  | STR array slot 2 (`D$`) |
| `$05BB`     | `$0DBC` | `28`       | Character           | `"("`                   |
| `$05BC`     | `$0DBD` | `F3 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$05BE`     | `$0DBF` | `29`       | Character           | `")"`                   |
| `$05BF`     | `$0DC0` | `C5`       | Keyword             | `=`                     |
| `$05C0`     | `$0DC1` | `DF`       | Keyword             | `MID$`                  |
| `$05C1`     | `$0DC2` | `28`       | Character           | `"("`                   |
| `$05C2`     | `$0DC3` | `F4 04`    | Variable reference  | STR slot 4 (`H$`)       |
| `$05C4`     | `$0DC5` | `2C`       | Character           | `","`                   |
| `$05C5`     | `$0DC6` | `F3 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$05C7`     | `$0DC8` | `BD`       | Keyword             | `+`                     |
| `$05C8`     | `$0DC9` | `EC 01`    | 8-bit integer       | 1                       |
| `$05CA`     | `$0DCB` | `2C`       | Character           | `","`                   |
| `$05CB`     | `$0DCC` | `EC 01`    | 8-bit integer       | 1                       |
| `$05CD`     | `$0DCE` | `29`       | Character           | `")"`                   |
| `$05CE`     | `$0DCF` | `3A`       | Statement separator | `:`                     |
| `$05CF`     | `$0DD0` | `F7 03`    | Variable reference  | STR array slot 3 (`E$`) |
| `$05D1`     | `$0DD2` | `28`       | Character           | `"("`                   |
| `$05D2`     | `$0DD3` | `F3 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$05D4`     | `$0DD5` | `29`       | Character           | `")"`                   |
| `$05D5`     | `$0DD6` | `C5`       | Keyword             | `=`                     |
| `$05D6`     | `$0DD7` | `F1 01 20` | String literal      | 1 bytes, `" "`          |
| `$05D9`     | `$0DDA` | `BD`       | Keyword             | `+`                     |
| `$05DA`     | `$0DDB` | `F7 02`    | Variable reference  | STR array slot 2 (`D$`) |
| `$05DC`     | `$0DDD` | `28`       | Character           | `"("`                   |
| `$05DD`     | `$0DDE` | `F3 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$05DF`     | `$0DE0` | `29`       | Character           | `")"`                   |
| `$05E0`     | `$0DE1` | `3A`       | Statement separator | `:`                     |
| `$05E1`     | `$0DE2` | `F7 01`    | Variable reference  | STR array slot 1 (`F$`) |
| `$05E3`     | `$0DE4` | `28`       | Character           | `"("`                   |
| `$05E4`     | `$0DE5` | `F3 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$05E6`     | `$0DE7` | `29`       | Character           | `")"`                   |
| `$05E7`     | `$0DE8` | `C5`       | Keyword             | `=`                     |
| `$05E8`     | `$0DE9` | `DB`       | Keyword             | `CHR$`                  |
| `$05E9`     | `$0DEA` | `28`       | Character           | `"("`                   |
| `$05EA`     | `$0DEB` | `EC 06`    | 8-bit integer       | 6                       |
| `$05EC`     | `$0DED` | `29`       | Character           | `")"`                   |
| `$05ED`     | `$0DEE` | `BD`       | Keyword             | `+`                     |
| `$05EE`     | `$0DEF` | `F7 02`    | Variable reference  | STR array slot 2 (`D$`) |
| `$05F0`     | `$0DF1` | `28`       | Character           | `"("`                   |
| `$05F1`     | `$0DF2` | `F3 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$05F3`     | `$0DF4` | `29`       | Character           | `")"`                   |
| `$05F4`     | `$0DF5` | `3A`       | Statement separator | `:`                     |
| `$05F5`     | `$0DF6` | `F7 00`    | Variable reference  | STR array slot 0 (`B$`) |
| `$05F7`     | `$0DF8` | `28`       | Character           | `"("`                   |
| `$05F8`     | `$0DF9` | `F3 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$05FA`     | `$0DFB` | `29`       | Character           | `")"`                   |
| `$05FB`     | `$0DFC` | `C5`       | Keyword             | `=`                     |
| `$05FC`     | `$0DFD` | `DB`       | Keyword             | `CHR$`                  |
| `$05FD`     | `$0DFE` | `28`       | Character           | `"("`                   |
| `$05FE`     | `$0DFF` | `EC 02`    | 8-bit integer       | 2                       |
| `$0600`     | `$0E01` | `29`       | Character           | `")"`                   |
| `$0601`     | `$0E02` | `BD`       | Keyword             | `+`                     |
| `$0602`     | `$0E03` | `F7 02`    | Variable reference  | STR array slot 2 (`D$`) |
| `$0604`     | `$0E05` | `28`       | Character           | `"("`                   |
| `$0605`     | `$0E06` | `F3 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$0607`     | `$0E08` | `29`       | Character           | `")"`                   |
| `$0608`     | `$0E09` | `3A`       | Statement separator | `:`                     |
| `$0609`     | `$0E0A` | `86`       | Keyword             | `READ`                  |
| `$060A`     | `$0E0B` | `F7 05`    | Variable reference  | STR array slot 5 (`N$`) |
| `$060C`     | `$0E0D` | `28`       | Character           | `"("`                   |
| `$060D`     | `$0E0E` | `F3 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$060F`     | `$0E10` | `29`       | Character           | `")"`                   |
| `$0610`     | `$0E11` | `3A`       | Statement separator | `:`                     |
| `$0611`     | `$0E12` | `82`       | Keyword             | `NEXT`                  |
| `$0612`     | `$0E13` | `00`       | Line terminator     | `$00`                   |

### Line 1150

| File offset | Address | Bytes   | Field               | Value                   |
| ----------- | ------- | ------- | ------------------- | ----------------------- |
| `$0613`     | `$0E14` | `2E 0E` | Next line           | `$0E2E`                 |
| `$0615`     | `$0E16` | `7E 04` | Line number         | 1150                    |
| `$0617`     | `$0E18` | `81`    | Keyword             | `FOR`                   |
| `$0618`     | `$0E19` | `F3 00` | Variable reference  | INT slot 0 (`I%`)       |
| `$061A`     | `$0E1B` | `C5`    | Keyword             | `=`                     |
| `$061B`     | `$0E1C` | `EC 00` | 8-bit integer       | 0                       |
| `$061D`     | `$0E1E` | `B6`    | Keyword             | `TO`                    |
| `$061E`     | `$0E1F` | `EC 07` | 8-bit integer       | 7                       |
| `$0620`     | `$0E21` | `3A`    | Statement separator | `:`                     |
| `$0621`     | `$0E22` | `86`    | Keyword             | `READ`                  |
| `$0622`     | `$0E23` | `F6 00` | Variable reference  | INT array slot 0 (`R%`) |
| `$0624`     | `$0E25` | `28`    | Character           | `"("`                   |
| `$0625`     | `$0E26` | `F3 00` | Variable reference  | INT slot 0 (`I%`)       |
| `$0627`     | `$0E28` | `29`    | Character           | `")"`                   |
| `$0628`     | `$0E29` | `3A`    | Statement separator | `:`                     |
| `$0629`     | `$0E2A` | `82`    | Keyword             | `NEXT`                  |
| `$062A`     | `$0E2B` | `3A`    | Statement separator | `:`                     |
| `$062B`     | `$0E2C` | `A9`    | Keyword             | `RETURN`                |
| `$062C`     | `$0E2D` | `00`    | Line terminator     | `$00`                   |

### Line 1160

| File offset | Address | Bytes                                    | Field           | Value           |
| ----------- | ------- | ---------------------------------------- | --------------- | --------------- |
| `$062D`     | `$0E2E` | `8B 0E`                                  | Next line       | `$0E8B`         |
| `$062F`     | `$0E30` | `88 04`                                  | Line number     | 1160            |
| `$0631`     | `$0E32` | `83 8A 0E`                               | DATA            | Ends at `$0E8A` |
| `$0634`     | `$0E35` | `02 05 42 4C 41 43 4B`                   | DATA item       | `"BLACK"`       |
| `$063B`     | `$0E3C` | `02 08 44 45 45 50 20 52 45 44`          | DATA item       | `"DEEP RED"`    |
| `$0645`     | `$0E46` | `02 09 44 41 52 4B 20 42 4C 55 45`       | DATA item       | `"DARK BLUE"`   |
| `$0650`     | `$0E51` | `02 06 50 55 52 50 4C 45`                | DATA item       | `"PURPLE"`      |
| `$0658`     | `$0E59` | `02 0A 44 41 52 4B 20 47 52 45 45 4E`    | DATA item       | `"DARK GREEN"`  |
| `$0664`     | `$0E65` | `02 09 44 41 52 4B 20 47 52 41 59`       | DATA item       | `"DARK GRAY"`   |
| `$066F`     | `$0E70` | `02 0B 4D 45 44 49 55 4D 20 42 4C 55 45` | DATA item       | `"MEDIUM BLUE"` |
| `$067C`     | `$0E7D` | `02 0A 4C 49 47 48 54 20 42 4C 55 45`    | DATA item       | `"LIGHT BLUE"`  |
| `$0688`     | `$0E89` | `00`                                     | DATA terminator | `$00`           |
| `$0689`     | `$0E8A` | `00`                                     | Line terminator | `$00`           |

### Line 1170

| File offset | Address | Bytes                                    | Field           | Value           |
| ----------- | ------- | ---------------------------------------- | --------------- | --------------- |
| `$068A`     | `$0E8B` | `DD 0E`                                  | Next line       | `$0EDD`         |
| `$068C`     | `$0E8D` | `92 04`                                  | Line number     | 1170            |
| `$068E`     | `$0E8F` | `83 DC 0E`                               | DATA            | Ends at `$0EDC` |
| `$0691`     | `$0E92` | `02 05 42 52 4F 57 4E`                   | DATA item       | `"BROWN"`       |
| `$0698`     | `$0E99` | `02 06 4F 52 41 4E 47 45`                | DATA item       | `"ORANGE"`      |
| `$06A0`     | `$0EA1` | `02 0A 4C 49 47 48 54 20 47 52 41 59`    | DATA item       | `"LIGHT GRAY"`  |
| `$06AC`     | `$0EAD` | `02 04 50 49 4E 4B`                      | DATA item       | `"PINK"`        |
| `$06B2`     | `$0EB3` | `02 0B 4C 49 47 48 54 20 47 52 45 45 4E` | DATA item       | `"LIGHT GREEN"` |
| `$06BF`     | `$0EC0` | `02 06 59 45 4C 4C 4F 57`                | DATA item       | `"YELLOW"`      |
| `$06C7`     | `$0EC8` | `02 0A 41 51 55 41 4D 41 52 49 4E 45`    | DATA item       | `"AQUAMARINE"`  |
| `$06D3`     | `$0ED4` | `02 05 57 48 49 54 45`                   | DATA item       | `"WHITE"`       |
| `$06DA`     | `$0EDB` | `00`                                     | DATA terminator | `$00`           |
| `$06DB`     | `$0EDC` | `00`                                     | Line terminator | `$00`           |

### Line 1180

| File offset | Address | Bytes      | Field           | Value           |
| ----------- | ------- | ---------- | --------------- | --------------- |
| `$06DC`     | `$0EDD` | `F6 0E`    | Next line       | `$0EF6`         |
| `$06DE`     | `$0EDF` | `9C 04`    | Line number     | 1180            |
| `$06E0`     | `$0EE1` | `83 F5 0E` | DATA            | Ends at `$0EF5` |
| `$06E3`     | `$0EE4` | `EB 01`    | DATA item       | 1               |
| `$06E5`     | `$0EE6` | `EB 09`    | DATA item       | 9               |
| `$06E7`     | `$0EE8` | `EB 0D`    | DATA item       | 13              |
| `$06E9`     | `$0EEA` | `EB 0C`    | DATA item       | 12              |
| `$06EB`     | `$0EEC` | `EB 0E`    | DATA item       | 14              |
| `$06ED`     | `$0EEE` | `EB 07`    | DATA item       | 7               |
| `$06EF`     | `$0EF0` | `EB 06`    | DATA item       | 6               |
| `$06F1`     | `$0EF2` | `EB 03`    | DATA item       | 3               |
| `$06F3`     | `$0EF4` | `00`       | DATA terminator | `$00`           |
| `$06F4`     | `$0EF5` | `00`       | Line terminator | `$00`           |

### Line 1200

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$06F5`     | `$0EF6` | `FB 0E` | Next line       | `$0EFB` |
| `$06F7`     | `$0EF8` | `B0 04` | Line number     | 1200    |
| `$06F9`     | `$0EFA` | `00`    | Line terminator | `$00`   |

### Line 1210

| File offset | Address | Bytes   | Field               | Value             |
| ----------- | ------- | ------- | ------------------- | ----------------- |
| `$06FA`     | `$0EFB` | `1B 0F` | Next line           | `$0F1B`           |
| `$06FC`     | `$0EFD` | `BA 04` | Line number         | 1210              |
| `$06FE`     | `$0EFF` | `B0`    | Keyword             | `PRINT`           |
| `$06FF`     | `$0F00` | `F4 00` | Variable reference  | STR slot 0 (`T$`) |
| `$0701`     | `$0F02` | `3B`    | Character           | `";"`             |
| `$0702`     | `$0F03` | `3A`    | Statement separator | `:`               |
| `$0703`     | `$0F04` | `A5`    | Keyword             | `IF`              |
| `$0704`     | `$0F05` | `D7`    | Keyword             | `LEN`             |
| `$0705`     | `$0F06` | `28`    | Character           | `"("`             |
| `$0706`     | `$0F07` | `F4 00` | Variable reference  | STR slot 0 (`T$`) |
| `$0708`     | `$0F09` | `29`    | Character           | `")"`             |
| `$0709`     | `$0F0A` | `C6`    | Keyword             | `<`               |
| `$070A`     | `$0F0B` | `F3 03` | Variable reference  | INT slot 3 (`W%`) |
| `$070C`     | `$0F0D` | `B9`    | Keyword             | `THEN`            |
| `$070D`     | `$0F0E` | `B0`    | Keyword             | `PRINT`           |
| `$070E`     | `$0F0F` | `B8`    | Keyword             | `SPC(`            |
| `$070F`     | `$0F10` | `F3 03` | Variable reference  | INT slot 3 (`W%`) |
| `$0711`     | `$0F12` | `BE`    | Keyword             | `-`               |
| `$0712`     | `$0F13` | `D7`    | Keyword             | `LEN`             |
| `$0713`     | `$0F14` | `28`    | Character           | `"("`             |
| `$0714`     | `$0F15` | `F4 00` | Variable reference  | STR slot 0 (`T$`) |
| `$0716`     | `$0F17` | `29`    | Character           | `")"`             |
| `$0717`     | `$0F18` | `29`    | Character           | `")"`             |
| `$0718`     | `$0F19` | `3B`    | Character           | `";"`             |
| `$0719`     | `$0F1A` | `00`    | Line terminator     | `$00`             |

### Line 1220

| File offset | Address | Bytes   | Field           | Value    |
| ----------- | ------- | ------- | --------------- | -------- |
| `$071A`     | `$0F1B` | `21 0F` | Next line       | `$0F21`  |
| `$071C`     | `$0F1D` | `C4 04` | Line number     | 1220     |
| `$071E`     | `$0F1F` | `A9`    | Keyword         | `RETURN` |
| `$071F`     | `$0F20` | `00`    | Line terminator | `$00`    |

### Line 1300

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0720`     | `$0F21` | `26 0F` | Next line       | `$0F26` |
| `$0722`     | `$0F23` | `14 05` | Line number     | 1300    |
| `$0724`     | `$0F25` | `00`    | Line terminator | `$00`   |

### Line 1310

| File offset | Address | Bytes   | Field               | Value             |
| ----------- | ------- | ------- | ------------------- | ----------------- |
| `$0725`     | `$0F26` | `43 0F` | Next line           | `$0F43`           |
| `$0727`     | `$0F28` | `1E 05` | Line number         | 1310              |
| `$0729`     | `$0F2A` | `F3 05` | Variable reference  | INT slot 5 (`C%`) |
| `$072B`     | `$0F2C` | `C5`    | Keyword             | `=`               |
| `$072C`     | `$0F2D` | `EC 0F` | 8-bit integer       | 15                |
| `$072E`     | `$0F2F` | `3A`    | Statement separator | `:`               |
| `$072F`     | `$0F30` | `A5`    | Keyword             | `IF`              |
| `$0730`     | `$0F31` | `F3 02` | Variable reference  | INT slot 2 (`K%`) |
| `$0732`     | `$0F33` | `C5`    | Keyword             | `=`               |
| `$0733`     | `$0F34` | `EC 07` | 8-bit integer       | 7                 |
| `$0735`     | `$0F36` | `C3`    | Keyword             | `OR`              |
| `$0736`     | `$0F37` | `F3 02` | Variable reference  | INT slot 2 (`K%`) |
| `$0738`     | `$0F39` | `C4`    | Keyword             | `>`               |
| `$0739`     | `$0F3A` | `EC 08` | 8-bit integer       | 8                 |
| `$073B`     | `$0F3C` | `B9`    | Keyword             | `THEN`            |
| `$073C`     | `$0F3D` | `F3 05` | Variable reference  | INT slot 5 (`C%`) |
| `$073E`     | `$0F3F` | `C5`    | Keyword             | `=`               |
| `$073F`     | `$0F40` | `EC 00` | 8-bit integer       | 0                 |
| `$0741`     | `$0F42` | `00`    | Line terminator     | `$00`             |

### Line 1320

| File offset | Address | Bytes      | Field               | Value                   |
| ----------- | ------- | ---------- | ------------------- | ----------------------- |
| `$0742`     | `$0F43` | `7B 0F`    | Next line           | `$0F7B`                 |
| `$0744`     | `$0F45` | `28 05`    | Line number         | 1320                    |
| `$0746`     | `$0F47` | `B0`       | Keyword             | `PRINT`                 |
| `$0747`     | `$0F48` | `F7 01`    | Variable reference  | STR array slot 1 (`F$`) |
| `$0749`     | `$0F4A` | `28`       | Character           | `"("`                   |
| `$074A`     | `$0F4B` | `F3 05`    | Variable reference  | INT slot 5 (`C%`)       |
| `$074C`     | `$0F4D` | `29`       | Character           | `")"`                   |
| `$074D`     | `$0F4E` | `F7 00`    | Variable reference  | STR array slot 0 (`B$`) |
| `$074F`     | `$0F50` | `28`       | Character           | `"("`                   |
| `$0750`     | `$0F51` | `F3 02`    | Variable reference  | INT slot 2 (`K%`)       |
| `$0752`     | `$0F53` | `29`       | Character           | `")"`                   |
| `$0753`     | `$0F54` | `F7 03`    | Variable reference  | STR array slot 3 (`E$`) |
| `$0755`     | `$0F56` | `28`       | Character           | `"("`                   |
| `$0756`     | `$0F57` | `F3 02`    | Variable reference  | INT slot 2 (`K%`)       |
| `$0758`     | `$0F59` | `29`       | Character           | `")"`                   |
| `$0759`     | `$0F5A` | `F1 01 20` | String literal      | 1 bytes, `" "`          |
| `$075C`     | `$0F5D` | `F7 01`    | Variable reference  | STR array slot 1 (`F$`) |
| `$075E`     | `$0F5F` | `28`       | Character           | `"("`                   |
| `$075F`     | `$0F60` | `F3 02`    | Variable reference  | INT slot 2 (`K%`)       |
| `$0761`     | `$0F62` | `29`       | Character           | `")"`                   |
| `$0762`     | `$0F63` | `F7 00`    | Variable reference  | STR array slot 0 (`B$`) |
| `$0764`     | `$0F65` | `28`       | Character           | `"("`                   |
| `$0765`     | `$0F66` | `EC 00`    | 8-bit integer       | 0                       |
| `$0767`     | `$0F68` | `29`       | Character           | `")"`                   |
| `$0768`     | `$0F69` | `3B`       | Character           | `";"`                   |
| `$0769`     | `$0F6A` | `3A`       | Statement separator | `:`                     |
| `$076A`     | `$0F6B` | `A5`       | Keyword             | `IF`                    |
| `$076B`     | `$0F6C` | `F3 02`    | Variable reference  | INT slot 2 (`K%`)       |
| `$076D`     | `$0F6E` | `C5`       | Keyword             | `=`                     |
| `$076E`     | `$0F6F` | `EC 00`    | 8-bit integer       | 0                       |
| `$0770`     | `$0F71` | `B9`       | Keyword             | `THEN`                  |
| `$0771`     | `$0F72` | `B0`       | Keyword             | `PRINT`                 |
| `$0772`     | `$0F73` | `F7 00`    | Variable reference  | STR array slot 0 (`B$`) |
| `$0774`     | `$0F75` | `28`       | Character           | `"("`                   |
| `$0775`     | `$0F76` | `EC 05`    | 8-bit integer       | 5                       |
| `$0777`     | `$0F78` | `29`       | Character           | `")"`                   |
| `$0778`     | `$0F79` | `3B`       | Character           | `";"`                   |
| `$0779`     | `$0F7A` | `00`       | Line terminator     | `$00`                   |

### Line 1330

| File offset | Address | Bytes         | Field               | Value                   |
| ----------- | ------- | ------------- | ------------------- | ----------------------- |
| `$077A`     | `$0F7B` | `00 00`       | Next line           | `$0000` (last line)     |
| `$077C`     | `$0F7D` | `32 05`       | Line number         | 1330                    |
| `$077E`     | `$0F7F` | `F4 00`       | Variable reference  | STR slot 0 (`T$`)       |
| `$0780`     | `$0F81` | `C5`          | Keyword             | `=`                     |
| `$0781`     | `$0F82` | `F1 01 20`    | String literal      | 1 bytes, `" "`          |
| `$0784`     | `$0F85` | `BD`          | Keyword             | `+`                     |
| `$0785`     | `$0F86` | `F7 05`       | Variable reference  | STR array slot 5 (`N$`) |
| `$0787`     | `$0F88` | `28`          | Character           | `"("`                   |
| `$0788`     | `$0F89` | `F3 02`       | Variable reference  | INT slot 2 (`K%`)       |
| `$078A`     | `$0F8B` | `29`          | Character           | `")"`                   |
| `$078B`     | `$0F8C` | `3A`          | Statement separator | `:`                     |
| `$078C`     | `$0F8D` | `F3 03`       | Variable reference  | INT slot 3 (`W%`)       |
| `$078E`     | `$0F8F` | `C5`          | Keyword             | `=`                     |
| `$078F`     | `$0F90` | `EC 11`       | 8-bit integer       | 17                      |
| `$0791`     | `$0F92` | `3A`          | Statement separator | `:`                     |
| `$0792`     | `$0F93` | `A8`          | Keyword             | `GOSUB`                 |
| `$0793`     | `$0F94` | `F6 0E B0 04` | Line target         | Line 1200 → `$0EF6`     |
| `$0797`     | `$0F98` | `3A`          | Statement separator | `:`                     |
| `$0798`     | `$0F99` | `A9`          | Keyword             | `RETURN`                |
| `$0799`     | `$0F9A` | `00`          | Line terminator     | `$00`                   |
