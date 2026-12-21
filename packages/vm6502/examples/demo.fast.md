# Applesoft2 fast-form program

Load address `$0801` · 5081 bytes · 92 lines · 36 DATA statements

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
| `$000F`     | `$0810` | `DA 1B` | Program end (exclusive)    | `$1BDA`   |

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
| `$006A`     | `$086B` | `68 0F D1 07` | DATA pointer | `$0F68` (file offset `$0767`), line 2001, token at `$0F65` |
| `$006E`     | `$086F` | `B2 0F D2 07` | DATA pointer | `$0FB2` (file offset `$07B1`), line 2002, token at `$0FAF` |
| `$0072`     | `$0873` | `13 10 D3 07` | DATA pointer | `$1013` (file offset `$0812`), line 2003, token at `$1010` |
| `$0076`     | `$0877` | `5E 10 D4 07` | DATA pointer | `$105E` (file offset `$085D`), line 2004, token at `$105B` |
| `$007A`     | `$087B` | `C5 10 D5 07` | DATA pointer | `$10C5` (file offset `$08C4`), line 2005, token at `$10C2` |
| `$007E`     | `$087F` | `10 11 D6 07` | DATA pointer | `$1110` (file offset `$090F`), line 2006, token at `$110D` |
| `$0082`     | `$0883` | `89 11 D7 07` | DATA pointer | `$1189` (file offset `$0988`), line 2007, token at `$1186` |
| `$0086`     | `$0887` | `D6 11 D8 07` | DATA pointer | `$11D6` (file offset `$09D5`), line 2008, token at `$11D3` |
| `$008A`     | `$088B` | `55 12 DA 07` | DATA pointer | `$1255` (file offset `$0A54`), line 2010, token at `$1252` |
| `$008E`     | `$088F` | `A3 12 DF 07` | DATA pointer | `$12A3` (file offset `$0AA2`), line 2015, token at `$12A0` |
| `$0092`     | `$0893` | `11 13 E0 07` | DATA pointer | `$1311` (file offset `$0B10`), line 2016, token at `$130E` |
| `$0096`     | `$0897` | `52 13 E1 07` | DATA pointer | `$1352` (file offset `$0B51`), line 2017, token at `$134F` |
| `$009A`     | `$089B` | `BF 13 E4 07` | DATA pointer | `$13BF` (file offset `$0BBE`), line 2020, token at `$13BC` |
| `$009E`     | `$089F` | `0A 14 E9 07` | DATA pointer | `$140A` (file offset `$0C09`), line 2025, token at `$1407` |
| `$00A2`     | `$08A3` | `72 14 EE 07` | DATA pointer | `$1472` (file offset `$0C71`), line 2030, token at `$146F` |
| `$00A6`     | `$08A7` | `BC 14 F3 07` | DATA pointer | `$14BC` (file offset `$0CBB`), line 2035, token at `$14B9` |
| `$00AA`     | `$08AB` | `20 15 F8 07` | DATA pointer | `$1520` (file offset `$0D1F`), line 2040, token at `$151D` |
| `$00AE`     | `$08AF` | `6F 15 FD 07` | DATA pointer | `$156F` (file offset `$0D6E`), line 2045, token at `$156C` |
| `$00B2`     | `$08B3` | `CD 15 02 08` | DATA pointer | `$15CD` (file offset `$0DCC`), line 2050, token at `$15CA` |
| `$00B6`     | `$08B7` | `13 16 07 08` | DATA pointer | `$1613` (file offset `$0E12`), line 2055, token at `$1610` |
| `$00BA`     | `$08BB` | `75 16 20 08` | DATA pointer | `$1675` (file offset `$0E74`), line 2080, token at `$1672` |
| `$00BE`     | `$08BF` | `B8 16 25 08` | DATA pointer | `$16B8` (file offset `$0EB7`), line 2085, token at `$16B5` |
| `$00C2`     | `$08C3` | `1B 17 2A 08` | DATA pointer | `$171B` (file offset `$0F1A`), line 2090, token at `$1718` |
| `$00C6`     | `$08C7` | `6A 17 2F 08` | DATA pointer | `$176A` (file offset `$0F69`), line 2095, token at `$1767` |
| `$00CA`     | `$08CB` | `BF 17 34 08` | DATA pointer | `$17BF` (file offset `$0FBE`), line 2100, token at `$17BC` |
| `$00CE`     | `$08CF` | `09 18 39 08` | DATA pointer | `$1809` (file offset `$1008`), line 2105, token at `$1806` |
| `$00D2`     | `$08D3` | `5E 18 3E 08` | DATA pointer | `$185E` (file offset `$105D`), line 2110, token at `$185B` |
| `$00D6`     | `$08D7` | `B6 18 43 08` | DATA pointer | `$18B6` (file offset `$10B5`), line 2115, token at `$18B3` |
| `$00DA`     | `$08DB` | `2A 19 48 08` | DATA pointer | `$192A` (file offset `$1129`), line 2120, token at `$1927` |
| `$00DE`     | `$08DF` | `7D 19 4D 08` | DATA pointer | `$197D` (file offset `$117C`), line 2125, token at `$197A` |
| `$00E2`     | `$08E3` | `E1 19 52 08` | DATA pointer | `$19E1` (file offset `$11E0`), line 2130, token at `$19DE` |
| `$00E6`     | `$08E7` | `34 1A 57 08` | DATA pointer | `$1A34` (file offset `$1233`), line 2135, token at `$1A31` |
| `$00EA`     | `$08EB` | `89 1A 5C 08` | DATA pointer | `$1A89` (file offset `$1288`), line 2140, token at `$1A86` |
| `$00EE`     | `$08EF` | `D3 1A 61 08` | DATA pointer | `$1AD3` (file offset `$12D2`), line 2145, token at `$1AD0` |
| `$00F2`     | `$08F3` | `31 1B 66 08` | DATA pointer | `$1B31` (file offset `$1330`), line 2150, token at `$1B2E` |
| `$00F6`     | `$08F7` | `77 1B 6B 08` | DATA pointer | `$1B77` (file offset `$1376`), line 2155, token at `$1B74` |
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
| `$0284`     | `$0A85` | `6B 0E E8 03` | Line target         | Line 1000 → `$0E6B` |
| `$0288`     | `$0A89` | `3A`          | Statement separator | `:`                 |
| `$0289`     | `$0A8A` | `A8`          | Keyword             | `GOSUB`             |
| `$028A`     | `$0A8B` | `CD 0E 4C 04` | Line target         | Line 1100 → `$0ECD` |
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
| `$02B7`     | `$0AB8` | `C1 0D 84 03` | Line target     | Line 900 → `$0DC1` |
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

### Line 515

| File offset | Address | Bytes                                             | Field               | Value                        |
| ----------- | ------- | ------------------------------------------------- | ------------------- | ---------------------------- |
| `$0482`     | `$0C83` | `BB 0C`                                           | Next line           | `$0CBB`                      |
| `$0484`     | `$0C85` | `03 02`                                           | Line number         | 515                          |
| `$0486`     | `$0C87` | `A5`                                              | Keyword             | `IF`                         |
| `$0487`     | `$0C88` | `F7 00`                                           | Variable reference  | STR array slot 0 (`F$`)      |
| `$0489`     | `$0C8A` | `28`                                              | Character           | `"("`                        |
| `$048A`     | `$0C8B` | `F3 00`                                           | Variable reference  | INT slot 0 (`S%`)            |
| `$048C`     | `$0C8D` | `29`                                              | Character           | `")"`                        |
| `$048D`     | `$0C8E` | `C5`                                              | Keyword             | `=`                          |
| `$048E`     | `$0C8F` | `F1 05 49 4E 54 52 4F`                            | String literal      | 5 bytes, `"INTRO"`           |
| `$0495`     | `$0C96` | `C2`                                              | Keyword             | `AND`                        |
| `$0496`     | `$0C97` | `D6`                                              | Keyword             | `PEEK`                       |
| `$0497`     | `$0C98` | `28`                                              | Character           | `"("`                        |
| `$0498`     | `$0C99` | `EF 16 C0`                                        | 16-bit integer      | `$C016`                      |
| `$049B`     | `$0C9C` | `29`                                              | Character           | `")"`                        |
| `$049C`     | `$0C9D` | `C4`                                              | Keyword             | `>`                          |
| `$049D`     | `$0C9E` | `EC 7F`                                           | 8-bit integer       | 127                          |
| `$049F`     | `$0CA0` | `B9`                                              | Keyword             | `THEN`                       |
| `$04A0`     | `$0CA1` | `B0`                                              | Keyword             | `PRINT`                      |
| `$04A1`     | `$0CA2` | `F4 00`                                           | Variable reference  | STR slot 0 (`D$`)            |
| `$04A3`     | `$0CA4` | `F1 0E 52 55 4E 20 49 4E 54 52 4F 2E 46 41 53 54` | String literal      | 14 bytes, `"RUN INTRO.FAST"` |
| `$04B3`     | `$0CB4` | `3A`                                              | Statement separator | `:`                          |
| `$04B4`     | `$0CB5` | `A4`                                              | Keyword             | `GOTO`                       |
| `$04B5`     | `$0CB6` | `A9 0D 30 02`                                     | Line target         | Line 560 → `$0DA9`           |
| `$04B9`     | `$0CBA` | `00`                                              | Line terminator     | `$00`                        |

### Line 520

| File offset | Address | Bytes                                          | Field               | Value                       |
| ----------- | ------- | ---------------------------------------------- | ------------------- | --------------------------- |
| `$04BA`     | `$0CBB` | `F2 0C`                                        | Next line           | `$0CF2`                     |
| `$04BC`     | `$0CBD` | `08 02`                                        | Line number         | 520                         |
| `$04BE`     | `$0CBF` | `A5`                                           | Keyword             | `IF`                        |
| `$04BF`     | `$0CC0` | `F6 00`                                        | Variable reference  | INT array slot 0 (`K%`)     |
| `$04C1`     | `$0CC2` | `28`                                           | Character           | `"("`                       |
| `$04C2`     | `$0CC3` | `F3 00`                                        | Variable reference  | INT slot 0 (`S%`)           |
| `$04C4`     | `$0CC5` | `29`                                           | Character           | `")"`                       |
| `$04C5`     | `$0CC6` | `C5`                                           | Keyword             | `=`                         |
| `$04C6`     | `$0CC7` | `EC 01`                                        | 8-bit integer       | 1                           |
| `$04C8`     | `$0CC9` | `B9`                                           | Keyword             | `THEN`                      |
| `$04C9`     | `$0CCA` | `B0`                                           | Keyword             | `PRINT`                     |
| `$04CA`     | `$0CCB` | `F4 00`                                        | Variable reference  | STR slot 0 (`D$`)           |
| `$04CC`     | `$0CCD` | `F1 07 50 52 45 46 49 58 20`                   | String literal      | 7 bytes, `"PREFIX "`        |
| `$04D5`     | `$0CD6` | `F4 02`                                        | Variable reference  | STR slot 2 (`V$`)           |
| `$04D7`     | `$0CD8` | `3A`                                           | Statement separator | `:`                         |
| `$04D8`     | `$0CD9` | `B0`                                           | Keyword             | `PRINT`                     |
| `$04D9`     | `$0CDA` | `F4 00`                                        | Variable reference  | STR slot 0 (`D$`)           |
| `$04DB`     | `$0CDC` | `F1 0D 52 55 4E 20 45 58 41 4D 50 4C 45 53 2F` | String literal      | 13 bytes, `"RUN EXAMPLES/"` |
| `$04EA`     | `$0CEB` | `F7 00`                                        | Variable reference  | STR array slot 0 (`F$`)     |
| `$04EC`     | `$0CED` | `28`                                           | Character           | `"("`                       |
| `$04ED`     | `$0CEE` | `F3 00`                                        | Variable reference  | INT slot 0 (`S%`)           |
| `$04EF`     | `$0CF0` | `29`                                           | Character           | `")"`                       |
| `$04F0`     | `$0CF1` | `00`                                           | Line terminator     | `$00`                       |

### Line 525

| File offset | Address | Bytes                                                      | Field               | Value                           |
| ----------- | ------- | ---------------------------------------------------------- | ------------------- | ------------------------------- |
| `$04F1`     | `$0CF2` | `3F 0D`                                                    | Next line           | `$0D3F`                         |
| `$04F3`     | `$0CF4` | `0D 02`                                                    | Line number         | 525                             |
| `$04F5`     | `$0CF6` | `A5`                                                       | Keyword             | `IF`                            |
| `$04F6`     | `$0CF7` | `F7 00`                                                    | Variable reference  | STR array slot 0 (`F$`)         |
| `$04F8`     | `$0CF9` | `28`                                                       | Character           | `"("`                           |
| `$04F9`     | `$0CFA` | `F3 00`                                                    | Variable reference  | INT slot 0 (`S%`)               |
| `$04FB`     | `$0CFC` | `29`                                                       | Character           | `")"`                           |
| `$04FC`     | `$0CFD` | `C5`                                                       | Keyword             | `=`                             |
| `$04FD`     | `$0CFE` | `F1 08 50 4C 41 59 2E 4D 4F 44`                            | String literal      | 8 bytes, `"PLAY.MOD"`           |
| `$0507`     | `$0D08` | `C2`                                                       | Keyword             | `AND`                           |
| `$0508`     | `$0D09` | `D6`                                                       | Keyword             | `PEEK`                          |
| `$0509`     | `$0D0A` | `28`                                                       | Character           | `"("`                           |
| `$050A`     | `$0D0B` | `EF 16 C0`                                                 | 16-bit integer      | `$C016`                         |
| `$050D`     | `$0D0E` | `29`                                                       | Character           | `")"`                           |
| `$050E`     | `$0D0F` | `C4`                                                       | Keyword             | `>`                             |
| `$050F`     | `$0D10` | `EC 7F`                                                    | 8-bit integer       | 127                             |
| `$0511`     | `$0D12` | `B9`                                                       | Keyword             | `THEN`                          |
| `$0512`     | `$0D13` | `B0`                                                       | Keyword             | `PRINT`                         |
| `$0513`     | `$0D14` | `F4 00`                                                    | Variable reference  | STR slot 0 (`D$`)               |
| `$0515`     | `$0D16` | `F1 07 50 52 45 46 49 58 20`                               | String literal      | 7 bytes, `"PREFIX "`            |
| `$051E`     | `$0D1F` | `F4 02`                                                    | Variable reference  | STR slot 2 (`V$`)               |
| `$0520`     | `$0D21` | `3A`                                                       | Statement separator | `:`                             |
| `$0521`     | `$0D22` | `B0`                                                       | Keyword             | `PRINT`                         |
| `$0522`     | `$0D23` | `F4 00`                                                    | Variable reference  | STR slot 0 (`D$`)               |
| `$0524`     | `$0D25` | `F1 11 52 55 4E 20 50 4C 41 59 2E 4D 4F 44 2E 46 41 53 54` | String literal      | 17 bytes, `"RUN PLAY.MOD.FAST"` |
| `$0537`     | `$0D38` | `3A`                                                       | Statement separator | `:`                             |
| `$0538`     | `$0D39` | `A4`                                                       | Keyword             | `GOTO`                          |
| `$0539`     | `$0D3A` | `A9 0D 30 02`                                              | Line target         | Line 560 → `$0DA9`              |
| `$053D`     | `$0D3E` | `00`                                                       | Line terminator     | `$00`                           |

### Line 530

| File offset | Address | Bytes                        | Field               | Value                   |
| ----------- | ------- | ---------------------------- | ------------------- | ----------------------- |
| `$053E`     | `$0D3F` | `6D 0D`                      | Next line           | `$0D6D`                 |
| `$0540`     | `$0D41` | `12 02`                      | Line number         | 530                     |
| `$0542`     | `$0D43` | `A5`                         | Keyword             | `IF`                    |
| `$0543`     | `$0D44` | `F6 00`                      | Variable reference  | INT array slot 0 (`K%`) |
| `$0545`     | `$0D46` | `28`                         | Character           | `"("`                   |
| `$0546`     | `$0D47` | `F3 00`                      | Variable reference  | INT slot 0 (`S%`)       |
| `$0548`     | `$0D49` | `29`                         | Character           | `")"`                   |
| `$0549`     | `$0D4A` | `C5`                         | Keyword             | `=`                     |
| `$054A`     | `$0D4B` | `EC 02`                      | 8-bit integer       | 2                       |
| `$054C`     | `$0D4D` | `B9`                         | Keyword             | `THEN`                  |
| `$054D`     | `$0D4E` | `B0`                         | Keyword             | `PRINT`                 |
| `$054E`     | `$0D4F` | `F4 00`                      | Variable reference  | STR slot 0 (`D$`)       |
| `$0550`     | `$0D51` | `F1 07 50 52 45 46 49 58 20` | String literal      | 7 bytes, `"PREFIX "`    |
| `$0559`     | `$0D5A` | `F4 02`                      | Variable reference  | STR slot 2 (`V$`)       |
| `$055B`     | `$0D5C` | `3A`                         | Statement separator | `:`                     |
| `$055C`     | `$0D5D` | `B0`                         | Keyword             | `PRINT`                 |
| `$055D`     | `$0D5E` | `F4 00`                      | Variable reference  | STR slot 0 (`D$`)       |
| `$055F`     | `$0D60` | `F1 04 52 55 4E 20`          | String literal      | 4 bytes, `"RUN "`       |
| `$0565`     | `$0D66` | `F7 00`                      | Variable reference  | STR array slot 0 (`F$`) |
| `$0567`     | `$0D68` | `28`                         | Character           | `"("`                   |
| `$0568`     | `$0D69` | `F3 00`                      | Variable reference  | INT slot 0 (`S%`)       |
| `$056A`     | `$0D6B` | `29`                         | Character           | `")"`                   |
| `$056B`     | `$0D6C` | `00`                         | Line terminator     | `$00`                   |

### Line 540

| File offset | Address | Bytes                  | Field              | Value                   |
| ----------- | ------- | ---------------------- | ------------------ | ----------------------- |
| `$056C`     | `$0D6D` | `82 0D`                | Next line          | `$0D82`                 |
| `$056E`     | `$0D6F` | `1C 02`                | Line number        | 540                     |
| `$0570`     | `$0D71` | `B0`                   | Keyword            | `PRINT`                 |
| `$0571`     | `$0D72` | `F4 00`                | Variable reference | STR slot 0 (`D$`)       |
| `$0573`     | `$0D74` | `F1 05 42 52 55 4E 20` | String literal     | 5 bytes, `"BRUN "`      |
| `$057A`     | `$0D7B` | `F7 00`                | Variable reference | STR array slot 0 (`F$`) |
| `$057C`     | `$0D7D` | `28`                   | Character          | `"("`                   |
| `$057D`     | `$0D7E` | `F3 00`                | Variable reference | INT slot 0 (`S%`)       |
| `$057F`     | `$0D80` | `29`                   | Character          | `")"`                   |
| `$0580`     | `$0D81` | `00`                   | Line terminator    | `$00`                   |

### Line 550

| File offset | Address | Bytes                     | Field               | Value                   |
| ----------- | ------- | ------------------------- | ------------------- | ----------------------- |
| `$0581`     | `$0D82` | `A9 0D`                   | Next line           | `$0DA9`                 |
| `$0583`     | `$0D84` | `26 02`                   | Line number         | 550                     |
| `$0585`     | `$0D86` | `A5`                      | Keyword             | `IF`                    |
| `$0586`     | `$0D87` | `F7 00`                   | Variable reference  | STR array slot 0 (`F$`) |
| `$0588`     | `$0D89` | `28`                      | Character           | `"("`                   |
| `$0589`     | `$0D8A` | `F3 00`                   | Variable reference  | INT slot 0 (`S%`)       |
| `$058B`     | `$0D8C` | `29`                      | Character           | `")"`                   |
| `$058C`     | `$0D8D` | `C5`                      | Keyword             | `=`                     |
| `$058D`     | `$0D8E` | `F1 06 45 58 50 41 4E 44` | String literal      | 6 bytes, `"EXPAND"`     |
| `$0595`     | `$0D96` | `B9`                      | Keyword             | `THEN`                  |
| `$0596`     | `$0D97` | `B3`                      | Keyword             | `GET`                   |
| `$0597`     | `$0D98` | `F4 03`                   | Variable reference  | STR slot 3 (`K$`)       |
| `$0599`     | `$0D9A` | `3A`                      | Statement separator | `:`                     |
| `$059A`     | `$0D9B` | `AF`                      | Keyword             | `POKE`                  |
| `$059B`     | `$0D9C` | `EF 80 C0`                | 16-bit integer      | `$C080`                 |
| `$059E`     | `$0D9F` | `BD`                      | Keyword             | `+`                     |
| `$059F`     | `$0DA0` | `F3 04`                   | Variable reference  | INT slot 4 (`SL%`)      |
| `$05A1`     | `$0DA2` | `BF`                      | Keyword             | `*`                     |
| `$05A2`     | `$0DA3` | `ED 10`                   | 8-bit integer       | `$10`                   |
| `$05A4`     | `$0DA5` | `2C`                      | Character           | `","`                   |
| `$05A5`     | `$0DA6` | `EC 00`                   | 8-bit integer       | 0                       |
| `$05A7`     | `$0DA8` | `00`                      | Line terminator     | `$00`                   |

### Line 560

| File offset | Address | Bytes               | Field               | Value             |
| ----------- | ------- | ------------------- | ------------------- | ----------------- |
| `$05A8`     | `$0DA9` | `C1 0D`             | Next line           | `$0DC1`           |
| `$05AA`     | `$0DAB` | `30 02`             | Line number         | 560               |
| `$05AC`     | `$0DAD` | `88`                | Keyword             | `TEXT`            |
| `$05AD`     | `$0DAE` | `3A`                | Statement separator | `:`               |
| `$05AE`     | `$0DAF` | `B0`                | Keyword             | `PRINT`           |
| `$05AF`     | `$0DB0` | `F4 00`             | Variable reference  | STR slot 0 (`D$`) |
| `$05B1`     | `$0DB2` | `F1 04 52 55 4E 20` | String literal      | 4 bytes, `"RUN "` |
| `$05B7`     | `$0DB8` | `F4 02`             | Variable reference  | STR slot 2 (`V$`) |
| `$05B9`     | `$0DBA` | `F1 04 44 45 4D 4F` | String literal      | 4 bytes, `"DEMO"` |
| `$05BF`     | `$0DC0` | `00`                | Line terminator     | `$00`             |

### Line 900

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$05C0`     | `$0DC1` | `C6 0D` | Next line       | `$0DC6` |
| `$05C2`     | `$0DC3` | `84 03` | Line number     | 900     |
| `$05C4`     | `$0DC5` | `00`    | Line terminator | `$00`   |

### Line 901

| File offset | Address | Bytes   | Field               | Value             |
| ----------- | ------- | ------- | ------------------- | ----------------- |
| `$05C5`     | `$0DC6` | `DA 0D` | Next line           | `$0DDA`           |
| `$05C7`     | `$0DC8` | `85 03` | Line number         | 901               |
| `$05C9`     | `$0DCA` | `F3 05` | Variable reference  | INT slot 5 (`E%`) |
| `$05CB`     | `$0DCC` | `C5`    | Keyword             | `=`               |
| `$05CC`     | `$0DCD` | `D6`    | Keyword             | `PEEK`            |
| `$05CD`     | `$0DCE` | `28`    | Character           | `"("`             |
| `$05CE`     | `$0DCF` | `ED DE` | 8-bit integer       | `$DE`             |
| `$05D0`     | `$0DD1` | `29`    | Character           | `")"`             |
| `$05D1`     | `$0DD2` | `3A`    | Statement separator | `:`               |
| `$05D2`     | `$0DD3` | `AF`    | Keyword             | `POKE`            |
| `$05D3`     | `$0DD4` | `ED D8` | 8-bit integer       | `$D8`             |
| `$05D5`     | `$0DD6` | `2C`    | Character           | `","`             |
| `$05D6`     | `$0DD7` | `EC 00` | 8-bit integer       | 0                 |
| `$05D8`     | `$0DD9` | `00`    | Line terminator     | `$00`             |

### Line 905

| File offset | Address | Bytes         | Field              | Value              |
| ----------- | ------- | ------------- | ------------------ | ------------------ |
| `$05D9`     | `$0DDA` | `EB 0D`       | Next line          | `$0DEB`            |
| `$05DB`     | `$0DDC` | `89 03`       | Line number        | 905                |
| `$05DD`     | `$0DDE` | `A5`          | Keyword            | `IF`               |
| `$05DE`     | `$0DDF` | `F3 05`       | Variable reference | INT slot 5 (`E%`)  |
| `$05E0`     | `$0DE1` | `C5`          | Keyword            | `=`                |
| `$05E1`     | `$0DE2` | `EC FF`       | 8-bit integer      | 255                |
| `$05E3`     | `$0DE4` | `B9`          | Keyword            | `THEN`             |
| `$05E4`     | `$0DE5` | `A4`          | Keyword            | `GOTO`             |
| `$05E5`     | `$0DE6` | `2D 0C 18 01` | Line target        | Line 280 → `$0C2D` |
| `$05E9`     | `$0DEA` | `00`          | Line terminator    | `$00`              |

### Line 910

| File offset | Address | Bytes                              | Field               | Value                   |
| ----------- | ------- | ---------------------------------- | ------------------- | ----------------------- |
| `$05EA`     | `$0DEB` | `2C 0E`                            | Next line           | `$0E2C`                 |
| `$05EC`     | `$0DED` | `8E 03`                            | Line number         | 910                     |
| `$05EE`     | `$0DEF` | `AF`                               | Keyword             | `POKE`                  |
| `$05EF`     | `$0DF0` | `EF 0E C0`                         | 16-bit integer      | `$C00E`                 |
| `$05F2`     | `$0DF3` | `2C`                               | Character           | `","`                   |
| `$05F3`     | `$0DF4` | `EC 00`                            | 8-bit integer       | 0                       |
| `$05F5`     | `$0DF6` | `3A`                               | Statement separator | `:`                     |
| `$05F6`     | `$0DF7` | `B0`                               | Keyword             | `PRINT`                 |
| `$05F7`     | `$0DF8` | `F4 00`                            | Variable reference  | STR slot 0 (`D$`)       |
| `$05F9`     | `$0DFA` | `F1 07 50 52 45 46 49 58 20`       | String literal      | 7 bytes, `"PREFIX "`    |
| `$0602`     | `$0E03` | `F4 01`                            | Variable reference  | STR slot 1 (`P$`)       |
| `$0604`     | `$0E05` | `3A`                               | Statement separator | `:`                     |
| `$0605`     | `$0E06` | `B0`                               | Keyword             | `PRINT`                 |
| `$0606`     | `$0E07` | `F4 04`                            | Variable reference  | STR slot 4 (`CR$`)      |
| `$0608`     | `$0E09` | `3B`                               | Character           | `";"`                   |
| `$0609`     | `$0E0A` | `3A`                               | Statement separator | `:`                     |
| `$060A`     | `$0E0B` | `88`                               | Keyword             | `TEXT`                  |
| `$060B`     | `$0E0C` | `3A`                               | Statement separator | `:`                     |
| `$060C`     | `$0E0D` | `96`                               | Keyword             | `HOME`                  |
| `$060D`     | `$0E0E` | `3A`                               | Statement separator | `:`                     |
| `$060E`     | `$0E0F` | `B0`                               | Keyword             | `PRINT`                 |
| `$060F`     | `$0E10` | `F1 06 45 72 72 6F 72 20`          | String literal      | 6 bytes, `"Error "`     |
| `$0617`     | `$0E18` | `F3 05`                            | Variable reference  | INT slot 5 (`E%`)       |
| `$0619`     | `$0E1A` | `F1 09 20 72 75 6E 6E 69 6E 67 20` | String literal      | 9 bytes, `" running "`  |
| `$0624`     | `$0E25` | `F7 00`                            | Variable reference  | STR array slot 0 (`F$`) |
| `$0626`     | `$0E27` | `28`                               | Character           | `"("`                   |
| `$0627`     | `$0E28` | `F3 00`                            | Variable reference  | INT slot 0 (`S%`)       |
| `$0629`     | `$0E2A` | `29`                               | Character           | `")"`                   |
| `$062A`     | `$0E2B` | `00`                               | Line terminator     | `$00`                   |

### Line 920

| File offset | Address | Bytes                                             | Field              | Value                        |
| ----------- | ------- | ------------------------------------------------- | ------------------ | ---------------------------- |
| `$062B`     | `$0E2C` | `49 0E`                                           | Next line          | `$0E49`                      |
| `$062D`     | `$0E2E` | `98 03`                                           | Line number        | 920                          |
| `$062F`     | `$0E30` | `A5`                                              | Keyword            | `IF`                         |
| `$0630`     | `$0E31` | `F3 05`                                           | Variable reference | INT slot 5 (`E%`)            |
| `$0632`     | `$0E33` | `C5`                                              | Keyword            | `=`                          |
| `$0633`     | `$0E34` | `EC 06`                                           | 8-bit integer      | 6                            |
| `$0635`     | `$0E36` | `B9`                                              | Keyword            | `THEN`                       |
| `$0636`     | `$0E37` | `B0`                                              | Keyword            | `PRINT`                      |
| `$0637`     | `$0E38` | `F1 0E 46 69 6C 65 20 6E 6F 74 20 66 6F 75 6E 64` | String literal     | 14 bytes, `"File not found"` |
| `$0647`     | `$0E48` | `00`                                              | Line terminator    | `$00`                        |

### Line 930

| File offset | Address | Bytes                                                | Field               | Value                         |
| ----------- | ------- | ---------------------------------------------------- | ------------------- | ----------------------------- |
| `$0648`     | `$0E49` | `6B 0E`                                              | Next line           | `$0E6B`                       |
| `$064A`     | `$0E4B` | `A2 03`                                              | Line number         | 930                           |
| `$064C`     | `$0E4D` | `B0`                                                 | Keyword             | `PRINT`                       |
| `$064D`     | `$0E4E` | `F1 0F 41 20 6B 65 79 3A 20 74 68 65 20 6D 65 6E 75` | String literal      | 15 bytes, `"A key: the menu"` |
| `$065E`     | `$0E5F` | `3B`                                                 | Character           | `";"`                         |
| `$065F`     | `$0E60` | `3A`                                                 | Statement separator | `:`                           |
| `$0660`     | `$0E61` | `B3`                                                 | Keyword             | `GET`                         |
| `$0661`     | `$0E62` | `F4 03`                                              | Variable reference  | STR slot 3 (`K$`)             |
| `$0663`     | `$0E64` | `3A`                                                 | Statement separator | `:`                           |
| `$0664`     | `$0E65` | `A4`                                                 | Keyword             | `GOTO`                        |
| `$0665`     | `$0E66` | `B2 0A 78 00`                                        | Line target         | Line 120 → `$0AB2`            |
| `$0669`     | `$0E6A` | `00`                                                 | Line terminator     | `$00`                         |

### Line 1000

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$066A`     | `$0E6B` | `70 0E` | Next line       | `$0E70` |
| `$066C`     | `$0E6D` | `E8 03` | Line number     | 1000    |
| `$066E`     | `$0E6F` | `00`    | Line terminator | `$00`   |

### Line 1010

| File offset | Address | Bytes      | Field               | Value              |
| ----------- | ------- | ---------- | ------------------- | ------------------ |
| `$066F`     | `$0E70` | `C5 0E`    | Next line           | `$0EC5`            |
| `$0671`     | `$0E72` | `F2 03`    | Line number         | 1010               |
| `$0673`     | `$0E74` | `AF`       | Keyword             | `POKE`             |
| `$0674`     | `$0E75` | `EF 06 C0` | 16-bit integer      | `$C006`            |
| `$0677`     | `$0E78` | `2C`       | Character           | `","`              |
| `$0678`     | `$0E79` | `EC 00`    | 8-bit integer       | 0                  |
| `$067A`     | `$0E7B` | `3A`       | Statement separator | `:`                |
| `$067B`     | `$0E7C` | `F3 04`    | Variable reference  | INT slot 4 (`SL%`) |
| `$067D`     | `$0E7E` | `C5`       | Keyword             | `=`                |
| `$067E`     | `$0E7F` | `EC 00`    | 8-bit integer       | 0                  |
| `$0680`     | `$0E81` | `3A`       | Statement separator | `:`                |
| `$0681`     | `$0E82` | `81`       | Keyword             | `FOR`              |
| `$0682`     | `$0E83` | `F3 01`    | Variable reference  | INT slot 1 (`I%`)  |
| `$0684`     | `$0E85` | `C5`       | Keyword             | `=`                |
| `$0685`     | `$0E86` | `EC 01`    | 8-bit integer       | 1                  |
| `$0687`     | `$0E88` | `B6`       | Keyword             | `TO`               |
| `$0688`     | `$0E89` | `EC 07`    | 8-bit integer       | 7                  |
| `$068A`     | `$0E8B` | `3A`       | Statement separator | `:`                |
| `$068B`     | `$0E8C` | `F2 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$068D`     | `$0E8E` | `C5`       | Keyword             | `=`                |
| `$068E`     | `$0E8F` | `EF 00 C0` | 16-bit integer      | `$C000`            |
| `$0691`     | `$0E92` | `BD`       | Keyword             | `+`                |
| `$0692`     | `$0E93` | `F3 01`    | Variable reference  | INT slot 1 (`I%`)  |
| `$0694`     | `$0E95` | `BF`       | Keyword             | `*`                |
| `$0695`     | `$0E96` | `EF 00 01` | 16-bit integer      | `$100`             |
| `$0698`     | `$0E99` | `3A`       | Statement separator | `:`                |
| `$0699`     | `$0E9A` | `A5`       | Keyword             | `IF`               |
| `$069A`     | `$0E9B` | `D6`       | Keyword             | `PEEK`             |
| `$069B`     | `$0E9C` | `28`       | Character           | `"("`              |
| `$069C`     | `$0E9D` | `F2 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$069E`     | `$0E9F` | `BD`       | Keyword             | `+`                |
| `$069F`     | `$0EA0` | `ED F0`    | 8-bit integer       | `$F0`              |
| `$06A1`     | `$0EA2` | `29`       | Character           | `")"`              |
| `$06A2`     | `$0EA3` | `C5`       | Keyword             | `=`                |
| `$06A3`     | `$0EA4` | `ED 56`    | 8-bit integer       | `$56`              |
| `$06A5`     | `$0EA6` | `C2`       | Keyword             | `AND`              |
| `$06A6`     | `$0EA7` | `D6`       | Keyword             | `PEEK`             |
| `$06A7`     | `$0EA8` | `28`       | Character           | `"("`              |
| `$06A8`     | `$0EA9` | `F2 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$06AA`     | `$0EAB` | `BD`       | Keyword             | `+`                |
| `$06AB`     | `$0EAC` | `ED F1`    | 8-bit integer       | `$F1`              |
| `$06AD`     | `$0EAE` | `29`       | Character           | `")"`              |
| `$06AE`     | `$0EAF` | `C5`       | Keyword             | `=`                |
| `$06AF`     | `$0EB0` | `ED 43`    | 8-bit integer       | `$43`              |
| `$06B1`     | `$0EB2` | `B9`       | Keyword             | `THEN`             |
| `$06B2`     | `$0EB3` | `F3 04`    | Variable reference  | INT slot 4 (`SL%`) |
| `$06B4`     | `$0EB5` | `C5`       | Keyword             | `=`                |
| `$06B5`     | `$0EB6` | `F3 01`    | Variable reference  | INT slot 1 (`I%`)  |
| `$06B7`     | `$0EB8` | `3A`       | Statement separator | `:`                |
| `$06B8`     | `$0EB9` | `F3 09`    | Variable reference  | INT slot 9 (`VC%`) |
| `$06BA`     | `$0EBB` | `C5`       | Keyword             | `=`                |
| `$06BB`     | `$0EBC` | `D6`       | Keyword             | `PEEK`             |
| `$06BC`     | `$0EBD` | `28`       | Character           | `"("`              |
| `$06BD`     | `$0EBE` | `F2 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$06BF`     | `$0EC0` | `BD`       | Keyword             | `+`                |
| `$06C0`     | `$0EC1` | `ED F2`    | 8-bit integer       | `$F2`              |
| `$06C2`     | `$0EC3` | `29`       | Character           | `")"`              |
| `$06C3`     | `$0EC4` | `00`       | Line terminator     | `$00`              |

### Line 1020

| File offset | Address | Bytes   | Field               | Value    |
| ----------- | ------- | ------- | ------------------- | -------- |
| `$06C4`     | `$0EC5` | `CD 0E` | Next line           | `$0ECD`  |
| `$06C6`     | `$0EC7` | `FC 03` | Line number         | 1020     |
| `$06C8`     | `$0EC9` | `82`    | Keyword             | `NEXT`   |
| `$06C9`     | `$0ECA` | `3A`    | Statement separator | `:`      |
| `$06CA`     | `$0ECB` | `A9`    | Keyword             | `RETURN` |
| `$06CB`     | `$0ECC` | `00`    | Line terminator     | `$00`    |

### Line 1100

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$06CC`     | `$0ECD` | `D2 0E` | Next line       | `$0ED2` |
| `$06CE`     | `$0ECF` | `4C 04` | Line number     | 1100    |
| `$06D0`     | `$0ED1` | `00`    | Line terminator | `$00`   |

### Line 1105

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$06D1`     | `$0ED2` | `D7 0E` | Next line       | `$0ED7` |
| `$06D3`     | `$0ED4` | `51 04` | Line number     | 1105    |
| `$06D5`     | `$0ED6` | `00`    | Line terminator | `$00`   |

### Line 1110

| File offset | Address | Bytes   | Field               | Value              |
| ----------- | ------- | ------- | ------------------- | ------------------ |
| `$06D6`     | `$0ED7` | `F0 0E` | Next line           | `$0EF0`            |
| `$06D8`     | `$0ED9` | `56 04` | Line number         | 1110               |
| `$06DA`     | `$0EDB` | `F3 08` | Variable reference  | INT slot 8 (`CO%`) |
| `$06DC`     | `$0EDD` | `C5`    | Keyword             | `=`                |
| `$06DD`     | `$0EDE` | `F3 04` | Variable reference  | INT slot 4 (`SL%`) |
| `$06DF`     | `$0EE0` | `C4`    | Keyword             | `>`                |
| `$06E0`     | `$0EE1` | `EC 00` | 8-bit integer       | 0                  |
| `$06E2`     | `$0EE3` | `C2`    | Keyword             | `AND`              |
| `$06E3`     | `$0EE4` | `F3 09` | Variable reference  | INT slot 9 (`VC%`) |
| `$06E5`     | `$0EE6` | `C4`    | Keyword             | `>`                |
| `$06E6`     | `$0EE7` | `EC 03` | 8-bit integer       | 3                  |
| `$06E8`     | `$0EE9` | `3A`    | Statement separator | `:`                |
| `$06E9`     | `$0EEA` | `F4 04` | Variable reference  | STR slot 4 (`CR$`) |
| `$06EB`     | `$0EEC` | `C5`    | Keyword             | `=`                |
| `$06EC`     | `$0EED` | `F1 00` | String literal      | 0 bytes, `""`      |
| `$06EE`     | `$0EEF` | `00`    | Line terminator     | `$00`              |

### Line 1115

| File offset | Address | Bytes                                          | Field               | Value                       |
| ----------- | ------- | ---------------------------------------------- | ------------------- | --------------------------- |
| `$06EF`     | `$0EF0` | `38 0F`                                        | Next line           | `$0F38`                     |
| `$06F1`     | `$0EF2` | `5B 04`                                        | Line number         | 1115                        |
| `$06F3`     | `$0EF4` | `B0`                                           | Keyword             | `PRINT`                     |
| `$06F4`     | `$0EF5` | `F4 00`                                        | Variable reference  | STR slot 0 (`D$`)           |
| `$06F6`     | `$0EF7` | `F1 0D 42 4C 4F 41 44 20 4D 45 4E 55 2E 46 58` | String literal      | 13 bytes, `"BLOAD MENU.FX"` |
| `$0705`     | `$0F06` | `3A`                                           | Statement separator | `:`                         |
| `$0706`     | `$0F07` | `AF`                                           | Keyword             | `POKE`                      |
| `$0707`     | `$0F08` | `EF 00 24`                                     | 16-bit integer      | `$2400`                     |
| `$070A`     | `$0F0B` | `2C`                                           | Character           | `","`                       |
| `$070B`     | `$0F0C` | `28`                                           | Character           | `"("`                       |
| `$070C`     | `$0F0D` | `ED C0`                                        | 8-bit integer       | `$C0`                       |
| `$070E`     | `$0F0F` | `BD`                                           | Keyword             | `+`                         |
| `$070F`     | `$0F10` | `F3 04`                                        | Variable reference  | INT slot 4 (`SL%`)          |
| `$0711`     | `$0F12` | `29`                                           | Character           | `")"`                       |
| `$0712`     | `$0F13` | `BF`                                           | Keyword             | `*`                         |
| `$0713`     | `$0F14` | `F3 08`                                        | Variable reference  | INT slot 8 (`CO%`)          |
| `$0715`     | `$0F16` | `3A`                                           | Statement separator | `:`                         |
| `$0716`     | `$0F17` | `AF`                                           | Keyword             | `POKE`                      |
| `$0717`     | `$0F18` | `EF F5 03`                                     | 16-bit integer      | `$3F5`                      |
| `$071A`     | `$0F1B` | `2C`                                           | Character           | `","`                       |
| `$071B`     | `$0F1C` | `ED 4C`                                        | 8-bit integer       | `$4C`                       |
| `$071D`     | `$0F1E` | `3A`                                           | Statement separator | `:`                         |
| `$071E`     | `$0F1F` | `AF`                                           | Keyword             | `POKE`                      |
| `$071F`     | `$0F20` | `EF F6 03`                                     | 16-bit integer      | `$3F6`                      |
| `$0722`     | `$0F23` | `2C`                                           | Character           | `","`                       |
| `$0723`     | `$0F24` | `ED 01`                                        | 8-bit integer       | `$1`                        |
| `$0725`     | `$0F26` | `3A`                                           | Statement separator | `:`                         |
| `$0726`     | `$0F27` | `AF`                                           | Keyword             | `POKE`                      |
| `$0727`     | `$0F28` | `EF F7 03`                                     | 16-bit integer      | `$3F7`                      |
| `$072A`     | `$0F2B` | `2C`                                           | Character           | `","`                       |
| `$072B`     | `$0F2C` | `ED 24`                                        | 8-bit integer       | `$24`                       |
| `$072D`     | `$0F2E` | `3A`                                           | Statement separator | `:`                         |
| `$072E`     | `$0F2F` | `A5`                                           | Keyword             | `IF`                        |
| `$072F`     | `$0F30` | `F3 08`                                        | Variable reference  | INT slot 8 (`CO%`)          |
| `$0731`     | `$0F32` | `C5`                                           | Keyword             | `=`                         |
| `$0732`     | `$0F33` | `EC 00`                                        | 8-bit integer       | 0                           |
| `$0734`     | `$0F35` | `B9`                                           | Keyword             | `THEN`                      |
| `$0735`     | `$0F36` | `A9`                                           | Keyword             | `RETURN`                    |
| `$0736`     | `$0F37` | `00`                                           | Line terminator     | `$00`                       |

### Line 1120

| File offset | Address | Bytes            | Field               | Value              |
| ----------- | ------- | ---------------- | ------------------- | ------------------ |
| `$0737`     | `$0F38` | `5C 0F`          | Next line           | `$0F5C`            |
| `$0739`     | `$0F3A` | `60 04`          | Line number         | 1120               |
| `$073B`     | `$0F3C` | `B0`             | Keyword             | `PRINT`            |
| `$073C`     | `$0F3D` | `F4 00`          | Variable reference  | STR slot 0 (`D$`)  |
| `$073E`     | `$0F3F` | `F1 03 50 52 23` | String literal      | 3 bytes, `"PR#"`   |
| `$0743`     | `$0F44` | `F3 04`          | Variable reference  | INT slot 4 (`SL%`) |
| `$0745`     | `$0F46` | `3A`             | Statement separator | `:`                |
| `$0746`     | `$0F47` | `F4 04`          | Variable reference  | STR slot 4 (`CR$`) |
| `$0748`     | `$0F49` | `C5`             | Keyword             | `=`                |
| `$0749`     | `$0F4A` | `DB`             | Keyword             | `CHR$`             |
| `$074A`     | `$0F4B` | `28`             | Character           | `"("`              |
| `$074B`     | `$0F4C` | `EC 03`          | 8-bit integer       | 3                  |
| `$074D`     | `$0F4E` | `29`             | Character           | `")"`              |
| `$074E`     | `$0F4F` | `BD`             | Keyword             | `+`                |
| `$074F`     | `$0F50` | `F1 01 30`       | String literal      | 1 bytes, `"0"`     |
| `$0752`     | `$0F53` | `BD`             | Keyword             | `+`                |
| `$0753`     | `$0F54` | `DB`             | Keyword             | `CHR$`             |
| `$0754`     | `$0F55` | `28`             | Character           | `"("`              |
| `$0755`     | `$0F56` | `EC 7F`          | 8-bit integer       | 127                |
| `$0757`     | `$0F58` | `29`             | Character           | `")"`              |
| `$0758`     | `$0F59` | `3A`             | Statement separator | `:`                |
| `$0759`     | `$0F5A` | `A9`             | Keyword             | `RETURN`           |
| `$075A`     | `$0F5B` | `00`             | Line terminator     | `$00`              |

### Line 2000

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$075B`     | `$0F5C` | `61 0F` | Next line       | `$0F61` |
| `$075D`     | `$0F5E` | `D0 07` | Line number     | 2000    |
| `$075F`     | `$0F60` | `00`    | Line terminator | `$00`   |

### Line 2001

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$0760`     | `$0F61` | `AB 0F`                                                                                                                | Next line       | `$0FAB`                                   |
| `$0762`     | `$0F63` | `D1 07`                                                                                                                | Line number     | 2001                                      |
| `$0764`     | `$0F65` | `83 AA 0F`                                                                                                             | DATA            | Ends at `$0FAA`                           |
| `$0767`     | `$0F68` | `F5 05 49 4E 54 52 4F`                                                                                                 | DATA item       | `"INTRO"`                                 |
| `$076E`     | `$0F6F` | `EB 01`                                                                                                                | DATA item       | 1                                         |
| `$0770`     | `$0F71` | `F5 0F 44 65 6D 6F 73 63 65 6E 65 20 69 6E 74 72 6F`                                                                   | DATA item       | `"Demoscene intro"`                       |
| `$0781`     | `$0F82` | `F5 25 41 20 6C 6F 67 6F 2C 20 72 61 69 6E 62 6F 77 73 20 61 6E 64 20 6C 65 74 74 65 72 73 20 63 6F 6C 6F 75 72 65 64` | DATA item       | `"A logo, rainbows and letters coloured"` |
| `$07A8`     | `$0FA9` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$07A9`     | `$0FAA` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2002

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$07AA`     | `$0FAB` | `0C 10`                                                                                                                   | Next line       | `$100C`                                    |
| `$07AC`     | `$0FAD` | `D2 07`                                                                                                                   | Line number     | 2002                                       |
| `$07AE`     | `$0FAF` | `83 0B 10`                                                                                                                | DATA            | Ends at `$100B`                            |
| `$07B1`     | `$0FB2` | `F5 26 62 79 20 70 61 6C 65 74 74 65 20 63 79 63 6C 69 6E 67 2C 20 61 20 73 69 6E 65 20 73 63 72 6F 6C 6C 65 72 20 6F 66` | DATA item       | `"by palette cycling, a sine scroller of"` |
| `$07D9`     | `$0FDA` | `F5 23 73 70 72 69 74 65 73 2C 20 73 74 61 72 73 2C 20 61 20 4D 4F 44 20 61 6E 64 20 69 74 73 20 62 61 72 73 2E`          | DATA item       | `"sprites, stars, a MOD and its bars."`    |
| `$07FE`     | `$0FFF` | `F5 09 45 73 63 20 71 75 69 74 73`                                                                                        | DATA item       | `"Esc quits"`                              |
| `$0809`     | `$100A` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$080A`     | `$100B` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2003

| File offset | Address | Bytes                                                                                                               | Field           | Value                                    |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------- | --------------- | ---------------------------------------- |
| `$080B`     | `$100C` | `57 10`                                                                                                             | Next line       | `$1057`                                  |
| `$080D`     | `$100E` | `D3 07`                                                                                                             | Line number     | 2003                                     |
| `$080F`     | `$1010` | `83 56 10`                                                                                                          | DATA            | Ends at `$1056`                          |
| `$0812`     | `$1013` | `F5 07 43 59 43 4C 49 4E 47`                                                                                        | DATA item       | `"CYCLING"`                              |
| `$081B`     | `$101C` | `EB 00`                                                                                                             | DATA item       | 0                                        |
| `$081D`     | `$101E` | `F5 0F 50 61 6C 65 74 74 65 20 63 79 63 6C 69 6E 67`                                                                | DATA item       | `"Palette cycling"`                      |
| `$082E`     | `$102F` | `F5 24 41 20 77 61 74 65 72 66 61 6C 6C 2C 20 61 20 6C 61 6B 65 2C 20 6C 61 76 61 20 61 6E 64 20 73 74 61 72 73 3A` | DATA item       | `"A waterfall, a lake, lava and stars:"` |
| `$0854`     | `$1055` | `00`                                                                                                                | DATA terminator | `$00`                                    |
| `$0855`     | `$1056` | `00`                                                                                                                | Line terminator | `$00`                                    |

### Line 2004

| File offset | Address | Bytes                                                                                                                        | Field           | Value                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------- |
| `$0856`     | `$1057` | `BE 10`                                                                                                                      | Next line       | `$10BE`                                     |
| `$0858`     | `$1059` | `D4 07`                                                                                                                      | Line number     | 2004                                        |
| `$085A`     | `$105B` | `83 BD 10`                                                                                                                   | DATA            | Ends at `$10BD`                             |
| `$085D`     | `$105E` | `F5 27 6F 6E 6C 79 20 74 68 65 20 70 61 6C 65 74 74 65 20 6D 6F 76 65 73 2C 20 34 20 72 61 6E 67 65 73 20 63 79 63 6C 65 64` | DATA item       | `"only the palette moves, 4 ranges cycled"` |
| `$0886`     | `$1087` | `F5 26 62 79 20 74 68 65 20 63 61 72 64 3B 20 74 68 65 20 36 35 30 32 20 77 61 69 74 73 20 66 6F 72 20 61 20 6B 65 79 2E`    | DATA item       | `"by the card; the 6502 waits for a key."`  |
| `$08AE`     | `$10AF` | `F5 0B 41 20 6B 65 79 20 71 75 69 74 73`                                                                                     | DATA item       | `"A key quits"`                             |
| `$08BB`     | `$10BC` | `00`                                                                                                                         | DATA terminator | `$00`                                       |
| `$08BC`     | `$10BD` | `00`                                                                                                                         | Line terminator | `$00`                                       |

### Line 2005

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$08BD`     | `$10BE` | `09 11`                                                                                                                   | Next line       | `$1109`                                    |
| `$08BF`     | `$10C0` | `D5 07`                                                                                                                   | Line number     | 2005                                       |
| `$08C1`     | `$10C2` | `83 08 11`                                                                                                                | DATA            | Ends at `$1108`                            |
| `$08C4`     | `$10C5` | `F5 04 4B 45 59 53`                                                                                                       | DATA item       | `"KEYS"`                                   |
| `$08CA`     | `$10CB` | `EB 01`                                                                                                                   | DATA item       | 1                                          |
| `$08CC`     | `$10CD` | `F5 10 53 61 6D 70 6C 65 64 20 6B 65 79 62 6F 61 72 64`                                                                   | DATA item       | `"Sampled keyboard"`                       |
| `$08DE`     | `$10DF` | `F5 26 41 20 73 6F 6E 67 27 73 20 73 61 6D 70 6C 65 73 20 70 6C 61 79 65 64 20 62 79 20 74 68 65 20 6B 65 79 73 20 6F 72` | DATA item       | `"A song's samples played by the keys or"` |
| `$0906`     | `$1107` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$0907`     | `$1108` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2006

| File offset | Address | Bytes                                                                                                                        | Field           | Value                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------- |
| `$0908`     | `$1109` | `82 11`                                                                                                                      | Next line       | `$1182`                                     |
| `$090A`     | `$110B` | `D6 07`                                                                                                                      | Line number     | 2006                                        |
| `$090C`     | `$110D` | `83 81 11`                                                                                                                   | DATA            | Ends at `$1181`                             |
| `$090F`     | `$1110` | `F5 26 74 68 65 20 6D 6F 75 73 65 3A 20 38 20 76 6F 69 63 65 73 2C 20 67 6C 6F 77 69 6E 67 20 6B 65 79 73 2C 20 74 68 65`    | DATA item       | `"the mouse: 8 voices, glowing keys, the"`  |
| `$0937`     | `$1138` | `F5 27 70 69 74 63 68 20 62 65 6E 74 20 62 79 20 3C 2D 20 2D 3E 2C 20 70 61 6E 6E 65 64 20 62 79 20 74 68 65 20 6B 65 79 2E` | DATA item       | `"pitch bent by <- ->, panned by the key."` |
| `$0960`     | `$1161` | `F5 1D 54 61 62 3A 20 61 6E 6F 74 68 65 72 20 73 6F 75 6E 64 20 20 45 73 63 20 71 75 69 74 73`                               | DATA item       | `"Tab: another sound  Esc quits"`           |
| `$097F`     | `$1180` | `00`                                                                                                                         | DATA terminator | `$00`                                       |
| `$0980`     | `$1181` | `00`                                                                                                                         | Line terminator | `$00`                                       |

### Line 2007

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$0981`     | `$1182` | `CF 11`                                                                                                                | Next line       | `$11CF`                                   |
| `$0983`     | `$1184` | `D7 07`                                                                                                                | Line number     | 2007                                      |
| `$0985`     | `$1186` | `83 CE 11`                                                                                                             | DATA            | Ends at `$11CE`                           |
| `$0988`     | `$1189` | `F5 08 42 52 45 41 4B 4F 55 54`                                                                                        | DATA item       | `"BREAKOUT"`                              |
| `$0992`     | `$1193` | `EB 00`                                                                                                                | DATA item       | 0                                         |
| `$0994`     | `$1195` | `F5 0F 53 74 65 72 65 6F 20 62 72 65 61 6B 6F 75 74`                                                                   | DATA item       | `"Stereo breakout"`                       |
| `$09A5`     | `$11A6` | `F5 25 42 72 69 63 6B 73 20 74 65 78 74 75 72 65 64 20 62 79 20 50 41 54 38 3B 20 74 68 65 20 68 69 74 73 20 61 72 65` | DATA item       | `"Bricks textured by PAT8; the hits are"` |
| `$09CC`     | `$11CD` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$09CD`     | `$11CE` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2008

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$09CE`     | `$11CF` | `4E 12`                                                                                                                   | Next line       | `$124E`                                    |
| `$09D0`     | `$11D1` | `D8 07`                                                                                                                   | Line number     | 2008                                       |
| `$09D2`     | `$11D3` | `83 4D 12`                                                                                                                | DATA            | Ends at `$124D`                            |
| `$09D5`     | `$11D6` | `F5 26 74 68 65 20 63 61 72 64 27 73 20 63 6F 6C 6C 69 73 69 6F 6E 20 6D 61 73 6B 73 2C 20 65 61 63 68 20 73 6F 75 6E 64` | DATA item       | `"the card's collision masks, each sound"` |
| `$09FD`     | `$11FE` | `F5 26 70 61 6E 6E 65 64 20 74 6F 20 74 68 65 20 62 61 6C 6C 2C 20 70 69 74 63 68 65 64 20 62 79 20 74 68 65 20 72 6F 77` | DATA item       | `"panned to the ball, pitched by the row"` |
| `$0A25`     | `$1226` | `F5 24 3C 2D 20 2D 3E 2F 6D 6F 75 73 65 20 20 53 70 61 63 65 20 73 65 72 76 65 73 20 20 45 73 63 20 71 75 69 74 73`       | DATA item       | `"<- ->/mouse  Space serves  Esc quits"`   |
| `$0A4B`     | `$124C` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$0A4C`     | `$124D` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2010

| File offset | Address | Bytes                                                                                                                        | Field           | Value                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------- |
| `$0A4D`     | `$124E` | `9C 12`                                                                                                                      | Next line       | `$129C`                                     |
| `$0A4F`     | `$1250` | `DA 07`                                                                                                                      | Line number     | 2010                                        |
| `$0A51`     | `$1252` | `83 9B 12`                                                                                                                   | DATA            | Ends at `$129B`                             |
| `$0A54`     | `$1255` | `F5 08 49 4E 56 41 44 45 52 53`                                                                                              | DATA item       | `"INVADERS"`                                |
| `$0A5E`     | `$125F` | `EB 00`                                                                                                                      | DATA item       | 0                                           |
| `$0A60`     | `$1261` | `F5 0E 53 70 61 63 65 20 69 6E 76 61 64 65 72 73`                                                                            | DATA item       | `"Space invaders"`                          |
| `$0A70`     | `$1271` | `F5 27 41 20 66 6F 72 6D 61 74 69 6F 6E 20 6F 66 20 32 34 20 61 6C 69 65 6E 73 20 6D 61 72 63 68 69 6E 67 20 64 6F 77 6E 2C` | DATA item       | `"A formation of 24 aliens marching down,"` |
| `$0A99`     | `$129A` | `00`                                                                                                                         | DATA terminator | `$00`                                       |
| `$0A9A`     | `$129B` | `00`                                                                                                                         | Line terminator | `$00`                                       |

### Line 2015

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$0A9B`     | `$129C` | `0A 13`                                                                                                                   | Next line       | `$130A`                                    |
| `$0A9D`     | `$129E` | `DF 07`                                                                                                                   | Line number     | 2015                                       |
| `$0A9F`     | `$12A0` | `83 09 13`                                                                                                                | DATA            | Ends at `$1309`                            |
| `$0AA2`     | `$12A3` | `F5 26 61 6C 6C 20 68 61 72 64 77 61 72 65 20 73 70 72 69 74 65 73 3B 20 74 68 65 20 68 69 74 73 20 61 72 65 20 74 68 65` | DATA item       | `"all hardware sprites; the hits are the"` |
| `$0ACA`     | `$12CB` | `F5 17 63 61 72 64 27 73 20 63 6F 6C 6C 69 73 69 6F 6E 20 6D 61 73 6B 73 2E`                                              | DATA item       | `"card's collision masks."`                |
| `$0AE3`     | `$12E4` | `F5 22 3C 2D 20 2D 3E 20 6D 6F 76 65 20 20 53 70 61 63 65 20 66 69 72 65 73 20 20 45 73 63 20 71 75 69 74 73`             | DATA item       | `"<- -> move  Space fires  Esc quits"`     |
| `$0B07`     | `$1308` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$0B08`     | `$1309` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2016

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$0B09`     | `$130A` | `4B 13`                                                                                                                   | Next line       | `$134B`                                    |
| `$0B0B`     | `$130C` | `E0 07`                                                                                                                   | Line number     | 2016                                       |
| `$0B0D`     | `$130E` | `83 4A 13`                                                                                                                | DATA            | Ends at `$134A`                            |
| `$0B10`     | `$1311` | `F5 05 50 41 49 4E 54`                                                                                                    | DATA item       | `"PAINT"`                                  |
| `$0B17`     | `$1318` | `EB 00`                                                                                                                   | DATA item       | 0                                          |
| `$0B19`     | `$131A` | `F5 05 50 61 69 6E 74`                                                                                                    | DATA item       | `"Paint"`                                  |
| `$0B20`     | `$1321` | `F5 26 41 20 70 61 69 6E 74 20 70 72 6F 67 72 61 6D 20 77 69 74 68 20 74 68 65 20 6D 6F 75 73 65 3A 20 50 41 54 38 27 73` | DATA item       | `"A paint program with the mouse: PAT8's"` |
| `$0B48`     | `$1349` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$0B49`     | `$134A` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2017

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$0B4A`     | `$134B` | `B8 13`                                                                                                                | Next line       | `$13B8`                                   |
| `$0B4C`     | `$134D` | `E1 07`                                                                                                                | Line number     | 2017                                      |
| `$0B4E`     | `$134F` | `83 B7 13`                                                                                                             | DATA            | Ends at `$13B7`                           |
| `$0B51`     | `$1352` | `F5 25 66 69 6C 6C 20 70 61 74 74 65 72 6E 73 2C 20 43 4F 50 59 20 58 4F 52 20 72 75 62 62 65 72 20 62 61 6E 64 73 2C` | DATA item       | `"fill patterns, COPY XOR rubber bands,"` |
| `$0B78`     | `$1379` | `F5 23 46 49 4C 4C 65 64 20 73 74 72 6F 6B 65 73 2E 20 31 2D 34 20 74 6F 6F 6C 73 20 20 43 20 63 6C 65 61 72 73`       | DATA item       | `"FILLed strokes. 1-4 tools  C clears"`   |
| `$0B9D`     | `$139E` | `F5 16 42 20 70 61 70 65 72 3D 70 65 6E 20 20 45 73 63 20 71 75 69 74 73`                                              | DATA item       | `"B paper=pen  Esc quits"`                |
| `$0BB5`     | `$13B6` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$0BB6`     | `$13B7` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2020

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$0BB7`     | `$13B8` | `03 14`                                                                                                                   | Next line       | `$1403`                                    |
| `$0BB9`     | `$13BA` | `E4 07`                                                                                                                   | Line number     | 2020                                       |
| `$0BBB`     | `$13BC` | `83 02 14`                                                                                                                | DATA            | Ends at `$1402`                            |
| `$0BBE`     | `$13BF` | `F5 0A 50 4C 41 54 46 4F 52 4D 45 52`                                                                                     | DATA item       | `"PLATFORMER"`                             |
| `$0BCA`     | `$13CB` | `EB 00`                                                                                                                   | DATA item       | 0                                          |
| `$0BCC`     | `$13CD` | `F5 0A 50 6C 61 74 66 6F 72 6D 65 72`                                                                                     | DATA item       | `"Platformer"`                             |
| `$0BD8`     | `$13D9` | `F5 26 41 20 6C 65 76 65 6C 20 38 20 73 63 72 65 65 6E 73 20 77 69 64 65 20 73 63 72 6F 6C 6C 65 64 20 62 79 20 74 68 65` | DATA item       | `"A level 8 screens wide scrolled by the"` |
| `$0C00`     | `$1401` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$0C01`     | `$1402` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2025

| File offset | Address | Bytes                                                                                                                        | Field           | Value                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------- |
| `$0C02`     | `$1403` | `6B 14`                                                                                                                      | Next line       | `$146B`                                     |
| `$0C04`     | `$1405` | `E9 07`                                                                                                                      | Line number     | 2025                                        |
| `$0C06`     | `$1407` | `83 6A 14`                                                                                                                   | DATA            | Ends at `$146A`                             |
| `$0C09`     | `$140A` | `F5 27 63 61 72 64 20 28 44 49 53 50 4C 41 59 29 3A 20 61 20 68 65 72 6F 2C 20 62 6C 6F 62 73 20 74 6F 20 73 74 6F 6D 70 2C` | DATA item       | `"card (DISPLAY): a hero, blobs to stomp,"` |
| `$0C32`     | `$1433` | `F5 11 3F 20 62 6C 6F 63 6B 73 20 74 6F 20 62 75 6D 70 2E`                                                                   | DATA item       | `"? blocks to bump."`                       |
| `$0C45`     | `$1446` | `F5 21 3C 2D 20 2D 3E 20 72 75 6E 20 20 53 70 61 63 65 20 6A 75 6D 70 73 20 20 45 73 63 20 71 75 69 74 73`                   | DATA item       | `"<- -> run  Space jumps  Esc quits"`       |
| `$0C68`     | `$1469` | `00`                                                                                                                         | DATA terminator | `$00`                                       |
| `$0C69`     | `$146A` | `00`                                                                                                                         | Line terminator | `$00`                                       |

### Line 2030

| File offset | Address | Bytes                                                                                                                        | Field           | Value                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------- |
| `$0C6A`     | `$146B` | `B5 14`                                                                                                                      | Next line       | `$14B5`                                     |
| `$0C6C`     | `$146D` | `EE 07`                                                                                                                      | Line number     | 2030                                        |
| `$0C6E`     | `$146F` | `83 B4 14`                                                                                                                   | DATA            | Ends at `$14B4`                             |
| `$0C71`     | `$1472` | `F5 04 57 41 4C 4B`                                                                                                          | DATA item       | `"WALK"`                                    |
| `$0C77`     | `$1478` | `EB 00`                                                                                                                      | DATA item       | 0                                           |
| `$0C79`     | `$147A` | `F5 0E 57 61 6C 6B 69 6E 67 20 73 70 72 69 74 65`                                                                            | DATA item       | `"Walking sprite"`                          |
| `$0C89`     | `$148A` | `F5 27 41 20 63 68 61 72 61 63 74 65 72 20 77 61 6C 6B 69 6E 67 3A 20 61 20 73 70 72 69 74 65 20 61 6E 69 6D 61 74 65 64 2C` | DATA item       | `"A character walking: a sprite animated,"` |
| `$0CB2`     | `$14B3` | `00`                                                                                                                         | DATA terminator | `$00`                                       |
| `$0CB3`     | `$14B4` | `00`                                                                                                                         | Line terminator | `$00`                                       |

### Line 2035

| File offset | Address | Bytes                                                                                                         | Field           | Value                                  |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------- | --------------- | -------------------------------------- |
| `$0CB4`     | `$14B5` | `19 15`                                                                                                       | Next line       | `$1519`                                |
| `$0CB6`     | `$14B7` | `F3 07`                                                                                                       | Line number     | 2035                                   |
| `$0CB8`     | `$14B9` | `83 18 15`                                                                                                    | DATA            | Ends at `$1518`                        |
| `$0CBB`     | `$14BC` | `F5 22 66 6C 69 70 70 65 64 2C 20 64 72 61 77 6E 20 62 65 68 69 6E 64 20 61 20 74 72 65 65 20 61 6E 64 20 61` | DATA item       | `"flipped, drawn behind a tree and a"` |
| `$0CDF`     | `$14E0` | `F5 13 72 6F 63 6B 20 6F 66 20 74 68 65 20 62 69 74 6D 61 70 2E`                                              | DATA item       | `"rock of the bitmap."`                |
| `$0CF4`     | `$14F5` | `F5 20 48 6F 6C 64 20 3C 2D 20 6F 72 20 2D 3E 20 74 6F 20 77 61 6C 6B 20 20 45 73 63 20 71 75 69 74 73`       | DATA item       | `"Hold <- or -> to walk  Esc quits"`   |
| `$0D16`     | `$1517` | `00`                                                                                                          | DATA terminator | `$00`                                  |
| `$0D17`     | `$1518` | `00`                                                                                                          | Line terminator | `$00`                                  |

### Line 2040

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$0D18`     | `$1519` | `68 15`                                                                                                          | Next line       | `$1568`                                 |
| `$0D1A`     | `$151B` | `F8 07`                                                                                                          | Line number     | 2040                                    |
| `$0D1C`     | `$151D` | `83 67 15`                                                                                                       | DATA            | Ends at `$1567`                         |
| `$0D1F`     | `$1520` | `F5 0A 43 4F 4C 4C 49 53 49 4F 4E 53`                                                                            | DATA item       | `"COLLISIONS"`                          |
| `$0D2B`     | `$152C` | `EB 00`                                                                                                          | DATA item       | 0                                       |
| `$0D2D`     | `$152E` | `F5 11 53 70 72 69 74 65 20 63 6F 6C 6C 69 73 69 6F 6E 73`                                                       | DATA item       | `"Sprite collisions"`                   |
| `$0D40`     | `$1541` | `F5 23 38 20 62 61 6C 6C 73 20 62 6F 75 6E 63 69 6E 67 20 61 63 72 6F 73 73 20 62 6C 6F 63 6B 73 3A 20 74 68 65` | DATA item       | `"8 balls bouncing across blocks: the"` |
| `$0D65`     | `$1566` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$0D66`     | `$1567` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2045

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$0D67`     | `$1568` | `C6 15`                                                                                                                   | Next line       | `$15C6`                                    |
| `$0D69`     | `$156A` | `FD 07`                                                                                                                   | Line number     | 2045                                       |
| `$0D6B`     | `$156C` | `83 C5 15`                                                                                                                | DATA            | Ends at `$15C5`                            |
| `$0D6E`     | `$156F` | `F5 26 70 61 6E 65 6C 20 6C 69 67 68 74 73 20 74 68 65 20 63 6F 6C 6C 69 73 69 6F 6E 20 62 69 74 73 2C 20 77 68 69 74 65` | DATA item       | `"panel lights the collision bits, white"` |
| `$0D96`     | `$1597` | `F5 1B 61 20 62 61 6C 6C 20 68 69 74 2C 20 72 65 64 20 74 68 65 20 62 69 74 6D 61 70 2E`                                  | DATA item       | `"a ball hit, red the bitmap."`            |
| `$0DB3`     | `$15B4` | `F5 0E 41 20 6B 65 79 20 73 74 6F 70 73 20 69 74`                                                                         | DATA item       | `"A key stops it"`                         |
| `$0DC3`     | `$15C4` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$0DC4`     | `$15C5` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2050

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$0DC5`     | `$15C6` | `0C 16`                                                                                                          | Next line       | `$160C`                                 |
| `$0DC7`     | `$15C8` | `02 08`                                                                                                          | Line number     | 2050                                    |
| `$0DC9`     | `$15CA` | `83 0B 16`                                                                                                       | DATA            | Ends at `$160B`                         |
| `$0DCC`     | `$15CD` | `F5 06 45 58 50 41 4E 44`                                                                                        | DATA item       | `"EXPAND"`                              |
| `$0DD4`     | `$15D5` | `EB 00`                                                                                                          | DATA item       | 0                                       |
| `$0DD6`     | `$15D7` | `F5 0C 31 62 70 70 20 74 6F 20 38 62 70 70`                                                                      | DATA item       | `"1bpp to 8bpp"`                        |
| `$0DE4`     | `$15E5` | `F5 23 45 58 50 41 4E 44 3A 20 61 20 31 62 70 70 20 66 72 61 6D 65 20 66 72 6F 6D 20 74 68 65 20 2F 2F 65 27 73` | DATA item       | `"EXPAND: a 1bpp frame from the //e's"` |
| `$0E09`     | `$160A` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$0E0A`     | `$160B` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2055

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$0E0B`     | `$160C` | `6E 16`                                                                                                                | Next line       | `$166E`                                   |
| `$0E0D`     | `$160E` | `07 08`                                                                                                                | Line number     | 2055                                      |
| `$0E0F`     | `$1610` | `83 6D 16`                                                                                                             | DATA            | Ends at `$166D`                           |
| `$0E12`     | `$1613` | `F5 25 6D 65 6D 6F 72 79 20 74 6F 20 38 62 70 70 20 69 6E 20 56 52 41 4D 2C 20 61 20 74 65 78 74 20 69 6E 20 74 68 65` | DATA item       | `"memory to 8bpp in VRAM, a text in the"` |
| `$0E39`     | `$163A` | `F5 1E 63 61 72 64 27 73 20 52 4F 4D 20 66 6F 6E 74 2C 20 69 6E 20 33 32 30 78 32 30 30 78 38 2E`                      | DATA item       | `"card's ROM font, in 320x200x8."`        |
| `$0E59`     | `$165A` | `F5 10 41 20 6B 65 79 20 63 6F 6D 65 73 20 62 61 63 6B`                                                                | DATA item       | `"A key comes back"`                      |
| `$0E6B`     | `$166C` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$0E6C`     | `$166D` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2080

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$0E6D`     | `$166E` | `B1 16`                                                                                                          | Next line       | `$16B1`                                 |
| `$0E6F`     | `$1670` | `20 08`                                                                                                          | Line number     | 2080                                    |
| `$0E71`     | `$1672` | `83 B0 16`                                                                                                       | DATA            | Ends at `$16B0`                         |
| `$0E74`     | `$1675` | `F5 05 46 4F 4E 54 53`                                                                                           | DATA item       | `"FONTS"`                               |
| `$0E7B`     | `$167C` | `EB 00`                                                                                                          | DATA item       | 0                                       |
| `$0E7D`     | `$167E` | `F5 0A 46 6F 75 72 20 66 6F 6E 74 73`                                                                            | DATA item       | `"Four fonts"`                          |
| `$0E89`     | `$168A` | `F5 23 46 6F 75 72 20 66 6F 6E 74 73 20 73 77 69 74 63 68 65 64 20 62 79 20 61 20 6B 65 79 3A 20 30 20 74 68 65` | DATA item       | `"Four fonts switched by a key: 0 the"` |
| `$0EAE`     | `$16AF` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$0EAF`     | `$16B0` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2085

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$0EB0`     | `$16B1` | `14 17`                                                                                                          | Next line       | `$1714`                                 |
| `$0EB2`     | `$16B3` | `25 08`                                                                                                          | Line number     | 2085                                    |
| `$0EB4`     | `$16B5` | `83 13 17`                                                                                                       | DATA            | Ends at `$1713`                         |
| `$0EB7`     | `$16B8` | `F5 23 52 4F 4D 27 73 2C 20 31 2D 33 20 42 6F 73 73 2C 20 50 69 78 65 6C 6F 6E 2C 20 74 68 65 20 64 65 62 75 67` | DATA item       | `"ROM's, 1-3 Boss, Pixelon, the debug"` |
| `$0EDC`     | `$16DD` | `F5 20 62 61 72 27 73 2E 20 45 73 63 20 71 75 69 74 73 20 28 74 68 65 20 66 6F 6E 74 20 6B 65 70 74 3B`          | DATA item       | `"bar's. Esc quits (the font kept;"`    |
| `$0EFE`     | `$16FF` | `F5 11 52 65 73 65 74 3A 20 74 68 65 20 52 4F 4D 27 73 29`                                                       | DATA item       | `"Reset: the ROM's)"`                   |
| `$0F11`     | `$1712` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$0F12`     | `$1713` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2090

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$0F13`     | `$1714` | `63 17`                                                                                                                | Next line       | `$1763`                                   |
| `$0F15`     | `$1716` | `2A 08`                                                                                                                | Line number     | 2090                                      |
| `$0F17`     | `$1718` | `83 62 17`                                                                                                             | DATA            | Ends at `$1762`                           |
| `$0F1A`     | `$171B` | `F5 0B 53 43 52 4F 4C 4C 2E 54 45 58 54`                                                                               | DATA item       | `"SCROLL.TEXT"`                           |
| `$0F27`     | `$1728` | `EB 00`                                                                                                                | DATA item       | 0                                         |
| `$0F29`     | `$172A` | `F5 0E 53 63 72 6F 6C 6C 69 6E 67 20 74 65 78 74`                                                                      | DATA item       | `"Scrolling text"`                        |
| `$0F39`     | `$173A` | `F5 25 54 68 65 20 74 65 78 74 20 73 63 72 65 65 6E 20 73 63 72 6F 6C 6C 65 64 20 62 79 20 74 68 65 20 63 61 72 64 2C` | DATA item       | `"The text screen scrolled by the card,"` |
| `$0F60`     | `$1761` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$0F61`     | `$1762` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2095

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$0F62`     | `$1763` | `B8 17`                                                                                                          | Next line       | `$17B8`                                 |
| `$0F64`     | `$1765` | `2F 08`                                                                                                          | Line number     | 2095                                    |
| `$0F66`     | `$1767` | `83 B7 17`                                                                                                       | DATA            | Ends at `$17B7`                         |
| `$0F69`     | `$176A` | `F5 23 61 20 64 6F 74 20 61 74 20 61 20 74 69 6D 65 2C 20 61 6E 79 20 77 61 79 2C 20 77 72 61 70 70 69 6E 67 2E` | DATA item       | `"a dot at a time, any way, wrapping."` |
| `$0F8E`     | `$178F` | `F5 00`                                                                                                          | DATA item       | `""`                                    |
| `$0F90`     | `$1791` | `F5 23 41 72 72 6F 77 73 20 70 75 73 68 20 20 53 70 61 63 65 20 73 74 6F 70 73 20 20 45 73 63 20 71 75 69 74 73` | DATA item       | `"Arrows push  Space stops  Esc quits"` |
| `$0FB5`     | `$17B6` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$0FB6`     | `$17B7` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2100

| File offset | Address | Bytes                                                                                                         | Field           | Value                                  |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------- | --------------- | -------------------------------------- |
| `$0FB7`     | `$17B8` | `02 18`                                                                                                       | Next line       | `$1802`                                |
| `$0FB9`     | `$17BA` | `34 08`                                                                                                       | Line number     | 2100                                   |
| `$0FBB`     | `$17BC` | `83 01 18`                                                                                                    | DATA            | Ends at `$1801`                        |
| `$0FBE`     | `$17BF` | `F5 0A 53 43 52 4F 4C 4C 2E 4C 4F 47`                                                                         | DATA item       | `"SCROLL.LOG"`                         |
| `$0FCA`     | `$17CB` | `EB 00`                                                                                                       | DATA item       | 0                                      |
| `$0FCC`     | `$17CD` | `F5 0D 53 63 72 6F 6C 6C 69 6E 67 20 6C 6F 67`                                                                | DATA item       | `"Scrolling log"`                      |
| `$0FDB`     | `$17DC` | `F5 22 41 20 6C 6F 67 20 77 69 6E 64 6F 77 20 73 63 72 6F 6C 6C 69 6E 67 20 75 70 20 61 73 20 6C 69 6E 65 73` | DATA item       | `"A log window scrolling up as lines"` |
| `$0FFF`     | `$1800` | `00`                                                                                                          | DATA terminator | `$00`                                  |
| `$1000`     | `$1801` | `00`                                                                                                          | Line terminator | `$00`                                  |

### Line 2105

| File offset | Address | Bytes                                                                                                                        | Field           | Value                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------- |
| `$1001`     | `$1802` | `57 18`                                                                                                                      | Next line       | `$1857`                                     |
| `$1003`     | `$1804` | `39 08`                                                                                                                      | Line number     | 2105                                        |
| `$1005`     | `$1806` | `83 56 18`                                                                                                                   | DATA            | Ends at `$1856`                             |
| `$1008`     | `$1809` | `F5 27 61 72 72 69 76 65 3A 20 61 20 72 69 6E 67 20 6F 66 20 56 52 41 4D 2C 20 6E 6F 74 68 69 6E 67 20 63 6F 70 69 65 64 2E` | DATA item       | `"arrive: a ring of VRAM, nothing copied."` |
| `$1031`     | `$1832` | `F5 00`                                                                                                                      | DATA item       | `""`                                        |
| `$1033`     | `$1834` | `F5 1F 53 70 61 63 65 3A 20 61 20 62 75 72 73 74 20 6F 66 20 32 30 20 20 45 73 63 20 71 75 69 74 73`                         | DATA item       | `"Space: a burst of 20  Esc quits"`         |
| `$1054`     | `$1855` | `00`                                                                                                                         | DATA terminator | `$00`                                       |
| `$1055`     | `$1856` | `00`                                                                                                                         | Line terminator | `$00`                                       |

### Line 2110

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$1056`     | `$1857` | `AF 18`                                                                                                                | Next line       | `$18AF`                                   |
| `$1058`     | `$1859` | `3E 08`                                                                                                                | Line number     | 2110                                      |
| `$105A`     | `$185B` | `83 AE 18`                                                                                                             | DATA            | Ends at `$18AE`                           |
| `$105D`     | `$185E` | `F5 0F 53 43 52 4F 4C 4C 2E 4C 4F 47 2E 54 45 58 54`                                                                   | DATA item       | `"SCROLL.LOG.TEXT"`                       |
| `$106E`     | `$186F` | `EB 00`                                                                                                                | DATA item       | 0                                         |
| `$1070`     | `$1871` | `F5 13 53 63 72 6F 6C 6C 69 6E 67 20 6C 6F 67 2C 20 74 65 78 74`                                                       | DATA item       | `"Scrolling log, text"`                   |
| `$1085`     | `$1886` | `F5 25 54 68 65 20 6C 6F 67 20 69 6E 20 74 68 65 20 2F 2F 65 27 73 20 74 65 78 74 2C 20 61 20 64 6F 74 20 61 74 20 61` | DATA item       | `"The log in the //e's text, a dot at a"` |
| `$10AC`     | `$18AD` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$10AD`     | `$18AE` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2115

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$10AE`     | `$18AF` | `23 19`                                                                                                                | Next line       | `$1923`                                   |
| `$10B0`     | `$18B1` | `43 08`                                                                                                                | Line number     | 2115                                      |
| `$10B2`     | `$18B3` | `83 22 19`                                                                                                             | DATA            | Ends at `$1922`                           |
| `$10B5`     | `$18B6` | `F5 25 74 69 6D 65 3A 20 74 68 65 20 72 6F 77 20 68 61 6C 66 20 69 6E 2C 20 68 61 6C 66 20 6F 75 74 20 64 72 61 77 6E` | DATA item       | `"time: the row half in, half out drawn"` |
| `$10DC`     | `$18DD` | `F5 21 69 6E 20 73 6F 66 74 20 63 68 61 72 61 63 74 65 72 73 20 6F 66 20 61 20 52 41 4D 20 66 6F 6E 74 2E`             | DATA item       | `"in soft characters of a RAM font."`     |
| `$10FF`     | `$1900` | `F5 1F 53 70 61 63 65 3A 20 61 20 62 75 72 73 74 20 6F 66 20 32 30 20 20 45 73 63 20 71 75 69 74 73`                   | DATA item       | `"Space: a burst of 20  Esc quits"`       |
| `$1120`     | `$1921` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$1121`     | `$1922` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2120

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$1122`     | `$1923` | `76 19`                                                                                                                | Next line       | `$1976`                                   |
| `$1124`     | `$1925` | `48 08`                                                                                                                | Line number     | 2120                                      |
| `$1126`     | `$1927` | `83 75 19`                                                                                                             | DATA            | Ends at `$1975`                           |
| `$1129`     | `$192A` | `F5 0A 43 4F 4C 4F 55 52 53 2E 34 30`                                                                                  | DATA item       | `"COLOURS.40"`                            |
| `$1135`     | `$1936` | `EB 01`                                                                                                                | DATA item       | 1                                         |
| `$1137`     | `$1938` | `F5 13 43 6F 6C 6F 75 72 73 2C 20 34 30 20 63 6F 6C 75 6D 6E 73`                                                       | DATA item       | `"Colours, 40 columns"`                   |
| `$114C`     | `$194D` | `F5 25 54 68 65 20 63 61 72 64 27 73 20 63 6F 6E 73 6F 6C 65 3A 20 74 68 65 20 2F 2F 65 27 73 20 74 65 78 74 20 69 6E` | DATA item       | `"The card's console: the //e's text in"` |
| `$1173`     | `$1974` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$1174`     | `$1975` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2125

| File offset | Address | Bytes                                                                                                               | Field           | Value                                    |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------- | --------------- | ---------------------------------------- |
| `$1175`     | `$1976` | `DA 19`                                                                                                             | Next line       | `$19DA`                                  |
| `$1177`     | `$1978` | `4D 08`                                                                                                             | Line number     | 2125                                     |
| `$1179`     | `$197A` | `83 D9 19`                                                                                                          | DATA            | Ends at `$19D9`                          |
| `$117C`     | `$197D` | `F5 24 31 36 20 63 6F 6C 6F 75 72 73 2C 20 61 20 70 65 6E 20 61 6E 64 20 61 20 62 61 63 6B 67 72 6F 75 6E 64 20 61` | DATA item       | `"16 colours, a pen and a background a"` |
| `$11A2`     | `$19A3` | `F5 1C 63 65 6C 6C 2E 20 49 74 20 65 6E 64 73 20 61 74 20 74 68 65 20 70 72 6F 6D 70 74 3A`                         | DATA item       | `"cell. It ends at the prompt:"`         |
| `$11C0`     | `$19C1` | `F5 15 52 55 4E 20 44 45 4D 4F 20 74 6F 20 63 6F 6D 65 20 62 61 63 6B`                                              | DATA item       | `"RUN DEMO to come back"`                |
| `$11D7`     | `$19D8` | `00`                                                                                                                | DATA terminator | `$00`                                    |
| `$11D8`     | `$19D9` | `00`                                                                                                                | Line terminator | `$00`                                    |

### Line 2130

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$11D9`     | `$19DA` | `2D 1A`                                                                                                                | Next line       | `$1A2D`                                   |
| `$11DB`     | `$19DC` | `52 08`                                                                                                                | Line number     | 2130                                      |
| `$11DD`     | `$19DE` | `83 2C 1A`                                                                                                             | DATA            | Ends at `$1A2C`                           |
| `$11E0`     | `$19E1` | `F5 0A 43 4F 4C 4F 55 52 53 2E 38 30`                                                                                  | DATA item       | `"COLOURS.80"`                            |
| `$11EC`     | `$19ED` | `EB 01`                                                                                                                | DATA item       | 1                                         |
| `$11EE`     | `$19EF` | `F5 13 43 6F 6C 6F 75 72 73 2C 20 38 30 20 63 6F 6C 75 6D 6E 73`                                                       | DATA item       | `"Colours, 80 columns"`                   |
| `$1203`     | `$1A04` | `F5 25 54 68 65 20 63 61 72 64 27 73 20 63 6F 6E 73 6F 6C 65 20 69 6E 20 38 30 20 63 6F 6C 75 6D 6E 73 3A 20 61 6C 6C` | DATA item       | `"The card's console in 80 columns: all"` |
| `$122A`     | `$1A2B` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$122B`     | `$1A2C` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2135

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$122C`     | `$1A2D` | `82 1A`                                                                                                                   | Next line       | `$1A82`                                    |
| `$122E`     | `$1A2F` | `57 08`                                                                                                                   | Line number     | 2135                                       |
| `$1230`     | `$1A31` | `83 81 1A`                                                                                                                | DATA            | Ends at `$1A81`                            |
| `$1233`     | `$1A34` | `F5 26 74 68 65 20 70 65 6E 20 2F 20 62 61 63 6B 67 72 6F 75 6E 64 20 70 61 69 72 73 2E 20 49 74 20 65 6E 64 73 20 61 74` | DATA item       | `"the pen / background pairs. It ends at"` |
| `$125B`     | `$1A5C` | `F5 0B 74 68 65 20 70 72 6F 6D 70 74 3A`                                                                                  | DATA item       | `"the prompt:"`                            |
| `$1268`     | `$1A69` | `F5 15 52 55 4E 20 44 45 4D 4F 20 74 6F 20 63 6F 6D 65 20 62 61 63 6B`                                                    | DATA item       | `"RUN DEMO to come back"`                  |
| `$127F`     | `$1A80` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$1280`     | `$1A81` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2140

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$1281`     | `$1A82` | `CC 1A`                                                                                                          | Next line       | `$1ACC`                                 |
| `$1283`     | `$1A84` | `5C 08`                                                                                                          | Line number     | 2140                                    |
| `$1285`     | `$1A86` | `83 CB 1A`                                                                                                       | DATA            | Ends at `$1ACB`                         |
| `$1288`     | `$1A89` | `F5 09 49 4D 55 2E 54 49 4D 45 52`                                                                               | DATA item       | `"IMU.TIMER"`                           |
| `$1293`     | `$1A94` | `EB 00`                                                                                                          | DATA item       | 0                                       |
| `$1295`     | `$1A96` | `F5 0D 56 65 63 74 6F 72 65 64 20 49 52 51 73`                                                                   | DATA item       | `"Vectored IRQs"`                       |
| `$12A4`     | `$1AA5` | `F5 23 54 68 65 20 49 4D 55 27 73 20 74 69 6D 65 72 20 74 69 63 6B 73 20 65 76 65 72 79 20 73 65 63 6F 6E 64 3B` | DATA item       | `"The IMU's timer ticks every second;"` |
| `$12C9`     | `$1ACA` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$12CA`     | `$1ACB` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2145

| File offset | Address | Bytes                                                                                                         | Field           | Value                                  |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------- | --------------- | -------------------------------------- |
| `$12CB`     | `$1ACC` | `2A 1B`                                                                                                       | Next line       | `$1B2A`                                |
| `$12CD`     | `$1ACE` | `61 08`                                                                                                       | Line number     | 2145                                   |
| `$12CF`     | `$1AD0` | `83 29 1B`                                                                                                    | DATA            | Ends at `$1B29`                        |
| `$12D2`     | `$1AD3` | `F5 22 69 74 73 20 68 61 6E 64 6C 65 72 20 63 6F 75 6E 74 73 20 74 68 65 6D 20 61 74 20 74 68 65 20 74 6F 70` | DATA item       | `"its handler counts them at the top"` |
| `$12F6`     | `$1AF7` | `F5 1F 72 69 67 68 74 20 6F 66 20 74 68 65 20 73 63 72 65 65 6E 2C 20 6F 6E 20 61 6E 64 20 6F 6E 2E`          | DATA item       | `"right of the screen, on and on."`    |
| `$1317`     | `$1B18` | `F5 0E 52 65 73 65 74 20 73 74 6F 70 73 20 69 74`                                                             | DATA item       | `"Reset stops it"`                     |
| `$1327`     | `$1B28` | `00`                                                                                                          | DATA terminator | `$00`                                  |
| `$1328`     | `$1B29` | `00`                                                                                                          | Line terminator | `$00`                                  |

### Line 2150

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$1329`     | `$1B2A` | `70 1B`                                                                                                          | Next line       | `$1B70`                                 |
| `$132B`     | `$1B2C` | `66 08`                                                                                                          | Line number     | 2150                                    |
| `$132D`     | `$1B2E` | `83 6F 1B`                                                                                                       | DATA            | Ends at `$1B6F`                         |
| `$1330`     | `$1B31` | `F5 08 50 4C 41 59 2E 4D 4F 44`                                                                                  | DATA item       | `"PLAY.MOD"`                            |
| `$133A`     | `$1B3B` | `EB 02`                                                                                                          | DATA item       | 2                                       |
| `$133C`     | `$1B3D` | `F5 0A 4D 4F 44 20 70 6C 61 79 65 72`                                                                            | DATA item       | `"MOD player"`                          |
| `$1348`     | `$1B49` | `F5 23 54 68 65 20 73 6F 75 6E 64 20 63 61 72 64 27 73 20 4D 4F 44 20 70 6C 61 79 65 72 20 61 6E 64 20 69 74 73` | DATA item       | `"The sound card's MOD player and its"` |
| `$136D`     | `$1B6E` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$136E`     | `$1B6F` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2155

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$136F`     | `$1B70` | `00 00`                                                                                                                   | Next line       | `$0000` (last line)                        |
| `$1371`     | `$1B72` | `6B 08`                                                                                                                   | Line number     | 2155                                       |
| `$1373`     | `$1B74` | `83 D9 1B`                                                                                                                | DATA            | Ends at `$1BD9`                            |
| `$1376`     | `$1B77` | `F5 26 74 72 61 63 6B 65 72 20 76 69 65 77 3A 20 6F 70 65 6E 20 61 20 73 6F 6E 67 20 6F 66 20 74 68 65 20 53 4F 4E 47 53` | DATA item       | `"tracker view: open a song of the SONGS"` |
| `$139E`     | `$1B9F` | `F5 20 66 6F 6C 64 65 72 2E 20 49 74 20 65 6E 64 73 20 69 6E 20 69 74 73 20 6F 77 6E 20 6D 65 6E 75 3A`                   | DATA item       | `"folder. It ends in its own menu:"`       |
| `$13C0`     | `$1BC1` | `F5 15 52 55 4E 20 44 45 4D 4F 20 74 6F 20 63 6F 6D 65 20 62 61 63 6B`                                                    | DATA item       | `"RUN DEMO to come back"`                  |
| `$13D7`     | `$1BD8` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$13D8`     | `$1BD9` | `00`                                                                                                                      | Line terminator | `$00`                                      |
