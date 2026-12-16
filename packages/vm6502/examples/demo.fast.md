# Applesoft2 fast-form program

Load address `$0801` · 4948 bytes · 90 lines · 36 DATA statements

## Header

| File offset | Address | Bytes   | Field                      | Value     |
| ----------- | ------- | ------- | -------------------------- | --------- |
| `$0000`     | `$0801` | `A2 07` | Magic / version            | `$A2` / 7 |
| `$0002`     | `$0803` | `FD 08` | First line                 | `$08FD`   |
| `$0004`     | `$0805` | `6B 08` | DATA table                 | `$086B`   |
| `$0006`     | `$0807` | `12 08` | Variable declaration table | `$0812`   |
| `$0008`     | `$0809` | `01`    | REAL slots                 | 1         |
| `$0009`     | `$080A` | `0C`    | INT slots                  | 12        |
| `$000A`     | `$080B` | `05`    | STR slots                  | 5         |
| `$000B`     | `$080C` | `00`    | REAL array slots           | 0         |
| `$000C`     | `$080D` | `01`    | INT array slots            | 1         |
| `$000D`     | `$080E` | `03`    | STR array slots            | 3         |
| `$000E`     | `$080F` | `00`    | FN slots                   | 0         |
| `$000F`     | `$0810` | `55 1B` | Program end (exclusive)    | `$1B55`   |

## Variable declarations

| File offset | Address | Bytes         | Field      | Value          |
| ----------- | ------- | ------------- | ---------- | -------------- |
| `$0011`     | `$0812` | `00 42 00 00` | REAL       | `B`, slot 0    |
| `$0015`     | `$0816` | `01 53 00 00` | INT        | `S%`, slot 0   |
| `$0019`     | `$081A` | `01 49 00 01` | INT        | `I%`, slot 1   |
| `$001D`     | `$081E` | `01 4E 00 02` | INT        | `N%`, slot 2   |
| `$0021`     | `$0822` | `01 4B 00 03` | INT        | `K%`, slot 3   |
| `$0025`     | `$0826` | `01 53 4C 04` | INT        | `SL%`, slot 4  |
| `$0029`     | `$082A` | `01 45 00 05` | INT        | `E%`, slot 5   |
| `$002D`     | `$082E` | `01 4F 00 06` | INT        | `O%`, slot 6   |
| `$0031`     | `$0832` | `01 4A 00 07` | INT        | `J%`, slot 7   |
| `$0035`     | `$0836` | `01 43 4F 08` | INT        | `CO%`, slot 8  |
| `$0039`     | `$083A` | `01 56 43 09` | INT        | `VC%`, slot 9  |
| `$003D`     | `$083E` | `01 54 42 0A` | INT        | `TB%`, slot 10 |
| `$0041`     | `$0842` | `01 4B 42 0B` | INT        | `KB%`, slot 11 |
| `$0045`     | `$0846` | `02 44 00 00` | STR        | `D$`, slot 0   |
| `$0049`     | `$084A` | `02 50 00 01` | STR        | `P$`, slot 1   |
| `$004D`     | `$084E` | `02 56 00 02` | STR        | `V$`, slot 2   |
| `$0051`     | `$0852` | `02 4B 00 03` | STR        | `K$`, slot 3   |
| `$0055`     | `$0856` | `02 43 52 04` | STR        | `CR$`, slot 4  |
| `$0059`     | `$085A` | `04 4B 00 00` | INT array  | `K%`, slot 0   |
| `$005D`     | `$085E` | `05 46 00 00` | STR array  | `F$`, slot 0   |
| `$0061`     | `$0862` | `05 54 00 01` | STR array  | `T$`, slot 1   |
| `$0065`     | `$0866` | `05 4C 00 02` | STR array  | `L$`, slot 2   |
| `$0069`     | `$086A` | `FF`          | Terminator | `$FF`          |

## DATA table

| File offset | Address | Bytes         | Field        | Value                                                      |
| ----------- | ------- | ------------- | ------------ | ---------------------------------------------------------- |
| `$006A`     | `$086B` | `E3 0E D1 07` | DATA pointer | `$0EE3` (file offset `$06E2`), line 2001, token at `$0EE0` |
| `$006E`     | `$086F` | `2D 0F D2 07` | DATA pointer | `$0F2D` (file offset `$072C`), line 2002, token at `$0F2A` |
| `$0072`     | `$0873` | `8E 0F D3 07` | DATA pointer | `$0F8E` (file offset `$078D`), line 2003, token at `$0F8B` |
| `$0076`     | `$0877` | `D9 0F D4 07` | DATA pointer | `$0FD9` (file offset `$07D8`), line 2004, token at `$0FD6` |
| `$007A`     | `$087B` | `40 10 D5 07` | DATA pointer | `$1040` (file offset `$083F`), line 2005, token at `$103D` |
| `$007E`     | `$087F` | `8B 10 D6 07` | DATA pointer | `$108B` (file offset `$088A`), line 2006, token at `$1088` |
| `$0082`     | `$0883` | `04 11 D7 07` | DATA pointer | `$1104` (file offset `$0903`), line 2007, token at `$1101` |
| `$0086`     | `$0887` | `51 11 D8 07` | DATA pointer | `$1151` (file offset `$0950`), line 2008, token at `$114E` |
| `$008A`     | `$088B` | `D0 11 DA 07` | DATA pointer | `$11D0` (file offset `$09CF`), line 2010, token at `$11CD` |
| `$008E`     | `$088F` | `1E 12 DF 07` | DATA pointer | `$121E` (file offset `$0A1D`), line 2015, token at `$121B` |
| `$0092`     | `$0893` | `8C 12 E0 07` | DATA pointer | `$128C` (file offset `$0A8B`), line 2016, token at `$1289` |
| `$0096`     | `$0897` | `CD 12 E1 07` | DATA pointer | `$12CD` (file offset `$0ACC`), line 2017, token at `$12CA` |
| `$009A`     | `$089B` | `3A 13 E4 07` | DATA pointer | `$133A` (file offset `$0B39`), line 2020, token at `$1337` |
| `$009E`     | `$089F` | `85 13 E9 07` | DATA pointer | `$1385` (file offset `$0B84`), line 2025, token at `$1382` |
| `$00A2`     | `$08A3` | `ED 13 EE 07` | DATA pointer | `$13ED` (file offset `$0BEC`), line 2030, token at `$13EA` |
| `$00A6`     | `$08A7` | `37 14 F3 07` | DATA pointer | `$1437` (file offset `$0C36`), line 2035, token at `$1434` |
| `$00AA`     | `$08AB` | `9B 14 F8 07` | DATA pointer | `$149B` (file offset `$0C9A`), line 2040, token at `$1498` |
| `$00AE`     | `$08AF` | `EA 14 FD 07` | DATA pointer | `$14EA` (file offset `$0CE9`), line 2045, token at `$14E7` |
| `$00B2`     | `$08B3` | `48 15 02 08` | DATA pointer | `$1548` (file offset `$0D47`), line 2050, token at `$1545` |
| `$00B6`     | `$08B7` | `8E 15 07 08` | DATA pointer | `$158E` (file offset `$0D8D`), line 2055, token at `$158B` |
| `$00BA`     | `$08BB` | `F0 15 20 08` | DATA pointer | `$15F0` (file offset `$0DEF`), line 2080, token at `$15ED` |
| `$00BE`     | `$08BF` | `33 16 25 08` | DATA pointer | `$1633` (file offset `$0E32`), line 2085, token at `$1630` |
| `$00C2`     | `$08C3` | `96 16 2A 08` | DATA pointer | `$1696` (file offset `$0E95`), line 2090, token at `$1693` |
| `$00C6`     | `$08C7` | `E5 16 2F 08` | DATA pointer | `$16E5` (file offset `$0EE4`), line 2095, token at `$16E2` |
| `$00CA`     | `$08CB` | `3A 17 34 08` | DATA pointer | `$173A` (file offset `$0F39`), line 2100, token at `$1737` |
| `$00CE`     | `$08CF` | `84 17 39 08` | DATA pointer | `$1784` (file offset `$0F83`), line 2105, token at `$1781` |
| `$00D2`     | `$08D3` | `D9 17 3E 08` | DATA pointer | `$17D9` (file offset `$0FD8`), line 2110, token at `$17D6` |
| `$00D6`     | `$08D7` | `31 18 43 08` | DATA pointer | `$1831` (file offset `$1030`), line 2115, token at `$182E` |
| `$00DA`     | `$08DB` | `A5 18 48 08` | DATA pointer | `$18A5` (file offset `$10A4`), line 2120, token at `$18A2` |
| `$00DE`     | `$08DF` | `F8 18 4D 08` | DATA pointer | `$18F8` (file offset `$10F7`), line 2125, token at `$18F5` |
| `$00E2`     | `$08E3` | `5C 19 52 08` | DATA pointer | `$195C` (file offset `$115B`), line 2130, token at `$1959` |
| `$00E6`     | `$08E7` | `AF 19 57 08` | DATA pointer | `$19AF` (file offset `$11AE`), line 2135, token at `$19AC` |
| `$00EA`     | `$08EB` | `04 1A 5C 08` | DATA pointer | `$1A04` (file offset `$1203`), line 2140, token at `$1A01` |
| `$00EE`     | `$08EF` | `4E 1A 61 08` | DATA pointer | `$1A4E` (file offset `$124D`), line 2145, token at `$1A4B` |
| `$00F2`     | `$08F3` | `AC 1A 66 08` | DATA pointer | `$1AAC` (file offset `$12AB`), line 2150, token at `$1AA9` |
| `$00F6`     | `$08F7` | `F2 1A 6B 08` | DATA pointer | `$1AF2` (file offset `$12F1`), line 2155, token at `$1AEF` |
| `$00FA`     | `$08FB` | `00 00`       | Terminator   | `$0000`                                                    |

## Lines

### Line 5

| File offset | Address | Bytes   | Field           | Value    |
| ----------- | ------- | ------- | --------------- | -------- |
| `$00FC`     | `$08FD` | `10 09` | Next line       | `$0910`  |
| `$00FE`     | `$08FF` | `05 00` | Line number     | 5        |
| `$0100`     | `$0901` | `B4`    | Keyword         | `DEFINT` |
| `$0101`     | `$0902` | `43`    | Character       | `"C"`    |
| `$0102`     | `$0903` | `2C`    | Character       | `","`    |
| `$0103`     | `$0904` | `45`    | Character       | `"E"`    |
| `$0104`     | `$0905` | `2C`    | Character       | `","`    |
| `$0105`     | `$0906` | `49`    | Character       | `"I"`    |
| `$0106`     | `$0907` | `BE`    | Keyword         | `-`      |
| `$0107`     | `$0908` | `4B`    | Character       | `"K"`    |
| `$0108`     | `$0909` | `2C`    | Character       | `","`    |
| `$0109`     | `$090A` | `4E`    | Character       | `"N"`    |
| `$010A`     | `$090B` | `2C`    | Character       | `","`    |
| `$010B`     | `$090C` | `53`    | Character       | `"S"`    |
| `$010C`     | `$090D` | `2C`    | Character       | `","`    |
| `$010D`     | `$090E` | `56`    | Character       | `"V"`    |
| `$010E`     | `$090F` | `00`    | Line terminator | `$00`    |

### Line 10

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$010F`     | `$0910` | `15 09` | Next line       | `$0915` |
| `$0111`     | `$0912` | `0A 00` | Line number     | 10      |
| `$0113`     | `$0914` | `00`    | Line terminator | `$00`   |

### Line 20

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0114`     | `$0915` | `1A 09` | Next line       | `$091A` |
| `$0116`     | `$0917` | `14 00` | Line number     | 20      |
| `$0118`     | `$0919` | `00`    | Line terminator | `$00`   |

### Line 30

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0119`     | `$091A` | `1F 09` | Next line       | `$091F` |
| `$011B`     | `$091C` | `1E 00` | Line number     | 30      |
| `$011D`     | `$091E` | `00`    | Line terminator | `$00`   |

### Line 32

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$011E`     | `$091F` | `24 09` | Next line       | `$0924` |
| `$0120`     | `$0921` | `20 00` | Line number     | 32      |
| `$0122`     | `$0923` | `00`    | Line terminator | `$00`   |

### Line 34

| File offset | Address | Bytes      | Field           | Value    |
| ----------- | ------- | ---------- | --------------- | -------- |
| `$0123`     | `$0924` | `2D 09`    | Next line       | `$092D`  |
| `$0125`     | `$0926` | `22 00`    | Line number     | 34       |
| `$0127`     | `$0928` | `A0`       | Keyword         | `LOMEM:` |
| `$0128`     | `$0929` | `EE 00 2C` | 16-bit integer  | 11264    |
| `$012B`     | `$092C` | `00`       | Line terminator | `$00`    |

### Line 35

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$012C`     | `$092D` | `32 09` | Next line       | `$0932` |
| `$012E`     | `$092F` | `23 00` | Line number     | 35      |
| `$0130`     | `$0931` | `00`    | Line terminator | `$00`   |

### Line 40

| File offset | Address | Bytes   | Field               | Value               |
| ----------- | ------- | ------- | ------------------- | ------------------- |
| `$0131`     | `$0932` | `60 09` | Next line           | `$0960`             |
| `$0133`     | `$0934` | `28 00` | Line number         | 40                  |
| `$0135`     | `$0936` | `F4 03` | Variable reference  | STR slot 3 (`K$`)   |
| `$0137`     | `$0938` | `C5`    | Keyword             | `=`                 |
| `$0138`     | `$0939` | `F1 00` | String literal      | 0 bytes, `""`       |
| `$013A`     | `$093B` | `3A`    | Statement separator | `:`                 |
| `$013B`     | `$093C` | `F3 03` | Variable reference  | INT slot 3 (`K%`)   |
| `$013D`     | `$093E` | `C5`    | Keyword             | `=`                 |
| `$013E`     | `$093F` | `EC 00` | 8-bit integer       | 0                   |
| `$0140`     | `$0941` | `3A`    | Statement separator | `:`                 |
| `$0141`     | `$0942` | `F3 06` | Variable reference  | INT slot 6 (`O%`)   |
| `$0143`     | `$0944` | `C5`    | Keyword             | `=`                 |
| `$0144`     | `$0945` | `EC 00` | 8-bit integer       | 0                   |
| `$0146`     | `$0947` | `3A`    | Statement separator | `:`                 |
| `$0147`     | `$0948` | `F3 00` | Variable reference  | INT slot 0 (`S%`)   |
| `$0149`     | `$094A` | `C5`    | Keyword             | `=`                 |
| `$014A`     | `$094B` | `EC 00` | 8-bit integer       | 0                   |
| `$014C`     | `$094D` | `3A`    | Statement separator | `:`                 |
| `$014D`     | `$094E` | `F3 01` | Variable reference  | INT slot 1 (`I%`)   |
| `$014F`     | `$0950` | `C5`    | Keyword             | `=`                 |
| `$0150`     | `$0951` | `EC 00` | 8-bit integer       | 0                   |
| `$0152`     | `$0953` | `3A`    | Statement separator | `:`                 |
| `$0153`     | `$0954` | `F3 0A` | Variable reference  | INT slot 10 (`TB%`) |
| `$0155`     | `$0956` | `C5`    | Keyword             | `=`                 |
| `$0156`     | `$0957` | `EC 2F` | 8-bit integer       | 47                  |
| `$0158`     | `$0959` | `3A`    | Statement separator | `:`                 |
| `$0159`     | `$095A` | `F3 0B` | Variable reference  | INT slot 11 (`KB%`) |
| `$015B`     | `$095C` | `C5`    | Keyword             | `=`                 |
| `$015C`     | `$095D` | `EC 2D` | 8-bit integer       | 45                  |
| `$015E`     | `$095F` | `00`    | Line terminator     | `$00`               |

### Line 45

| File offset | Address | Bytes   | Field               | Value                   |
| ----------- | ------- | ------- | ------------------- | ----------------------- |
| `$015F`     | `$0960` | `93 09` | Next line           | `$0993`                 |
| `$0161`     | `$0962` | `2D 00` | Line number         | 45                      |
| `$0163`     | `$0964` | `F4 00` | Variable reference  | STR slot 0 (`D$`)       |
| `$0165`     | `$0966` | `C5`    | Keyword             | `=`                     |
| `$0166`     | `$0967` | `DB`    | Keyword             | `CHR$`                  |
| `$0167`     | `$0968` | `28`    | Character           | `"("`                   |
| `$0168`     | `$0969` | `EC 04` | 8-bit integer       | 4                       |
| `$016A`     | `$096B` | `29`    | Character           | `")"`                   |
| `$016B`     | `$096C` | `3A`    | Statement separator | `:`                     |
| `$016C`     | `$096D` | `F3 02` | Variable reference  | INT slot 2 (`N%`)       |
| `$016E`     | `$096F` | `C5`    | Keyword             | `=`                     |
| `$016F`     | `$0970` | `EC 12` | 8-bit integer       | 18                      |
| `$0171`     | `$0972` | `3A`    | Statement separator | `:`                     |
| `$0172`     | `$0973` | `85`    | Keyword             | `DIM`                   |
| `$0173`     | `$0974` | `F7 00` | Variable reference  | STR array slot 0 (`F$`) |
| `$0175`     | `$0976` | `28`    | Character           | `"("`                   |
| `$0176`     | `$0977` | `F3 02` | Variable reference  | INT slot 2 (`N%`)       |
| `$0178`     | `$0979` | `29`    | Character           | `")"`                   |
| `$0179`     | `$097A` | `2C`    | Character           | `","`                   |
| `$017A`     | `$097B` | `F6 00` | Variable reference  | INT array slot 0 (`K%`) |
| `$017C`     | `$097D` | `28`    | Character           | `"("`                   |
| `$017D`     | `$097E` | `F3 02` | Variable reference  | INT slot 2 (`N%`)       |
| `$017F`     | `$0980` | `29`    | Character           | `")"`                   |
| `$0180`     | `$0981` | `2C`    | Character           | `","`                   |
| `$0181`     | `$0982` | `F7 01` | Variable reference  | STR array slot 1 (`T$`) |
| `$0183`     | `$0984` | `28`    | Character           | `"("`                   |
| `$0184`     | `$0985` | `F3 02` | Variable reference  | INT slot 2 (`N%`)       |
| `$0186`     | `$0987` | `29`    | Character           | `")"`                   |
| `$0187`     | `$0988` | `2C`    | Character           | `","`                   |
| `$0188`     | `$0989` | `F7 02` | Variable reference  | STR array slot 2 (`L$`) |
| `$018A`     | `$098B` | `28`    | Character           | `"("`                   |
| `$018B`     | `$098C` | `F3 02` | Variable reference  | INT slot 2 (`N%`)       |
| `$018D`     | `$098E` | `2C`    | Character           | `","`                   |
| `$018E`     | `$098F` | `EC 04` | 8-bit integer       | 4                       |
| `$0190`     | `$0991` | `29`    | Character           | `")"`                   |
| `$0191`     | `$0992` | `00`    | Line terminator     | `$00`                   |

### Line 50

| File offset | Address | Bytes   | Field               | Value                   |
| ----------- | ------- | ------- | ------------------- | ----------------------- |
| `$0192`     | `$0993` | `D3 09` | Next line           | `$09D3`                 |
| `$0194`     | `$0995` | `32 00` | Line number         | 50                      |
| `$0196`     | `$0997` | `81`    | Keyword             | `FOR`                   |
| `$0197`     | `$0998` | `F3 01` | Variable reference  | INT slot 1 (`I%`)       |
| `$0199`     | `$099A` | `C5`    | Keyword             | `=`                     |
| `$019A`     | `$099B` | `EC 01` | 8-bit integer       | 1                       |
| `$019C`     | `$099D` | `B6`    | Keyword             | `TO`                    |
| `$019D`     | `$099E` | `F3 02` | Variable reference  | INT slot 2 (`N%`)       |
| `$019F`     | `$09A0` | `3A`    | Statement separator | `:`                     |
| `$01A0`     | `$09A1` | `86`    | Keyword             | `READ`                  |
| `$01A1`     | `$09A2` | `F7 00` | Variable reference  | STR array slot 0 (`F$`) |
| `$01A3`     | `$09A4` | `28`    | Character           | `"("`                   |
| `$01A4`     | `$09A5` | `F3 01` | Variable reference  | INT slot 1 (`I%`)       |
| `$01A6`     | `$09A7` | `29`    | Character           | `")"`                   |
| `$01A7`     | `$09A8` | `2C`    | Character           | `","`                   |
| `$01A8`     | `$09A9` | `F6 00` | Variable reference  | INT array slot 0 (`K%`) |
| `$01AA`     | `$09AB` | `28`    | Character           | `"("`                   |
| `$01AB`     | `$09AC` | `F3 01` | Variable reference  | INT slot 1 (`I%`)       |
| `$01AD`     | `$09AE` | `29`    | Character           | `")"`                   |
| `$01AE`     | `$09AF` | `2C`    | Character           | `","`                   |
| `$01AF`     | `$09B0` | `F7 01` | Variable reference  | STR array slot 1 (`T$`) |
| `$01B1`     | `$09B2` | `28`    | Character           | `"("`                   |
| `$01B2`     | `$09B3` | `F3 01` | Variable reference  | INT slot 1 (`I%`)       |
| `$01B4`     | `$09B5` | `29`    | Character           | `")"`                   |
| `$01B5`     | `$09B6` | `3A`    | Statement separator | `:`                     |
| `$01B6`     | `$09B7` | `81`    | Keyword             | `FOR`                   |
| `$01B7`     | `$09B8` | `F3 07` | Variable reference  | INT slot 7 (`J%`)       |
| `$01B9`     | `$09BA` | `C5`    | Keyword             | `=`                     |
| `$01BA`     | `$09BB` | `EC 01` | 8-bit integer       | 1                       |
| `$01BC`     | `$09BD` | `B6`    | Keyword             | `TO`                    |
| `$01BD`     | `$09BE` | `EC 04` | 8-bit integer       | 4                       |
| `$01BF`     | `$09C0` | `3A`    | Statement separator | `:`                     |
| `$01C0`     | `$09C1` | `86`    | Keyword             | `READ`                  |
| `$01C1`     | `$09C2` | `F7 02` | Variable reference  | STR array slot 2 (`L$`) |
| `$01C3`     | `$09C4` | `28`    | Character           | `"("`                   |
| `$01C4`     | `$09C5` | `F3 01` | Variable reference  | INT slot 1 (`I%`)       |
| `$01C6`     | `$09C7` | `2C`    | Character           | `","`                   |
| `$01C7`     | `$09C8` | `F3 07` | Variable reference  | INT slot 7 (`J%`)       |
| `$01C9`     | `$09CA` | `29`    | Character           | `")"`                   |
| `$01CA`     | `$09CB` | `3A`    | Statement separator | `:`                     |
| `$01CB`     | `$09CC` | `82`    | Keyword             | `NEXT`                  |
| `$01CC`     | `$09CD` | `F3 07` | Variable reference  | INT slot 7 (`J%`)       |
| `$01CE`     | `$09CF` | `2C`    | Character           | `","`                   |
| `$01CF`     | `$09D0` | `F3 01` | Variable reference  | INT slot 1 (`I%`)       |
| `$01D1`     | `$09D2` | `00`    | Line terminator     | `$00`                   |

### Line 60

| File offset | Address | Bytes      | Field           | Value   |
| ----------- | ------- | ---------- | --------------- | ------- |
| `$01D2`     | `$09D3` | `E9 09`    | Next line       | `$09E9` |
| `$01D4`     | `$09D5` | `3C 00`    | Line number     | 60      |
| `$01D6`     | `$09D7` | `A5`       | Keyword         | `IF`    |
| `$01D7`     | `$09D8` | `D6`       | Keyword         | `PEEK`  |
| `$01D8`     | `$09D9` | `28`       | Character       | `"("`   |
| `$01D9`     | `$09DA` | `EF 1F C0` | 16-bit integer  | `$C01F` |
| `$01DC`     | `$09DD` | `29`       | Character       | `")"`   |
| `$01DD`     | `$09DE` | `C4`       | Keyword         | `>`     |
| `$01DE`     | `$09DF` | `EC 7F`    | 8-bit integer   | 127     |
| `$01E0`     | `$09E1` | `B9`       | Keyword         | `THEN`  |
| `$01E1`     | `$09E2` | `B0`       | Keyword         | `PRINT` |
| `$01E2`     | `$09E3` | `DB`       | Keyword         | `CHR$`  |
| `$01E3`     | `$09E4` | `28`       | Character       | `"("`   |
| `$01E4`     | `$09E5` | `EC 15`    | 8-bit integer   | 21      |
| `$01E6`     | `$09E7` | `29`       | Character       | `")"`   |
| `$01E7`     | `$09E8` | `00`       | Line terminator | `$00`   |

### Line 70

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$01E8`     | `$09E9` | `EE 09` | Next line       | `$09EE` |
| `$01EA`     | `$09EB` | `46 00` | Line number     | 70      |
| `$01EC`     | `$09ED` | `00`    | Line terminator | `$00`   |

### Line 80

| File offset | Address | Bytes                                                | Field               | Value                         |
| ----------- | ------- | ---------------------------------------------------- | ------------------- | ----------------------------- |
| `$01ED`     | `$09EE` | `3E 0A`                                              | Next line           | `$0A3E`                       |
| `$01EF`     | `$09F0` | `50 00`                                              | Line number         | 80                            |
| `$01F1`     | `$09F2` | `B0`                                                 | Keyword             | `PRINT`                       |
| `$01F2`     | `$09F3` | `F4 00`                                              | Variable reference  | STR slot 0 (`D$`)             |
| `$01F4`     | `$09F5` | `F1 06 50 52 45 46 49 58`                            | String literal      | 6 bytes, `"PREFIX"`           |
| `$01FC`     | `$09FD` | `3A`                                                 | Statement separator | `:`                           |
| `$01FD`     | `$09FE` | `84`                                                 | Keyword             | `INPUT`                       |
| `$01FE`     | `$09FF` | `F4 01`                                              | Variable reference  | STR slot 1 (`P$`)             |
| `$0200`     | `$0A01` | `3A`                                                 | Statement separator | `:`                           |
| `$0201`     | `$0A02` | `A5`                                                 | Keyword             | `IF`                          |
| `$0202`     | `$0A03` | `DE`                                                 | Keyword             | `RIGHT$`                      |
| `$0203`     | `$0A04` | `28`                                                 | Character           | `"("`                         |
| `$0204`     | `$0A05` | `F4 01`                                              | Variable reference  | STR slot 1 (`P$`)             |
| `$0206`     | `$0A07` | `2C`                                                 | Character           | `","`                         |
| `$0207`     | `$0A08` | `EC 09`                                              | 8-bit integer       | 9                             |
| `$0209`     | `$0A0A` | `29`                                                 | Character           | `")"`                         |
| `$020A`     | `$0A0B` | `C6`                                                 | Keyword             | `<`                           |
| `$020B`     | `$0A0C` | `C4`                                                 | Keyword             | `>`                           |
| `$020C`     | `$0A0D` | `F1 09 45 58 41 4D 50 4C 45 53 2F`                   | String literal      | 9 bytes, `"EXAMPLES/"`        |
| `$0217`     | `$0A18` | `B9`                                                 | Keyword             | `THEN`                        |
| `$0218`     | `$0A19` | `B0`                                                 | Keyword             | `PRINT`                       |
| `$0219`     | `$0A1A` | `F4 00`                                              | Variable reference  | STR slot 0 (`D$`)             |
| `$021B`     | `$0A1C` | `F1 0F 50 52 45 46 49 58 20 45 58 41 4D 50 4C 45 53` | String literal      | 15 bytes, `"PREFIX EXAMPLES"` |
| `$022C`     | `$0A2D` | `3A`                                                 | Statement separator | `:`                           |
| `$022D`     | `$0A2E` | `B0`                                                 | Keyword             | `PRINT`                       |
| `$022E`     | `$0A2F` | `F4 00`                                              | Variable reference  | STR slot 0 (`D$`)             |
| `$0230`     | `$0A31` | `F1 06 50 52 45 46 49 58`                            | String literal      | 6 bytes, `"PREFIX"`           |
| `$0238`     | `$0A39` | `3A`                                                 | Statement separator | `:`                           |
| `$0239`     | `$0A3A` | `84`                                                 | Keyword             | `INPUT`                       |
| `$023A`     | `$0A3B` | `F4 01`                                              | Variable reference  | STR slot 1 (`P$`)             |
| `$023C`     | `$0A3D` | `00`                                                 | Line terminator     | `$00`                         |

### Line 90

| File offset | Address | Bytes      | Field               | Value             |
| ----------- | ------- | ---------- | ------------------- | ----------------- |
| `$023D`     | `$0A3E` | `7A 0A`    | Next line           | `$0A7A`           |
| `$023F`     | `$0A40` | `5A 00`    | Line number         | 90                |
| `$0241`     | `$0A42` | `F4 02`    | Variable reference  | STR slot 2 (`V$`) |
| `$0243`     | `$0A44` | `C5`       | Keyword             | `=`               |
| `$0244`     | `$0A45` | `F1 01 2F` | String literal      | 1 bytes, `"/"`    |
| `$0247`     | `$0A48` | `3A`       | Statement separator | `:`               |
| `$0248`     | `$0A49` | `81`       | Keyword             | `FOR`             |
| `$0249`     | `$0A4A` | `F3 01`    | Variable reference  | INT slot 1 (`I%`) |
| `$024B`     | `$0A4C` | `C5`       | Keyword             | `=`               |
| `$024C`     | `$0A4D` | `EC 02`    | 8-bit integer       | 2                 |
| `$024E`     | `$0A4F` | `B6`       | Keyword             | `TO`              |
| `$024F`     | `$0A50` | `D7`       | Keyword             | `LEN`             |
| `$0250`     | `$0A51` | `28`       | Character           | `"("`             |
| `$0251`     | `$0A52` | `F4 01`    | Variable reference  | STR slot 1 (`P$`) |
| `$0253`     | `$0A54` | `29`       | Character           | `")"`             |
| `$0254`     | `$0A55` | `3A`       | Statement separator | `:`               |
| `$0255`     | `$0A56` | `A5`       | Keyword             | `IF`              |
| `$0256`     | `$0A57` | `DF`       | Keyword             | `MID$`            |
| `$0257`     | `$0A58` | `28`       | Character           | `"("`             |
| `$0258`     | `$0A59` | `F4 01`    | Variable reference  | STR slot 1 (`P$`) |
| `$025A`     | `$0A5B` | `2C`       | Character           | `","`             |
| `$025B`     | `$0A5C` | `F3 01`    | Variable reference  | INT slot 1 (`I%`) |
| `$025D`     | `$0A5E` | `2C`       | Character           | `","`             |
| `$025E`     | `$0A5F` | `EC 01`    | 8-bit integer       | 1                 |
| `$0260`     | `$0A61` | `29`       | Character           | `")"`             |
| `$0261`     | `$0A62` | `C5`       | Keyword             | `=`               |
| `$0262`     | `$0A63` | `F1 01 2F` | String literal      | 1 bytes, `"/"`    |
| `$0265`     | `$0A66` | `C2`       | Keyword             | `AND`             |
| `$0266`     | `$0A67` | `F4 02`    | Variable reference  | STR slot 2 (`V$`) |
| `$0268`     | `$0A69` | `C5`       | Keyword             | `=`               |
| `$0269`     | `$0A6A` | `F1 01 2F` | String literal      | 1 bytes, `"/"`    |
| `$026C`     | `$0A6D` | `B9`       | Keyword             | `THEN`            |
| `$026D`     | `$0A6E` | `F4 02`    | Variable reference  | STR slot 2 (`V$`) |
| `$026F`     | `$0A70` | `C5`       | Keyword             | `=`               |
| `$0270`     | `$0A71` | `DD`       | Keyword             | `LEFT$`           |
| `$0271`     | `$0A72` | `28`       | Character           | `"("`             |
| `$0272`     | `$0A73` | `F4 01`    | Variable reference  | STR slot 1 (`P$`) |
| `$0274`     | `$0A75` | `2C`       | Character           | `","`             |
| `$0275`     | `$0A76` | `F3 01`    | Variable reference  | INT slot 1 (`I%`) |
| `$0277`     | `$0A78` | `29`       | Character           | `")"`             |
| `$0278`     | `$0A79` | `00`       | Line terminator     | `$00`             |

### Line 95

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0279`     | `$0A7A` | `80 0A` | Next line       | `$0A80` |
| `$027B`     | `$0A7C` | `5F 00` | Line number     | 95      |
| `$027D`     | `$0A7E` | `82`    | Keyword         | `NEXT`  |
| `$027E`     | `$0A7F` | `00`    | Line terminator | `$00`   |

### Line 100

| File offset | Address | Bytes         | Field               | Value               |
| ----------- | ------- | ------------- | ------------------- | ------------------- |
| `$027F`     | `$0A80` | `AD 0A`       | Next line           | `$0AAD`             |
| `$0281`     | `$0A82` | `64 00`       | Line number         | 100                 |
| `$0283`     | `$0A84` | `A8`          | Keyword             | `GOSUB`             |
| `$0284`     | `$0A85` | `E6 0D E8 03` | Line target         | Line 1000 → `$0DE6` |
| `$0288`     | `$0A89` | `3A`          | Statement separator | `:`                 |
| `$0289`     | `$0A8A` | `A8`          | Keyword             | `GOSUB`             |
| `$028A`     | `$0A8B` | `48 0E 4C 04` | Line target         | Line 1100 → `$0E48` |
| `$028E`     | `$0A8F` | `3A`          | Statement separator | `:`                 |
| `$028F`     | `$0A90` | `F3 00`       | Variable reference  | INT slot 0 (`S%`)   |
| `$0291`     | `$0A92` | `C5`          | Keyword             | `=`                 |
| `$0292`     | `$0A93` | `D6`          | Keyword             | `PEEK`              |
| `$0293`     | `$0A94` | `28`          | Character           | `"("`               |
| `$0294`     | `$0A95` | `EF CF 03`    | 16-bit integer      | `$3CF`              |
| `$0297`     | `$0A98` | `29`          | Character           | `")"`               |
| `$0298`     | `$0A99` | `3A`          | Statement separator | `:`                 |
| `$0299`     | `$0A9A` | `A5`          | Keyword             | `IF`                |
| `$029A`     | `$0A9B` | `F3 00`       | Variable reference  | INT slot 0 (`S%`)   |
| `$029C`     | `$0A9D` | `C6`          | Keyword             | `<`                 |
| `$029D`     | `$0A9E` | `EC 01`       | 8-bit integer       | 1                   |
| `$029F`     | `$0AA0` | `C3`          | Keyword             | `OR`                |
| `$02A0`     | `$0AA1` | `F3 00`       | Variable reference  | INT slot 0 (`S%`)   |
| `$02A2`     | `$0AA3` | `C4`          | Keyword             | `>`                 |
| `$02A3`     | `$0AA4` | `F3 02`       | Variable reference  | INT slot 2 (`N%`)   |
| `$02A5`     | `$0AA6` | `B9`          | Keyword             | `THEN`              |
| `$02A6`     | `$0AA7` | `F3 00`       | Variable reference  | INT slot 0 (`S%`)   |
| `$02A8`     | `$0AA9` | `C5`          | Keyword             | `=`                 |
| `$02A9`     | `$0AAA` | `EC 01`       | 8-bit integer       | 1                   |
| `$02AB`     | `$0AAC` | `00`          | Line terminator     | `$00`               |

### Line 110

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$02AC`     | `$0AAD` | `B2 0A` | Next line       | `$0AB2` |
| `$02AE`     | `$0AAF` | `6E 00` | Line number     | 110     |
| `$02B0`     | `$0AB1` | `00`    | Line terminator | `$00`   |

### Line 120

| File offset | Address | Bytes         | Field           | Value              |
| ----------- | ------- | ------------- | --------------- | ------------------ |
| `$02B1`     | `$0AB2` | `BD 0A`       | Next line       | `$0ABD`            |
| `$02B3`     | `$0AB4` | `78 00`       | Line number     | 120                |
| `$02B5`     | `$0AB6` | `A1`          | Keyword         | `ONERR`            |
| `$02B6`     | `$0AB7` | `A4`          | Keyword         | `GOTO`             |
| `$02B7`     | `$0AB8` | `3C 0D 84 03` | Line target     | Line 900 → `$0D3C` |
| `$02BB`     | `$0ABC` | `00`          | Line terminator | `$00`              |

### Line 130

| File offset | Address | Bytes                              | Field                                 | Value     |
| ----------- | ------- | ---------------------------------- | ------------------------------------- | --------- |
| `$02BC`     | `$0ABD` | `D2 0A`                            | Next line                             | `$0AD2`   |
| `$02BE`     | `$0ABF` | `82 00`                            | Line number                           | 130       |
| `$02C0`     | `$0AC1` | `88`                               | Keyword                               | `TEXT`    |
| `$02C1`     | `$0AC2` | `3A`                               | Statement separator                   | `:`       |
| `$02C2`     | `$0AC3` | `A7`                               | Keyword                               | `&`       |
| `$02C3`     | `$0AC4` | `30 2C 30 2C 31 35 2C 30 2C 22 22` | Ampersand arguments (original tokens) | See bytes |
| `$02CE`     | `$0ACF` | `3A`                               | Statement separator                   | `:`       |
| `$02CF`     | `$0AD0` | `96`                               | Keyword                               | `HOME`    |
| `$02D0`     | `$0AD1` | `00`                               | Line terminator                       | `$00`     |

### Line 135

| File offset | Address | Bytes                                                                                                               | Field                                 | Value     |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------- | ------------------------------------- | --------- |
| `$02D1`     | `$0AD2` | `FE 0A`                                                                                                             | Next line                             | `$0AFE`   |
| `$02D3`     | `$0AD4` | `87 00`                                                                                                             | Line number                           | 135       |
| `$02D5`     | `$0AD6` | `A7`                                                                                                                | Keyword                               | `&`       |
| `$02D6`     | `$0AD7` | `30 2C 30 2C 54 42 25 2C 34 30 2C 22 20 56 4D 36 35 30 32 20 2F 2F 65 3A 20 74 68 65 20 65 78 61 6D 70 6C 65 73 22` | Ampersand arguments (original tokens) | See bytes |
| `$02FC`     | `$0AFD` | `00`                                                                                                                | Line terminator                       | `$00`     |

### Line 160

| File offset | Address | Bytes                                                                                                                        | Field               | Value                                                 |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | ------------------- | ----------------------------------------------------- |
| `$02FD`     | `$0AFE` | `3D 0B`                                                                                                                      | Next line           | `$0B3D`                                               |
| `$02FF`     | `$0B00` | `A0 00`                                                                                                                      | Line number         | 160                                                   |
| `$0301`     | `$0B02` | `A5`                                                                                                                         | Keyword             | `IF`                                                  |
| `$0302`     | `$0B03` | `F3 04`                                                                                                                      | Variable reference  | INT slot 4 (`SL%`)                                    |
| `$0304`     | `$0B05` | `C5`                                                                                                                         | Keyword             | `=`                                                   |
| `$0305`     | `$0B06` | `EC 00`                                                                                                                      | 8-bit integer       | 0                                                     |
| `$0307`     | `$0B08` | `B9`                                                                                                                         | Keyword             | `THEN`                                                |
| `$0308`     | `$0B09` | `9E`                                                                                                                         | Keyword             | `VTAB`                                                |
| `$0309`     | `$0B0A` | `EC 17`                                                                                                                      | 8-bit integer       | 23                                                    |
| `$030B`     | `$0B0C` | `3A`                                                                                                                         | Statement separator | `:`                                                   |
| `$030C`     | `$0B0D` | `95`                                                                                                                         | Keyword             | `HTAB`                                                |
| `$030D`     | `$0B0E` | `EC 01`                                                                                                                      | 8-bit integer       | 1                                                     |
| `$030F`     | `$0B10` | `3A`                                                                                                                         | Statement separator | `:`                                                   |
| `$0310`     | `$0B11` | `B0`                                                                                                                         | Keyword             | `PRINT`                                               |
| `$0311`     | `$0B12` | `F1 27 4E 6F 20 76 69 64 65 6F 20 63 61 72 64 3A 20 6F 6E 6C 79 20 49 4D 55 2E 54 49 4D 45 52 2C 20 50 4C 41 59 2E 4D 4F 44` | String literal      | 39 bytes, `"No video card: only IMU.TIMER, PLAY.MOD"` |
| `$033A`     | `$0B3B` | `3B`                                                                                                                         | Character           | `";"`                                                 |
| `$033B`     | `$0B3C` | `00`                                                                                                                         | Line terminator     | `$00`                                                 |

### Line 170

| File offset | Address | Bytes                                                                                                                                                            | Field                                 | Value     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------- | --------- |
| `$033C`     | `$0B3D` | `78 0B`                                                                                                                                                          | Next line                             | `$0B78`   |
| `$033E`     | `$0B3F` | `AA 00`                                                                                                                                                          | Line number                           | 170       |
| `$0340`     | `$0B41` | `A7`                                                                                                                                                             | Keyword                               | `&`       |
| `$0341`     | `$0B42` | `32 33 2C 30 2C 4B 42 25 2C 34 30 2C 22 20 41 72 72 6F 77 73 3A 20 63 68 6F 6F 73 65 20 20 52 65 74 75 72 6E 3A 20 72 75 6E 20 20 45 73 63 3A 20 71 75 69 74 22` | Ampersand arguments (original tokens) | See bytes |
| `$0376`     | `$0B77` | `00`                                                                                                                                                             | Line terminator                       | `$00`     |

### Line 180

| File offset | Address | Bytes            | Field                                 | Value     |
| ----------- | ------- | ---------------- | ------------------------------------- | --------- |
| `$0377`     | `$0B78` | `83 0B`          | Next line                             | `$0B83`   |
| `$0379`     | `$0B7A` | `B4 00`          | Line number                           | 180       |
| `$037B`     | `$0B7C` | `A7`             | Keyword                               | `&`       |
| `$037C`     | `$0B7D` | `4D 53 25 2C 30` | Ampersand arguments (original tokens) | See bytes |
| `$0381`     | `$0B82` | `00`             | Line terminator                       | `$00`     |

### Line 200

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0382`     | `$0B83` | `88 0B` | Next line       | `$0B88` |
| `$0384`     | `$0B85` | `C8 00` | Line number     | 200     |
| `$0386`     | `$0B87` | `00`    | Line terminator | `$00`   |

### Line 210

| File offset | Address | Bytes   | Field               | Value             |
| ----------- | ------- | ------- | ------------------- | ----------------- |
| `$0387`     | `$0B88` | `9F 0B` | Next line           | `$0B9F`           |
| `$0389`     | `$0B8A` | `D2 00` | Line number         | 210               |
| `$038B`     | `$0B8C` | `B3`    | Keyword             | `GET`             |
| `$038C`     | `$0B8D` | `F4 03` | Variable reference  | STR slot 3 (`K$`) |
| `$038E`     | `$0B8F` | `3A`    | Statement separator | `:`               |
| `$038F`     | `$0B90` | `F3 03` | Variable reference  | INT slot 3 (`K%`) |
| `$0391`     | `$0B92` | `C5`    | Keyword             | `=`               |
| `$0392`     | `$0B93` | `DA`    | Keyword             | `ASC`             |
| `$0393`     | `$0B94` | `28`    | Character           | `"("`             |
| `$0394`     | `$0B95` | `F4 03` | Variable reference  | STR slot 3 (`K$`) |
| `$0396`     | `$0B97` | `29`    | Character           | `")"`             |
| `$0397`     | `$0B98` | `3A`    | Statement separator | `:`               |
| `$0398`     | `$0B99` | `F3 06` | Variable reference  | INT slot 6 (`O%`) |
| `$039A`     | `$0B9B` | `C5`    | Keyword             | `=`               |
| `$039B`     | `$0B9C` | `F3 00` | Variable reference  | INT slot 0 (`S%`) |
| `$039D`     | `$0B9E` | `00`    | Line terminator     | `$00`             |

### Line 220

| File offset | Address | Bytes   | Field               | Value             |
| ----------- | ------- | ------- | ------------------- | ----------------- |
| `$039E`     | `$0B9F` | `C6 0B` | Next line           | `$0BC6`           |
| `$03A0`     | `$0BA1` | `DC 00` | Line number         | 220               |
| `$03A2`     | `$0BA3` | `A5`    | Keyword             | `IF`              |
| `$03A3`     | `$0BA4` | `F3 03` | Variable reference  | INT slot 3 (`K%`) |
| `$03A5`     | `$0BA6` | `C5`    | Keyword             | `=`               |
| `$03A6`     | `$0BA7` | `EC 0B` | 8-bit integer       | 11                |
| `$03A8`     | `$0BA9` | `C3`    | Keyword             | `OR`              |
| `$03A9`     | `$0BAA` | `F3 03` | Variable reference  | INT slot 3 (`K%`) |
| `$03AB`     | `$0BAC` | `C5`    | Keyword             | `=`               |
| `$03AC`     | `$0BAD` | `EC 08` | 8-bit integer       | 8                 |
| `$03AE`     | `$0BAF` | `B9`    | Keyword             | `THEN`            |
| `$03AF`     | `$0BB0` | `F3 00` | Variable reference  | INT slot 0 (`S%`) |
| `$03B1`     | `$0BB2` | `C5`    | Keyword             | `=`               |
| `$03B2`     | `$0BB3` | `F3 00` | Variable reference  | INT slot 0 (`S%`) |
| `$03B4`     | `$0BB5` | `BE`    | Keyword             | `-`               |
| `$03B5`     | `$0BB6` | `EC 01` | 8-bit integer       | 1                 |
| `$03B7`     | `$0BB8` | `3A`    | Statement separator | `:`               |
| `$03B8`     | `$0BB9` | `A5`    | Keyword             | `IF`              |
| `$03B9`     | `$0BBA` | `F3 00` | Variable reference  | INT slot 0 (`S%`) |
| `$03BB`     | `$0BBC` | `C6`    | Keyword             | `<`               |
| `$03BC`     | `$0BBD` | `EC 01` | 8-bit integer       | 1                 |
| `$03BE`     | `$0BBF` | `B9`    | Keyword             | `THEN`            |
| `$03BF`     | `$0BC0` | `F3 00` | Variable reference  | INT slot 0 (`S%`) |
| `$03C1`     | `$0BC2` | `C5`    | Keyword             | `=`               |
| `$03C2`     | `$0BC3` | `F3 02` | Variable reference  | INT slot 2 (`N%`) |
| `$03C4`     | `$0BC5` | `00`    | Line terminator     | `$00`             |

### Line 230

| File offset | Address | Bytes   | Field               | Value             |
| ----------- | ------- | ------- | ------------------- | ----------------- |
| `$03C5`     | `$0BC6` | `ED 0B` | Next line           | `$0BED`           |
| `$03C7`     | `$0BC8` | `E6 00` | Line number         | 230               |
| `$03C9`     | `$0BCA` | `A5`    | Keyword             | `IF`              |
| `$03CA`     | `$0BCB` | `F3 03` | Variable reference  | INT slot 3 (`K%`) |
| `$03CC`     | `$0BCD` | `C5`    | Keyword             | `=`               |
| `$03CD`     | `$0BCE` | `EC 0A` | 8-bit integer       | 10                |
| `$03CF`     | `$0BD0` | `C3`    | Keyword             | `OR`              |
| `$03D0`     | `$0BD1` | `F3 03` | Variable reference  | INT slot 3 (`K%`) |
| `$03D2`     | `$0BD3` | `C5`    | Keyword             | `=`               |
| `$03D3`     | `$0BD4` | `EC 15` | 8-bit integer       | 21                |
| `$03D5`     | `$0BD6` | `B9`    | Keyword             | `THEN`            |
| `$03D6`     | `$0BD7` | `F3 00` | Variable reference  | INT slot 0 (`S%`) |
| `$03D8`     | `$0BD9` | `C5`    | Keyword             | `=`               |
| `$03D9`     | `$0BDA` | `F3 00` | Variable reference  | INT slot 0 (`S%`) |
| `$03DB`     | `$0BDC` | `BD`    | Keyword             | `+`               |
| `$03DC`     | `$0BDD` | `EC 01` | 8-bit integer       | 1                 |
| `$03DE`     | `$0BDF` | `3A`    | Statement separator | `:`               |
| `$03DF`     | `$0BE0` | `A5`    | Keyword             | `IF`              |
| `$03E0`     | `$0BE1` | `F3 00` | Variable reference  | INT slot 0 (`S%`) |
| `$03E2`     | `$0BE3` | `C4`    | Keyword             | `>`               |
| `$03E3`     | `$0BE4` | `F3 02` | Variable reference  | INT slot 2 (`N%`) |
| `$03E5`     | `$0BE6` | `B9`    | Keyword             | `THEN`            |
| `$03E6`     | `$0BE7` | `F3 00` | Variable reference  | INT slot 0 (`S%`) |
| `$03E8`     | `$0BE9` | `C5`    | Keyword             | `=`               |
| `$03E9`     | `$0BEA` | `EC 01` | 8-bit integer       | 1                 |
| `$03EB`     | `$0BEC` | `00`    | Line terminator     | `$00`             |

### Line 240

| File offset | Address | Bytes         | Field              | Value              |
| ----------- | ------- | ------------- | ------------------ | ------------------ |
| `$03EC`     | `$0BED` | `FE 0B`       | Next line          | `$0BFE`            |
| `$03EE`     | `$0BEF` | `F0 00`       | Line number        | 240                |
| `$03F0`     | `$0BF1` | `A5`          | Keyword            | `IF`               |
| `$03F1`     | `$0BF2` | `F3 03`       | Variable reference | INT slot 3 (`K%`)  |
| `$03F3`     | `$0BF4` | `C5`          | Keyword            | `=`                |
| `$03F4`     | `$0BF5` | `EC 0D`       | 8-bit integer      | 13                 |
| `$03F6`     | `$0BF7` | `B9`          | Keyword            | `THEN`             |
| `$03F7`     | `$0BF8` | `A4`          | Keyword            | `GOTO`             |
| `$03F8`     | `$0BF9` | `4A 0C F4 01` | Line target        | Line 500 → `$0C4A` |
| `$03FC`     | `$0BFD` | `00`          | Line terminator    | `$00`              |

### Line 250

| File offset | Address | Bytes         | Field              | Value              |
| ----------- | ------- | ------------- | ------------------ | ------------------ |
| `$03FD`     | `$0BFE` | `0F 0C`       | Next line          | `$0C0F`            |
| `$03FF`     | `$0C00` | `FA 00`       | Line number        | 250                |
| `$0401`     | `$0C02` | `A5`          | Keyword            | `IF`               |
| `$0402`     | `$0C03` | `F3 03`       | Variable reference | INT slot 3 (`K%`)  |
| `$0404`     | `$0C05` | `C5`          | Keyword            | `=`                |
| `$0405`     | `$0C06` | `EC 1B`       | 8-bit integer      | 27                 |
| `$0407`     | `$0C08` | `B9`          | Keyword            | `THEN`             |
| `$0408`     | `$0C09` | `A4`          | Keyword            | `GOTO`             |
| `$0409`     | `$0C0A` | `2D 0C 18 01` | Line target        | Line 280 → `$0C2D` |
| `$040D`     | `$0C0E` | `00`          | Line terminator    | `$00`              |

### Line 260

| File offset | Address | Bytes               | Field                                 | Value             |
| ----------- | ------- | ------------------- | ------------------------------------- | ----------------- |
| `$040E`     | `$0C0F` | `23 0C`             | Next line                             | `$0C23`           |
| `$0410`     | `$0C11` | `04 01`             | Line number                           | 260               |
| `$0412`     | `$0C13` | `A5`                | Keyword                               | `IF`              |
| `$0413`     | `$0C14` | `F3 00`             | Variable reference                    | INT slot 0 (`S%`) |
| `$0415`     | `$0C16` | `C6`                | Keyword                               | `<`               |
| `$0416`     | `$0C17` | `C4`                | Keyword                               | `>`               |
| `$0417`     | `$0C18` | `F3 06`             | Variable reference                    | INT slot 6 (`O%`) |
| `$0419`     | `$0C1A` | `B9`                | Keyword                               | `THEN`            |
| `$041A`     | `$0C1B` | `A7`                | Keyword                               | `&`               |
| `$041B`     | `$0C1C` | `4D 53 25 2C 4F 25` | Ampersand arguments (original tokens) | See bytes         |
| `$0421`     | `$0C22` | `00`                | Line terminator                       | `$00`             |

### Line 270

| File offset | Address | Bytes         | Field           | Value              |
| ----------- | ------- | ------------- | --------------- | ------------------ |
| `$0422`     | `$0C23` | `2D 0C`       | Next line       | `$0C2D`            |
| `$0424`     | `$0C25` | `0E 01`       | Line number     | 270                |
| `$0426`     | `$0C27` | `A4`          | Keyword         | `GOTO`             |
| `$0427`     | `$0C28` | `88 0B D2 00` | Line target     | Line 210 → `$0B88` |
| `$042B`     | `$0C2C` | `00`          | Line terminator | `$00`              |

### Line 280

| File offset | Address | Bytes      | Field               | Value              |
| ----------- | ------- | ---------- | ------------------- | ------------------ |
| `$042C`     | `$0C2D` | `4A 0C`    | Next line           | `$0C4A`            |
| `$042E`     | `$0C2F` | `18 01`    | Line number         | 280                |
| `$0430`     | `$0C31` | `AF`       | Keyword             | `POKE`             |
| `$0431`     | `$0C32` | `EF CF 03` | 16-bit integer      | `$3CF`             |
| `$0434`     | `$0C35` | `2C`       | Character           | `","`              |
| `$0435`     | `$0C36` | `F3 00`    | Variable reference  | INT slot 0 (`S%`)  |
| `$0437`     | `$0C38` | `3A`       | Statement separator | `:`                |
| `$0438`     | `$0C39` | `AF`       | Keyword             | `POKE`             |
| `$0439`     | `$0C3A` | `EF 0E C0` | 16-bit integer      | `$C00E`            |
| `$043C`     | `$0C3D` | `2C`       | Character           | `","`              |
| `$043D`     | `$0C3E` | `EC 00`    | 8-bit integer       | 0                  |
| `$043F`     | `$0C40` | `3A`       | Statement separator | `:`                |
| `$0440`     | `$0C41` | `B0`       | Keyword             | `PRINT`            |
| `$0441`     | `$0C42` | `F4 04`    | Variable reference  | STR slot 4 (`CR$`) |
| `$0443`     | `$0C44` | `3B`       | Character           | `";"`              |
| `$0444`     | `$0C45` | `3A`       | Statement separator | `:`                |
| `$0445`     | `$0C46` | `96`       | Keyword             | `HOME`             |
| `$0446`     | `$0C47` | `3A`       | Statement separator | `:`                |
| `$0447`     | `$0C48` | `80`       | Keyword             | `END`              |
| `$0448`     | `$0C49` | `00`       | Line terminator     | `$00`              |

### Line 500

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0449`     | `$0C4A` | `4F 0C` | Next line       | `$0C4F` |
| `$044B`     | `$0C4C` | `F4 01` | Line number     | 500     |
| `$044D`     | `$0C4E` | `00`    | Line terminator | `$00`   |

### Line 510

| File offset | Address | Bytes                                    | Field               | Value                     |
| ----------- | ------- | ---------------------------------------- | ------------------- | ------------------------- |
| `$044E`     | `$0C4F` | `83 0C`                                  | Next line           | `$0C83`                   |
| `$0450`     | `$0C51` | `FE 01`                                  | Line number         | 510                       |
| `$0452`     | `$0C53` | `AF`                                     | Keyword             | `POKE`                    |
| `$0453`     | `$0C54` | `EF CF 03`                               | 16-bit integer      | `$3CF`                    |
| `$0456`     | `$0C57` | `2C`                                     | Character           | `","`                     |
| `$0457`     | `$0C58` | `F3 00`                                  | Variable reference  | INT slot 0 (`S%`)         |
| `$0459`     | `$0C5A` | `3A`                                     | Statement separator | `:`                       |
| `$045A`     | `$0C5B` | `AF`                                     | Keyword             | `POKE`                    |
| `$045B`     | `$0C5C` | `EF 0E C0`                               | 16-bit integer      | `$C00E`                   |
| `$045E`     | `$0C5F` | `2C`                                     | Character           | `","`                     |
| `$045F`     | `$0C60` | `EC 00`                                  | 8-bit integer       | 0                         |
| `$0461`     | `$0C62` | `3A`                                     | Statement separator | `:`                       |
| `$0462`     | `$0C63` | `B0`                                     | Keyword             | `PRINT`                   |
| `$0463`     | `$0C64` | `F4 04`                                  | Variable reference  | STR slot 4 (`CR$`)        |
| `$0465`     | `$0C66` | `3B`                                     | Character           | `";"`                     |
| `$0466`     | `$0C67` | `3A`                                     | Statement separator | `:`                       |
| `$0467`     | `$0C68` | `88`                                     | Keyword             | `TEXT`                    |
| `$0468`     | `$0C69` | `3A`                                     | Statement separator | `:`                       |
| `$0469`     | `$0C6A` | `A5`                                     | Keyword             | `IF`                      |
| `$046A`     | `$0C6B` | `F7 00`                                  | Variable reference  | STR array slot 0 (`F$`)   |
| `$046C`     | `$0C6D` | `28`                                     | Character           | `"("`                     |
| `$046D`     | `$0C6E` | `F3 00`                                  | Variable reference  | INT slot 0 (`S%`)         |
| `$046F`     | `$0C70` | `29`                                     | Character           | `")"`                     |
| `$0470`     | `$0C71` | `C6`                                     | Keyword             | `<`                       |
| `$0471`     | `$0C72` | `C4`                                     | Keyword             | `>`                       |
| `$0472`     | `$0C73` | `F1 0B 53 43 52 4F 4C 4C 2E 54 45 58 54` | String literal      | 11 bytes, `"SCROLL.TEXT"` |
| `$047F`     | `$0C80` | `B9`                                     | Keyword             | `THEN`                    |
| `$0480`     | `$0C81` | `96`                                     | Keyword             | `HOME`                    |
| `$0481`     | `$0C82` | `00`                                     | Line terminator     | `$00`                     |

### Line 520

| File offset | Address | Bytes                                          | Field               | Value                       |
| ----------- | ------- | ---------------------------------------------- | ------------------- | --------------------------- |
| `$0482`     | `$0C83` | `BA 0C`                                        | Next line           | `$0CBA`                     |
| `$0484`     | `$0C85` | `08 02`                                        | Line number         | 520                         |
| `$0486`     | `$0C87` | `A5`                                           | Keyword             | `IF`                        |
| `$0487`     | `$0C88` | `F6 00`                                        | Variable reference  | INT array slot 0 (`K%`)     |
| `$0489`     | `$0C8A` | `28`                                           | Character           | `"("`                       |
| `$048A`     | `$0C8B` | `F3 00`                                        | Variable reference  | INT slot 0 (`S%`)           |
| `$048C`     | `$0C8D` | `29`                                           | Character           | `")"`                       |
| `$048D`     | `$0C8E` | `C5`                                           | Keyword             | `=`                         |
| `$048E`     | `$0C8F` | `EC 01`                                        | 8-bit integer       | 1                           |
| `$0490`     | `$0C91` | `B9`                                           | Keyword             | `THEN`                      |
| `$0491`     | `$0C92` | `B0`                                           | Keyword             | `PRINT`                     |
| `$0492`     | `$0C93` | `F4 00`                                        | Variable reference  | STR slot 0 (`D$`)           |
| `$0494`     | `$0C95` | `F1 07 50 52 45 46 49 58 20`                   | String literal      | 7 bytes, `"PREFIX "`        |
| `$049D`     | `$0C9E` | `F4 02`                                        | Variable reference  | STR slot 2 (`V$`)           |
| `$049F`     | `$0CA0` | `3A`                                           | Statement separator | `:`                         |
| `$04A0`     | `$0CA1` | `B0`                                           | Keyword             | `PRINT`                     |
| `$04A1`     | `$0CA2` | `F4 00`                                        | Variable reference  | STR slot 0 (`D$`)           |
| `$04A3`     | `$0CA4` | `F1 0D 52 55 4E 20 45 58 41 4D 50 4C 45 53 2F` | String literal      | 13 bytes, `"RUN EXAMPLES/"` |
| `$04B2`     | `$0CB3` | `F7 00`                                        | Variable reference  | STR array slot 0 (`F$`)     |
| `$04B4`     | `$0CB5` | `28`                                           | Character           | `"("`                       |
| `$04B5`     | `$0CB6` | `F3 00`                                        | Variable reference  | INT slot 0 (`S%`)           |
| `$04B7`     | `$0CB8` | `29`                                           | Character           | `")"`                       |
| `$04B8`     | `$0CB9` | `00`                                           | Line terminator     | `$00`                       |

### Line 530

| File offset | Address | Bytes                        | Field               | Value                   |
| ----------- | ------- | ---------------------------- | ------------------- | ----------------------- |
| `$04B9`     | `$0CBA` | `E8 0C`                      | Next line           | `$0CE8`                 |
| `$04BB`     | `$0CBC` | `12 02`                      | Line number         | 530                     |
| `$04BD`     | `$0CBE` | `A5`                         | Keyword             | `IF`                    |
| `$04BE`     | `$0CBF` | `F6 00`                      | Variable reference  | INT array slot 0 (`K%`) |
| `$04C0`     | `$0CC1` | `28`                         | Character           | `"("`                   |
| `$04C1`     | `$0CC2` | `F3 00`                      | Variable reference  | INT slot 0 (`S%`)       |
| `$04C3`     | `$0CC4` | `29`                         | Character           | `")"`                   |
| `$04C4`     | `$0CC5` | `C5`                         | Keyword             | `=`                     |
| `$04C5`     | `$0CC6` | `EC 02`                      | 8-bit integer       | 2                       |
| `$04C7`     | `$0CC8` | `B9`                         | Keyword             | `THEN`                  |
| `$04C8`     | `$0CC9` | `B0`                         | Keyword             | `PRINT`                 |
| `$04C9`     | `$0CCA` | `F4 00`                      | Variable reference  | STR slot 0 (`D$`)       |
| `$04CB`     | `$0CCC` | `F1 07 50 52 45 46 49 58 20` | String literal      | 7 bytes, `"PREFIX "`    |
| `$04D4`     | `$0CD5` | `F4 02`                      | Variable reference  | STR slot 2 (`V$`)       |
| `$04D6`     | `$0CD7` | `3A`                         | Statement separator | `:`                     |
| `$04D7`     | `$0CD8` | `B0`                         | Keyword             | `PRINT`                 |
| `$04D8`     | `$0CD9` | `F4 00`                      | Variable reference  | STR slot 0 (`D$`)       |
| `$04DA`     | `$0CDB` | `F1 04 52 55 4E 20`          | String literal      | 4 bytes, `"RUN "`       |
| `$04E0`     | `$0CE1` | `F7 00`                      | Variable reference  | STR array slot 0 (`F$`) |
| `$04E2`     | `$0CE3` | `28`                         | Character           | `"("`                   |
| `$04E3`     | `$0CE4` | `F3 00`                      | Variable reference  | INT slot 0 (`S%`)       |
| `$04E5`     | `$0CE6` | `29`                         | Character           | `")"`                   |
| `$04E6`     | `$0CE7` | `00`                         | Line terminator     | `$00`                   |

### Line 540

| File offset | Address | Bytes                  | Field              | Value                   |
| ----------- | ------- | ---------------------- | ------------------ | ----------------------- |
| `$04E7`     | `$0CE8` | `FD 0C`                | Next line          | `$0CFD`                 |
| `$04E9`     | `$0CEA` | `1C 02`                | Line number        | 540                     |
| `$04EB`     | `$0CEC` | `B0`                   | Keyword            | `PRINT`                 |
| `$04EC`     | `$0CED` | `F4 00`                | Variable reference | STR slot 0 (`D$`)       |
| `$04EE`     | `$0CEF` | `F1 05 42 52 55 4E 20` | String literal     | 5 bytes, `"BRUN "`      |
| `$04F5`     | `$0CF6` | `F7 00`                | Variable reference | STR array slot 0 (`F$`) |
| `$04F7`     | `$0CF8` | `28`                   | Character          | `"("`                   |
| `$04F8`     | `$0CF9` | `F3 00`                | Variable reference | INT slot 0 (`S%`)       |
| `$04FA`     | `$0CFB` | `29`                   | Character          | `")"`                   |
| `$04FB`     | `$0CFC` | `00`                   | Line terminator    | `$00`                   |

### Line 550

| File offset | Address | Bytes                     | Field               | Value                   |
| ----------- | ------- | ------------------------- | ------------------- | ----------------------- |
| `$04FC`     | `$0CFD` | `24 0D`                   | Next line           | `$0D24`                 |
| `$04FE`     | `$0CFF` | `26 02`                   | Line number         | 550                     |
| `$0500`     | `$0D01` | `A5`                      | Keyword             | `IF`                    |
| `$0501`     | `$0D02` | `F7 00`                   | Variable reference  | STR array slot 0 (`F$`) |
| `$0503`     | `$0D04` | `28`                      | Character           | `"("`                   |
| `$0504`     | `$0D05` | `F3 00`                   | Variable reference  | INT slot 0 (`S%`)       |
| `$0506`     | `$0D07` | `29`                      | Character           | `")"`                   |
| `$0507`     | `$0D08` | `C5`                      | Keyword             | `=`                     |
| `$0508`     | `$0D09` | `F1 06 45 58 50 41 4E 44` | String literal      | 6 bytes, `"EXPAND"`     |
| `$0510`     | `$0D11` | `B9`                      | Keyword             | `THEN`                  |
| `$0511`     | `$0D12` | `B3`                      | Keyword             | `GET`                   |
| `$0512`     | `$0D13` | `F4 03`                   | Variable reference  | STR slot 3 (`K$`)       |
| `$0514`     | `$0D15` | `3A`                      | Statement separator | `:`                     |
| `$0515`     | `$0D16` | `AF`                      | Keyword             | `POKE`                  |
| `$0516`     | `$0D17` | `EF 80 C0`                | 16-bit integer      | `$C080`                 |
| `$0519`     | `$0D1A` | `BD`                      | Keyword             | `+`                     |
| `$051A`     | `$0D1B` | `F3 04`                   | Variable reference  | INT slot 4 (`SL%`)      |
| `$051C`     | `$0D1D` | `BF`                      | Keyword             | `*`                     |
| `$051D`     | `$0D1E` | `ED 10`                   | 8-bit integer       | `$10`                   |
| `$051F`     | `$0D20` | `2C`                      | Character           | `","`                   |
| `$0520`     | `$0D21` | `EC 00`                   | 8-bit integer       | 0                       |
| `$0522`     | `$0D23` | `00`                      | Line terminator     | `$00`                   |

### Line 560

| File offset | Address | Bytes               | Field               | Value             |
| ----------- | ------- | ------------------- | ------------------- | ----------------- |
| `$0523`     | `$0D24` | `3C 0D`             | Next line           | `$0D3C`           |
| `$0525`     | `$0D26` | `30 02`             | Line number         | 560               |
| `$0527`     | `$0D28` | `88`                | Keyword             | `TEXT`            |
| `$0528`     | `$0D29` | `3A`                | Statement separator | `:`               |
| `$0529`     | `$0D2A` | `B0`                | Keyword             | `PRINT`           |
| `$052A`     | `$0D2B` | `F4 00`             | Variable reference  | STR slot 0 (`D$`) |
| `$052C`     | `$0D2D` | `F1 04 52 55 4E 20` | String literal      | 4 bytes, `"RUN "` |
| `$0532`     | `$0D33` | `F4 02`             | Variable reference  | STR slot 2 (`V$`) |
| `$0534`     | `$0D35` | `F1 04 44 45 4D 4F` | String literal      | 4 bytes, `"DEMO"` |
| `$053A`     | `$0D3B` | `00`                | Line terminator     | `$00`             |

### Line 900

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$053B`     | `$0D3C` | `41 0D` | Next line       | `$0D41` |
| `$053D`     | `$0D3E` | `84 03` | Line number     | 900     |
| `$053F`     | `$0D40` | `00`    | Line terminator | `$00`   |

### Line 901

| File offset | Address | Bytes   | Field               | Value             |
| ----------- | ------- | ------- | ------------------- | ----------------- |
| `$0540`     | `$0D41` | `55 0D` | Next line           | `$0D55`           |
| `$0542`     | `$0D43` | `85 03` | Line number         | 901               |
| `$0544`     | `$0D45` | `F3 05` | Variable reference  | INT slot 5 (`E%`) |
| `$0546`     | `$0D47` | `C5`    | Keyword             | `=`               |
| `$0547`     | `$0D48` | `D6`    | Keyword             | `PEEK`            |
| `$0548`     | `$0D49` | `28`    | Character           | `"("`             |
| `$0549`     | `$0D4A` | `ED DE` | 8-bit integer       | `$DE`             |
| `$054B`     | `$0D4C` | `29`    | Character           | `")"`             |
| `$054C`     | `$0D4D` | `3A`    | Statement separator | `:`               |
| `$054D`     | `$0D4E` | `AF`    | Keyword             | `POKE`            |
| `$054E`     | `$0D4F` | `ED D8` | 8-bit integer       | `$D8`             |
| `$0550`     | `$0D51` | `2C`    | Character           | `","`             |
| `$0551`     | `$0D52` | `EC 00` | 8-bit integer       | 0                 |
| `$0553`     | `$0D54` | `00`    | Line terminator     | `$00`             |

### Line 905

| File offset | Address | Bytes         | Field              | Value              |
| ----------- | ------- | ------------- | ------------------ | ------------------ |
| `$0554`     | `$0D55` | `66 0D`       | Next line          | `$0D66`            |
| `$0556`     | `$0D57` | `89 03`       | Line number        | 905                |
| `$0558`     | `$0D59` | `A5`          | Keyword            | `IF`               |
| `$0559`     | `$0D5A` | `F3 05`       | Variable reference | INT slot 5 (`E%`)  |
| `$055B`     | `$0D5C` | `C5`          | Keyword            | `=`                |
| `$055C`     | `$0D5D` | `EC FF`       | 8-bit integer      | 255                |
| `$055E`     | `$0D5F` | `B9`          | Keyword            | `THEN`             |
| `$055F`     | `$0D60` | `A4`          | Keyword            | `GOTO`             |
| `$0560`     | `$0D61` | `2D 0C 18 01` | Line target        | Line 280 → `$0C2D` |
| `$0564`     | `$0D65` | `00`          | Line terminator    | `$00`              |

### Line 910

| File offset | Address | Bytes                              | Field               | Value                   |
| ----------- | ------- | ---------------------------------- | ------------------- | ----------------------- |
| `$0565`     | `$0D66` | `A7 0D`                            | Next line           | `$0DA7`                 |
| `$0567`     | `$0D68` | `8E 03`                            | Line number         | 910                     |
| `$0569`     | `$0D6A` | `AF`                               | Keyword             | `POKE`                  |
| `$056A`     | `$0D6B` | `EF 0E C0`                         | 16-bit integer      | `$C00E`                 |
| `$056D`     | `$0D6E` | `2C`                               | Character           | `","`                   |
| `$056E`     | `$0D6F` | `EC 00`                            | 8-bit integer       | 0                       |
| `$0570`     | `$0D71` | `3A`                               | Statement separator | `:`                     |
| `$0571`     | `$0D72` | `B0`                               | Keyword             | `PRINT`                 |
| `$0572`     | `$0D73` | `F4 00`                            | Variable reference  | STR slot 0 (`D$`)       |
| `$0574`     | `$0D75` | `F1 07 50 52 45 46 49 58 20`       | String literal      | 7 bytes, `"PREFIX "`    |
| `$057D`     | `$0D7E` | `F4 01`                            | Variable reference  | STR slot 1 (`P$`)       |
| `$057F`     | `$0D80` | `3A`                               | Statement separator | `:`                     |
| `$0580`     | `$0D81` | `B0`                               | Keyword             | `PRINT`                 |
| `$0581`     | `$0D82` | `F4 04`                            | Variable reference  | STR slot 4 (`CR$`)      |
| `$0583`     | `$0D84` | `3B`                               | Character           | `";"`                   |
| `$0584`     | `$0D85` | `3A`                               | Statement separator | `:`                     |
| `$0585`     | `$0D86` | `88`                               | Keyword             | `TEXT`                  |
| `$0586`     | `$0D87` | `3A`                               | Statement separator | `:`                     |
| `$0587`     | `$0D88` | `96`                               | Keyword             | `HOME`                  |
| `$0588`     | `$0D89` | `3A`                               | Statement separator | `:`                     |
| `$0589`     | `$0D8A` | `B0`                               | Keyword             | `PRINT`                 |
| `$058A`     | `$0D8B` | `F1 06 45 72 72 6F 72 20`          | String literal      | 6 bytes, `"Error "`     |
| `$0592`     | `$0D93` | `F3 05`                            | Variable reference  | INT slot 5 (`E%`)       |
| `$0594`     | `$0D95` | `F1 09 20 72 75 6E 6E 69 6E 67 20` | String literal      | 9 bytes, `" running "`  |
| `$059F`     | `$0DA0` | `F7 00`                            | Variable reference  | STR array slot 0 (`F$`) |
| `$05A1`     | `$0DA2` | `28`                               | Character           | `"("`                   |
| `$05A2`     | `$0DA3` | `F3 00`                            | Variable reference  | INT slot 0 (`S%`)       |
| `$05A4`     | `$0DA5` | `29`                               | Character           | `")"`                   |
| `$05A5`     | `$0DA6` | `00`                               | Line terminator     | `$00`                   |

### Line 920

| File offset | Address | Bytes                                             | Field              | Value                        |
| ----------- | ------- | ------------------------------------------------- | ------------------ | ---------------------------- |
| `$05A6`     | `$0DA7` | `C4 0D`                                           | Next line          | `$0DC4`                      |
| `$05A8`     | `$0DA9` | `98 03`                                           | Line number        | 920                          |
| `$05AA`     | `$0DAB` | `A5`                                              | Keyword            | `IF`                         |
| `$05AB`     | `$0DAC` | `F3 05`                                           | Variable reference | INT slot 5 (`E%`)            |
| `$05AD`     | `$0DAE` | `C5`                                              | Keyword            | `=`                          |
| `$05AE`     | `$0DAF` | `EC 06`                                           | 8-bit integer      | 6                            |
| `$05B0`     | `$0DB1` | `B9`                                              | Keyword            | `THEN`                       |
| `$05B1`     | `$0DB2` | `B0`                                              | Keyword            | `PRINT`                      |
| `$05B2`     | `$0DB3` | `F1 0E 46 69 6C 65 20 6E 6F 74 20 66 6F 75 6E 64` | String literal     | 14 bytes, `"File not found"` |
| `$05C2`     | `$0DC3` | `00`                                              | Line terminator    | `$00`                        |

### Line 930

| File offset | Address | Bytes                                                | Field               | Value                         |
| ----------- | ------- | ---------------------------------------------------- | ------------------- | ----------------------------- |
| `$05C3`     | `$0DC4` | `E6 0D`                                              | Next line           | `$0DE6`                       |
| `$05C5`     | `$0DC6` | `A2 03`                                              | Line number         | 930                           |
| `$05C7`     | `$0DC8` | `B0`                                                 | Keyword             | `PRINT`                       |
| `$05C8`     | `$0DC9` | `F1 0F 41 20 6B 65 79 3A 20 74 68 65 20 6D 65 6E 75` | String literal      | 15 bytes, `"A key: the menu"` |
| `$05D9`     | `$0DDA` | `3B`                                                 | Character           | `";"`                         |
| `$05DA`     | `$0DDB` | `3A`                                                 | Statement separator | `:`                           |
| `$05DB`     | `$0DDC` | `B3`                                                 | Keyword             | `GET`                         |
| `$05DC`     | `$0DDD` | `F4 03`                                              | Variable reference  | STR slot 3 (`K$`)             |
| `$05DE`     | `$0DDF` | `3A`                                                 | Statement separator | `:`                           |
| `$05DF`     | `$0DE0` | `A4`                                                 | Keyword             | `GOTO`                        |
| `$05E0`     | `$0DE1` | `B2 0A 78 00`                                        | Line target         | Line 120 → `$0AB2`            |
| `$05E4`     | `$0DE5` | `00`                                                 | Line terminator     | `$00`                         |

### Line 1000

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$05E5`     | `$0DE6` | `EB 0D` | Next line       | `$0DEB` |
| `$05E7`     | `$0DE8` | `E8 03` | Line number     | 1000    |
| `$05E9`     | `$0DEA` | `00`    | Line terminator | `$00`   |

### Line 1010

| File offset | Address | Bytes      | Field               | Value              |
| ----------- | ------- | ---------- | ------------------- | ------------------ |
| `$05EA`     | `$0DEB` | `40 0E`    | Next line           | `$0E40`            |
| `$05EC`     | `$0DED` | `F2 03`    | Line number         | 1010               |
| `$05EE`     | `$0DEF` | `AF`       | Keyword             | `POKE`             |
| `$05EF`     | `$0DF0` | `EF 06 C0` | 16-bit integer      | `$C006`            |
| `$05F2`     | `$0DF3` | `2C`       | Character           | `","`              |
| `$05F3`     | `$0DF4` | `EC 00`    | 8-bit integer       | 0                  |
| `$05F5`     | `$0DF6` | `3A`       | Statement separator | `:`                |
| `$05F6`     | `$0DF7` | `F3 04`    | Variable reference  | INT slot 4 (`SL%`) |
| `$05F8`     | `$0DF9` | `C5`       | Keyword             | `=`                |
| `$05F9`     | `$0DFA` | `EC 00`    | 8-bit integer       | 0                  |
| `$05FB`     | `$0DFC` | `3A`       | Statement separator | `:`                |
| `$05FC`     | `$0DFD` | `81`       | Keyword             | `FOR`              |
| `$05FD`     | `$0DFE` | `F3 01`    | Variable reference  | INT slot 1 (`I%`)  |
| `$05FF`     | `$0E00` | `C5`       | Keyword             | `=`                |
| `$0600`     | `$0E01` | `EC 01`    | 8-bit integer       | 1                  |
| `$0602`     | `$0E03` | `B6`       | Keyword             | `TO`               |
| `$0603`     | `$0E04` | `EC 07`    | 8-bit integer       | 7                  |
| `$0605`     | `$0E06` | `3A`       | Statement separator | `:`                |
| `$0606`     | `$0E07` | `F2 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$0608`     | `$0E09` | `C5`       | Keyword             | `=`                |
| `$0609`     | `$0E0A` | `EF 00 C0` | 16-bit integer      | `$C000`            |
| `$060C`     | `$0E0D` | `BD`       | Keyword             | `+`                |
| `$060D`     | `$0E0E` | `F3 01`    | Variable reference  | INT slot 1 (`I%`)  |
| `$060F`     | `$0E10` | `BF`       | Keyword             | `*`                |
| `$0610`     | `$0E11` | `EF 00 01` | 16-bit integer      | `$100`             |
| `$0613`     | `$0E14` | `3A`       | Statement separator | `:`                |
| `$0614`     | `$0E15` | `A5`       | Keyword             | `IF`               |
| `$0615`     | `$0E16` | `D6`       | Keyword             | `PEEK`             |
| `$0616`     | `$0E17` | `28`       | Character           | `"("`              |
| `$0617`     | `$0E18` | `F2 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$0619`     | `$0E1A` | `BD`       | Keyword             | `+`                |
| `$061A`     | `$0E1B` | `ED F0`    | 8-bit integer       | `$F0`              |
| `$061C`     | `$0E1D` | `29`       | Character           | `")"`              |
| `$061D`     | `$0E1E` | `C5`       | Keyword             | `=`                |
| `$061E`     | `$0E1F` | `ED 56`    | 8-bit integer       | `$56`              |
| `$0620`     | `$0E21` | `C2`       | Keyword             | `AND`              |
| `$0621`     | `$0E22` | `D6`       | Keyword             | `PEEK`             |
| `$0622`     | `$0E23` | `28`       | Character           | `"("`              |
| `$0623`     | `$0E24` | `F2 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$0625`     | `$0E26` | `BD`       | Keyword             | `+`                |
| `$0626`     | `$0E27` | `ED F1`    | 8-bit integer       | `$F1`              |
| `$0628`     | `$0E29` | `29`       | Character           | `")"`              |
| `$0629`     | `$0E2A` | `C5`       | Keyword             | `=`                |
| `$062A`     | `$0E2B` | `ED 43`    | 8-bit integer       | `$43`              |
| `$062C`     | `$0E2D` | `B9`       | Keyword             | `THEN`             |
| `$062D`     | `$0E2E` | `F3 04`    | Variable reference  | INT slot 4 (`SL%`) |
| `$062F`     | `$0E30` | `C5`       | Keyword             | `=`                |
| `$0630`     | `$0E31` | `F3 01`    | Variable reference  | INT slot 1 (`I%`)  |
| `$0632`     | `$0E33` | `3A`       | Statement separator | `:`                |
| `$0633`     | `$0E34` | `F3 09`    | Variable reference  | INT slot 9 (`VC%`) |
| `$0635`     | `$0E36` | `C5`       | Keyword             | `=`                |
| `$0636`     | `$0E37` | `D6`       | Keyword             | `PEEK`             |
| `$0637`     | `$0E38` | `28`       | Character           | `"("`              |
| `$0638`     | `$0E39` | `F2 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$063A`     | `$0E3B` | `BD`       | Keyword             | `+`                |
| `$063B`     | `$0E3C` | `ED F2`    | 8-bit integer       | `$F2`              |
| `$063D`     | `$0E3E` | `29`       | Character           | `")"`              |
| `$063E`     | `$0E3F` | `00`       | Line terminator     | `$00`              |

### Line 1020

| File offset | Address | Bytes   | Field               | Value    |
| ----------- | ------- | ------- | ------------------- | -------- |
| `$063F`     | `$0E40` | `48 0E` | Next line           | `$0E48`  |
| `$0641`     | `$0E42` | `FC 03` | Line number         | 1020     |
| `$0643`     | `$0E44` | `82`    | Keyword             | `NEXT`   |
| `$0644`     | `$0E45` | `3A`    | Statement separator | `:`      |
| `$0645`     | `$0E46` | `A9`    | Keyword             | `RETURN` |
| `$0646`     | `$0E47` | `00`    | Line terminator     | `$00`    |

### Line 1100

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0647`     | `$0E48` | `4D 0E` | Next line       | `$0E4D` |
| `$0649`     | `$0E4A` | `4C 04` | Line number     | 1100    |
| `$064B`     | `$0E4C` | `00`    | Line terminator | `$00`   |

### Line 1105

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$064C`     | `$0E4D` | `52 0E` | Next line       | `$0E52` |
| `$064E`     | `$0E4F` | `51 04` | Line number     | 1105    |
| `$0650`     | `$0E51` | `00`    | Line terminator | `$00`   |

### Line 1110

| File offset | Address | Bytes   | Field               | Value              |
| ----------- | ------- | ------- | ------------------- | ------------------ |
| `$0651`     | `$0E52` | `6B 0E` | Next line           | `$0E6B`            |
| `$0653`     | `$0E54` | `56 04` | Line number         | 1110               |
| `$0655`     | `$0E56` | `F3 08` | Variable reference  | INT slot 8 (`CO%`) |
| `$0657`     | `$0E58` | `C5`    | Keyword             | `=`                |
| `$0658`     | `$0E59` | `F3 04` | Variable reference  | INT slot 4 (`SL%`) |
| `$065A`     | `$0E5B` | `C4`    | Keyword             | `>`                |
| `$065B`     | `$0E5C` | `EC 00` | 8-bit integer       | 0                  |
| `$065D`     | `$0E5E` | `C2`    | Keyword             | `AND`              |
| `$065E`     | `$0E5F` | `F3 09` | Variable reference  | INT slot 9 (`VC%`) |
| `$0660`     | `$0E61` | `C4`    | Keyword             | `>`                |
| `$0661`     | `$0E62` | `EC 03` | 8-bit integer       | 3                  |
| `$0663`     | `$0E64` | `3A`    | Statement separator | `:`                |
| `$0664`     | `$0E65` | `F4 04` | Variable reference  | STR slot 4 (`CR$`) |
| `$0666`     | `$0E67` | `C5`    | Keyword             | `=`                |
| `$0667`     | `$0E68` | `F1 00` | String literal      | 0 bytes, `""`      |
| `$0669`     | `$0E6A` | `00`    | Line terminator     | `$00`              |

### Line 1115

| File offset | Address | Bytes                                          | Field               | Value                       |
| ----------- | ------- | ---------------------------------------------- | ------------------- | --------------------------- |
| `$066A`     | `$0E6B` | `B3 0E`                                        | Next line           | `$0EB3`                     |
| `$066C`     | `$0E6D` | `5B 04`                                        | Line number         | 1115                        |
| `$066E`     | `$0E6F` | `B0`                                           | Keyword             | `PRINT`                     |
| `$066F`     | `$0E70` | `F4 00`                                        | Variable reference  | STR slot 0 (`D$`)           |
| `$0671`     | `$0E72` | `F1 0D 42 4C 4F 41 44 20 4D 45 4E 55 2E 46 58` | String literal      | 13 bytes, `"BLOAD MENU.FX"` |
| `$0680`     | `$0E81` | `3A`                                           | Statement separator | `:`                         |
| `$0681`     | `$0E82` | `AF`                                           | Keyword             | `POKE`                      |
| `$0682`     | `$0E83` | `EF 00 24`                                     | 16-bit integer      | `$2400`                     |
| `$0685`     | `$0E86` | `2C`                                           | Character           | `","`                       |
| `$0686`     | `$0E87` | `28`                                           | Character           | `"("`                       |
| `$0687`     | `$0E88` | `ED C0`                                        | 8-bit integer       | `$C0`                       |
| `$0689`     | `$0E8A` | `BD`                                           | Keyword             | `+`                         |
| `$068A`     | `$0E8B` | `F3 04`                                        | Variable reference  | INT slot 4 (`SL%`)          |
| `$068C`     | `$0E8D` | `29`                                           | Character           | `")"`                       |
| `$068D`     | `$0E8E` | `BF`                                           | Keyword             | `*`                         |
| `$068E`     | `$0E8F` | `F3 08`                                        | Variable reference  | INT slot 8 (`CO%`)          |
| `$0690`     | `$0E91` | `3A`                                           | Statement separator | `:`                         |
| `$0691`     | `$0E92` | `AF`                                           | Keyword             | `POKE`                      |
| `$0692`     | `$0E93` | `EF F5 03`                                     | 16-bit integer      | `$3F5`                      |
| `$0695`     | `$0E96` | `2C`                                           | Character           | `","`                       |
| `$0696`     | `$0E97` | `ED 4C`                                        | 8-bit integer       | `$4C`                       |
| `$0698`     | `$0E99` | `3A`                                           | Statement separator | `:`                         |
| `$0699`     | `$0E9A` | `AF`                                           | Keyword             | `POKE`                      |
| `$069A`     | `$0E9B` | `EF F6 03`                                     | 16-bit integer      | `$3F6`                      |
| `$069D`     | `$0E9E` | `2C`                                           | Character           | `","`                       |
| `$069E`     | `$0E9F` | `ED 01`                                        | 8-bit integer       | `$1`                        |
| `$06A0`     | `$0EA1` | `3A`                                           | Statement separator | `:`                         |
| `$06A1`     | `$0EA2` | `AF`                                           | Keyword             | `POKE`                      |
| `$06A2`     | `$0EA3` | `EF F7 03`                                     | 16-bit integer      | `$3F7`                      |
| `$06A5`     | `$0EA6` | `2C`                                           | Character           | `","`                       |
| `$06A6`     | `$0EA7` | `ED 24`                                        | 8-bit integer       | `$24`                       |
| `$06A8`     | `$0EA9` | `3A`                                           | Statement separator | `:`                         |
| `$06A9`     | `$0EAA` | `A5`                                           | Keyword             | `IF`                        |
| `$06AA`     | `$0EAB` | `F3 08`                                        | Variable reference  | INT slot 8 (`CO%`)          |
| `$06AC`     | `$0EAD` | `C5`                                           | Keyword             | `=`                         |
| `$06AD`     | `$0EAE` | `EC 00`                                        | 8-bit integer       | 0                           |
| `$06AF`     | `$0EB0` | `B9`                                           | Keyword             | `THEN`                      |
| `$06B0`     | `$0EB1` | `A9`                                           | Keyword             | `RETURN`                    |
| `$06B1`     | `$0EB2` | `00`                                           | Line terminator     | `$00`                       |

### Line 1120

| File offset | Address | Bytes            | Field               | Value              |
| ----------- | ------- | ---------------- | ------------------- | ------------------ |
| `$06B2`     | `$0EB3` | `D7 0E`          | Next line           | `$0ED7`            |
| `$06B4`     | `$0EB5` | `60 04`          | Line number         | 1120               |
| `$06B6`     | `$0EB7` | `B0`             | Keyword             | `PRINT`            |
| `$06B7`     | `$0EB8` | `F4 00`          | Variable reference  | STR slot 0 (`D$`)  |
| `$06B9`     | `$0EBA` | `F1 03 50 52 23` | String literal      | 3 bytes, `"PR#"`   |
| `$06BE`     | `$0EBF` | `F3 04`          | Variable reference  | INT slot 4 (`SL%`) |
| `$06C0`     | `$0EC1` | `3A`             | Statement separator | `:`                |
| `$06C1`     | `$0EC2` | `F4 04`          | Variable reference  | STR slot 4 (`CR$`) |
| `$06C3`     | `$0EC4` | `C5`             | Keyword             | `=`                |
| `$06C4`     | `$0EC5` | `DB`             | Keyword             | `CHR$`             |
| `$06C5`     | `$0EC6` | `28`             | Character           | `"("`              |
| `$06C6`     | `$0EC7` | `EC 03`          | 8-bit integer       | 3                  |
| `$06C8`     | `$0EC9` | `29`             | Character           | `")"`              |
| `$06C9`     | `$0ECA` | `BD`             | Keyword             | `+`                |
| `$06CA`     | `$0ECB` | `F1 01 30`       | String literal      | 1 bytes, `"0"`     |
| `$06CD`     | `$0ECE` | `BD`             | Keyword             | `+`                |
| `$06CE`     | `$0ECF` | `DB`             | Keyword             | `CHR$`             |
| `$06CF`     | `$0ED0` | `28`             | Character           | `"("`              |
| `$06D0`     | `$0ED1` | `EC 7F`          | 8-bit integer       | 127                |
| `$06D2`     | `$0ED3` | `29`             | Character           | `")"`              |
| `$06D3`     | `$0ED4` | `3A`             | Statement separator | `:`                |
| `$06D4`     | `$0ED5` | `A9`             | Keyword             | `RETURN`           |
| `$06D5`     | `$0ED6` | `00`             | Line terminator     | `$00`              |

### Line 2000

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$06D6`     | `$0ED7` | `DC 0E` | Next line       | `$0EDC` |
| `$06D8`     | `$0ED9` | `D0 07` | Line number     | 2000    |
| `$06DA`     | `$0EDB` | `00`    | Line terminator | `$00`   |

### Line 2001

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$06DB`     | `$0EDC` | `26 0F`                                                                                                                | Next line       | `$0F26`                                   |
| `$06DD`     | `$0EDE` | `D1 07`                                                                                                                | Line number     | 2001                                      |
| `$06DF`     | `$0EE0` | `83 25 0F`                                                                                                             | DATA            | Ends at `$0F25`                           |
| `$06E2`     | `$0EE3` | `F5 05 49 4E 54 52 4F`                                                                                                 | DATA item       | `"INTRO"`                                 |
| `$06E9`     | `$0EEA` | `EB 01`                                                                                                                | DATA item       | 1                                         |
| `$06EB`     | `$0EEC` | `F5 0F 44 65 6D 6F 73 63 65 6E 65 20 69 6E 74 72 6F`                                                                   | DATA item       | `"Demoscene intro"`                       |
| `$06FC`     | `$0EFD` | `F5 25 41 20 6C 6F 67 6F 2C 20 72 61 69 6E 62 6F 77 73 20 61 6E 64 20 6C 65 74 74 65 72 73 20 63 6F 6C 6F 75 72 65 64` | DATA item       | `"A logo, rainbows and letters coloured"` |
| `$0723`     | `$0F24` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$0724`     | `$0F25` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2002

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$0725`     | `$0F26` | `87 0F`                                                                                                                   | Next line       | `$0F87`                                    |
| `$0727`     | `$0F28` | `D2 07`                                                                                                                   | Line number     | 2002                                       |
| `$0729`     | `$0F2A` | `83 86 0F`                                                                                                                | DATA            | Ends at `$0F86`                            |
| `$072C`     | `$0F2D` | `F5 26 62 79 20 70 61 6C 65 74 74 65 20 63 79 63 6C 69 6E 67 2C 20 61 20 73 69 6E 65 20 73 63 72 6F 6C 6C 65 72 20 6F 66` | DATA item       | `"by palette cycling, a sine scroller of"` |
| `$0754`     | `$0F55` | `F5 23 73 70 72 69 74 65 73 2C 20 73 74 61 72 73 2C 20 61 20 4D 4F 44 20 61 6E 64 20 69 74 73 20 62 61 72 73 2E`          | DATA item       | `"sprites, stars, a MOD and its bars."`    |
| `$0779`     | `$0F7A` | `F5 09 45 73 63 20 71 75 69 74 73`                                                                                        | DATA item       | `"Esc quits"`                              |
| `$0784`     | `$0F85` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$0785`     | `$0F86` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2003

| File offset | Address | Bytes                                                                                                               | Field           | Value                                    |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------- | --------------- | ---------------------------------------- |
| `$0786`     | `$0F87` | `D2 0F`                                                                                                             | Next line       | `$0FD2`                                  |
| `$0788`     | `$0F89` | `D3 07`                                                                                                             | Line number     | 2003                                     |
| `$078A`     | `$0F8B` | `83 D1 0F`                                                                                                          | DATA            | Ends at `$0FD1`                          |
| `$078D`     | `$0F8E` | `F5 07 43 59 43 4C 49 4E 47`                                                                                        | DATA item       | `"CYCLING"`                              |
| `$0796`     | `$0F97` | `EB 00`                                                                                                             | DATA item       | 0                                        |
| `$0798`     | `$0F99` | `F5 0F 50 61 6C 65 74 74 65 20 63 79 63 6C 69 6E 67`                                                                | DATA item       | `"Palette cycling"`                      |
| `$07A9`     | `$0FAA` | `F5 24 41 20 77 61 74 65 72 66 61 6C 6C 2C 20 61 20 6C 61 6B 65 2C 20 6C 61 76 61 20 61 6E 64 20 73 74 61 72 73 3A` | DATA item       | `"A waterfall, a lake, lava and stars:"` |
| `$07CF`     | `$0FD0` | `00`                                                                                                                | DATA terminator | `$00`                                    |
| `$07D0`     | `$0FD1` | `00`                                                                                                                | Line terminator | `$00`                                    |

### Line 2004

| File offset | Address | Bytes                                                                                                                        | Field           | Value                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------- |
| `$07D1`     | `$0FD2` | `39 10`                                                                                                                      | Next line       | `$1039`                                     |
| `$07D3`     | `$0FD4` | `D4 07`                                                                                                                      | Line number     | 2004                                        |
| `$07D5`     | `$0FD6` | `83 38 10`                                                                                                                   | DATA            | Ends at `$1038`                             |
| `$07D8`     | `$0FD9` | `F5 27 6F 6E 6C 79 20 74 68 65 20 70 61 6C 65 74 74 65 20 6D 6F 76 65 73 2C 20 34 20 72 61 6E 67 65 73 20 63 79 63 6C 65 64` | DATA item       | `"only the palette moves, 4 ranges cycled"` |
| `$0801`     | `$1002` | `F5 26 62 79 20 74 68 65 20 63 61 72 64 3B 20 74 68 65 20 36 35 30 32 20 77 61 69 74 73 20 66 6F 72 20 61 20 6B 65 79 2E`    | DATA item       | `"by the card; the 6502 waits for a key."`  |
| `$0829`     | `$102A` | `F5 0B 41 20 6B 65 79 20 71 75 69 74 73`                                                                                     | DATA item       | `"A key quits"`                             |
| `$0836`     | `$1037` | `00`                                                                                                                         | DATA terminator | `$00`                                       |
| `$0837`     | `$1038` | `00`                                                                                                                         | Line terminator | `$00`                                       |

### Line 2005

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$0838`     | `$1039` | `84 10`                                                                                                                   | Next line       | `$1084`                                    |
| `$083A`     | `$103B` | `D5 07`                                                                                                                   | Line number     | 2005                                       |
| `$083C`     | `$103D` | `83 83 10`                                                                                                                | DATA            | Ends at `$1083`                            |
| `$083F`     | `$1040` | `F5 04 4B 45 59 53`                                                                                                       | DATA item       | `"KEYS"`                                   |
| `$0845`     | `$1046` | `EB 01`                                                                                                                   | DATA item       | 1                                          |
| `$0847`     | `$1048` | `F5 10 53 61 6D 70 6C 65 64 20 6B 65 79 62 6F 61 72 64`                                                                   | DATA item       | `"Sampled keyboard"`                       |
| `$0859`     | `$105A` | `F5 26 41 20 73 6F 6E 67 27 73 20 73 61 6D 70 6C 65 73 20 70 6C 61 79 65 64 20 62 79 20 74 68 65 20 6B 65 79 73 20 6F 72` | DATA item       | `"A song's samples played by the keys or"` |
| `$0881`     | `$1082` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$0882`     | `$1083` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2006

| File offset | Address | Bytes                                                                                                                        | Field           | Value                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------- |
| `$0883`     | `$1084` | `FD 10`                                                                                                                      | Next line       | `$10FD`                                     |
| `$0885`     | `$1086` | `D6 07`                                                                                                                      | Line number     | 2006                                        |
| `$0887`     | `$1088` | `83 FC 10`                                                                                                                   | DATA            | Ends at `$10FC`                             |
| `$088A`     | `$108B` | `F5 26 74 68 65 20 6D 6F 75 73 65 3A 20 38 20 76 6F 69 63 65 73 2C 20 67 6C 6F 77 69 6E 67 20 6B 65 79 73 2C 20 74 68 65`    | DATA item       | `"the mouse: 8 voices, glowing keys, the"`  |
| `$08B2`     | `$10B3` | `F5 27 70 69 74 63 68 20 62 65 6E 74 20 62 79 20 3C 2D 20 2D 3E 2C 20 70 61 6E 6E 65 64 20 62 79 20 74 68 65 20 6B 65 79 2E` | DATA item       | `"pitch bent by <- ->, panned by the key."` |
| `$08DB`     | `$10DC` | `F5 1D 54 61 62 3A 20 61 6E 6F 74 68 65 72 20 73 6F 75 6E 64 20 20 45 73 63 20 71 75 69 74 73`                               | DATA item       | `"Tab: another sound  Esc quits"`           |
| `$08FA`     | `$10FB` | `00`                                                                                                                         | DATA terminator | `$00`                                       |
| `$08FB`     | `$10FC` | `00`                                                                                                                         | Line terminator | `$00`                                       |

### Line 2007

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$08FC`     | `$10FD` | `4A 11`                                                                                                                | Next line       | `$114A`                                   |
| `$08FE`     | `$10FF` | `D7 07`                                                                                                                | Line number     | 2007                                      |
| `$0900`     | `$1101` | `83 49 11`                                                                                                             | DATA            | Ends at `$1149`                           |
| `$0903`     | `$1104` | `F5 08 42 52 45 41 4B 4F 55 54`                                                                                        | DATA item       | `"BREAKOUT"`                              |
| `$090D`     | `$110E` | `EB 00`                                                                                                                | DATA item       | 0                                         |
| `$090F`     | `$1110` | `F5 0F 53 74 65 72 65 6F 20 62 72 65 61 6B 6F 75 74`                                                                   | DATA item       | `"Stereo breakout"`                       |
| `$0920`     | `$1121` | `F5 25 42 72 69 63 6B 73 20 74 65 78 74 75 72 65 64 20 62 79 20 50 41 54 38 3B 20 74 68 65 20 68 69 74 73 20 61 72 65` | DATA item       | `"Bricks textured by PAT8; the hits are"` |
| `$0947`     | `$1148` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$0948`     | `$1149` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2008

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$0949`     | `$114A` | `C9 11`                                                                                                                   | Next line       | `$11C9`                                    |
| `$094B`     | `$114C` | `D8 07`                                                                                                                   | Line number     | 2008                                       |
| `$094D`     | `$114E` | `83 C8 11`                                                                                                                | DATA            | Ends at `$11C8`                            |
| `$0950`     | `$1151` | `F5 26 74 68 65 20 63 61 72 64 27 73 20 63 6F 6C 6C 69 73 69 6F 6E 20 6D 61 73 6B 73 2C 20 65 61 63 68 20 73 6F 75 6E 64` | DATA item       | `"the card's collision masks, each sound"` |
| `$0978`     | `$1179` | `F5 26 70 61 6E 6E 65 64 20 74 6F 20 74 68 65 20 62 61 6C 6C 2C 20 70 69 74 63 68 65 64 20 62 79 20 74 68 65 20 72 6F 77` | DATA item       | `"panned to the ball, pitched by the row"` |
| `$09A0`     | `$11A1` | `F5 24 3C 2D 20 2D 3E 2F 6D 6F 75 73 65 20 20 53 70 61 63 65 20 73 65 72 76 65 73 20 20 45 73 63 20 71 75 69 74 73`       | DATA item       | `"<- ->/mouse  Space serves  Esc quits"`   |
| `$09C6`     | `$11C7` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$09C7`     | `$11C8` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2010

| File offset | Address | Bytes                                                                                                                        | Field           | Value                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------- |
| `$09C8`     | `$11C9` | `17 12`                                                                                                                      | Next line       | `$1217`                                     |
| `$09CA`     | `$11CB` | `DA 07`                                                                                                                      | Line number     | 2010                                        |
| `$09CC`     | `$11CD` | `83 16 12`                                                                                                                   | DATA            | Ends at `$1216`                             |
| `$09CF`     | `$11D0` | `F5 08 49 4E 56 41 44 45 52 53`                                                                                              | DATA item       | `"INVADERS"`                                |
| `$09D9`     | `$11DA` | `EB 00`                                                                                                                      | DATA item       | 0                                           |
| `$09DB`     | `$11DC` | `F5 0E 53 70 61 63 65 20 69 6E 76 61 64 65 72 73`                                                                            | DATA item       | `"Space invaders"`                          |
| `$09EB`     | `$11EC` | `F5 27 41 20 66 6F 72 6D 61 74 69 6F 6E 20 6F 66 20 32 34 20 61 6C 69 65 6E 73 20 6D 61 72 63 68 69 6E 67 20 64 6F 77 6E 2C` | DATA item       | `"A formation of 24 aliens marching down,"` |
| `$0A14`     | `$1215` | `00`                                                                                                                         | DATA terminator | `$00`                                       |
| `$0A15`     | `$1216` | `00`                                                                                                                         | Line terminator | `$00`                                       |

### Line 2015

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$0A16`     | `$1217` | `85 12`                                                                                                                   | Next line       | `$1285`                                    |
| `$0A18`     | `$1219` | `DF 07`                                                                                                                   | Line number     | 2015                                       |
| `$0A1A`     | `$121B` | `83 84 12`                                                                                                                | DATA            | Ends at `$1284`                            |
| `$0A1D`     | `$121E` | `F5 26 61 6C 6C 20 68 61 72 64 77 61 72 65 20 73 70 72 69 74 65 73 3B 20 74 68 65 20 68 69 74 73 20 61 72 65 20 74 68 65` | DATA item       | `"all hardware sprites; the hits are the"` |
| `$0A45`     | `$1246` | `F5 17 63 61 72 64 27 73 20 63 6F 6C 6C 69 73 69 6F 6E 20 6D 61 73 6B 73 2E`                                              | DATA item       | `"card's collision masks."`                |
| `$0A5E`     | `$125F` | `F5 22 3C 2D 20 2D 3E 20 6D 6F 76 65 20 20 53 70 61 63 65 20 66 69 72 65 73 20 20 45 73 63 20 71 75 69 74 73`             | DATA item       | `"<- -> move  Space fires  Esc quits"`     |
| `$0A82`     | `$1283` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$0A83`     | `$1284` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2016

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$0A84`     | `$1285` | `C6 12`                                                                                                                   | Next line       | `$12C6`                                    |
| `$0A86`     | `$1287` | `E0 07`                                                                                                                   | Line number     | 2016                                       |
| `$0A88`     | `$1289` | `83 C5 12`                                                                                                                | DATA            | Ends at `$12C5`                            |
| `$0A8B`     | `$128C` | `F5 05 50 41 49 4E 54`                                                                                                    | DATA item       | `"PAINT"`                                  |
| `$0A92`     | `$1293` | `EB 00`                                                                                                                   | DATA item       | 0                                          |
| `$0A94`     | `$1295` | `F5 05 50 61 69 6E 74`                                                                                                    | DATA item       | `"Paint"`                                  |
| `$0A9B`     | `$129C` | `F5 26 41 20 70 61 69 6E 74 20 70 72 6F 67 72 61 6D 20 77 69 74 68 20 74 68 65 20 6D 6F 75 73 65 3A 20 50 41 54 38 27 73` | DATA item       | `"A paint program with the mouse: PAT8's"` |
| `$0AC3`     | `$12C4` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$0AC4`     | `$12C5` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2017

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$0AC5`     | `$12C6` | `33 13`                                                                                                                | Next line       | `$1333`                                   |
| `$0AC7`     | `$12C8` | `E1 07`                                                                                                                | Line number     | 2017                                      |
| `$0AC9`     | `$12CA` | `83 32 13`                                                                                                             | DATA            | Ends at `$1332`                           |
| `$0ACC`     | `$12CD` | `F5 25 66 69 6C 6C 20 70 61 74 74 65 72 6E 73 2C 20 43 4F 50 59 20 58 4F 52 20 72 75 62 62 65 72 20 62 61 6E 64 73 2C` | DATA item       | `"fill patterns, COPY XOR rubber bands,"` |
| `$0AF3`     | `$12F4` | `F5 23 46 49 4C 4C 65 64 20 73 74 72 6F 6B 65 73 2E 20 31 2D 34 20 74 6F 6F 6C 73 20 20 43 20 63 6C 65 61 72 73`       | DATA item       | `"FILLed strokes. 1-4 tools  C clears"`   |
| `$0B18`     | `$1319` | `F5 16 42 20 70 61 70 65 72 3D 70 65 6E 20 20 45 73 63 20 71 75 69 74 73`                                              | DATA item       | `"B paper=pen  Esc quits"`                |
| `$0B30`     | `$1331` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$0B31`     | `$1332` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2020

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$0B32`     | `$1333` | `7E 13`                                                                                                                   | Next line       | `$137E`                                    |
| `$0B34`     | `$1335` | `E4 07`                                                                                                                   | Line number     | 2020                                       |
| `$0B36`     | `$1337` | `83 7D 13`                                                                                                                | DATA            | Ends at `$137D`                            |
| `$0B39`     | `$133A` | `F5 0A 50 4C 41 54 46 4F 52 4D 45 52`                                                                                     | DATA item       | `"PLATFORMER"`                             |
| `$0B45`     | `$1346` | `EB 00`                                                                                                                   | DATA item       | 0                                          |
| `$0B47`     | `$1348` | `F5 0A 50 6C 61 74 66 6F 72 6D 65 72`                                                                                     | DATA item       | `"Platformer"`                             |
| `$0B53`     | `$1354` | `F5 26 41 20 6C 65 76 65 6C 20 38 20 73 63 72 65 65 6E 73 20 77 69 64 65 20 73 63 72 6F 6C 6C 65 64 20 62 79 20 74 68 65` | DATA item       | `"A level 8 screens wide scrolled by the"` |
| `$0B7B`     | `$137C` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$0B7C`     | `$137D` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2025

| File offset | Address | Bytes                                                                                                                        | Field           | Value                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------- |
| `$0B7D`     | `$137E` | `E6 13`                                                                                                                      | Next line       | `$13E6`                                     |
| `$0B7F`     | `$1380` | `E9 07`                                                                                                                      | Line number     | 2025                                        |
| `$0B81`     | `$1382` | `83 E5 13`                                                                                                                   | DATA            | Ends at `$13E5`                             |
| `$0B84`     | `$1385` | `F5 27 63 61 72 64 20 28 44 49 53 50 4C 41 59 29 3A 20 61 20 68 65 72 6F 2C 20 62 6C 6F 62 73 20 74 6F 20 73 74 6F 6D 70 2C` | DATA item       | `"card (DISPLAY): a hero, blobs to stomp,"` |
| `$0BAD`     | `$13AE` | `F5 11 3F 20 62 6C 6F 63 6B 73 20 74 6F 20 62 75 6D 70 2E`                                                                   | DATA item       | `"? blocks to bump."`                       |
| `$0BC0`     | `$13C1` | `F5 21 3C 2D 20 2D 3E 20 72 75 6E 20 20 53 70 61 63 65 20 6A 75 6D 70 73 20 20 45 73 63 20 71 75 69 74 73`                   | DATA item       | `"<- -> run  Space jumps  Esc quits"`       |
| `$0BE3`     | `$13E4` | `00`                                                                                                                         | DATA terminator | `$00`                                       |
| `$0BE4`     | `$13E5` | `00`                                                                                                                         | Line terminator | `$00`                                       |

### Line 2030

| File offset | Address | Bytes                                                                                                                        | Field           | Value                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------- |
| `$0BE5`     | `$13E6` | `30 14`                                                                                                                      | Next line       | `$1430`                                     |
| `$0BE7`     | `$13E8` | `EE 07`                                                                                                                      | Line number     | 2030                                        |
| `$0BE9`     | `$13EA` | `83 2F 14`                                                                                                                   | DATA            | Ends at `$142F`                             |
| `$0BEC`     | `$13ED` | `F5 04 57 41 4C 4B`                                                                                                          | DATA item       | `"WALK"`                                    |
| `$0BF2`     | `$13F3` | `EB 00`                                                                                                                      | DATA item       | 0                                           |
| `$0BF4`     | `$13F5` | `F5 0E 57 61 6C 6B 69 6E 67 20 73 70 72 69 74 65`                                                                            | DATA item       | `"Walking sprite"`                          |
| `$0C04`     | `$1405` | `F5 27 41 20 63 68 61 72 61 63 74 65 72 20 77 61 6C 6B 69 6E 67 3A 20 61 20 73 70 72 69 74 65 20 61 6E 69 6D 61 74 65 64 2C` | DATA item       | `"A character walking: a sprite animated,"` |
| `$0C2D`     | `$142E` | `00`                                                                                                                         | DATA terminator | `$00`                                       |
| `$0C2E`     | `$142F` | `00`                                                                                                                         | Line terminator | `$00`                                       |

### Line 2035

| File offset | Address | Bytes                                                                                                         | Field           | Value                                  |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------- | --------------- | -------------------------------------- |
| `$0C2F`     | `$1430` | `94 14`                                                                                                       | Next line       | `$1494`                                |
| `$0C31`     | `$1432` | `F3 07`                                                                                                       | Line number     | 2035                                   |
| `$0C33`     | `$1434` | `83 93 14`                                                                                                    | DATA            | Ends at `$1493`                        |
| `$0C36`     | `$1437` | `F5 22 66 6C 69 70 70 65 64 2C 20 64 72 61 77 6E 20 62 65 68 69 6E 64 20 61 20 74 72 65 65 20 61 6E 64 20 61` | DATA item       | `"flipped, drawn behind a tree and a"` |
| `$0C5A`     | `$145B` | `F5 13 72 6F 63 6B 20 6F 66 20 74 68 65 20 62 69 74 6D 61 70 2E`                                              | DATA item       | `"rock of the bitmap."`                |
| `$0C6F`     | `$1470` | `F5 20 48 6F 6C 64 20 3C 2D 20 6F 72 20 2D 3E 20 74 6F 20 77 61 6C 6B 20 20 45 73 63 20 71 75 69 74 73`       | DATA item       | `"Hold <- or -> to walk  Esc quits"`   |
| `$0C91`     | `$1492` | `00`                                                                                                          | DATA terminator | `$00`                                  |
| `$0C92`     | `$1493` | `00`                                                                                                          | Line terminator | `$00`                                  |

### Line 2040

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$0C93`     | `$1494` | `E3 14`                                                                                                          | Next line       | `$14E3`                                 |
| `$0C95`     | `$1496` | `F8 07`                                                                                                          | Line number     | 2040                                    |
| `$0C97`     | `$1498` | `83 E2 14`                                                                                                       | DATA            | Ends at `$14E2`                         |
| `$0C9A`     | `$149B` | `F5 0A 43 4F 4C 4C 49 53 49 4F 4E 53`                                                                            | DATA item       | `"COLLISIONS"`                          |
| `$0CA6`     | `$14A7` | `EB 00`                                                                                                          | DATA item       | 0                                       |
| `$0CA8`     | `$14A9` | `F5 11 53 70 72 69 74 65 20 63 6F 6C 6C 69 73 69 6F 6E 73`                                                       | DATA item       | `"Sprite collisions"`                   |
| `$0CBB`     | `$14BC` | `F5 23 38 20 62 61 6C 6C 73 20 62 6F 75 6E 63 69 6E 67 20 61 63 72 6F 73 73 20 62 6C 6F 63 6B 73 3A 20 74 68 65` | DATA item       | `"8 balls bouncing across blocks: the"` |
| `$0CE0`     | `$14E1` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$0CE1`     | `$14E2` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2045

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$0CE2`     | `$14E3` | `41 15`                                                                                                                   | Next line       | `$1541`                                    |
| `$0CE4`     | `$14E5` | `FD 07`                                                                                                                   | Line number     | 2045                                       |
| `$0CE6`     | `$14E7` | `83 40 15`                                                                                                                | DATA            | Ends at `$1540`                            |
| `$0CE9`     | `$14EA` | `F5 26 70 61 6E 65 6C 20 6C 69 67 68 74 73 20 74 68 65 20 63 6F 6C 6C 69 73 69 6F 6E 20 62 69 74 73 2C 20 77 68 69 74 65` | DATA item       | `"panel lights the collision bits, white"` |
| `$0D11`     | `$1512` | `F5 1B 61 20 62 61 6C 6C 20 68 69 74 2C 20 72 65 64 20 74 68 65 20 62 69 74 6D 61 70 2E`                                  | DATA item       | `"a ball hit, red the bitmap."`            |
| `$0D2E`     | `$152F` | `F5 0E 41 20 6B 65 79 20 73 74 6F 70 73 20 69 74`                                                                         | DATA item       | `"A key stops it"`                         |
| `$0D3E`     | `$153F` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$0D3F`     | `$1540` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2050

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$0D40`     | `$1541` | `87 15`                                                                                                          | Next line       | `$1587`                                 |
| `$0D42`     | `$1543` | `02 08`                                                                                                          | Line number     | 2050                                    |
| `$0D44`     | `$1545` | `83 86 15`                                                                                                       | DATA            | Ends at `$1586`                         |
| `$0D47`     | `$1548` | `F5 06 45 58 50 41 4E 44`                                                                                        | DATA item       | `"EXPAND"`                              |
| `$0D4F`     | `$1550` | `EB 00`                                                                                                          | DATA item       | 0                                       |
| `$0D51`     | `$1552` | `F5 0C 31 62 70 70 20 74 6F 20 38 62 70 70`                                                                      | DATA item       | `"1bpp to 8bpp"`                        |
| `$0D5F`     | `$1560` | `F5 23 45 58 50 41 4E 44 3A 20 61 20 31 62 70 70 20 66 72 61 6D 65 20 66 72 6F 6D 20 74 68 65 20 2F 2F 65 27 73` | DATA item       | `"EXPAND: a 1bpp frame from the //e's"` |
| `$0D84`     | `$1585` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$0D85`     | `$1586` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2055

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$0D86`     | `$1587` | `E9 15`                                                                                                                | Next line       | `$15E9`                                   |
| `$0D88`     | `$1589` | `07 08`                                                                                                                | Line number     | 2055                                      |
| `$0D8A`     | `$158B` | `83 E8 15`                                                                                                             | DATA            | Ends at `$15E8`                           |
| `$0D8D`     | `$158E` | `F5 25 6D 65 6D 6F 72 79 20 74 6F 20 38 62 70 70 20 69 6E 20 56 52 41 4D 2C 20 61 20 74 65 78 74 20 69 6E 20 74 68 65` | DATA item       | `"memory to 8bpp in VRAM, a text in the"` |
| `$0DB4`     | `$15B5` | `F5 1E 63 61 72 64 27 73 20 52 4F 4D 20 66 6F 6E 74 2C 20 69 6E 20 33 32 30 78 32 30 30 78 38 2E`                      | DATA item       | `"card's ROM font, in 320x200x8."`        |
| `$0DD4`     | `$15D5` | `F5 10 41 20 6B 65 79 20 63 6F 6D 65 73 20 62 61 63 6B`                                                                | DATA item       | `"A key comes back"`                      |
| `$0DE6`     | `$15E7` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$0DE7`     | `$15E8` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2080

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$0DE8`     | `$15E9` | `2C 16`                                                                                                          | Next line       | `$162C`                                 |
| `$0DEA`     | `$15EB` | `20 08`                                                                                                          | Line number     | 2080                                    |
| `$0DEC`     | `$15ED` | `83 2B 16`                                                                                                       | DATA            | Ends at `$162B`                         |
| `$0DEF`     | `$15F0` | `F5 05 46 4F 4E 54 53`                                                                                           | DATA item       | `"FONTS"`                               |
| `$0DF6`     | `$15F7` | `EB 00`                                                                                                          | DATA item       | 0                                       |
| `$0DF8`     | `$15F9` | `F5 0A 46 6F 75 72 20 66 6F 6E 74 73`                                                                            | DATA item       | `"Four fonts"`                          |
| `$0E04`     | `$1605` | `F5 23 46 6F 75 72 20 66 6F 6E 74 73 20 73 77 69 74 63 68 65 64 20 62 79 20 61 20 6B 65 79 3A 20 30 20 74 68 65` | DATA item       | `"Four fonts switched by a key: 0 the"` |
| `$0E29`     | `$162A` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$0E2A`     | `$162B` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2085

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$0E2B`     | `$162C` | `8F 16`                                                                                                          | Next line       | `$168F`                                 |
| `$0E2D`     | `$162E` | `25 08`                                                                                                          | Line number     | 2085                                    |
| `$0E2F`     | `$1630` | `83 8E 16`                                                                                                       | DATA            | Ends at `$168E`                         |
| `$0E32`     | `$1633` | `F5 23 52 4F 4D 27 73 2C 20 31 2D 33 20 42 6F 73 73 2C 20 50 69 78 65 6C 6F 6E 2C 20 74 68 65 20 64 65 62 75 67` | DATA item       | `"ROM's, 1-3 Boss, Pixelon, the debug"` |
| `$0E57`     | `$1658` | `F5 20 62 61 72 27 73 2E 20 45 73 63 20 71 75 69 74 73 20 28 74 68 65 20 66 6F 6E 74 20 6B 65 70 74 3B`          | DATA item       | `"bar's. Esc quits (the font kept;"`    |
| `$0E79`     | `$167A` | `F5 11 52 65 73 65 74 3A 20 74 68 65 20 52 4F 4D 27 73 29`                                                       | DATA item       | `"Reset: the ROM's)"`                   |
| `$0E8C`     | `$168D` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$0E8D`     | `$168E` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2090

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$0E8E`     | `$168F` | `DE 16`                                                                                                                | Next line       | `$16DE`                                   |
| `$0E90`     | `$1691` | `2A 08`                                                                                                                | Line number     | 2090                                      |
| `$0E92`     | `$1693` | `83 DD 16`                                                                                                             | DATA            | Ends at `$16DD`                           |
| `$0E95`     | `$1696` | `F5 0B 53 43 52 4F 4C 4C 2E 54 45 58 54`                                                                               | DATA item       | `"SCROLL.TEXT"`                           |
| `$0EA2`     | `$16A3` | `EB 00`                                                                                                                | DATA item       | 0                                         |
| `$0EA4`     | `$16A5` | `F5 0E 53 63 72 6F 6C 6C 69 6E 67 20 74 65 78 74`                                                                      | DATA item       | `"Scrolling text"`                        |
| `$0EB4`     | `$16B5` | `F5 25 54 68 65 20 74 65 78 74 20 73 63 72 65 65 6E 20 73 63 72 6F 6C 6C 65 64 20 62 79 20 74 68 65 20 63 61 72 64 2C` | DATA item       | `"The text screen scrolled by the card,"` |
| `$0EDB`     | `$16DC` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$0EDC`     | `$16DD` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2095

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$0EDD`     | `$16DE` | `33 17`                                                                                                          | Next line       | `$1733`                                 |
| `$0EDF`     | `$16E0` | `2F 08`                                                                                                          | Line number     | 2095                                    |
| `$0EE1`     | `$16E2` | `83 32 17`                                                                                                       | DATA            | Ends at `$1732`                         |
| `$0EE4`     | `$16E5` | `F5 23 61 20 64 6F 74 20 61 74 20 61 20 74 69 6D 65 2C 20 61 6E 79 20 77 61 79 2C 20 77 72 61 70 70 69 6E 67 2E` | DATA item       | `"a dot at a time, any way, wrapping."` |
| `$0F09`     | `$170A` | `F5 00`                                                                                                          | DATA item       | `""`                                    |
| `$0F0B`     | `$170C` | `F5 23 41 72 72 6F 77 73 20 70 75 73 68 20 20 53 70 61 63 65 20 73 74 6F 70 73 20 20 45 73 63 20 71 75 69 74 73` | DATA item       | `"Arrows push  Space stops  Esc quits"` |
| `$0F30`     | `$1731` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$0F31`     | `$1732` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2100

| File offset | Address | Bytes                                                                                                         | Field           | Value                                  |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------- | --------------- | -------------------------------------- |
| `$0F32`     | `$1733` | `7D 17`                                                                                                       | Next line       | `$177D`                                |
| `$0F34`     | `$1735` | `34 08`                                                                                                       | Line number     | 2100                                   |
| `$0F36`     | `$1737` | `83 7C 17`                                                                                                    | DATA            | Ends at `$177C`                        |
| `$0F39`     | `$173A` | `F5 0A 53 43 52 4F 4C 4C 2E 4C 4F 47`                                                                         | DATA item       | `"SCROLL.LOG"`                         |
| `$0F45`     | `$1746` | `EB 00`                                                                                                       | DATA item       | 0                                      |
| `$0F47`     | `$1748` | `F5 0D 53 63 72 6F 6C 6C 69 6E 67 20 6C 6F 67`                                                                | DATA item       | `"Scrolling log"`                      |
| `$0F56`     | `$1757` | `F5 22 41 20 6C 6F 67 20 77 69 6E 64 6F 77 20 73 63 72 6F 6C 6C 69 6E 67 20 75 70 20 61 73 20 6C 69 6E 65 73` | DATA item       | `"A log window scrolling up as lines"` |
| `$0F7A`     | `$177B` | `00`                                                                                                          | DATA terminator | `$00`                                  |
| `$0F7B`     | `$177C` | `00`                                                                                                          | Line terminator | `$00`                                  |

### Line 2105

| File offset | Address | Bytes                                                                                                                        | Field           | Value                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------- |
| `$0F7C`     | `$177D` | `D2 17`                                                                                                                      | Next line       | `$17D2`                                     |
| `$0F7E`     | `$177F` | `39 08`                                                                                                                      | Line number     | 2105                                        |
| `$0F80`     | `$1781` | `83 D1 17`                                                                                                                   | DATA            | Ends at `$17D1`                             |
| `$0F83`     | `$1784` | `F5 27 61 72 72 69 76 65 3A 20 61 20 72 69 6E 67 20 6F 66 20 56 52 41 4D 2C 20 6E 6F 74 68 69 6E 67 20 63 6F 70 69 65 64 2E` | DATA item       | `"arrive: a ring of VRAM, nothing copied."` |
| `$0FAC`     | `$17AD` | `F5 00`                                                                                                                      | DATA item       | `""`                                        |
| `$0FAE`     | `$17AF` | `F5 1F 53 70 61 63 65 3A 20 61 20 62 75 72 73 74 20 6F 66 20 32 30 20 20 45 73 63 20 71 75 69 74 73`                         | DATA item       | `"Space: a burst of 20  Esc quits"`         |
| `$0FCF`     | `$17D0` | `00`                                                                                                                         | DATA terminator | `$00`                                       |
| `$0FD0`     | `$17D1` | `00`                                                                                                                         | Line terminator | `$00`                                       |

### Line 2110

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$0FD1`     | `$17D2` | `2A 18`                                                                                                                | Next line       | `$182A`                                   |
| `$0FD3`     | `$17D4` | `3E 08`                                                                                                                | Line number     | 2110                                      |
| `$0FD5`     | `$17D6` | `83 29 18`                                                                                                             | DATA            | Ends at `$1829`                           |
| `$0FD8`     | `$17D9` | `F5 0F 53 43 52 4F 4C 4C 2E 4C 4F 47 2E 54 45 58 54`                                                                   | DATA item       | `"SCROLL.LOG.TEXT"`                       |
| `$0FE9`     | `$17EA` | `EB 00`                                                                                                                | DATA item       | 0                                         |
| `$0FEB`     | `$17EC` | `F5 13 53 63 72 6F 6C 6C 69 6E 67 20 6C 6F 67 2C 20 74 65 78 74`                                                       | DATA item       | `"Scrolling log, text"`                   |
| `$1000`     | `$1801` | `F5 25 54 68 65 20 6C 6F 67 20 69 6E 20 74 68 65 20 2F 2F 65 27 73 20 74 65 78 74 2C 20 61 20 64 6F 74 20 61 74 20 61` | DATA item       | `"The log in the //e's text, a dot at a"` |
| `$1027`     | `$1828` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$1028`     | `$1829` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2115

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$1029`     | `$182A` | `9E 18`                                                                                                                | Next line       | `$189E`                                   |
| `$102B`     | `$182C` | `43 08`                                                                                                                | Line number     | 2115                                      |
| `$102D`     | `$182E` | `83 9D 18`                                                                                                             | DATA            | Ends at `$189D`                           |
| `$1030`     | `$1831` | `F5 25 74 69 6D 65 3A 20 74 68 65 20 72 6F 77 20 68 61 6C 66 20 69 6E 2C 20 68 61 6C 66 20 6F 75 74 20 64 72 61 77 6E` | DATA item       | `"time: the row half in, half out drawn"` |
| `$1057`     | `$1858` | `F5 21 69 6E 20 73 6F 66 74 20 63 68 61 72 61 63 74 65 72 73 20 6F 66 20 61 20 52 41 4D 20 66 6F 6E 74 2E`             | DATA item       | `"in soft characters of a RAM font."`     |
| `$107A`     | `$187B` | `F5 1F 53 70 61 63 65 3A 20 61 20 62 75 72 73 74 20 6F 66 20 32 30 20 20 45 73 63 20 71 75 69 74 73`                   | DATA item       | `"Space: a burst of 20  Esc quits"`       |
| `$109B`     | `$189C` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$109C`     | `$189D` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2120

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$109D`     | `$189E` | `F1 18`                                                                                                                | Next line       | `$18F1`                                   |
| `$109F`     | `$18A0` | `48 08`                                                                                                                | Line number     | 2120                                      |
| `$10A1`     | `$18A2` | `83 F0 18`                                                                                                             | DATA            | Ends at `$18F0`                           |
| `$10A4`     | `$18A5` | `F5 0A 43 4F 4C 4F 55 52 53 2E 34 30`                                                                                  | DATA item       | `"COLOURS.40"`                            |
| `$10B0`     | `$18B1` | `EB 01`                                                                                                                | DATA item       | 1                                         |
| `$10B2`     | `$18B3` | `F5 13 43 6F 6C 6F 75 72 73 2C 20 34 30 20 63 6F 6C 75 6D 6E 73`                                                       | DATA item       | `"Colours, 40 columns"`                   |
| `$10C7`     | `$18C8` | `F5 25 54 68 65 20 63 61 72 64 27 73 20 63 6F 6E 73 6F 6C 65 3A 20 74 68 65 20 2F 2F 65 27 73 20 74 65 78 74 20 69 6E` | DATA item       | `"The card's console: the //e's text in"` |
| `$10EE`     | `$18EF` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$10EF`     | `$18F0` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2125

| File offset | Address | Bytes                                                                                                               | Field           | Value                                    |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------- | --------------- | ---------------------------------------- |
| `$10F0`     | `$18F1` | `55 19`                                                                                                             | Next line       | `$1955`                                  |
| `$10F2`     | `$18F3` | `4D 08`                                                                                                             | Line number     | 2125                                     |
| `$10F4`     | `$18F5` | `83 54 19`                                                                                                          | DATA            | Ends at `$1954`                          |
| `$10F7`     | `$18F8` | `F5 24 31 36 20 63 6F 6C 6F 75 72 73 2C 20 61 20 70 65 6E 20 61 6E 64 20 61 20 62 61 63 6B 67 72 6F 75 6E 64 20 61` | DATA item       | `"16 colours, a pen and a background a"` |
| `$111D`     | `$191E` | `F5 1C 63 65 6C 6C 2E 20 49 74 20 65 6E 64 73 20 61 74 20 74 68 65 20 70 72 6F 6D 70 74 3A`                         | DATA item       | `"cell. It ends at the prompt:"`         |
| `$113B`     | `$193C` | `F5 15 52 55 4E 20 44 45 4D 4F 20 74 6F 20 63 6F 6D 65 20 62 61 63 6B`                                              | DATA item       | `"RUN DEMO to come back"`                |
| `$1152`     | `$1953` | `00`                                                                                                                | DATA terminator | `$00`                                    |
| `$1153`     | `$1954` | `00`                                                                                                                | Line terminator | `$00`                                    |

### Line 2130

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$1154`     | `$1955` | `A8 19`                                                                                                                | Next line       | `$19A8`                                   |
| `$1156`     | `$1957` | `52 08`                                                                                                                | Line number     | 2130                                      |
| `$1158`     | `$1959` | `83 A7 19`                                                                                                             | DATA            | Ends at `$19A7`                           |
| `$115B`     | `$195C` | `F5 0A 43 4F 4C 4F 55 52 53 2E 38 30`                                                                                  | DATA item       | `"COLOURS.80"`                            |
| `$1167`     | `$1968` | `EB 01`                                                                                                                | DATA item       | 1                                         |
| `$1169`     | `$196A` | `F5 13 43 6F 6C 6F 75 72 73 2C 20 38 30 20 63 6F 6C 75 6D 6E 73`                                                       | DATA item       | `"Colours, 80 columns"`                   |
| `$117E`     | `$197F` | `F5 25 54 68 65 20 63 61 72 64 27 73 20 63 6F 6E 73 6F 6C 65 20 69 6E 20 38 30 20 63 6F 6C 75 6D 6E 73 3A 20 61 6C 6C` | DATA item       | `"The card's console in 80 columns: all"` |
| `$11A5`     | `$19A6` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$11A6`     | `$19A7` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2135

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$11A7`     | `$19A8` | `FD 19`                                                                                                                   | Next line       | `$19FD`                                    |
| `$11A9`     | `$19AA` | `57 08`                                                                                                                   | Line number     | 2135                                       |
| `$11AB`     | `$19AC` | `83 FC 19`                                                                                                                | DATA            | Ends at `$19FC`                            |
| `$11AE`     | `$19AF` | `F5 26 74 68 65 20 70 65 6E 20 2F 20 62 61 63 6B 67 72 6F 75 6E 64 20 70 61 69 72 73 2E 20 49 74 20 65 6E 64 73 20 61 74` | DATA item       | `"the pen / background pairs. It ends at"` |
| `$11D6`     | `$19D7` | `F5 0B 74 68 65 20 70 72 6F 6D 70 74 3A`                                                                                  | DATA item       | `"the prompt:"`                            |
| `$11E3`     | `$19E4` | `F5 15 52 55 4E 20 44 45 4D 4F 20 74 6F 20 63 6F 6D 65 20 62 61 63 6B`                                                    | DATA item       | `"RUN DEMO to come back"`                  |
| `$11FA`     | `$19FB` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$11FB`     | `$19FC` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2140

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$11FC`     | `$19FD` | `47 1A`                                                                                                          | Next line       | `$1A47`                                 |
| `$11FE`     | `$19FF` | `5C 08`                                                                                                          | Line number     | 2140                                    |
| `$1200`     | `$1A01` | `83 46 1A`                                                                                                       | DATA            | Ends at `$1A46`                         |
| `$1203`     | `$1A04` | `F5 09 49 4D 55 2E 54 49 4D 45 52`                                                                               | DATA item       | `"IMU.TIMER"`                           |
| `$120E`     | `$1A0F` | `EB 00`                                                                                                          | DATA item       | 0                                       |
| `$1210`     | `$1A11` | `F5 0D 56 65 63 74 6F 72 65 64 20 49 52 51 73`                                                                   | DATA item       | `"Vectored IRQs"`                       |
| `$121F`     | `$1A20` | `F5 23 54 68 65 20 49 4D 55 27 73 20 74 69 6D 65 72 20 74 69 63 6B 73 20 65 76 65 72 79 20 73 65 63 6F 6E 64 3B` | DATA item       | `"The IMU's timer ticks every second;"` |
| `$1244`     | `$1A45` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$1245`     | `$1A46` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2145

| File offset | Address | Bytes                                                                                                         | Field           | Value                                  |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------- | --------------- | -------------------------------------- |
| `$1246`     | `$1A47` | `A5 1A`                                                                                                       | Next line       | `$1AA5`                                |
| `$1248`     | `$1A49` | `61 08`                                                                                                       | Line number     | 2145                                   |
| `$124A`     | `$1A4B` | `83 A4 1A`                                                                                                    | DATA            | Ends at `$1AA4`                        |
| `$124D`     | `$1A4E` | `F5 22 69 74 73 20 68 61 6E 64 6C 65 72 20 63 6F 75 6E 74 73 20 74 68 65 6D 20 61 74 20 74 68 65 20 74 6F 70` | DATA item       | `"its handler counts them at the top"` |
| `$1271`     | `$1A72` | `F5 1F 72 69 67 68 74 20 6F 66 20 74 68 65 20 73 63 72 65 65 6E 2C 20 6F 6E 20 61 6E 64 20 6F 6E 2E`          | DATA item       | `"right of the screen, on and on."`    |
| `$1292`     | `$1A93` | `F5 0E 52 65 73 65 74 20 73 74 6F 70 73 20 69 74`                                                             | DATA item       | `"Reset stops it"`                     |
| `$12A2`     | `$1AA3` | `00`                                                                                                          | DATA terminator | `$00`                                  |
| `$12A3`     | `$1AA4` | `00`                                                                                                          | Line terminator | `$00`                                  |

### Line 2150

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$12A4`     | `$1AA5` | `EB 1A`                                                                                                          | Next line       | `$1AEB`                                 |
| `$12A6`     | `$1AA7` | `66 08`                                                                                                          | Line number     | 2150                                    |
| `$12A8`     | `$1AA9` | `83 EA 1A`                                                                                                       | DATA            | Ends at `$1AEA`                         |
| `$12AB`     | `$1AAC` | `F5 08 50 4C 41 59 2E 4D 4F 44`                                                                                  | DATA item       | `"PLAY.MOD"`                            |
| `$12B5`     | `$1AB6` | `EB 02`                                                                                                          | DATA item       | 2                                       |
| `$12B7`     | `$1AB8` | `F5 0A 4D 4F 44 20 70 6C 61 79 65 72`                                                                            | DATA item       | `"MOD player"`                          |
| `$12C3`     | `$1AC4` | `F5 23 54 68 65 20 73 6F 75 6E 64 20 63 61 72 64 27 73 20 4D 4F 44 20 70 6C 61 79 65 72 20 61 6E 64 20 69 74 73` | DATA item       | `"The sound card's MOD player and its"` |
| `$12E8`     | `$1AE9` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$12E9`     | `$1AEA` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2155

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$12EA`     | `$1AEB` | `00 00`                                                                                                                   | Next line       | `$0000` (last line)                        |
| `$12EC`     | `$1AED` | `6B 08`                                                                                                                   | Line number     | 2155                                       |
| `$12EE`     | `$1AEF` | `83 54 1B`                                                                                                                | DATA            | Ends at `$1B54`                            |
| `$12F1`     | `$1AF2` | `F5 26 74 72 61 63 6B 65 72 20 76 69 65 77 3A 20 6F 70 65 6E 20 61 20 73 6F 6E 67 20 6F 66 20 74 68 65 20 53 4F 4E 47 53` | DATA item       | `"tracker view: open a song of the SONGS"` |
| `$1319`     | `$1B1A` | `F5 20 66 6F 6C 64 65 72 2E 20 49 74 20 65 6E 64 73 20 69 6E 20 69 74 73 20 6F 77 6E 20 6D 65 6E 75 3A`                   | DATA item       | `"folder. It ends in its own menu:"`       |
| `$133B`     | `$1B3C` | `F5 15 52 55 4E 20 44 45 4D 4F 20 74 6F 20 63 6F 6D 65 20 62 61 63 6B`                                                    | DATA item       | `"RUN DEMO to come back"`                  |
| `$1352`     | `$1B53` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$1353`     | `$1B54` | `00`                                                                                                                      | Line terminator | `$00`                                      |
