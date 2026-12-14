# Applesoft2 fast-form program

Load address `$1122` · 1794 bytes · 41 lines · 3 DATA statements

## Header

| File offset | Address | Bytes   | Field                      | Value     |
| ----------- | ------- | ------- | -------------------------- | --------- |
| `$0000`     | `$1122` | `A2 03` | Magic / version            | `$A2` / 3 |
| `$0002`     | `$1124` | `8A 11` | First line                 | `$118A`   |
| `$0004`     | `$1126` | `7C 11` | DATA table                 | `$117C`   |
| `$0006`     | `$1128` | `33 11` | Variable declaration table | `$1133`   |
| `$0008`     | `$112A` | `01`    | REAL slots                 | 1         |
| `$0009`     | `$112B` | `06`    | INT slots                  | 6         |
| `$000A`     | `$112C` | `04`    | STR slots                  | 4         |
| `$000B`     | `$112D` | `00`    | REAL array slots           | 0         |
| `$000C`     | `$112E` | `01`    | INT array slots            | 1         |
| `$000D`     | `$112F` | `06`    | STR array slots            | 6         |
| `$000E`     | `$1130` | `00`    | FN slots                   | 0         |
| `$000F`     | `$1131` | `24 18` | Program end (exclusive)    | `$1824`   |

## Variable declarations

| File offset | Address | Bytes         | Field      | Value         |
| ----------- | ------- | ------------- | ---------- | ------------- |
| `$0011`     | `$1133` | `00 42 00 00` | REAL       | `B`, slot 0   |
| `$0015`     | `$1137` | `01 49 00 00` | INT        | `I%`, slot 0  |
| `$0019`     | `$113B` | `01 4B 00 01` | INT        | `K%`, slot 1  |
| `$001D`     | `$113F` | `01 57 00 02` | INT        | `W%`, slot 2  |
| `$0021`     | `$1143` | `01 53 4C 03` | INT        | `SL%`, slot 3 |
| `$0025`     | `$1147` | `01 4A 00 04` | INT        | `J%`, slot 4  |
| `$0029`     | `$114B` | `01 43 00 05` | INT        | `C%`, slot 5  |
| `$002D`     | `$114F` | `02 54 00 00` | STR        | `T$`, slot 0  |
| `$0031`     | `$1153` | `02 4C 00 01` | STR        | `L$`, slot 1  |
| `$0035`     | `$1157` | `02 48 00 02` | STR        | `H$`, slot 2  |
| `$0039`     | `$115B` | `02 41 00 03` | STR        | `A$`, slot 3  |
| `$003D`     | `$115F` | `04 52 00 00` | INT array  | `R%`, slot 0  |
| `$0041`     | `$1163` | `05 42 00 00` | STR array  | `B$`, slot 0  |
| `$0045`     | `$1167` | `05 46 00 01` | STR array  | `F$`, slot 1  |
| `$0049`     | `$116B` | `05 44 00 02` | STR array  | `D$`, slot 2  |
| `$004D`     | `$116F` | `05 52 00 03` | STR array  | `R$`, slot 3  |
| `$0051`     | `$1173` | `05 4E 00 04` | STR array  | `N$`, slot 4  |
| `$0055`     | `$1177` | `05 45 00 05` | STR array  | `E$`, slot 5  |
| `$0059`     | `$117B` | `FF`          | Terminator | `$FF`         |

## DATA table

| File offset | Address | Bytes         | Field        | Value                                                      |
| ----------- | ------- | ------------- | ------------ | ---------------------------------------------------------- |
| `$005A`     | `$117C` | `BE 16 88 04` | DATA pointer | `$16BE` (file offset `$059C`), line 1160, token at `$16BB` |
| `$005E`     | `$1180` | `1B 17 92 04` | DATA pointer | `$171B` (file offset `$05F9`), line 1170, token at `$1718` |
| `$0062`     | `$1184` | `6D 17 9C 04` | DATA pointer | `$176D` (file offset `$064B`), line 1180, token at `$176A` |
| `$0066`     | `$1188` | `00 00`       | Terminator   | `$0000`                                                    |

## Lines

### Line 5

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0068`     | `$118A` | `9C 11` | Next line       | `$119C` |
| `$006A`     | `$118C` | `05 00` | Line number     | 5       |
| `$006C`     | `$118E` | `B8`    | Keyword         | `DEF`   |
| `$006D`     | `$118F` | `D3`    | Keyword         | `INT`   |
| `$006E`     | `$1190` | `43`    | Character       | `"C"`   |
| `$006F`     | `$1191` | `2C`    | Character       | `","`   |
| `$0070`     | `$1192` | `49`    | Character       | `"I"`   |
| `$0071`     | `$1193` | `C9`    | Keyword         | `-`     |
| `$0072`     | `$1194` | `4B`    | Character       | `"K"`   |
| `$0073`     | `$1195` | `2C`    | Character       | `","`   |
| `$0074`     | `$1196` | `52`    | Character       | `"R"`   |
| `$0075`     | `$1197` | `2C`    | Character       | `","`   |
| `$0076`     | `$1198` | `53`    | Character       | `"S"`   |
| `$0077`     | `$1199` | `2C`    | Character       | `","`   |
| `$0078`     | `$119A` | `57`    | Character       | `"W"`   |
| `$0079`     | `$119B` | `00`    | Line terminator | `$00`   |

### Line 10

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$007A`     | `$119C` | `A1 11` | Next line       | `$11A1` |
| `$007C`     | `$119E` | `0A 00` | Line number     | 10      |
| `$007E`     | `$11A0` | `00`    | Line terminator | `$00`   |

### Line 20

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$007F`     | `$11A1` | `A6 11` | Next line       | `$11A6` |
| `$0081`     | `$11A3` | `14 00` | Line number     | 20      |
| `$0083`     | `$11A5` | `00`    | Line terminator | `$00`   |

### Line 30

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0084`     | `$11A6` | `AB 11` | Next line       | `$11AB` |
| `$0086`     | `$11A8` | `1E 00` | Line number     | 30      |
| `$0088`     | `$11AA` | `00`    | Line terminator | `$00`   |

### Line 40

| File offset | Address | Bytes         | Field           | Value               |
| ----------- | ------- | ------------- | --------------- | ------------------- |
| `$0089`     | `$11AB` | `B5 11`       | Next line       | `$11B5`             |
| `$008B`     | `$11AD` | `28 00`       | Line number     | 40                  |
| `$008D`     | `$11AF` | `B0`          | Keyword         | `GOSUB`             |
| `$008E`     | `$11B0` | `3B 15 E8 03` | Line target     | Line 1000 → `$153B` |
| `$0092`     | `$11B4` | `00`          | Line terminator | `$00`               |

### Line 50

| File offset | Address | Bytes      | Field           | Value   |
| ----------- | ------- | ---------- | --------------- | ------- |
| `$0093`     | `$11B5` | `CB 11`    | Next line       | `$11CB` |
| `$0095`     | `$11B7` | `32 00`    | Line number     | 50      |
| `$0097`     | `$11B9` | `AD`       | Keyword         | `IF`    |
| `$0098`     | `$11BA` | `E2`       | Keyword         | `PEEK`  |
| `$0099`     | `$11BB` | `28`       | Character       | `"("`   |
| `$009A`     | `$11BC` | `EC 1F C0` | 16-bit integer  | 49183   |
| `$009D`     | `$11BF` | `29`       | Character       | `")"`   |
| `$009E`     | `$11C0` | `CF`       | Keyword         | `>`     |
| `$009F`     | `$11C1` | `EB 7F`    | 8-bit integer   | 127     |
| `$00A1`     | `$11C3` | `C4`       | Keyword         | `THEN`  |
| `$00A2`     | `$11C4` | `BA`       | Keyword         | `PRINT` |
| `$00A3`     | `$11C5` | `E7`       | Keyword         | `CHR$`  |
| `$00A4`     | `$11C6` | `28`       | Character       | `"("`   |
| `$00A5`     | `$11C7` | `EB 15`    | 8-bit integer   | 21      |
| `$00A7`     | `$11C9` | `29`       | Character       | `")"`   |
| `$00A8`     | `$11CA` | `00`       | Line terminator | `$00`   |

### Line 60

| File offset | Address | Bytes         | Field           | Value               |
| ----------- | ------- | ------------- | --------------- | ------------------- |
| `$00A9`     | `$11CB` | `D5 11`       | Next line       | `$11D5`             |
| `$00AB`     | `$11CD` | `3C 00`       | Line number     | 60                  |
| `$00AD`     | `$11CF` | `B0`          | Keyword         | `GOSUB`             |
| `$00AE`     | `$11D0` | `D7 15 4C 04` | Line target     | Line 1100 → `$15D7` |
| `$00B2`     | `$11D4` | `00`          | Line terminator | `$00`               |

### Line 100

| File offset | Address | Bytes   | Field               | Value                   |
| ----------- | ------- | ------- | ------------------- | ----------------------- |
| `$00B3`     | `$11D5` | `EA 11` | Next line           | `$11EA`                 |
| `$00B5`     | `$11D7` | `64 00` | Line number         | 100                     |
| `$00B7`     | `$11D9` | `BA`    | Keyword             | `PRINT`                 |
| `$00B8`     | `$11DA` | `F3 01` | Variable reference  | STR array slot 1 (`F$`) |
| `$00BA`     | `$11DC` | `28`    | Character           | `"("`                   |
| `$00BB`     | `$11DD` | `EB 0F` | 8-bit integer       | 15                      |
| `$00BD`     | `$11DF` | `29`    | Character           | `")"`                   |
| `$00BE`     | `$11E0` | `F3 00` | Variable reference  | STR array slot 0 (`B$`) |
| `$00C0`     | `$11E2` | `28`    | Character           | `"("`                   |
| `$00C1`     | `$11E3` | `EB 00` | 8-bit integer       | 0                       |
| `$00C3`     | `$11E5` | `29`    | Character           | `")"`                   |
| `$00C4`     | `$11E6` | `3B`    | Character           | `";"`                   |
| `$00C5`     | `$11E7` | `3A`    | Statement separator | `:`                     |
| `$00C6`     | `$11E8` | `97`    | Keyword             | `HOME`                  |
| `$00C7`     | `$11E9` | `00`    | Line terminator     | `$00`                   |

### Line 110

| File offset | Address | Bytes                                                                                                                     | Field               | Value                                                |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | ------------------- | ---------------------------------------------------- |
| `$00C8`     | `$11EA` | `35 12`                                                                                                                   | Next line           | `$1235`                                              |
| `$00CA`     | `$11EC` | `6E 00`                                                                                                                   | Line number         | 110                                                  |
| `$00CC`     | `$11EE` | `BA`                                                                                                                      | Keyword             | `PRINT`                                              |
| `$00CD`     | `$11EF` | `F3 01`                                                                                                                   | Variable reference  | STR array slot 1 (`F$`)                              |
| `$00CF`     | `$11F1` | `28`                                                                                                                      | Character           | `"("`                                                |
| `$00D0`     | `$11F2` | `EB 0F`                                                                                                                   | 8-bit integer       | 15                                                   |
| `$00D2`     | `$11F4` | `29`                                                                                                                      | Character           | `")"`                                                |
| `$00D3`     | `$11F5` | `F3 00`                                                                                                                   | Variable reference  | STR array slot 0 (`B$`)                              |
| `$00D5`     | `$11F7` | `28`                                                                                                                      | Character           | `"("`                                                |
| `$00D6`     | `$11F8` | `EB 02`                                                                                                                   | 8-bit integer       | 2                                                    |
| `$00D8`     | `$11FA` | `29`                                                                                                                      | Character           | `")"`                                                |
| `$00D9`     | `$11FB` | `3B`                                                                                                                      | Character           | `";"`                                                |
| `$00DA`     | `$11FC` | `3A`                                                                                                                      | Statement separator | `:`                                                  |
| `$00DB`     | `$11FD` | `F0 00`                                                                                                                   | Variable reference  | STR slot 0 (`T$`)                                    |
| `$00DD`     | `$11FF` | `D0`                                                                                                                      | Keyword             | `=`                                                  |
| `$00DE`     | `$1200` | `F5 26 20 56 49 44 45 4F 20 43 41 52 44 3A 20 54 48 45 20 2F 2F 45 27 53 20 54 45 58 54 20 49 4E 20 43 4F 4C 4F 55 52 53` | String literal      | 38 bytes, `" VIDEO CARD: THE //E'S TEXT IN COLOURS"` |
| `$0106`     | `$1228` | `3A`                                                                                                                      | Statement separator | `:`                                                  |
| `$0107`     | `$1229` | `EF 02`                                                                                                                   | Variable reference  | INT slot 2 (`W%`)                                    |
| `$0109`     | `$122B` | `D0`                                                                                                                      | Keyword             | `=`                                                  |
| `$010A`     | `$122C` | `EB 28`                                                                                                                   | 8-bit integer       | 40                                                   |
| `$010C`     | `$122E` | `3A`                                                                                                                      | Statement separator | `:`                                                  |
| `$010D`     | `$122F` | `B0`                                                                                                                      | Keyword             | `GOSUB`                                              |
| `$010E`     | `$1230` | `7F 17 B0 04`                                                                                                             | Line target         | Line 1200 → `$177F`                                  |
| `$0112`     | `$1234` | `00`                                                                                                                      | Line terminator     | `$00`                                                |

### Line 120

| File offset | Address | Bytes   | Field              | Value                   |
| ----------- | ------- | ------- | ------------------ | ----------------------- |
| `$0113`     | `$1235` | `41 12` | Next line          | `$1241`                 |
| `$0115`     | `$1237` | `78 00` | Line number        | 120                     |
| `$0117`     | `$1239` | `BA`    | Keyword            | `PRINT`                 |
| `$0118`     | `$123A` | `F3 00` | Variable reference | STR array slot 0 (`B$`) |
| `$011A`     | `$123C` | `28`    | Character          | `"("`                   |
| `$011B`     | `$123D` | `EB 00` | 8-bit integer      | 0                       |
| `$011D`     | `$123F` | `29`    | Character          | `")"`                   |
| `$011E`     | `$1240` | `00`    | Line terminator    | `$00`                   |

### Line 130

| File offset | Address | Bytes         | Field               | Value               |
| ----------- | ------- | ------------- | ------------------- | ------------------- |
| `$011F`     | `$1241` | `6C 12`       | Next line           | `$126C`             |
| `$0121`     | `$1243` | `82 00`       | Line number         | 130                 |
| `$0123`     | `$1245` | `81`          | Keyword             | `FOR`               |
| `$0124`     | `$1246` | `EF 00`       | Variable reference  | INT slot 0 (`I%`)   |
| `$0126`     | `$1248` | `D0`          | Keyword             | `=`                 |
| `$0127`     | `$1249` | `EB 00`       | 8-bit integer       | 0                   |
| `$0129`     | `$124B` | `C1`          | Keyword             | `TO`                |
| `$012A`     | `$124C` | `EB 07`       | 8-bit integer       | 7                   |
| `$012C`     | `$124E` | `3A`          | Statement separator | `:`                 |
| `$012D`     | `$124F` | `EF 01`       | Variable reference  | INT slot 1 (`K%`)   |
| `$012F`     | `$1251` | `D0`          | Keyword             | `=`                 |
| `$0130`     | `$1252` | `EF 00`       | Variable reference  | INT slot 0 (`I%`)   |
| `$0132`     | `$1254` | `3A`          | Statement separator | `:`                 |
| `$0133`     | `$1255` | `B0`          | Keyword             | `GOSUB`             |
| `$0134`     | `$1256` | `AA 17 14 05` | Line target         | Line 1300 → `$17AA` |
| `$0138`     | `$125A` | `3A`          | Statement separator | `:`                 |
| `$0139`     | `$125B` | `EF 01`       | Variable reference  | INT slot 1 (`K%`)   |
| `$013B`     | `$125D` | `D0`          | Keyword             | `=`                 |
| `$013C`     | `$125E` | `EF 00`       | Variable reference  | INT slot 0 (`I%`)   |
| `$013E`     | `$1260` | `C8`          | Keyword             | `+`                 |
| `$013F`     | `$1261` | `EB 08`       | 8-bit integer       | 8                   |
| `$0141`     | `$1263` | `3A`          | Statement separator | `:`                 |
| `$0142`     | `$1264` | `B0`          | Keyword             | `GOSUB`             |
| `$0143`     | `$1265` | `AA 17 14 05` | Line target         | Line 1300 → `$17AA` |
| `$0147`     | `$1269` | `3A`          | Statement separator | `:`                 |
| `$0148`     | `$126A` | `82`          | Keyword             | `NEXT`              |
| `$0149`     | `$126B` | `00`          | Line terminator     | `$00`               |

### Line 140

| File offset | Address | Bytes                                                               | Field               | Value                              |
| ----------- | ------- | ------------------------------------------------------------------- | ------------------- | ---------------------------------- |
| `$014A`     | `$126C` | `96 12`                                                             | Next line           | `$1296`                            |
| `$014C`     | `$126E` | `8C 00`                                                             | Line number         | 140                                |
| `$014E`     | `$1270` | `BA`                                                                | Keyword             | `PRINT`                            |
| `$014F`     | `$1271` | `F3 00`                                                             | Variable reference  | STR array slot 0 (`B$`)            |
| `$0151`     | `$1273` | `28`                                                                | Character           | `"("`                              |
| `$0152`     | `$1274` | `EB 00`                                                             | 8-bit integer       | 0                                  |
| `$0154`     | `$1276` | `29`                                                                | Character           | `")"`                              |
| `$0155`     | `$1277` | `3A`                                                                | Statement separator | `:`                                |
| `$0156`     | `$1278` | `BA`                                                                | Keyword             | `PRINT`                            |
| `$0157`     | `$1279` | `F3 01`                                                             | Variable reference  | STR array slot 1 (`F$`)            |
| `$0159`     | `$127B` | `28`                                                                | Character           | `"("`                              |
| `$015A`     | `$127C` | `EB 0A`                                                             | 8-bit integer       | 10                                 |
| `$015C`     | `$127E` | `29`                                                                | Character           | `")"`                              |
| `$015D`     | `$127F` | `F5 14 41 20 50 45 4E 20 50 45 52 20 43 48 41 52 41 43 54 45 52 3A` | String literal      | 20 bytes, `"A PEN PER CHARACTER:"` |
| `$0173`     | `$1295` | `00`                                                                | Line terminator     | `$00`                              |

### Line 150

| File offset | Address | Bytes                                                                                                                  | Field               | Value                                               |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | ------------------- | --------------------------------------------------- |
| `$0174`     | `$1296` | `FA 12`                                                                                                                | Next line           | `$12FA`                                             |
| `$0176`     | `$1298` | `96 00`                                                                                                                | Line number         | 150                                                 |
| `$0178`     | `$129A` | `F0 00`                                                                                                                | Variable reference  | STR slot 0 (`T$`)                                   |
| `$017A`     | `$129C` | `D0`                                                                                                                   | Keyword             | `=`                                                 |
| `$017B`     | `$129D` | `F5 25 53 49 58 54 45 45 4E 20 50 45 4E 53 2C 20 41 4E 59 20 43 48 41 52 41 43 54 45 52 2C 20 41 4E 59 20 43 45 4C 4C` | String literal      | 37 bytes, `"SIXTEEN PENS, ANY CHARACTER, ANY CELL"` |
| `$01A2`     | `$12C4` | `3A`                                                                                                                   | Statement separator | `:`                                                 |
| `$01A3`     | `$12C5` | `81`                                                                                                                   | Keyword             | `FOR`                                               |
| `$01A4`     | `$12C6` | `EF 00`                                                                                                                | Variable reference  | INT slot 0 (`I%`)                                   |
| `$01A6`     | `$12C8` | `D0`                                                                                                                   | Keyword             | `=`                                                 |
| `$01A7`     | `$12C9` | `EB 01`                                                                                                                | 8-bit integer       | 1                                                   |
| `$01A9`     | `$12CB` | `C1`                                                                                                                   | Keyword             | `TO`                                                |
| `$01AA`     | `$12CC` | `E3`                                                                                                                   | Keyword             | `LEN`                                               |
| `$01AB`     | `$12CD` | `28`                                                                                                                   | Character           | `"("`                                               |
| `$01AC`     | `$12CE` | `F0 00`                                                                                                                | Variable reference  | STR slot 0 (`T$`)                                   |
| `$01AE`     | `$12D0` | `29`                                                                                                                   | Character           | `")"`                                               |
| `$01AF`     | `$12D1` | `3A`                                                                                                                   | Statement separator | `:`                                                 |
| `$01B0`     | `$12D2` | `BA`                                                                                                                   | Keyword             | `PRINT`                                             |
| `$01B1`     | `$12D3` | `F3 01`                                                                                                                | Variable reference  | STR array slot 1 (`F$`)                             |
| `$01B3`     | `$12D5` | `28`                                                                                                                   | Character           | `"("`                                               |
| `$01B4`     | `$12D6` | `F2 00`                                                                                                                | Variable reference  | INT array slot 0 (`R%`)                             |
| `$01B6`     | `$12D8` | `28`                                                                                                                   | Character           | `"("`                                               |
| `$01B7`     | `$12D9` | `EF 00`                                                                                                                | Variable reference  | INT slot 0 (`I%`)                                   |
| `$01B9`     | `$12DB` | `C9`                                                                                                                   | Keyword             | `-`                                                 |
| `$01BA`     | `$12DC` | `D3`                                                                                                                   | Keyword             | `INT`                                               |
| `$01BB`     | `$12DD` | `28`                                                                                                                   | Character           | `"("`                                               |
| `$01BC`     | `$12DE` | `EF 00`                                                                                                                | Variable reference  | INT slot 0 (`I%`)                                   |
| `$01BE`     | `$12E0` | `CB`                                                                                                                   | Keyword             | `/`                                                 |
| `$01BF`     | `$12E1` | `EB 08`                                                                                                                | 8-bit integer       | 8                                                   |
| `$01C1`     | `$12E3` | `29`                                                                                                                   | Character           | `")"`                                               |
| `$01C2`     | `$12E4` | `CA`                                                                                                                   | Keyword             | `*`                                                 |
| `$01C3`     | `$12E5` | `EB 08`                                                                                                                | 8-bit integer       | 8                                                   |
| `$01C5`     | `$12E7` | `29`                                                                                                                   | Character           | `")"`                                               |
| `$01C6`     | `$12E8` | `29`                                                                                                                   | Character           | `")"`                                               |
| `$01C7`     | `$12E9` | `EA`                                                                                                                   | Keyword             | `MID$`                                              |
| `$01C8`     | `$12EA` | `28`                                                                                                                   | Character           | `"("`                                               |
| `$01C9`     | `$12EB` | `F0 00`                                                                                                                | Variable reference  | STR slot 0 (`T$`)                                   |
| `$01CB`     | `$12ED` | `2C`                                                                                                                   | Character           | `","`                                               |
| `$01CC`     | `$12EE` | `EF 00`                                                                                                                | Variable reference  | INT slot 0 (`I%`)                                   |
| `$01CE`     | `$12F0` | `2C`                                                                                                                   | Character           | `","`                                               |
| `$01CF`     | `$12F1` | `EB 01`                                                                                                                | 8-bit integer       | 1                                                   |
| `$01D1`     | `$12F3` | `29`                                                                                                                   | Character           | `")"`                                               |
| `$01D2`     | `$12F4` | `3B`                                                                                                                   | Character           | `";"`                                               |
| `$01D3`     | `$12F5` | `3A`                                                                                                                   | Statement separator | `:`                                                 |
| `$01D4`     | `$12F6` | `82`                                                                                                                   | Keyword             | `NEXT`                                              |
| `$01D5`     | `$12F7` | `3A`                                                                                                                   | Statement separator | `:`                                                 |
| `$01D6`     | `$12F8` | `BA`                                                                                                                   | Keyword             | `PRINT`                                             |
| `$01D7`     | `$12F9` | `00`                                                                                                                   | Line terminator     | `$00`                                               |

### Line 160

| File offset | Address | Bytes                                                                     | Field               | Value                                |
| ----------- | ------- | ------------------------------------------------------------------------- | ------------------- | ------------------------------------ |
| `$01D8`     | `$12FA` | `20 13`                                                                   | Next line           | `$1320`                              |
| `$01DA`     | `$12FC` | `A0 00`                                                                   | Line number         | 160                                  |
| `$01DC`     | `$12FE` | `BA`                                                                      | Keyword             | `PRINT`                              |
| `$01DD`     | `$12FF` | `3A`                                                                      | Statement separator | `:`                                  |
| `$01DE`     | `$1300` | `BA`                                                                      | Keyword             | `PRINT`                              |
| `$01DF`     | `$1301` | `F3 01`                                                                   | Variable reference  | STR array slot 1 (`F$`)              |
| `$01E1`     | `$1303` | `28`                                                                      | Character           | `"("`                                |
| `$01E2`     | `$1304` | `EB 0A`                                                                   | 8-bit integer       | 10                                   |
| `$01E4`     | `$1306` | `29`                                                                      | Character           | `")"`                                |
| `$01E5`     | `$1307` | `F5 16 41 20 42 41 43 4B 47 52 4F 55 4E 44 20 50 45 52 20 43 45 4C 4C 3A` | String literal      | 22 bytes, `"A BACKGROUND PER CELL:"` |
| `$01FD`     | `$131F` | `00`                                                                      | Line terminator     | `$00`                                |

### Line 170

| File offset | Address | Bytes                     | Field              | Value                   |
| ----------- | ------- | ------------------------- | ------------------ | ----------------------- |
| `$01FE`     | `$1320` | `97 13`                   | Next line          | `$1397`                 |
| `$0200`     | `$1322` | `AA 00`                   | Line number        | 170                     |
| `$0202`     | `$1324` | `BA`                      | Keyword            | `PRINT`                 |
| `$0203`     | `$1325` | `F3 01`                   | Variable reference | STR array slot 1 (`F$`) |
| `$0205`     | `$1327` | `28`                      | Character          | `"("`                   |
| `$0206`     | `$1328` | `EB 0F`                   | 8-bit integer      | 15                      |
| `$0208`     | `$132A` | `29`                      | Character          | `")"`                   |
| `$0209`     | `$132B` | `F3 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$020B`     | `$132D` | `28`                      | Character          | `"("`                   |
| `$020C`     | `$132E` | `EB 04`                   | 8-bit integer      | 4                       |
| `$020E`     | `$1330` | `29`                      | Character          | `")"`                   |
| `$020F`     | `$1331` | `F5 06 20 50 41 53 53 20` | String literal     | 6 bytes, `" PASS "`     |
| `$0217`     | `$1339` | `F3 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$0219`     | `$133B` | `28`                      | Character          | `"("`                   |
| `$021A`     | `$133C` | `EB 00`                   | 8-bit integer      | 0                       |
| `$021C`     | `$133E` | `29`                      | Character          | `")"`                   |
| `$021D`     | `$133F` | `F5 01 20`                | String literal     | 1 bytes, `" "`          |
| `$0220`     | `$1342` | `F3 01`                   | Variable reference | STR array slot 1 (`F$`) |
| `$0222`     | `$1344` | `28`                      | Character          | `"("`                   |
| `$0223`     | `$1345` | `EB 00`                   | 8-bit integer      | 0                       |
| `$0225`     | `$1347` | `29`                      | Character          | `")"`                   |
| `$0226`     | `$1348` | `F3 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$0228`     | `$134A` | `28`                      | Character          | `"("`                   |
| `$0229`     | `$134B` | `EB 0D`                   | 8-bit integer      | 13                      |
| `$022B`     | `$134D` | `29`                      | Character          | `")"`                   |
| `$022C`     | `$134E` | `F5 06 20 57 41 52 4E 20` | String literal     | 6 bytes, `" WARN "`     |
| `$0234`     | `$1356` | `F3 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$0236`     | `$1358` | `28`                      | Character          | `"("`                   |
| `$0237`     | `$1359` | `EB 00`                   | 8-bit integer      | 0                       |
| `$0239`     | `$135B` | `29`                      | Character          | `")"`                   |
| `$023A`     | `$135C` | `F5 01 20`                | String literal     | 1 bytes, `" "`          |
| `$023D`     | `$135F` | `F3 01`                   | Variable reference | STR array slot 1 (`F$`) |
| `$023F`     | `$1361` | `28`                      | Character          | `"("`                   |
| `$0240`     | `$1362` | `EB 0F`                   | 8-bit integer      | 15                      |
| `$0242`     | `$1364` | `29`                      | Character          | `")"`                   |
| `$0243`     | `$1365` | `F3 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$0245`     | `$1367` | `28`                      | Character          | `"("`                   |
| `$0246`     | `$1368` | `EB 01`                   | 8-bit integer      | 1                       |
| `$0248`     | `$136A` | `29`                      | Character          | `")"`                   |
| `$0249`     | `$136B` | `F5 06 20 46 41 49 4C 20` | String literal     | 6 bytes, `" FAIL "`     |
| `$0251`     | `$1373` | `F3 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$0253`     | `$1375` | `28`                      | Character          | `"("`                   |
| `$0254`     | `$1376` | `EB 00`                   | 8-bit integer      | 0                       |
| `$0256`     | `$1378` | `29`                      | Character          | `")"`                   |
| `$0257`     | `$1379` | `F5 01 20`                | String literal     | 1 bytes, `" "`          |
| `$025A`     | `$137C` | `F3 01`                   | Variable reference | STR array slot 1 (`F$`) |
| `$025C`     | `$137E` | `28`                      | Character          | `"("`                   |
| `$025D`     | `$137F` | `EB 0F`                   | 8-bit integer      | 15                      |
| `$025F`     | `$1381` | `29`                      | Character          | `")"`                   |
| `$0260`     | `$1382` | `F3 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$0262`     | `$1384` | `28`                      | Character          | `"("`                   |
| `$0263`     | `$1385` | `EB 06`                   | 8-bit integer      | 6                       |
| `$0265`     | `$1387` | `29`                      | Character          | `")"`                   |
| `$0266`     | `$1388` | `F5 06 20 49 4E 46 4F 20` | String literal     | 6 bytes, `" INFO "`     |
| `$026E`     | `$1390` | `F3 00`                   | Variable reference | STR array slot 0 (`B$`) |
| `$0270`     | `$1392` | `28`                      | Character          | `"("`                   |
| `$0271`     | `$1393` | `EB 00`                   | 8-bit integer      | 0                       |
| `$0273`     | `$1395` | `29`                      | Character          | `")"`                   |
| `$0274`     | `$1396` | `00`                      | Line terminator    | `$00`                   |

### Line 180

| File offset | Address | Bytes                                                                                             | Field               | Value                                        |
| ----------- | ------- | ------------------------------------------------------------------------------------------------- | ------------------- | -------------------------------------------- |
| `$0275`     | `$1397` | `C5 13`                                                                                           | Next line           | `$13C5`                                      |
| `$0277`     | `$1399` | `B4 00`                                                                                           | Line number         | 180                                          |
| `$0279`     | `$139B` | `BA`                                                                                              | Keyword             | `PRINT`                                      |
| `$027A`     | `$139C` | `3A`                                                                                              | Statement separator | `:`                                          |
| `$027B`     | `$139D` | `BA`                                                                                              | Keyword             | `PRINT`                                      |
| `$027C`     | `$139E` | `F3 01`                                                                                           | Variable reference  | STR array slot 1 (`F$`)                      |
| `$027E`     | `$13A0` | `28`                                                                                              | Character           | `"("`                                        |
| `$027F`     | `$13A1` | `EB 0A`                                                                                           | 8-bit integer       | 10                                           |
| `$0281`     | `$13A3` | `29`                                                                                              | Character           | `")"`                                        |
| `$0282`     | `$13A4` | `F5 1E 49 4E 56 45 52 53 45 20 53 57 41 50 53 20 54 48 45 4D 2C 20 46 4C 41 53 48 20 54 4F 4F 3A` | String literal      | 30 bytes, `"INVERSE SWAPS THEM, FLASH TOO:"` |
| `$02A2`     | `$13C4` | `00`                                                                                              | Line terminator     | `$00`                                        |

### Line 190

| File offset | Address | Bytes                              | Field               | Value                   |
| ----------- | ------- | ---------------------------------- | ------------------- | ----------------------- |
| `$02A3`     | `$13C5` | `24 14`                            | Next line           | `$1424`                 |
| `$02A5`     | `$13C7` | `BE 00`                            | Line number         | 190                     |
| `$02A7`     | `$13C9` | `BA`                               | Keyword             | `PRINT`                 |
| `$02A8`     | `$13CA` | `F3 01`                            | Variable reference  | STR array slot 1 (`F$`) |
| `$02AA`     | `$13CC` | `28`                               | Character           | `"("`                   |
| `$02AB`     | `$13CD` | `EB 0D`                            | 8-bit integer       | 13                      |
| `$02AD`     | `$13CF` | `29`                               | Character           | `")"`                   |
| `$02AE`     | `$13D0` | `F3 00`                            | Variable reference  | STR array slot 0 (`B$`) |
| `$02B0`     | `$13D2` | `28`                               | Character           | `"("`                   |
| `$02B1`     | `$13D3` | `EB 02`                            | 8-bit integer       | 2                       |
| `$02B3`     | `$13D5` | `29`                               | Character           | `")"`                   |
| `$02B4`     | `$13D6` | `F5 08 20 4E 4F 52 4D 41 4C 20`    | String literal      | 8 bytes, `" NORMAL "`   |
| `$02BE`     | `$13E0` | `3B`                               | Character           | `";"`                   |
| `$02BF`     | `$13E1` | `3A`                               | Statement separator | `:`                     |
| `$02C0`     | `$13E2` | `9E`                               | Keyword             | `INVERSE`               |
| `$02C1`     | `$13E3` | `3A`                               | Statement separator | `:`                     |
| `$02C2`     | `$13E4` | `BA`                               | Keyword             | `PRINT`                 |
| `$02C3`     | `$13E5` | `F5 09 20 49 4E 56 45 52 53 45 20` | String literal      | 9 bytes, `" INVERSE "`  |
| `$02CE`     | `$13F0` | `3B`                               | Character           | `";"`                   |
| `$02CF`     | `$13F1` | `3A`                               | Statement separator | `:`                     |
| `$02D0`     | `$13F2` | `9D`                               | Keyword             | `NORMAL`                |
| `$02D1`     | `$13F3` | `3A`                               | Statement separator | `:`                     |
| `$02D2`     | `$13F4` | `BA`                               | Keyword             | `PRINT`                 |
| `$02D3`     | `$13F5` | `F3 00`                            | Variable reference  | STR array slot 0 (`B$`) |
| `$02D5`     | `$13F7` | `28`                               | Character           | `"("`                   |
| `$02D6`     | `$13F8` | `EB 00`                            | 8-bit integer       | 0                       |
| `$02D8`     | `$13FA` | `29`                               | Character           | `")"`                   |
| `$02D9`     | `$13FB` | `F5 01 20`                         | String literal      | 1 bytes, `" "`          |
| `$02DC`     | `$13FE` | `F3 00`                            | Variable reference  | STR array slot 0 (`B$`) |
| `$02DE`     | `$1400` | `28`                               | Character           | `"("`                   |
| `$02DF`     | `$1401` | `EB 02`                            | 8-bit integer       | 2                       |
| `$02E1`     | `$1403` | `29`                               | Character           | `")"`                   |
| `$02E2`     | `$1404` | `3B`                               | Character           | `";"`                   |
| `$02E3`     | `$1405` | `3A`                               | Statement separator | `:`                     |
| `$02E4`     | `$1406` | `9F`                               | Keyword             | `FLASH`                 |
| `$02E5`     | `$1407` | `3A`                               | Statement separator | `:`                     |
| `$02E6`     | `$1408` | `BA`                               | Keyword             | `PRINT`                 |
| `$02E7`     | `$1409` | `F5 07 20 46 4C 41 53 48 20`       | String literal      | 7 bytes, `" FLASH "`    |
| `$02F0`     | `$1412` | `3B`                               | Character           | `";"`                   |
| `$02F1`     | `$1413` | `3A`                               | Statement separator | `:`                     |
| `$02F2`     | `$1414` | `9D`                               | Keyword             | `NORMAL`                |
| `$02F3`     | `$1415` | `3A`                               | Statement separator | `:`                     |
| `$02F4`     | `$1416` | `BA`                               | Keyword             | `PRINT`                 |
| `$02F5`     | `$1417` | `F3 01`                            | Variable reference  | STR array slot 1 (`F$`) |
| `$02F7`     | `$1419` | `28`                               | Character           | `"("`                   |
| `$02F8`     | `$141A` | `EB 0F`                            | 8-bit integer       | 15                      |
| `$02FA`     | `$141C` | `29`                               | Character           | `")"`                   |
| `$02FB`     | `$141D` | `F3 00`                            | Variable reference  | STR array slot 0 (`B$`) |
| `$02FD`     | `$141F` | `28`                               | Character           | `"("`                   |
| `$02FE`     | `$1420` | `EB 00`                            | 8-bit integer       | 0                       |
| `$0300`     | `$1422` | `29`                               | Character           | `")"`                   |
| `$0301`     | `$1423` | `00`                               | Line terminator     | `$00`                   |

### Line 195

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0302`     | `$1424` | `29 14` | Next line       | `$1429` |
| `$0304`     | `$1426` | `C3 00` | Line number     | 195     |
| `$0306`     | `$1428` | `00`    | Line terminator | `$00`   |

### Line 196

| File offset | Address | Bytes            | Field               | Value                   |
| ----------- | ------- | ---------------- | ------------------- | ----------------------- |
| `$0307`     | `$1429` | `83 14`          | Next line           | `$1483`                 |
| `$0309`     | `$142B` | `C4 00`          | Line number         | 196                     |
| `$030B`     | `$142D` | `F0 01`          | Variable reference  | STR slot 1 (`L$`)       |
| `$030D`     | `$142F` | `D0`             | Keyword             | `=`                     |
| `$030E`     | `$1430` | `F5 00`          | String literal      | 0 bytes, `""`           |
| `$0310`     | `$1432` | `3A`             | Statement separator | `:`                     |
| `$0311`     | `$1433` | `81`             | Keyword             | `FOR`                   |
| `$0312`     | `$1434` | `EF 04`          | Variable reference  | INT slot 4 (`J%`)       |
| `$0314`     | `$1436` | `D0`             | Keyword             | `=`                     |
| `$0315`     | `$1437` | `EB 00`          | 8-bit integer       | 0                       |
| `$0317`     | `$1439` | `C1`             | Keyword             | `TO`                    |
| `$0318`     | `$143A` | `EB 1B`          | 8-bit integer       | 27                      |
| `$031A`     | `$143C` | `3A`             | Statement separator | `:`                     |
| `$031B`     | `$143D` | `F0 01`          | Variable reference  | STR slot 1 (`L$`)       |
| `$031D`     | `$143F` | `D0`             | Keyword             | `=`                     |
| `$031E`     | `$1440` | `F0 01`          | Variable reference  | STR slot 1 (`L$`)       |
| `$0320`     | `$1442` | `C8`             | Keyword             | `+`                     |
| `$0321`     | `$1443` | `F3 00`          | Variable reference  | STR array slot 0 (`B$`) |
| `$0323`     | `$1445` | `28`             | Character           | `"("`                   |
| `$0324`     | `$1446` | `EF 04`          | Variable reference  | INT slot 4 (`J%`)       |
| `$0326`     | `$1448` | `C9`             | Keyword             | `-`                     |
| `$0327`     | `$1449` | `D3`             | Keyword             | `INT`                   |
| `$0328`     | `$144A` | `28`             | Character           | `"("`                   |
| `$0329`     | `$144B` | `EF 04`          | Variable reference  | INT slot 4 (`J%`)       |
| `$032B`     | `$144D` | `CB`             | Keyword             | `/`                     |
| `$032C`     | `$144E` | `EB 10`          | 8-bit integer       | 16                      |
| `$032E`     | `$1450` | `29`             | Character           | `")"`                   |
| `$032F`     | `$1451` | `CA`             | Keyword             | `*`                     |
| `$0330`     | `$1452` | `EB 10`          | 8-bit integer       | 16                      |
| `$0332`     | `$1454` | `29`             | Character           | `")"`                   |
| `$0333`     | `$1455` | `C8`             | Keyword             | `+`                     |
| `$0334`     | `$1456` | `F5 03 20 20 20` | String literal      | 3 bytes, `"   "`        |
| `$0339`     | `$145B` | `3A`             | Statement separator | `:`                     |
| `$033A`     | `$145C` | `82`             | Keyword             | `NEXT`                  |
| `$033B`     | `$145D` | `3A`             | Statement separator | `:`                     |
| `$033C`     | `$145E` | `81`             | Keyword             | `FOR`                   |
| `$033D`     | `$145F` | `EF 00`          | Variable reference  | INT slot 0 (`I%`)       |
| `$033F`     | `$1461` | `D0`             | Keyword             | `=`                     |
| `$0340`     | `$1462` | `EB 00`          | 8-bit integer       | 0                       |
| `$0342`     | `$1464` | `C1`             | Keyword             | `TO`                    |
| `$0343`     | `$1465` | `EB 0F`          | 8-bit integer       | 15                      |
| `$0345`     | `$1467` | `3A`             | Statement separator | `:`                     |
| `$0346`     | `$1468` | `F3 03`          | Variable reference  | STR array slot 3 (`R$`) |
| `$0348`     | `$146A` | `28`             | Character           | `"("`                   |
| `$0349`     | `$146B` | `EF 00`          | Variable reference  | INT slot 0 (`I%`)       |
| `$034B`     | `$146D` | `29`             | Character           | `")"`                   |
| `$034C`     | `$146E` | `D0`             | Keyword             | `=`                     |
| `$034D`     | `$146F` | `EA`             | Keyword             | `MID$`                  |
| `$034E`     | `$1470` | `28`             | Character           | `"("`                   |
| `$034F`     | `$1471` | `F0 01`          | Variable reference  | STR slot 1 (`L$`)       |
| `$0351`     | `$1473` | `2C`             | Character           | `","`                   |
| `$0352`     | `$1474` | `EF 00`          | Variable reference  | INT slot 0 (`I%`)       |
| `$0354`     | `$1476` | `CA`             | Keyword             | `*`                     |
| `$0355`     | `$1477` | `EB 05`          | 8-bit integer       | 5                       |
| `$0357`     | `$1479` | `C8`             | Keyword             | `+`                     |
| `$0358`     | `$147A` | `EB 01`          | 8-bit integer       | 1                       |
| `$035A`     | `$147C` | `2C`             | Character           | `","`                   |
| `$035B`     | `$147D` | `EB 41`          | 8-bit integer       | 65                      |
| `$035D`     | `$147F` | `29`             | Character           | `")"`                   |
| `$035E`     | `$1480` | `3A`             | Statement separator | `:`                     |
| `$035F`     | `$1481` | `82`             | Keyword             | `NEXT`                  |
| `$0360`     | `$1482` | `00`             | Line terminator     | `$00`                   |

### Line 200

| File offset | Address | Bytes                                                                                                                        | Field               | Value                                                 |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | ------------------- | ----------------------------------------------------- |
| `$0361`     | `$1483` | `C1 14`                                                                                                                      | Next line           | `$14C1`                                               |
| `$0363`     | `$1485` | `C8 00`                                                                                                                      | Line number         | 200                                                   |
| `$0365`     | `$1487` | `BA`                                                                                                                         | Keyword             | `PRINT`                                               |
| `$0366`     | `$1488` | `3A`                                                                                                                         | Statement separator | `:`                                                   |
| `$0367`     | `$1489` | `BA`                                                                                                                         | Keyword             | `PRINT`                                               |
| `$0368`     | `$148A` | `F3 01`                                                                                                                      | Variable reference  | STR array slot 1 (`F$`)                               |
| `$036A`     | `$148C` | `28`                                                                                                                         | Character           | `"("`                                                 |
| `$036B`     | `$148D` | `EB 07`                                                                                                                      | 8-bit integer       | 7                                                     |
| `$036D`     | `$148F` | `29`                                                                                                                         | Character           | `")"`                                                 |
| `$036E`     | `$1490` | `F5 27 50 52 45 53 53 20 41 20 4B 45 59 3A 20 54 48 45 20 43 4F 4C 4F 55 52 53 20 53 43 52 4F 4C 4C 20 57 49 54 48 20 49 54` | String literal      | 39 bytes, `"PRESS A KEY: THE COLOURS SCROLL WITH IT"` |
| `$0397`     | `$14B9` | `3B`                                                                                                                         | Character           | `";"`                                                 |
| `$0398`     | `$14BA` | `3A`                                                                                                                         | Statement separator | `:`                                                   |
| `$0399`     | `$14BB` | `BE`                                                                                                                         | Keyword             | `GET`                                                 |
| `$039A`     | `$14BC` | `F0 03`                                                                                                                      | Variable reference  | STR slot 3 (`A$`)                                     |
| `$039C`     | `$14BE` | `3A`                                                                                                                         | Statement separator | `:`                                                   |
| `$039D`     | `$14BF` | `BA`                                                                                                                         | Keyword             | `PRINT`                                               |
| `$039E`     | `$14C0` | `00`                                                                                                                         | Line terminator     | `$00`                                                 |

### Line 210

| File offset | Address | Bytes   | Field               | Value                   |
| ----------- | ------- | ------- | ------------------- | ----------------------- |
| `$039F`     | `$14C1` | `EB 14` | Next line           | `$14EB`                 |
| `$03A1`     | `$14C3` | `D2 00` | Line number         | 210                     |
| `$03A3`     | `$14C5` | `81`    | Keyword             | `FOR`                   |
| `$03A4`     | `$14C6` | `EF 00` | Variable reference  | INT slot 0 (`I%`)       |
| `$03A6`     | `$14C8` | `D0`    | Keyword             | `=`                     |
| `$03A7`     | `$14C9` | `EB 00` | 8-bit integer       | 0                       |
| `$03A9`     | `$14CB` | `C1`    | Keyword             | `TO`                    |
| `$03AA`     | `$14CC` | `EB 27` | 8-bit integer       | 39                      |
| `$03AC`     | `$14CE` | `3A`    | Statement separator | `:`                     |
| `$03AD`     | `$14CF` | `BA`    | Keyword             | `PRINT`                 |
| `$03AE`     | `$14D0` | `F3 03` | Variable reference  | STR array slot 3 (`R$`) |
| `$03B0`     | `$14D2` | `28`    | Character           | `"("`                   |
| `$03B1`     | `$14D3` | `EF 00` | Variable reference  | INT slot 0 (`I%`)       |
| `$03B3`     | `$14D5` | `C9`    | Keyword             | `-`                     |
| `$03B4`     | `$14D6` | `D3`    | Keyword             | `INT`                   |
| `$03B5`     | `$14D7` | `28`    | Character           | `"("`                   |
| `$03B6`     | `$14D8` | `EF 00` | Variable reference  | INT slot 0 (`I%`)       |
| `$03B8`     | `$14DA` | `CB`    | Keyword             | `/`                     |
| `$03B9`     | `$14DB` | `EB 10` | 8-bit integer       | 16                      |
| `$03BB`     | `$14DD` | `29`    | Character           | `")"`                   |
| `$03BC`     | `$14DE` | `CA`    | Keyword             | `*`                     |
| `$03BD`     | `$14DF` | `EB 10` | 8-bit integer       | 16                      |
| `$03BF`     | `$14E1` | `29`    | Character           | `")"`                   |
| `$03C0`     | `$14E2` | `F3 00` | Variable reference  | STR array slot 0 (`B$`) |
| `$03C2`     | `$14E4` | `28`    | Character           | `"("`                   |
| `$03C3`     | `$14E5` | `EB 00` | 8-bit integer       | 0                       |
| `$03C5`     | `$14E7` | `29`    | Character           | `")"`                   |
| `$03C6`     | `$14E8` | `3A`    | Statement separator | `:`                     |
| `$03C7`     | `$14E9` | `82`    | Keyword             | `NEXT`                  |
| `$03C8`     | `$14EA` | `00`    | Line terminator     | `$00`                   |

### Line 220

| File offset | Address | Bytes                                                                                                            | Field              | Value                                             |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | ------------------ | ------------------------------------------------- |
| `$03C9`     | `$14EB` | `35 15`                                                                                                          | Next line          | `$1535`                                           |
| `$03CB`     | `$14ED` | `DC 00`                                                                                                          | Line number        | 220                                               |
| `$03CD`     | `$14EF` | `BA`                                                                                                             | Keyword            | `PRINT`                                           |
| `$03CE`     | `$14F0` | `F3 01`                                                                                                          | Variable reference | STR array slot 1 (`F$`)                           |
| `$03D0`     | `$14F2` | `28`                                                                                                             | Character          | `"("`                                             |
| `$03D1`     | `$14F3` | `EB 0C`                                                                                                          | 8-bit integer      | 12                                                |
| `$03D3`     | `$14F5` | `29`                                                                                                             | Character          | `")"`                                             |
| `$03D4`     | `$14F6` | `F3 00`                                                                                                          | Variable reference | STR array slot 0 (`B$`)                           |
| `$03D6`     | `$14F8` | `28`                                                                                                             | Character          | `"("`                                             |
| `$03D7`     | `$14F9` | `EB 00`                                                                                                          | 8-bit integer      | 0                                                 |
| `$03D9`     | `$14FB` | `29`                                                                                                             | Character          | `")"`                                             |
| `$03DA`     | `$14FC` | `F5 23 54 48 45 20 43 4F 4E 53 4F 4C 45 20 53 54 41 59 53 20 4F 4E 3A 20 50 52 49 4E 54 20 43 48 52 24 28 36 29` | String literal     | 35 bytes, `"THE CONSOLE STAYS ON: PRINT CHR$(6)"` |
| `$03FF`     | `$1521` | `E7`                                                                                                             | Keyword            | `CHR$`                                            |
| `$0400`     | `$1522` | `28`                                                                                                             | Character          | `"("`                                             |
| `$0401`     | `$1523` | `EB 22`                                                                                                          | 8-bit integer      | 34                                                |
| `$0403`     | `$1525` | `29`                                                                                                             | Character          | `")"`                                             |
| `$0404`     | `$1526` | `F5 01 44`                                                                                                       | String literal     | 1 bytes, `"D"`                                    |
| `$0407`     | `$1529` | `E7`                                                                                                             | Keyword            | `CHR$`                                            |
| `$0408`     | `$152A` | `28`                                                                                                             | Character          | `"("`                                             |
| `$0409`     | `$152B` | `EB 22`                                                                                                          | 8-bit integer      | 34                                                |
| `$040B`     | `$152D` | `29`                                                                                                             | Character          | `")"`                                             |
| `$040C`     | `$152E` | `F3 01`                                                                                                          | Variable reference | STR array slot 1 (`F$`)                           |
| `$040E`     | `$1530` | `28`                                                                                                             | Character          | `"("`                                             |
| `$040F`     | `$1531` | `EB 0F`                                                                                                          | 8-bit integer      | 15                                                |
| `$0411`     | `$1533` | `29`                                                                                                             | Character          | `")"`                                             |
| `$0412`     | `$1534` | `00`                                                                                                             | Line terminator    | `$00`                                             |

### Line 230

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0413`     | `$1535` | `3B 15` | Next line       | `$153B` |
| `$0415`     | `$1537` | `E6 00` | Line number     | 230     |
| `$0417`     | `$1539` | `80`    | Keyword         | `END`   |
| `$0418`     | `$153A` | `00`    | Line terminator | `$00`   |

### Line 1000

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0419`     | `$153B` | `40 15` | Next line       | `$1540` |
| `$041B`     | `$153D` | `E8 03` | Line number     | 1000    |
| `$041D`     | `$153F` | `00`    | Line terminator | `$00`   |

### Line 1010

| File offset | Address | Bytes      | Field               | Value              |
| ----------- | ------- | ---------- | ------------------- | ------------------ |
| `$041E`     | `$1540` | `95 15`    | Next line           | `$1595`            |
| `$0420`     | `$1542` | `F2 03`    | Line number         | 1010               |
| `$0422`     | `$1544` | `B9`       | Keyword             | `POKE`             |
| `$0423`     | `$1545` | `EC 06 C0` | 16-bit integer      | 49158              |
| `$0426`     | `$1548` | `2C`       | Character           | `","`              |
| `$0427`     | `$1549` | `EB 00`    | 8-bit integer       | 0                  |
| `$0429`     | `$154B` | `3A`       | Statement separator | `:`                |
| `$042A`     | `$154C` | `EF 03`    | Variable reference  | INT slot 3 (`SL%`) |
| `$042C`     | `$154E` | `D0`       | Keyword             | `=`                |
| `$042D`     | `$154F` | `EB 00`    | 8-bit integer       | 0                  |
| `$042F`     | `$1551` | `3A`       | Statement separator | `:`                |
| `$0430`     | `$1552` | `81`       | Keyword             | `FOR`              |
| `$0431`     | `$1553` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)  |
| `$0433`     | `$1555` | `D0`       | Keyword             | `=`                |
| `$0434`     | `$1556` | `EB 01`    | 8-bit integer       | 1                  |
| `$0436`     | `$1558` | `C1`       | Keyword             | `TO`               |
| `$0437`     | `$1559` | `EB 07`    | 8-bit integer       | 7                  |
| `$0439`     | `$155B` | `3A`       | Statement separator | `:`                |
| `$043A`     | `$155C` | `EE 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$043C`     | `$155E` | `D0`       | Keyword             | `=`                |
| `$043D`     | `$155F` | `EC 00 C0` | 16-bit integer      | 49152              |
| `$0440`     | `$1562` | `C8`       | Keyword             | `+`                |
| `$0441`     | `$1563` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)  |
| `$0443`     | `$1565` | `CA`       | Keyword             | `*`                |
| `$0444`     | `$1566` | `EC 00 01` | 16-bit integer      | 256                |
| `$0447`     | `$1569` | `3A`       | Statement separator | `:`                |
| `$0448`     | `$156A` | `AD`       | Keyword             | `IF`               |
| `$0449`     | `$156B` | `E2`       | Keyword             | `PEEK`             |
| `$044A`     | `$156C` | `28`       | Character           | `"("`              |
| `$044B`     | `$156D` | `EE 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$044D`     | `$156F` | `C8`       | Keyword             | `+`                |
| `$044E`     | `$1570` | `EB F0`    | 8-bit integer       | 240                |
| `$0450`     | `$1572` | `29`       | Character           | `")"`              |
| `$0451`     | `$1573` | `D0`       | Keyword             | `=`                |
| `$0452`     | `$1574` | `EB 56`    | 8-bit integer       | 86                 |
| `$0454`     | `$1576` | `CD`       | Keyword             | `AND`              |
| `$0455`     | `$1577` | `E2`       | Keyword             | `PEEK`             |
| `$0456`     | `$1578` | `28`       | Character           | `"("`              |
| `$0457`     | `$1579` | `EE 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$0459`     | `$157B` | `C8`       | Keyword             | `+`                |
| `$045A`     | `$157C` | `EB F1`    | 8-bit integer       | 241                |
| `$045C`     | `$157E` | `29`       | Character           | `")"`              |
| `$045D`     | `$157F` | `D0`       | Keyword             | `=`                |
| `$045E`     | `$1580` | `EB 43`    | 8-bit integer       | 67                 |
| `$0460`     | `$1582` | `CD`       | Keyword             | `AND`              |
| `$0461`     | `$1583` | `E2`       | Keyword             | `PEEK`             |
| `$0462`     | `$1584` | `28`       | Character           | `"("`              |
| `$0463`     | `$1585` | `EE 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$0465`     | `$1587` | `C8`       | Keyword             | `+`                |
| `$0466`     | `$1588` | `EB F2`    | 8-bit integer       | 242                |
| `$0468`     | `$158A` | `29`       | Character           | `")"`              |
| `$0469`     | `$158B` | `CF`       | Keyword             | `>`                |
| `$046A`     | `$158C` | `EB 03`    | 8-bit integer       | 3                  |
| `$046C`     | `$158E` | `C4`       | Keyword             | `THEN`             |
| `$046D`     | `$158F` | `EF 03`    | Variable reference  | INT slot 3 (`SL%`) |
| `$046F`     | `$1591` | `D0`       | Keyword             | `=`                |
| `$0470`     | `$1592` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)  |
| `$0472`     | `$1594` | `00`       | Line terminator     | `$00`              |

### Line 1020

| File offset | Address | Bytes   | Field               | Value              |
| ----------- | ------- | ------- | ------------------- | ------------------ |
| `$0473`     | `$1595` | `A1 15` | Next line           | `$15A1`            |
| `$0475`     | `$1597` | `FC 03` | Line number         | 1020               |
| `$0477`     | `$1599` | `82`    | Keyword             | `NEXT`             |
| `$0478`     | `$159A` | `3A`    | Statement separator | `:`                |
| `$0479`     | `$159B` | `AD`    | Keyword             | `IF`               |
| `$047A`     | `$159C` | `EF 03` | Variable reference  | INT slot 3 (`SL%`) |
| `$047C`     | `$159E` | `C4`    | Keyword             | `THEN`             |
| `$047D`     | `$159F` | `B1`    | Keyword             | `RETURN`           |
| `$047E`     | `$15A0` | `00`    | Line terminator     | `$00`              |

### Line 1030

| File offset | Address | Bytes                                                                                                                                       | Field               | Value                                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------- | ------------------- | ---------------------------------------------------------- |
| `$047F`     | `$15A1` | `D7 15`                                                                                                                                     | Next line           | `$15D7`                                                    |
| `$0481`     | `$15A3` | `06 04`                                                                                                                                     | Line number         | 1030                                                       |
| `$0483`     | `$15A5` | `BA`                                                                                                                                        | Keyword             | `PRINT`                                                    |
| `$0484`     | `$15A6` | `F5 2C 4E 4F 20 56 49 44 45 4F 20 43 41 52 44 20 28 56 45 52 53 49 4F 4E 20 34 20 4F 52 20 4C 41 54 45 52 29 20 49 4E 20 41 20 53 4C 4F 54` | String literal      | 44 bytes, `"NO VIDEO CARD (VERSION 4 OR LATER) IN A SLOT"` |
| `$04B2`     | `$15D4` | `3A`                                                                                                                                        | Statement separator | `:`                                                        |
| `$04B3`     | `$15D5` | `80`                                                                                                                                        | Keyword             | `END`                                                      |
| `$04B4`     | `$15D6` | `00`                                                                                                                                        | Line terminator     | `$00`                                                      |

### Line 1100

| File offset | Address | Bytes            | Field              | Value              |
| ----------- | ------- | ---------------- | ------------------ | ------------------ |
| `$04B5`     | `$15D7` | `E9 15`          | Next line          | `$15E9`            |
| `$04B7`     | `$15D9` | `4C 04`          | Line number        | 1100               |
| `$04B9`     | `$15DB` | `BA`             | Keyword            | `PRINT`            |
| `$04BA`     | `$15DC` | `E7`             | Keyword            | `CHR$`             |
| `$04BB`     | `$15DD` | `28`             | Character          | `"("`              |
| `$04BC`     | `$15DE` | `EB 04`          | 8-bit integer      | 4                  |
| `$04BE`     | `$15E0` | `29`             | Character          | `")"`              |
| `$04BF`     | `$15E1` | `F5 03 50 52 23` | String literal     | 3 bytes, `"PR#"`   |
| `$04C4`     | `$15E6` | `EF 03`          | Variable reference | INT slot 3 (`SL%`) |
| `$04C6`     | `$15E8` | `00`             | Line terminator    | `$00`              |

### Line 1130

| File offset | Address | Bytes                                                   | Field               | Value                          |
| ----------- | ------- | ------------------------------------------------------- | ------------------- | ------------------------------ |
| `$04C7`     | `$15E9` | `35 16`                                                 | Next line           | `$1635`                        |
| `$04C9`     | `$15EB` | `6A 04`                                                 | Line number         | 1130                           |
| `$04CB`     | `$15ED` | `F0 02`                                                 | Variable reference  | STR slot 2 (`H$`)              |
| `$04CD`     | `$15EF` | `D0`                                                    | Keyword             | `=`                            |
| `$04CE`     | `$15F0` | `F5 10 30 31 32 33 34 35 36 37 38 39 41 42 43 44 45 46` | String literal      | 16 bytes, `"0123456789ABCDEF"` |
| `$04E0`     | `$1602` | `3A`                                                    | Statement separator | `:`                            |
| `$04E1`     | `$1603` | `86`                                                    | Keyword             | `DIM`                          |
| `$04E2`     | `$1604` | `F3 01`                                                 | Variable reference  | STR array slot 1 (`F$`)        |
| `$04E4`     | `$1606` | `28`                                                    | Character           | `"("`                          |
| `$04E5`     | `$1607` | `EB 0F`                                                 | 8-bit integer       | 15                             |
| `$04E7`     | `$1609` | `29`                                                    | Character           | `")"`                          |
| `$04E8`     | `$160A` | `2C`                                                    | Character           | `","`                          |
| `$04E9`     | `$160B` | `F3 00`                                                 | Variable reference  | STR array slot 0 (`B$`)        |
| `$04EB`     | `$160D` | `28`                                                    | Character           | `"("`                          |
| `$04EC`     | `$160E` | `EB 0F`                                                 | 8-bit integer       | 15                             |
| `$04EE`     | `$1610` | `29`                                                    | Character           | `")"`                          |
| `$04EF`     | `$1611` | `2C`                                                    | Character           | `","`                          |
| `$04F0`     | `$1612` | `F3 04`                                                 | Variable reference  | STR array slot 4 (`N$`)        |
| `$04F2`     | `$1614` | `28`                                                    | Character           | `"("`                          |
| `$04F3`     | `$1615` | `EB 0F`                                                 | 8-bit integer       | 15                             |
| `$04F5`     | `$1617` | `29`                                                    | Character           | `")"`                          |
| `$04F6`     | `$1618` | `2C`                                                    | Character           | `","`                          |
| `$04F7`     | `$1619` | `F2 00`                                                 | Variable reference  | INT array slot 0 (`R%`)        |
| `$04F9`     | `$161B` | `28`                                                    | Character           | `"("`                          |
| `$04FA`     | `$161C` | `EB 07`                                                 | 8-bit integer       | 7                              |
| `$04FC`     | `$161E` | `29`                                                    | Character           | `")"`                          |
| `$04FD`     | `$161F` | `2C`                                                    | Character           | `","`                          |
| `$04FE`     | `$1620` | `F3 02`                                                 | Variable reference  | STR array slot 2 (`D$`)        |
| `$0500`     | `$1622` | `28`                                                    | Character           | `"("`                          |
| `$0501`     | `$1623` | `EB 0F`                                                 | 8-bit integer       | 15                             |
| `$0503`     | `$1625` | `29`                                                    | Character           | `")"`                          |
| `$0504`     | `$1626` | `2C`                                                    | Character           | `","`                          |
| `$0505`     | `$1627` | `F3 05`                                                 | Variable reference  | STR array slot 5 (`E$`)        |
| `$0507`     | `$1629` | `28`                                                    | Character           | `"("`                          |
| `$0508`     | `$162A` | `EB 0F`                                                 | 8-bit integer       | 15                             |
| `$050A`     | `$162C` | `29`                                                    | Character           | `")"`                          |
| `$050B`     | `$162D` | `2C`                                                    | Character           | `","`                          |
| `$050C`     | `$162E` | `F3 03`                                                 | Variable reference  | STR array slot 3 (`R$`)        |
| `$050E`     | `$1630` | `28`                                                    | Character           | `"("`                          |
| `$050F`     | `$1631` | `EB 0F`                                                 | 8-bit integer       | 15                             |
| `$0511`     | `$1633` | `29`                                                    | Character           | `")"`                          |
| `$0512`     | `$1634` | `00`                                                    | Line terminator     | `$00`                          |

### Line 1140

| File offset | Address | Bytes      | Field               | Value                   |
| ----------- | ------- | ---------- | ------------------- | ----------------------- |
| `$0513`     | `$1635` | `9D 16`    | Next line           | `$169D`                 |
| `$0515`     | `$1637` | `74 04`    | Line number         | 1140                    |
| `$0517`     | `$1639` | `81`       | Keyword             | `FOR`                   |
| `$0518`     | `$163A` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$051A`     | `$163C` | `D0`       | Keyword             | `=`                     |
| `$051B`     | `$163D` | `EB 00`    | 8-bit integer       | 0                       |
| `$051D`     | `$163F` | `C1`       | Keyword             | `TO`                    |
| `$051E`     | `$1640` | `EB 0F`    | 8-bit integer       | 15                      |
| `$0520`     | `$1642` | `3A`       | Statement separator | `:`                     |
| `$0521`     | `$1643` | `F3 02`    | Variable reference  | STR array slot 2 (`D$`) |
| `$0523`     | `$1645` | `28`       | Character           | `"("`                   |
| `$0524`     | `$1646` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$0526`     | `$1648` | `29`       | Character           | `")"`                   |
| `$0527`     | `$1649` | `D0`       | Keyword             | `=`                     |
| `$0528`     | `$164A` | `EA`       | Keyword             | `MID$`                  |
| `$0529`     | `$164B` | `28`       | Character           | `"("`                   |
| `$052A`     | `$164C` | `F0 02`    | Variable reference  | STR slot 2 (`H$`)       |
| `$052C`     | `$164E` | `2C`       | Character           | `","`                   |
| `$052D`     | `$164F` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$052F`     | `$1651` | `C8`       | Keyword             | `+`                     |
| `$0530`     | `$1652` | `EB 01`    | 8-bit integer       | 1                       |
| `$0532`     | `$1654` | `2C`       | Character           | `","`                   |
| `$0533`     | `$1655` | `EB 01`    | 8-bit integer       | 1                       |
| `$0535`     | `$1657` | `29`       | Character           | `")"`                   |
| `$0536`     | `$1658` | `3A`       | Statement separator | `:`                     |
| `$0537`     | `$1659` | `F3 05`    | Variable reference  | STR array slot 5 (`E$`) |
| `$0539`     | `$165B` | `28`       | Character           | `"("`                   |
| `$053A`     | `$165C` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$053C`     | `$165E` | `29`       | Character           | `")"`                   |
| `$053D`     | `$165F` | `D0`       | Keyword             | `=`                     |
| `$053E`     | `$1660` | `F5 01 20` | String literal      | 1 bytes, `" "`          |
| `$0541`     | `$1663` | `C8`       | Keyword             | `+`                     |
| `$0542`     | `$1664` | `F3 02`    | Variable reference  | STR array slot 2 (`D$`) |
| `$0544`     | `$1666` | `28`       | Character           | `"("`                   |
| `$0545`     | `$1667` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$0547`     | `$1669` | `29`       | Character           | `")"`                   |
| `$0548`     | `$166A` | `3A`       | Statement separator | `:`                     |
| `$0549`     | `$166B` | `F3 01`    | Variable reference  | STR array slot 1 (`F$`) |
| `$054B`     | `$166D` | `28`       | Character           | `"("`                   |
| `$054C`     | `$166E` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$054E`     | `$1670` | `29`       | Character           | `")"`                   |
| `$054F`     | `$1671` | `D0`       | Keyword             | `=`                     |
| `$0550`     | `$1672` | `E7`       | Keyword             | `CHR$`                  |
| `$0551`     | `$1673` | `28`       | Character           | `"("`                   |
| `$0552`     | `$1674` | `EB 06`    | 8-bit integer       | 6                       |
| `$0554`     | `$1676` | `29`       | Character           | `")"`                   |
| `$0555`     | `$1677` | `C8`       | Keyword             | `+`                     |
| `$0556`     | `$1678` | `F3 02`    | Variable reference  | STR array slot 2 (`D$`) |
| `$0558`     | `$167A` | `28`       | Character           | `"("`                   |
| `$0559`     | `$167B` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$055B`     | `$167D` | `29`       | Character           | `")"`                   |
| `$055C`     | `$167E` | `3A`       | Statement separator | `:`                     |
| `$055D`     | `$167F` | `F3 00`    | Variable reference  | STR array slot 0 (`B$`) |
| `$055F`     | `$1681` | `28`       | Character           | `"("`                   |
| `$0560`     | `$1682` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$0562`     | `$1684` | `29`       | Character           | `")"`                   |
| `$0563`     | `$1685` | `D0`       | Keyword             | `=`                     |
| `$0564`     | `$1686` | `E7`       | Keyword             | `CHR$`                  |
| `$0565`     | `$1687` | `28`       | Character           | `"("`                   |
| `$0566`     | `$1688` | `EB 02`    | 8-bit integer       | 2                       |
| `$0568`     | `$168A` | `29`       | Character           | `")"`                   |
| `$0569`     | `$168B` | `C8`       | Keyword             | `+`                     |
| `$056A`     | `$168C` | `F3 02`    | Variable reference  | STR array slot 2 (`D$`) |
| `$056C`     | `$168E` | `28`       | Character           | `"("`                   |
| `$056D`     | `$168F` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$056F`     | `$1691` | `29`       | Character           | `")"`                   |
| `$0570`     | `$1692` | `3A`       | Statement separator | `:`                     |
| `$0571`     | `$1693` | `87`       | Keyword             | `READ`                  |
| `$0572`     | `$1694` | `F3 04`    | Variable reference  | STR array slot 4 (`N$`) |
| `$0574`     | `$1696` | `28`       | Character           | `"("`                   |
| `$0575`     | `$1697` | `EF 00`    | Variable reference  | INT slot 0 (`I%`)       |
| `$0577`     | `$1699` | `29`       | Character           | `")"`                   |
| `$0578`     | `$169A` | `3A`       | Statement separator | `:`                     |
| `$0579`     | `$169B` | `82`       | Keyword             | `NEXT`                  |
| `$057A`     | `$169C` | `00`       | Line terminator     | `$00`                   |

### Line 1150

| File offset | Address | Bytes   | Field               | Value                   |
| ----------- | ------- | ------- | ------------------- | ----------------------- |
| `$057B`     | `$169D` | `B7 16` | Next line           | `$16B7`                 |
| `$057D`     | `$169F` | `7E 04` | Line number         | 1150                    |
| `$057F`     | `$16A1` | `81`    | Keyword             | `FOR`                   |
| `$0580`     | `$16A2` | `EF 00` | Variable reference  | INT slot 0 (`I%`)       |
| `$0582`     | `$16A4` | `D0`    | Keyword             | `=`                     |
| `$0583`     | `$16A5` | `EB 00` | 8-bit integer       | 0                       |
| `$0585`     | `$16A7` | `C1`    | Keyword             | `TO`                    |
| `$0586`     | `$16A8` | `EB 07` | 8-bit integer       | 7                       |
| `$0588`     | `$16AA` | `3A`    | Statement separator | `:`                     |
| `$0589`     | `$16AB` | `87`    | Keyword             | `READ`                  |
| `$058A`     | `$16AC` | `F2 00` | Variable reference  | INT array slot 0 (`R%`) |
| `$058C`     | `$16AE` | `28`    | Character           | `"("`                   |
| `$058D`     | `$16AF` | `EF 00` | Variable reference  | INT slot 0 (`I%`)       |
| `$058F`     | `$16B1` | `29`    | Character           | `")"`                   |
| `$0590`     | `$16B2` | `3A`    | Statement separator | `:`                     |
| `$0591`     | `$16B3` | `82`    | Keyword             | `NEXT`                  |
| `$0592`     | `$16B4` | `3A`    | Statement separator | `:`                     |
| `$0593`     | `$16B5` | `B1`    | Keyword             | `RETURN`                |
| `$0594`     | `$16B6` | `00`    | Line terminator     | `$00`                   |

### Line 1160

| File offset | Address | Bytes                                    | Field           | Value           |
| ----------- | ------- | ---------------------------------------- | --------------- | --------------- |
| `$0595`     | `$16B7` | `14 17`                                  | Next line       | `$1714`         |
| `$0597`     | `$16B9` | `88 04`                                  | Line number     | 1160            |
| `$0599`     | `$16BB` | `83 13 17`                               | DATA            | Ends at `$1713` |
| `$059C`     | `$16BE` | `02 05 42 4C 41 43 4B`                   | DATA item       | `"BLACK"`       |
| `$05A3`     | `$16C5` | `02 08 44 45 45 50 20 52 45 44`          | DATA item       | `"DEEP RED"`    |
| `$05AD`     | `$16CF` | `02 09 44 41 52 4B 20 42 4C 55 45`       | DATA item       | `"DARK BLUE"`   |
| `$05B8`     | `$16DA` | `02 06 50 55 52 50 4C 45`                | DATA item       | `"PURPLE"`      |
| `$05C0`     | `$16E2` | `02 0A 44 41 52 4B 20 47 52 45 45 4E`    | DATA item       | `"DARK GREEN"`  |
| `$05CC`     | `$16EE` | `02 09 44 41 52 4B 20 47 52 41 59`       | DATA item       | `"DARK GRAY"`   |
| `$05D7`     | `$16F9` | `02 0B 4D 45 44 49 55 4D 20 42 4C 55 45` | DATA item       | `"MEDIUM BLUE"` |
| `$05E4`     | `$1706` | `02 0A 4C 49 47 48 54 20 42 4C 55 45`    | DATA item       | `"LIGHT BLUE"`  |
| `$05F0`     | `$1712` | `00`                                     | DATA terminator | `$00`           |
| `$05F1`     | `$1713` | `00`                                     | Line terminator | `$00`           |

### Line 1170

| File offset | Address | Bytes                                    | Field           | Value           |
| ----------- | ------- | ---------------------------------------- | --------------- | --------------- |
| `$05F2`     | `$1714` | `66 17`                                  | Next line       | `$1766`         |
| `$05F4`     | `$1716` | `92 04`                                  | Line number     | 1170            |
| `$05F6`     | `$1718` | `83 65 17`                               | DATA            | Ends at `$1765` |
| `$05F9`     | `$171B` | `02 05 42 52 4F 57 4E`                   | DATA item       | `"BROWN"`       |
| `$0600`     | `$1722` | `02 06 4F 52 41 4E 47 45`                | DATA item       | `"ORANGE"`      |
| `$0608`     | `$172A` | `02 0A 4C 49 47 48 54 20 47 52 41 59`    | DATA item       | `"LIGHT GRAY"`  |
| `$0614`     | `$1736` | `02 04 50 49 4E 4B`                      | DATA item       | `"PINK"`        |
| `$061A`     | `$173C` | `02 0B 4C 49 47 48 54 20 47 52 45 45 4E` | DATA item       | `"LIGHT GREEN"` |
| `$0627`     | `$1749` | `02 06 59 45 4C 4C 4F 57`                | DATA item       | `"YELLOW"`      |
| `$062F`     | `$1751` | `02 0A 41 51 55 41 4D 41 52 49 4E 45`    | DATA item       | `"AQUAMARINE"`  |
| `$063B`     | `$175D` | `02 05 57 48 49 54 45`                   | DATA item       | `"WHITE"`       |
| `$0642`     | `$1764` | `00`                                     | DATA terminator | `$00`           |
| `$0643`     | `$1765` | `00`                                     | Line terminator | `$00`           |

### Line 1180

| File offset | Address | Bytes      | Field           | Value           |
| ----------- | ------- | ---------- | --------------- | --------------- |
| `$0644`     | `$1766` | `7F 17`    | Next line       | `$177F`         |
| `$0646`     | `$1768` | `9C 04`    | Line number     | 1180            |
| `$0648`     | `$176A` | `83 7E 17` | DATA            | Ends at `$177E` |
| `$064B`     | `$176D` | `EB 01`    | DATA item       | 1               |
| `$064D`     | `$176F` | `EB 09`    | DATA item       | 9               |
| `$064F`     | `$1771` | `EB 0D`    | DATA item       | 13              |
| `$0651`     | `$1773` | `EB 0C`    | DATA item       | 12              |
| `$0653`     | `$1775` | `EB 0E`    | DATA item       | 14              |
| `$0655`     | `$1777` | `EB 07`    | DATA item       | 7               |
| `$0657`     | `$1779` | `EB 06`    | DATA item       | 6               |
| `$0659`     | `$177B` | `EB 03`    | DATA item       | 3               |
| `$065B`     | `$177D` | `00`       | DATA terminator | `$00`           |
| `$065C`     | `$177E` | `00`       | Line terminator | `$00`           |

### Line 1200

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$065D`     | `$177F` | `84 17` | Next line       | `$1784` |
| `$065F`     | `$1781` | `B0 04` | Line number     | 1200    |
| `$0661`     | `$1783` | `00`    | Line terminator | `$00`   |

### Line 1210

| File offset | Address | Bytes   | Field               | Value             |
| ----------- | ------- | ------- | ------------------- | ----------------- |
| `$0662`     | `$1784` | `A4 17` | Next line           | `$17A4`           |
| `$0664`     | `$1786` | `BA 04` | Line number         | 1210              |
| `$0666`     | `$1788` | `BA`    | Keyword             | `PRINT`           |
| `$0667`     | `$1789` | `F0 00` | Variable reference  | STR slot 0 (`T$`) |
| `$0669`     | `$178B` | `3B`    | Character           | `";"`             |
| `$066A`     | `$178C` | `3A`    | Statement separator | `:`               |
| `$066B`     | `$178D` | `AD`    | Keyword             | `IF`              |
| `$066C`     | `$178E` | `E3`    | Keyword             | `LEN`             |
| `$066D`     | `$178F` | `28`    | Character           | `"("`             |
| `$066E`     | `$1790` | `F0 00` | Variable reference  | STR slot 0 (`T$`) |
| `$0670`     | `$1792` | `29`    | Character           | `")"`             |
| `$0671`     | `$1793` | `D1`    | Keyword             | `<`               |
| `$0672`     | `$1794` | `EF 02` | Variable reference  | INT slot 2 (`W%`) |
| `$0674`     | `$1796` | `C4`    | Keyword             | `THEN`            |
| `$0675`     | `$1797` | `BA`    | Keyword             | `PRINT`           |
| `$0676`     | `$1798` | `C3`    | Keyword             | `SPC(`            |
| `$0677`     | `$1799` | `EF 02` | Variable reference  | INT slot 2 (`W%`) |
| `$0679`     | `$179B` | `C9`    | Keyword             | `-`               |
| `$067A`     | `$179C` | `E3`    | Keyword             | `LEN`             |
| `$067B`     | `$179D` | `28`    | Character           | `"("`             |
| `$067C`     | `$179E` | `F0 00` | Variable reference  | STR slot 0 (`T$`) |
| `$067E`     | `$17A0` | `29`    | Character           | `")"`             |
| `$067F`     | `$17A1` | `29`    | Character           | `")"`             |
| `$0680`     | `$17A2` | `3B`    | Character           | `";"`             |
| `$0681`     | `$17A3` | `00`    | Line terminator     | `$00`             |

### Line 1220

| File offset | Address | Bytes   | Field           | Value    |
| ----------- | ------- | ------- | --------------- | -------- |
| `$0682`     | `$17A4` | `AA 17` | Next line       | `$17AA`  |
| `$0684`     | `$17A6` | `C4 04` | Line number     | 1220     |
| `$0686`     | `$17A8` | `B1`    | Keyword         | `RETURN` |
| `$0687`     | `$17A9` | `00`    | Line terminator | `$00`    |

### Line 1300

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0688`     | `$17AA` | `AF 17` | Next line       | `$17AF` |
| `$068A`     | `$17AC` | `14 05` | Line number     | 1300    |
| `$068C`     | `$17AE` | `00`    | Line terminator | `$00`   |

### Line 1310

| File offset | Address | Bytes   | Field               | Value             |
| ----------- | ------- | ------- | ------------------- | ----------------- |
| `$068D`     | `$17AF` | `CC 17` | Next line           | `$17CC`           |
| `$068F`     | `$17B1` | `1E 05` | Line number         | 1310              |
| `$0691`     | `$17B3` | `EF 05` | Variable reference  | INT slot 5 (`C%`) |
| `$0693`     | `$17B5` | `D0`    | Keyword             | `=`               |
| `$0694`     | `$17B6` | `EB 0F` | 8-bit integer       | 15                |
| `$0696`     | `$17B8` | `3A`    | Statement separator | `:`               |
| `$0697`     | `$17B9` | `AD`    | Keyword             | `IF`              |
| `$0698`     | `$17BA` | `EF 01` | Variable reference  | INT slot 1 (`K%`) |
| `$069A`     | `$17BC` | `D0`    | Keyword             | `=`               |
| `$069B`     | `$17BD` | `EB 07` | 8-bit integer       | 7                 |
| `$069D`     | `$17BF` | `CE`    | Keyword             | `OR`              |
| `$069E`     | `$17C0` | `EF 01` | Variable reference  | INT slot 1 (`K%`) |
| `$06A0`     | `$17C2` | `CF`    | Keyword             | `>`               |
| `$06A1`     | `$17C3` | `EB 08` | 8-bit integer       | 8                 |
| `$06A3`     | `$17C5` | `C4`    | Keyword             | `THEN`            |
| `$06A4`     | `$17C6` | `EF 05` | Variable reference  | INT slot 5 (`C%`) |
| `$06A6`     | `$17C8` | `D0`    | Keyword             | `=`               |
| `$06A7`     | `$17C9` | `EB 00` | 8-bit integer       | 0                 |
| `$06A9`     | `$17CB` | `00`    | Line terminator     | `$00`             |

### Line 1320

| File offset | Address | Bytes      | Field               | Value                   |
| ----------- | ------- | ---------- | ------------------- | ----------------------- |
| `$06AA`     | `$17CC` | `04 18`    | Next line           | `$1804`                 |
| `$06AC`     | `$17CE` | `28 05`    | Line number         | 1320                    |
| `$06AE`     | `$17D0` | `BA`       | Keyword             | `PRINT`                 |
| `$06AF`     | `$17D1` | `F3 01`    | Variable reference  | STR array slot 1 (`F$`) |
| `$06B1`     | `$17D3` | `28`       | Character           | `"("`                   |
| `$06B2`     | `$17D4` | `EF 05`    | Variable reference  | INT slot 5 (`C%`)       |
| `$06B4`     | `$17D6` | `29`       | Character           | `")"`                   |
| `$06B5`     | `$17D7` | `F3 00`    | Variable reference  | STR array slot 0 (`B$`) |
| `$06B7`     | `$17D9` | `28`       | Character           | `"("`                   |
| `$06B8`     | `$17DA` | `EF 01`    | Variable reference  | INT slot 1 (`K%`)       |
| `$06BA`     | `$17DC` | `29`       | Character           | `")"`                   |
| `$06BB`     | `$17DD` | `F3 05`    | Variable reference  | STR array slot 5 (`E$`) |
| `$06BD`     | `$17DF` | `28`       | Character           | `"("`                   |
| `$06BE`     | `$17E0` | `EF 01`    | Variable reference  | INT slot 1 (`K%`)       |
| `$06C0`     | `$17E2` | `29`       | Character           | `")"`                   |
| `$06C1`     | `$17E3` | `F5 01 20` | String literal      | 1 bytes, `" "`          |
| `$06C4`     | `$17E6` | `F3 01`    | Variable reference  | STR array slot 1 (`F$`) |
| `$06C6`     | `$17E8` | `28`       | Character           | `"("`                   |
| `$06C7`     | `$17E9` | `EF 01`    | Variable reference  | INT slot 1 (`K%`)       |
| `$06C9`     | `$17EB` | `29`       | Character           | `")"`                   |
| `$06CA`     | `$17EC` | `F3 00`    | Variable reference  | STR array slot 0 (`B$`) |
| `$06CC`     | `$17EE` | `28`       | Character           | `"("`                   |
| `$06CD`     | `$17EF` | `EB 00`    | 8-bit integer       | 0                       |
| `$06CF`     | `$17F1` | `29`       | Character           | `")"`                   |
| `$06D0`     | `$17F2` | `3B`       | Character           | `";"`                   |
| `$06D1`     | `$17F3` | `3A`       | Statement separator | `:`                     |
| `$06D2`     | `$17F4` | `AD`       | Keyword             | `IF`                    |
| `$06D3`     | `$17F5` | `EF 01`    | Variable reference  | INT slot 1 (`K%`)       |
| `$06D5`     | `$17F7` | `D0`       | Keyword             | `=`                     |
| `$06D6`     | `$17F8` | `EB 00`    | 8-bit integer       | 0                       |
| `$06D8`     | `$17FA` | `C4`       | Keyword             | `THEN`                  |
| `$06D9`     | `$17FB` | `BA`       | Keyword             | `PRINT`                 |
| `$06DA`     | `$17FC` | `F3 00`    | Variable reference  | STR array slot 0 (`B$`) |
| `$06DC`     | `$17FE` | `28`       | Character           | `"("`                   |
| `$06DD`     | `$17FF` | `EB 05`    | 8-bit integer       | 5                       |
| `$06DF`     | `$1801` | `29`       | Character           | `")"`                   |
| `$06E0`     | `$1802` | `3B`       | Character           | `";"`                   |
| `$06E1`     | `$1803` | `00`       | Line terminator     | `$00`                   |

### Line 1330

| File offset | Address | Bytes         | Field               | Value                   |
| ----------- | ------- | ------------- | ------------------- | ----------------------- |
| `$06E2`     | `$1804` | `00 00`       | Next line           | `$0000` (last line)     |
| `$06E4`     | `$1806` | `32 05`       | Line number         | 1330                    |
| `$06E6`     | `$1808` | `F0 00`       | Variable reference  | STR slot 0 (`T$`)       |
| `$06E8`     | `$180A` | `D0`          | Keyword             | `=`                     |
| `$06E9`     | `$180B` | `F5 01 20`    | String literal      | 1 bytes, `" "`          |
| `$06EC`     | `$180E` | `C8`          | Keyword             | `+`                     |
| `$06ED`     | `$180F` | `F3 04`       | Variable reference  | STR array slot 4 (`N$`) |
| `$06EF`     | `$1811` | `28`          | Character           | `"("`                   |
| `$06F0`     | `$1812` | `EF 01`       | Variable reference  | INT slot 1 (`K%`)       |
| `$06F2`     | `$1814` | `29`          | Character           | `")"`                   |
| `$06F3`     | `$1815` | `3A`          | Statement separator | `:`                     |
| `$06F4`     | `$1816` | `EF 02`       | Variable reference  | INT slot 2 (`W%`)       |
| `$06F6`     | `$1818` | `D0`          | Keyword             | `=`                     |
| `$06F7`     | `$1819` | `EB 11`       | 8-bit integer       | 17                      |
| `$06F9`     | `$181B` | `3A`          | Statement separator | `:`                     |
| `$06FA`     | `$181C` | `B0`          | Keyword             | `GOSUB`                 |
| `$06FB`     | `$181D` | `7F 17 B0 04` | Line target         | Line 1200 → `$177F`     |
| `$06FF`     | `$1821` | `3A`          | Statement separator | `:`                     |
| `$0700`     | `$1822` | `B1`          | Keyword             | `RETURN`                |
| `$0701`     | `$1823` | `00`          | Line terminator     | `$00`                   |
