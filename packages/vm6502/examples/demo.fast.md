# Applesoft2 fast-form program

Load address `$0801` · 4893 bytes · 86 lines · 36 DATA statements

## Header

| File offset | Address | Bytes   | Field                      | Value     |
| ----------- | ------- | ------- | -------------------------- | --------- |
| `$0000`     | `$0801` | `A2 03` | Magic / version            | `$A2` / 3 |
| `$0002`     | `$0803` | `FD 08` | First line                 | `$08FD`   |
| `$0004`     | `$0805` | `6B 08` | DATA table                 | `$086B`   |
| `$0006`     | `$0807` | `12 08` | Variable declaration table | `$0812`   |
| `$0008`     | `$0809` | `0D`    | REAL slots                 | 13        |
| `$0009`     | `$080A` | `00`    | INT slots                  | 0         |
| `$000A`     | `$080B` | `05`    | STR slots                  | 5         |
| `$000B`     | `$080C` | `01`    | REAL array slots           | 1         |
| `$000C`     | `$080D` | `00`    | INT array slots            | 0         |
| `$000D`     | `$080E` | `03`    | STR array slots            | 3         |
| `$000E`     | `$080F` | `00`    | FN slots                   | 0         |
| `$000F`     | `$0810` | `1E 1B` | Program end (exclusive)    | `$1B1E`   |

## Variable declarations

| File offset | Address | Bytes         | Field      | Value         |
| ----------- | ------- | ------------- | ---------- | ------------- |
| `$0011`     | `$0812` | `00 53 00 00` | REAL       | `S`, slot 0   |
| `$0015`     | `$0816` | `00 49 00 01` | REAL       | `I`, slot 1   |
| `$0019`     | `$081A` | `00 4E 00 02` | REAL       | `N`, slot 2   |
| `$001D`     | `$081E` | `00 4B 00 03` | REAL       | `K`, slot 3   |
| `$0021`     | `$0822` | `00 53 4C 04` | REAL       | `SL`, slot 4  |
| `$0025`     | `$0826` | `00 42 00 05` | REAL       | `B`, slot 5   |
| `$0029`     | `$082A` | `00 4F 00 06` | REAL       | `O`, slot 6   |
| `$002D`     | `$082E` | `00 4A 00 07` | REAL       | `J`, slot 7   |
| `$0031`     | `$0832` | `00 45 00 08` | REAL       | `E`, slot 8   |
| `$0035`     | `$0836` | `00 43 4F 09` | REAL       | `CO`, slot 9  |
| `$0039`     | `$083A` | `00 56 43 0A` | REAL       | `VC`, slot 10 |
| `$003D`     | `$083E` | `00 54 42 0B` | REAL       | `TB`, slot 11 |
| `$0041`     | `$0842` | `00 4B 42 0C` | REAL       | `KB`, slot 12 |
| `$0045`     | `$0846` | `02 44 00 00` | STR        | `D$`, slot 0  |
| `$0049`     | `$084A` | `02 50 00 01` | STR        | `P$`, slot 1  |
| `$004D`     | `$084E` | `02 56 00 02` | STR        | `V$`, slot 2  |
| `$0051`     | `$0852` | `02 4B 00 03` | STR        | `K$`, slot 3  |
| `$0055`     | `$0856` | `02 43 52 04` | STR        | `CR$`, slot 4 |
| `$0059`     | `$085A` | `03 4B 00 00` | REAL array | `K`, slot 0   |
| `$005D`     | `$085E` | `05 46 00 00` | STR array  | `F$`, slot 0  |
| `$0061`     | `$0862` | `05 54 00 01` | STR array  | `T$`, slot 1  |
| `$0065`     | `$0866` | `05 4C 00 02` | STR array  | `L$`, slot 2  |
| `$0069`     | `$086A` | `FF`          | Terminator | `$FF`         |

## DATA table

| File offset | Address | Bytes         | Field        | Value                                                      |
| ----------- | ------- | ------------- | ------------ | ---------------------------------------------------------- |
| `$006A`     | `$086B` | `AC 0E D1 07` | DATA pointer | `$0EAC` (file offset `$06AB`), line 2001, token at `$0EA9` |
| `$006E`     | `$086F` | `F6 0E D2 07` | DATA pointer | `$0EF6` (file offset `$06F5`), line 2002, token at `$0EF3` |
| `$0072`     | `$0873` | `57 0F D3 07` | DATA pointer | `$0F57` (file offset `$0756`), line 2003, token at `$0F54` |
| `$0076`     | `$0877` | `A2 0F D4 07` | DATA pointer | `$0FA2` (file offset `$07A1`), line 2004, token at `$0F9F` |
| `$007A`     | `$087B` | `09 10 D5 07` | DATA pointer | `$1009` (file offset `$0808`), line 2005, token at `$1006` |
| `$007E`     | `$087F` | `54 10 D6 07` | DATA pointer | `$1054` (file offset `$0853`), line 2006, token at `$1051` |
| `$0082`     | `$0883` | `CD 10 D7 07` | DATA pointer | `$10CD` (file offset `$08CC`), line 2007, token at `$10CA` |
| `$0086`     | `$0887` | `1A 11 D8 07` | DATA pointer | `$111A` (file offset `$0919`), line 2008, token at `$1117` |
| `$008A`     | `$088B` | `99 11 DA 07` | DATA pointer | `$1199` (file offset `$0998`), line 2010, token at `$1196` |
| `$008E`     | `$088F` | `E7 11 DF 07` | DATA pointer | `$11E7` (file offset `$09E6`), line 2015, token at `$11E4` |
| `$0092`     | `$0893` | `55 12 E0 07` | DATA pointer | `$1255` (file offset `$0A54`), line 2016, token at `$1252` |
| `$0096`     | `$0897` | `96 12 E1 07` | DATA pointer | `$1296` (file offset `$0A95`), line 2017, token at `$1293` |
| `$009A`     | `$089B` | `03 13 E4 07` | DATA pointer | `$1303` (file offset `$0B02`), line 2020, token at `$1300` |
| `$009E`     | `$089F` | `4E 13 E9 07` | DATA pointer | `$134E` (file offset `$0B4D`), line 2025, token at `$134B` |
| `$00A2`     | `$08A3` | `B6 13 EE 07` | DATA pointer | `$13B6` (file offset `$0BB5`), line 2030, token at `$13B3` |
| `$00A6`     | `$08A7` | `00 14 F3 07` | DATA pointer | `$1400` (file offset `$0BFF`), line 2035, token at `$13FD` |
| `$00AA`     | `$08AB` | `64 14 F8 07` | DATA pointer | `$1464` (file offset `$0C63`), line 2040, token at `$1461` |
| `$00AE`     | `$08AF` | `B3 14 FD 07` | DATA pointer | `$14B3` (file offset `$0CB2`), line 2045, token at `$14B0` |
| `$00B2`     | `$08B3` | `11 15 02 08` | DATA pointer | `$1511` (file offset `$0D10`), line 2050, token at `$150E` |
| `$00B6`     | `$08B7` | `57 15 07 08` | DATA pointer | `$1557` (file offset `$0D56`), line 2055, token at `$1554` |
| `$00BA`     | `$08BB` | `B9 15 20 08` | DATA pointer | `$15B9` (file offset `$0DB8`), line 2080, token at `$15B6` |
| `$00BE`     | `$08BF` | `FC 15 25 08` | DATA pointer | `$15FC` (file offset `$0DFB`), line 2085, token at `$15F9` |
| `$00C2`     | `$08C3` | `5F 16 2A 08` | DATA pointer | `$165F` (file offset `$0E5E`), line 2090, token at `$165C` |
| `$00C6`     | `$08C7` | `AE 16 2F 08` | DATA pointer | `$16AE` (file offset `$0EAD`), line 2095, token at `$16AB` |
| `$00CA`     | `$08CB` | `03 17 34 08` | DATA pointer | `$1703` (file offset `$0F02`), line 2100, token at `$1700` |
| `$00CE`     | `$08CF` | `4D 17 39 08` | DATA pointer | `$174D` (file offset `$0F4C`), line 2105, token at `$174A` |
| `$00D2`     | `$08D3` | `A2 17 3E 08` | DATA pointer | `$17A2` (file offset `$0FA1`), line 2110, token at `$179F` |
| `$00D6`     | `$08D7` | `FA 17 43 08` | DATA pointer | `$17FA` (file offset `$0FF9`), line 2115, token at `$17F7` |
| `$00DA`     | `$08DB` | `6E 18 48 08` | DATA pointer | `$186E` (file offset `$106D`), line 2120, token at `$186B` |
| `$00DE`     | `$08DF` | `C1 18 4D 08` | DATA pointer | `$18C1` (file offset `$10C0`), line 2125, token at `$18BE` |
| `$00E2`     | `$08E3` | `25 19 52 08` | DATA pointer | `$1925` (file offset `$1124`), line 2130, token at `$1922` |
| `$00E6`     | `$08E7` | `78 19 57 08` | DATA pointer | `$1978` (file offset `$1177`), line 2135, token at `$1975` |
| `$00EA`     | `$08EB` | `CD 19 5C 08` | DATA pointer | `$19CD` (file offset `$11CC`), line 2140, token at `$19CA` |
| `$00EE`     | `$08EF` | `17 1A 61 08` | DATA pointer | `$1A17` (file offset `$1216`), line 2145, token at `$1A14` |
| `$00F2`     | `$08F3` | `75 1A 66 08` | DATA pointer | `$1A75` (file offset `$1274`), line 2150, token at `$1A72` |
| `$00F6`     | `$08F7` | `BB 1A 6B 08` | DATA pointer | `$1ABB` (file offset `$12BA`), line 2155, token at `$1AB8` |
| `$00FA`     | `$08FB` | `00 00`       | Terminator   | `$0000`                                                    |

## Lines

### Line 10

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$00FC`     | `$08FD` | `02 09` | Next line       | `$0902` |
| `$00FE`     | `$08FF` | `0A 00` | Line number     | 10      |
| `$0100`     | `$0901` | `00`    | Line terminator | `$00`   |

### Line 20

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0101`     | `$0902` | `07 09` | Next line       | `$0907` |
| `$0103`     | `$0904` | `14 00` | Line number     | 20      |
| `$0105`     | `$0906` | `00`    | Line terminator | `$00`   |

### Line 30

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0106`     | `$0907` | `0C 09` | Next line       | `$090C` |
| `$0108`     | `$0909` | `1E 00` | Line number     | 30      |
| `$010A`     | `$090B` | `00`    | Line terminator | `$00`   |

### Line 32

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$010B`     | `$090C` | `11 09` | Next line       | `$0911` |
| `$010D`     | `$090E` | `20 00` | Line number     | 32      |
| `$010F`     | `$0910` | `00`    | Line terminator | `$00`   |

### Line 34

| File offset | Address | Bytes      | Field           | Value    |
| ----------- | ------- | ---------- | --------------- | -------- |
| `$0110`     | `$0911` | `1A 09`    | Next line       | `$091A`  |
| `$0112`     | `$0913` | `22 00`    | Line number     | 34       |
| `$0114`     | `$0915` | `A4`       | Keyword         | `LOMEM:` |
| `$0115`     | `$0916` | `EC 00 2C` | 16-bit integer  | 11264    |
| `$0118`     | `$0919` | `00`       | Line terminator | `$00`    |

### Line 35

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0119`     | `$091A` | `1F 09` | Next line       | `$091F` |
| `$011B`     | `$091C` | `23 00` | Line number     | 35      |
| `$011D`     | `$091E` | `00`    | Line terminator | `$00`   |

### Line 40

| File offset | Address | Bytes   | Field               | Value               |
| ----------- | ------- | ------- | ------------------- | ------------------- |
| `$011E`     | `$091F` | `4D 09` | Next line           | `$094D`             |
| `$0120`     | `$0921` | `28 00` | Line number         | 40                  |
| `$0122`     | `$0923` | `F0 03` | Variable reference  | STR slot 3 (`K$`)   |
| `$0124`     | `$0925` | `D0`    | Keyword             | `=`                 |
| `$0125`     | `$0926` | `F5 00` | String literal      | 0 bytes, `""`       |
| `$0127`     | `$0928` | `3A`    | Statement separator | `:`                 |
| `$0128`     | `$0929` | `EE 03` | Variable reference  | REAL slot 3 (`K`)   |
| `$012A`     | `$092B` | `D0`    | Keyword             | `=`                 |
| `$012B`     | `$092C` | `EB 00` | 8-bit integer       | 0                   |
| `$012D`     | `$092E` | `3A`    | Statement separator | `:`                 |
| `$012E`     | `$092F` | `EE 06` | Variable reference  | REAL slot 6 (`O`)   |
| `$0130`     | `$0931` | `D0`    | Keyword             | `=`                 |
| `$0131`     | `$0932` | `EB 00` | 8-bit integer       | 0                   |
| `$0133`     | `$0934` | `3A`    | Statement separator | `:`                 |
| `$0134`     | `$0935` | `EE 00` | Variable reference  | REAL slot 0 (`S`)   |
| `$0136`     | `$0937` | `D0`    | Keyword             | `=`                 |
| `$0137`     | `$0938` | `EB 00` | 8-bit integer       | 0                   |
| `$0139`     | `$093A` | `3A`    | Statement separator | `:`                 |
| `$013A`     | `$093B` | `EE 01` | Variable reference  | REAL slot 1 (`I`)   |
| `$013C`     | `$093D` | `D0`    | Keyword             | `=`                 |
| `$013D`     | `$093E` | `EB 00` | 8-bit integer       | 0                   |
| `$013F`     | `$0940` | `3A`    | Statement separator | `:`                 |
| `$0140`     | `$0941` | `EE 0B` | Variable reference  | REAL slot 11 (`TB`) |
| `$0142`     | `$0943` | `D0`    | Keyword             | `=`                 |
| `$0143`     | `$0944` | `EB 2F` | 8-bit integer       | 47                  |
| `$0145`     | `$0946` | `3A`    | Statement separator | `:`                 |
| `$0146`     | `$0947` | `EE 0C` | Variable reference  | REAL slot 12 (`KB`) |
| `$0148`     | `$0949` | `D0`    | Keyword             | `=`                 |
| `$0149`     | `$094A` | `EB 2D` | 8-bit integer       | 45                  |
| `$014B`     | `$094C` | `00`    | Line terminator     | `$00`               |

### Line 45

| File offset | Address | Bytes   | Field               | Value                   |
| ----------- | ------- | ------- | ------------------- | ----------------------- |
| `$014C`     | `$094D` | `80 09` | Next line           | `$0980`                 |
| `$014E`     | `$094F` | `2D 00` | Line number         | 45                      |
| `$0150`     | `$0951` | `F0 00` | Variable reference  | STR slot 0 (`D$`)       |
| `$0152`     | `$0953` | `D0`    | Keyword             | `=`                     |
| `$0153`     | `$0954` | `E7`    | Keyword             | `CHR$`                  |
| `$0154`     | `$0955` | `28`    | Character           | `"("`                   |
| `$0155`     | `$0956` | `EB 04` | 8-bit integer       | 4                       |
| `$0157`     | `$0958` | `29`    | Character           | `")"`                   |
| `$0158`     | `$0959` | `3A`    | Statement separator | `:`                     |
| `$0159`     | `$095A` | `EE 02` | Variable reference  | REAL slot 2 (`N`)       |
| `$015B`     | `$095C` | `D0`    | Keyword             | `=`                     |
| `$015C`     | `$095D` | `EB 12` | 8-bit integer       | 18                      |
| `$015E`     | `$095F` | `3A`    | Statement separator | `:`                     |
| `$015F`     | `$0960` | `86`    | Keyword             | `DIM`                   |
| `$0160`     | `$0961` | `F3 00` | Variable reference  | STR array slot 0 (`F$`) |
| `$0162`     | `$0963` | `28`    | Character           | `"("`                   |
| `$0163`     | `$0964` | `EE 02` | Variable reference  | REAL slot 2 (`N`)       |
| `$0165`     | `$0966` | `29`    | Character           | `")"`                   |
| `$0166`     | `$0967` | `2C`    | Character           | `","`                   |
| `$0167`     | `$0968` | `F1 00` | Variable reference  | REAL array slot 0 (`K`) |
| `$0169`     | `$096A` | `28`    | Character           | `"("`                   |
| `$016A`     | `$096B` | `EE 02` | Variable reference  | REAL slot 2 (`N`)       |
| `$016C`     | `$096D` | `29`    | Character           | `")"`                   |
| `$016D`     | `$096E` | `2C`    | Character           | `","`                   |
| `$016E`     | `$096F` | `F3 01` | Variable reference  | STR array slot 1 (`T$`) |
| `$0170`     | `$0971` | `28`    | Character           | `"("`                   |
| `$0171`     | `$0972` | `EE 02` | Variable reference  | REAL slot 2 (`N`)       |
| `$0173`     | `$0974` | `29`    | Character           | `")"`                   |
| `$0174`     | `$0975` | `2C`    | Character           | `","`                   |
| `$0175`     | `$0976` | `F3 02` | Variable reference  | STR array slot 2 (`L$`) |
| `$0177`     | `$0978` | `28`    | Character           | `"("`                   |
| `$0178`     | `$0979` | `EE 02` | Variable reference  | REAL slot 2 (`N`)       |
| `$017A`     | `$097B` | `2C`    | Character           | `","`                   |
| `$017B`     | `$097C` | `EB 04` | 8-bit integer       | 4                       |
| `$017D`     | `$097E` | `29`    | Character           | `")"`                   |
| `$017E`     | `$097F` | `00`    | Line terminator     | `$00`                   |

### Line 50

| File offset | Address | Bytes   | Field               | Value                   |
| ----------- | ------- | ------- | ------------------- | ----------------------- |
| `$017F`     | `$0980` | `C0 09` | Next line           | `$09C0`                 |
| `$0181`     | `$0982` | `32 00` | Line number         | 50                      |
| `$0183`     | `$0984` | `81`    | Keyword             | `FOR`                   |
| `$0184`     | `$0985` | `EE 01` | Variable reference  | REAL slot 1 (`I`)       |
| `$0186`     | `$0987` | `D0`    | Keyword             | `=`                     |
| `$0187`     | `$0988` | `EB 01` | 8-bit integer       | 1                       |
| `$0189`     | `$098A` | `C1`    | Keyword             | `TO`                    |
| `$018A`     | `$098B` | `EE 02` | Variable reference  | REAL slot 2 (`N`)       |
| `$018C`     | `$098D` | `3A`    | Statement separator | `:`                     |
| `$018D`     | `$098E` | `87`    | Keyword             | `READ`                  |
| `$018E`     | `$098F` | `F3 00` | Variable reference  | STR array slot 0 (`F$`) |
| `$0190`     | `$0991` | `28`    | Character           | `"("`                   |
| `$0191`     | `$0992` | `EE 01` | Variable reference  | REAL slot 1 (`I`)       |
| `$0193`     | `$0994` | `29`    | Character           | `")"`                   |
| `$0194`     | `$0995` | `2C`    | Character           | `","`                   |
| `$0195`     | `$0996` | `F1 00` | Variable reference  | REAL array slot 0 (`K`) |
| `$0197`     | `$0998` | `28`    | Character           | `"("`                   |
| `$0198`     | `$0999` | `EE 01` | Variable reference  | REAL slot 1 (`I`)       |
| `$019A`     | `$099B` | `29`    | Character           | `")"`                   |
| `$019B`     | `$099C` | `2C`    | Character           | `","`                   |
| `$019C`     | `$099D` | `F3 01` | Variable reference  | STR array slot 1 (`T$`) |
| `$019E`     | `$099F` | `28`    | Character           | `"("`                   |
| `$019F`     | `$09A0` | `EE 01` | Variable reference  | REAL slot 1 (`I`)       |
| `$01A1`     | `$09A2` | `29`    | Character           | `")"`                   |
| `$01A2`     | `$09A3` | `3A`    | Statement separator | `:`                     |
| `$01A3`     | `$09A4` | `81`    | Keyword             | `FOR`                   |
| `$01A4`     | `$09A5` | `EE 07` | Variable reference  | REAL slot 7 (`J`)       |
| `$01A6`     | `$09A7` | `D0`    | Keyword             | `=`                     |
| `$01A7`     | `$09A8` | `EB 01` | 8-bit integer       | 1                       |
| `$01A9`     | `$09AA` | `C1`    | Keyword             | `TO`                    |
| `$01AA`     | `$09AB` | `EB 04` | 8-bit integer       | 4                       |
| `$01AC`     | `$09AD` | `3A`    | Statement separator | `:`                     |
| `$01AD`     | `$09AE` | `87`    | Keyword             | `READ`                  |
| `$01AE`     | `$09AF` | `F3 02` | Variable reference  | STR array slot 2 (`L$`) |
| `$01B0`     | `$09B1` | `28`    | Character           | `"("`                   |
| `$01B1`     | `$09B2` | `EE 01` | Variable reference  | REAL slot 1 (`I`)       |
| `$01B3`     | `$09B4` | `2C`    | Character           | `","`                   |
| `$01B4`     | `$09B5` | `EE 07` | Variable reference  | REAL slot 7 (`J`)       |
| `$01B6`     | `$09B7` | `29`    | Character           | `")"`                   |
| `$01B7`     | `$09B8` | `3A`    | Statement separator | `:`                     |
| `$01B8`     | `$09B9` | `82`    | Keyword             | `NEXT`                  |
| `$01B9`     | `$09BA` | `EE 07` | Variable reference  | REAL slot 7 (`J`)       |
| `$01BB`     | `$09BC` | `2C`    | Character           | `","`                   |
| `$01BC`     | `$09BD` | `EE 01` | Variable reference  | REAL slot 1 (`I`)       |
| `$01BE`     | `$09BF` | `00`    | Line terminator     | `$00`                   |

### Line 60

| File offset | Address | Bytes      | Field           | Value   |
| ----------- | ------- | ---------- | --------------- | ------- |
| `$01BF`     | `$09C0` | `D6 09`    | Next line       | `$09D6` |
| `$01C1`     | `$09C2` | `3C 00`    | Line number     | 60      |
| `$01C3`     | `$09C4` | `AD`       | Keyword         | `IF`    |
| `$01C4`     | `$09C5` | `E2`       | Keyword         | `PEEK`  |
| `$01C5`     | `$09C6` | `28`       | Character       | `"("`   |
| `$01C6`     | `$09C7` | `EC 1F C0` | 16-bit integer  | 49183   |
| `$01C9`     | `$09CA` | `29`       | Character       | `")"`   |
| `$01CA`     | `$09CB` | `CF`       | Keyword         | `>`     |
| `$01CB`     | `$09CC` | `EB 7F`    | 8-bit integer   | 127     |
| `$01CD`     | `$09CE` | `C4`       | Keyword         | `THEN`  |
| `$01CE`     | `$09CF` | `BA`       | Keyword         | `PRINT` |
| `$01CF`     | `$09D0` | `E7`       | Keyword         | `CHR$`  |
| `$01D0`     | `$09D1` | `28`       | Character       | `"("`   |
| `$01D1`     | `$09D2` | `EB 15`    | 8-bit integer   | 21      |
| `$01D3`     | `$09D4` | `29`       | Character       | `")"`   |
| `$01D4`     | `$09D5` | `00`       | Line terminator | `$00`   |

### Line 70

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$01D5`     | `$09D6` | `DB 09` | Next line       | `$09DB` |
| `$01D7`     | `$09D8` | `46 00` | Line number     | 70      |
| `$01D9`     | `$09DA` | `00`    | Line terminator | `$00`   |

### Line 80

| File offset | Address | Bytes                                                | Field               | Value                         |
| ----------- | ------- | ---------------------------------------------------- | ------------------- | ----------------------------- |
| `$01DA`     | `$09DB` | `2B 0A`                                              | Next line           | `$0A2B`                       |
| `$01DC`     | `$09DD` | `50 00`                                              | Line number         | 80                            |
| `$01DE`     | `$09DF` | `BA`                                                 | Keyword             | `PRINT`                       |
| `$01DF`     | `$09E0` | `F0 00`                                              | Variable reference  | STR slot 0 (`D$`)             |
| `$01E1`     | `$09E2` | `F5 06 50 52 45 46 49 58`                            | String literal      | 6 bytes, `"PREFIX"`           |
| `$01E9`     | `$09EA` | `3A`                                                 | Statement separator | `:`                           |
| `$01EA`     | `$09EB` | `84`                                                 | Keyword             | `INPUT`                       |
| `$01EB`     | `$09EC` | `F0 01`                                              | Variable reference  | STR slot 1 (`P$`)             |
| `$01ED`     | `$09EE` | `3A`                                                 | Statement separator | `:`                           |
| `$01EE`     | `$09EF` | `AD`                                                 | Keyword             | `IF`                          |
| `$01EF`     | `$09F0` | `E9`                                                 | Keyword             | `RIGHT$`                      |
| `$01F0`     | `$09F1` | `28`                                                 | Character           | `"("`                         |
| `$01F1`     | `$09F2` | `F0 01`                                              | Variable reference  | STR slot 1 (`P$`)             |
| `$01F3`     | `$09F4` | `2C`                                                 | Character           | `","`                         |
| `$01F4`     | `$09F5` | `EB 09`                                              | 8-bit integer       | 9                             |
| `$01F6`     | `$09F7` | `29`                                                 | Character           | `")"`                         |
| `$01F7`     | `$09F8` | `D1`                                                 | Keyword             | `<`                           |
| `$01F8`     | `$09F9` | `CF`                                                 | Keyword             | `>`                           |
| `$01F9`     | `$09FA` | `F5 09 45 58 41 4D 50 4C 45 53 2F`                   | String literal      | 9 bytes, `"EXAMPLES/"`        |
| `$0204`     | `$0A05` | `C4`                                                 | Keyword             | `THEN`                        |
| `$0205`     | `$0A06` | `BA`                                                 | Keyword             | `PRINT`                       |
| `$0206`     | `$0A07` | `F0 00`                                              | Variable reference  | STR slot 0 (`D$`)             |
| `$0208`     | `$0A09` | `F5 0F 50 52 45 46 49 58 20 45 58 41 4D 50 4C 45 53` | String literal      | 15 bytes, `"PREFIX EXAMPLES"` |
| `$0219`     | `$0A1A` | `3A`                                                 | Statement separator | `:`                           |
| `$021A`     | `$0A1B` | `BA`                                                 | Keyword             | `PRINT`                       |
| `$021B`     | `$0A1C` | `F0 00`                                              | Variable reference  | STR slot 0 (`D$`)             |
| `$021D`     | `$0A1E` | `F5 06 50 52 45 46 49 58`                            | String literal      | 6 bytes, `"PREFIX"`           |
| `$0225`     | `$0A26` | `3A`                                                 | Statement separator | `:`                           |
| `$0226`     | `$0A27` | `84`                                                 | Keyword             | `INPUT`                       |
| `$0227`     | `$0A28` | `F0 01`                                              | Variable reference  | STR slot 1 (`P$`)             |
| `$0229`     | `$0A2A` | `00`                                                 | Line terminator     | `$00`                         |

### Line 90

| File offset | Address | Bytes      | Field               | Value             |
| ----------- | ------- | ---------- | ------------------- | ----------------- |
| `$022A`     | `$0A2B` | `67 0A`    | Next line           | `$0A67`           |
| `$022C`     | `$0A2D` | `5A 00`    | Line number         | 90                |
| `$022E`     | `$0A2F` | `F0 02`    | Variable reference  | STR slot 2 (`V$`) |
| `$0230`     | `$0A31` | `D0`       | Keyword             | `=`               |
| `$0231`     | `$0A32` | `F5 01 2F` | String literal      | 1 bytes, `"/"`    |
| `$0234`     | `$0A35` | `3A`       | Statement separator | `:`               |
| `$0235`     | `$0A36` | `81`       | Keyword             | `FOR`             |
| `$0236`     | `$0A37` | `EE 01`    | Variable reference  | REAL slot 1 (`I`) |
| `$0238`     | `$0A39` | `D0`       | Keyword             | `=`               |
| `$0239`     | `$0A3A` | `EB 02`    | 8-bit integer       | 2                 |
| `$023B`     | `$0A3C` | `C1`       | Keyword             | `TO`              |
| `$023C`     | `$0A3D` | `E3`       | Keyword             | `LEN`             |
| `$023D`     | `$0A3E` | `28`       | Character           | `"("`             |
| `$023E`     | `$0A3F` | `F0 01`    | Variable reference  | STR slot 1 (`P$`) |
| `$0240`     | `$0A41` | `29`       | Character           | `")"`             |
| `$0241`     | `$0A42` | `3A`       | Statement separator | `:`               |
| `$0242`     | `$0A43` | `AD`       | Keyword             | `IF`              |
| `$0243`     | `$0A44` | `EA`       | Keyword             | `MID$`            |
| `$0244`     | `$0A45` | `28`       | Character           | `"("`             |
| `$0245`     | `$0A46` | `F0 01`    | Variable reference  | STR slot 1 (`P$`) |
| `$0247`     | `$0A48` | `2C`       | Character           | `","`             |
| `$0248`     | `$0A49` | `EE 01`    | Variable reference  | REAL slot 1 (`I`) |
| `$024A`     | `$0A4B` | `2C`       | Character           | `","`             |
| `$024B`     | `$0A4C` | `EB 01`    | 8-bit integer       | 1                 |
| `$024D`     | `$0A4E` | `29`       | Character           | `")"`             |
| `$024E`     | `$0A4F` | `D0`       | Keyword             | `=`               |
| `$024F`     | `$0A50` | `F5 01 2F` | String literal      | 1 bytes, `"/"`    |
| `$0252`     | `$0A53` | `CD`       | Keyword             | `AND`             |
| `$0253`     | `$0A54` | `F0 02`    | Variable reference  | STR slot 2 (`V$`) |
| `$0255`     | `$0A56` | `D0`       | Keyword             | `=`               |
| `$0256`     | `$0A57` | `F5 01 2F` | String literal      | 1 bytes, `"/"`    |
| `$0259`     | `$0A5A` | `C4`       | Keyword             | `THEN`            |
| `$025A`     | `$0A5B` | `F0 02`    | Variable reference  | STR slot 2 (`V$`) |
| `$025C`     | `$0A5D` | `D0`       | Keyword             | `=`               |
| `$025D`     | `$0A5E` | `E8`       | Keyword             | `LEFT$`           |
| `$025E`     | `$0A5F` | `28`       | Character           | `"("`             |
| `$025F`     | `$0A60` | `F0 01`    | Variable reference  | STR slot 1 (`P$`) |
| `$0261`     | `$0A62` | `2C`       | Character           | `","`             |
| `$0262`     | `$0A63` | `EE 01`    | Variable reference  | REAL slot 1 (`I`) |
| `$0264`     | `$0A65` | `29`       | Character           | `")"`             |
| `$0265`     | `$0A66` | `00`       | Line terminator     | `$00`             |

### Line 95

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0266`     | `$0A67` | `6D 0A` | Next line       | `$0A6D` |
| `$0268`     | `$0A69` | `5F 00` | Line number     | 95      |
| `$026A`     | `$0A6B` | `82`    | Keyword         | `NEXT`  |
| `$026B`     | `$0A6C` | `00`    | Line terminator | `$00`   |

### Line 100

| File offset | Address | Bytes         | Field               | Value               |
| ----------- | ------- | ------------- | ------------------- | ------------------- |
| `$026C`     | `$0A6D` | `9A 0A`       | Next line           | `$0A9A`             |
| `$026E`     | `$0A6F` | `64 00`       | Line number         | 100                 |
| `$0270`     | `$0A71` | `B0`          | Keyword             | `GOSUB`             |
| `$0271`     | `$0A72` | `AF 0D E8 03` | Line target         | Line 1000 → `$0DAF` |
| `$0275`     | `$0A76` | `3A`          | Statement separator | `:`                 |
| `$0276`     | `$0A77` | `B0`          | Keyword             | `GOSUB`             |
| `$0277`     | `$0A78` | `11 0E 4C 04` | Line target         | Line 1100 → `$0E11` |
| `$027B`     | `$0A7C` | `3A`          | Statement separator | `:`                 |
| `$027C`     | `$0A7D` | `EE 00`       | Variable reference  | REAL slot 0 (`S`)   |
| `$027E`     | `$0A7F` | `D0`          | Keyword             | `=`                 |
| `$027F`     | `$0A80` | `E2`          | Keyword             | `PEEK`              |
| `$0280`     | `$0A81` | `28`          | Character           | `"("`               |
| `$0281`     | `$0A82` | `EC CF 03`    | 16-bit integer      | 975                 |
| `$0284`     | `$0A85` | `29`          | Character           | `")"`               |
| `$0285`     | `$0A86` | `3A`          | Statement separator | `:`                 |
| `$0286`     | `$0A87` | `AD`          | Keyword             | `IF`                |
| `$0287`     | `$0A88` | `EE 00`       | Variable reference  | REAL slot 0 (`S`)   |
| `$0289`     | `$0A8A` | `D1`          | Keyword             | `<`                 |
| `$028A`     | `$0A8B` | `EB 01`       | 8-bit integer       | 1                   |
| `$028C`     | `$0A8D` | `CE`          | Keyword             | `OR`                |
| `$028D`     | `$0A8E` | `EE 00`       | Variable reference  | REAL slot 0 (`S`)   |
| `$028F`     | `$0A90` | `CF`          | Keyword             | `>`                 |
| `$0290`     | `$0A91` | `EE 02`       | Variable reference  | REAL slot 2 (`N`)   |
| `$0292`     | `$0A93` | `C4`          | Keyword             | `THEN`              |
| `$0293`     | `$0A94` | `EE 00`       | Variable reference  | REAL slot 0 (`S`)   |
| `$0295`     | `$0A96` | `D0`          | Keyword             | `=`                 |
| `$0296`     | `$0A97` | `EB 01`       | 8-bit integer       | 1                   |
| `$0298`     | `$0A99` | `00`          | Line terminator     | `$00`               |

### Line 110

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0299`     | `$0A9A` | `9F 0A` | Next line       | `$0A9F` |
| `$029B`     | `$0A9C` | `6E 00` | Line number     | 110     |
| `$029D`     | `$0A9E` | `00`    | Line terminator | `$00`   |

### Line 120

| File offset | Address | Bytes         | Field           | Value              |
| ----------- | ------- | ------------- | --------------- | ------------------ |
| `$029E`     | `$0A9F` | `AA 0A`       | Next line       | `$0AAA`            |
| `$02A0`     | `$0AA1` | `78 00`       | Line number     | 120                |
| `$02A2`     | `$0AA3` | `A5`          | Keyword         | `ONERR`            |
| `$02A3`     | `$0AA4` | `AB`          | Keyword         | `GOTO`             |
| `$02A4`     | `$0AA5` | `1A 0D 84 03` | Line target     | Line 900 → `$0D1A` |
| `$02A8`     | `$0AA9` | `00`          | Line terminator | `$00`              |

### Line 130

| File offset | Address | Bytes                              | Field                                 | Value     |
| ----------- | ------- | ---------------------------------- | ------------------------------------- | --------- |
| `$02A9`     | `$0AAA` | `BF 0A`                            | Next line                             | `$0ABF`   |
| `$02AB`     | `$0AAC` | `82 00`                            | Line number                           | 130       |
| `$02AD`     | `$0AAE` | `89`                               | Keyword                               | `TEXT`    |
| `$02AE`     | `$0AAF` | `3A`                               | Statement separator                   | `:`       |
| `$02AF`     | `$0AB0` | `AF`                               | Keyword                               | `&`       |
| `$02B0`     | `$0AB1` | `30 2C 30 2C 31 35 2C 30 2C 22 22` | Ampersand arguments (original tokens) | See bytes |
| `$02BB`     | `$0ABC` | `3A`                               | Statement separator                   | `:`       |
| `$02BC`     | `$0ABD` | `97`                               | Keyword                               | `HOME`    |
| `$02BD`     | `$0ABE` | `00`                               | Line terminator                       | `$00`     |

### Line 135

| File offset | Address | Bytes                                                                                                            | Field                                 | Value     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | ------------------------------------- | --------- |
| `$02BE`     | `$0ABF` | `EA 0A`                                                                                                          | Next line                             | `$0AEA`   |
| `$02C0`     | `$0AC1` | `87 00`                                                                                                          | Line number                           | 135       |
| `$02C2`     | `$0AC3` | `AF`                                                                                                             | Keyword                               | `&`       |
| `$02C3`     | `$0AC4` | `30 2C 30 2C 54 42 2C 34 30 2C 22 20 56 4D 36 35 30 32 20 2F 2F 65 3A 20 74 68 65 20 65 78 61 6D 70 6C 65 73 22` | Ampersand arguments (original tokens) | See bytes |
| `$02E8`     | `$0AE9` | `00`                                                                                                             | Line terminator                       | `$00`     |

### Line 160

| File offset | Address | Bytes                                                                                                                        | Field               | Value                                                 |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | ------------------- | ----------------------------------------------------- |
| `$02E9`     | `$0AEA` | `29 0B`                                                                                                                      | Next line           | `$0B29`                                               |
| `$02EB`     | `$0AEC` | `A0 00`                                                                                                                      | Line number         | 160                                                   |
| `$02ED`     | `$0AEE` | `AD`                                                                                                                         | Keyword             | `IF`                                                  |
| `$02EE`     | `$0AEF` | `EE 04`                                                                                                                      | Variable reference  | REAL slot 4 (`SL`)                                    |
| `$02F0`     | `$0AF1` | `D0`                                                                                                                         | Keyword             | `=`                                                   |
| `$02F1`     | `$0AF2` | `EB 00`                                                                                                                      | 8-bit integer       | 0                                                     |
| `$02F3`     | `$0AF4` | `C4`                                                                                                                         | Keyword             | `THEN`                                                |
| `$02F4`     | `$0AF5` | `A2`                                                                                                                         | Keyword             | `VTAB`                                                |
| `$02F5`     | `$0AF6` | `EB 17`                                                                                                                      | 8-bit integer       | 23                                                    |
| `$02F7`     | `$0AF8` | `3A`                                                                                                                         | Statement separator | `:`                                                   |
| `$02F8`     | `$0AF9` | `96`                                                                                                                         | Keyword             | `HTAB`                                                |
| `$02F9`     | `$0AFA` | `EB 01`                                                                                                                      | 8-bit integer       | 1                                                     |
| `$02FB`     | `$0AFC` | `3A`                                                                                                                         | Statement separator | `:`                                                   |
| `$02FC`     | `$0AFD` | `BA`                                                                                                                         | Keyword             | `PRINT`                                               |
| `$02FD`     | `$0AFE` | `F5 27 4E 6F 20 76 69 64 65 6F 20 63 61 72 64 3A 20 6F 6E 6C 79 20 49 4D 55 2E 54 49 4D 45 52 2C 20 50 4C 41 59 2E 4D 4F 44` | String literal      | 39 bytes, `"No video card: only IMU.TIMER, PLAY.MOD"` |
| `$0326`     | `$0B27` | `3B`                                                                                                                         | Character           | `";"`                                                 |
| `$0327`     | `$0B28` | `00`                                                                                                                         | Line terminator     | `$00`                                                 |

### Line 170

| File offset | Address | Bytes                                                                                                                                                         | Field                                 | Value     |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------- | --------- |
| `$0328`     | `$0B29` | `63 0B`                                                                                                                                                       | Next line                             | `$0B63`   |
| `$032A`     | `$0B2B` | `AA 00`                                                                                                                                                       | Line number                           | 170       |
| `$032C`     | `$0B2D` | `AF`                                                                                                                                                          | Keyword                               | `&`       |
| `$032D`     | `$0B2E` | `32 33 2C 30 2C 4B 42 2C 34 30 2C 22 20 41 72 72 6F 77 73 3A 20 63 68 6F 6F 73 65 20 20 52 65 74 75 72 6E 3A 20 72 75 6E 20 20 45 73 63 3A 20 71 75 69 74 22` | Ampersand arguments (original tokens) | See bytes |
| `$0361`     | `$0B62` | `00`                                                                                                                                                          | Line terminator                       | `$00`     |

### Line 180

| File offset | Address | Bytes         | Field                                 | Value     |
| ----------- | ------- | ------------- | ------------------------------------- | --------- |
| `$0362`     | `$0B63` | `6D 0B`       | Next line                             | `$0B6D`   |
| `$0364`     | `$0B65` | `B4 00`       | Line number                           | 180       |
| `$0366`     | `$0B67` | `AF`          | Keyword                               | `&`       |
| `$0367`     | `$0B68` | `4D 53 2C 30` | Ampersand arguments (original tokens) | See bytes |
| `$036B`     | `$0B6C` | `00`          | Line terminator                       | `$00`     |

### Line 200

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$036C`     | `$0B6D` | `72 0B` | Next line       | `$0B72` |
| `$036E`     | `$0B6F` | `C8 00` | Line number     | 200     |
| `$0370`     | `$0B71` | `00`    | Line terminator | `$00`   |

### Line 210

| File offset | Address | Bytes   | Field               | Value             |
| ----------- | ------- | ------- | ------------------- | ----------------- |
| `$0371`     | `$0B72` | `89 0B` | Next line           | `$0B89`           |
| `$0373`     | `$0B74` | `D2 00` | Line number         | 210               |
| `$0375`     | `$0B76` | `BE`    | Keyword             | `GET`             |
| `$0376`     | `$0B77` | `F0 03` | Variable reference  | STR slot 3 (`K$`) |
| `$0378`     | `$0B79` | `3A`    | Statement separator | `:`               |
| `$0379`     | `$0B7A` | `EE 03` | Variable reference  | REAL slot 3 (`K`) |
| `$037B`     | `$0B7C` | `D0`    | Keyword             | `=`               |
| `$037C`     | `$0B7D` | `E6`    | Keyword             | `ASC`             |
| `$037D`     | `$0B7E` | `28`    | Character           | `"("`             |
| `$037E`     | `$0B7F` | `F0 03` | Variable reference  | STR slot 3 (`K$`) |
| `$0380`     | `$0B81` | `29`    | Character           | `")"`             |
| `$0381`     | `$0B82` | `3A`    | Statement separator | `:`               |
| `$0382`     | `$0B83` | `EE 06` | Variable reference  | REAL slot 6 (`O`) |
| `$0384`     | `$0B85` | `D0`    | Keyword             | `=`               |
| `$0385`     | `$0B86` | `EE 00` | Variable reference  | REAL slot 0 (`S`) |
| `$0387`     | `$0B88` | `00`    | Line terminator     | `$00`             |

### Line 220

| File offset | Address | Bytes   | Field               | Value             |
| ----------- | ------- | ------- | ------------------- | ----------------- |
| `$0388`     | `$0B89` | `B0 0B` | Next line           | `$0BB0`           |
| `$038A`     | `$0B8B` | `DC 00` | Line number         | 220               |
| `$038C`     | `$0B8D` | `AD`    | Keyword             | `IF`              |
| `$038D`     | `$0B8E` | `EE 03` | Variable reference  | REAL slot 3 (`K`) |
| `$038F`     | `$0B90` | `D0`    | Keyword             | `=`               |
| `$0390`     | `$0B91` | `EB 0B` | 8-bit integer       | 11                |
| `$0392`     | `$0B93` | `CE`    | Keyword             | `OR`              |
| `$0393`     | `$0B94` | `EE 03` | Variable reference  | REAL slot 3 (`K`) |
| `$0395`     | `$0B96` | `D0`    | Keyword             | `=`               |
| `$0396`     | `$0B97` | `EB 08` | 8-bit integer       | 8                 |
| `$0398`     | `$0B99` | `C4`    | Keyword             | `THEN`            |
| `$0399`     | `$0B9A` | `EE 00` | Variable reference  | REAL slot 0 (`S`) |
| `$039B`     | `$0B9C` | `D0`    | Keyword             | `=`               |
| `$039C`     | `$0B9D` | `EE 00` | Variable reference  | REAL slot 0 (`S`) |
| `$039E`     | `$0B9F` | `C9`    | Keyword             | `-`               |
| `$039F`     | `$0BA0` | `EB 01` | 8-bit integer       | 1                 |
| `$03A1`     | `$0BA2` | `3A`    | Statement separator | `:`               |
| `$03A2`     | `$0BA3` | `AD`    | Keyword             | `IF`              |
| `$03A3`     | `$0BA4` | `EE 00` | Variable reference  | REAL slot 0 (`S`) |
| `$03A5`     | `$0BA6` | `D1`    | Keyword             | `<`               |
| `$03A6`     | `$0BA7` | `EB 01` | 8-bit integer       | 1                 |
| `$03A8`     | `$0BA9` | `C4`    | Keyword             | `THEN`            |
| `$03A9`     | `$0BAA` | `EE 00` | Variable reference  | REAL slot 0 (`S`) |
| `$03AB`     | `$0BAC` | `D0`    | Keyword             | `=`               |
| `$03AC`     | `$0BAD` | `EE 02` | Variable reference  | REAL slot 2 (`N`) |
| `$03AE`     | `$0BAF` | `00`    | Line terminator     | `$00`             |

### Line 230

| File offset | Address | Bytes   | Field               | Value             |
| ----------- | ------- | ------- | ------------------- | ----------------- |
| `$03AF`     | `$0BB0` | `D7 0B` | Next line           | `$0BD7`           |
| `$03B1`     | `$0BB2` | `E6 00` | Line number         | 230               |
| `$03B3`     | `$0BB4` | `AD`    | Keyword             | `IF`              |
| `$03B4`     | `$0BB5` | `EE 03` | Variable reference  | REAL slot 3 (`K`) |
| `$03B6`     | `$0BB7` | `D0`    | Keyword             | `=`               |
| `$03B7`     | `$0BB8` | `EB 0A` | 8-bit integer       | 10                |
| `$03B9`     | `$0BBA` | `CE`    | Keyword             | `OR`              |
| `$03BA`     | `$0BBB` | `EE 03` | Variable reference  | REAL slot 3 (`K`) |
| `$03BC`     | `$0BBD` | `D0`    | Keyword             | `=`               |
| `$03BD`     | `$0BBE` | `EB 15` | 8-bit integer       | 21                |
| `$03BF`     | `$0BC0` | `C4`    | Keyword             | `THEN`            |
| `$03C0`     | `$0BC1` | `EE 00` | Variable reference  | REAL slot 0 (`S`) |
| `$03C2`     | `$0BC3` | `D0`    | Keyword             | `=`               |
| `$03C3`     | `$0BC4` | `EE 00` | Variable reference  | REAL slot 0 (`S`) |
| `$03C5`     | `$0BC6` | `C8`    | Keyword             | `+`               |
| `$03C6`     | `$0BC7` | `EB 01` | 8-bit integer       | 1                 |
| `$03C8`     | `$0BC9` | `3A`    | Statement separator | `:`               |
| `$03C9`     | `$0BCA` | `AD`    | Keyword             | `IF`              |
| `$03CA`     | `$0BCB` | `EE 00` | Variable reference  | REAL slot 0 (`S`) |
| `$03CC`     | `$0BCD` | `CF`    | Keyword             | `>`               |
| `$03CD`     | `$0BCE` | `EE 02` | Variable reference  | REAL slot 2 (`N`) |
| `$03CF`     | `$0BD0` | `C4`    | Keyword             | `THEN`            |
| `$03D0`     | `$0BD1` | `EE 00` | Variable reference  | REAL slot 0 (`S`) |
| `$03D2`     | `$0BD3` | `D0`    | Keyword             | `=`               |
| `$03D3`     | `$0BD4` | `EB 01` | 8-bit integer       | 1                 |
| `$03D5`     | `$0BD6` | `00`    | Line terminator     | `$00`             |

### Line 240

| File offset | Address | Bytes         | Field              | Value              |
| ----------- | ------- | ------------- | ------------------ | ------------------ |
| `$03D6`     | `$0BD7` | `E8 0B`       | Next line          | `$0BE8`            |
| `$03D8`     | `$0BD9` | `F0 00`       | Line number        | 240                |
| `$03DA`     | `$0BDB` | `AD`          | Keyword            | `IF`               |
| `$03DB`     | `$0BDC` | `EE 03`       | Variable reference | REAL slot 3 (`K`)  |
| `$03DD`     | `$0BDE` | `D0`          | Keyword            | `=`                |
| `$03DE`     | `$0BDF` | `EB 0D`       | 8-bit integer      | 13                 |
| `$03E0`     | `$0BE1` | `C4`          | Keyword            | `THEN`             |
| `$03E1`     | `$0BE2` | `AB`          | Keyword            | `GOTO`             |
| `$03E2`     | `$0BE3` | `28 0C F4 01` | Line target        | Line 500 → `$0C28` |
| `$03E6`     | `$0BE7` | `00`          | Line terminator    | `$00`              |

### Line 250

| File offset | Address | Bytes      | Field               | Value              |
| ----------- | ------- | ---------- | ------------------- | ------------------ |
| `$03E7`     | `$0BE8` | `0C 0C`    | Next line           | `$0C0C`            |
| `$03E9`     | `$0BEA` | `FA 00`    | Line number         | 250                |
| `$03EB`     | `$0BEC` | `AD`       | Keyword             | `IF`               |
| `$03EC`     | `$0BED` | `EE 03`    | Variable reference  | REAL slot 3 (`K`)  |
| `$03EE`     | `$0BEF` | `D0`       | Keyword             | `=`                |
| `$03EF`     | `$0BF0` | `EB 1B`    | 8-bit integer       | 27                 |
| `$03F1`     | `$0BF2` | `C4`       | Keyword             | `THEN`             |
| `$03F2`     | `$0BF3` | `B9`       | Keyword             | `POKE`             |
| `$03F3`     | `$0BF4` | `EC CF 03` | 16-bit integer      | 975                |
| `$03F6`     | `$0BF7` | `2C`       | Character           | `","`              |
| `$03F7`     | `$0BF8` | `EE 00`    | Variable reference  | REAL slot 0 (`S`)  |
| `$03F9`     | `$0BFA` | `3A`       | Statement separator | `:`                |
| `$03FA`     | `$0BFB` | `B9`       | Keyword             | `POKE`             |
| `$03FB`     | `$0BFC` | `EC 0E C0` | 16-bit integer      | 49166              |
| `$03FE`     | `$0BFF` | `2C`       | Character           | `","`              |
| `$03FF`     | `$0C00` | `EB 00`    | 8-bit integer       | 0                  |
| `$0401`     | `$0C02` | `3A`       | Statement separator | `:`                |
| `$0402`     | `$0C03` | `BA`       | Keyword             | `PRINT`            |
| `$0403`     | `$0C04` | `F0 04`    | Variable reference  | STR slot 4 (`CR$`) |
| `$0405`     | `$0C06` | `3B`       | Character           | `";"`              |
| `$0406`     | `$0C07` | `3A`       | Statement separator | `:`                |
| `$0407`     | `$0C08` | `97`       | Keyword             | `HOME`             |
| `$0408`     | `$0C09` | `3A`       | Statement separator | `:`                |
| `$0409`     | `$0C0A` | `80`       | Keyword             | `END`              |
| `$040A`     | `$0C0B` | `00`       | Line terminator     | `$00`              |

### Line 260

| File offset | Address | Bytes         | Field                                 | Value             |
| ----------- | ------- | ------------- | ------------------------------------- | ----------------- |
| `$040B`     | `$0C0C` | `1E 0C`       | Next line                             | `$0C1E`           |
| `$040D`     | `$0C0E` | `04 01`       | Line number                           | 260               |
| `$040F`     | `$0C10` | `AD`          | Keyword                               | `IF`              |
| `$0410`     | `$0C11` | `EE 00`       | Variable reference                    | REAL slot 0 (`S`) |
| `$0412`     | `$0C13` | `D1`          | Keyword                               | `<`               |
| `$0413`     | `$0C14` | `CF`          | Keyword                               | `>`               |
| `$0414`     | `$0C15` | `EE 06`       | Variable reference                    | REAL slot 6 (`O`) |
| `$0416`     | `$0C17` | `C4`          | Keyword                               | `THEN`            |
| `$0417`     | `$0C18` | `AF`          | Keyword                               | `&`               |
| `$0418`     | `$0C19` | `4D 53 2C 4F` | Ampersand arguments (original tokens) | See bytes         |
| `$041C`     | `$0C1D` | `00`          | Line terminator                       | `$00`             |

### Line 270

| File offset | Address | Bytes         | Field           | Value              |
| ----------- | ------- | ------------- | --------------- | ------------------ |
| `$041D`     | `$0C1E` | `28 0C`       | Next line       | `$0C28`            |
| `$041F`     | `$0C20` | `0E 01`       | Line number     | 270                |
| `$0421`     | `$0C22` | `AB`          | Keyword         | `GOTO`             |
| `$0422`     | `$0C23` | `72 0B D2 00` | Line target     | Line 210 → `$0B72` |
| `$0426`     | `$0C27` | `00`          | Line terminator | `$00`              |

### Line 500

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0427`     | `$0C28` | `2D 0C` | Next line       | `$0C2D` |
| `$0429`     | `$0C2A` | `F4 01` | Line number     | 500     |
| `$042B`     | `$0C2C` | `00`    | Line terminator | `$00`   |

### Line 510

| File offset | Address | Bytes                                    | Field               | Value                     |
| ----------- | ------- | ---------------------------------------- | ------------------- | ------------------------- |
| `$042C`     | `$0C2D` | `61 0C`                                  | Next line           | `$0C61`                   |
| `$042E`     | `$0C2F` | `FE 01`                                  | Line number         | 510                       |
| `$0430`     | `$0C31` | `B9`                                     | Keyword             | `POKE`                    |
| `$0431`     | `$0C32` | `EC CF 03`                               | 16-bit integer      | 975                       |
| `$0434`     | `$0C35` | `2C`                                     | Character           | `","`                     |
| `$0435`     | `$0C36` | `EE 00`                                  | Variable reference  | REAL slot 0 (`S`)         |
| `$0437`     | `$0C38` | `3A`                                     | Statement separator | `:`                       |
| `$0438`     | `$0C39` | `B9`                                     | Keyword             | `POKE`                    |
| `$0439`     | `$0C3A` | `EC 0E C0`                               | 16-bit integer      | 49166                     |
| `$043C`     | `$0C3D` | `2C`                                     | Character           | `","`                     |
| `$043D`     | `$0C3E` | `EB 00`                                  | 8-bit integer       | 0                         |
| `$043F`     | `$0C40` | `3A`                                     | Statement separator | `:`                       |
| `$0440`     | `$0C41` | `BA`                                     | Keyword             | `PRINT`                   |
| `$0441`     | `$0C42` | `F0 04`                                  | Variable reference  | STR slot 4 (`CR$`)        |
| `$0443`     | `$0C44` | `3B`                                     | Character           | `";"`                     |
| `$0444`     | `$0C45` | `3A`                                     | Statement separator | `:`                       |
| `$0445`     | `$0C46` | `89`                                     | Keyword             | `TEXT`                    |
| `$0446`     | `$0C47` | `3A`                                     | Statement separator | `:`                       |
| `$0447`     | `$0C48` | `AD`                                     | Keyword             | `IF`                      |
| `$0448`     | `$0C49` | `F3 00`                                  | Variable reference  | STR array slot 0 (`F$`)   |
| `$044A`     | `$0C4B` | `28`                                     | Character           | `"("`                     |
| `$044B`     | `$0C4C` | `EE 00`                                  | Variable reference  | REAL slot 0 (`S`)         |
| `$044D`     | `$0C4E` | `29`                                     | Character           | `")"`                     |
| `$044E`     | `$0C4F` | `D1`                                     | Keyword             | `<`                       |
| `$044F`     | `$0C50` | `CF`                                     | Keyword             | `>`                       |
| `$0450`     | `$0C51` | `F5 0B 53 43 52 4F 4C 4C 2E 54 45 58 54` | String literal      | 11 bytes, `"SCROLL.TEXT"` |
| `$045D`     | `$0C5E` | `C4`                                     | Keyword             | `THEN`                    |
| `$045E`     | `$0C5F` | `97`                                     | Keyword             | `HOME`                    |
| `$045F`     | `$0C60` | `00`                                     | Line terminator     | `$00`                     |

### Line 520

| File offset | Address | Bytes                                          | Field               | Value                       |
| ----------- | ------- | ---------------------------------------------- | ------------------- | --------------------------- |
| `$0460`     | `$0C61` | `98 0C`                                        | Next line           | `$0C98`                     |
| `$0462`     | `$0C63` | `08 02`                                        | Line number         | 520                         |
| `$0464`     | `$0C65` | `AD`                                           | Keyword             | `IF`                        |
| `$0465`     | `$0C66` | `F1 00`                                        | Variable reference  | REAL array slot 0 (`K`)     |
| `$0467`     | `$0C68` | `28`                                           | Character           | `"("`                       |
| `$0468`     | `$0C69` | `EE 00`                                        | Variable reference  | REAL slot 0 (`S`)           |
| `$046A`     | `$0C6B` | `29`                                           | Character           | `")"`                       |
| `$046B`     | `$0C6C` | `D0`                                           | Keyword             | `=`                         |
| `$046C`     | `$0C6D` | `EB 01`                                        | 8-bit integer       | 1                           |
| `$046E`     | `$0C6F` | `C4`                                           | Keyword             | `THEN`                      |
| `$046F`     | `$0C70` | `BA`                                           | Keyword             | `PRINT`                     |
| `$0470`     | `$0C71` | `F0 00`                                        | Variable reference  | STR slot 0 (`D$`)           |
| `$0472`     | `$0C73` | `F5 07 50 52 45 46 49 58 20`                   | String literal      | 7 bytes, `"PREFIX "`        |
| `$047B`     | `$0C7C` | `F0 02`                                        | Variable reference  | STR slot 2 (`V$`)           |
| `$047D`     | `$0C7E` | `3A`                                           | Statement separator | `:`                         |
| `$047E`     | `$0C7F` | `BA`                                           | Keyword             | `PRINT`                     |
| `$047F`     | `$0C80` | `F0 00`                                        | Variable reference  | STR slot 0 (`D$`)           |
| `$0481`     | `$0C82` | `F5 0D 52 55 4E 20 45 58 41 4D 50 4C 45 53 2F` | String literal      | 13 bytes, `"RUN EXAMPLES/"` |
| `$0490`     | `$0C91` | `F3 00`                                        | Variable reference  | STR array slot 0 (`F$`)     |
| `$0492`     | `$0C93` | `28`                                           | Character           | `"("`                       |
| `$0493`     | `$0C94` | `EE 00`                                        | Variable reference  | REAL slot 0 (`S`)           |
| `$0495`     | `$0C96` | `29`                                           | Character           | `")"`                       |
| `$0496`     | `$0C97` | `00`                                           | Line terminator     | `$00`                       |

### Line 530

| File offset | Address | Bytes                        | Field               | Value                   |
| ----------- | ------- | ---------------------------- | ------------------- | ----------------------- |
| `$0497`     | `$0C98` | `C6 0C`                      | Next line           | `$0CC6`                 |
| `$0499`     | `$0C9A` | `12 02`                      | Line number         | 530                     |
| `$049B`     | `$0C9C` | `AD`                         | Keyword             | `IF`                    |
| `$049C`     | `$0C9D` | `F1 00`                      | Variable reference  | REAL array slot 0 (`K`) |
| `$049E`     | `$0C9F` | `28`                         | Character           | `"("`                   |
| `$049F`     | `$0CA0` | `EE 00`                      | Variable reference  | REAL slot 0 (`S`)       |
| `$04A1`     | `$0CA2` | `29`                         | Character           | `")"`                   |
| `$04A2`     | `$0CA3` | `D0`                         | Keyword             | `=`                     |
| `$04A3`     | `$0CA4` | `EB 02`                      | 8-bit integer       | 2                       |
| `$04A5`     | `$0CA6` | `C4`                         | Keyword             | `THEN`                  |
| `$04A6`     | `$0CA7` | `BA`                         | Keyword             | `PRINT`                 |
| `$04A7`     | `$0CA8` | `F0 00`                      | Variable reference  | STR slot 0 (`D$`)       |
| `$04A9`     | `$0CAA` | `F5 07 50 52 45 46 49 58 20` | String literal      | 7 bytes, `"PREFIX "`    |
| `$04B2`     | `$0CB3` | `F0 02`                      | Variable reference  | STR slot 2 (`V$`)       |
| `$04B4`     | `$0CB5` | `3A`                         | Statement separator | `:`                     |
| `$04B5`     | `$0CB6` | `BA`                         | Keyword             | `PRINT`                 |
| `$04B6`     | `$0CB7` | `F0 00`                      | Variable reference  | STR slot 0 (`D$`)       |
| `$04B8`     | `$0CB9` | `F5 04 52 55 4E 20`          | String literal      | 4 bytes, `"RUN "`       |
| `$04BE`     | `$0CBF` | `F3 00`                      | Variable reference  | STR array slot 0 (`F$`) |
| `$04C0`     | `$0CC1` | `28`                         | Character           | `"("`                   |
| `$04C1`     | `$0CC2` | `EE 00`                      | Variable reference  | REAL slot 0 (`S`)       |
| `$04C3`     | `$0CC4` | `29`                         | Character           | `")"`                   |
| `$04C4`     | `$0CC5` | `00`                         | Line terminator     | `$00`                   |

### Line 540

| File offset | Address | Bytes                  | Field              | Value                   |
| ----------- | ------- | ---------------------- | ------------------ | ----------------------- |
| `$04C5`     | `$0CC6` | `DB 0C`                | Next line          | `$0CDB`                 |
| `$04C7`     | `$0CC8` | `1C 02`                | Line number        | 540                     |
| `$04C9`     | `$0CCA` | `BA`                   | Keyword            | `PRINT`                 |
| `$04CA`     | `$0CCB` | `F0 00`                | Variable reference | STR slot 0 (`D$`)       |
| `$04CC`     | `$0CCD` | `F5 05 42 52 55 4E 20` | String literal     | 5 bytes, `"BRUN "`      |
| `$04D3`     | `$0CD4` | `F3 00`                | Variable reference | STR array slot 0 (`F$`) |
| `$04D5`     | `$0CD6` | `28`                   | Character          | `"("`                   |
| `$04D6`     | `$0CD7` | `EE 00`                | Variable reference | REAL slot 0 (`S`)       |
| `$04D8`     | `$0CD9` | `29`                   | Character          | `")"`                   |
| `$04D9`     | `$0CDA` | `00`                   | Line terminator    | `$00`                   |

### Line 550

| File offset | Address | Bytes                     | Field               | Value                   |
| ----------- | ------- | ------------------------- | ------------------- | ----------------------- |
| `$04DA`     | `$0CDB` | `02 0D`                   | Next line           | `$0D02`                 |
| `$04DC`     | `$0CDD` | `26 02`                   | Line number         | 550                     |
| `$04DE`     | `$0CDF` | `AD`                      | Keyword             | `IF`                    |
| `$04DF`     | `$0CE0` | `F3 00`                   | Variable reference  | STR array slot 0 (`F$`) |
| `$04E1`     | `$0CE2` | `28`                      | Character           | `"("`                   |
| `$04E2`     | `$0CE3` | `EE 00`                   | Variable reference  | REAL slot 0 (`S`)       |
| `$04E4`     | `$0CE5` | `29`                      | Character           | `")"`                   |
| `$04E5`     | `$0CE6` | `D0`                      | Keyword             | `=`                     |
| `$04E6`     | `$0CE7` | `F5 06 45 58 50 41 4E 44` | String literal      | 6 bytes, `"EXPAND"`     |
| `$04EE`     | `$0CEF` | `C4`                      | Keyword             | `THEN`                  |
| `$04EF`     | `$0CF0` | `BE`                      | Keyword             | `GET`                   |
| `$04F0`     | `$0CF1` | `F0 03`                   | Variable reference  | STR slot 3 (`K$`)       |
| `$04F2`     | `$0CF3` | `3A`                      | Statement separator | `:`                     |
| `$04F3`     | `$0CF4` | `B9`                      | Keyword             | `POKE`                  |
| `$04F4`     | `$0CF5` | `EC 80 C0`                | 16-bit integer      | 49280                   |
| `$04F7`     | `$0CF8` | `C8`                      | Keyword             | `+`                     |
| `$04F8`     | `$0CF9` | `EE 04`                   | Variable reference  | REAL slot 4 (`SL`)      |
| `$04FA`     | `$0CFB` | `CA`                      | Keyword             | `*`                     |
| `$04FB`     | `$0CFC` | `EB 10`                   | 8-bit integer       | 16                      |
| `$04FD`     | `$0CFE` | `2C`                      | Character           | `","`                   |
| `$04FE`     | `$0CFF` | `EB 00`                   | 8-bit integer       | 0                       |
| `$0500`     | `$0D01` | `00`                      | Line terminator     | `$00`                   |

### Line 560

| File offset | Address | Bytes               | Field               | Value             |
| ----------- | ------- | ------------------- | ------------------- | ----------------- |
| `$0501`     | `$0D02` | `1A 0D`             | Next line           | `$0D1A`           |
| `$0503`     | `$0D04` | `30 02`             | Line number         | 560               |
| `$0505`     | `$0D06` | `89`                | Keyword             | `TEXT`            |
| `$0506`     | `$0D07` | `3A`                | Statement separator | `:`               |
| `$0507`     | `$0D08` | `BA`                | Keyword             | `PRINT`           |
| `$0508`     | `$0D09` | `F0 00`             | Variable reference  | STR slot 0 (`D$`) |
| `$050A`     | `$0D0B` | `F5 04 52 55 4E 20` | String literal      | 4 bytes, `"RUN "` |
| `$0510`     | `$0D11` | `F0 02`             | Variable reference  | STR slot 2 (`V$`) |
| `$0512`     | `$0D13` | `F5 04 44 45 4D 4F` | String literal      | 4 bytes, `"DEMO"` |
| `$0518`     | `$0D19` | `00`                | Line terminator     | `$00`             |

### Line 900

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0519`     | `$0D1A` | `1F 0D` | Next line       | `$0D1F` |
| `$051B`     | `$0D1C` | `84 03` | Line number     | 900     |
| `$051D`     | `$0D1E` | `00`    | Line terminator | `$00`   |

### Line 910

| File offset | Address | Bytes                              | Field               | Value                   |
| ----------- | ------- | ---------------------------------- | ------------------- | ----------------------- |
| `$051E`     | `$0D1F` | `70 0D`                            | Next line           | `$0D70`                 |
| `$0520`     | `$0D21` | `8E 03`                            | Line number         | 910                     |
| `$0522`     | `$0D23` | `EE 08`                            | Variable reference  | REAL slot 8 (`E`)       |
| `$0524`     | `$0D25` | `D0`                               | Keyword             | `=`                     |
| `$0525`     | `$0D26` | `E2`                               | Keyword             | `PEEK`                  |
| `$0526`     | `$0D27` | `28`                               | Character           | `"("`                   |
| `$0527`     | `$0D28` | `EB DE`                            | 8-bit integer       | 222                     |
| `$0529`     | `$0D2A` | `29`                               | Character           | `")"`                   |
| `$052A`     | `$0D2B` | `3A`                               | Statement separator | `:`                     |
| `$052B`     | `$0D2C` | `B9`                               | Keyword             | `POKE`                  |
| `$052C`     | `$0D2D` | `EB D8`                            | 8-bit integer       | 216                     |
| `$052E`     | `$0D2F` | `2C`                               | Character           | `","`                   |
| `$052F`     | `$0D30` | `EB 00`                            | 8-bit integer       | 0                       |
| `$0531`     | `$0D32` | `3A`                               | Statement separator | `:`                     |
| `$0532`     | `$0D33` | `B9`                               | Keyword             | `POKE`                  |
| `$0533`     | `$0D34` | `EC 0E C0`                         | 16-bit integer      | 49166                   |
| `$0536`     | `$0D37` | `2C`                               | Character           | `","`                   |
| `$0537`     | `$0D38` | `EB 00`                            | 8-bit integer       | 0                       |
| `$0539`     | `$0D3A` | `3A`                               | Statement separator | `:`                     |
| `$053A`     | `$0D3B` | `BA`                               | Keyword             | `PRINT`                 |
| `$053B`     | `$0D3C` | `F0 00`                            | Variable reference  | STR slot 0 (`D$`)       |
| `$053D`     | `$0D3E` | `F5 07 50 52 45 46 49 58 20`       | String literal      | 7 bytes, `"PREFIX "`    |
| `$0546`     | `$0D47` | `F0 01`                            | Variable reference  | STR slot 1 (`P$`)       |
| `$0548`     | `$0D49` | `3A`                               | Statement separator | `:`                     |
| `$0549`     | `$0D4A` | `BA`                               | Keyword             | `PRINT`                 |
| `$054A`     | `$0D4B` | `F0 04`                            | Variable reference  | STR slot 4 (`CR$`)      |
| `$054C`     | `$0D4D` | `3B`                               | Character           | `";"`                   |
| `$054D`     | `$0D4E` | `3A`                               | Statement separator | `:`                     |
| `$054E`     | `$0D4F` | `89`                               | Keyword             | `TEXT`                  |
| `$054F`     | `$0D50` | `3A`                               | Statement separator | `:`                     |
| `$0550`     | `$0D51` | `97`                               | Keyword             | `HOME`                  |
| `$0551`     | `$0D52` | `3A`                               | Statement separator | `:`                     |
| `$0552`     | `$0D53` | `BA`                               | Keyword             | `PRINT`                 |
| `$0553`     | `$0D54` | `F5 06 45 72 72 6F 72 20`          | String literal      | 6 bytes, `"Error "`     |
| `$055B`     | `$0D5C` | `EE 08`                            | Variable reference  | REAL slot 8 (`E`)       |
| `$055D`     | `$0D5E` | `F5 09 20 72 75 6E 6E 69 6E 67 20` | String literal      | 9 bytes, `" running "`  |
| `$0568`     | `$0D69` | `F3 00`                            | Variable reference  | STR array slot 0 (`F$`) |
| `$056A`     | `$0D6B` | `28`                               | Character           | `"("`                   |
| `$056B`     | `$0D6C` | `EE 00`                            | Variable reference  | REAL slot 0 (`S`)       |
| `$056D`     | `$0D6E` | `29`                               | Character           | `")"`                   |
| `$056E`     | `$0D6F` | `00`                               | Line terminator     | `$00`                   |

### Line 920

| File offset | Address | Bytes                                             | Field              | Value                        |
| ----------- | ------- | ------------------------------------------------- | ------------------ | ---------------------------- |
| `$056F`     | `$0D70` | `8D 0D`                                           | Next line          | `$0D8D`                      |
| `$0571`     | `$0D72` | `98 03`                                           | Line number        | 920                          |
| `$0573`     | `$0D74` | `AD`                                              | Keyword            | `IF`                         |
| `$0574`     | `$0D75` | `EE 08`                                           | Variable reference | REAL slot 8 (`E`)            |
| `$0576`     | `$0D77` | `D0`                                              | Keyword            | `=`                          |
| `$0577`     | `$0D78` | `EB 06`                                           | 8-bit integer      | 6                            |
| `$0579`     | `$0D7A` | `C4`                                              | Keyword            | `THEN`                       |
| `$057A`     | `$0D7B` | `BA`                                              | Keyword            | `PRINT`                      |
| `$057B`     | `$0D7C` | `F5 0E 46 69 6C 65 20 6E 6F 74 20 66 6F 75 6E 64` | String literal     | 14 bytes, `"File not found"` |
| `$058B`     | `$0D8C` | `00`                                              | Line terminator    | `$00`                        |

### Line 930

| File offset | Address | Bytes                                                | Field               | Value                         |
| ----------- | ------- | ---------------------------------------------------- | ------------------- | ----------------------------- |
| `$058C`     | `$0D8D` | `AF 0D`                                              | Next line           | `$0DAF`                       |
| `$058E`     | `$0D8F` | `A2 03`                                              | Line number         | 930                           |
| `$0590`     | `$0D91` | `BA`                                                 | Keyword             | `PRINT`                       |
| `$0591`     | `$0D92` | `F5 0F 41 20 6B 65 79 3A 20 74 68 65 20 6D 65 6E 75` | String literal      | 15 bytes, `"A key: the menu"` |
| `$05A2`     | `$0DA3` | `3B`                                                 | Character           | `";"`                         |
| `$05A3`     | `$0DA4` | `3A`                                                 | Statement separator | `:`                           |
| `$05A4`     | `$0DA5` | `BE`                                                 | Keyword             | `GET`                         |
| `$05A5`     | `$0DA6` | `F0 03`                                              | Variable reference  | STR slot 3 (`K$`)             |
| `$05A7`     | `$0DA8` | `3A`                                                 | Statement separator | `:`                           |
| `$05A8`     | `$0DA9` | `AB`                                                 | Keyword             | `GOTO`                        |
| `$05A9`     | `$0DAA` | `9F 0A 78 00`                                        | Line target         | Line 120 → `$0A9F`            |
| `$05AD`     | `$0DAE` | `00`                                                 | Line terminator     | `$00`                         |

### Line 1000

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$05AE`     | `$0DAF` | `B4 0D` | Next line       | `$0DB4` |
| `$05B0`     | `$0DB1` | `E8 03` | Line number     | 1000    |
| `$05B2`     | `$0DB3` | `00`    | Line terminator | `$00`   |

### Line 1010

| File offset | Address | Bytes      | Field               | Value               |
| ----------- | ------- | ---------- | ------------------- | ------------------- |
| `$05B3`     | `$0DB4` | `09 0E`    | Next line           | `$0E09`             |
| `$05B5`     | `$0DB6` | `F2 03`    | Line number         | 1010                |
| `$05B7`     | `$0DB8` | `B9`       | Keyword             | `POKE`              |
| `$05B8`     | `$0DB9` | `EC 06 C0` | 16-bit integer      | 49158               |
| `$05BB`     | `$0DBC` | `2C`       | Character           | `","`               |
| `$05BC`     | `$0DBD` | `EB 00`    | 8-bit integer       | 0                   |
| `$05BE`     | `$0DBF` | `3A`       | Statement separator | `:`                 |
| `$05BF`     | `$0DC0` | `EE 04`    | Variable reference  | REAL slot 4 (`SL`)  |
| `$05C1`     | `$0DC2` | `D0`       | Keyword             | `=`                 |
| `$05C2`     | `$0DC3` | `EB 00`    | 8-bit integer       | 0                   |
| `$05C4`     | `$0DC5` | `3A`       | Statement separator | `:`                 |
| `$05C5`     | `$0DC6` | `81`       | Keyword             | `FOR`               |
| `$05C6`     | `$0DC7` | `EE 01`    | Variable reference  | REAL slot 1 (`I`)   |
| `$05C8`     | `$0DC9` | `D0`       | Keyword             | `=`                 |
| `$05C9`     | `$0DCA` | `EB 01`    | 8-bit integer       | 1                   |
| `$05CB`     | `$0DCC` | `C1`       | Keyword             | `TO`                |
| `$05CC`     | `$0DCD` | `EB 07`    | 8-bit integer       | 7                   |
| `$05CE`     | `$0DCF` | `3A`       | Statement separator | `:`                 |
| `$05CF`     | `$0DD0` | `EE 05`    | Variable reference  | REAL slot 5 (`B`)   |
| `$05D1`     | `$0DD2` | `D0`       | Keyword             | `=`                 |
| `$05D2`     | `$0DD3` | `EC 00 C0` | 16-bit integer      | 49152               |
| `$05D5`     | `$0DD6` | `C8`       | Keyword             | `+`                 |
| `$05D6`     | `$0DD7` | `EE 01`    | Variable reference  | REAL slot 1 (`I`)   |
| `$05D8`     | `$0DD9` | `CA`       | Keyword             | `*`                 |
| `$05D9`     | `$0DDA` | `EC 00 01` | 16-bit integer      | 256                 |
| `$05DC`     | `$0DDD` | `3A`       | Statement separator | `:`                 |
| `$05DD`     | `$0DDE` | `AD`       | Keyword             | `IF`                |
| `$05DE`     | `$0DDF` | `E2`       | Keyword             | `PEEK`              |
| `$05DF`     | `$0DE0` | `28`       | Character           | `"("`               |
| `$05E0`     | `$0DE1` | `EE 05`    | Variable reference  | REAL slot 5 (`B`)   |
| `$05E2`     | `$0DE3` | `C8`       | Keyword             | `+`                 |
| `$05E3`     | `$0DE4` | `EB F0`    | 8-bit integer       | 240                 |
| `$05E5`     | `$0DE6` | `29`       | Character           | `")"`               |
| `$05E6`     | `$0DE7` | `D0`       | Keyword             | `=`                 |
| `$05E7`     | `$0DE8` | `EB 56`    | 8-bit integer       | 86                  |
| `$05E9`     | `$0DEA` | `CD`       | Keyword             | `AND`               |
| `$05EA`     | `$0DEB` | `E2`       | Keyword             | `PEEK`              |
| `$05EB`     | `$0DEC` | `28`       | Character           | `"("`               |
| `$05EC`     | `$0DED` | `EE 05`    | Variable reference  | REAL slot 5 (`B`)   |
| `$05EE`     | `$0DEF` | `C8`       | Keyword             | `+`                 |
| `$05EF`     | `$0DF0` | `EB F1`    | 8-bit integer       | 241                 |
| `$05F1`     | `$0DF2` | `29`       | Character           | `")"`               |
| `$05F2`     | `$0DF3` | `D0`       | Keyword             | `=`                 |
| `$05F3`     | `$0DF4` | `EB 43`    | 8-bit integer       | 67                  |
| `$05F5`     | `$0DF6` | `C4`       | Keyword             | `THEN`              |
| `$05F6`     | `$0DF7` | `EE 04`    | Variable reference  | REAL slot 4 (`SL`)  |
| `$05F8`     | `$0DF9` | `D0`       | Keyword             | `=`                 |
| `$05F9`     | `$0DFA` | `EE 01`    | Variable reference  | REAL slot 1 (`I`)   |
| `$05FB`     | `$0DFC` | `3A`       | Statement separator | `:`                 |
| `$05FC`     | `$0DFD` | `EE 0A`    | Variable reference  | REAL slot 10 (`VC`) |
| `$05FE`     | `$0DFF` | `D0`       | Keyword             | `=`                 |
| `$05FF`     | `$0E00` | `E2`       | Keyword             | `PEEK`              |
| `$0600`     | `$0E01` | `28`       | Character           | `"("`               |
| `$0601`     | `$0E02` | `EE 05`    | Variable reference  | REAL slot 5 (`B`)   |
| `$0603`     | `$0E04` | `C8`       | Keyword             | `+`                 |
| `$0604`     | `$0E05` | `EB F2`    | 8-bit integer       | 242                 |
| `$0606`     | `$0E07` | `29`       | Character           | `")"`               |
| `$0607`     | `$0E08` | `00`       | Line terminator     | `$00`               |

### Line 1020

| File offset | Address | Bytes   | Field               | Value    |
| ----------- | ------- | ------- | ------------------- | -------- |
| `$0608`     | `$0E09` | `11 0E` | Next line           | `$0E11`  |
| `$060A`     | `$0E0B` | `FC 03` | Line number         | 1020     |
| `$060C`     | `$0E0D` | `82`    | Keyword             | `NEXT`   |
| `$060D`     | `$0E0E` | `3A`    | Statement separator | `:`      |
| `$060E`     | `$0E0F` | `B1`    | Keyword             | `RETURN` |
| `$060F`     | `$0E10` | `00`    | Line terminator     | `$00`    |

### Line 1100

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0610`     | `$0E11` | `16 0E` | Next line       | `$0E16` |
| `$0612`     | `$0E13` | `4C 04` | Line number     | 1100    |
| `$0614`     | `$0E15` | `00`    | Line terminator | `$00`   |

### Line 1105

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0615`     | `$0E16` | `1B 0E` | Next line       | `$0E1B` |
| `$0617`     | `$0E18` | `51 04` | Line number     | 1105    |
| `$0619`     | `$0E1A` | `00`    | Line terminator | `$00`   |

### Line 1110

| File offset | Address | Bytes   | Field               | Value               |
| ----------- | ------- | ------- | ------------------- | ------------------- |
| `$061A`     | `$0E1B` | `34 0E` | Next line           | `$0E34`             |
| `$061C`     | `$0E1D` | `56 04` | Line number         | 1110                |
| `$061E`     | `$0E1F` | `EE 09` | Variable reference  | REAL slot 9 (`CO`)  |
| `$0620`     | `$0E21` | `D0`    | Keyword             | `=`                 |
| `$0621`     | `$0E22` | `EE 04` | Variable reference  | REAL slot 4 (`SL`)  |
| `$0623`     | `$0E24` | `CF`    | Keyword             | `>`                 |
| `$0624`     | `$0E25` | `EB 00` | 8-bit integer       | 0                   |
| `$0626`     | `$0E27` | `CD`    | Keyword             | `AND`               |
| `$0627`     | `$0E28` | `EE 0A` | Variable reference  | REAL slot 10 (`VC`) |
| `$0629`     | `$0E2A` | `CF`    | Keyword             | `>`                 |
| `$062A`     | `$0E2B` | `EB 03` | 8-bit integer       | 3                   |
| `$062C`     | `$0E2D` | `3A`    | Statement separator | `:`                 |
| `$062D`     | `$0E2E` | `F0 04` | Variable reference  | STR slot 4 (`CR$`)  |
| `$062F`     | `$0E30` | `D0`    | Keyword             | `=`                 |
| `$0630`     | `$0E31` | `F5 00` | String literal      | 0 bytes, `""`       |
| `$0632`     | `$0E33` | `00`    | Line terminator     | `$00`               |

### Line 1115

| File offset | Address | Bytes                                          | Field               | Value                       |
| ----------- | ------- | ---------------------------------------------- | ------------------- | --------------------------- |
| `$0633`     | `$0E34` | `7C 0E`                                        | Next line           | `$0E7C`                     |
| `$0635`     | `$0E36` | `5B 04`                                        | Line number         | 1115                        |
| `$0637`     | `$0E38` | `BA`                                           | Keyword             | `PRINT`                     |
| `$0638`     | `$0E39` | `F0 00`                                        | Variable reference  | STR slot 0 (`D$`)           |
| `$063A`     | `$0E3B` | `F5 0D 42 4C 4F 41 44 20 4D 45 4E 55 2E 46 58` | String literal      | 13 bytes, `"BLOAD MENU.FX"` |
| `$0649`     | `$0E4A` | `3A`                                           | Statement separator | `:`                         |
| `$064A`     | `$0E4B` | `B9`                                           | Keyword             | `POKE`                      |
| `$064B`     | `$0E4C` | `EC 00 24`                                     | 16-bit integer      | 9216                        |
| `$064E`     | `$0E4F` | `2C`                                           | Character           | `","`                       |
| `$064F`     | `$0E50` | `28`                                           | Character           | `"("`                       |
| `$0650`     | `$0E51` | `EB C0`                                        | 8-bit integer       | 192                         |
| `$0652`     | `$0E53` | `C8`                                           | Keyword             | `+`                         |
| `$0653`     | `$0E54` | `EE 04`                                        | Variable reference  | REAL slot 4 (`SL`)          |
| `$0655`     | `$0E56` | `29`                                           | Character           | `")"`                       |
| `$0656`     | `$0E57` | `CA`                                           | Keyword             | `*`                         |
| `$0657`     | `$0E58` | `EE 09`                                        | Variable reference  | REAL slot 9 (`CO`)          |
| `$0659`     | `$0E5A` | `3A`                                           | Statement separator | `:`                         |
| `$065A`     | `$0E5B` | `B9`                                           | Keyword             | `POKE`                      |
| `$065B`     | `$0E5C` | `EC F5 03`                                     | 16-bit integer      | 1013                        |
| `$065E`     | `$0E5F` | `2C`                                           | Character           | `","`                       |
| `$065F`     | `$0E60` | `EB 4C`                                        | 8-bit integer       | 76                          |
| `$0661`     | `$0E62` | `3A`                                           | Statement separator | `:`                         |
| `$0662`     | `$0E63` | `B9`                                           | Keyword             | `POKE`                      |
| `$0663`     | `$0E64` | `EC F6 03`                                     | 16-bit integer      | 1014                        |
| `$0666`     | `$0E67` | `2C`                                           | Character           | `","`                       |
| `$0667`     | `$0E68` | `EB 01`                                        | 8-bit integer       | 1                           |
| `$0669`     | `$0E6A` | `3A`                                           | Statement separator | `:`                         |
| `$066A`     | `$0E6B` | `B9`                                           | Keyword             | `POKE`                      |
| `$066B`     | `$0E6C` | `EC F7 03`                                     | 16-bit integer      | 1015                        |
| `$066E`     | `$0E6F` | `2C`                                           | Character           | `","`                       |
| `$066F`     | `$0E70` | `EB 24`                                        | 8-bit integer       | 36                          |
| `$0671`     | `$0E72` | `3A`                                           | Statement separator | `:`                         |
| `$0672`     | `$0E73` | `AD`                                           | Keyword             | `IF`                        |
| `$0673`     | `$0E74` | `EE 09`                                        | Variable reference  | REAL slot 9 (`CO`)          |
| `$0675`     | `$0E76` | `D0`                                           | Keyword             | `=`                         |
| `$0676`     | `$0E77` | `EB 00`                                        | 8-bit integer       | 0                           |
| `$0678`     | `$0E79` | `C4`                                           | Keyword             | `THEN`                      |
| `$0679`     | `$0E7A` | `B1`                                           | Keyword             | `RETURN`                    |
| `$067A`     | `$0E7B` | `00`                                           | Line terminator     | `$00`                       |

### Line 1120

| File offset | Address | Bytes            | Field               | Value              |
| ----------- | ------- | ---------------- | ------------------- | ------------------ |
| `$067B`     | `$0E7C` | `A0 0E`          | Next line           | `$0EA0`            |
| `$067D`     | `$0E7E` | `60 04`          | Line number         | 1120               |
| `$067F`     | `$0E80` | `BA`             | Keyword             | `PRINT`            |
| `$0680`     | `$0E81` | `F0 00`          | Variable reference  | STR slot 0 (`D$`)  |
| `$0682`     | `$0E83` | `F5 03 50 52 23` | String literal      | 3 bytes, `"PR#"`   |
| `$0687`     | `$0E88` | `EE 04`          | Variable reference  | REAL slot 4 (`SL`) |
| `$0689`     | `$0E8A` | `3A`             | Statement separator | `:`                |
| `$068A`     | `$0E8B` | `F0 04`          | Variable reference  | STR slot 4 (`CR$`) |
| `$068C`     | `$0E8D` | `D0`             | Keyword             | `=`                |
| `$068D`     | `$0E8E` | `E7`             | Keyword             | `CHR$`             |
| `$068E`     | `$0E8F` | `28`             | Character           | `"("`              |
| `$068F`     | `$0E90` | `EB 03`          | 8-bit integer       | 3                  |
| `$0691`     | `$0E92` | `29`             | Character           | `")"`              |
| `$0692`     | `$0E93` | `C8`             | Keyword             | `+`                |
| `$0693`     | `$0E94` | `F5 01 30`       | String literal      | 1 bytes, `"0"`     |
| `$0696`     | `$0E97` | `C8`             | Keyword             | `+`                |
| `$0697`     | `$0E98` | `E7`             | Keyword             | `CHR$`             |
| `$0698`     | `$0E99` | `28`             | Character           | `"("`              |
| `$0699`     | `$0E9A` | `EB 7F`          | 8-bit integer       | 127                |
| `$069B`     | `$0E9C` | `29`             | Character           | `")"`              |
| `$069C`     | `$0E9D` | `3A`             | Statement separator | `:`                |
| `$069D`     | `$0E9E` | `B1`             | Keyword             | `RETURN`           |
| `$069E`     | `$0E9F` | `00`             | Line terminator     | `$00`              |

### Line 2000

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$069F`     | `$0EA0` | `A5 0E` | Next line       | `$0EA5` |
| `$06A1`     | `$0EA2` | `D0 07` | Line number     | 2000    |
| `$06A3`     | `$0EA4` | `00`    | Line terminator | `$00`   |

### Line 2001

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$06A4`     | `$0EA5` | `EF 0E`                                                                                                                | Next line       | `$0EEF`                                   |
| `$06A6`     | `$0EA7` | `D1 07`                                                                                                                | Line number     | 2001                                      |
| `$06A8`     | `$0EA9` | `83 EE 0E`                                                                                                             | DATA            | Ends at `$0EEE`                           |
| `$06AB`     | `$0EAC` | `F5 05 49 4E 54 52 4F`                                                                                                 | DATA item       | `"INTRO"`                                 |
| `$06B2`     | `$0EB3` | `EB 01`                                                                                                                | DATA item       | 1                                         |
| `$06B4`     | `$0EB5` | `F5 0F 44 65 6D 6F 73 63 65 6E 65 20 69 6E 74 72 6F`                                                                   | DATA item       | `"Demoscene intro"`                       |
| `$06C5`     | `$0EC6` | `F5 25 41 20 6C 6F 67 6F 2C 20 72 61 69 6E 62 6F 77 73 20 61 6E 64 20 6C 65 74 74 65 72 73 20 63 6F 6C 6F 75 72 65 64` | DATA item       | `"A logo, rainbows and letters coloured"` |
| `$06EC`     | `$0EED` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$06ED`     | `$0EEE` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2002

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$06EE`     | `$0EEF` | `50 0F`                                                                                                                   | Next line       | `$0F50`                                    |
| `$06F0`     | `$0EF1` | `D2 07`                                                                                                                   | Line number     | 2002                                       |
| `$06F2`     | `$0EF3` | `83 4F 0F`                                                                                                                | DATA            | Ends at `$0F4F`                            |
| `$06F5`     | `$0EF6` | `F5 26 62 79 20 70 61 6C 65 74 74 65 20 63 79 63 6C 69 6E 67 2C 20 61 20 73 69 6E 65 20 73 63 72 6F 6C 6C 65 72 20 6F 66` | DATA item       | `"by palette cycling, a sine scroller of"` |
| `$071D`     | `$0F1E` | `F5 23 73 70 72 69 74 65 73 2C 20 73 74 61 72 73 2C 20 61 20 4D 4F 44 20 61 6E 64 20 69 74 73 20 62 61 72 73 2E`          | DATA item       | `"sprites, stars, a MOD and its bars."`    |
| `$0742`     | `$0F43` | `F5 09 45 73 63 20 71 75 69 74 73`                                                                                        | DATA item       | `"Esc quits"`                              |
| `$074D`     | `$0F4E` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$074E`     | `$0F4F` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2003

| File offset | Address | Bytes                                                                                                               | Field           | Value                                    |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------- | --------------- | ---------------------------------------- |
| `$074F`     | `$0F50` | `9B 0F`                                                                                                             | Next line       | `$0F9B`                                  |
| `$0751`     | `$0F52` | `D3 07`                                                                                                             | Line number     | 2003                                     |
| `$0753`     | `$0F54` | `83 9A 0F`                                                                                                          | DATA            | Ends at `$0F9A`                          |
| `$0756`     | `$0F57` | `F5 07 43 59 43 4C 49 4E 47`                                                                                        | DATA item       | `"CYCLING"`                              |
| `$075F`     | `$0F60` | `EB 00`                                                                                                             | DATA item       | 0                                        |
| `$0761`     | `$0F62` | `F5 0F 50 61 6C 65 74 74 65 20 63 79 63 6C 69 6E 67`                                                                | DATA item       | `"Palette cycling"`                      |
| `$0772`     | `$0F73` | `F5 24 41 20 77 61 74 65 72 66 61 6C 6C 2C 20 61 20 6C 61 6B 65 2C 20 6C 61 76 61 20 61 6E 64 20 73 74 61 72 73 3A` | DATA item       | `"A waterfall, a lake, lava and stars:"` |
| `$0798`     | `$0F99` | `00`                                                                                                                | DATA terminator | `$00`                                    |
| `$0799`     | `$0F9A` | `00`                                                                                                                | Line terminator | `$00`                                    |

### Line 2004

| File offset | Address | Bytes                                                                                                                        | Field           | Value                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------- |
| `$079A`     | `$0F9B` | `02 10`                                                                                                                      | Next line       | `$1002`                                     |
| `$079C`     | `$0F9D` | `D4 07`                                                                                                                      | Line number     | 2004                                        |
| `$079E`     | `$0F9F` | `83 01 10`                                                                                                                   | DATA            | Ends at `$1001`                             |
| `$07A1`     | `$0FA2` | `F5 27 6F 6E 6C 79 20 74 68 65 20 70 61 6C 65 74 74 65 20 6D 6F 76 65 73 2C 20 34 20 72 61 6E 67 65 73 20 63 79 63 6C 65 64` | DATA item       | `"only the palette moves, 4 ranges cycled"` |
| `$07CA`     | `$0FCB` | `F5 26 62 79 20 74 68 65 20 63 61 72 64 3B 20 74 68 65 20 36 35 30 32 20 77 61 69 74 73 20 66 6F 72 20 61 20 6B 65 79 2E`    | DATA item       | `"by the card; the 6502 waits for a key."`  |
| `$07F2`     | `$0FF3` | `F5 0B 41 20 6B 65 79 20 71 75 69 74 73`                                                                                     | DATA item       | `"A key quits"`                             |
| `$07FF`     | `$1000` | `00`                                                                                                                         | DATA terminator | `$00`                                       |
| `$0800`     | `$1001` | `00`                                                                                                                         | Line terminator | `$00`                                       |

### Line 2005

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$0801`     | `$1002` | `4D 10`                                                                                                                   | Next line       | `$104D`                                    |
| `$0803`     | `$1004` | `D5 07`                                                                                                                   | Line number     | 2005                                       |
| `$0805`     | `$1006` | `83 4C 10`                                                                                                                | DATA            | Ends at `$104C`                            |
| `$0808`     | `$1009` | `F5 04 4B 45 59 53`                                                                                                       | DATA item       | `"KEYS"`                                   |
| `$080E`     | `$100F` | `EB 01`                                                                                                                   | DATA item       | 1                                          |
| `$0810`     | `$1011` | `F5 10 53 61 6D 70 6C 65 64 20 6B 65 79 62 6F 61 72 64`                                                                   | DATA item       | `"Sampled keyboard"`                       |
| `$0822`     | `$1023` | `F5 26 41 20 73 6F 6E 67 27 73 20 73 61 6D 70 6C 65 73 20 70 6C 61 79 65 64 20 62 79 20 74 68 65 20 6B 65 79 73 20 6F 72` | DATA item       | `"A song's samples played by the keys or"` |
| `$084A`     | `$104B` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$084B`     | `$104C` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2006

| File offset | Address | Bytes                                                                                                                        | Field           | Value                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------- |
| `$084C`     | `$104D` | `C6 10`                                                                                                                      | Next line       | `$10C6`                                     |
| `$084E`     | `$104F` | `D6 07`                                                                                                                      | Line number     | 2006                                        |
| `$0850`     | `$1051` | `83 C5 10`                                                                                                                   | DATA            | Ends at `$10C5`                             |
| `$0853`     | `$1054` | `F5 26 74 68 65 20 6D 6F 75 73 65 3A 20 38 20 76 6F 69 63 65 73 2C 20 67 6C 6F 77 69 6E 67 20 6B 65 79 73 2C 20 74 68 65`    | DATA item       | `"the mouse: 8 voices, glowing keys, the"`  |
| `$087B`     | `$107C` | `F5 27 70 69 74 63 68 20 62 65 6E 74 20 62 79 20 3C 2D 20 2D 3E 2C 20 70 61 6E 6E 65 64 20 62 79 20 74 68 65 20 6B 65 79 2E` | DATA item       | `"pitch bent by <- ->, panned by the key."` |
| `$08A4`     | `$10A5` | `F5 1D 54 61 62 3A 20 61 6E 6F 74 68 65 72 20 73 6F 75 6E 64 20 20 45 73 63 20 71 75 69 74 73`                               | DATA item       | `"Tab: another sound  Esc quits"`           |
| `$08C3`     | `$10C4` | `00`                                                                                                                         | DATA terminator | `$00`                                       |
| `$08C4`     | `$10C5` | `00`                                                                                                                         | Line terminator | `$00`                                       |

### Line 2007

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$08C5`     | `$10C6` | `13 11`                                                                                                                | Next line       | `$1113`                                   |
| `$08C7`     | `$10C8` | `D7 07`                                                                                                                | Line number     | 2007                                      |
| `$08C9`     | `$10CA` | `83 12 11`                                                                                                             | DATA            | Ends at `$1112`                           |
| `$08CC`     | `$10CD` | `F5 08 42 52 45 41 4B 4F 55 54`                                                                                        | DATA item       | `"BREAKOUT"`                              |
| `$08D6`     | `$10D7` | `EB 00`                                                                                                                | DATA item       | 0                                         |
| `$08D8`     | `$10D9` | `F5 0F 53 74 65 72 65 6F 20 62 72 65 61 6B 6F 75 74`                                                                   | DATA item       | `"Stereo breakout"`                       |
| `$08E9`     | `$10EA` | `F5 25 42 72 69 63 6B 73 20 74 65 78 74 75 72 65 64 20 62 79 20 50 41 54 38 3B 20 74 68 65 20 68 69 74 73 20 61 72 65` | DATA item       | `"Bricks textured by PAT8; the hits are"` |
| `$0910`     | `$1111` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$0911`     | `$1112` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2008

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$0912`     | `$1113` | `92 11`                                                                                                                   | Next line       | `$1192`                                    |
| `$0914`     | `$1115` | `D8 07`                                                                                                                   | Line number     | 2008                                       |
| `$0916`     | `$1117` | `83 91 11`                                                                                                                | DATA            | Ends at `$1191`                            |
| `$0919`     | `$111A` | `F5 26 74 68 65 20 63 61 72 64 27 73 20 63 6F 6C 6C 69 73 69 6F 6E 20 6D 61 73 6B 73 2C 20 65 61 63 68 20 73 6F 75 6E 64` | DATA item       | `"the card's collision masks, each sound"` |
| `$0941`     | `$1142` | `F5 26 70 61 6E 6E 65 64 20 74 6F 20 74 68 65 20 62 61 6C 6C 2C 20 70 69 74 63 68 65 64 20 62 79 20 74 68 65 20 72 6F 77` | DATA item       | `"panned to the ball, pitched by the row"` |
| `$0969`     | `$116A` | `F5 24 3C 2D 20 2D 3E 2F 6D 6F 75 73 65 20 20 53 70 61 63 65 20 73 65 72 76 65 73 20 20 45 73 63 20 71 75 69 74 73`       | DATA item       | `"<- ->/mouse  Space serves  Esc quits"`   |
| `$098F`     | `$1190` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$0990`     | `$1191` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2010

| File offset | Address | Bytes                                                                                                                        | Field           | Value                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------- |
| `$0991`     | `$1192` | `E0 11`                                                                                                                      | Next line       | `$11E0`                                     |
| `$0993`     | `$1194` | `DA 07`                                                                                                                      | Line number     | 2010                                        |
| `$0995`     | `$1196` | `83 DF 11`                                                                                                                   | DATA            | Ends at `$11DF`                             |
| `$0998`     | `$1199` | `F5 08 49 4E 56 41 44 45 52 53`                                                                                              | DATA item       | `"INVADERS"`                                |
| `$09A2`     | `$11A3` | `EB 00`                                                                                                                      | DATA item       | 0                                           |
| `$09A4`     | `$11A5` | `F5 0E 53 70 61 63 65 20 69 6E 76 61 64 65 72 73`                                                                            | DATA item       | `"Space invaders"`                          |
| `$09B4`     | `$11B5` | `F5 27 41 20 66 6F 72 6D 61 74 69 6F 6E 20 6F 66 20 32 34 20 61 6C 69 65 6E 73 20 6D 61 72 63 68 69 6E 67 20 64 6F 77 6E 2C` | DATA item       | `"A formation of 24 aliens marching down,"` |
| `$09DD`     | `$11DE` | `00`                                                                                                                         | DATA terminator | `$00`                                       |
| `$09DE`     | `$11DF` | `00`                                                                                                                         | Line terminator | `$00`                                       |

### Line 2015

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$09DF`     | `$11E0` | `4E 12`                                                                                                                   | Next line       | `$124E`                                    |
| `$09E1`     | `$11E2` | `DF 07`                                                                                                                   | Line number     | 2015                                       |
| `$09E3`     | `$11E4` | `83 4D 12`                                                                                                                | DATA            | Ends at `$124D`                            |
| `$09E6`     | `$11E7` | `F5 26 61 6C 6C 20 68 61 72 64 77 61 72 65 20 73 70 72 69 74 65 73 3B 20 74 68 65 20 68 69 74 73 20 61 72 65 20 74 68 65` | DATA item       | `"all hardware sprites; the hits are the"` |
| `$0A0E`     | `$120F` | `F5 17 63 61 72 64 27 73 20 63 6F 6C 6C 69 73 69 6F 6E 20 6D 61 73 6B 73 2E`                                              | DATA item       | `"card's collision masks."`                |
| `$0A27`     | `$1228` | `F5 22 3C 2D 20 2D 3E 20 6D 6F 76 65 20 20 53 70 61 63 65 20 66 69 72 65 73 20 20 45 73 63 20 71 75 69 74 73`             | DATA item       | `"<- -> move  Space fires  Esc quits"`     |
| `$0A4B`     | `$124C` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$0A4C`     | `$124D` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2016

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$0A4D`     | `$124E` | `8F 12`                                                                                                                   | Next line       | `$128F`                                    |
| `$0A4F`     | `$1250` | `E0 07`                                                                                                                   | Line number     | 2016                                       |
| `$0A51`     | `$1252` | `83 8E 12`                                                                                                                | DATA            | Ends at `$128E`                            |
| `$0A54`     | `$1255` | `F5 05 50 41 49 4E 54`                                                                                                    | DATA item       | `"PAINT"`                                  |
| `$0A5B`     | `$125C` | `EB 00`                                                                                                                   | DATA item       | 0                                          |
| `$0A5D`     | `$125E` | `F5 05 50 61 69 6E 74`                                                                                                    | DATA item       | `"Paint"`                                  |
| `$0A64`     | `$1265` | `F5 26 41 20 70 61 69 6E 74 20 70 72 6F 67 72 61 6D 20 77 69 74 68 20 74 68 65 20 6D 6F 75 73 65 3A 20 50 41 54 38 27 73` | DATA item       | `"A paint program with the mouse: PAT8's"` |
| `$0A8C`     | `$128D` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$0A8D`     | `$128E` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2017

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$0A8E`     | `$128F` | `FC 12`                                                                                                                | Next line       | `$12FC`                                   |
| `$0A90`     | `$1291` | `E1 07`                                                                                                                | Line number     | 2017                                      |
| `$0A92`     | `$1293` | `83 FB 12`                                                                                                             | DATA            | Ends at `$12FB`                           |
| `$0A95`     | `$1296` | `F5 25 66 69 6C 6C 20 70 61 74 74 65 72 6E 73 2C 20 43 4F 50 59 20 58 4F 52 20 72 75 62 62 65 72 20 62 61 6E 64 73 2C` | DATA item       | `"fill patterns, COPY XOR rubber bands,"` |
| `$0ABC`     | `$12BD` | `F5 23 46 49 4C 4C 65 64 20 73 74 72 6F 6B 65 73 2E 20 31 2D 34 20 74 6F 6F 6C 73 20 20 43 20 63 6C 65 61 72 73`       | DATA item       | `"FILLed strokes. 1-4 tools  C clears"`   |
| `$0AE1`     | `$12E2` | `F5 16 42 20 70 61 70 65 72 3D 70 65 6E 20 20 45 73 63 20 71 75 69 74 73`                                              | DATA item       | `"B paper=pen  Esc quits"`                |
| `$0AF9`     | `$12FA` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$0AFA`     | `$12FB` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2020

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$0AFB`     | `$12FC` | `47 13`                                                                                                                   | Next line       | `$1347`                                    |
| `$0AFD`     | `$12FE` | `E4 07`                                                                                                                   | Line number     | 2020                                       |
| `$0AFF`     | `$1300` | `83 46 13`                                                                                                                | DATA            | Ends at `$1346`                            |
| `$0B02`     | `$1303` | `F5 0A 50 4C 41 54 46 4F 52 4D 45 52`                                                                                     | DATA item       | `"PLATFORMER"`                             |
| `$0B0E`     | `$130F` | `EB 00`                                                                                                                   | DATA item       | 0                                          |
| `$0B10`     | `$1311` | `F5 0A 50 6C 61 74 66 6F 72 6D 65 72`                                                                                     | DATA item       | `"Platformer"`                             |
| `$0B1C`     | `$131D` | `F5 26 41 20 6C 65 76 65 6C 20 38 20 73 63 72 65 65 6E 73 20 77 69 64 65 20 73 63 72 6F 6C 6C 65 64 20 62 79 20 74 68 65` | DATA item       | `"A level 8 screens wide scrolled by the"` |
| `$0B44`     | `$1345` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$0B45`     | `$1346` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2025

| File offset | Address | Bytes                                                                                                                        | Field           | Value                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------- |
| `$0B46`     | `$1347` | `AF 13`                                                                                                                      | Next line       | `$13AF`                                     |
| `$0B48`     | `$1349` | `E9 07`                                                                                                                      | Line number     | 2025                                        |
| `$0B4A`     | `$134B` | `83 AE 13`                                                                                                                   | DATA            | Ends at `$13AE`                             |
| `$0B4D`     | `$134E` | `F5 27 63 61 72 64 20 28 44 49 53 50 4C 41 59 29 3A 20 61 20 68 65 72 6F 2C 20 62 6C 6F 62 73 20 74 6F 20 73 74 6F 6D 70 2C` | DATA item       | `"card (DISPLAY): a hero, blobs to stomp,"` |
| `$0B76`     | `$1377` | `F5 11 3F 20 62 6C 6F 63 6B 73 20 74 6F 20 62 75 6D 70 2E`                                                                   | DATA item       | `"? blocks to bump."`                       |
| `$0B89`     | `$138A` | `F5 21 3C 2D 20 2D 3E 20 72 75 6E 20 20 53 70 61 63 65 20 6A 75 6D 70 73 20 20 45 73 63 20 71 75 69 74 73`                   | DATA item       | `"<- -> run  Space jumps  Esc quits"`       |
| `$0BAC`     | `$13AD` | `00`                                                                                                                         | DATA terminator | `$00`                                       |
| `$0BAD`     | `$13AE` | `00`                                                                                                                         | Line terminator | `$00`                                       |

### Line 2030

| File offset | Address | Bytes                                                                                                                        | Field           | Value                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------- |
| `$0BAE`     | `$13AF` | `F9 13`                                                                                                                      | Next line       | `$13F9`                                     |
| `$0BB0`     | `$13B1` | `EE 07`                                                                                                                      | Line number     | 2030                                        |
| `$0BB2`     | `$13B3` | `83 F8 13`                                                                                                                   | DATA            | Ends at `$13F8`                             |
| `$0BB5`     | `$13B6` | `F5 04 57 41 4C 4B`                                                                                                          | DATA item       | `"WALK"`                                    |
| `$0BBB`     | `$13BC` | `EB 00`                                                                                                                      | DATA item       | 0                                           |
| `$0BBD`     | `$13BE` | `F5 0E 57 61 6C 6B 69 6E 67 20 73 70 72 69 74 65`                                                                            | DATA item       | `"Walking sprite"`                          |
| `$0BCD`     | `$13CE` | `F5 27 41 20 63 68 61 72 61 63 74 65 72 20 77 61 6C 6B 69 6E 67 3A 20 61 20 73 70 72 69 74 65 20 61 6E 69 6D 61 74 65 64 2C` | DATA item       | `"A character walking: a sprite animated,"` |
| `$0BF6`     | `$13F7` | `00`                                                                                                                         | DATA terminator | `$00`                                       |
| `$0BF7`     | `$13F8` | `00`                                                                                                                         | Line terminator | `$00`                                       |

### Line 2035

| File offset | Address | Bytes                                                                                                         | Field           | Value                                  |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------- | --------------- | -------------------------------------- |
| `$0BF8`     | `$13F9` | `5D 14`                                                                                                       | Next line       | `$145D`                                |
| `$0BFA`     | `$13FB` | `F3 07`                                                                                                       | Line number     | 2035                                   |
| `$0BFC`     | `$13FD` | `83 5C 14`                                                                                                    | DATA            | Ends at `$145C`                        |
| `$0BFF`     | `$1400` | `F5 22 66 6C 69 70 70 65 64 2C 20 64 72 61 77 6E 20 62 65 68 69 6E 64 20 61 20 74 72 65 65 20 61 6E 64 20 61` | DATA item       | `"flipped, drawn behind a tree and a"` |
| `$0C23`     | `$1424` | `F5 13 72 6F 63 6B 20 6F 66 20 74 68 65 20 62 69 74 6D 61 70 2E`                                              | DATA item       | `"rock of the bitmap."`                |
| `$0C38`     | `$1439` | `F5 20 48 6F 6C 64 20 3C 2D 20 6F 72 20 2D 3E 20 74 6F 20 77 61 6C 6B 20 20 45 73 63 20 71 75 69 74 73`       | DATA item       | `"Hold <- or -> to walk  Esc quits"`   |
| `$0C5A`     | `$145B` | `00`                                                                                                          | DATA terminator | `$00`                                  |
| `$0C5B`     | `$145C` | `00`                                                                                                          | Line terminator | `$00`                                  |

### Line 2040

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$0C5C`     | `$145D` | `AC 14`                                                                                                          | Next line       | `$14AC`                                 |
| `$0C5E`     | `$145F` | `F8 07`                                                                                                          | Line number     | 2040                                    |
| `$0C60`     | `$1461` | `83 AB 14`                                                                                                       | DATA            | Ends at `$14AB`                         |
| `$0C63`     | `$1464` | `F5 0A 43 4F 4C 4C 49 53 49 4F 4E 53`                                                                            | DATA item       | `"COLLISIONS"`                          |
| `$0C6F`     | `$1470` | `EB 00`                                                                                                          | DATA item       | 0                                       |
| `$0C71`     | `$1472` | `F5 11 53 70 72 69 74 65 20 63 6F 6C 6C 69 73 69 6F 6E 73`                                                       | DATA item       | `"Sprite collisions"`                   |
| `$0C84`     | `$1485` | `F5 23 38 20 62 61 6C 6C 73 20 62 6F 75 6E 63 69 6E 67 20 61 63 72 6F 73 73 20 62 6C 6F 63 6B 73 3A 20 74 68 65` | DATA item       | `"8 balls bouncing across blocks: the"` |
| `$0CA9`     | `$14AA` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$0CAA`     | `$14AB` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2045

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$0CAB`     | `$14AC` | `0A 15`                                                                                                                   | Next line       | `$150A`                                    |
| `$0CAD`     | `$14AE` | `FD 07`                                                                                                                   | Line number     | 2045                                       |
| `$0CAF`     | `$14B0` | `83 09 15`                                                                                                                | DATA            | Ends at `$1509`                            |
| `$0CB2`     | `$14B3` | `F5 26 70 61 6E 65 6C 20 6C 69 67 68 74 73 20 74 68 65 20 63 6F 6C 6C 69 73 69 6F 6E 20 62 69 74 73 2C 20 77 68 69 74 65` | DATA item       | `"panel lights the collision bits, white"` |
| `$0CDA`     | `$14DB` | `F5 1B 61 20 62 61 6C 6C 20 68 69 74 2C 20 72 65 64 20 74 68 65 20 62 69 74 6D 61 70 2E`                                  | DATA item       | `"a ball hit, red the bitmap."`            |
| `$0CF7`     | `$14F8` | `F5 0E 41 20 6B 65 79 20 73 74 6F 70 73 20 69 74`                                                                         | DATA item       | `"A key stops it"`                         |
| `$0D07`     | `$1508` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$0D08`     | `$1509` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2050

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$0D09`     | `$150A` | `50 15`                                                                                                          | Next line       | `$1550`                                 |
| `$0D0B`     | `$150C` | `02 08`                                                                                                          | Line number     | 2050                                    |
| `$0D0D`     | `$150E` | `83 4F 15`                                                                                                       | DATA            | Ends at `$154F`                         |
| `$0D10`     | `$1511` | `F5 06 45 58 50 41 4E 44`                                                                                        | DATA item       | `"EXPAND"`                              |
| `$0D18`     | `$1519` | `EB 00`                                                                                                          | DATA item       | 0                                       |
| `$0D1A`     | `$151B` | `F5 0C 31 62 70 70 20 74 6F 20 38 62 70 70`                                                                      | DATA item       | `"1bpp to 8bpp"`                        |
| `$0D28`     | `$1529` | `F5 23 45 58 50 41 4E 44 3A 20 61 20 31 62 70 70 20 66 72 61 6D 65 20 66 72 6F 6D 20 74 68 65 20 2F 2F 65 27 73` | DATA item       | `"EXPAND: a 1bpp frame from the //e's"` |
| `$0D4D`     | `$154E` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$0D4E`     | `$154F` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2055

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$0D4F`     | `$1550` | `B2 15`                                                                                                                | Next line       | `$15B2`                                   |
| `$0D51`     | `$1552` | `07 08`                                                                                                                | Line number     | 2055                                      |
| `$0D53`     | `$1554` | `83 B1 15`                                                                                                             | DATA            | Ends at `$15B1`                           |
| `$0D56`     | `$1557` | `F5 25 6D 65 6D 6F 72 79 20 74 6F 20 38 62 70 70 20 69 6E 20 56 52 41 4D 2C 20 61 20 74 65 78 74 20 69 6E 20 74 68 65` | DATA item       | `"memory to 8bpp in VRAM, a text in the"` |
| `$0D7D`     | `$157E` | `F5 1E 63 61 72 64 27 73 20 52 4F 4D 20 66 6F 6E 74 2C 20 69 6E 20 33 32 30 78 32 30 30 78 38 2E`                      | DATA item       | `"card's ROM font, in 320x200x8."`        |
| `$0D9D`     | `$159E` | `F5 10 41 20 6B 65 79 20 63 6F 6D 65 73 20 62 61 63 6B`                                                                | DATA item       | `"A key comes back"`                      |
| `$0DAF`     | `$15B0` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$0DB0`     | `$15B1` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2080

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$0DB1`     | `$15B2` | `F5 15`                                                                                                          | Next line       | `$15F5`                                 |
| `$0DB3`     | `$15B4` | `20 08`                                                                                                          | Line number     | 2080                                    |
| `$0DB5`     | `$15B6` | `83 F4 15`                                                                                                       | DATA            | Ends at `$15F4`                         |
| `$0DB8`     | `$15B9` | `F5 05 46 4F 4E 54 53`                                                                                           | DATA item       | `"FONTS"`                               |
| `$0DBF`     | `$15C0` | `EB 00`                                                                                                          | DATA item       | 0                                       |
| `$0DC1`     | `$15C2` | `F5 0A 46 6F 75 72 20 66 6F 6E 74 73`                                                                            | DATA item       | `"Four fonts"`                          |
| `$0DCD`     | `$15CE` | `F5 23 46 6F 75 72 20 66 6F 6E 74 73 20 73 77 69 74 63 68 65 64 20 62 79 20 61 20 6B 65 79 3A 20 30 20 74 68 65` | DATA item       | `"Four fonts switched by a key: 0 the"` |
| `$0DF2`     | `$15F3` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$0DF3`     | `$15F4` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2085

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$0DF4`     | `$15F5` | `58 16`                                                                                                          | Next line       | `$1658`                                 |
| `$0DF6`     | `$15F7` | `25 08`                                                                                                          | Line number     | 2085                                    |
| `$0DF8`     | `$15F9` | `83 57 16`                                                                                                       | DATA            | Ends at `$1657`                         |
| `$0DFB`     | `$15FC` | `F5 23 52 4F 4D 27 73 2C 20 31 2D 33 20 42 6F 73 73 2C 20 50 69 78 65 6C 6F 6E 2C 20 74 68 65 20 64 65 62 75 67` | DATA item       | `"ROM's, 1-3 Boss, Pixelon, the debug"` |
| `$0E20`     | `$1621` | `F5 20 62 61 72 27 73 2E 20 45 73 63 20 71 75 69 74 73 20 28 74 68 65 20 66 6F 6E 74 20 6B 65 70 74 3B`          | DATA item       | `"bar's. Esc quits (the font kept;"`    |
| `$0E42`     | `$1643` | `F5 11 52 65 73 65 74 3A 20 74 68 65 20 52 4F 4D 27 73 29`                                                       | DATA item       | `"Reset: the ROM's)"`                   |
| `$0E55`     | `$1656` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$0E56`     | `$1657` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2090

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$0E57`     | `$1658` | `A7 16`                                                                                                                | Next line       | `$16A7`                                   |
| `$0E59`     | `$165A` | `2A 08`                                                                                                                | Line number     | 2090                                      |
| `$0E5B`     | `$165C` | `83 A6 16`                                                                                                             | DATA            | Ends at `$16A6`                           |
| `$0E5E`     | `$165F` | `F5 0B 53 43 52 4F 4C 4C 2E 54 45 58 54`                                                                               | DATA item       | `"SCROLL.TEXT"`                           |
| `$0E6B`     | `$166C` | `EB 00`                                                                                                                | DATA item       | 0                                         |
| `$0E6D`     | `$166E` | `F5 0E 53 63 72 6F 6C 6C 69 6E 67 20 74 65 78 74`                                                                      | DATA item       | `"Scrolling text"`                        |
| `$0E7D`     | `$167E` | `F5 25 54 68 65 20 74 65 78 74 20 73 63 72 65 65 6E 20 73 63 72 6F 6C 6C 65 64 20 62 79 20 74 68 65 20 63 61 72 64 2C` | DATA item       | `"The text screen scrolled by the card,"` |
| `$0EA4`     | `$16A5` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$0EA5`     | `$16A6` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2095

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$0EA6`     | `$16A7` | `FC 16`                                                                                                          | Next line       | `$16FC`                                 |
| `$0EA8`     | `$16A9` | `2F 08`                                                                                                          | Line number     | 2095                                    |
| `$0EAA`     | `$16AB` | `83 FB 16`                                                                                                       | DATA            | Ends at `$16FB`                         |
| `$0EAD`     | `$16AE` | `F5 23 61 20 64 6F 74 20 61 74 20 61 20 74 69 6D 65 2C 20 61 6E 79 20 77 61 79 2C 20 77 72 61 70 70 69 6E 67 2E` | DATA item       | `"a dot at a time, any way, wrapping."` |
| `$0ED2`     | `$16D3` | `F5 00`                                                                                                          | DATA item       | `""`                                    |
| `$0ED4`     | `$16D5` | `F5 23 41 72 72 6F 77 73 20 70 75 73 68 20 20 53 70 61 63 65 20 73 74 6F 70 73 20 20 45 73 63 20 71 75 69 74 73` | DATA item       | `"Arrows push  Space stops  Esc quits"` |
| `$0EF9`     | `$16FA` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$0EFA`     | `$16FB` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2100

| File offset | Address | Bytes                                                                                                         | Field           | Value                                  |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------- | --------------- | -------------------------------------- |
| `$0EFB`     | `$16FC` | `46 17`                                                                                                       | Next line       | `$1746`                                |
| `$0EFD`     | `$16FE` | `34 08`                                                                                                       | Line number     | 2100                                   |
| `$0EFF`     | `$1700` | `83 45 17`                                                                                                    | DATA            | Ends at `$1745`                        |
| `$0F02`     | `$1703` | `F5 0A 53 43 52 4F 4C 4C 2E 4C 4F 47`                                                                         | DATA item       | `"SCROLL.LOG"`                         |
| `$0F0E`     | `$170F` | `EB 00`                                                                                                       | DATA item       | 0                                      |
| `$0F10`     | `$1711` | `F5 0D 53 63 72 6F 6C 6C 69 6E 67 20 6C 6F 67`                                                                | DATA item       | `"Scrolling log"`                      |
| `$0F1F`     | `$1720` | `F5 22 41 20 6C 6F 67 20 77 69 6E 64 6F 77 20 73 63 72 6F 6C 6C 69 6E 67 20 75 70 20 61 73 20 6C 69 6E 65 73` | DATA item       | `"A log window scrolling up as lines"` |
| `$0F43`     | `$1744` | `00`                                                                                                          | DATA terminator | `$00`                                  |
| `$0F44`     | `$1745` | `00`                                                                                                          | Line terminator | `$00`                                  |

### Line 2105

| File offset | Address | Bytes                                                                                                                        | Field           | Value                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------- |
| `$0F45`     | `$1746` | `9B 17`                                                                                                                      | Next line       | `$179B`                                     |
| `$0F47`     | `$1748` | `39 08`                                                                                                                      | Line number     | 2105                                        |
| `$0F49`     | `$174A` | `83 9A 17`                                                                                                                   | DATA            | Ends at `$179A`                             |
| `$0F4C`     | `$174D` | `F5 27 61 72 72 69 76 65 3A 20 61 20 72 69 6E 67 20 6F 66 20 56 52 41 4D 2C 20 6E 6F 74 68 69 6E 67 20 63 6F 70 69 65 64 2E` | DATA item       | `"arrive: a ring of VRAM, nothing copied."` |
| `$0F75`     | `$1776` | `F5 00`                                                                                                                      | DATA item       | `""`                                        |
| `$0F77`     | `$1778` | `F5 1F 53 70 61 63 65 3A 20 61 20 62 75 72 73 74 20 6F 66 20 32 30 20 20 45 73 63 20 71 75 69 74 73`                         | DATA item       | `"Space: a burst of 20  Esc quits"`         |
| `$0F98`     | `$1799` | `00`                                                                                                                         | DATA terminator | `$00`                                       |
| `$0F99`     | `$179A` | `00`                                                                                                                         | Line terminator | `$00`                                       |

### Line 2110

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$0F9A`     | `$179B` | `F3 17`                                                                                                                | Next line       | `$17F3`                                   |
| `$0F9C`     | `$179D` | `3E 08`                                                                                                                | Line number     | 2110                                      |
| `$0F9E`     | `$179F` | `83 F2 17`                                                                                                             | DATA            | Ends at `$17F2`                           |
| `$0FA1`     | `$17A2` | `F5 0F 53 43 52 4F 4C 4C 2E 4C 4F 47 2E 54 45 58 54`                                                                   | DATA item       | `"SCROLL.LOG.TEXT"`                       |
| `$0FB2`     | `$17B3` | `EB 00`                                                                                                                | DATA item       | 0                                         |
| `$0FB4`     | `$17B5` | `F5 13 53 63 72 6F 6C 6C 69 6E 67 20 6C 6F 67 2C 20 74 65 78 74`                                                       | DATA item       | `"Scrolling log, text"`                   |
| `$0FC9`     | `$17CA` | `F5 25 54 68 65 20 6C 6F 67 20 69 6E 20 74 68 65 20 2F 2F 65 27 73 20 74 65 78 74 2C 20 61 20 64 6F 74 20 61 74 20 61` | DATA item       | `"The log in the //e's text, a dot at a"` |
| `$0FF0`     | `$17F1` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$0FF1`     | `$17F2` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2115

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$0FF2`     | `$17F3` | `67 18`                                                                                                                | Next line       | `$1867`                                   |
| `$0FF4`     | `$17F5` | `43 08`                                                                                                                | Line number     | 2115                                      |
| `$0FF6`     | `$17F7` | `83 66 18`                                                                                                             | DATA            | Ends at `$1866`                           |
| `$0FF9`     | `$17FA` | `F5 25 74 69 6D 65 3A 20 74 68 65 20 72 6F 77 20 68 61 6C 66 20 69 6E 2C 20 68 61 6C 66 20 6F 75 74 20 64 72 61 77 6E` | DATA item       | `"time: the row half in, half out drawn"` |
| `$1020`     | `$1821` | `F5 21 69 6E 20 73 6F 66 74 20 63 68 61 72 61 63 74 65 72 73 20 6F 66 20 61 20 52 41 4D 20 66 6F 6E 74 2E`             | DATA item       | `"in soft characters of a RAM font."`     |
| `$1043`     | `$1844` | `F5 1F 53 70 61 63 65 3A 20 61 20 62 75 72 73 74 20 6F 66 20 32 30 20 20 45 73 63 20 71 75 69 74 73`                   | DATA item       | `"Space: a burst of 20  Esc quits"`       |
| `$1064`     | `$1865` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$1065`     | `$1866` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2120

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$1066`     | `$1867` | `BA 18`                                                                                                                | Next line       | `$18BA`                                   |
| `$1068`     | `$1869` | `48 08`                                                                                                                | Line number     | 2120                                      |
| `$106A`     | `$186B` | `83 B9 18`                                                                                                             | DATA            | Ends at `$18B9`                           |
| `$106D`     | `$186E` | `F5 0A 43 4F 4C 4F 55 52 53 2E 34 30`                                                                                  | DATA item       | `"COLOURS.40"`                            |
| `$1079`     | `$187A` | `EB 01`                                                                                                                | DATA item       | 1                                         |
| `$107B`     | `$187C` | `F5 13 43 6F 6C 6F 75 72 73 2C 20 34 30 20 63 6F 6C 75 6D 6E 73`                                                       | DATA item       | `"Colours, 40 columns"`                   |
| `$1090`     | `$1891` | `F5 25 54 68 65 20 63 61 72 64 27 73 20 63 6F 6E 73 6F 6C 65 3A 20 74 68 65 20 2F 2F 65 27 73 20 74 65 78 74 20 69 6E` | DATA item       | `"The card's console: the //e's text in"` |
| `$10B7`     | `$18B8` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$10B8`     | `$18B9` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2125

| File offset | Address | Bytes                                                                                                               | Field           | Value                                    |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------- | --------------- | ---------------------------------------- |
| `$10B9`     | `$18BA` | `1E 19`                                                                                                             | Next line       | `$191E`                                  |
| `$10BB`     | `$18BC` | `4D 08`                                                                                                             | Line number     | 2125                                     |
| `$10BD`     | `$18BE` | `83 1D 19`                                                                                                          | DATA            | Ends at `$191D`                          |
| `$10C0`     | `$18C1` | `F5 24 31 36 20 63 6F 6C 6F 75 72 73 2C 20 61 20 70 65 6E 20 61 6E 64 20 61 20 62 61 63 6B 67 72 6F 75 6E 64 20 61` | DATA item       | `"16 colours, a pen and a background a"` |
| `$10E6`     | `$18E7` | `F5 1C 63 65 6C 6C 2E 20 49 74 20 65 6E 64 73 20 61 74 20 74 68 65 20 70 72 6F 6D 70 74 3A`                         | DATA item       | `"cell. It ends at the prompt:"`         |
| `$1104`     | `$1905` | `F5 15 52 55 4E 20 44 45 4D 4F 20 74 6F 20 63 6F 6D 65 20 62 61 63 6B`                                              | DATA item       | `"RUN DEMO to come back"`                |
| `$111B`     | `$191C` | `00`                                                                                                                | DATA terminator | `$00`                                    |
| `$111C`     | `$191D` | `00`                                                                                                                | Line terminator | `$00`                                    |

### Line 2130

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$111D`     | `$191E` | `71 19`                                                                                                                | Next line       | `$1971`                                   |
| `$111F`     | `$1920` | `52 08`                                                                                                                | Line number     | 2130                                      |
| `$1121`     | `$1922` | `83 70 19`                                                                                                             | DATA            | Ends at `$1970`                           |
| `$1124`     | `$1925` | `F5 0A 43 4F 4C 4F 55 52 53 2E 38 30`                                                                                  | DATA item       | `"COLOURS.80"`                            |
| `$1130`     | `$1931` | `EB 01`                                                                                                                | DATA item       | 1                                         |
| `$1132`     | `$1933` | `F5 13 43 6F 6C 6F 75 72 73 2C 20 38 30 20 63 6F 6C 75 6D 6E 73`                                                       | DATA item       | `"Colours, 80 columns"`                   |
| `$1147`     | `$1948` | `F5 25 54 68 65 20 63 61 72 64 27 73 20 63 6F 6E 73 6F 6C 65 20 69 6E 20 38 30 20 63 6F 6C 75 6D 6E 73 3A 20 61 6C 6C` | DATA item       | `"The card's console in 80 columns: all"` |
| `$116E`     | `$196F` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$116F`     | `$1970` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2135

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$1170`     | `$1971` | `C6 19`                                                                                                                   | Next line       | `$19C6`                                    |
| `$1172`     | `$1973` | `57 08`                                                                                                                   | Line number     | 2135                                       |
| `$1174`     | `$1975` | `83 C5 19`                                                                                                                | DATA            | Ends at `$19C5`                            |
| `$1177`     | `$1978` | `F5 26 74 68 65 20 70 65 6E 20 2F 20 62 61 63 6B 67 72 6F 75 6E 64 20 70 61 69 72 73 2E 20 49 74 20 65 6E 64 73 20 61 74` | DATA item       | `"the pen / background pairs. It ends at"` |
| `$119F`     | `$19A0` | `F5 0B 74 68 65 20 70 72 6F 6D 70 74 3A`                                                                                  | DATA item       | `"the prompt:"`                            |
| `$11AC`     | `$19AD` | `F5 15 52 55 4E 20 44 45 4D 4F 20 74 6F 20 63 6F 6D 65 20 62 61 63 6B`                                                    | DATA item       | `"RUN DEMO to come back"`                  |
| `$11C3`     | `$19C4` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$11C4`     | `$19C5` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2140

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$11C5`     | `$19C6` | `10 1A`                                                                                                          | Next line       | `$1A10`                                 |
| `$11C7`     | `$19C8` | `5C 08`                                                                                                          | Line number     | 2140                                    |
| `$11C9`     | `$19CA` | `83 0F 1A`                                                                                                       | DATA            | Ends at `$1A0F`                         |
| `$11CC`     | `$19CD` | `F5 09 49 4D 55 2E 54 49 4D 45 52`                                                                               | DATA item       | `"IMU.TIMER"`                           |
| `$11D7`     | `$19D8` | `EB 00`                                                                                                          | DATA item       | 0                                       |
| `$11D9`     | `$19DA` | `F5 0D 56 65 63 74 6F 72 65 64 20 49 52 51 73`                                                                   | DATA item       | `"Vectored IRQs"`                       |
| `$11E8`     | `$19E9` | `F5 23 54 68 65 20 49 4D 55 27 73 20 74 69 6D 65 72 20 74 69 63 6B 73 20 65 76 65 72 79 20 73 65 63 6F 6E 64 3B` | DATA item       | `"The IMU's timer ticks every second;"` |
| `$120D`     | `$1A0E` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$120E`     | `$1A0F` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2145

| File offset | Address | Bytes                                                                                                         | Field           | Value                                  |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------- | --------------- | -------------------------------------- |
| `$120F`     | `$1A10` | `6E 1A`                                                                                                       | Next line       | `$1A6E`                                |
| `$1211`     | `$1A12` | `61 08`                                                                                                       | Line number     | 2145                                   |
| `$1213`     | `$1A14` | `83 6D 1A`                                                                                                    | DATA            | Ends at `$1A6D`                        |
| `$1216`     | `$1A17` | `F5 22 69 74 73 20 68 61 6E 64 6C 65 72 20 63 6F 75 6E 74 73 20 74 68 65 6D 20 61 74 20 74 68 65 20 74 6F 70` | DATA item       | `"its handler counts them at the top"` |
| `$123A`     | `$1A3B` | `F5 1F 72 69 67 68 74 20 6F 66 20 74 68 65 20 73 63 72 65 65 6E 2C 20 6F 6E 20 61 6E 64 20 6F 6E 2E`          | DATA item       | `"right of the screen, on and on."`    |
| `$125B`     | `$1A5C` | `F5 0E 52 65 73 65 74 20 73 74 6F 70 73 20 69 74`                                                             | DATA item       | `"Reset stops it"`                     |
| `$126B`     | `$1A6C` | `00`                                                                                                          | DATA terminator | `$00`                                  |
| `$126C`     | `$1A6D` | `00`                                                                                                          | Line terminator | `$00`                                  |

### Line 2150

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$126D`     | `$1A6E` | `B4 1A`                                                                                                          | Next line       | `$1AB4`                                 |
| `$126F`     | `$1A70` | `66 08`                                                                                                          | Line number     | 2150                                    |
| `$1271`     | `$1A72` | `83 B3 1A`                                                                                                       | DATA            | Ends at `$1AB3`                         |
| `$1274`     | `$1A75` | `F5 08 50 4C 41 59 2E 4D 4F 44`                                                                                  | DATA item       | `"PLAY.MOD"`                            |
| `$127E`     | `$1A7F` | `EB 02`                                                                                                          | DATA item       | 2                                       |
| `$1280`     | `$1A81` | `F5 0A 4D 4F 44 20 70 6C 61 79 65 72`                                                                            | DATA item       | `"MOD player"`                          |
| `$128C`     | `$1A8D` | `F5 23 54 68 65 20 73 6F 75 6E 64 20 63 61 72 64 27 73 20 4D 4F 44 20 70 6C 61 79 65 72 20 61 6E 64 20 69 74 73` | DATA item       | `"The sound card's MOD player and its"` |
| `$12B1`     | `$1AB2` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$12B2`     | `$1AB3` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2155

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$12B3`     | `$1AB4` | `00 00`                                                                                                                   | Next line       | `$0000` (last line)                        |
| `$12B5`     | `$1AB6` | `6B 08`                                                                                                                   | Line number     | 2155                                       |
| `$12B7`     | `$1AB8` | `83 1D 1B`                                                                                                                | DATA            | Ends at `$1B1D`                            |
| `$12BA`     | `$1ABB` | `F5 26 74 72 61 63 6B 65 72 20 76 69 65 77 3A 20 6F 70 65 6E 20 61 20 73 6F 6E 67 20 6F 66 20 74 68 65 20 53 4F 4E 47 53` | DATA item       | `"tracker view: open a song of the SONGS"` |
| `$12E2`     | `$1AE3` | `F5 20 66 6F 6C 64 65 72 2E 20 49 74 20 65 6E 64 73 20 69 6E 20 69 74 73 20 6F 77 6E 20 6D 65 6E 75 3A`                   | DATA item       | `"folder. It ends in its own menu:"`       |
| `$1304`     | `$1B05` | `F5 15 52 55 4E 20 44 45 4D 4F 20 74 6F 20 63 6F 6D 65 20 62 61 63 6B`                                                    | DATA item       | `"RUN DEMO to come back"`                  |
| `$131B`     | `$1B1C` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$131C`     | `$1B1D` | `00`                                                                                                                      | Line terminator | `$00`                                      |
