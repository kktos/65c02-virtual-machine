# Applesoft2 fast-form program

Load address `$11ED` · 1947 bytes · 42 lines · 3 DATA statements

## Header

| File offset | Address | Bytes   | Field                      | Value     |
| ----------- | ------- | ------- | -------------------------- | --------- |
| `$0000`     | `$11ED` | `A2 03` | Magic / version            | `$A2` / 3 |
| `$0002`     | `$11EF` | `5D 12` | First line                 | `$125D`   |
| `$0004`     | `$11F1` | `4F 12` | DATA table                 | `$124F`   |
| `$0006`     | `$11F3` | `FE 11` | Variable declaration table | `$11FE`   |
| `$0008`     | `$11F5` | `01`    | REAL slots                 | 1         |
| `$0009`     | `$11F6` | `06`    | INT slots                  | 6         |
| `$000A`     | `$11F7` | `06`    | STR slots                  | 6         |
| `$000B`     | `$11F8` | `00`    | REAL array slots           | 0         |
| `$000C`     | `$11F9` | `01`    | INT array slots            | 1         |
| `$000D`     | `$11FA` | `06`    | STR array slots            | 6         |
| `$000E`     | `$11FB` | `00`    | FN slots                   | 0         |
| `$000F`     | `$11FC` | `88 19` | Program end (exclusive)    | `$1988`   |

## Variable declarations

| File offset | Address | Bytes         | Field      | Value         |
| ----------- | ------- | ------------- | ---------- | ------------- |
| `$0011`     | `$11FE` | `00 42 00 00` | REAL       | `B`, slot 0   |
| `$0015`     | `$1202` | `01 49 00 00` | INT        | `I%`, slot 0  |
| `$0019`     | `$1206` | `01 4A 00 01` | INT        | `J%`, slot 1  |
| `$001D`     | `$120A` | `01 4B 00 02` | INT        | `K%`, slot 2  |
| `$0021`     | `$120E` | `01 57 00 03` | INT        | `W%`, slot 3  |
| `$0025`     | `$1212` | `01 53 4C 04` | INT        | `SL%`, slot 4 |
| `$0029`     | `$1216` | `01 43 00 05` | INT        | `C%`, slot 5  |
| `$002D`     | `$121A` | `02 54 00 00` | STR        | `T$`, slot 0  |
| `$0031`     | `$121E` | `02 4C 00 01` | STR        | `L$`, slot 1  |
| `$0035`     | `$1222` | `02 43 00 02` | STR        | `C$`, slot 2  |
| `$0039`     | `$1226` | `02 53 00 03` | STR        | `S$`, slot 3  |
| `$003D`     | `$122A` | `02 48 00 04` | STR        | `H$`, slot 4  |
| `$0041`     | `$122E` | `02 41 00 05` | STR        | `A$`, slot 5  |
| `$0045`     | `$1232` | `04 52 00 00` | INT array  | `R%`, slot 0  |
| `$0049`     | `$1236` | `05 42 00 00` | STR array  | `B$`, slot 0  |
| `$004D`     | `$123A` | `05 46 00 01` | STR array  | `F$`, slot 1  |
| `$0051`     | `$123E` | `05 44 00 02` | STR array  | `D$`, slot 2  |
| `$0055`     | `$1242` | `05 45 00 03` | STR array  | `E$`, slot 3  |
| `$0059`     | `$1246` | `05 52 00 04` | STR array  | `R$`, slot 4  |
| `$005D`     | `$124A` | `05 4E 00 05` | STR array  | `N$`, slot 5  |
| `$0061`     | `$124E` | `FF`          | Terminator | `$FF`         |

## DATA table

| File offset | Address | Bytes         | Field        | Value                                                      |
| ----------- | ------- | ------------- | ------------ | ---------------------------------------------------------- |
| `$0062`     | `$124F` | `22 18 88 04` | DATA pointer | `$1822` (file offset `$0635`), line 1160, token at `$181F` |
| `$0066`     | `$1253` | `7F 18 92 04` | DATA pointer | `$187F` (file offset `$0692`), line 1170, token at `$187C` |
| `$006A`     | `$1257` | `D1 18 9C 04` | DATA pointer | `$18D1` (file offset `$06E4`), line 1180, token at `$18CE` |
| `$006E`     | `$125B` | `00 00`       | Terminator   | `$0000`                                                    |

## Lines

### Line 5

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0070`     | `$125D` | `6F 12` | Next line       | `$126F` |
| `$0072`     | `$125F` | `05 00` | Line number     | 5       |
| `$0074`     | `$1261` | `B8`    | Keyword         | `DEF`   |
| `$0075`     | `$1262` | `D3`    | Keyword         | `INT`   |
| `$0076`     | `$1263` | `43`    | Character       | `"C"`   |
| `$0077`     | `$1264` | `2C`    | Character       | `","`   |
| `$0078`     | `$1265` | `49`    | Character       | `"I"`   |
| `$0079`     | `$1266` | `C9`    | Keyword         | `-`     |
| `$007A`     | `$1267` | `4B`    | Character       | `"K"`   |
| `$007B`     | `$1268` | `2C`    | Character       | `","`   |
| `$007C`     | `$1269` | `52`    | Character       | `"R"`   |
| `$007D`     | `$126A` | `2C`    | Character       | `","`   |
| `$007E`     | `$126B` | `53`    | Character       | `"S"`   |
| `$007F`     | `$126C` | `2C`    | Character       | `","`   |
| `$0080`     | `$126D` | `57`    | Character       | `"W"`   |
| `$0081`     | `$126E` | `00`    | Line terminator | `$00`   |

### Line 10

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0082`     | `$126F` | `74 12` | Next line       | `$1274` |
| `$0084`     | `$1271` | `0A 00` | Line number     | 10      |
| `$0086`     | `$1273` | `00`    | Line terminator | `$00`   |

### Line 20

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0087`     | `$1274` | `79 12` | Next line       | `$1279` |
| `$0089`     | `$1276` | `14 00` | Line number     | 20      |
| `$008B`     | `$1278` | `00`    | Line terminator | `$00`   |

### Line 30

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$008C`     | `$1279` | `7E 12` | Next line       | `$127E` |
| `$008E`     | `$127B` | `1E 00` | Line number     | 30      |
| `$0090`     | `$127D` | `00`    | Line terminator | `$00`   |

### Line 40

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0091`     | `$127E` | `83 12` | Next line       | `$1283` |
| `$0093`     | `$1280` | `28 00` | Line number     | 40      |
| `$0095`     | `$1282` | `00`    | Line terminator | `$00`   |

### Line 50

| File offset | Address | Bytes         | Field           | Value               |
| ----------- | ------- | ------------- | --------------- | ------------------- |
| `$0096`     | `$1283` | `8D 12`       | Next line       | `$128D`             |
| `$0098`     | `$1285` | `32 00`       | Line number     | 50                  |
| `$009A`     | `$1287` | `B0`          | Keyword         | `GOSUB`             |
| `$009B`     | `$1288` | `8F 16 E8 03` | Line target     | Line 1000 → `$168F` |
| `$009F`     | `$128C` | `00`          | Line terminator | `$00`               |

### Line 60

| File offset | Address | Bytes         | Field           | Value               |
| ----------- | ------- | ------------- | --------------- | ------------------- |
| `$00A0`     | `$128D` | `97 12`       | Next line       | `$1297`             |
| `$00A2`     | `$128F` | `3C 00`       | Line number     | 60                  |
| `$00A4`     | `$1291` | `B0`          | Keyword         | `GOSUB`             |
| `$00A5`     | `$1292` | `2B 17 4C 04` | Line target     | Line 1100 → `$172B` |
| `$00A9`     | `$1296` | `00`          | Line terminator | `$00`               |

### Line 100

| File offset | Address | Bytes   | Field               | Value                   |
| ----------- | ------- | ------- | ------------------- | ----------------------- |
| `$00AA`     | `$1297` | `AC 12` | Next line           | `$12AC`                 |
| `$00AC`     | `$1299` | `64 00` | Line number         | 100                     |
| `$00AE`     | `$129B` | `BA`    | Keyword             | `PRINT`                 |
| `$00AF`     | `$129C` | `F3 01` | Variable reference  | STR array slot 1 (`F$`) |
| `$00B1`     | `$129E` | `28`    | Character           | `"("`                   |
| `$00B2`     | `$129F` | `EB 0F` | 8-bit integer       | 15                      |
| `$00B4`     | `$12A1` | `29`    | Character           | `")"`                   |
| `$00B5`     | `$12A2` | `F3 00` | Variable reference  | STR array slot 0 (`B$`) |
| `$00B7`     | `$12A4` | `28`    | Character           | `"("`                   |
| `$00B8`     | `$12A5` | `EB 00` | 8-bit integer       | 0                       |
| `$00BA`     | `$12A7` | `29`    | Character           | `")"`                   |
| `$00BB`     | `$12A8` | `3B`    | Character           | `";"`                   |
| `$00BC`     | `$12A9` | `3A`    | Statement separator | `:`                     |
| `$00BD`     | `$12AA` | `97`    | Keyword             | `HOME`                  |
| `$00BE`     | `$12AB` | `00`    | Line terminator     | `$00`                   |

### Line 110

| File offset | Address | Bytes                                                                                                                                                         | Field               | Value                                                            |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------- | ---------------------------------------------------------------- |
| `$00BF`     | `$12AC` | `03 13`                                                                                                                                                       | Next line           | `$1303`                                                          |
| `$00C1`     | `$12AE` | `6E 00`                                                                                                                                                       | Line number         | 110                                                              |
| `$00C3`     | `$12B0` | `BA`                                                                                                                                                          | Keyword             | `PRINT`                                                          |
| `$00C4`     | `$12B1` | `F3 01`                                                                                                                                                       | Variable reference  | STR array slot 1 (`F$`)                                          |
| `$00C6`     | `$12B3` | `28`                                                                                                                                                          | Character           | `"("`                                                            |
| `$00C7`     | `$12B4` | `EB 0F`                                                                                                                                                       | 8-bit integer       | 15                                                               |
| `$00C9`     | `$12B6` | `29`                                                                                                                                                          | Character           | `")"`                                                            |
| `$00CA`     | `$12B7` | `F3 00`                                                                                                                                                       | Variable reference  | STR array slot 0 (`B$`)                                          |
| `$00CC`     | `$12B9` | `28`                                                                                                                                                          | Character           | `"("`                                                            |
| `$00CD`     | `$12BA` | `EB 02`                                                                                                                                                       | 8-bit integer       | 2                                                                |
| `$00CF`     | `$12BC` | `29`                                                                                                                                                          | Character           | `")"`                                                            |
| `$00D0`     | `$12BD` | `3B`                                                                                                                                                          | Character           | `";"`                                                            |
| `$00D1`     | `$12BE` | `3A`                                                                                                                                                          | Statement separator | `:`                                                              |
| `$00D2`     | `$12BF` | `F0 00`                                                                                                                                                       | Variable reference  | STR slot 0 (`T$`)                                                |
| `$00D4`     | `$12C1` | `D0`                                                                                                                                                          | Keyword             | `=`                                                              |
| `$00D5`     | `$12C2` | `F5 32 20 56 69 64 65 6F 20 63 61 72 64 3A 20 74 68 65 20 2F 2F 65 27 73 20 74 65 78 74 20 69 6E 20 63 6F 6C 6F 75 72 73 2C 20 38 30 20 63 6F 6C 75 6D 6E 73` | String literal      | 50 bytes, `" Video card: the //e's text in colours, 80 columns"` |
| `$0109`     | `$12F6` | `3A`                                                                                                                                                          | Statement separator | `:`                                                              |
| `$010A`     | `$12F7` | `EF 03`                                                                                                                                                       | Variable reference  | INT slot 3 (`W%`)                                                |
| `$010C`     | `$12F9` | `D0`                                                                                                                                                          | Keyword             | `=`                                                              |
| `$010D`     | `$12FA` | `EB 50`                                                                                                                                                       | 8-bit integer       | 80                                                               |
| `$010F`     | `$12FC` | `3A`                                                                                                                                                          | Statement separator | `:`                                                              |
| `$0110`     | `$12FD` | `B0`                                                                                                                                                          | Keyword             | `GOSUB`                                                          |
| `$0111`     | `$12FE` | `E3 18 B0 04`                                                                                                                                                 | Line target         | Line 1200 → `$18E3`                                              |
| `$0115`     | `$1302` | `00`                                                                                                                                                          | Line terminator     | `$00`                                                            |

### Line 120

| File offset | Address | Bytes   | Field              | Value                   |
| ----------- | ------- | ------- | ------------------ | ----------------------- |
| `$0116`     | `$1303` | `0F 13` | Next line          | `$130F`                 |
| `$0118`     | `$1305` | `78 00` | Line number        | 120                     |
| `$011A`     | `$1307` | `BA`    | Keyword            | `PRINT`                 |
| `$011B`     | `$1308` | `F3 00` | Variable reference | STR array slot 0 (`B$`) |
| `$011D`     | `$130A` | `28`    | Character          | `"("`                   |
| `$011E`     | `$130B` | `EB 00` | 8-bit integer      | 0                       |
| `$0120`     | `$130D` | `29`    | Character          | `")"`                   |
| `$0121`     | `$130E` | `00`    | Line terminator    | `$00`                   |

### Line 130

| File offset | Address | Bytes         | Field               | Value               |
| ----------- | ------- | ------------- | ------------------- | ------------------- |
| `$0122`     | `$130F` | `3D 13`       | Next line           | `$133D`             |
| `$0124`     | `$1311` | `82 00`       | Line number         | 130                 |
| `$0126`     | `$1313` | `81`          | Keyword             | `FOR`               |
| `$0127`     | `$1314` | `EF 00`       | Variable reference  | INT slot 0 (`I%`)   |
| `$0129`     | `$1316` | `D0`          | Keyword             | `=`                 |
| `$012A`     | `$1317` | `EB 00`       | 8-bit integer       | 0                   |
| `$012C`     | `$1319` | `C1`          | Keyword             | `TO`                |
| `$012D`     | `$131A` | `EB 03`       | 8-bit integer       | 3                   |
| `$012F`     | `$131C` | `3A`          | Statement separator | `:`                 |
| `$0130`     | `$131D` | `81`          | Keyword             | `FOR`               |
| `$0131`     | `$131E` | `EF 01`       | Variable reference  | INT slot 1 (`J%`)   |
| `$0133`     | `$1320` | `D0`          | Keyword             | `=`                 |
| `$0134`     | `$1321` | `EB 00`       | 8-bit integer       | 0                   |
| `$0136`     | `$1323` | `C1`          | Keyword             | `TO`                |
| `$0137`     | `$1324` | `EB 0C`       | 8-bit integer       | 12                  |
| `$0139`     | `$1326` | `C7`          | Keyword             | `STEP`              |
| `$013A`     | `$1327` | `EB 04`       | 8-bit integer       | 4                   |
| `$013C`     | `$1329` | `3A`          | Statement separator | `:`                 |
| `$013D`     | `$132A` | `EF 02`       | Variable reference  | INT slot 2 (`K%`)   |
| `$013F`     | `$132C` | `D0`          | Keyword             | `=`                 |
| `$0140`     | `$132D` | `EF 00`       | Variable reference  | INT slot 0 (`I%`)   |
| `$0142`     | `$132F` | `C8`          | Keyword             | `+`                 |
| `$0143`     | `$1330` | `EF 01`       | Variable reference  | INT slot 1 (`J%`)   |
| `$0145`     | `$1332` | `3A`          | Statement separator | `:`                 |
| `$0146`     | `$1333` | `B0`          | Keyword             | `GOSUB`             |
| `$0147`     | `$1334` | `0E 19 14 05` | Line target         | Line 1300 → `$190E` |
| `$014B`     | `$1338` | `3A`          | Statement separator | `:`                 |
| `$014C`     | `$1339` | `82`          | Keyword             | `NEXT`              |
| `$014D`     | `$133A` | `3A`          | Statement separator | `:`                 |
| `$014E`     | `$133B` | `82`          | Keyword             | `NEXT`              |
| `$014F`     | `$133C` | `00`          | Line terminator     | `$00`               |

### Line 140

| File offset | Address | Bytes                                                                                                                                                                                                      | Field              | Value                                                                           |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------ | ------------------------------------------------------------------------------- |
| `$0150`     | `$133D` | `92 13`                                                                                                                                                                                                    | Next line          | `$1392`                                                                         |
| `$0152`     | `$133F` | `8C 00`                                                                                                                                                                                                    | Line number        | 140                                                                             |
| `$0154`     | `$1341` | `BA`                                                                                                                                                                                                       | Keyword            | `PRINT`                                                                         |
| `$0155`     | `$1342` | `F3 01`                                                                                                                                                                                                    | Variable reference | STR array slot 1 (`F$`)                                                         |
| `$0157`     | `$1344` | `28`                                                                                                                                                                                                       | Character          | `"("`                                                                           |
| `$0158`     | `$1345` | `EB 0A`                                                                                                                                                                                                    | 8-bit integer      | 10                                                                              |
| `$015A`     | `$1347` | `29`                                                                                                                                                                                                       | Character          | `")"`                                                                           |
| `$015B`     | `$1348` | `F3 00`                                                                                                                                                                                                    | Variable reference | STR array slot 0 (`B$`)                                                         |
| `$015D`     | `$134A` | `28`                                                                                                                                                                                                       | Character          | `"("`                                                                           |
| `$015E`     | `$134B` | `EB 00`                                                                                                                                                                                                    | 8-bit integer      | 0                                                                               |
| `$0160`     | `$134D` | `29`                                                                                                                                                                                                       | Character          | `")"`                                                                           |
| `$0161`     | `$134E` | `F5 41 54 68 65 20 32 35 36 20 70 61 69 72 73 3A 20 74 68 65 20 66 6F 72 65 67 72 6F 75 6E 64 20 61 63 72 6F 73 73 2C 20 74 68 65 20 62 61 63 6B 67 72 6F 75 6E 64 20 64 6F 77 6E 20 28 66 67 2F 62 67 29` | String literal     | 65 bytes, `"The 256 pairs: the foreground across, the background down (fg/bg)"` |
| `$01A4`     | `$1391` | `00`                                                                                                                                                                                                       | Line terminator    | `$00`                                                                           |

### Line 145

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$01A5`     | `$1392` | `97 13` | Next line       | `$1397` |
| `$01A7`     | `$1394` | `91 00` | Line number     | 145     |
| `$01A9`     | `$1396` | `00`    | Line terminator | `$00`   |

### Line 150

| File offset | Address | Bytes      | Field               | Value                   |
| ----------- | ------- | ---------- | ------------------- | ----------------------- |
| `$01AA`     | `$1397` | `E2 13`    | Next line           | `$13E2`                 |
| `$01AC`     | `$1399` | `96 00`    | Line number         | 150                     |
| `$01AE`     | `$139B` | `81`       | Keyword             | `FOR`                   |
| `$01AF`     | `$139C` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$01B1`     | `$139E` | `D0`       | Keyword             | `=`                     |
| `$01B2`     | `$139F` | `EB 00`    | 8-bit integer       | 0                       |
| `$01B4`     | `$13A1` | `C1`       | Keyword             | `TO`                    |
| `$01B5`     | `$13A2` | `EB 0F`    | 8-bit integer       | 15                      |
| `$01B7`     | `$13A4` | `3A`       | Statement separator | `:`                     |
| `$01B8`     | `$13A5` | `F0 02`    | Variable reference  | STR slot 2 (`C$`)       |
| `$01BA`     | `$13A7` | `D0`       | Keyword             | `=`                     |
| `$01BB`     | `$13A8` | `F3 00`    | Variable reference  | STR array slot 0 (`B$`) |
| `$01BD`     | `$13AA` | `28`       | Character           | `"("`                   |
| `$01BE`     | `$13AB` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$01C0`     | `$13AD` | `29`       | Character           | `")"`                   |
| `$01C1`     | `$13AE` | `3A`       | Statement separator | `:`                     |
| `$01C2`     | `$13AF` | `F0 03`    | Variable reference  | STR slot 3 (`S$`)       |
| `$01C4`     | `$13B1` | `D0`       | Keyword             | `=`                     |
| `$01C5`     | `$13B2` | `F5 01 2F` | String literal      | 1 bytes, `"/"`          |
| `$01C8`     | `$13B5` | `C8`       | Keyword             | `+`                     |
| `$01C9`     | `$13B6` | `F3 02`    | Variable reference  | STR array slot 2 (`D$`) |
| `$01CB`     | `$13B8` | `28`       | Character           | `"("`                   |
| `$01CC`     | `$13B9` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$01CE`     | `$13BB` | `29`       | Character           | `")"`                   |
| `$01CF`     | `$13BC` | `C8`       | Keyword             | `+`                     |
| `$01D0`     | `$13BD` | `F5 01 20` | String literal      | 1 bytes, `" "`          |
| `$01D3`     | `$13C0` | `3A`       | Statement separator | `:`                     |
| `$01D4`     | `$13C1` | `81`       | Keyword             | `FOR`                   |
| `$01D5`     | `$13C2` | `EF 01`    | Variable reference  | INT slot 1 (`J%`)       |
| `$01D7`     | `$13C4` | `D0`       | Keyword             | `=`                     |
| `$01D8`     | `$13C5` | `EB 00`    | 8-bit integer       | 0                       |
| `$01DA`     | `$13C7` | `C1`       | Keyword             | `TO`                    |
| `$01DB`     | `$13C8` | `EB 0F`    | 8-bit integer       | 15                      |
| `$01DD`     | `$13CA` | `3A`       | Statement separator | `:`                     |
| `$01DE`     | `$13CB` | `BA`       | Keyword             | `PRINT`                 |
| `$01DF`     | `$13CC` | `F3 01`    | Variable reference  | STR array slot 1 (`F$`) |
| `$01E1`     | `$13CE` | `28`       | Character           | `"("`                   |
| `$01E2`     | `$13CF` | `EF 01`    | Variable reference  | INT slot 1 (`J%`)       |
| `$01E4`     | `$13D1` | `29`       | Character           | `")"`                   |
| `$01E5`     | `$13D2` | `F0 02`    | Variable reference  | STR slot 2 (`C$`)       |
| `$01E7`     | `$13D4` | `F3 03`    | Variable reference  | STR array slot 3 (`E$`) |
| `$01E9`     | `$13D6` | `28`       | Character           | `"("`                   |
| `$01EA`     | `$13D7` | `EF 01`    | Variable reference  | INT slot 1 (`J%`)       |
| `$01EC`     | `$13D9` | `29`       | Character           | `")"`                   |
| `$01ED`     | `$13DA` | `F0 03`    | Variable reference  | STR slot 3 (`S$`)       |
| `$01EF`     | `$13DC` | `3B`       | Character           | `";"`                   |
| `$01F0`     | `$13DD` | `3A`       | Statement separator | `:`                     |
| `$01F1`     | `$13DE` | `82`       | Keyword             | `NEXT`                  |
| `$01F2`     | `$13DF` | `3A`       | Statement separator | `:`                     |
| `$01F3`     | `$13E0` | `82`       | Keyword             | `NEXT`                  |
| `$01F4`     | `$13E1` | `00`       | Line terminator     | `$00`                   |

### Line 155

| File offset | Address | Bytes            | Field               | Value                   |
| ----------- | ------- | ---------------- | ------------------- | ----------------------- |
| `$01F5`     | `$13E2` | `3C 14`          | Next line           | `$143C`                 |
| `$01F7`     | `$13E4` | `9B 00`          | Line number         | 155                     |
| `$01F9`     | `$13E6` | `F0 01`          | Variable reference  | STR slot 1 (`L$`)       |
| `$01FB`     | `$13E8` | `D0`             | Keyword             | `=`                     |
| `$01FC`     | `$13E9` | `F5 00`          | String literal      | 0 bytes, `""`           |
| `$01FE`     | `$13EB` | `3A`             | Statement separator | `:`                     |
| `$01FF`     | `$13EC` | `81`             | Keyword             | `FOR`                   |
| `$0200`     | `$13ED` | `EF 01`          | Variable reference  | INT slot 1 (`J%`)       |
| `$0202`     | `$13EF` | `D0`             | Keyword             | `=`                     |
| `$0203`     | `$13F0` | `EB 00`          | 8-bit integer       | 0                       |
| `$0205`     | `$13F2` | `C1`             | Keyword             | `TO`                    |
| `$0206`     | `$13F3` | `EB 28`          | 8-bit integer       | 40                      |
| `$0208`     | `$13F5` | `3A`             | Statement separator | `:`                     |
| `$0209`     | `$13F6` | `F0 01`          | Variable reference  | STR slot 1 (`L$`)       |
| `$020B`     | `$13F8` | `D0`             | Keyword             | `=`                     |
| `$020C`     | `$13F9` | `F0 01`          | Variable reference  | STR slot 1 (`L$`)       |
| `$020E`     | `$13FB` | `C8`             | Keyword             | `+`                     |
| `$020F`     | `$13FC` | `F3 00`          | Variable reference  | STR array slot 0 (`B$`) |
| `$0211`     | `$13FE` | `28`             | Character           | `"("`                   |
| `$0212`     | `$13FF` | `EF 01`          | Variable reference  | INT slot 1 (`J%`)       |
| `$0214`     | `$1401` | `C9`             | Keyword             | `-`                     |
| `$0215`     | `$1402` | `D3`             | Keyword             | `INT`                   |
| `$0216`     | `$1403` | `28`             | Character           | `"("`                   |
| `$0217`     | `$1404` | `EF 01`          | Variable reference  | INT slot 1 (`J%`)       |
| `$0219`     | `$1406` | `CB`             | Keyword             | `/`                     |
| `$021A`     | `$1407` | `EB 10`          | 8-bit integer       | 16                      |
| `$021C`     | `$1409` | `29`             | Character           | `")"`                   |
| `$021D`     | `$140A` | `CA`             | Keyword             | `*`                     |
| `$021E`     | `$140B` | `EB 10`          | 8-bit integer       | 16                      |
| `$0220`     | `$140D` | `29`             | Character           | `")"`                   |
| `$0221`     | `$140E` | `C8`             | Keyword             | `+`                     |
| `$0222`     | `$140F` | `F5 03 20 20 20` | String literal      | 3 bytes, `"   "`        |
| `$0227`     | `$1414` | `3A`             | Statement separator | `:`                     |
| `$0228`     | `$1415` | `82`             | Keyword             | `NEXT`                  |
| `$0229`     | `$1416` | `3A`             | Statement separator | `:`                     |
| `$022A`     | `$1417` | `81`             | Keyword             | `FOR`                   |
| `$022B`     | `$1418` | `EF 00`          | Variable reference  | INT slot 0 (`I%`)       |
| `$022D`     | `$141A` | `D0`             | Keyword             | `=`                     |
| `$022E`     | `$141B` | `EB 00`          | 8-bit integer       | 0                       |
| `$0230`     | `$141D` | `C1`             | Keyword             | `TO`                    |
| `$0231`     | `$141E` | `EB 0F`          | 8-bit integer       | 15                      |
| `$0233`     | `$1420` | `3A`             | Statement separator | `:`                     |
| `$0234`     | `$1421` | `F3 04`          | Variable reference  | STR array slot 4 (`R$`) |
| `$0236`     | `$1423` | `28`             | Character           | `"("`                   |
| `$0237`     | `$1424` | `EF 00`          | Variable reference  | INT slot 0 (`I%`)       |
| `$0239`     | `$1426` | `29`             | Character           | `")"`                   |
| `$023A`     | `$1427` | `D0`             | Keyword             | `=`                     |
| `$023B`     | `$1428` | `EA`             | Keyword             | `MID$`                  |
| `$023C`     | `$1429` | `28`             | Character           | `"("`                   |
| `$023D`     | `$142A` | `F0 01`          | Variable reference  | STR slot 1 (`L$`)       |
| `$023F`     | `$142C` | `2C`             | Character           | `","`                   |
| `$0240`     | `$142D` | `EF 00`          | Variable reference  | INT slot 0 (`I%`)       |
| `$0242`     | `$142F` | `CA`             | Keyword             | `*`                     |
| `$0243`     | `$1430` | `EB 05`          | 8-bit integer       | 5                       |
| `$0245`     | `$1432` | `C8`             | Keyword             | `+`                     |
| `$0246`     | `$1433` | `EB 01`          | 8-bit integer       | 1                       |
| `$0248`     | `$1435` | `2C`             | Character           | `","`                   |
| `$0249`     | `$1436` | `EB 82`          | 8-bit integer       | 130                     |
| `$024B`     | `$1438` | `29`             | Character           | `")"`                   |
| `$024C`     | `$1439` | `3A`             | Statement separator | `:`                     |
| `$024D`     | `$143A` | `82`             | Keyword             | `NEXT`                  |
| `$024E`     | `$143B` | `00`             | Line terminator     | `$00`                   |

### Line 160

| File offset | Address | Bytes                                                                                                                                          | Field               | Value                                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------------------------- | ------------------- | ----------------------------------------------------------- |
| `$024F`     | `$143C` | `84 14`                                                                                                                                        | Next line           | `$1484`                                                     |
| `$0251`     | `$143E` | `A0 00`                                                                                                                                        | Line number         | 160                                                         |
| `$0253`     | `$1440` | `BA`                                                                                                                                           | Keyword             | `PRINT`                                                     |
| `$0254`     | `$1441` | `F3 01`                                                                                                                                        | Variable reference  | STR array slot 1 (`F$`)                                     |
| `$0256`     | `$1443` | `28`                                                                                                                                           | Character           | `"("`                                                       |
| `$0257`     | `$1444` | `EB 07`                                                                                                                                        | 8-bit integer       | 7                                                           |
| `$0259`     | `$1446` | `29`                                                                                                                                           | Character           | `")"`                                                       |
| `$025A`     | `$1447` | `F3 00`                                                                                                                                        | Variable reference  | STR array slot 0 (`B$`)                                     |
| `$025C`     | `$1449` | `28`                                                                                                                                           | Character           | `"("`                                                       |
| `$025D`     | `$144A` | `EB 00`                                                                                                                                        | 8-bit integer       | 0                                                           |
| `$025F`     | `$144C` | `29`                                                                                                                                           | Character           | `")"`                                                       |
| `$0260`     | `$144D` | `F5 2D 50 72 65 73 73 20 61 20 6B 65 79 3A 20 74 68 65 20 63 6F 6C 6F 75 72 73 20 73 63 72 6F 6C 6C 20 77 69 74 68 20 74 68 65 20 74 65 78 74` | String literal      | 45 bytes, `"Press a key: the colours scroll with the text"` |
| `$028F`     | `$147C` | `3B`                                                                                                                                           | Character           | `";"`                                                       |
| `$0290`     | `$147D` | `3A`                                                                                                                                           | Statement separator | `:`                                                         |
| `$0291`     | `$147E` | `BE`                                                                                                                                           | Keyword             | `GET`                                                       |
| `$0292`     | `$147F` | `F0 05`                                                                                                                                        | Variable reference  | STR slot 5 (`A$`)                                           |
| `$0294`     | `$1481` | `3A`                                                                                                                                           | Statement separator | `:`                                                         |
| `$0295`     | `$1482` | `BA`                                                                                                                                           | Keyword             | `PRINT`                                                     |
| `$0296`     | `$1483` | `00`                                                                                                                                           | Line terminator     | `$00`                                                       |

### Line 170

| File offset | Address | Bytes   | Field               | Value                   |
| ----------- | ------- | ------- | ------------------- | ----------------------- |
| `$0297`     | `$1484` | `AE 14` | Next line           | `$14AE`                 |
| `$0299`     | `$1486` | `AA 00` | Line number         | 170                     |
| `$029B`     | `$1488` | `81`    | Keyword             | `FOR`                   |
| `$029C`     | `$1489` | `EF 00` | Variable reference  | INT slot 0 (`I%`)       |
| `$029E`     | `$148B` | `D0`    | Keyword             | `=`                     |
| `$029F`     | `$148C` | `EB 00` | 8-bit integer       | 0                       |
| `$02A1`     | `$148E` | `C1`    | Keyword             | `TO`                    |
| `$02A2`     | `$148F` | `EB 27` | 8-bit integer       | 39                      |
| `$02A4`     | `$1491` | `3A`    | Statement separator | `:`                     |
| `$02A5`     | `$1492` | `BA`    | Keyword             | `PRINT`                 |
| `$02A6`     | `$1493` | `F3 04` | Variable reference  | STR array slot 4 (`R$`) |
| `$02A8`     | `$1495` | `28`    | Character           | `"("`                   |
| `$02A9`     | `$1496` | `EF 00` | Variable reference  | INT slot 0 (`I%`)       |
| `$02AB`     | `$1498` | `C9`    | Keyword             | `-`                     |
| `$02AC`     | `$1499` | `D3`    | Keyword             | `INT`                   |
| `$02AD`     | `$149A` | `28`    | Character           | `"("`                   |
| `$02AE`     | `$149B` | `EF 00` | Variable reference  | INT slot 0 (`I%`)       |
| `$02B0`     | `$149D` | `CB`    | Keyword             | `/`                     |
| `$02B1`     | `$149E` | `EB 10` | 8-bit integer       | 16                      |
| `$02B3`     | `$14A0` | `29`    | Character           | `")"`                   |
| `$02B4`     | `$14A1` | `CA`    | Keyword             | `*`                     |
| `$02B5`     | `$14A2` | `EB 10` | 8-bit integer       | 16                      |
| `$02B7`     | `$14A4` | `29`    | Character           | `")"`                   |
| `$02B8`     | `$14A5` | `F3 00` | Variable reference  | STR array slot 0 (`B$`) |
| `$02BA`     | `$14A7` | `28`    | Character           | `"("`                   |
| `$02BB`     | `$14A8` | `EB 00` | 8-bit integer       | 0                       |
| `$02BD`     | `$14AA` | `29`    | Character           | `")"`                   |
| `$02BE`     | `$14AB` | `3A`    | Statement separator | `:`                     |
| `$02BF`     | `$14AC` | `82`    | Keyword             | `NEXT`                  |
| `$02C0`     | `$14AD` | `00`    | Line terminator     | `$00`                   |

### Line 180

| File offset | Address | Bytes                                                               | Field              | Value                              |
| ----------- | ------- | ------------------------------------------------------------------- | ------------------ | ---------------------------------- |
| `$02C1`     | `$14AE` | `D0 14`                                                             | Next line          | `$14D0`                            |
| `$02C3`     | `$14B0` | `B4 00`                                                             | Line number        | 180                                |
| `$02C5`     | `$14B2` | `BA`                                                                | Keyword            | `PRINT`                            |
| `$02C6`     | `$14B3` | `F3 01`                                                             | Variable reference | STR array slot 1 (`F$`)            |
| `$02C8`     | `$14B5` | `28`                                                                | Character          | `"("`                              |
| `$02C9`     | `$14B6` | `EB 0A`                                                             | 8-bit integer      | 10                                 |
| `$02CB`     | `$14B8` | `29`                                                                | Character          | `")"`                              |
| `$02CC`     | `$14B9` | `F5 14 41 20 70 65 6E 20 70 65 72 20 63 68 61 72 61 63 74 65 72 3A` | String literal     | 20 bytes, `"A pen per character:"` |
| `$02E2`     | `$14CF` | `00`                                                                | Line terminator    | `$00`                              |

### Line 190

| File offset | Address | Bytes                                                                                                                                                                                          | Field               | Value                                                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------- | --------------------------------------------------------------------------- |
| `$02E3`     | `$14D0` | `4C 15`                                                                                                                                                                                        | Next line           | `$154C`                                                                     |
| `$02E5`     | `$14D2` | `BE 00`                                                                                                                                                                                        | Line number         | 190                                                                         |
| `$02E7`     | `$14D4` | `F0 00`                                                                                                                                                                                        | Variable reference  | STR slot 0 (`T$`)                                                           |
| `$02E9`     | `$14D6` | `D0`                                                                                                                                                                                           | Keyword             | `=`                                                                         |
| `$02EA`     | `$14D7` | `F5 3D 53 69 78 74 65 65 6E 20 70 65 6E 73 2C 20 61 6E 79 20 63 68 61 72 61 63 74 65 72 2C 20 61 6E 79 20 63 65 6C 6C 2C 20 69 6E 20 38 30 20 63 6F 6C 75 6D 6E 73 20 61 73 20 69 6E 20 34 30` | String literal      | 61 bytes, `"Sixteen pens, any character, any cell, in 80 columns as in 40"` |
| `$0329`     | `$1516` | `3A`                                                                                                                                                                                           | Statement separator | `:`                                                                         |
| `$032A`     | `$1517` | `81`                                                                                                                                                                                           | Keyword             | `FOR`                                                                       |
| `$032B`     | `$1518` | `EF 00`                                                                                                                                                                                        | Variable reference  | INT slot 0 (`I%`)                                                           |
| `$032D`     | `$151A` | `D0`                                                                                                                                                                                           | Keyword             | `=`                                                                         |
| `$032E`     | `$151B` | `EB 01`                                                                                                                                                                                        | 8-bit integer       | 1                                                                           |
| `$0330`     | `$151D` | `C1`                                                                                                                                                                                           | Keyword             | `TO`                                                                        |
| `$0331`     | `$151E` | `E3`                                                                                                                                                                                           | Keyword             | `LEN`                                                                       |
| `$0332`     | `$151F` | `28`                                                                                                                                                                                           | Character           | `"("`                                                                       |
| `$0333`     | `$1520` | `F0 00`                                                                                                                                                                                        | Variable reference  | STR slot 0 (`T$`)                                                           |
| `$0335`     | `$1522` | `29`                                                                                                                                                                                           | Character           | `")"`                                                                       |
| `$0336`     | `$1523` | `3A`                                                                                                                                                                                           | Statement separator | `:`                                                                         |
| `$0337`     | `$1524` | `BA`                                                                                                                                                                                           | Keyword             | `PRINT`                                                                     |
| `$0338`     | `$1525` | `F3 01`                                                                                                                                                                                        | Variable reference  | STR array slot 1 (`F$`)                                                     |
| `$033A`     | `$1527` | `28`                                                                                                                                                                                           | Character           | `"("`                                                                       |
| `$033B`     | `$1528` | `F2 00`                                                                                                                                                                                        | Variable reference  | INT array slot 0 (`R%`)                                                     |
| `$033D`     | `$152A` | `28`                                                                                                                                                                                           | Character           | `"("`                                                                       |
| `$033E`     | `$152B` | `EF 00`                                                                                                                                                                                        | Variable reference  | INT slot 0 (`I%`)                                                           |
| `$0340`     | `$152D` | `C9`                                                                                                                                                                                           | Keyword             | `-`                                                                         |
| `$0341`     | `$152E` | `D3`                                                                                                                                                                                           | Keyword             | `INT`                                                                       |
| `$0342`     | `$152F` | `28`                                                                                                                                                                                           | Character           | `"("`                                                                       |
| `$0343`     | `$1530` | `EF 00`                                                                                                                                                                                        | Variable reference  | INT slot 0 (`I%`)                                                           |
| `$0345`     | `$1532` | `CB`                                                                                                                                                                                           | Keyword             | `/`                                                                         |
| `$0346`     | `$1533` | `EB 08`                                                                                                                                                                                        | 8-bit integer       | 8                                                                           |
| `$0348`     | `$1535` | `29`                                                                                                                                                                                           | Character           | `")"`                                                                       |
| `$0349`     | `$1536` | `CA`                                                                                                                                                                                           | Keyword             | `*`                                                                         |
| `$034A`     | `$1537` | `EB 08`                                                                                                                                                                                        | 8-bit integer       | 8                                                                           |
| `$034C`     | `$1539` | `29`                                                                                                                                                                                           | Character           | `")"`                                                                       |
| `$034D`     | `$153A` | `29`                                                                                                                                                                                           | Character           | `")"`                                                                       |
| `$034E`     | `$153B` | `EA`                                                                                                                                                                                           | Keyword             | `MID$`                                                                      |
| `$034F`     | `$153C` | `28`                                                                                                                                                                                           | Character           | `"("`                                                                       |
| `$0350`     | `$153D` | `F0 00`                                                                                                                                                                                        | Variable reference  | STR slot 0 (`T$`)                                                           |
| `$0352`     | `$153F` | `2C`                                                                                                                                                                                           | Character           | `","`                                                                       |
| `$0353`     | `$1540` | `EF 00`                                                                                                                                                                                        | Variable reference  | INT slot 0 (`I%`)                                                           |
| `$0355`     | `$1542` | `2C`                                                                                                                                                                                           | Character           | `","`                                                                       |
| `$0356`     | `$1543` | `EB 01`                                                                                                                                                                                        | 8-bit integer       | 1                                                                           |
| `$0358`     | `$1545` | `29`                                                                                                                                                                                           | Character           | `")"`                                                                       |
| `$0359`     | `$1546` | `3B`                                                                                                                                                                                           | Character           | `";"`                                                                       |
| `$035A`     | `$1547` | `3A`                                                                                                                                                                                           | Statement separator | `:`                                                                         |
| `$035B`     | `$1548` | `82`                                                                                                                                                                                           | Keyword             | `NEXT`                                                                      |
| `$035C`     | `$1549` | `3A`                                                                                                                                                                                           | Statement separator | `:`                                                                         |
| `$035D`     | `$154A` | `BA`                                                                                                                                                                                           | Keyword             | `PRINT`                                                                     |
| `$035E`     | `$154B` | `00`                                                                                                                                                                                           | Line terminator     | `$00`                                                                       |

### Line 200

| File offset | Address | Bytes                                                                                                                                          | Field               | Value                                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------------------------- | ------------------- | ----------------------------------------------------------- |
| `$035F`     | `$154C` | `89 15`                                                                                                                                        | Next line           | `$1589`                                                     |
| `$0361`     | `$154E` | `C8 00`                                                                                                                                        | Line number         | 200                                                         |
| `$0363`     | `$1550` | `BA`                                                                                                                                           | Keyword             | `PRINT`                                                     |
| `$0364`     | `$1551` | `3A`                                                                                                                                           | Statement separator | `:`                                                         |
| `$0365`     | `$1552` | `BA`                                                                                                                                           | Keyword             | `PRINT`                                                     |
| `$0366`     | `$1553` | `F3 01`                                                                                                                                        | Variable reference  | STR array slot 1 (`F$`)                                     |
| `$0368`     | `$1555` | `28`                                                                                                                                           | Character           | `"("`                                                       |
| `$0369`     | `$1556` | `EB 0A`                                                                                                                                        | 8-bit integer       | 10                                                          |
| `$036B`     | `$1558` | `29`                                                                                                                                           | Character           | `")"`                                                       |
| `$036C`     | `$1559` | `F5 2D 41 20 62 61 63 6B 67 72 6F 75 6E 64 20 70 65 72 20 63 65 6C 6C 2C 20 69 6E 76 65 72 73 65 20 73 77 61 70 70 69 6E 67 20 74 68 65 6D 3A` | String literal      | 45 bytes, `"A background per cell, inverse swapping them:"` |
| `$039B`     | `$1588` | `00`                                                                                                                                           | Line terminator     | `$00`                                                       |

### Line 210

| File offset | Address | Bytes                     | Field              | Value                   |
| ----------- | ------- | ------------------------- | ------------------ | ----------------------- |
| `$039C`     | `$1589` | `06 16`                   | Next line          | `$1606`                 |
| `$039E`     | `$158B` | `D2 00`                   | Line number        | 210                     |
| `$03A0`     | `$158D` | `BA`                      | Keyword            | `PRINT`                 |
| `$03A1`     | `$158E` | `F3 01`                   | Variable reference | STR array slot 1 (`F$`) |
| `$03A3`     | `$1590` | `28`                      | Character          | `"("`                   |
| `$03A4`     | `$1591` | `EB 0F`                   | 8-bit integer      | 15                      |
| `$03A6`     | `$1593` | `29`                      | Character          | `")"`                   |
| `$03A7`     | `$1594` | `F3 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$03A9`     | `$1596` | `28`                      | Character          | `"("`                   |
| `$03AA`     | `$1597` | `EB 04`                   | 8-bit integer      | 4                       |
| `$03AC`     | `$1599` | `29`                      | Character          | `")"`                   |
| `$03AD`     | `$159A` | `F5 06 20 50 41 53 53 20` | String literal     | 6 bytes, `" PASS "`     |
| `$03B5`     | `$15A2` | `F3 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$03B7`     | `$15A4` | `28`                      | Character          | `"("`                   |
| `$03B8`     | `$15A5` | `EB 00`                   | 8-bit integer      | 0                       |
| `$03BA`     | `$15A7` | `29`                      | Character          | `")"`                   |
| `$03BB`     | `$15A8` | `F5 01 20`                | String literal     | 1 bytes, `" "`          |
| `$03BE`     | `$15AB` | `F3 01`                   | Variable reference | STR array slot 1 (`F$`) |
| `$03C0`     | `$15AD` | `28`                      | Character          | `"("`                   |
| `$03C1`     | `$15AE` | `EB 00`                   | 8-bit integer      | 0                       |
| `$03C3`     | `$15B0` | `29`                      | Character          | `")"`                   |
| `$03C4`     | `$15B1` | `F3 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$03C6`     | `$15B3` | `28`                      | Character          | `"("`                   |
| `$03C7`     | `$15B4` | `EB 0D`                   | 8-bit integer      | 13                      |
| `$03C9`     | `$15B6` | `29`                      | Character          | `")"`                   |
| `$03CA`     | `$15B7` | `F5 06 20 57 41 52 4E 20` | String literal     | 6 bytes, `" WARN "`     |
| `$03D2`     | `$15BF` | `F3 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$03D4`     | `$15C1` | `28`                      | Character          | `"("`                   |
| `$03D5`     | `$15C2` | `EB 00`                   | 8-bit integer      | 0                       |
| `$03D7`     | `$15C4` | `29`                      | Character          | `")"`                   |
| `$03D8`     | `$15C5` | `F5 01 20`                | String literal     | 1 bytes, `" "`          |
| `$03DB`     | `$15C8` | `F3 01`                   | Variable reference | STR array slot 1 (`F$`) |
| `$03DD`     | `$15CA` | `28`                      | Character          | `"("`                   |
| `$03DE`     | `$15CB` | `EB 0F`                   | 8-bit integer      | 15                      |
| `$03E0`     | `$15CD` | `29`                      | Character          | `")"`                   |
| `$03E1`     | `$15CE` | `F3 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$03E3`     | `$15D0` | `28`                      | Character          | `"("`                   |
| `$03E4`     | `$15D1` | `EB 01`                   | 8-bit integer      | 1                       |
| `$03E6`     | `$15D3` | `29`                      | Character          | `")"`                   |
| `$03E7`     | `$15D4` | `F5 06 20 46 41 49 4C 20` | String literal     | 6 bytes, `" FAIL "`     |
| `$03EF`     | `$15DC` | `F3 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$03F1`     | `$15DE` | `28`                      | Character          | `"("`                   |
| `$03F2`     | `$15DF` | `EB 00`                   | 8-bit integer      | 0                       |
| `$03F4`     | `$15E1` | `29`                      | Character          | `")"`                   |
| `$03F5`     | `$15E2` | `F5 01 20`                | String literal     | 1 bytes, `" "`          |
| `$03F8`     | `$15E5` | `F3 01`                   | Variable reference | STR array slot 1 (`F$`) |
| `$03FA`     | `$15E7` | `28`                      | Character          | `"("`                   |
| `$03FB`     | `$15E8` | `EB 0F`                   | 8-bit integer      | 15                      |
| `$03FD`     | `$15EA` | `29`                      | Character          | `")"`                   |
| `$03FE`     | `$15EB` | `F3 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$0400`     | `$15ED` | `28`                      | Character          | `"("`                   |
| `$0401`     | `$15EE` | `EB 06`                   | 8-bit integer      | 6                       |
| `$0403`     | `$15F0` | `29`                      | Character          | `")"`                   |
| `$0404`     | `$15F1` | `F5 06 20 49 4E 46 4F 20` | String literal     | 6 bytes, `" INFO "`     |
| `$040C`     | `$15F9` | `F3 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$040E`     | `$15FB` | `28`                      | Character          | `"("`                   |
| `$040F`     | `$15FC` | `EB 00`                   | 8-bit integer      | 0                       |
| `$0411`     | `$15FE` | `29`                      | Character          | `")"`                   |
| `$0412`     | `$15FF` | `F5 03 20 20 20`          | String literal     | 3 bytes, `"   "`        |
| `$0417`     | `$1604` | `3B`                      | Character          | `";"`                   |
| `$0418`     | `$1605` | `00`                      | Line terminator    | `$00`                   |

### Line 220

| File offset | Address | Bytes                              | Field               | Value                   |
| ----------- | ------- | ---------------------------------- | ------------------- | ----------------------- |
| `$0419`     | `$1606` | `43 16`                            | Next line           | `$1643`                 |
| `$041B`     | `$1608` | `DC 00`                            | Line number         | 220                     |
| `$041D`     | `$160A` | `BA`                               | Keyword             | `PRINT`                 |
| `$041E`     | `$160B` | `F3 01`                            | Variable reference  | STR array slot 1 (`F$`) |
| `$0420`     | `$160D` | `28`                               | Character           | `"("`                   |
| `$0421`     | `$160E` | `EB 0D`                            | 8-bit integer       | 13                      |
| `$0423`     | `$1610` | `29`                               | Character           | `")"`                   |
| `$0424`     | `$1611` | `F3 00`                            | Variable reference  | STR array slot 0 (`B$`) |
| `$0426`     | `$1613` | `28`                               | Character           | `"("`                   |
| `$0427`     | `$1614` | `EB 02`                            | 8-bit integer       | 2                       |
| `$0429`     | `$1616` | `29`                               | Character           | `")"`                   |
| `$042A`     | `$1617` | `F5 08 20 6E 6F 72 6D 61 6C 20`    | String literal      | 8 bytes, `" normal "`   |
| `$0434`     | `$1621` | `3B`                               | Character           | `";"`                   |
| `$0435`     | `$1622` | `3A`                               | Statement separator | `:`                     |
| `$0436`     | `$1623` | `9E`                               | Keyword             | `INVERSE`               |
| `$0437`     | `$1624` | `3A`                               | Statement separator | `:`                     |
| `$0438`     | `$1625` | `BA`                               | Keyword             | `PRINT`                 |
| `$0439`     | `$1626` | `F5 09 20 69 6E 76 65 72 73 65 20` | String literal      | 9 bytes, `" inverse "`  |
| `$0444`     | `$1631` | `3B`                               | Character           | `";"`                   |
| `$0445`     | `$1632` | `3A`                               | Statement separator | `:`                     |
| `$0446`     | `$1633` | `9D`                               | Keyword             | `NORMAL`                |
| `$0447`     | `$1634` | `3A`                               | Statement separator | `:`                     |
| `$0448`     | `$1635` | `BA`                               | Keyword             | `PRINT`                 |
| `$0449`     | `$1636` | `F3 01`                            | Variable reference  | STR array slot 1 (`F$`) |
| `$044B`     | `$1638` | `28`                               | Character           | `"("`                   |
| `$044C`     | `$1639` | `EB 0F`                            | 8-bit integer       | 15                      |
| `$044E`     | `$163B` | `29`                               | Character           | `")"`                   |
| `$044F`     | `$163C` | `F3 00`                            | Variable reference  | STR array slot 0 (`B$`) |
| `$0451`     | `$163E` | `28`                               | Character           | `"("`                   |
| `$0452`     | `$163F` | `EB 00`                            | 8-bit integer       | 0                       |
| `$0454`     | `$1641` | `29`                               | Character           | `")"`                   |
| `$0455`     | `$1642` | `00`                               | Line terminator     | `$00`                   |

### Line 230

| File offset | Address | Bytes                                                                                                            | Field               | Value                                             |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | ------------------- | ------------------------------------------------- |
| `$0456`     | `$1643` | `89 16`                                                                                                          | Next line           | `$1689`                                           |
| `$0458`     | `$1645` | `E6 00`                                                                                                          | Line number         | 230                                               |
| `$045A`     | `$1647` | `BA`                                                                                                             | Keyword             | `PRINT`                                           |
| `$045B`     | `$1648` | `3A`                                                                                                             | Statement separator | `:`                                               |
| `$045C`     | `$1649` | `BA`                                                                                                             | Keyword             | `PRINT`                                           |
| `$045D`     | `$164A` | `F3 01`                                                                                                          | Variable reference  | STR array slot 1 (`F$`)                           |
| `$045F`     | `$164C` | `28`                                                                                                             | Character           | `"("`                                             |
| `$0460`     | `$164D` | `EB 0C`                                                                                                          | 8-bit integer       | 12                                                |
| `$0462`     | `$164F` | `29`                                                                                                             | Character           | `")"`                                             |
| `$0463`     | `$1650` | `F5 23 54 68 65 20 63 6F 6E 73 6F 6C 65 20 73 74 61 79 73 20 6F 6E 3A 20 50 52 49 4E 54 20 43 48 52 24 28 36 29` | String literal      | 35 bytes, `"The console stays on: PRINT CHR$(6)"` |
| `$0488`     | `$1675` | `E7`                                                                                                             | Keyword             | `CHR$`                                            |
| `$0489`     | `$1676` | `28`                                                                                                             | Character           | `"("`                                             |
| `$048A`     | `$1677` | `EB 22`                                                                                                          | 8-bit integer       | 34                                                |
| `$048C`     | `$1679` | `29`                                                                                                             | Character           | `")"`                                             |
| `$048D`     | `$167A` | `F5 01 44`                                                                                                       | String literal      | 1 bytes, `"D"`                                    |
| `$0490`     | `$167D` | `E7`                                                                                                             | Keyword             | `CHR$`                                            |
| `$0491`     | `$167E` | `28`                                                                                                             | Character           | `"("`                                             |
| `$0492`     | `$167F` | `EB 22`                                                                                                          | 8-bit integer       | 34                                                |
| `$0494`     | `$1681` | `29`                                                                                                             | Character           | `")"`                                             |
| `$0495`     | `$1682` | `F3 01`                                                                                                          | Variable reference  | STR array slot 1 (`F$`)                           |
| `$0497`     | `$1684` | `28`                                                                                                             | Character           | `"("`                                             |
| `$0498`     | `$1685` | `EB 0F`                                                                                                          | 8-bit integer       | 15                                                |
| `$049A`     | `$1687` | `29`                                                                                                             | Character           | `")"`                                             |
| `$049B`     | `$1688` | `00`                                                                                                             | Line terminator     | `$00`                                             |

### Line 240

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$049C`     | `$1689` | `8F 16` | Next line       | `$168F` |
| `$049E`     | `$168B` | `F0 00` | Line number     | 240     |
| `$04A0`     | `$168D` | `80`    | Keyword         | `END`   |
| `$04A1`     | `$168E` | `00`    | Line terminator | `$00`   |

### Line 1000

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$04A2`     | `$168F` | `94 16` | Next line       | `$1694` |
| `$04A4`     | `$1691` | `E8 03` | Line number     | 1000    |
| `$04A6`     | `$1693` | `00`    | Line terminator | `$00`   |

### Line 1010

| File offset | Address | Bytes      | Field               | Value              |
| ----------- | ------- | ---------- | ------------------- | ------------------ |
| `$04A7`     | `$1694` | `E9 16`    | Next line           | `$16E9`            |
| `$04A9`     | `$1696` | `F2 03`    | Line number         | 1010               |
| `$04AB`     | `$1698` | `B9`       | Keyword             | `POKE`             |
| `$04AC`     | `$1699` | `EC 06 C0` | 16-bit integer      | 49158              |
| `$04AF`     | `$169C` | `2C`       | Character           | `","`              |
| `$04B0`     | `$169D` | `EB 00`    | 8-bit integer       | 0                  |
| `$04B2`     | `$169F` | `3A`       | Statement separator | `:`                |
| `$04B3`     | `$16A0` | `EF 04`    | Variable reference  | INT slot 4 (`SL%`) |
| `$04B5`     | `$16A2` | `D0`       | Keyword             | `=`                |
| `$04B6`     | `$16A3` | `EB 00`    | 8-bit integer       | 0                  |
| `$04B8`     | `$16A5` | `3A`       | Statement separator | `:`                |
| `$04B9`     | `$16A6` | `81`       | Keyword             | `FOR`              |
| `$04BA`     | `$16A7` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)  |
| `$04BC`     | `$16A9` | `D0`       | Keyword             | `=`                |
| `$04BD`     | `$16AA` | `EB 01`    | 8-bit integer       | 1                  |
| `$04BF`     | `$16AC` | `C1`       | Keyword             | `TO`               |
| `$04C0`     | `$16AD` | `EB 07`    | 8-bit integer       | 7                  |
| `$04C2`     | `$16AF` | `3A`       | Statement separator | `:`                |
| `$04C3`     | `$16B0` | `EE 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$04C5`     | `$16B2` | `D0`       | Keyword             | `=`                |
| `$04C6`     | `$16B3` | `EC 00 C0` | 16-bit integer      | 49152              |
| `$04C9`     | `$16B6` | `C8`       | Keyword             | `+`                |
| `$04CA`     | `$16B7` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)  |
| `$04CC`     | `$16B9` | `CA`       | Keyword             | `*`                |
| `$04CD`     | `$16BA` | `EC 00 01` | 16-bit integer      | 256                |
| `$04D0`     | `$16BD` | `3A`       | Statement separator | `:`                |
| `$04D1`     | `$16BE` | `AD`       | Keyword             | `IF`               |
| `$04D2`     | `$16BF` | `E2`       | Keyword             | `PEEK`             |
| `$04D3`     | `$16C0` | `28`       | Character           | `"("`              |
| `$04D4`     | `$16C1` | `EE 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$04D6`     | `$16C3` | `C8`       | Keyword             | `+`                |
| `$04D7`     | `$16C4` | `EB F0`    | 8-bit integer       | 240                |
| `$04D9`     | `$16C6` | `29`       | Character           | `")"`              |
| `$04DA`     | `$16C7` | `D0`       | Keyword             | `=`                |
| `$04DB`     | `$16C8` | `EB 56`    | 8-bit integer       | 86                 |
| `$04DD`     | `$16CA` | `CD`       | Keyword             | `AND`              |
| `$04DE`     | `$16CB` | `E2`       | Keyword             | `PEEK`             |
| `$04DF`     | `$16CC` | `28`       | Character           | `"("`              |
| `$04E0`     | `$16CD` | `EE 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$04E2`     | `$16CF` | `C8`       | Keyword             | `+`                |
| `$04E3`     | `$16D0` | `EB F1`    | 8-bit integer       | 241                |
| `$04E5`     | `$16D2` | `29`       | Character           | `")"`              |
| `$04E6`     | `$16D3` | `D0`       | Keyword             | `=`                |
| `$04E7`     | `$16D4` | `EB 43`    | 8-bit integer       | 67                 |
| `$04E9`     | `$16D6` | `CD`       | Keyword             | `AND`              |
| `$04EA`     | `$16D7` | `E2`       | Keyword             | `PEEK`             |
| `$04EB`     | `$16D8` | `28`       | Character           | `"("`              |
| `$04EC`     | `$16D9` | `EE 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$04EE`     | `$16DB` | `C8`       | Keyword             | `+`                |
| `$04EF`     | `$16DC` | `EB F2`    | 8-bit integer       | 242                |
| `$04F1`     | `$16DE` | `29`       | Character           | `")"`              |
| `$04F2`     | `$16DF` | `CF`       | Keyword             | `>`                |
| `$04F3`     | `$16E0` | `EB 03`    | 8-bit integer       | 3                  |
| `$04F5`     | `$16E2` | `C4`       | Keyword             | `THEN`             |
| `$04F6`     | `$16E3` | `EF 04`    | Variable reference  | INT slot 4 (`SL%`) |
| `$04F8`     | `$16E5` | `D0`       | Keyword             | `=`                |
| `$04F9`     | `$16E6` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)  |
| `$04FB`     | `$16E8` | `00`       | Line terminator     | `$00`              |

### Line 1020

| File offset | Address | Bytes   | Field               | Value              |
| ----------- | ------- | ------- | ------------------- | ------------------ |
| `$04FC`     | `$16E9` | `F5 16` | Next line           | `$16F5`            |
| `$04FE`     | `$16EB` | `FC 03` | Line number         | 1020               |
| `$0500`     | `$16ED` | `82`    | Keyword             | `NEXT`             |
| `$0501`     | `$16EE` | `3A`    | Statement separator | `:`                |
| `$0502`     | `$16EF` | `AD`    | Keyword             | `IF`               |
| `$0503`     | `$16F0` | `EF 04` | Variable reference  | INT slot 4 (`SL%`) |
| `$0505`     | `$16F2` | `C4`    | Keyword             | `THEN`             |
| `$0506`     | `$16F3` | `B1`    | Keyword             | `RETURN`           |
| `$0507`     | `$16F4` | `00`    | Line terminator     | `$00`              |

### Line 1030

| File offset | Address | Bytes                                                                                                                                       | Field               | Value                                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------- | ------------------- | ---------------------------------------------------------- |
| `$0508`     | `$16F5` | `2B 17`                                                                                                                                     | Next line           | `$172B`                                                    |
| `$050A`     | `$16F7` | `06 04`                                                                                                                                     | Line number         | 1030                                                       |
| `$050C`     | `$16F9` | `BA`                                                                                                                                        | Keyword             | `PRINT`                                                    |
| `$050D`     | `$16FA` | `F5 2C 4E 4F 20 56 49 44 45 4F 20 43 41 52 44 20 28 56 45 52 53 49 4F 4E 20 34 20 4F 52 20 4C 41 54 45 52 29 20 49 4E 20 41 20 53 4C 4F 54` | String literal      | 44 bytes, `"NO VIDEO CARD (VERSION 4 OR LATER) IN A SLOT"` |
| `$053B`     | `$1728` | `3A`                                                                                                                                        | Statement separator | `:`                                                        |
| `$053C`     | `$1729` | `80`                                                                                                                                        | Keyword             | `END`                                                      |
| `$053D`     | `$172A` | `00`                                                                                                                                        | Line terminator     | `$00`                                                      |

### Line 1100

| File offset | Address | Bytes               | Field               | Value              |
| ----------- | ------- | ------------------- | ------------------- | ------------------ |
| `$053E`     | `$172B` | `4D 17`             | Next line           | `$174D`            |
| `$0540`     | `$172D` | `4C 04`             | Line number         | 1100               |
| `$0542`     | `$172F` | `BA`                | Keyword             | `PRINT`            |
| `$0543`     | `$1730` | `E7`                | Keyword             | `CHR$`             |
| `$0544`     | `$1731` | `28`                | Character           | `"("`              |
| `$0545`     | `$1732` | `EB 04`             | 8-bit integer       | 4                  |
| `$0547`     | `$1734` | `29`                | Character           | `")"`              |
| `$0548`     | `$1735` | `F5 04 50 52 23 33` | String literal      | 4 bytes, `"PR#3"`  |
| `$054E`     | `$173B` | `3A`                | Statement separator | `:`                |
| `$054F`     | `$173C` | `BA`                | Keyword             | `PRINT`            |
| `$0550`     | `$173D` | `3A`                | Statement separator | `:`                |
| `$0551`     | `$173E` | `BA`                | Keyword             | `PRINT`            |
| `$0552`     | `$173F` | `E7`                | Keyword             | `CHR$`             |
| `$0553`     | `$1740` | `28`                | Character           | `"("`              |
| `$0554`     | `$1741` | `EB 04`             | 8-bit integer       | 4                  |
| `$0556`     | `$1743` | `29`                | Character           | `")"`              |
| `$0557`     | `$1744` | `F5 03 50 52 23`    | String literal      | 3 bytes, `"PR#"`   |
| `$055C`     | `$1749` | `EF 04`             | Variable reference  | INT slot 4 (`SL%`) |
| `$055E`     | `$174B` | `3A`                | Statement separator | `:`                |
| `$055F`     | `$174C` | `00`                | Line terminator     | `$00`              |

### Line 1130

| File offset | Address | Bytes                                                   | Field               | Value                          |
| ----------- | ------- | ------------------------------------------------------- | ------------------- | ------------------------------ |
| `$0560`     | `$174D` | `99 17`                                                 | Next line           | `$1799`                        |
| `$0562`     | `$174F` | `6A 04`                                                 | Line number         | 1130                           |
| `$0564`     | `$1751` | `F0 04`                                                 | Variable reference  | STR slot 4 (`H$`)              |
| `$0566`     | `$1753` | `D0`                                                    | Keyword             | `=`                            |
| `$0567`     | `$1754` | `F5 10 30 31 32 33 34 35 36 37 38 39 41 42 43 44 45 46` | String literal      | 16 bytes, `"0123456789ABCDEF"` |
| `$0579`     | `$1766` | `3A`                                                    | Statement separator | `:`                            |
| `$057A`     | `$1767` | `86`                                                    | Keyword             | `DIM`                          |
| `$057B`     | `$1768` | `F3 01`                                                 | Variable reference  | STR array slot 1 (`F$`)        |
| `$057D`     | `$176A` | `28`                                                    | Character           | `"("`                          |
| `$057E`     | `$176B` | `EB 0F`                                                 | 8-bit integer       | 15                             |
| `$0580`     | `$176D` | `29`                                                    | Character           | `")"`                          |
| `$0581`     | `$176E` | `2C`                                                    | Character           | `","`                          |
| `$0582`     | `$176F` | `F3 00`                                                 | Variable reference  | STR array slot 0 (`B$`)        |
| `$0584`     | `$1771` | `28`                                                    | Character           | `"("`                          |
| `$0585`     | `$1772` | `EB 0F`                                                 | 8-bit integer       | 15                             |
| `$0587`     | `$1774` | `29`                                                    | Character           | `")"`                          |
| `$0588`     | `$1775` | `2C`                                                    | Character           | `","`                          |
| `$0589`     | `$1776` | `F3 05`                                                 | Variable reference  | STR array slot 5 (`N$`)        |
| `$058B`     | `$1778` | `28`                                                    | Character           | `"("`                          |
| `$058C`     | `$1779` | `EB 0F`                                                 | 8-bit integer       | 15                             |
| `$058E`     | `$177B` | `29`                                                    | Character           | `")"`                          |
| `$058F`     | `$177C` | `2C`                                                    | Character           | `","`                          |
| `$0590`     | `$177D` | `F2 00`                                                 | Variable reference  | INT array slot 0 (`R%`)        |
| `$0592`     | `$177F` | `28`                                                    | Character           | `"("`                          |
| `$0593`     | `$1780` | `EB 07`                                                 | 8-bit integer       | 7                              |
| `$0595`     | `$1782` | `29`                                                    | Character           | `")"`                          |
| `$0596`     | `$1783` | `2C`                                                    | Character           | `","`                          |
| `$0597`     | `$1784` | `F3 02`                                                 | Variable reference  | STR array slot 2 (`D$`)        |
| `$0599`     | `$1786` | `28`                                                    | Character           | `"("`                          |
| `$059A`     | `$1787` | `EB 0F`                                                 | 8-bit integer       | 15                             |
| `$059C`     | `$1789` | `29`                                                    | Character           | `")"`                          |
| `$059D`     | `$178A` | `2C`                                                    | Character           | `","`                          |
| `$059E`     | `$178B` | `F3 03`                                                 | Variable reference  | STR array slot 3 (`E$`)        |
| `$05A0`     | `$178D` | `28`                                                    | Character           | `"("`                          |
| `$05A1`     | `$178E` | `EB 0F`                                                 | 8-bit integer       | 15                             |
| `$05A3`     | `$1790` | `29`                                                    | Character           | `")"`                          |
| `$05A4`     | `$1791` | `2C`                                                    | Character           | `","`                          |
| `$05A5`     | `$1792` | `F3 04`                                                 | Variable reference  | STR array slot 4 (`R$`)        |
| `$05A7`     | `$1794` | `28`                                                    | Character           | `"("`                          |
| `$05A8`     | `$1795` | `EB 0F`                                                 | 8-bit integer       | 15                             |
| `$05AA`     | `$1797` | `29`                                                    | Character           | `")"`                          |
| `$05AB`     | `$1798` | `00`                                                    | Line terminator     | `$00`                          |

### Line 1140

| File offset | Address | Bytes      | Field               | Value                   |
| ----------- | ------- | ---------- | ------------------- | ----------------------- |
| `$05AC`     | `$1799` | `01 18`    | Next line           | `$1801`                 |
| `$05AE`     | `$179B` | `74 04`    | Line number         | 1140                    |
| `$05B0`     | `$179D` | `81`       | Keyword             | `FOR`                   |
| `$05B1`     | `$179E` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$05B3`     | `$17A0` | `D0`       | Keyword             | `=`                     |
| `$05B4`     | `$17A1` | `EB 00`    | 8-bit integer       | 0                       |
| `$05B6`     | `$17A3` | `C1`       | Keyword             | `TO`                    |
| `$05B7`     | `$17A4` | `EB 0F`    | 8-bit integer       | 15                      |
| `$05B9`     | `$17A6` | `3A`       | Statement separator | `:`                     |
| `$05BA`     | `$17A7` | `F3 02`    | Variable reference  | STR array slot 2 (`D$`) |
| `$05BC`     | `$17A9` | `28`       | Character           | `"("`                   |
| `$05BD`     | `$17AA` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$05BF`     | `$17AC` | `29`       | Character           | `")"`                   |
| `$05C0`     | `$17AD` | `D0`       | Keyword             | `=`                     |
| `$05C1`     | `$17AE` | `EA`       | Keyword             | `MID$`                  |
| `$05C2`     | `$17AF` | `28`       | Character           | `"("`                   |
| `$05C3`     | `$17B0` | `F0 04`    | Variable reference  | STR slot 4 (`H$`)       |
| `$05C5`     | `$17B2` | `2C`       | Character           | `","`                   |
| `$05C6`     | `$17B3` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$05C8`     | `$17B5` | `C8`       | Keyword             | `+`                     |
| `$05C9`     | `$17B6` | `EB 01`    | 8-bit integer       | 1                       |
| `$05CB`     | `$17B8` | `2C`       | Character           | `","`                   |
| `$05CC`     | `$17B9` | `EB 01`    | 8-bit integer       | 1                       |
| `$05CE`     | `$17BB` | `29`       | Character           | `")"`                   |
| `$05CF`     | `$17BC` | `3A`       | Statement separator | `:`                     |
| `$05D0`     | `$17BD` | `F3 03`    | Variable reference  | STR array slot 3 (`E$`) |
| `$05D2`     | `$17BF` | `28`       | Character           | `"("`                   |
| `$05D3`     | `$17C0` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$05D5`     | `$17C2` | `29`       | Character           | `")"`                   |
| `$05D6`     | `$17C3` | `D0`       | Keyword             | `=`                     |
| `$05D7`     | `$17C4` | `F5 01 20` | String literal      | 1 bytes, `" "`          |
| `$05DA`     | `$17C7` | `C8`       | Keyword             | `+`                     |
| `$05DB`     | `$17C8` | `F3 02`    | Variable reference  | STR array slot 2 (`D$`) |
| `$05DD`     | `$17CA` | `28`       | Character           | `"("`                   |
| `$05DE`     | `$17CB` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$05E0`     | `$17CD` | `29`       | Character           | `")"`                   |
| `$05E1`     | `$17CE` | `3A`       | Statement separator | `:`                     |
| `$05E2`     | `$17CF` | `F3 01`    | Variable reference  | STR array slot 1 (`F$`) |
| `$05E4`     | `$17D1` | `28`       | Character           | `"("`                   |
| `$05E5`     | `$17D2` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$05E7`     | `$17D4` | `29`       | Character           | `")"`                   |
| `$05E8`     | `$17D5` | `D0`       | Keyword             | `=`                     |
| `$05E9`     | `$17D6` | `E7`       | Keyword             | `CHR$`                  |
| `$05EA`     | `$17D7` | `28`       | Character           | `"("`                   |
| `$05EB`     | `$17D8` | `EB 06`    | 8-bit integer       | 6                       |
| `$05ED`     | `$17DA` | `29`       | Character           | `")"`                   |
| `$05EE`     | `$17DB` | `C8`       | Keyword             | `+`                     |
| `$05EF`     | `$17DC` | `F3 02`    | Variable reference  | STR array slot 2 (`D$`) |
| `$05F1`     | `$17DE` | `28`       | Character           | `"("`                   |
| `$05F2`     | `$17DF` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$05F4`     | `$17E1` | `29`       | Character           | `")"`                   |
| `$05F5`     | `$17E2` | `3A`       | Statement separator | `:`                     |
| `$05F6`     | `$17E3` | `F3 00`    | Variable reference  | STR array slot 0 (`B$`) |
| `$05F8`     | `$17E5` | `28`       | Character           | `"("`                   |
| `$05F9`     | `$17E6` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$05FB`     | `$17E8` | `29`       | Character           | `")"`                   |
| `$05FC`     | `$17E9` | `D0`       | Keyword             | `=`                     |
| `$05FD`     | `$17EA` | `E7`       | Keyword             | `CHR$`                  |
| `$05FE`     | `$17EB` | `28`       | Character           | `"("`                   |
| `$05FF`     | `$17EC` | `EB 02`    | 8-bit integer       | 2                       |
| `$0601`     | `$17EE` | `29`       | Character           | `")"`                   |
| `$0602`     | `$17EF` | `C8`       | Keyword             | `+`                     |
| `$0603`     | `$17F0` | `F3 02`    | Variable reference  | STR array slot 2 (`D$`) |
| `$0605`     | `$17F2` | `28`       | Character           | `"("`                   |
| `$0606`     | `$17F3` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$0608`     | `$17F5` | `29`       | Character           | `")"`                   |
| `$0609`     | `$17F6` | `3A`       | Statement separator | `:`                     |
| `$060A`     | `$17F7` | `87`       | Keyword             | `READ`                  |
| `$060B`     | `$17F8` | `F3 05`    | Variable reference  | STR array slot 5 (`N$`) |
| `$060D`     | `$17FA` | `28`       | Character           | `"("`                   |
| `$060E`     | `$17FB` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$0610`     | `$17FD` | `29`       | Character           | `")"`                   |
| `$0611`     | `$17FE` | `3A`       | Statement separator | `:`                     |
| `$0612`     | `$17FF` | `82`       | Keyword             | `NEXT`                  |
| `$0613`     | `$1800` | `00`       | Line terminator     | `$00`                   |

### Line 1150

| File offset | Address | Bytes   | Field               | Value                   |
| ----------- | ------- | ------- | ------------------- | ----------------------- |
| `$0614`     | `$1801` | `1B 18` | Next line           | `$181B`                 |
| `$0616`     | `$1803` | `7E 04` | Line number         | 1150                    |
| `$0618`     | `$1805` | `81`    | Keyword             | `FOR`                   |
| `$0619`     | `$1806` | `EF 00` | Variable reference  | INT slot 0 (`I%`)       |
| `$061B`     | `$1808` | `D0`    | Keyword             | `=`                     |
| `$061C`     | `$1809` | `EB 00` | 8-bit integer       | 0                       |
| `$061E`     | `$180B` | `C1`    | Keyword             | `TO`                    |
| `$061F`     | `$180C` | `EB 07` | 8-bit integer       | 7                       |
| `$0621`     | `$180E` | `3A`    | Statement separator | `:`                     |
| `$0622`     | `$180F` | `87`    | Keyword             | `READ`                  |
| `$0623`     | `$1810` | `F2 00` | Variable reference  | INT array slot 0 (`R%`) |
| `$0625`     | `$1812` | `28`    | Character           | `"("`                   |
| `$0626`     | `$1813` | `EF 00` | Variable reference  | INT slot 0 (`I%`)       |
| `$0628`     | `$1815` | `29`    | Character           | `")"`                   |
| `$0629`     | `$1816` | `3A`    | Statement separator | `:`                     |
| `$062A`     | `$1817` | `82`    | Keyword             | `NEXT`                  |
| `$062B`     | `$1818` | `3A`    | Statement separator | `:`                     |
| `$062C`     | `$1819` | `B1`    | Keyword             | `RETURN`                |
| `$062D`     | `$181A` | `00`    | Line terminator     | `$00`                   |

### Line 1160

| File offset | Address | Bytes                                    | Field           | Value           |
| ----------- | ------- | ---------------------------------------- | --------------- | --------------- |
| `$062E`     | `$181B` | `78 18`                                  | Next line       | `$1878`         |
| `$0630`     | `$181D` | `88 04`                                  | Line number     | 1160            |
| `$0632`     | `$181F` | `83 77 18`                               | DATA            | Ends at `$1877` |
| `$0635`     | `$1822` | `02 05 42 4C 41 43 4B`                   | DATA item       | `"BLACK"`       |
| `$063C`     | `$1829` | `02 08 44 45 45 50 20 52 45 44`          | DATA item       | `"DEEP RED"`    |
| `$0646`     | `$1833` | `02 09 44 41 52 4B 20 42 4C 55 45`       | DATA item       | `"DARK BLUE"`   |
| `$0651`     | `$183E` | `02 06 50 55 52 50 4C 45`                | DATA item       | `"PURPLE"`      |
| `$0659`     | `$1846` | `02 0A 44 41 52 4B 20 47 52 45 45 4E`    | DATA item       | `"DARK GREEN"`  |
| `$0665`     | `$1852` | `02 09 44 41 52 4B 20 47 52 41 59`       | DATA item       | `"DARK GRAY"`   |
| `$0670`     | `$185D` | `02 0B 4D 45 44 49 55 4D 20 42 4C 55 45` | DATA item       | `"MEDIUM BLUE"` |
| `$067D`     | `$186A` | `02 0A 4C 49 47 48 54 20 42 4C 55 45`    | DATA item       | `"LIGHT BLUE"`  |
| `$0689`     | `$1876` | `00`                                     | DATA terminator | `$00`           |
| `$068A`     | `$1877` | `00`                                     | Line terminator | `$00`           |

### Line 1170

| File offset | Address | Bytes                                    | Field           | Value           |
| ----------- | ------- | ---------------------------------------- | --------------- | --------------- |
| `$068B`     | `$1878` | `CA 18`                                  | Next line       | `$18CA`         |
| `$068D`     | `$187A` | `92 04`                                  | Line number     | 1170            |
| `$068F`     | `$187C` | `83 C9 18`                               | DATA            | Ends at `$18C9` |
| `$0692`     | `$187F` | `02 05 42 52 4F 57 4E`                   | DATA item       | `"BROWN"`       |
| `$0699`     | `$1886` | `02 06 4F 52 41 4E 47 45`                | DATA item       | `"ORANGE"`      |
| `$06A1`     | `$188E` | `02 0A 4C 49 47 48 54 20 47 52 41 59`    | DATA item       | `"LIGHT GRAY"`  |
| `$06AD`     | `$189A` | `02 04 50 49 4E 4B`                      | DATA item       | `"PINK"`        |
| `$06B3`     | `$18A0` | `02 0B 4C 49 47 48 54 20 47 52 45 45 4E` | DATA item       | `"LIGHT GREEN"` |
| `$06C0`     | `$18AD` | `02 06 59 45 4C 4C 4F 57`                | DATA item       | `"YELLOW"`      |
| `$06C8`     | `$18B5` | `02 0A 41 51 55 41 4D 41 52 49 4E 45`    | DATA item       | `"AQUAMARINE"`  |
| `$06D4`     | `$18C1` | `02 05 57 48 49 54 45`                   | DATA item       | `"WHITE"`       |
| `$06DB`     | `$18C8` | `00`                                     | DATA terminator | `$00`           |
| `$06DC`     | `$18C9` | `00`                                     | Line terminator | `$00`           |

### Line 1180

| File offset | Address | Bytes      | Field           | Value           |
| ----------- | ------- | ---------- | --------------- | --------------- |
| `$06DD`     | `$18CA` | `E3 18`    | Next line       | `$18E3`         |
| `$06DF`     | `$18CC` | `9C 04`    | Line number     | 1180            |
| `$06E1`     | `$18CE` | `83 E2 18` | DATA            | Ends at `$18E2` |
| `$06E4`     | `$18D1` | `EB 01`    | DATA item       | 1               |
| `$06E6`     | `$18D3` | `EB 09`    | DATA item       | 9               |
| `$06E8`     | `$18D5` | `EB 0D`    | DATA item       | 13              |
| `$06EA`     | `$18D7` | `EB 0C`    | DATA item       | 12              |
| `$06EC`     | `$18D9` | `EB 0E`    | DATA item       | 14              |
| `$06EE`     | `$18DB` | `EB 07`    | DATA item       | 7               |
| `$06F0`     | `$18DD` | `EB 06`    | DATA item       | 6               |
| `$06F2`     | `$18DF` | `EB 03`    | DATA item       | 3               |
| `$06F4`     | `$18E1` | `00`       | DATA terminator | `$00`           |
| `$06F5`     | `$18E2` | `00`       | Line terminator | `$00`           |

### Line 1200

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$06F6`     | `$18E3` | `E8 18` | Next line       | `$18E8` |
| `$06F8`     | `$18E5` | `B0 04` | Line number     | 1200    |
| `$06FA`     | `$18E7` | `00`    | Line terminator | `$00`   |

### Line 1210

| File offset | Address | Bytes   | Field               | Value             |
| ----------- | ------- | ------- | ------------------- | ----------------- |
| `$06FB`     | `$18E8` | `08 19` | Next line           | `$1908`           |
| `$06FD`     | `$18EA` | `BA 04` | Line number         | 1210              |
| `$06FF`     | `$18EC` | `BA`    | Keyword             | `PRINT`           |
| `$0700`     | `$18ED` | `F0 00` | Variable reference  | STR slot 0 (`T$`) |
| `$0702`     | `$18EF` | `3B`    | Character           | `";"`             |
| `$0703`     | `$18F0` | `3A`    | Statement separator | `:`               |
| `$0704`     | `$18F1` | `AD`    | Keyword             | `IF`              |
| `$0705`     | `$18F2` | `E3`    | Keyword             | `LEN`             |
| `$0706`     | `$18F3` | `28`    | Character           | `"("`             |
| `$0707`     | `$18F4` | `F0 00` | Variable reference  | STR slot 0 (`T$`) |
| `$0709`     | `$18F6` | `29`    | Character           | `")"`             |
| `$070A`     | `$18F7` | `D1`    | Keyword             | `<`               |
| `$070B`     | `$18F8` | `EF 03` | Variable reference  | INT slot 3 (`W%`) |
| `$070D`     | `$18FA` | `C4`    | Keyword             | `THEN`            |
| `$070E`     | `$18FB` | `BA`    | Keyword             | `PRINT`           |
| `$070F`     | `$18FC` | `C3`    | Keyword             | `SPC(`            |
| `$0710`     | `$18FD` | `EF 03` | Variable reference  | INT slot 3 (`W%`) |
| `$0712`     | `$18FF` | `C9`    | Keyword             | `-`               |
| `$0713`     | `$1900` | `E3`    | Keyword             | `LEN`             |
| `$0714`     | `$1901` | `28`    | Character           | `"("`             |
| `$0715`     | `$1902` | `F0 00` | Variable reference  | STR slot 0 (`T$`) |
| `$0717`     | `$1904` | `29`    | Character           | `")"`             |
| `$0718`     | `$1905` | `29`    | Character           | `")"`             |
| `$0719`     | `$1906` | `3B`    | Character           | `";"`             |
| `$071A`     | `$1907` | `00`    | Line terminator     | `$00`             |

### Line 1220

| File offset | Address | Bytes   | Field           | Value    |
| ----------- | ------- | ------- | --------------- | -------- |
| `$071B`     | `$1908` | `0E 19` | Next line       | `$190E`  |
| `$071D`     | `$190A` | `C4 04` | Line number     | 1220     |
| `$071F`     | `$190C` | `B1`    | Keyword         | `RETURN` |
| `$0720`     | `$190D` | `00`    | Line terminator | `$00`    |

### Line 1300

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0721`     | `$190E` | `13 19` | Next line       | `$1913` |
| `$0723`     | `$1910` | `14 05` | Line number     | 1300    |
| `$0725`     | `$1912` | `00`    | Line terminator | `$00`   |

### Line 1310

| File offset | Address | Bytes   | Field               | Value             |
| ----------- | ------- | ------- | ------------------- | ----------------- |
| `$0726`     | `$1913` | `30 19` | Next line           | `$1930`           |
| `$0728`     | `$1915` | `1E 05` | Line number         | 1310              |
| `$072A`     | `$1917` | `EF 05` | Variable reference  | INT slot 5 (`C%`) |
| `$072C`     | `$1919` | `D0`    | Keyword             | `=`               |
| `$072D`     | `$191A` | `EB 0F` | 8-bit integer       | 15                |
| `$072F`     | `$191C` | `3A`    | Statement separator | `:`               |
| `$0730`     | `$191D` | `AD`    | Keyword             | `IF`              |
| `$0731`     | `$191E` | `EF 02` | Variable reference  | INT slot 2 (`K%`) |
| `$0733`     | `$1920` | `D0`    | Keyword             | `=`               |
| `$0734`     | `$1921` | `EB 07` | 8-bit integer       | 7                 |
| `$0736`     | `$1923` | `CE`    | Keyword             | `OR`              |
| `$0737`     | `$1924` | `EF 02` | Variable reference  | INT slot 2 (`K%`) |
| `$0739`     | `$1926` | `CF`    | Keyword             | `>`               |
| `$073A`     | `$1927` | `EB 08` | 8-bit integer       | 8                 |
| `$073C`     | `$1929` | `C4`    | Keyword             | `THEN`            |
| `$073D`     | `$192A` | `EF 05` | Variable reference  | INT slot 5 (`C%`) |
| `$073F`     | `$192C` | `D0`    | Keyword             | `=`               |
| `$0740`     | `$192D` | `EB 00` | 8-bit integer       | 0                 |
| `$0742`     | `$192F` | `00`    | Line terminator     | `$00`             |

### Line 1320

| File offset | Address | Bytes      | Field               | Value                   |
| ----------- | ------- | ---------- | ------------------- | ----------------------- |
| `$0743`     | `$1930` | `68 19`    | Next line           | `$1968`                 |
| `$0745`     | `$1932` | `28 05`    | Line number         | 1320                    |
| `$0747`     | `$1934` | `BA`       | Keyword             | `PRINT`                 |
| `$0748`     | `$1935` | `F3 01`    | Variable reference  | STR array slot 1 (`F$`) |
| `$074A`     | `$1937` | `28`       | Character           | `"("`                   |
| `$074B`     | `$1938` | `EF 05`    | Variable reference  | INT slot 5 (`C%`)       |
| `$074D`     | `$193A` | `29`       | Character           | `")"`                   |
| `$074E`     | `$193B` | `F3 00`    | Variable reference  | STR array slot 0 (`B$`) |
| `$0750`     | `$193D` | `28`       | Character           | `"("`                   |
| `$0751`     | `$193E` | `EF 02`    | Variable reference  | INT slot 2 (`K%`)       |
| `$0753`     | `$1940` | `29`       | Character           | `")"`                   |
| `$0754`     | `$1941` | `F3 03`    | Variable reference  | STR array slot 3 (`E$`) |
| `$0756`     | `$1943` | `28`       | Character           | `"("`                   |
| `$0757`     | `$1944` | `EF 02`    | Variable reference  | INT slot 2 (`K%`)       |
| `$0759`     | `$1946` | `29`       | Character           | `")"`                   |
| `$075A`     | `$1947` | `F5 01 20` | String literal      | 1 bytes, `" "`          |
| `$075D`     | `$194A` | `F3 01`    | Variable reference  | STR array slot 1 (`F$`) |
| `$075F`     | `$194C` | `28`       | Character           | `"("`                   |
| `$0760`     | `$194D` | `EF 02`    | Variable reference  | INT slot 2 (`K%`)       |
| `$0762`     | `$194F` | `29`       | Character           | `")"`                   |
| `$0763`     | `$1950` | `F3 00`    | Variable reference  | STR array slot 0 (`B$`) |
| `$0765`     | `$1952` | `28`       | Character           | `"("`                   |
| `$0766`     | `$1953` | `EB 00`    | 8-bit integer       | 0                       |
| `$0768`     | `$1955` | `29`       | Character           | `")"`                   |
| `$0769`     | `$1956` | `3B`       | Character           | `";"`                   |
| `$076A`     | `$1957` | `3A`       | Statement separator | `:`                     |
| `$076B`     | `$1958` | `AD`       | Keyword             | `IF`                    |
| `$076C`     | `$1959` | `EF 02`    | Variable reference  | INT slot 2 (`K%`)       |
| `$076E`     | `$195B` | `D0`       | Keyword             | `=`                     |
| `$076F`     | `$195C` | `EB 00`    | 8-bit integer       | 0                       |
| `$0771`     | `$195E` | `C4`       | Keyword             | `THEN`                  |
| `$0772`     | `$195F` | `BA`       | Keyword             | `PRINT`                 |
| `$0773`     | `$1960` | `F3 00`    | Variable reference  | STR array slot 0 (`B$`) |
| `$0775`     | `$1962` | `28`       | Character           | `"("`                   |
| `$0776`     | `$1963` | `EB 05`    | 8-bit integer       | 5                       |
| `$0778`     | `$1965` | `29`       | Character           | `")"`                   |
| `$0779`     | `$1966` | `3B`       | Character           | `";"`                   |
| `$077A`     | `$1967` | `00`       | Line terminator     | `$00`                   |

### Line 1330

| File offset | Address | Bytes         | Field               | Value                   |
| ----------- | ------- | ------------- | ------------------- | ----------------------- |
| `$077B`     | `$1968` | `00 00`       | Next line           | `$0000` (last line)     |
| `$077D`     | `$196A` | `32 05`       | Line number         | 1330                    |
| `$077F`     | `$196C` | `F0 00`       | Variable reference  | STR slot 0 (`T$`)       |
| `$0781`     | `$196E` | `D0`          | Keyword             | `=`                     |
| `$0782`     | `$196F` | `F5 01 20`    | String literal      | 1 bytes, `" "`          |
| `$0785`     | `$1972` | `C8`          | Keyword             | `+`                     |
| `$0786`     | `$1973` | `F3 05`       | Variable reference  | STR array slot 5 (`N$`) |
| `$0788`     | `$1975` | `28`          | Character           | `"("`                   |
| `$0789`     | `$1976` | `EF 02`       | Variable reference  | INT slot 2 (`K%`)       |
| `$078B`     | `$1978` | `29`          | Character           | `")"`                   |
| `$078C`     | `$1979` | `3A`          | Statement separator | `:`                     |
| `$078D`     | `$197A` | `EF 03`       | Variable reference  | INT slot 3 (`W%`)       |
| `$078F`     | `$197C` | `D0`          | Keyword             | `=`                     |
| `$0790`     | `$197D` | `EB 11`       | 8-bit integer       | 17                      |
| `$0792`     | `$197F` | `3A`          | Statement separator | `:`                     |
| `$0793`     | `$1980` | `B0`          | Keyword             | `GOSUB`                 |
| `$0794`     | `$1981` | `E3 18 B0 04` | Line target         | Line 1200 → `$18E3`     |
| `$0798`     | `$1985` | `3A`          | Statement separator | `:`                     |
| `$0799`     | `$1986` | `B1`          | Keyword             | `RETURN`                |
| `$079A`     | `$1987` | `00`          | Line terminator     | `$00`                   |
