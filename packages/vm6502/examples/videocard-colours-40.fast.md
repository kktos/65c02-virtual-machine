# Applesoft2 fast-form program

Load address `$0801` · 1794 bytes · 41 lines · 3 DATA statements

## Header

| File offset | Address | Bytes   | Field                      | Value     |
| ----------- | ------- | ------- | -------------------------- | --------- |
| `$0000`     | `$0801` | `A2 03` | Magic / version            | `$A2` / 3 |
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
| `$000F`     | `$0810` | `03 0F` | Program end (exclusive)    | `$0F03`   |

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
| `$005A`     | `$085B` | `9D 0D 88 04` | DATA pointer | `$0D9D` (file offset `$059C`), line 1160, token at `$0D9A` |
| `$005E`     | `$085F` | `FA 0D 92 04` | DATA pointer | `$0DFA` (file offset `$05F9`), line 1170, token at `$0DF7` |
| `$0062`     | `$0863` | `4C 0E 9C 04` | DATA pointer | `$0E4C` (file offset `$064B`), line 1180, token at `$0E49` |
| `$0066`     | `$0867` | `00 00`       | Terminator   | `$0000`                                                    |

## Lines

### Line 5

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0068`     | `$0869` | `7B 08` | Next line       | `$087B` |
| `$006A`     | `$086B` | `05 00` | Line number     | 5       |
| `$006C`     | `$086D` | `B8`    | Keyword         | `DEF`   |
| `$006D`     | `$086E` | `D3`    | Keyword         | `INT`   |
| `$006E`     | `$086F` | `43`    | Character       | `"C"`   |
| `$006F`     | `$0870` | `2C`    | Character       | `","`   |
| `$0070`     | `$0871` | `49`    | Character       | `"I"`   |
| `$0071`     | `$0872` | `C9`    | Keyword         | `-`     |
| `$0072`     | `$0873` | `4B`    | Character       | `"K"`   |
| `$0073`     | `$0874` | `2C`    | Character       | `","`   |
| `$0074`     | `$0875` | `52`    | Character       | `"R"`   |
| `$0075`     | `$0876` | `2C`    | Character       | `","`   |
| `$0076`     | `$0877` | `53`    | Character       | `"S"`   |
| `$0077`     | `$0878` | `2C`    | Character       | `","`   |
| `$0078`     | `$0879` | `57`    | Character       | `"W"`   |
| `$0079`     | `$087A` | `00`    | Line terminator | `$00`   |

### Line 10

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$007A`     | `$087B` | `80 08` | Next line       | `$0880` |
| `$007C`     | `$087D` | `0A 00` | Line number     | 10      |
| `$007E`     | `$087F` | `00`    | Line terminator | `$00`   |

### Line 20

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$007F`     | `$0880` | `85 08` | Next line       | `$0885` |
| `$0081`     | `$0882` | `14 00` | Line number     | 20      |
| `$0083`     | `$0884` | `00`    | Line terminator | `$00`   |

### Line 30

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0084`     | `$0885` | `8A 08` | Next line       | `$088A` |
| `$0086`     | `$0887` | `1E 00` | Line number     | 30      |
| `$0088`     | `$0889` | `00`    | Line terminator | `$00`   |

### Line 40

| File offset | Address | Bytes         | Field           | Value               |
| ----------- | ------- | ------------- | --------------- | ------------------- |
| `$0089`     | `$088A` | `94 08`       | Next line       | `$0894`             |
| `$008B`     | `$088C` | `28 00`       | Line number     | 40                  |
| `$008D`     | `$088E` | `B0`          | Keyword         | `GOSUB`             |
| `$008E`     | `$088F` | `1A 0C E8 03` | Line target     | Line 1000 → `$0C1A` |
| `$0092`     | `$0893` | `00`          | Line terminator | `$00`               |

### Line 50

| File offset | Address | Bytes      | Field           | Value   |
| ----------- | ------- | ---------- | --------------- | ------- |
| `$0093`     | `$0894` | `AA 08`    | Next line       | `$08AA` |
| `$0095`     | `$0896` | `32 00`    | Line number     | 50      |
| `$0097`     | `$0898` | `AD`       | Keyword         | `IF`    |
| `$0098`     | `$0899` | `E2`       | Keyword         | `PEEK`  |
| `$0099`     | `$089A` | `28`       | Character       | `"("`   |
| `$009A`     | `$089B` | `EC 1F C0` | 16-bit integer  | 49183   |
| `$009D`     | `$089E` | `29`       | Character       | `")"`   |
| `$009E`     | `$089F` | `CF`       | Keyword         | `>`     |
| `$009F`     | `$08A0` | `EB 7F`    | 8-bit integer   | 127     |
| `$00A1`     | `$08A2` | `C4`       | Keyword         | `THEN`  |
| `$00A2`     | `$08A3` | `BA`       | Keyword         | `PRINT` |
| `$00A3`     | `$08A4` | `E7`       | Keyword         | `CHR$`  |
| `$00A4`     | `$08A5` | `28`       | Character       | `"("`   |
| `$00A5`     | `$08A6` | `EB 15`    | 8-bit integer   | 21      |
| `$00A7`     | `$08A8` | `29`       | Character       | `")"`   |
| `$00A8`     | `$08A9` | `00`       | Line terminator | `$00`   |

### Line 60

| File offset | Address | Bytes         | Field           | Value               |
| ----------- | ------- | ------------- | --------------- | ------------------- |
| `$00A9`     | `$08AA` | `B4 08`       | Next line       | `$08B4`             |
| `$00AB`     | `$08AC` | `3C 00`       | Line number     | 60                  |
| `$00AD`     | `$08AE` | `B0`          | Keyword         | `GOSUB`             |
| `$00AE`     | `$08AF` | `B6 0C 4C 04` | Line target     | Line 1100 → `$0CB6` |
| `$00B2`     | `$08B3` | `00`          | Line terminator | `$00`               |

### Line 100

| File offset | Address | Bytes   | Field               | Value                   |
| ----------- | ------- | ------- | ------------------- | ----------------------- |
| `$00B3`     | `$08B4` | `C9 08` | Next line           | `$08C9`                 |
| `$00B5`     | `$08B6` | `64 00` | Line number         | 100                     |
| `$00B7`     | `$08B8` | `BA`    | Keyword             | `PRINT`                 |
| `$00B8`     | `$08B9` | `F3 01` | Variable reference  | STR array slot 1 (`F$`) |
| `$00BA`     | `$08BB` | `28`    | Character           | `"("`                   |
| `$00BB`     | `$08BC` | `EB 0F` | 8-bit integer       | 15                      |
| `$00BD`     | `$08BE` | `29`    | Character           | `")"`                   |
| `$00BE`     | `$08BF` | `F3 00` | Variable reference  | STR array slot 0 (`B$`) |
| `$00C0`     | `$08C1` | `28`    | Character           | `"("`                   |
| `$00C1`     | `$08C2` | `EB 00` | 8-bit integer       | 0                       |
| `$00C3`     | `$08C4` | `29`    | Character           | `")"`                   |
| `$00C4`     | `$08C5` | `3B`    | Character           | `";"`                   |
| `$00C5`     | `$08C6` | `3A`    | Statement separator | `:`                     |
| `$00C6`     | `$08C7` | `97`    | Keyword             | `HOME`                  |
| `$00C7`     | `$08C8` | `00`    | Line terminator     | `$00`                   |

### Line 110

| File offset | Address | Bytes                                                                                                                     | Field               | Value                                                |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | ------------------- | ---------------------------------------------------- |
| `$00C8`     | `$08C9` | `14 09`                                                                                                                   | Next line           | `$0914`                                              |
| `$00CA`     | `$08CB` | `6E 00`                                                                                                                   | Line number         | 110                                                  |
| `$00CC`     | `$08CD` | `BA`                                                                                                                      | Keyword             | `PRINT`                                              |
| `$00CD`     | `$08CE` | `F3 01`                                                                                                                   | Variable reference  | STR array slot 1 (`F$`)                              |
| `$00CF`     | `$08D0` | `28`                                                                                                                      | Character           | `"("`                                                |
| `$00D0`     | `$08D1` | `EB 0F`                                                                                                                   | 8-bit integer       | 15                                                   |
| `$00D2`     | `$08D3` | `29`                                                                                                                      | Character           | `")"`                                                |
| `$00D3`     | `$08D4` | `F3 00`                                                                                                                   | Variable reference  | STR array slot 0 (`B$`)                              |
| `$00D5`     | `$08D6` | `28`                                                                                                                      | Character           | `"("`                                                |
| `$00D6`     | `$08D7` | `EB 02`                                                                                                                   | 8-bit integer       | 2                                                    |
| `$00D8`     | `$08D9` | `29`                                                                                                                      | Character           | `")"`                                                |
| `$00D9`     | `$08DA` | `3B`                                                                                                                      | Character           | `";"`                                                |
| `$00DA`     | `$08DB` | `3A`                                                                                                                      | Statement separator | `:`                                                  |
| `$00DB`     | `$08DC` | `F0 00`                                                                                                                   | Variable reference  | STR slot 0 (`T$`)                                    |
| `$00DD`     | `$08DE` | `D0`                                                                                                                      | Keyword             | `=`                                                  |
| `$00DE`     | `$08DF` | `F5 26 20 56 49 44 45 4F 20 43 41 52 44 3A 20 54 48 45 20 2F 2F 45 27 53 20 54 45 58 54 20 49 4E 20 43 4F 4C 4F 55 52 53` | String literal      | 38 bytes, `" VIDEO CARD: THE //E'S TEXT IN COLOURS"` |
| `$0106`     | `$0907` | `3A`                                                                                                                      | Statement separator | `:`                                                  |
| `$0107`     | `$0908` | `EF 02`                                                                                                                   | Variable reference  | INT slot 2 (`W%`)                                    |
| `$0109`     | `$090A` | `D0`                                                                                                                      | Keyword             | `=`                                                  |
| `$010A`     | `$090B` | `EB 28`                                                                                                                   | 8-bit integer       | 40                                                   |
| `$010C`     | `$090D` | `3A`                                                                                                                      | Statement separator | `:`                                                  |
| `$010D`     | `$090E` | `B0`                                                                                                                      | Keyword             | `GOSUB`                                              |
| `$010E`     | `$090F` | `5E 0E B0 04`                                                                                                             | Line target         | Line 1200 → `$0E5E`                                  |
| `$0112`     | `$0913` | `00`                                                                                                                      | Line terminator     | `$00`                                                |

### Line 120

| File offset | Address | Bytes   | Field              | Value                   |
| ----------- | ------- | ------- | ------------------ | ----------------------- |
| `$0113`     | `$0914` | `20 09` | Next line          | `$0920`                 |
| `$0115`     | `$0916` | `78 00` | Line number        | 120                     |
| `$0117`     | `$0918` | `BA`    | Keyword            | `PRINT`                 |
| `$0118`     | `$0919` | `F3 00` | Variable reference | STR array slot 0 (`B$`) |
| `$011A`     | `$091B` | `28`    | Character          | `"("`                   |
| `$011B`     | `$091C` | `EB 00` | 8-bit integer      | 0                       |
| `$011D`     | `$091E` | `29`    | Character          | `")"`                   |
| `$011E`     | `$091F` | `00`    | Line terminator    | `$00`                   |

### Line 130

| File offset | Address | Bytes         | Field               | Value               |
| ----------- | ------- | ------------- | ------------------- | ------------------- |
| `$011F`     | `$0920` | `4B 09`       | Next line           | `$094B`             |
| `$0121`     | `$0922` | `82 00`       | Line number         | 130                 |
| `$0123`     | `$0924` | `81`          | Keyword             | `FOR`               |
| `$0124`     | `$0925` | `EF 00`       | Variable reference  | INT slot 0 (`I%`)   |
| `$0126`     | `$0927` | `D0`          | Keyword             | `=`                 |
| `$0127`     | `$0928` | `EB 00`       | 8-bit integer       | 0                   |
| `$0129`     | `$092A` | `C1`          | Keyword             | `TO`                |
| `$012A`     | `$092B` | `EB 07`       | 8-bit integer       | 7                   |
| `$012C`     | `$092D` | `3A`          | Statement separator | `:`                 |
| `$012D`     | `$092E` | `EF 01`       | Variable reference  | INT slot 1 (`K%`)   |
| `$012F`     | `$0930` | `D0`          | Keyword             | `=`                 |
| `$0130`     | `$0931` | `EF 00`       | Variable reference  | INT slot 0 (`I%`)   |
| `$0132`     | `$0933` | `3A`          | Statement separator | `:`                 |
| `$0133`     | `$0934` | `B0`          | Keyword             | `GOSUB`             |
| `$0134`     | `$0935` | `89 0E 14 05` | Line target         | Line 1300 → `$0E89` |
| `$0138`     | `$0939` | `3A`          | Statement separator | `:`                 |
| `$0139`     | `$093A` | `EF 01`       | Variable reference  | INT slot 1 (`K%`)   |
| `$013B`     | `$093C` | `D0`          | Keyword             | `=`                 |
| `$013C`     | `$093D` | `EF 00`       | Variable reference  | INT slot 0 (`I%`)   |
| `$013E`     | `$093F` | `C8`          | Keyword             | `+`                 |
| `$013F`     | `$0940` | `EB 08`       | 8-bit integer       | 8                   |
| `$0141`     | `$0942` | `3A`          | Statement separator | `:`                 |
| `$0142`     | `$0943` | `B0`          | Keyword             | `GOSUB`             |
| `$0143`     | `$0944` | `89 0E 14 05` | Line target         | Line 1300 → `$0E89` |
| `$0147`     | `$0948` | `3A`          | Statement separator | `:`                 |
| `$0148`     | `$0949` | `82`          | Keyword             | `NEXT`              |
| `$0149`     | `$094A` | `00`          | Line terminator     | `$00`               |

### Line 140

| File offset | Address | Bytes                                                               | Field               | Value                              |
| ----------- | ------- | ------------------------------------------------------------------- | ------------------- | ---------------------------------- |
| `$014A`     | `$094B` | `75 09`                                                             | Next line           | `$0975`                            |
| `$014C`     | `$094D` | `8C 00`                                                             | Line number         | 140                                |
| `$014E`     | `$094F` | `BA`                                                                | Keyword             | `PRINT`                            |
| `$014F`     | `$0950` | `F3 00`                                                             | Variable reference  | STR array slot 0 (`B$`)            |
| `$0151`     | `$0952` | `28`                                                                | Character           | `"("`                              |
| `$0152`     | `$0953` | `EB 00`                                                             | 8-bit integer       | 0                                  |
| `$0154`     | `$0955` | `29`                                                                | Character           | `")"`                              |
| `$0155`     | `$0956` | `3A`                                                                | Statement separator | `:`                                |
| `$0156`     | `$0957` | `BA`                                                                | Keyword             | `PRINT`                            |
| `$0157`     | `$0958` | `F3 01`                                                             | Variable reference  | STR array slot 1 (`F$`)            |
| `$0159`     | `$095A` | `28`                                                                | Character           | `"("`                              |
| `$015A`     | `$095B` | `EB 0A`                                                             | 8-bit integer       | 10                                 |
| `$015C`     | `$095D` | `29`                                                                | Character           | `")"`                              |
| `$015D`     | `$095E` | `F5 14 41 20 50 45 4E 20 50 45 52 20 43 48 41 52 41 43 54 45 52 3A` | String literal      | 20 bytes, `"A PEN PER CHARACTER:"` |
| `$0173`     | `$0974` | `00`                                                                | Line terminator     | `$00`                              |

### Line 150

| File offset | Address | Bytes                                                                                                                  | Field               | Value                                               |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | ------------------- | --------------------------------------------------- |
| `$0174`     | `$0975` | `D9 09`                                                                                                                | Next line           | `$09D9`                                             |
| `$0176`     | `$0977` | `96 00`                                                                                                                | Line number         | 150                                                 |
| `$0178`     | `$0979` | `F0 00`                                                                                                                | Variable reference  | STR slot 0 (`T$`)                                   |
| `$017A`     | `$097B` | `D0`                                                                                                                   | Keyword             | `=`                                                 |
| `$017B`     | `$097C` | `F5 25 53 49 58 54 45 45 4E 20 50 45 4E 53 2C 20 41 4E 59 20 43 48 41 52 41 43 54 45 52 2C 20 41 4E 59 20 43 45 4C 4C` | String literal      | 37 bytes, `"SIXTEEN PENS, ANY CHARACTER, ANY CELL"` |
| `$01A2`     | `$09A3` | `3A`                                                                                                                   | Statement separator | `:`                                                 |
| `$01A3`     | `$09A4` | `81`                                                                                                                   | Keyword             | `FOR`                                               |
| `$01A4`     | `$09A5` | `EF 00`                                                                                                                | Variable reference  | INT slot 0 (`I%`)                                   |
| `$01A6`     | `$09A7` | `D0`                                                                                                                   | Keyword             | `=`                                                 |
| `$01A7`     | `$09A8` | `EB 01`                                                                                                                | 8-bit integer       | 1                                                   |
| `$01A9`     | `$09AA` | `C1`                                                                                                                   | Keyword             | `TO`                                                |
| `$01AA`     | `$09AB` | `E3`                                                                                                                   | Keyword             | `LEN`                                               |
| `$01AB`     | `$09AC` | `28`                                                                                                                   | Character           | `"("`                                               |
| `$01AC`     | `$09AD` | `F0 00`                                                                                                                | Variable reference  | STR slot 0 (`T$`)                                   |
| `$01AE`     | `$09AF` | `29`                                                                                                                   | Character           | `")"`                                               |
| `$01AF`     | `$09B0` | `3A`                                                                                                                   | Statement separator | `:`                                                 |
| `$01B0`     | `$09B1` | `BA`                                                                                                                   | Keyword             | `PRINT`                                             |
| `$01B1`     | `$09B2` | `F3 01`                                                                                                                | Variable reference  | STR array slot 1 (`F$`)                             |
| `$01B3`     | `$09B4` | `28`                                                                                                                   | Character           | `"("`                                               |
| `$01B4`     | `$09B5` | `F2 00`                                                                                                                | Variable reference  | INT array slot 0 (`R%`)                             |
| `$01B6`     | `$09B7` | `28`                                                                                                                   | Character           | `"("`                                               |
| `$01B7`     | `$09B8` | `EF 00`                                                                                                                | Variable reference  | INT slot 0 (`I%`)                                   |
| `$01B9`     | `$09BA` | `C9`                                                                                                                   | Keyword             | `-`                                                 |
| `$01BA`     | `$09BB` | `D3`                                                                                                                   | Keyword             | `INT`                                               |
| `$01BB`     | `$09BC` | `28`                                                                                                                   | Character           | `"("`                                               |
| `$01BC`     | `$09BD` | `EF 00`                                                                                                                | Variable reference  | INT slot 0 (`I%`)                                   |
| `$01BE`     | `$09BF` | `CB`                                                                                                                   | Keyword             | `/`                                                 |
| `$01BF`     | `$09C0` | `EB 08`                                                                                                                | 8-bit integer       | 8                                                   |
| `$01C1`     | `$09C2` | `29`                                                                                                                   | Character           | `")"`                                               |
| `$01C2`     | `$09C3` | `CA`                                                                                                                   | Keyword             | `*`                                                 |
| `$01C3`     | `$09C4` | `EB 08`                                                                                                                | 8-bit integer       | 8                                                   |
| `$01C5`     | `$09C6` | `29`                                                                                                                   | Character           | `")"`                                               |
| `$01C6`     | `$09C7` | `29`                                                                                                                   | Character           | `")"`                                               |
| `$01C7`     | `$09C8` | `EA`                                                                                                                   | Keyword             | `MID$`                                              |
| `$01C8`     | `$09C9` | `28`                                                                                                                   | Character           | `"("`                                               |
| `$01C9`     | `$09CA` | `F0 00`                                                                                                                | Variable reference  | STR slot 0 (`T$`)                                   |
| `$01CB`     | `$09CC` | `2C`                                                                                                                   | Character           | `","`                                               |
| `$01CC`     | `$09CD` | `EF 00`                                                                                                                | Variable reference  | INT slot 0 (`I%`)                                   |
| `$01CE`     | `$09CF` | `2C`                                                                                                                   | Character           | `","`                                               |
| `$01CF`     | `$09D0` | `EB 01`                                                                                                                | 8-bit integer       | 1                                                   |
| `$01D1`     | `$09D2` | `29`                                                                                                                   | Character           | `")"`                                               |
| `$01D2`     | `$09D3` | `3B`                                                                                                                   | Character           | `";"`                                               |
| `$01D3`     | `$09D4` | `3A`                                                                                                                   | Statement separator | `:`                                                 |
| `$01D4`     | `$09D5` | `82`                                                                                                                   | Keyword             | `NEXT`                                              |
| `$01D5`     | `$09D6` | `3A`                                                                                                                   | Statement separator | `:`                                                 |
| `$01D6`     | `$09D7` | `BA`                                                                                                                   | Keyword             | `PRINT`                                             |
| `$01D7`     | `$09D8` | `00`                                                                                                                   | Line terminator     | `$00`                                               |

### Line 160

| File offset | Address | Bytes                                                                     | Field               | Value                                |
| ----------- | ------- | ------------------------------------------------------------------------- | ------------------- | ------------------------------------ |
| `$01D8`     | `$09D9` | `FF 09`                                                                   | Next line           | `$09FF`                              |
| `$01DA`     | `$09DB` | `A0 00`                                                                   | Line number         | 160                                  |
| `$01DC`     | `$09DD` | `BA`                                                                      | Keyword             | `PRINT`                              |
| `$01DD`     | `$09DE` | `3A`                                                                      | Statement separator | `:`                                  |
| `$01DE`     | `$09DF` | `BA`                                                                      | Keyword             | `PRINT`                              |
| `$01DF`     | `$09E0` | `F3 01`                                                                   | Variable reference  | STR array slot 1 (`F$`)              |
| `$01E1`     | `$09E2` | `28`                                                                      | Character           | `"("`                                |
| `$01E2`     | `$09E3` | `EB 0A`                                                                   | 8-bit integer       | 10                                   |
| `$01E4`     | `$09E5` | `29`                                                                      | Character           | `")"`                                |
| `$01E5`     | `$09E6` | `F5 16 41 20 42 41 43 4B 47 52 4F 55 4E 44 20 50 45 52 20 43 45 4C 4C 3A` | String literal      | 22 bytes, `"A BACKGROUND PER CELL:"` |
| `$01FD`     | `$09FE` | `00`                                                                      | Line terminator     | `$00`                                |

### Line 170

| File offset | Address | Bytes                     | Field              | Value                   |
| ----------- | ------- | ------------------------- | ------------------ | ----------------------- |
| `$01FE`     | `$09FF` | `76 0A`                   | Next line          | `$0A76`                 |
| `$0200`     | `$0A01` | `AA 00`                   | Line number        | 170                     |
| `$0202`     | `$0A03` | `BA`                      | Keyword            | `PRINT`                 |
| `$0203`     | `$0A04` | `F3 01`                   | Variable reference | STR array slot 1 (`F$`) |
| `$0205`     | `$0A06` | `28`                      | Character          | `"("`                   |
| `$0206`     | `$0A07` | `EB 0F`                   | 8-bit integer      | 15                      |
| `$0208`     | `$0A09` | `29`                      | Character          | `")"`                   |
| `$0209`     | `$0A0A` | `F3 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$020B`     | `$0A0C` | `28`                      | Character          | `"("`                   |
| `$020C`     | `$0A0D` | `EB 04`                   | 8-bit integer      | 4                       |
| `$020E`     | `$0A0F` | `29`                      | Character          | `")"`                   |
| `$020F`     | `$0A10` | `F5 06 20 50 41 53 53 20` | String literal     | 6 bytes, `" PASS "`     |
| `$0217`     | `$0A18` | `F3 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$0219`     | `$0A1A` | `28`                      | Character          | `"("`                   |
| `$021A`     | `$0A1B` | `EB 00`                   | 8-bit integer      | 0                       |
| `$021C`     | `$0A1D` | `29`                      | Character          | `")"`                   |
| `$021D`     | `$0A1E` | `F5 01 20`                | String literal     | 1 bytes, `" "`          |
| `$0220`     | `$0A21` | `F3 01`                   | Variable reference | STR array slot 1 (`F$`) |
| `$0222`     | `$0A23` | `28`                      | Character          | `"("`                   |
| `$0223`     | `$0A24` | `EB 00`                   | 8-bit integer      | 0                       |
| `$0225`     | `$0A26` | `29`                      | Character          | `")"`                   |
| `$0226`     | `$0A27` | `F3 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$0228`     | `$0A29` | `28`                      | Character          | `"("`                   |
| `$0229`     | `$0A2A` | `EB 0D`                   | 8-bit integer      | 13                      |
| `$022B`     | `$0A2C` | `29`                      | Character          | `")"`                   |
| `$022C`     | `$0A2D` | `F5 06 20 57 41 52 4E 20` | String literal     | 6 bytes, `" WARN "`     |
| `$0234`     | `$0A35` | `F3 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$0236`     | `$0A37` | `28`                      | Character          | `"("`                   |
| `$0237`     | `$0A38` | `EB 00`                   | 8-bit integer      | 0                       |
| `$0239`     | `$0A3A` | `29`                      | Character          | `")"`                   |
| `$023A`     | `$0A3B` | `F5 01 20`                | String literal     | 1 bytes, `" "`          |
| `$023D`     | `$0A3E` | `F3 01`                   | Variable reference | STR array slot 1 (`F$`) |
| `$023F`     | `$0A40` | `28`                      | Character          | `"("`                   |
| `$0240`     | `$0A41` | `EB 0F`                   | 8-bit integer      | 15                      |
| `$0242`     | `$0A43` | `29`                      | Character          | `")"`                   |
| `$0243`     | `$0A44` | `F3 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$0245`     | `$0A46` | `28`                      | Character          | `"("`                   |
| `$0246`     | `$0A47` | `EB 01`                   | 8-bit integer      | 1                       |
| `$0248`     | `$0A49` | `29`                      | Character          | `")"`                   |
| `$0249`     | `$0A4A` | `F5 06 20 46 41 49 4C 20` | String literal     | 6 bytes, `" FAIL "`     |
| `$0251`     | `$0A52` | `F3 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$0253`     | `$0A54` | `28`                      | Character          | `"("`                   |
| `$0254`     | `$0A55` | `EB 00`                   | 8-bit integer      | 0                       |
| `$0256`     | `$0A57` | `29`                      | Character          | `")"`                   |
| `$0257`     | `$0A58` | `F5 01 20`                | String literal     | 1 bytes, `" "`          |
| `$025A`     | `$0A5B` | `F3 01`                   | Variable reference | STR array slot 1 (`F$`) |
| `$025C`     | `$0A5D` | `28`                      | Character          | `"("`                   |
| `$025D`     | `$0A5E` | `EB 0F`                   | 8-bit integer      | 15                      |
| `$025F`     | `$0A60` | `29`                      | Character          | `")"`                   |
| `$0260`     | `$0A61` | `F3 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$0262`     | `$0A63` | `28`                      | Character          | `"("`                   |
| `$0263`     | `$0A64` | `EB 06`                   | 8-bit integer      | 6                       |
| `$0265`     | `$0A66` | `29`                      | Character          | `")"`                   |
| `$0266`     | `$0A67` | `F5 06 20 49 4E 46 4F 20` | String literal     | 6 bytes, `" INFO "`     |
| `$026E`     | `$0A6F` | `F3 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$0270`     | `$0A71` | `28`                      | Character          | `"("`                   |
| `$0271`     | `$0A72` | `EB 00`                   | 8-bit integer      | 0                       |
| `$0273`     | `$0A74` | `29`                      | Character          | `")"`                   |
| `$0274`     | `$0A75` | `00`                      | Line terminator    | `$00`                   |

### Line 180

| File offset | Address | Bytes                                                                                             | Field               | Value                                        |
| ----------- | ------- | ------------------------------------------------------------------------------------------------- | ------------------- | -------------------------------------------- |
| `$0275`     | `$0A76` | `A4 0A`                                                                                           | Next line           | `$0AA4`                                      |
| `$0277`     | `$0A78` | `B4 00`                                                                                           | Line number         | 180                                          |
| `$0279`     | `$0A7A` | `BA`                                                                                              | Keyword             | `PRINT`                                      |
| `$027A`     | `$0A7B` | `3A`                                                                                              | Statement separator | `:`                                          |
| `$027B`     | `$0A7C` | `BA`                                                                                              | Keyword             | `PRINT`                                      |
| `$027C`     | `$0A7D` | `F3 01`                                                                                           | Variable reference  | STR array slot 1 (`F$`)                      |
| `$027E`     | `$0A7F` | `28`                                                                                              | Character           | `"("`                                        |
| `$027F`     | `$0A80` | `EB 0A`                                                                                           | 8-bit integer       | 10                                           |
| `$0281`     | `$0A82` | `29`                                                                                              | Character           | `")"`                                        |
| `$0282`     | `$0A83` | `F5 1E 49 4E 56 45 52 53 45 20 53 57 41 50 53 20 54 48 45 4D 2C 20 46 4C 41 53 48 20 54 4F 4F 3A` | String literal      | 30 bytes, `"INVERSE SWAPS THEM, FLASH TOO:"` |
| `$02A2`     | `$0AA3` | `00`                                                                                              | Line terminator     | `$00`                                        |

### Line 190

| File offset | Address | Bytes                              | Field               | Value                   |
| ----------- | ------- | ---------------------------------- | ------------------- | ----------------------- |
| `$02A3`     | `$0AA4` | `03 0B`                            | Next line           | `$0B03`                 |
| `$02A5`     | `$0AA6` | `BE 00`                            | Line number         | 190                     |
| `$02A7`     | `$0AA8` | `BA`                               | Keyword             | `PRINT`                 |
| `$02A8`     | `$0AA9` | `F3 01`                            | Variable reference  | STR array slot 1 (`F$`) |
| `$02AA`     | `$0AAB` | `28`                               | Character           | `"("`                   |
| `$02AB`     | `$0AAC` | `EB 0D`                            | 8-bit integer       | 13                      |
| `$02AD`     | `$0AAE` | `29`                               | Character           | `")"`                   |
| `$02AE`     | `$0AAF` | `F3 00`                            | Variable reference  | STR array slot 0 (`B$`) |
| `$02B0`     | `$0AB1` | `28`                               | Character           | `"("`                   |
| `$02B1`     | `$0AB2` | `EB 02`                            | 8-bit integer       | 2                       |
| `$02B3`     | `$0AB4` | `29`                               | Character           | `")"`                   |
| `$02B4`     | `$0AB5` | `F5 08 20 4E 4F 52 4D 41 4C 20`    | String literal      | 8 bytes, `" NORMAL "`   |
| `$02BE`     | `$0ABF` | `3B`                               | Character           | `";"`                   |
| `$02BF`     | `$0AC0` | `3A`                               | Statement separator | `:`                     |
| `$02C0`     | `$0AC1` | `9E`                               | Keyword             | `INVERSE`               |
| `$02C1`     | `$0AC2` | `3A`                               | Statement separator | `:`                     |
| `$02C2`     | `$0AC3` | `BA`                               | Keyword             | `PRINT`                 |
| `$02C3`     | `$0AC4` | `F5 09 20 49 4E 56 45 52 53 45 20` | String literal      | 9 bytes, `" INVERSE "`  |
| `$02CE`     | `$0ACF` | `3B`                               | Character           | `";"`                   |
| `$02CF`     | `$0AD0` | `3A`                               | Statement separator | `:`                     |
| `$02D0`     | `$0AD1` | `9D`                               | Keyword             | `NORMAL`                |
| `$02D1`     | `$0AD2` | `3A`                               | Statement separator | `:`                     |
| `$02D2`     | `$0AD3` | `BA`                               | Keyword             | `PRINT`                 |
| `$02D3`     | `$0AD4` | `F3 00`                            | Variable reference  | STR array slot 0 (`B$`) |
| `$02D5`     | `$0AD6` | `28`                               | Character           | `"("`                   |
| `$02D6`     | `$0AD7` | `EB 00`                            | 8-bit integer       | 0                       |
| `$02D8`     | `$0AD9` | `29`                               | Character           | `")"`                   |
| `$02D9`     | `$0ADA` | `F5 01 20`                         | String literal      | 1 bytes, `" "`          |
| `$02DC`     | `$0ADD` | `F3 00`                            | Variable reference  | STR array slot 0 (`B$`) |
| `$02DE`     | `$0ADF` | `28`                               | Character           | `"("`                   |
| `$02DF`     | `$0AE0` | `EB 02`                            | 8-bit integer       | 2                       |
| `$02E1`     | `$0AE2` | `29`                               | Character           | `")"`                   |
| `$02E2`     | `$0AE3` | `3B`                               | Character           | `";"`                   |
| `$02E3`     | `$0AE4` | `3A`                               | Statement separator | `:`                     |
| `$02E4`     | `$0AE5` | `9F`                               | Keyword             | `FLASH`                 |
| `$02E5`     | `$0AE6` | `3A`                               | Statement separator | `:`                     |
| `$02E6`     | `$0AE7` | `BA`                               | Keyword             | `PRINT`                 |
| `$02E7`     | `$0AE8` | `F5 07 20 46 4C 41 53 48 20`       | String literal      | 7 bytes, `" FLASH "`    |
| `$02F0`     | `$0AF1` | `3B`                               | Character           | `";"`                   |
| `$02F1`     | `$0AF2` | `3A`                               | Statement separator | `:`                     |
| `$02F2`     | `$0AF3` | `9D`                               | Keyword             | `NORMAL`                |
| `$02F3`     | `$0AF4` | `3A`                               | Statement separator | `:`                     |
| `$02F4`     | `$0AF5` | `BA`                               | Keyword             | `PRINT`                 |
| `$02F5`     | `$0AF6` | `F3 01`                            | Variable reference  | STR array slot 1 (`F$`) |
| `$02F7`     | `$0AF8` | `28`                               | Character           | `"("`                   |
| `$02F8`     | `$0AF9` | `EB 0F`                            | 8-bit integer       | 15                      |
| `$02FA`     | `$0AFB` | `29`                               | Character           | `")"`                   |
| `$02FB`     | `$0AFC` | `F3 00`                            | Variable reference  | STR array slot 0 (`B$`) |
| `$02FD`     | `$0AFE` | `28`                               | Character           | `"("`                   |
| `$02FE`     | `$0AFF` | `EB 00`                            | 8-bit integer       | 0                       |
| `$0300`     | `$0B01` | `29`                               | Character           | `")"`                   |
| `$0301`     | `$0B02` | `00`                               | Line terminator     | `$00`                   |

### Line 195

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0302`     | `$0B03` | `08 0B` | Next line       | `$0B08` |
| `$0304`     | `$0B05` | `C3 00` | Line number     | 195     |
| `$0306`     | `$0B07` | `00`    | Line terminator | `$00`   |

### Line 196

| File offset | Address | Bytes            | Field               | Value                   |
| ----------- | ------- | ---------------- | ------------------- | ----------------------- |
| `$0307`     | `$0B08` | `62 0B`          | Next line           | `$0B62`                 |
| `$0309`     | `$0B0A` | `C4 00`          | Line number         | 196                     |
| `$030B`     | `$0B0C` | `F0 01`          | Variable reference  | STR slot 1 (`L$`)       |
| `$030D`     | `$0B0E` | `D0`             | Keyword             | `=`                     |
| `$030E`     | `$0B0F` | `F5 00`          | String literal      | 0 bytes, `""`           |
| `$0310`     | `$0B11` | `3A`             | Statement separator | `:`                     |
| `$0311`     | `$0B12` | `81`             | Keyword             | `FOR`                   |
| `$0312`     | `$0B13` | `EF 04`          | Variable reference  | INT slot 4 (`J%`)       |
| `$0314`     | `$0B15` | `D0`             | Keyword             | `=`                     |
| `$0315`     | `$0B16` | `EB 00`          | 8-bit integer       | 0                       |
| `$0317`     | `$0B18` | `C1`             | Keyword             | `TO`                    |
| `$0318`     | `$0B19` | `EB 1B`          | 8-bit integer       | 27                      |
| `$031A`     | `$0B1B` | `3A`             | Statement separator | `:`                     |
| `$031B`     | `$0B1C` | `F0 01`          | Variable reference  | STR slot 1 (`L$`)       |
| `$031D`     | `$0B1E` | `D0`             | Keyword             | `=`                     |
| `$031E`     | `$0B1F` | `F0 01`          | Variable reference  | STR slot 1 (`L$`)       |
| `$0320`     | `$0B21` | `C8`             | Keyword             | `+`                     |
| `$0321`     | `$0B22` | `F3 00`          | Variable reference  | STR array slot 0 (`B$`) |
| `$0323`     | `$0B24` | `28`             | Character           | `"("`                   |
| `$0324`     | `$0B25` | `EF 04`          | Variable reference  | INT slot 4 (`J%`)       |
| `$0326`     | `$0B27` | `C9`             | Keyword             | `-`                     |
| `$0327`     | `$0B28` | `D3`             | Keyword             | `INT`                   |
| `$0328`     | `$0B29` | `28`             | Character           | `"("`                   |
| `$0329`     | `$0B2A` | `EF 04`          | Variable reference  | INT slot 4 (`J%`)       |
| `$032B`     | `$0B2C` | `CB`             | Keyword             | `/`                     |
| `$032C`     | `$0B2D` | `EB 10`          | 8-bit integer       | 16                      |
| `$032E`     | `$0B2F` | `29`             | Character           | `")"`                   |
| `$032F`     | `$0B30` | `CA`             | Keyword             | `*`                     |
| `$0330`     | `$0B31` | `EB 10`          | 8-bit integer       | 16                      |
| `$0332`     | `$0B33` | `29`             | Character           | `")"`                   |
| `$0333`     | `$0B34` | `C8`             | Keyword             | `+`                     |
| `$0334`     | `$0B35` | `F5 03 20 20 20` | String literal      | 3 bytes, `"   "`        |
| `$0339`     | `$0B3A` | `3A`             | Statement separator | `:`                     |
| `$033A`     | `$0B3B` | `82`             | Keyword             | `NEXT`                  |
| `$033B`     | `$0B3C` | `3A`             | Statement separator | `:`                     |
| `$033C`     | `$0B3D` | `81`             | Keyword             | `FOR`                   |
| `$033D`     | `$0B3E` | `EF 00`          | Variable reference  | INT slot 0 (`I%`)       |
| `$033F`     | `$0B40` | `D0`             | Keyword             | `=`                     |
| `$0340`     | `$0B41` | `EB 00`          | 8-bit integer       | 0                       |
| `$0342`     | `$0B43` | `C1`             | Keyword             | `TO`                    |
| `$0343`     | `$0B44` | `EB 0F`          | 8-bit integer       | 15                      |
| `$0345`     | `$0B46` | `3A`             | Statement separator | `:`                     |
| `$0346`     | `$0B47` | `F3 03`          | Variable reference  | STR array slot 3 (`R$`) |
| `$0348`     | `$0B49` | `28`             | Character           | `"("`                   |
| `$0349`     | `$0B4A` | `EF 00`          | Variable reference  | INT slot 0 (`I%`)       |
| `$034B`     | `$0B4C` | `29`             | Character           | `")"`                   |
| `$034C`     | `$0B4D` | `D0`             | Keyword             | `=`                     |
| `$034D`     | `$0B4E` | `EA`             | Keyword             | `MID$`                  |
| `$034E`     | `$0B4F` | `28`             | Character           | `"("`                   |
| `$034F`     | `$0B50` | `F0 01`          | Variable reference  | STR slot 1 (`L$`)       |
| `$0351`     | `$0B52` | `2C`             | Character           | `","`                   |
| `$0352`     | `$0B53` | `EF 00`          | Variable reference  | INT slot 0 (`I%`)       |
| `$0354`     | `$0B55` | `CA`             | Keyword             | `*`                     |
| `$0355`     | `$0B56` | `EB 05`          | 8-bit integer       | 5                       |
| `$0357`     | `$0B58` | `C8`             | Keyword             | `+`                     |
| `$0358`     | `$0B59` | `EB 01`          | 8-bit integer       | 1                       |
| `$035A`     | `$0B5B` | `2C`             | Character           | `","`                   |
| `$035B`     | `$0B5C` | `EB 41`          | 8-bit integer       | 65                      |
| `$035D`     | `$0B5E` | `29`             | Character           | `")"`                   |
| `$035E`     | `$0B5F` | `3A`             | Statement separator | `:`                     |
| `$035F`     | `$0B60` | `82`             | Keyword             | `NEXT`                  |
| `$0360`     | `$0B61` | `00`             | Line terminator     | `$00`                   |

### Line 200

| File offset | Address | Bytes                                                                                                                        | Field               | Value                                                 |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | ------------------- | ----------------------------------------------------- |
| `$0361`     | `$0B62` | `A0 0B`                                                                                                                      | Next line           | `$0BA0`                                               |
| `$0363`     | `$0B64` | `C8 00`                                                                                                                      | Line number         | 200                                                   |
| `$0365`     | `$0B66` | `BA`                                                                                                                         | Keyword             | `PRINT`                                               |
| `$0366`     | `$0B67` | `3A`                                                                                                                         | Statement separator | `:`                                                   |
| `$0367`     | `$0B68` | `BA`                                                                                                                         | Keyword             | `PRINT`                                               |
| `$0368`     | `$0B69` | `F3 01`                                                                                                                      | Variable reference  | STR array slot 1 (`F$`)                               |
| `$036A`     | `$0B6B` | `28`                                                                                                                         | Character           | `"("`                                                 |
| `$036B`     | `$0B6C` | `EB 07`                                                                                                                      | 8-bit integer       | 7                                                     |
| `$036D`     | `$0B6E` | `29`                                                                                                                         | Character           | `")"`                                                 |
| `$036E`     | `$0B6F` | `F5 27 50 52 45 53 53 20 41 20 4B 45 59 3A 20 54 48 45 20 43 4F 4C 4F 55 52 53 20 53 43 52 4F 4C 4C 20 57 49 54 48 20 49 54` | String literal      | 39 bytes, `"PRESS A KEY: THE COLOURS SCROLL WITH IT"` |
| `$0397`     | `$0B98` | `3B`                                                                                                                         | Character           | `";"`                                                 |
| `$0398`     | `$0B99` | `3A`                                                                                                                         | Statement separator | `:`                                                   |
| `$0399`     | `$0B9A` | `BE`                                                                                                                         | Keyword             | `GET`                                                 |
| `$039A`     | `$0B9B` | `F0 03`                                                                                                                      | Variable reference  | STR slot 3 (`A$`)                                     |
| `$039C`     | `$0B9D` | `3A`                                                                                                                         | Statement separator | `:`                                                   |
| `$039D`     | `$0B9E` | `BA`                                                                                                                         | Keyword             | `PRINT`                                               |
| `$039E`     | `$0B9F` | `00`                                                                                                                         | Line terminator     | `$00`                                                 |

### Line 210

| File offset | Address | Bytes   | Field               | Value                   |
| ----------- | ------- | ------- | ------------------- | ----------------------- |
| `$039F`     | `$0BA0` | `CA 0B` | Next line           | `$0BCA`                 |
| `$03A1`     | `$0BA2` | `D2 00` | Line number         | 210                     |
| `$03A3`     | `$0BA4` | `81`    | Keyword             | `FOR`                   |
| `$03A4`     | `$0BA5` | `EF 00` | Variable reference  | INT slot 0 (`I%`)       |
| `$03A6`     | `$0BA7` | `D0`    | Keyword             | `=`                     |
| `$03A7`     | `$0BA8` | `EB 00` | 8-bit integer       | 0                       |
| `$03A9`     | `$0BAA` | `C1`    | Keyword             | `TO`                    |
| `$03AA`     | `$0BAB` | `EB 27` | 8-bit integer       | 39                      |
| `$03AC`     | `$0BAD` | `3A`    | Statement separator | `:`                     |
| `$03AD`     | `$0BAE` | `BA`    | Keyword             | `PRINT`                 |
| `$03AE`     | `$0BAF` | `F3 03` | Variable reference  | STR array slot 3 (`R$`) |
| `$03B0`     | `$0BB1` | `28`    | Character           | `"("`                   |
| `$03B1`     | `$0BB2` | `EF 00` | Variable reference  | INT slot 0 (`I%`)       |
| `$03B3`     | `$0BB4` | `C9`    | Keyword             | `-`                     |
| `$03B4`     | `$0BB5` | `D3`    | Keyword             | `INT`                   |
| `$03B5`     | `$0BB6` | `28`    | Character           | `"("`                   |
| `$03B6`     | `$0BB7` | `EF 00` | Variable reference  | INT slot 0 (`I%`)       |
| `$03B8`     | `$0BB9` | `CB`    | Keyword             | `/`                     |
| `$03B9`     | `$0BBA` | `EB 10` | 8-bit integer       | 16                      |
| `$03BB`     | `$0BBC` | `29`    | Character           | `")"`                   |
| `$03BC`     | `$0BBD` | `CA`    | Keyword             | `*`                     |
| `$03BD`     | `$0BBE` | `EB 10` | 8-bit integer       | 16                      |
| `$03BF`     | `$0BC0` | `29`    | Character           | `")"`                   |
| `$03C0`     | `$0BC1` | `F3 00` | Variable reference  | STR array slot 0 (`B$`) |
| `$03C2`     | `$0BC3` | `28`    | Character           | `"("`                   |
| `$03C3`     | `$0BC4` | `EB 00` | 8-bit integer       | 0                       |
| `$03C5`     | `$0BC6` | `29`    | Character           | `")"`                   |
| `$03C6`     | `$0BC7` | `3A`    | Statement separator | `:`                     |
| `$03C7`     | `$0BC8` | `82`    | Keyword             | `NEXT`                  |
| `$03C8`     | `$0BC9` | `00`    | Line terminator     | `$00`                   |

### Line 220

| File offset | Address | Bytes                                                                                                            | Field              | Value                                             |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | ------------------ | ------------------------------------------------- |
| `$03C9`     | `$0BCA` | `14 0C`                                                                                                          | Next line          | `$0C14`                                           |
| `$03CB`     | `$0BCC` | `DC 00`                                                                                                          | Line number        | 220                                               |
| `$03CD`     | `$0BCE` | `BA`                                                                                                             | Keyword            | `PRINT`                                           |
| `$03CE`     | `$0BCF` | `F3 01`                                                                                                          | Variable reference | STR array slot 1 (`F$`)                           |
| `$03D0`     | `$0BD1` | `28`                                                                                                             | Character          | `"("`                                             |
| `$03D1`     | `$0BD2` | `EB 0C`                                                                                                          | 8-bit integer      | 12                                                |
| `$03D3`     | `$0BD4` | `29`                                                                                                             | Character          | `")"`                                             |
| `$03D4`     | `$0BD5` | `F3 00`                                                                                                          | Variable reference | STR array slot 0 (`B$`)                           |
| `$03D6`     | `$0BD7` | `28`                                                                                                             | Character          | `"("`                                             |
| `$03D7`     | `$0BD8` | `EB 00`                                                                                                          | 8-bit integer      | 0                                                 |
| `$03D9`     | `$0BDA` | `29`                                                                                                             | Character          | `")"`                                             |
| `$03DA`     | `$0BDB` | `F5 23 54 48 45 20 43 4F 4E 53 4F 4C 45 20 53 54 41 59 53 20 4F 4E 3A 20 50 52 49 4E 54 20 43 48 52 24 28 36 29` | String literal     | 35 bytes, `"THE CONSOLE STAYS ON: PRINT CHR$(6)"` |
| `$03FF`     | `$0C00` | `E7`                                                                                                             | Keyword            | `CHR$`                                            |
| `$0400`     | `$0C01` | `28`                                                                                                             | Character          | `"("`                                             |
| `$0401`     | `$0C02` | `EB 22`                                                                                                          | 8-bit integer      | 34                                                |
| `$0403`     | `$0C04` | `29`                                                                                                             | Character          | `")"`                                             |
| `$0404`     | `$0C05` | `F5 01 44`                                                                                                       | String literal     | 1 bytes, `"D"`                                    |
| `$0407`     | `$0C08` | `E7`                                                                                                             | Keyword            | `CHR$`                                            |
| `$0408`     | `$0C09` | `28`                                                                                                             | Character          | `"("`                                             |
| `$0409`     | `$0C0A` | `EB 22`                                                                                                          | 8-bit integer      | 34                                                |
| `$040B`     | `$0C0C` | `29`                                                                                                             | Character          | `")"`                                             |
| `$040C`     | `$0C0D` | `F3 01`                                                                                                          | Variable reference | STR array slot 1 (`F$`)                           |
| `$040E`     | `$0C0F` | `28`                                                                                                             | Character          | `"("`                                             |
| `$040F`     | `$0C10` | `EB 0F`                                                                                                          | 8-bit integer      | 15                                                |
| `$0411`     | `$0C12` | `29`                                                                                                             | Character          | `")"`                                             |
| `$0412`     | `$0C13` | `00`                                                                                                             | Line terminator    | `$00`                                             |

### Line 230

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0413`     | `$0C14` | `1A 0C` | Next line       | `$0C1A` |
| `$0415`     | `$0C16` | `E6 00` | Line number     | 230     |
| `$0417`     | `$0C18` | `80`    | Keyword         | `END`   |
| `$0418`     | `$0C19` | `00`    | Line terminator | `$00`   |

### Line 1000

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0419`     | `$0C1A` | `1F 0C` | Next line       | `$0C1F` |
| `$041B`     | `$0C1C` | `E8 03` | Line number     | 1000    |
| `$041D`     | `$0C1E` | `00`    | Line terminator | `$00`   |

### Line 1010

| File offset | Address | Bytes      | Field               | Value              |
| ----------- | ------- | ---------- | ------------------- | ------------------ |
| `$041E`     | `$0C1F` | `74 0C`    | Next line           | `$0C74`            |
| `$0420`     | `$0C21` | `F2 03`    | Line number         | 1010               |
| `$0422`     | `$0C23` | `B9`       | Keyword             | `POKE`             |
| `$0423`     | `$0C24` | `EC 06 C0` | 16-bit integer      | 49158              |
| `$0426`     | `$0C27` | `2C`       | Character           | `","`              |
| `$0427`     | `$0C28` | `EB 00`    | 8-bit integer       | 0                  |
| `$0429`     | `$0C2A` | `3A`       | Statement separator | `:`                |
| `$042A`     | `$0C2B` | `EF 03`    | Variable reference  | INT slot 3 (`SL%`) |
| `$042C`     | `$0C2D` | `D0`       | Keyword             | `=`                |
| `$042D`     | `$0C2E` | `EB 00`    | 8-bit integer       | 0                  |
| `$042F`     | `$0C30` | `3A`       | Statement separator | `:`                |
| `$0430`     | `$0C31` | `81`       | Keyword             | `FOR`              |
| `$0431`     | `$0C32` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)  |
| `$0433`     | `$0C34` | `D0`       | Keyword             | `=`                |
| `$0434`     | `$0C35` | `EB 01`    | 8-bit integer       | 1                  |
| `$0436`     | `$0C37` | `C1`       | Keyword             | `TO`               |
| `$0437`     | `$0C38` | `EB 07`    | 8-bit integer       | 7                  |
| `$0439`     | `$0C3A` | `3A`       | Statement separator | `:`                |
| `$043A`     | `$0C3B` | `EE 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$043C`     | `$0C3D` | `D0`       | Keyword             | `=`                |
| `$043D`     | `$0C3E` | `EC 00 C0` | 16-bit integer      | 49152              |
| `$0440`     | `$0C41` | `C8`       | Keyword             | `+`                |
| `$0441`     | `$0C42` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)  |
| `$0443`     | `$0C44` | `CA`       | Keyword             | `*`                |
| `$0444`     | `$0C45` | `EC 00 01` | 16-bit integer      | 256                |
| `$0447`     | `$0C48` | `3A`       | Statement separator | `:`                |
| `$0448`     | `$0C49` | `AD`       | Keyword             | `IF`               |
| `$0449`     | `$0C4A` | `E2`       | Keyword             | `PEEK`             |
| `$044A`     | `$0C4B` | `28`       | Character           | `"("`              |
| `$044B`     | `$0C4C` | `EE 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$044D`     | `$0C4E` | `C8`       | Keyword             | `+`                |
| `$044E`     | `$0C4F` | `EB F0`    | 8-bit integer       | 240                |
| `$0450`     | `$0C51` | `29`       | Character           | `")"`              |
| `$0451`     | `$0C52` | `D0`       | Keyword             | `=`                |
| `$0452`     | `$0C53` | `EB 56`    | 8-bit integer       | 86                 |
| `$0454`     | `$0C55` | `CD`       | Keyword             | `AND`              |
| `$0455`     | `$0C56` | `E2`       | Keyword             | `PEEK`             |
| `$0456`     | `$0C57` | `28`       | Character           | `"("`              |
| `$0457`     | `$0C58` | `EE 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$0459`     | `$0C5A` | `C8`       | Keyword             | `+`                |
| `$045A`     | `$0C5B` | `EB F1`    | 8-bit integer       | 241                |
| `$045C`     | `$0C5D` | `29`       | Character           | `")"`              |
| `$045D`     | `$0C5E` | `D0`       | Keyword             | `=`                |
| `$045E`     | `$0C5F` | `EB 43`    | 8-bit integer       | 67                 |
| `$0460`     | `$0C61` | `CD`       | Keyword             | `AND`              |
| `$0461`     | `$0C62` | `E2`       | Keyword             | `PEEK`             |
| `$0462`     | `$0C63` | `28`       | Character           | `"("`              |
| `$0463`     | `$0C64` | `EE 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$0465`     | `$0C66` | `C8`       | Keyword             | `+`                |
| `$0466`     | `$0C67` | `EB F2`    | 8-bit integer       | 242                |
| `$0468`     | `$0C69` | `29`       | Character           | `")"`              |
| `$0469`     | `$0C6A` | `CF`       | Keyword             | `>`                |
| `$046A`     | `$0C6B` | `EB 03`    | 8-bit integer       | 3                  |
| `$046C`     | `$0C6D` | `C4`       | Keyword             | `THEN`             |
| `$046D`     | `$0C6E` | `EF 03`    | Variable reference  | INT slot 3 (`SL%`) |
| `$046F`     | `$0C70` | `D0`       | Keyword             | `=`                |
| `$0470`     | `$0C71` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)  |
| `$0472`     | `$0C73` | `00`       | Line terminator     | `$00`              |

### Line 1020

| File offset | Address | Bytes   | Field               | Value              |
| ----------- | ------- | ------- | ------------------- | ------------------ |
| `$0473`     | `$0C74` | `80 0C` | Next line           | `$0C80`            |
| `$0475`     | `$0C76` | `FC 03` | Line number         | 1020               |
| `$0477`     | `$0C78` | `82`    | Keyword             | `NEXT`             |
| `$0478`     | `$0C79` | `3A`    | Statement separator | `:`                |
| `$0479`     | `$0C7A` | `AD`    | Keyword             | `IF`               |
| `$047A`     | `$0C7B` | `EF 03` | Variable reference  | INT slot 3 (`SL%`) |
| `$047C`     | `$0C7D` | `C4`    | Keyword             | `THEN`             |
| `$047D`     | `$0C7E` | `B1`    | Keyword             | `RETURN`           |
| `$047E`     | `$0C7F` | `00`    | Line terminator     | `$00`              |

### Line 1030

| File offset | Address | Bytes                                                                                                                                       | Field               | Value                                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------- | ------------------- | ---------------------------------------------------------- |
| `$047F`     | `$0C80` | `B6 0C`                                                                                                                                     | Next line           | `$0CB6`                                                    |
| `$0481`     | `$0C82` | `06 04`                                                                                                                                     | Line number         | 1030                                                       |
| `$0483`     | `$0C84` | `BA`                                                                                                                                        | Keyword             | `PRINT`                                                    |
| `$0484`     | `$0C85` | `F5 2C 4E 4F 20 56 49 44 45 4F 20 43 41 52 44 20 28 56 45 52 53 49 4F 4E 20 34 20 4F 52 20 4C 41 54 45 52 29 20 49 4E 20 41 20 53 4C 4F 54` | String literal      | 44 bytes, `"NO VIDEO CARD (VERSION 4 OR LATER) IN A SLOT"` |
| `$04B2`     | `$0CB3` | `3A`                                                                                                                                        | Statement separator | `:`                                                        |
| `$04B3`     | `$0CB4` | `80`                                                                                                                                        | Keyword             | `END`                                                      |
| `$04B4`     | `$0CB5` | `00`                                                                                                                                        | Line terminator     | `$00`                                                      |

### Line 1100

| File offset | Address | Bytes            | Field              | Value              |
| ----------- | ------- | ---------------- | ------------------ | ------------------ |
| `$04B5`     | `$0CB6` | `C8 0C`          | Next line          | `$0CC8`            |
| `$04B7`     | `$0CB8` | `4C 04`          | Line number        | 1100               |
| `$04B9`     | `$0CBA` | `BA`             | Keyword            | `PRINT`            |
| `$04BA`     | `$0CBB` | `E7`             | Keyword            | `CHR$`             |
| `$04BB`     | `$0CBC` | `28`             | Character          | `"("`              |
| `$04BC`     | `$0CBD` | `EB 04`          | 8-bit integer      | 4                  |
| `$04BE`     | `$0CBF` | `29`             | Character          | `")"`              |
| `$04BF`     | `$0CC0` | `F5 03 50 52 23` | String literal     | 3 bytes, `"PR#"`   |
| `$04C4`     | `$0CC5` | `EF 03`          | Variable reference | INT slot 3 (`SL%`) |
| `$04C6`     | `$0CC7` | `00`             | Line terminator    | `$00`              |

### Line 1130

| File offset | Address | Bytes                                                   | Field               | Value                          |
| ----------- | ------- | ------------------------------------------------------- | ------------------- | ------------------------------ |
| `$04C7`     | `$0CC8` | `14 0D`                                                 | Next line           | `$0D14`                        |
| `$04C9`     | `$0CCA` | `6A 04`                                                 | Line number         | 1130                           |
| `$04CB`     | `$0CCC` | `F0 02`                                                 | Variable reference  | STR slot 2 (`H$`)              |
| `$04CD`     | `$0CCE` | `D0`                                                    | Keyword             | `=`                            |
| `$04CE`     | `$0CCF` | `F5 10 30 31 32 33 34 35 36 37 38 39 41 42 43 44 45 46` | String literal      | 16 bytes, `"0123456789ABCDEF"` |
| `$04E0`     | `$0CE1` | `3A`                                                    | Statement separator | `:`                            |
| `$04E1`     | `$0CE2` | `86`                                                    | Keyword             | `DIM`                          |
| `$04E2`     | `$0CE3` | `F3 01`                                                 | Variable reference  | STR array slot 1 (`F$`)        |
| `$04E4`     | `$0CE5` | `28`                                                    | Character           | `"("`                          |
| `$04E5`     | `$0CE6` | `EB 0F`                                                 | 8-bit integer       | 15                             |
| `$04E7`     | `$0CE8` | `29`                                                    | Character           | `")"`                          |
| `$04E8`     | `$0CE9` | `2C`                                                    | Character           | `","`                          |
| `$04E9`     | `$0CEA` | `F3 00`                                                 | Variable reference  | STR array slot 0 (`B$`)        |
| `$04EB`     | `$0CEC` | `28`                                                    | Character           | `"("`                          |
| `$04EC`     | `$0CED` | `EB 0F`                                                 | 8-bit integer       | 15                             |
| `$04EE`     | `$0CEF` | `29`                                                    | Character           | `")"`                          |
| `$04EF`     | `$0CF0` | `2C`                                                    | Character           | `","`                          |
| `$04F0`     | `$0CF1` | `F3 04`                                                 | Variable reference  | STR array slot 4 (`N$`)        |
| `$04F2`     | `$0CF3` | `28`                                                    | Character           | `"("`                          |
| `$04F3`     | `$0CF4` | `EB 0F`                                                 | 8-bit integer       | 15                             |
| `$04F5`     | `$0CF6` | `29`                                                    | Character           | `")"`                          |
| `$04F6`     | `$0CF7` | `2C`                                                    | Character           | `","`                          |
| `$04F7`     | `$0CF8` | `F2 00`                                                 | Variable reference  | INT array slot 0 (`R%`)        |
| `$04F9`     | `$0CFA` | `28`                                                    | Character           | `"("`                          |
| `$04FA`     | `$0CFB` | `EB 07`                                                 | 8-bit integer       | 7                              |
| `$04FC`     | `$0CFD` | `29`                                                    | Character           | `")"`                          |
| `$04FD`     | `$0CFE` | `2C`                                                    | Character           | `","`                          |
| `$04FE`     | `$0CFF` | `F3 02`                                                 | Variable reference  | STR array slot 2 (`D$`)        |
| `$0500`     | `$0D01` | `28`                                                    | Character           | `"("`                          |
| `$0501`     | `$0D02` | `EB 0F`                                                 | 8-bit integer       | 15                             |
| `$0503`     | `$0D04` | `29`                                                    | Character           | `")"`                          |
| `$0504`     | `$0D05` | `2C`                                                    | Character           | `","`                          |
| `$0505`     | `$0D06` | `F3 05`                                                 | Variable reference  | STR array slot 5 (`E$`)        |
| `$0507`     | `$0D08` | `28`                                                    | Character           | `"("`                          |
| `$0508`     | `$0D09` | `EB 0F`                                                 | 8-bit integer       | 15                             |
| `$050A`     | `$0D0B` | `29`                                                    | Character           | `")"`                          |
| `$050B`     | `$0D0C` | `2C`                                                    | Character           | `","`                          |
| `$050C`     | `$0D0D` | `F3 03`                                                 | Variable reference  | STR array slot 3 (`R$`)        |
| `$050E`     | `$0D0F` | `28`                                                    | Character           | `"("`                          |
| `$050F`     | `$0D10` | `EB 0F`                                                 | 8-bit integer       | 15                             |
| `$0511`     | `$0D12` | `29`                                                    | Character           | `")"`                          |
| `$0512`     | `$0D13` | `00`                                                    | Line terminator     | `$00`                          |

### Line 1140

| File offset | Address | Bytes      | Field               | Value                   |
| ----------- | ------- | ---------- | ------------------- | ----------------------- |
| `$0513`     | `$0D14` | `7C 0D`    | Next line           | `$0D7C`                 |
| `$0515`     | `$0D16` | `74 04`    | Line number         | 1140                    |
| `$0517`     | `$0D18` | `81`       | Keyword             | `FOR`                   |
| `$0518`     | `$0D19` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$051A`     | `$0D1B` | `D0`       | Keyword             | `=`                     |
| `$051B`     | `$0D1C` | `EB 00`    | 8-bit integer       | 0                       |
| `$051D`     | `$0D1E` | `C1`       | Keyword             | `TO`                    |
| `$051E`     | `$0D1F` | `EB 0F`    | 8-bit integer       | 15                      |
| `$0520`     | `$0D21` | `3A`       | Statement separator | `:`                     |
| `$0521`     | `$0D22` | `F3 02`    | Variable reference  | STR array slot 2 (`D$`) |
| `$0523`     | `$0D24` | `28`       | Character           | `"("`                   |
| `$0524`     | `$0D25` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$0526`     | `$0D27` | `29`       | Character           | `")"`                   |
| `$0527`     | `$0D28` | `D0`       | Keyword             | `=`                     |
| `$0528`     | `$0D29` | `EA`       | Keyword             | `MID$`                  |
| `$0529`     | `$0D2A` | `28`       | Character           | `"("`                   |
| `$052A`     | `$0D2B` | `F0 02`    | Variable reference  | STR slot 2 (`H$`)       |
| `$052C`     | `$0D2D` | `2C`       | Character           | `","`                   |
| `$052D`     | `$0D2E` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$052F`     | `$0D30` | `C8`       | Keyword             | `+`                     |
| `$0530`     | `$0D31` | `EB 01`    | 8-bit integer       | 1                       |
| `$0532`     | `$0D33` | `2C`       | Character           | `","`                   |
| `$0533`     | `$0D34` | `EB 01`    | 8-bit integer       | 1                       |
| `$0535`     | `$0D36` | `29`       | Character           | `")"`                   |
| `$0536`     | `$0D37` | `3A`       | Statement separator | `:`                     |
| `$0537`     | `$0D38` | `F3 05`    | Variable reference  | STR array slot 5 (`E$`) |
| `$0539`     | `$0D3A` | `28`       | Character           | `"("`                   |
| `$053A`     | `$0D3B` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$053C`     | `$0D3D` | `29`       | Character           | `")"`                   |
| `$053D`     | `$0D3E` | `D0`       | Keyword             | `=`                     |
| `$053E`     | `$0D3F` | `F5 01 20` | String literal      | 1 bytes, `" "`          |
| `$0541`     | `$0D42` | `C8`       | Keyword             | `+`                     |
| `$0542`     | `$0D43` | `F3 02`    | Variable reference  | STR array slot 2 (`D$`) |
| `$0544`     | `$0D45` | `28`       | Character           | `"("`                   |
| `$0545`     | `$0D46` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$0547`     | `$0D48` | `29`       | Character           | `")"`                   |
| `$0548`     | `$0D49` | `3A`       | Statement separator | `:`                     |
| `$0549`     | `$0D4A` | `F3 01`    | Variable reference  | STR array slot 1 (`F$`) |
| `$054B`     | `$0D4C` | `28`       | Character           | `"("`                   |
| `$054C`     | `$0D4D` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$054E`     | `$0D4F` | `29`       | Character           | `")"`                   |
| `$054F`     | `$0D50` | `D0`       | Keyword             | `=`                     |
| `$0550`     | `$0D51` | `E7`       | Keyword             | `CHR$`                  |
| `$0551`     | `$0D52` | `28`       | Character           | `"("`                   |
| `$0552`     | `$0D53` | `EB 06`    | 8-bit integer       | 6                       |
| `$0554`     | `$0D55` | `29`       | Character           | `")"`                   |
| `$0555`     | `$0D56` | `C8`       | Keyword             | `+`                     |
| `$0556`     | `$0D57` | `F3 02`    | Variable reference  | STR array slot 2 (`D$`) |
| `$0558`     | `$0D59` | `28`       | Character           | `"("`                   |
| `$0559`     | `$0D5A` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$055B`     | `$0D5C` | `29`       | Character           | `")"`                   |
| `$055C`     | `$0D5D` | `3A`       | Statement separator | `:`                     |
| `$055D`     | `$0D5E` | `F3 00`    | Variable reference  | STR array slot 0 (`B$`) |
| `$055F`     | `$0D60` | `28`       | Character           | `"("`                   |
| `$0560`     | `$0D61` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$0562`     | `$0D63` | `29`       | Character           | `")"`                   |
| `$0563`     | `$0D64` | `D0`       | Keyword             | `=`                     |
| `$0564`     | `$0D65` | `E7`       | Keyword             | `CHR$`                  |
| `$0565`     | `$0D66` | `28`       | Character           | `"("`                   |
| `$0566`     | `$0D67` | `EB 02`    | 8-bit integer       | 2                       |
| `$0568`     | `$0D69` | `29`       | Character           | `")"`                   |
| `$0569`     | `$0D6A` | `C8`       | Keyword             | `+`                     |
| `$056A`     | `$0D6B` | `F3 02`    | Variable reference  | STR array slot 2 (`D$`) |
| `$056C`     | `$0D6D` | `28`       | Character           | `"("`                   |
| `$056D`     | `$0D6E` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$056F`     | `$0D70` | `29`       | Character           | `")"`                   |
| `$0570`     | `$0D71` | `3A`       | Statement separator | `:`                     |
| `$0571`     | `$0D72` | `87`       | Keyword             | `READ`                  |
| `$0572`     | `$0D73` | `F3 04`    | Variable reference  | STR array slot 4 (`N$`) |
| `$0574`     | `$0D75` | `28`       | Character           | `"("`                   |
| `$0575`     | `$0D76` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$0577`     | `$0D78` | `29`       | Character           | `")"`                   |
| `$0578`     | `$0D79` | `3A`       | Statement separator | `:`                     |
| `$0579`     | `$0D7A` | `82`       | Keyword             | `NEXT`                  |
| `$057A`     | `$0D7B` | `00`       | Line terminator     | `$00`                   |

### Line 1150

| File offset | Address | Bytes   | Field               | Value                   |
| ----------- | ------- | ------- | ------------------- | ----------------------- |
| `$057B`     | `$0D7C` | `96 0D` | Next line           | `$0D96`                 |
| `$057D`     | `$0D7E` | `7E 04` | Line number         | 1150                    |
| `$057F`     | `$0D80` | `81`    | Keyword             | `FOR`                   |
| `$0580`     | `$0D81` | `EF 00` | Variable reference  | INT slot 0 (`I%`)       |
| `$0582`     | `$0D83` | `D0`    | Keyword             | `=`                     |
| `$0583`     | `$0D84` | `EB 00` | 8-bit integer       | 0                       |
| `$0585`     | `$0D86` | `C1`    | Keyword             | `TO`                    |
| `$0586`     | `$0D87` | `EB 07` | 8-bit integer       | 7                       |
| `$0588`     | `$0D89` | `3A`    | Statement separator | `:`                     |
| `$0589`     | `$0D8A` | `87`    | Keyword             | `READ`                  |
| `$058A`     | `$0D8B` | `F2 00` | Variable reference  | INT array slot 0 (`R%`) |
| `$058C`     | `$0D8D` | `28`    | Character           | `"("`                   |
| `$058D`     | `$0D8E` | `EF 00` | Variable reference  | INT slot 0 (`I%`)       |
| `$058F`     | `$0D90` | `29`    | Character           | `")"`                   |
| `$0590`     | `$0D91` | `3A`    | Statement separator | `:`                     |
| `$0591`     | `$0D92` | `82`    | Keyword             | `NEXT`                  |
| `$0592`     | `$0D93` | `3A`    | Statement separator | `:`                     |
| `$0593`     | `$0D94` | `B1`    | Keyword             | `RETURN`                |
| `$0594`     | `$0D95` | `00`    | Line terminator     | `$00`                   |

### Line 1160

| File offset | Address | Bytes                                    | Field           | Value           |
| ----------- | ------- | ---------------------------------------- | --------------- | --------------- |
| `$0595`     | `$0D96` | `F3 0D`                                  | Next line       | `$0DF3`         |
| `$0597`     | `$0D98` | `88 04`                                  | Line number     | 1160            |
| `$0599`     | `$0D9A` | `83 F2 0D`                               | DATA            | Ends at `$0DF2` |
| `$059C`     | `$0D9D` | `02 05 42 4C 41 43 4B`                   | DATA item       | `"BLACK"`       |
| `$05A3`     | `$0DA4` | `02 08 44 45 45 50 20 52 45 44`          | DATA item       | `"DEEP RED"`    |
| `$05AD`     | `$0DAE` | `02 09 44 41 52 4B 20 42 4C 55 45`       | DATA item       | `"DARK BLUE"`   |
| `$05B8`     | `$0DB9` | `02 06 50 55 52 50 4C 45`                | DATA item       | `"PURPLE"`      |
| `$05C0`     | `$0DC1` | `02 0A 44 41 52 4B 20 47 52 45 45 4E`    | DATA item       | `"DARK GREEN"`  |
| `$05CC`     | `$0DCD` | `02 09 44 41 52 4B 20 47 52 41 59`       | DATA item       | `"DARK GRAY"`   |
| `$05D7`     | `$0DD8` | `02 0B 4D 45 44 49 55 4D 20 42 4C 55 45` | DATA item       | `"MEDIUM BLUE"` |
| `$05E4`     | `$0DE5` | `02 0A 4C 49 47 48 54 20 42 4C 55 45`    | DATA item       | `"LIGHT BLUE"`  |
| `$05F0`     | `$0DF1` | `00`                                     | DATA terminator | `$00`           |
| `$05F1`     | `$0DF2` | `00`                                     | Line terminator | `$00`           |

### Line 1170

| File offset | Address | Bytes                                    | Field           | Value           |
| ----------- | ------- | ---------------------------------------- | --------------- | --------------- |
| `$05F2`     | `$0DF3` | `45 0E`                                  | Next line       | `$0E45`         |
| `$05F4`     | `$0DF5` | `92 04`                                  | Line number     | 1170            |
| `$05F6`     | `$0DF7` | `83 44 0E`                               | DATA            | Ends at `$0E44` |
| `$05F9`     | `$0DFA` | `02 05 42 52 4F 57 4E`                   | DATA item       | `"BROWN"`       |
| `$0600`     | `$0E01` | `02 06 4F 52 41 4E 47 45`                | DATA item       | `"ORANGE"`      |
| `$0608`     | `$0E09` | `02 0A 4C 49 47 48 54 20 47 52 41 59`    | DATA item       | `"LIGHT GRAY"`  |
| `$0614`     | `$0E15` | `02 04 50 49 4E 4B`                      | DATA item       | `"PINK"`        |
| `$061A`     | `$0E1B` | `02 0B 4C 49 47 48 54 20 47 52 45 45 4E` | DATA item       | `"LIGHT GREEN"` |
| `$0627`     | `$0E28` | `02 06 59 45 4C 4C 4F 57`                | DATA item       | `"YELLOW"`      |
| `$062F`     | `$0E30` | `02 0A 41 51 55 41 4D 41 52 49 4E 45`    | DATA item       | `"AQUAMARINE"`  |
| `$063B`     | `$0E3C` | `02 05 57 48 49 54 45`                   | DATA item       | `"WHITE"`       |
| `$0642`     | `$0E43` | `00`                                     | DATA terminator | `$00`           |
| `$0643`     | `$0E44` | `00`                                     | Line terminator | `$00`           |

### Line 1180

| File offset | Address | Bytes      | Field           | Value           |
| ----------- | ------- | ---------- | --------------- | --------------- |
| `$0644`     | `$0E45` | `5E 0E`    | Next line       | `$0E5E`         |
| `$0646`     | `$0E47` | `9C 04`    | Line number     | 1180            |
| `$0648`     | `$0E49` | `83 5D 0E` | DATA            | Ends at `$0E5D` |
| `$064B`     | `$0E4C` | `EB 01`    | DATA item       | 1               |
| `$064D`     | `$0E4E` | `EB 09`    | DATA item       | 9               |
| `$064F`     | `$0E50` | `EB 0D`    | DATA item       | 13              |
| `$0651`     | `$0E52` | `EB 0C`    | DATA item       | 12              |
| `$0653`     | `$0E54` | `EB 0E`    | DATA item       | 14              |
| `$0655`     | `$0E56` | `EB 07`    | DATA item       | 7               |
| `$0657`     | `$0E58` | `EB 06`    | DATA item       | 6               |
| `$0659`     | `$0E5A` | `EB 03`    | DATA item       | 3               |
| `$065B`     | `$0E5C` | `00`       | DATA terminator | `$00`           |
| `$065C`     | `$0E5D` | `00`       | Line terminator | `$00`           |

### Line 1200

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$065D`     | `$0E5E` | `63 0E` | Next line       | `$0E63` |
| `$065F`     | `$0E60` | `B0 04` | Line number     | 1200    |
| `$0661`     | `$0E62` | `00`    | Line terminator | `$00`   |

### Line 1210

| File offset | Address | Bytes   | Field               | Value             |
| ----------- | ------- | ------- | ------------------- | ----------------- |
| `$0662`     | `$0E63` | `83 0E` | Next line           | `$0E83`           |
| `$0664`     | `$0E65` | `BA 04` | Line number         | 1210              |
| `$0666`     | `$0E67` | `BA`    | Keyword             | `PRINT`           |
| `$0667`     | `$0E68` | `F0 00` | Variable reference  | STR slot 0 (`T$`) |
| `$0669`     | `$0E6A` | `3B`    | Character           | `";"`             |
| `$066A`     | `$0E6B` | `3A`    | Statement separator | `:`               |
| `$066B`     | `$0E6C` | `AD`    | Keyword             | `IF`              |
| `$066C`     | `$0E6D` | `E3`    | Keyword             | `LEN`             |
| `$066D`     | `$0E6E` | `28`    | Character           | `"("`             |
| `$066E`     | `$0E6F` | `F0 00` | Variable reference  | STR slot 0 (`T$`) |
| `$0670`     | `$0E71` | `29`    | Character           | `")"`             |
| `$0671`     | `$0E72` | `D1`    | Keyword             | `<`               |
| `$0672`     | `$0E73` | `EF 02` | Variable reference  | INT slot 2 (`W%`) |
| `$0674`     | `$0E75` | `C4`    | Keyword             | `THEN`            |
| `$0675`     | `$0E76` | `BA`    | Keyword             | `PRINT`           |
| `$0676`     | `$0E77` | `C3`    | Keyword             | `SPC(`            |
| `$0677`     | `$0E78` | `EF 02` | Variable reference  | INT slot 2 (`W%`) |
| `$0679`     | `$0E7A` | `C9`    | Keyword             | `-`               |
| `$067A`     | `$0E7B` | `E3`    | Keyword             | `LEN`             |
| `$067B`     | `$0E7C` | `28`    | Character           | `"("`             |
| `$067C`     | `$0E7D` | `F0 00` | Variable reference  | STR slot 0 (`T$`) |
| `$067E`     | `$0E7F` | `29`    | Character           | `")"`             |
| `$067F`     | `$0E80` | `29`    | Character           | `")"`             |
| `$0680`     | `$0E81` | `3B`    | Character           | `";"`             |
| `$0681`     | `$0E82` | `00`    | Line terminator     | `$00`             |

### Line 1220

| File offset | Address | Bytes   | Field           | Value    |
| ----------- | ------- | ------- | --------------- | -------- |
| `$0682`     | `$0E83` | `89 0E` | Next line       | `$0E89`  |
| `$0684`     | `$0E85` | `C4 04` | Line number     | 1220     |
| `$0686`     | `$0E87` | `B1`    | Keyword         | `RETURN` |
| `$0687`     | `$0E88` | `00`    | Line terminator | `$00`    |

### Line 1300

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0688`     | `$0E89` | `8E 0E` | Next line       | `$0E8E` |
| `$068A`     | `$0E8B` | `14 05` | Line number     | 1300    |
| `$068C`     | `$0E8D` | `00`    | Line terminator | `$00`   |

### Line 1310

| File offset | Address | Bytes   | Field               | Value             |
| ----------- | ------- | ------- | ------------------- | ----------------- |
| `$068D`     | `$0E8E` | `AB 0E` | Next line           | `$0EAB`           |
| `$068F`     | `$0E90` | `1E 05` | Line number         | 1310              |
| `$0691`     | `$0E92` | `EF 05` | Variable reference  | INT slot 5 (`C%`) |
| `$0693`     | `$0E94` | `D0`    | Keyword             | `=`               |
| `$0694`     | `$0E95` | `EB 0F` | 8-bit integer       | 15                |
| `$0696`     | `$0E97` | `3A`    | Statement separator | `:`               |
| `$0697`     | `$0E98` | `AD`    | Keyword             | `IF`              |
| `$0698`     | `$0E99` | `EF 01` | Variable reference  | INT slot 1 (`K%`) |
| `$069A`     | `$0E9B` | `D0`    | Keyword             | `=`               |
| `$069B`     | `$0E9C` | `EB 07` | 8-bit integer       | 7                 |
| `$069D`     | `$0E9E` | `CE`    | Keyword             | `OR`              |
| `$069E`     | `$0E9F` | `EF 01` | Variable reference  | INT slot 1 (`K%`) |
| `$06A0`     | `$0EA1` | `CF`    | Keyword             | `>`               |
| `$06A1`     | `$0EA2` | `EB 08` | 8-bit integer       | 8                 |
| `$06A3`     | `$0EA4` | `C4`    | Keyword             | `THEN`            |
| `$06A4`     | `$0EA5` | `EF 05` | Variable reference  | INT slot 5 (`C%`) |
| `$06A6`     | `$0EA7` | `D0`    | Keyword             | `=`               |
| `$06A7`     | `$0EA8` | `EB 00` | 8-bit integer       | 0                 |
| `$06A9`     | `$0EAA` | `00`    | Line terminator     | `$00`             |

### Line 1320

| File offset | Address | Bytes      | Field               | Value                   |
| ----------- | ------- | ---------- | ------------------- | ----------------------- |
| `$06AA`     | `$0EAB` | `E3 0E`    | Next line           | `$0EE3`                 |
| `$06AC`     | `$0EAD` | `28 05`    | Line number         | 1320                    |
| `$06AE`     | `$0EAF` | `BA`       | Keyword             | `PRINT`                 |
| `$06AF`     | `$0EB0` | `F3 01`    | Variable reference  | STR array slot 1 (`F$`) |
| `$06B1`     | `$0EB2` | `28`       | Character           | `"("`                   |
| `$06B2`     | `$0EB3` | `EF 05`    | Variable reference  | INT slot 5 (`C%`)       |
| `$06B4`     | `$0EB5` | `29`       | Character           | `")"`                   |
| `$06B5`     | `$0EB6` | `F3 00`    | Variable reference  | STR array slot 0 (`B$`) |
| `$06B7`     | `$0EB8` | `28`       | Character           | `"("`                   |
| `$06B8`     | `$0EB9` | `EF 01`    | Variable reference  | INT slot 1 (`K%`)       |
| `$06BA`     | `$0EBB` | `29`       | Character           | `")"`                   |
| `$06BB`     | `$0EBC` | `F3 05`    | Variable reference  | STR array slot 5 (`E$`) |
| `$06BD`     | `$0EBE` | `28`       | Character           | `"("`                   |
| `$06BE`     | `$0EBF` | `EF 01`    | Variable reference  | INT slot 1 (`K%`)       |
| `$06C0`     | `$0EC1` | `29`       | Character           | `")"`                   |
| `$06C1`     | `$0EC2` | `F5 01 20` | String literal      | 1 bytes, `" "`          |
| `$06C4`     | `$0EC5` | `F3 01`    | Variable reference  | STR array slot 1 (`F$`) |
| `$06C6`     | `$0EC7` | `28`       | Character           | `"("`                   |
| `$06C7`     | `$0EC8` | `EF 01`    | Variable reference  | INT slot 1 (`K%`)       |
| `$06C9`     | `$0ECA` | `29`       | Character           | `")"`                   |
| `$06CA`     | `$0ECB` | `F3 00`    | Variable reference  | STR array slot 0 (`B$`) |
| `$06CC`     | `$0ECD` | `28`       | Character           | `"("`                   |
| `$06CD`     | `$0ECE` | `EB 00`    | 8-bit integer       | 0                       |
| `$06CF`     | `$0ED0` | `29`       | Character           | `")"`                   |
| `$06D0`     | `$0ED1` | `3B`       | Character           | `";"`                   |
| `$06D1`     | `$0ED2` | `3A`       | Statement separator | `:`                     |
| `$06D2`     | `$0ED3` | `AD`       | Keyword             | `IF`                    |
| `$06D3`     | `$0ED4` | `EF 01`    | Variable reference  | INT slot 1 (`K%`)       |
| `$06D5`     | `$0ED6` | `D0`       | Keyword             | `=`                     |
| `$06D6`     | `$0ED7` | `EB 00`    | 8-bit integer       | 0                       |
| `$06D8`     | `$0ED9` | `C4`       | Keyword             | `THEN`                  |
| `$06D9`     | `$0EDA` | `BA`       | Keyword             | `PRINT`                 |
| `$06DA`     | `$0EDB` | `F3 00`    | Variable reference  | STR array slot 0 (`B$`) |
| `$06DC`     | `$0EDD` | `28`       | Character           | `"("`                   |
| `$06DD`     | `$0EDE` | `EB 05`    | 8-bit integer       | 5                       |
| `$06DF`     | `$0EE0` | `29`       | Character           | `")"`                   |
| `$06E0`     | `$0EE1` | `3B`       | Character           | `";"`                   |
| `$06E1`     | `$0EE2` | `00`       | Line terminator     | `$00`                   |

### Line 1330

| File offset | Address | Bytes         | Field               | Value                   |
| ----------- | ------- | ------------- | ------------------- | ----------------------- |
| `$06E2`     | `$0EE3` | `00 00`       | Next line           | `$0000` (last line)     |
| `$06E4`     | `$0EE5` | `32 05`       | Line number         | 1330                    |
| `$06E6`     | `$0EE7` | `F0 00`       | Variable reference  | STR slot 0 (`T$`)       |
| `$06E8`     | `$0EE9` | `D0`          | Keyword             | `=`                     |
| `$06E9`     | `$0EEA` | `F5 01 20`    | String literal      | 1 bytes, `" "`          |
| `$06EC`     | `$0EED` | `C8`          | Keyword             | `+`                     |
| `$06ED`     | `$0EEE` | `F3 04`       | Variable reference  | STR array slot 4 (`N$`) |
| `$06EF`     | `$0EF0` | `28`          | Character           | `"("`                   |
| `$06F0`     | `$0EF1` | `EF 01`       | Variable reference  | INT slot 1 (`K%`)       |
| `$06F2`     | `$0EF3` | `29`          | Character           | `")"`                   |
| `$06F3`     | `$0EF4` | `3A`          | Statement separator | `:`                     |
| `$06F4`     | `$0EF5` | `EF 02`       | Variable reference  | INT slot 2 (`W%`)       |
| `$06F6`     | `$0EF7` | `D0`          | Keyword             | `=`                     |
| `$06F7`     | `$0EF8` | `EB 11`       | 8-bit integer       | 17                      |
| `$06F9`     | `$0EFA` | `3A`          | Statement separator | `:`                     |
| `$06FA`     | `$0EFB` | `B0`          | Keyword             | `GOSUB`                 |
| `$06FB`     | `$0EFC` | `5E 0E B0 04` | Line target         | Line 1200 → `$0E5E`     |
| `$06FF`     | `$0F00` | `3A`          | Statement separator | `:`                     |
| `$0700`     | `$0F01` | `B1`          | Keyword             | `RETURN`                |
| `$0701`     | `$0F02` | `00`          | Line terminator     | `$00`                   |
