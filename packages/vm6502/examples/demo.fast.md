# Applesoft2 fast-form program

Load address `$0801` · 4917 bytes · 87 lines · 36 DATA statements

## Header

| File offset | Address | Bytes   | Field                      | Value     |
| ----------- | ------- | ------- | -------------------------- | --------- |
| `$0000`     | `$0801` | `A2 05` | Magic / version            | `$A2` / 5 |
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
| `$000F`     | `$0810` | `36 1B` | Program end (exclusive)    | `$1B36`   |

## Variable declarations

| File offset | Address | Bytes         | Field      | Value          |
| ----------- | ------- | ------------- | ---------- | -------------- |
| `$0011`     | `$0812` | `00 42 00 00` | REAL       | `B`, slot 0    |
| `$0015`     | `$0816` | `01 53 00 00` | INT        | `S%`, slot 0   |
| `$0019`     | `$081A` | `01 49 00 01` | INT        | `I%`, slot 1   |
| `$001D`     | `$081E` | `01 4E 00 02` | INT        | `N%`, slot 2   |
| `$0021`     | `$0822` | `01 4B 00 03` | INT        | `K%`, slot 3   |
| `$0025`     | `$0826` | `01 53 4C 04` | INT        | `SL%`, slot 4  |
| `$0029`     | `$082A` | `01 4F 00 05` | INT        | `O%`, slot 5   |
| `$002D`     | `$082E` | `01 4A 00 06` | INT        | `J%`, slot 6   |
| `$0031`     | `$0832` | `01 45 00 07` | INT        | `E%`, slot 7   |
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
| `$006A`     | `$086B` | `C4 0E D1 07` | DATA pointer | `$0EC4` (file offset `$06C3`), line 2001, token at `$0EC1` |
| `$006E`     | `$086F` | `0E 0F D2 07` | DATA pointer | `$0F0E` (file offset `$070D`), line 2002, token at `$0F0B` |
| `$0072`     | `$0873` | `6F 0F D3 07` | DATA pointer | `$0F6F` (file offset `$076E`), line 2003, token at `$0F6C` |
| `$0076`     | `$0877` | `BA 0F D4 07` | DATA pointer | `$0FBA` (file offset `$07B9`), line 2004, token at `$0FB7` |
| `$007A`     | `$087B` | `21 10 D5 07` | DATA pointer | `$1021` (file offset `$0820`), line 2005, token at `$101E` |
| `$007E`     | `$087F` | `6C 10 D6 07` | DATA pointer | `$106C` (file offset `$086B`), line 2006, token at `$1069` |
| `$0082`     | `$0883` | `E5 10 D7 07` | DATA pointer | `$10E5` (file offset `$08E4`), line 2007, token at `$10E2` |
| `$0086`     | `$0887` | `32 11 D8 07` | DATA pointer | `$1132` (file offset `$0931`), line 2008, token at `$112F` |
| `$008A`     | `$088B` | `B1 11 DA 07` | DATA pointer | `$11B1` (file offset `$09B0`), line 2010, token at `$11AE` |
| `$008E`     | `$088F` | `FF 11 DF 07` | DATA pointer | `$11FF` (file offset `$09FE`), line 2015, token at `$11FC` |
| `$0092`     | `$0893` | `6D 12 E0 07` | DATA pointer | `$126D` (file offset `$0A6C`), line 2016, token at `$126A` |
| `$0096`     | `$0897` | `AE 12 E1 07` | DATA pointer | `$12AE` (file offset `$0AAD`), line 2017, token at `$12AB` |
| `$009A`     | `$089B` | `1B 13 E4 07` | DATA pointer | `$131B` (file offset `$0B1A`), line 2020, token at `$1318` |
| `$009E`     | `$089F` | `66 13 E9 07` | DATA pointer | `$1366` (file offset `$0B65`), line 2025, token at `$1363` |
| `$00A2`     | `$08A3` | `CE 13 EE 07` | DATA pointer | `$13CE` (file offset `$0BCD`), line 2030, token at `$13CB` |
| `$00A6`     | `$08A7` | `18 14 F3 07` | DATA pointer | `$1418` (file offset `$0C17`), line 2035, token at `$1415` |
| `$00AA`     | `$08AB` | `7C 14 F8 07` | DATA pointer | `$147C` (file offset `$0C7B`), line 2040, token at `$1479` |
| `$00AE`     | `$08AF` | `CB 14 FD 07` | DATA pointer | `$14CB` (file offset `$0CCA`), line 2045, token at `$14C8` |
| `$00B2`     | `$08B3` | `29 15 02 08` | DATA pointer | `$1529` (file offset `$0D28`), line 2050, token at `$1526` |
| `$00B6`     | `$08B7` | `6F 15 07 08` | DATA pointer | `$156F` (file offset `$0D6E`), line 2055, token at `$156C` |
| `$00BA`     | `$08BB` | `D1 15 20 08` | DATA pointer | `$15D1` (file offset `$0DD0`), line 2080, token at `$15CE` |
| `$00BE`     | `$08BF` | `14 16 25 08` | DATA pointer | `$1614` (file offset `$0E13`), line 2085, token at `$1611` |
| `$00C2`     | `$08C3` | `77 16 2A 08` | DATA pointer | `$1677` (file offset `$0E76`), line 2090, token at `$1674` |
| `$00C6`     | `$08C7` | `C6 16 2F 08` | DATA pointer | `$16C6` (file offset `$0EC5`), line 2095, token at `$16C3` |
| `$00CA`     | `$08CB` | `1B 17 34 08` | DATA pointer | `$171B` (file offset `$0F1A`), line 2100, token at `$1718` |
| `$00CE`     | `$08CF` | `65 17 39 08` | DATA pointer | `$1765` (file offset `$0F64`), line 2105, token at `$1762` |
| `$00D2`     | `$08D3` | `BA 17 3E 08` | DATA pointer | `$17BA` (file offset `$0FB9`), line 2110, token at `$17B7` |
| `$00D6`     | `$08D7` | `12 18 43 08` | DATA pointer | `$1812` (file offset `$1011`), line 2115, token at `$180F` |
| `$00DA`     | `$08DB` | `86 18 48 08` | DATA pointer | `$1886` (file offset `$1085`), line 2120, token at `$1883` |
| `$00DE`     | `$08DF` | `D9 18 4D 08` | DATA pointer | `$18D9` (file offset `$10D8`), line 2125, token at `$18D6` |
| `$00E2`     | `$08E3` | `3D 19 52 08` | DATA pointer | `$193D` (file offset `$113C`), line 2130, token at `$193A` |
| `$00E6`     | `$08E7` | `90 19 57 08` | DATA pointer | `$1990` (file offset `$118F`), line 2135, token at `$198D` |
| `$00EA`     | `$08EB` | `E5 19 5C 08` | DATA pointer | `$19E5` (file offset `$11E4`), line 2140, token at `$19E2` |
| `$00EE`     | `$08EF` | `2F 1A 61 08` | DATA pointer | `$1A2F` (file offset `$122E`), line 2145, token at `$1A2C` |
| `$00F2`     | `$08F3` | `8D 1A 66 08` | DATA pointer | `$1A8D` (file offset `$128C`), line 2150, token at `$1A8A` |
| `$00F6`     | `$08F7` | `D3 1A 6B 08` | DATA pointer | `$1AD3` (file offset `$12D2`), line 2155, token at `$1AD0` |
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
| `$0128`     | `$0929` | `EC 00 2C` | 16-bit integer  | 11264    |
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
| `$0135`     | `$0936` | `F0 03` | Variable reference  | STR slot 3 (`K$`)   |
| `$0137`     | `$0938` | `C5`    | Keyword             | `=`                 |
| `$0138`     | `$0939` | `F5 00` | String literal      | 0 bytes, `""`       |
| `$013A`     | `$093B` | `3A`    | Statement separator | `:`                 |
| `$013B`     | `$093C` | `EF 03` | Variable reference  | INT slot 3 (`K%`)   |
| `$013D`     | `$093E` | `C5`    | Keyword             | `=`                 |
| `$013E`     | `$093F` | `F7 00` | 8-bit integer       | 0                   |
| `$0140`     | `$0941` | `3A`    | Statement separator | `:`                 |
| `$0141`     | `$0942` | `EF 05` | Variable reference  | INT slot 5 (`O%`)   |
| `$0143`     | `$0944` | `C5`    | Keyword             | `=`                 |
| `$0144`     | `$0945` | `F7 00` | 8-bit integer       | 0                   |
| `$0146`     | `$0947` | `3A`    | Statement separator | `:`                 |
| `$0147`     | `$0948` | `EF 00` | Variable reference  | INT slot 0 (`S%`)   |
| `$0149`     | `$094A` | `C5`    | Keyword             | `=`                 |
| `$014A`     | `$094B` | `F7 00` | 8-bit integer       | 0                   |
| `$014C`     | `$094D` | `3A`    | Statement separator | `:`                 |
| `$014D`     | `$094E` | `EF 01` | Variable reference  | INT slot 1 (`I%`)   |
| `$014F`     | `$0950` | `C5`    | Keyword             | `=`                 |
| `$0150`     | `$0951` | `F7 00` | 8-bit integer       | 0                   |
| `$0152`     | `$0953` | `3A`    | Statement separator | `:`                 |
| `$0153`     | `$0954` | `EF 0A` | Variable reference  | INT slot 10 (`TB%`) |
| `$0155`     | `$0956` | `C5`    | Keyword             | `=`                 |
| `$0156`     | `$0957` | `F7 2F` | 8-bit integer       | 47                  |
| `$0158`     | `$0959` | `3A`    | Statement separator | `:`                 |
| `$0159`     | `$095A` | `EF 0B` | Variable reference  | INT slot 11 (`KB%`) |
| `$015B`     | `$095C` | `C5`    | Keyword             | `=`                 |
| `$015C`     | `$095D` | `F7 2D` | 8-bit integer       | 45                  |
| `$015E`     | `$095F` | `00`    | Line terminator     | `$00`               |

### Line 45

| File offset | Address | Bytes   | Field               | Value                   |
| ----------- | ------- | ------- | ------------------- | ----------------------- |
| `$015F`     | `$0960` | `93 09` | Next line           | `$0993`                 |
| `$0161`     | `$0962` | `2D 00` | Line number         | 45                      |
| `$0163`     | `$0964` | `F0 00` | Variable reference  | STR slot 0 (`D$`)       |
| `$0165`     | `$0966` | `C5`    | Keyword             | `=`                     |
| `$0166`     | `$0967` | `DB`    | Keyword             | `CHR$`                  |
| `$0167`     | `$0968` | `28`    | Character           | `"("`                   |
| `$0168`     | `$0969` | `F7 04` | 8-bit integer       | 4                       |
| `$016A`     | `$096B` | `29`    | Character           | `")"`                   |
| `$016B`     | `$096C` | `3A`    | Statement separator | `:`                     |
| `$016C`     | `$096D` | `EF 02` | Variable reference  | INT slot 2 (`N%`)       |
| `$016E`     | `$096F` | `C5`    | Keyword             | `=`                     |
| `$016F`     | `$0970` | `F7 12` | 8-bit integer       | 18                      |
| `$0171`     | `$0972` | `3A`    | Statement separator | `:`                     |
| `$0172`     | `$0973` | `85`    | Keyword             | `DIM`                   |
| `$0173`     | `$0974` | `F3 00` | Variable reference  | STR array slot 0 (`F$`) |
| `$0175`     | `$0976` | `28`    | Character           | `"("`                   |
| `$0176`     | `$0977` | `EF 02` | Variable reference  | INT slot 2 (`N%`)       |
| `$0178`     | `$0979` | `29`    | Character           | `")"`                   |
| `$0179`     | `$097A` | `2C`    | Character           | `","`                   |
| `$017A`     | `$097B` | `F2 00` | Variable reference  | INT array slot 0 (`K%`) |
| `$017C`     | `$097D` | `28`    | Character           | `"("`                   |
| `$017D`     | `$097E` | `EF 02` | Variable reference  | INT slot 2 (`N%`)       |
| `$017F`     | `$0980` | `29`    | Character           | `")"`                   |
| `$0180`     | `$0981` | `2C`    | Character           | `","`                   |
| `$0181`     | `$0982` | `F3 01` | Variable reference  | STR array slot 1 (`T$`) |
| `$0183`     | `$0984` | `28`    | Character           | `"("`                   |
| `$0184`     | `$0985` | `EF 02` | Variable reference  | INT slot 2 (`N%`)       |
| `$0186`     | `$0987` | `29`    | Character           | `")"`                   |
| `$0187`     | `$0988` | `2C`    | Character           | `","`                   |
| `$0188`     | `$0989` | `F3 02` | Variable reference  | STR array slot 2 (`L$`) |
| `$018A`     | `$098B` | `28`    | Character           | `"("`                   |
| `$018B`     | `$098C` | `EF 02` | Variable reference  | INT slot 2 (`N%`)       |
| `$018D`     | `$098E` | `2C`    | Character           | `","`                   |
| `$018E`     | `$098F` | `F7 04` | 8-bit integer       | 4                       |
| `$0190`     | `$0991` | `29`    | Character           | `")"`                   |
| `$0191`     | `$0992` | `00`    | Line terminator     | `$00`                   |

### Line 50

| File offset | Address | Bytes   | Field               | Value                   |
| ----------- | ------- | ------- | ------------------- | ----------------------- |
| `$0192`     | `$0993` | `D3 09` | Next line           | `$09D3`                 |
| `$0194`     | `$0995` | `32 00` | Line number         | 50                      |
| `$0196`     | `$0997` | `81`    | Keyword             | `FOR`                   |
| `$0197`     | `$0998` | `EF 01` | Variable reference  | INT slot 1 (`I%`)       |
| `$0199`     | `$099A` | `C5`    | Keyword             | `=`                     |
| `$019A`     | `$099B` | `F7 01` | 8-bit integer       | 1                       |
| `$019C`     | `$099D` | `B6`    | Keyword             | `TO`                    |
| `$019D`     | `$099E` | `EF 02` | Variable reference  | INT slot 2 (`N%`)       |
| `$019F`     | `$09A0` | `3A`    | Statement separator | `:`                     |
| `$01A0`     | `$09A1` | `86`    | Keyword             | `READ`                  |
| `$01A1`     | `$09A2` | `F3 00` | Variable reference  | STR array slot 0 (`F$`) |
| `$01A3`     | `$09A4` | `28`    | Character           | `"("`                   |
| `$01A4`     | `$09A5` | `EF 01` | Variable reference  | INT slot 1 (`I%`)       |
| `$01A6`     | `$09A7` | `29`    | Character           | `")"`                   |
| `$01A7`     | `$09A8` | `2C`    | Character           | `","`                   |
| `$01A8`     | `$09A9` | `F2 00` | Variable reference  | INT array slot 0 (`K%`) |
| `$01AA`     | `$09AB` | `28`    | Character           | `"("`                   |
| `$01AB`     | `$09AC` | `EF 01` | Variable reference  | INT slot 1 (`I%`)       |
| `$01AD`     | `$09AE` | `29`    | Character           | `")"`                   |
| `$01AE`     | `$09AF` | `2C`    | Character           | `","`                   |
| `$01AF`     | `$09B0` | `F3 01` | Variable reference  | STR array slot 1 (`T$`) |
| `$01B1`     | `$09B2` | `28`    | Character           | `"("`                   |
| `$01B2`     | `$09B3` | `EF 01` | Variable reference  | INT slot 1 (`I%`)       |
| `$01B4`     | `$09B5` | `29`    | Character           | `")"`                   |
| `$01B5`     | `$09B6` | `3A`    | Statement separator | `:`                     |
| `$01B6`     | `$09B7` | `81`    | Keyword             | `FOR`                   |
| `$01B7`     | `$09B8` | `EF 06` | Variable reference  | INT slot 6 (`J%`)       |
| `$01B9`     | `$09BA` | `C5`    | Keyword             | `=`                     |
| `$01BA`     | `$09BB` | `F7 01` | 8-bit integer       | 1                       |
| `$01BC`     | `$09BD` | `B6`    | Keyword             | `TO`                    |
| `$01BD`     | `$09BE` | `F7 04` | 8-bit integer       | 4                       |
| `$01BF`     | `$09C0` | `3A`    | Statement separator | `:`                     |
| `$01C0`     | `$09C1` | `86`    | Keyword             | `READ`                  |
| `$01C1`     | `$09C2` | `F3 02` | Variable reference  | STR array slot 2 (`L$`) |
| `$01C3`     | `$09C4` | `28`    | Character           | `"("`                   |
| `$01C4`     | `$09C5` | `EF 01` | Variable reference  | INT slot 1 (`I%`)       |
| `$01C6`     | `$09C7` | `2C`    | Character           | `","`                   |
| `$01C7`     | `$09C8` | `EF 06` | Variable reference  | INT slot 6 (`J%`)       |
| `$01C9`     | `$09CA` | `29`    | Character           | `")"`                   |
| `$01CA`     | `$09CB` | `3A`    | Statement separator | `:`                     |
| `$01CB`     | `$09CC` | `82`    | Keyword             | `NEXT`                  |
| `$01CC`     | `$09CD` | `EF 06` | Variable reference  | INT slot 6 (`J%`)       |
| `$01CE`     | `$09CF` | `2C`    | Character           | `","`                   |
| `$01CF`     | `$09D0` | `EF 01` | Variable reference  | INT slot 1 (`I%`)       |
| `$01D1`     | `$09D2` | `00`    | Line terminator     | `$00`                   |

### Line 60

| File offset | Address | Bytes      | Field           | Value   |
| ----------- | ------- | ---------- | --------------- | ------- |
| `$01D2`     | `$09D3` | `E9 09`    | Next line       | `$09E9` |
| `$01D4`     | `$09D5` | `3C 00`    | Line number     | 60      |
| `$01D6`     | `$09D7` | `A5`       | Keyword         | `IF`    |
| `$01D7`     | `$09D8` | `D6`       | Keyword         | `PEEK`  |
| `$01D8`     | `$09D9` | `28`       | Character       | `"("`   |
| `$01D9`     | `$09DA` | `EC 1F C0` | 16-bit integer  | 49183   |
| `$01DC`     | `$09DD` | `29`       | Character       | `")"`   |
| `$01DD`     | `$09DE` | `C4`       | Keyword         | `>`     |
| `$01DE`     | `$09DF` | `F7 7F`    | 8-bit integer   | 127     |
| `$01E0`     | `$09E1` | `B9`       | Keyword         | `THEN`  |
| `$01E1`     | `$09E2` | `B0`       | Keyword         | `PRINT` |
| `$01E2`     | `$09E3` | `DB`       | Keyword         | `CHR$`  |
| `$01E3`     | `$09E4` | `28`       | Character       | `"("`   |
| `$01E4`     | `$09E5` | `F7 15`    | 8-bit integer   | 21      |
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
| `$01F2`     | `$09F3` | `F0 00`                                              | Variable reference  | STR slot 0 (`D$`)             |
| `$01F4`     | `$09F5` | `F5 06 50 52 45 46 49 58`                            | String literal      | 6 bytes, `"PREFIX"`           |
| `$01FC`     | `$09FD` | `3A`                                                 | Statement separator | `:`                           |
| `$01FD`     | `$09FE` | `84`                                                 | Keyword             | `INPUT`                       |
| `$01FE`     | `$09FF` | `F0 01`                                              | Variable reference  | STR slot 1 (`P$`)             |
| `$0200`     | `$0A01` | `3A`                                                 | Statement separator | `:`                           |
| `$0201`     | `$0A02` | `A5`                                                 | Keyword             | `IF`                          |
| `$0202`     | `$0A03` | `DE`                                                 | Keyword             | `RIGHT$`                      |
| `$0203`     | `$0A04` | `28`                                                 | Character           | `"("`                         |
| `$0204`     | `$0A05` | `F0 01`                                              | Variable reference  | STR slot 1 (`P$`)             |
| `$0206`     | `$0A07` | `2C`                                                 | Character           | `","`                         |
| `$0207`     | `$0A08` | `F7 09`                                              | 8-bit integer       | 9                             |
| `$0209`     | `$0A0A` | `29`                                                 | Character           | `")"`                         |
| `$020A`     | `$0A0B` | `C6`                                                 | Keyword             | `<`                           |
| `$020B`     | `$0A0C` | `C4`                                                 | Keyword             | `>`                           |
| `$020C`     | `$0A0D` | `F5 09 45 58 41 4D 50 4C 45 53 2F`                   | String literal      | 9 bytes, `"EXAMPLES/"`        |
| `$0217`     | `$0A18` | `B9`                                                 | Keyword             | `THEN`                        |
| `$0218`     | `$0A19` | `B0`                                                 | Keyword             | `PRINT`                       |
| `$0219`     | `$0A1A` | `F0 00`                                              | Variable reference  | STR slot 0 (`D$`)             |
| `$021B`     | `$0A1C` | `F5 0F 50 52 45 46 49 58 20 45 58 41 4D 50 4C 45 53` | String literal      | 15 bytes, `"PREFIX EXAMPLES"` |
| `$022C`     | `$0A2D` | `3A`                                                 | Statement separator | `:`                           |
| `$022D`     | `$0A2E` | `B0`                                                 | Keyword             | `PRINT`                       |
| `$022E`     | `$0A2F` | `F0 00`                                              | Variable reference  | STR slot 0 (`D$`)             |
| `$0230`     | `$0A31` | `F5 06 50 52 45 46 49 58`                            | String literal      | 6 bytes, `"PREFIX"`           |
| `$0238`     | `$0A39` | `3A`                                                 | Statement separator | `:`                           |
| `$0239`     | `$0A3A` | `84`                                                 | Keyword             | `INPUT`                       |
| `$023A`     | `$0A3B` | `F0 01`                                              | Variable reference  | STR slot 1 (`P$`)             |
| `$023C`     | `$0A3D` | `00`                                                 | Line terminator     | `$00`                         |

### Line 90

| File offset | Address | Bytes      | Field               | Value             |
| ----------- | ------- | ---------- | ------------------- | ----------------- |
| `$023D`     | `$0A3E` | `7A 0A`    | Next line           | `$0A7A`           |
| `$023F`     | `$0A40` | `5A 00`    | Line number         | 90                |
| `$0241`     | `$0A42` | `F0 02`    | Variable reference  | STR slot 2 (`V$`) |
| `$0243`     | `$0A44` | `C5`       | Keyword             | `=`               |
| `$0244`     | `$0A45` | `F5 01 2F` | String literal      | 1 bytes, `"/"`    |
| `$0247`     | `$0A48` | `3A`       | Statement separator | `:`               |
| `$0248`     | `$0A49` | `81`       | Keyword             | `FOR`             |
| `$0249`     | `$0A4A` | `EF 01`    | Variable reference  | INT slot 1 (`I%`) |
| `$024B`     | `$0A4C` | `C5`       | Keyword             | `=`               |
| `$024C`     | `$0A4D` | `F7 02`    | 8-bit integer       | 2                 |
| `$024E`     | `$0A4F` | `B6`       | Keyword             | `TO`              |
| `$024F`     | `$0A50` | `D7`       | Keyword             | `LEN`             |
| `$0250`     | `$0A51` | `28`       | Character           | `"("`             |
| `$0251`     | `$0A52` | `F0 01`    | Variable reference  | STR slot 1 (`P$`) |
| `$0253`     | `$0A54` | `29`       | Character           | `")"`             |
| `$0254`     | `$0A55` | `3A`       | Statement separator | `:`               |
| `$0255`     | `$0A56` | `A5`       | Keyword             | `IF`              |
| `$0256`     | `$0A57` | `DF`       | Keyword             | `MID$`            |
| `$0257`     | `$0A58` | `28`       | Character           | `"("`             |
| `$0258`     | `$0A59` | `F0 01`    | Variable reference  | STR slot 1 (`P$`) |
| `$025A`     | `$0A5B` | `2C`       | Character           | `","`             |
| `$025B`     | `$0A5C` | `EF 01`    | Variable reference  | INT slot 1 (`I%`) |
| `$025D`     | `$0A5E` | `2C`       | Character           | `","`             |
| `$025E`     | `$0A5F` | `F7 01`    | 8-bit integer       | 1                 |
| `$0260`     | `$0A61` | `29`       | Character           | `")"`             |
| `$0261`     | `$0A62` | `C5`       | Keyword             | `=`               |
| `$0262`     | `$0A63` | `F5 01 2F` | String literal      | 1 bytes, `"/"`    |
| `$0265`     | `$0A66` | `C2`       | Keyword             | `AND`             |
| `$0266`     | `$0A67` | `F0 02`    | Variable reference  | STR slot 2 (`V$`) |
| `$0268`     | `$0A69` | `C5`       | Keyword             | `=`               |
| `$0269`     | `$0A6A` | `F5 01 2F` | String literal      | 1 bytes, `"/"`    |
| `$026C`     | `$0A6D` | `B9`       | Keyword             | `THEN`            |
| `$026D`     | `$0A6E` | `F0 02`    | Variable reference  | STR slot 2 (`V$`) |
| `$026F`     | `$0A70` | `C5`       | Keyword             | `=`               |
| `$0270`     | `$0A71` | `DD`       | Keyword             | `LEFT$`           |
| `$0271`     | `$0A72` | `28`       | Character           | `"("`             |
| `$0272`     | `$0A73` | `F0 01`    | Variable reference  | STR slot 1 (`P$`) |
| `$0274`     | `$0A75` | `2C`       | Character           | `","`             |
| `$0275`     | `$0A76` | `EF 01`    | Variable reference  | INT slot 1 (`I%`) |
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
| `$0284`     | `$0A85` | `C7 0D E8 03` | Line target         | Line 1000 → `$0DC7` |
| `$0288`     | `$0A89` | `3A`          | Statement separator | `:`                 |
| `$0289`     | `$0A8A` | `A8`          | Keyword             | `GOSUB`             |
| `$028A`     | `$0A8B` | `29 0E 4C 04` | Line target         | Line 1100 → `$0E29` |
| `$028E`     | `$0A8F` | `3A`          | Statement separator | `:`                 |
| `$028F`     | `$0A90` | `EF 00`       | Variable reference  | INT slot 0 (`S%`)   |
| `$0291`     | `$0A92` | `C5`          | Keyword             | `=`                 |
| `$0292`     | `$0A93` | `D6`          | Keyword             | `PEEK`              |
| `$0293`     | `$0A94` | `28`          | Character           | `"("`               |
| `$0294`     | `$0A95` | `EC CF 03`    | 16-bit integer      | 975                 |
| `$0297`     | `$0A98` | `29`          | Character           | `")"`               |
| `$0298`     | `$0A99` | `3A`          | Statement separator | `:`                 |
| `$0299`     | `$0A9A` | `A5`          | Keyword             | `IF`                |
| `$029A`     | `$0A9B` | `EF 00`       | Variable reference  | INT slot 0 (`S%`)   |
| `$029C`     | `$0A9D` | `C6`          | Keyword             | `<`                 |
| `$029D`     | `$0A9E` | `F7 01`       | 8-bit integer       | 1                   |
| `$029F`     | `$0AA0` | `C3`          | Keyword             | `OR`                |
| `$02A0`     | `$0AA1` | `EF 00`       | Variable reference  | INT slot 0 (`S%`)   |
| `$02A2`     | `$0AA3` | `C4`          | Keyword             | `>`                 |
| `$02A3`     | `$0AA4` | `EF 02`       | Variable reference  | INT slot 2 (`N%`)   |
| `$02A5`     | `$0AA6` | `B9`          | Keyword             | `THEN`              |
| `$02A6`     | `$0AA7` | `EF 00`       | Variable reference  | INT slot 0 (`S%`)   |
| `$02A8`     | `$0AA9` | `C5`          | Keyword             | `=`                 |
| `$02A9`     | `$0AAA` | `F7 01`       | 8-bit integer       | 1                   |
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
| `$02B7`     | `$0AB8` | `32 0D 84 03` | Line target     | Line 900 → `$0D32` |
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
| `$0302`     | `$0B03` | `EF 04`                                                                                                                      | Variable reference  | INT slot 4 (`SL%`)                                    |
| `$0304`     | `$0B05` | `C5`                                                                                                                         | Keyword             | `=`                                                   |
| `$0305`     | `$0B06` | `F7 00`                                                                                                                      | 8-bit integer       | 0                                                     |
| `$0307`     | `$0B08` | `B9`                                                                                                                         | Keyword             | `THEN`                                                |
| `$0308`     | `$0B09` | `9E`                                                                                                                         | Keyword             | `VTAB`                                                |
| `$0309`     | `$0B0A` | `F7 17`                                                                                                                      | 8-bit integer       | 23                                                    |
| `$030B`     | `$0B0C` | `3A`                                                                                                                         | Statement separator | `:`                                                   |
| `$030C`     | `$0B0D` | `95`                                                                                                                         | Keyword             | `HTAB`                                                |
| `$030D`     | `$0B0E` | `F7 01`                                                                                                                      | 8-bit integer       | 1                                                     |
| `$030F`     | `$0B10` | `3A`                                                                                                                         | Statement separator | `:`                                                   |
| `$0310`     | `$0B11` | `B0`                                                                                                                         | Keyword             | `PRINT`                                               |
| `$0311`     | `$0B12` | `F5 27 4E 6F 20 76 69 64 65 6F 20 63 61 72 64 3A 20 6F 6E 6C 79 20 49 4D 55 2E 54 49 4D 45 52 2C 20 50 4C 41 59 2E 4D 4F 44` | String literal      | 39 bytes, `"No video card: only IMU.TIMER, PLAY.MOD"` |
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
| `$038C`     | `$0B8D` | `F0 03` | Variable reference  | STR slot 3 (`K$`) |
| `$038E`     | `$0B8F` | `3A`    | Statement separator | `:`               |
| `$038F`     | `$0B90` | `EF 03` | Variable reference  | INT slot 3 (`K%`) |
| `$0391`     | `$0B92` | `C5`    | Keyword             | `=`               |
| `$0392`     | `$0B93` | `DA`    | Keyword             | `ASC`             |
| `$0393`     | `$0B94` | `28`    | Character           | `"("`             |
| `$0394`     | `$0B95` | `F0 03` | Variable reference  | STR slot 3 (`K$`) |
| `$0396`     | `$0B97` | `29`    | Character           | `")"`             |
| `$0397`     | `$0B98` | `3A`    | Statement separator | `:`               |
| `$0398`     | `$0B99` | `EF 05` | Variable reference  | INT slot 5 (`O%`) |
| `$039A`     | `$0B9B` | `C5`    | Keyword             | `=`               |
| `$039B`     | `$0B9C` | `EF 00` | Variable reference  | INT slot 0 (`S%`) |
| `$039D`     | `$0B9E` | `00`    | Line terminator     | `$00`             |

### Line 220

| File offset | Address | Bytes   | Field               | Value             |
| ----------- | ------- | ------- | ------------------- | ----------------- |
| `$039E`     | `$0B9F` | `C6 0B` | Next line           | `$0BC6`           |
| `$03A0`     | `$0BA1` | `DC 00` | Line number         | 220               |
| `$03A2`     | `$0BA3` | `A5`    | Keyword             | `IF`              |
| `$03A3`     | `$0BA4` | `EF 03` | Variable reference  | INT slot 3 (`K%`) |
| `$03A5`     | `$0BA6` | `C5`    | Keyword             | `=`               |
| `$03A6`     | `$0BA7` | `F7 0B` | 8-bit integer       | 11                |
| `$03A8`     | `$0BA9` | `C3`    | Keyword             | `OR`              |
| `$03A9`     | `$0BAA` | `EF 03` | Variable reference  | INT slot 3 (`K%`) |
| `$03AB`     | `$0BAC` | `C5`    | Keyword             | `=`               |
| `$03AC`     | `$0BAD` | `F7 08` | 8-bit integer       | 8                 |
| `$03AE`     | `$0BAF` | `B9`    | Keyword             | `THEN`            |
| `$03AF`     | `$0BB0` | `EF 00` | Variable reference  | INT slot 0 (`S%`) |
| `$03B1`     | `$0BB2` | `C5`    | Keyword             | `=`               |
| `$03B2`     | `$0BB3` | `EF 00` | Variable reference  | INT slot 0 (`S%`) |
| `$03B4`     | `$0BB5` | `BE`    | Keyword             | `-`               |
| `$03B5`     | `$0BB6` | `F7 01` | 8-bit integer       | 1                 |
| `$03B7`     | `$0BB8` | `3A`    | Statement separator | `:`               |
| `$03B8`     | `$0BB9` | `A5`    | Keyword             | `IF`              |
| `$03B9`     | `$0BBA` | `EF 00` | Variable reference  | INT slot 0 (`S%`) |
| `$03BB`     | `$0BBC` | `C6`    | Keyword             | `<`               |
| `$03BC`     | `$0BBD` | `F7 01` | 8-bit integer       | 1                 |
| `$03BE`     | `$0BBF` | `B9`    | Keyword             | `THEN`            |
| `$03BF`     | `$0BC0` | `EF 00` | Variable reference  | INT slot 0 (`S%`) |
| `$03C1`     | `$0BC2` | `C5`    | Keyword             | `=`               |
| `$03C2`     | `$0BC3` | `EF 02` | Variable reference  | INT slot 2 (`N%`) |
| `$03C4`     | `$0BC5` | `00`    | Line terminator     | `$00`             |

### Line 230

| File offset | Address | Bytes   | Field               | Value             |
| ----------- | ------- | ------- | ------------------- | ----------------- |
| `$03C5`     | `$0BC6` | `ED 0B` | Next line           | `$0BED`           |
| `$03C7`     | `$0BC8` | `E6 00` | Line number         | 230               |
| `$03C9`     | `$0BCA` | `A5`    | Keyword             | `IF`              |
| `$03CA`     | `$0BCB` | `EF 03` | Variable reference  | INT slot 3 (`K%`) |
| `$03CC`     | `$0BCD` | `C5`    | Keyword             | `=`               |
| `$03CD`     | `$0BCE` | `F7 0A` | 8-bit integer       | 10                |
| `$03CF`     | `$0BD0` | `C3`    | Keyword             | `OR`              |
| `$03D0`     | `$0BD1` | `EF 03` | Variable reference  | INT slot 3 (`K%`) |
| `$03D2`     | `$0BD3` | `C5`    | Keyword             | `=`               |
| `$03D3`     | `$0BD4` | `F7 15` | 8-bit integer       | 21                |
| `$03D5`     | `$0BD6` | `B9`    | Keyword             | `THEN`            |
| `$03D6`     | `$0BD7` | `EF 00` | Variable reference  | INT slot 0 (`S%`) |
| `$03D8`     | `$0BD9` | `C5`    | Keyword             | `=`               |
| `$03D9`     | `$0BDA` | `EF 00` | Variable reference  | INT slot 0 (`S%`) |
| `$03DB`     | `$0BDC` | `BD`    | Keyword             | `+`               |
| `$03DC`     | `$0BDD` | `F7 01` | 8-bit integer       | 1                 |
| `$03DE`     | `$0BDF` | `3A`    | Statement separator | `:`               |
| `$03DF`     | `$0BE0` | `A5`    | Keyword             | `IF`              |
| `$03E0`     | `$0BE1` | `EF 00` | Variable reference  | INT slot 0 (`S%`) |
| `$03E2`     | `$0BE3` | `C4`    | Keyword             | `>`               |
| `$03E3`     | `$0BE4` | `EF 02` | Variable reference  | INT slot 2 (`N%`) |
| `$03E5`     | `$0BE6` | `B9`    | Keyword             | `THEN`            |
| `$03E6`     | `$0BE7` | `EF 00` | Variable reference  | INT slot 0 (`S%`) |
| `$03E8`     | `$0BE9` | `C5`    | Keyword             | `=`               |
| `$03E9`     | `$0BEA` | `F7 01` | 8-bit integer       | 1                 |
| `$03EB`     | `$0BEC` | `00`    | Line terminator     | `$00`             |

### Line 240

| File offset | Address | Bytes         | Field              | Value              |
| ----------- | ------- | ------------- | ------------------ | ------------------ |
| `$03EC`     | `$0BED` | `FE 0B`       | Next line          | `$0BFE`            |
| `$03EE`     | `$0BEF` | `F0 00`       | Line number        | 240                |
| `$03F0`     | `$0BF1` | `A5`          | Keyword            | `IF`               |
| `$03F1`     | `$0BF2` | `EF 03`       | Variable reference | INT slot 3 (`K%`)  |
| `$03F3`     | `$0BF4` | `C5`          | Keyword            | `=`                |
| `$03F4`     | `$0BF5` | `F7 0D`       | 8-bit integer      | 13                 |
| `$03F6`     | `$0BF7` | `B9`          | Keyword            | `THEN`             |
| `$03F7`     | `$0BF8` | `A4`          | Keyword            | `GOTO`             |
| `$03F8`     | `$0BF9` | `40 0C F4 01` | Line target        | Line 500 → `$0C40` |
| `$03FC`     | `$0BFD` | `00`          | Line terminator    | `$00`              |

### Line 250

| File offset | Address | Bytes      | Field               | Value              |
| ----------- | ------- | ---------- | ------------------- | ------------------ |
| `$03FD`     | `$0BFE` | `22 0C`    | Next line           | `$0C22`            |
| `$03FF`     | `$0C00` | `FA 00`    | Line number         | 250                |
| `$0401`     | `$0C02` | `A5`       | Keyword             | `IF`               |
| `$0402`     | `$0C03` | `EF 03`    | Variable reference  | INT slot 3 (`K%`)  |
| `$0404`     | `$0C05` | `C5`       | Keyword             | `=`                |
| `$0405`     | `$0C06` | `F7 1B`    | 8-bit integer       | 27                 |
| `$0407`     | `$0C08` | `B9`       | Keyword             | `THEN`             |
| `$0408`     | `$0C09` | `AF`       | Keyword             | `POKE`             |
| `$0409`     | `$0C0A` | `EC CF 03` | 16-bit integer      | 975                |
| `$040C`     | `$0C0D` | `2C`       | Character           | `","`              |
| `$040D`     | `$0C0E` | `EF 00`    | Variable reference  | INT slot 0 (`S%`)  |
| `$040F`     | `$0C10` | `3A`       | Statement separator | `:`                |
| `$0410`     | `$0C11` | `AF`       | Keyword             | `POKE`             |
| `$0411`     | `$0C12` | `EC 0E C0` | 16-bit integer      | 49166              |
| `$0414`     | `$0C15` | `2C`       | Character           | `","`              |
| `$0415`     | `$0C16` | `F7 00`    | 8-bit integer       | 0                  |
| `$0417`     | `$0C18` | `3A`       | Statement separator | `:`                |
| `$0418`     | `$0C19` | `B0`       | Keyword             | `PRINT`            |
| `$0419`     | `$0C1A` | `F0 04`    | Variable reference  | STR slot 4 (`CR$`) |
| `$041B`     | `$0C1C` | `3B`       | Character           | `";"`              |
| `$041C`     | `$0C1D` | `3A`       | Statement separator | `:`                |
| `$041D`     | `$0C1E` | `96`       | Keyword             | `HOME`             |
| `$041E`     | `$0C1F` | `3A`       | Statement separator | `:`                |
| `$041F`     | `$0C20` | `80`       | Keyword             | `END`              |
| `$0420`     | `$0C21` | `00`       | Line terminator     | `$00`              |

### Line 260

| File offset | Address | Bytes               | Field                                 | Value             |
| ----------- | ------- | ------------------- | ------------------------------------- | ----------------- |
| `$0421`     | `$0C22` | `36 0C`             | Next line                             | `$0C36`           |
| `$0423`     | `$0C24` | `04 01`             | Line number                           | 260               |
| `$0425`     | `$0C26` | `A5`                | Keyword                               | `IF`              |
| `$0426`     | `$0C27` | `EF 00`             | Variable reference                    | INT slot 0 (`S%`) |
| `$0428`     | `$0C29` | `C6`                | Keyword                               | `<`               |
| `$0429`     | `$0C2A` | `C4`                | Keyword                               | `>`               |
| `$042A`     | `$0C2B` | `EF 05`             | Variable reference                    | INT slot 5 (`O%`) |
| `$042C`     | `$0C2D` | `B9`                | Keyword                               | `THEN`            |
| `$042D`     | `$0C2E` | `A7`                | Keyword                               | `&`               |
| `$042E`     | `$0C2F` | `4D 53 25 2C 4F 25` | Ampersand arguments (original tokens) | See bytes         |
| `$0434`     | `$0C35` | `00`                | Line terminator                       | `$00`             |

### Line 270

| File offset | Address | Bytes         | Field           | Value              |
| ----------- | ------- | ------------- | --------------- | ------------------ |
| `$0435`     | `$0C36` | `40 0C`       | Next line       | `$0C40`            |
| `$0437`     | `$0C38` | `0E 01`       | Line number     | 270                |
| `$0439`     | `$0C3A` | `A4`          | Keyword         | `GOTO`             |
| `$043A`     | `$0C3B` | `88 0B D2 00` | Line target     | Line 210 → `$0B88` |
| `$043E`     | `$0C3F` | `00`          | Line terminator | `$00`              |

### Line 500

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$043F`     | `$0C40` | `45 0C` | Next line       | `$0C45` |
| `$0441`     | `$0C42` | `F4 01` | Line number     | 500     |
| `$0443`     | `$0C44` | `00`    | Line terminator | `$00`   |

### Line 510

| File offset | Address | Bytes                                    | Field               | Value                     |
| ----------- | ------- | ---------------------------------------- | ------------------- | ------------------------- |
| `$0444`     | `$0C45` | `79 0C`                                  | Next line           | `$0C79`                   |
| `$0446`     | `$0C47` | `FE 01`                                  | Line number         | 510                       |
| `$0448`     | `$0C49` | `AF`                                     | Keyword             | `POKE`                    |
| `$0449`     | `$0C4A` | `EC CF 03`                               | 16-bit integer      | 975                       |
| `$044C`     | `$0C4D` | `2C`                                     | Character           | `","`                     |
| `$044D`     | `$0C4E` | `EF 00`                                  | Variable reference  | INT slot 0 (`S%`)         |
| `$044F`     | `$0C50` | `3A`                                     | Statement separator | `:`                       |
| `$0450`     | `$0C51` | `AF`                                     | Keyword             | `POKE`                    |
| `$0451`     | `$0C52` | `EC 0E C0`                               | 16-bit integer      | 49166                     |
| `$0454`     | `$0C55` | `2C`                                     | Character           | `","`                     |
| `$0455`     | `$0C56` | `F7 00`                                  | 8-bit integer       | 0                         |
| `$0457`     | `$0C58` | `3A`                                     | Statement separator | `:`                       |
| `$0458`     | `$0C59` | `B0`                                     | Keyword             | `PRINT`                   |
| `$0459`     | `$0C5A` | `F0 04`                                  | Variable reference  | STR slot 4 (`CR$`)        |
| `$045B`     | `$0C5C` | `3B`                                     | Character           | `";"`                     |
| `$045C`     | `$0C5D` | `3A`                                     | Statement separator | `:`                       |
| `$045D`     | `$0C5E` | `88`                                     | Keyword             | `TEXT`                    |
| `$045E`     | `$0C5F` | `3A`                                     | Statement separator | `:`                       |
| `$045F`     | `$0C60` | `A5`                                     | Keyword             | `IF`                      |
| `$0460`     | `$0C61` | `F3 00`                                  | Variable reference  | STR array slot 0 (`F$`)   |
| `$0462`     | `$0C63` | `28`                                     | Character           | `"("`                     |
| `$0463`     | `$0C64` | `EF 00`                                  | Variable reference  | INT slot 0 (`S%`)         |
| `$0465`     | `$0C66` | `29`                                     | Character           | `")"`                     |
| `$0466`     | `$0C67` | `C6`                                     | Keyword             | `<`                       |
| `$0467`     | `$0C68` | `C4`                                     | Keyword             | `>`                       |
| `$0468`     | `$0C69` | `F5 0B 53 43 52 4F 4C 4C 2E 54 45 58 54` | String literal      | 11 bytes, `"SCROLL.TEXT"` |
| `$0475`     | `$0C76` | `B9`                                     | Keyword             | `THEN`                    |
| `$0476`     | `$0C77` | `96`                                     | Keyword             | `HOME`                    |
| `$0477`     | `$0C78` | `00`                                     | Line terminator     | `$00`                     |

### Line 520

| File offset | Address | Bytes                                          | Field               | Value                       |
| ----------- | ------- | ---------------------------------------------- | ------------------- | --------------------------- |
| `$0478`     | `$0C79` | `B0 0C`                                        | Next line           | `$0CB0`                     |
| `$047A`     | `$0C7B` | `08 02`                                        | Line number         | 520                         |
| `$047C`     | `$0C7D` | `A5`                                           | Keyword             | `IF`                        |
| `$047D`     | `$0C7E` | `F2 00`                                        | Variable reference  | INT array slot 0 (`K%`)     |
| `$047F`     | `$0C80` | `28`                                           | Character           | `"("`                       |
| `$0480`     | `$0C81` | `EF 00`                                        | Variable reference  | INT slot 0 (`S%`)           |
| `$0482`     | `$0C83` | `29`                                           | Character           | `")"`                       |
| `$0483`     | `$0C84` | `C5`                                           | Keyword             | `=`                         |
| `$0484`     | `$0C85` | `F7 01`                                        | 8-bit integer       | 1                           |
| `$0486`     | `$0C87` | `B9`                                           | Keyword             | `THEN`                      |
| `$0487`     | `$0C88` | `B0`                                           | Keyword             | `PRINT`                     |
| `$0488`     | `$0C89` | `F0 00`                                        | Variable reference  | STR slot 0 (`D$`)           |
| `$048A`     | `$0C8B` | `F5 07 50 52 45 46 49 58 20`                   | String literal      | 7 bytes, `"PREFIX "`        |
| `$0493`     | `$0C94` | `F0 02`                                        | Variable reference  | STR slot 2 (`V$`)           |
| `$0495`     | `$0C96` | `3A`                                           | Statement separator | `:`                         |
| `$0496`     | `$0C97` | `B0`                                           | Keyword             | `PRINT`                     |
| `$0497`     | `$0C98` | `F0 00`                                        | Variable reference  | STR slot 0 (`D$`)           |
| `$0499`     | `$0C9A` | `F5 0D 52 55 4E 20 45 58 41 4D 50 4C 45 53 2F` | String literal      | 13 bytes, `"RUN EXAMPLES/"` |
| `$04A8`     | `$0CA9` | `F3 00`                                        | Variable reference  | STR array slot 0 (`F$`)     |
| `$04AA`     | `$0CAB` | `28`                                           | Character           | `"("`                       |
| `$04AB`     | `$0CAC` | `EF 00`                                        | Variable reference  | INT slot 0 (`S%`)           |
| `$04AD`     | `$0CAE` | `29`                                           | Character           | `")"`                       |
| `$04AE`     | `$0CAF` | `00`                                           | Line terminator     | `$00`                       |

### Line 530

| File offset | Address | Bytes                        | Field               | Value                   |
| ----------- | ------- | ---------------------------- | ------------------- | ----------------------- |
| `$04AF`     | `$0CB0` | `DE 0C`                      | Next line           | `$0CDE`                 |
| `$04B1`     | `$0CB2` | `12 02`                      | Line number         | 530                     |
| `$04B3`     | `$0CB4` | `A5`                         | Keyword             | `IF`                    |
| `$04B4`     | `$0CB5` | `F2 00`                      | Variable reference  | INT array slot 0 (`K%`) |
| `$04B6`     | `$0CB7` | `28`                         | Character           | `"("`                   |
| `$04B7`     | `$0CB8` | `EF 00`                      | Variable reference  | INT slot 0 (`S%`)       |
| `$04B9`     | `$0CBA` | `29`                         | Character           | `")"`                   |
| `$04BA`     | `$0CBB` | `C5`                         | Keyword             | `=`                     |
| `$04BB`     | `$0CBC` | `F7 02`                      | 8-bit integer       | 2                       |
| `$04BD`     | `$0CBE` | `B9`                         | Keyword             | `THEN`                  |
| `$04BE`     | `$0CBF` | `B0`                         | Keyword             | `PRINT`                 |
| `$04BF`     | `$0CC0` | `F0 00`                      | Variable reference  | STR slot 0 (`D$`)       |
| `$04C1`     | `$0CC2` | `F5 07 50 52 45 46 49 58 20` | String literal      | 7 bytes, `"PREFIX "`    |
| `$04CA`     | `$0CCB` | `F0 02`                      | Variable reference  | STR slot 2 (`V$`)       |
| `$04CC`     | `$0CCD` | `3A`                         | Statement separator | `:`                     |
| `$04CD`     | `$0CCE` | `B0`                         | Keyword             | `PRINT`                 |
| `$04CE`     | `$0CCF` | `F0 00`                      | Variable reference  | STR slot 0 (`D$`)       |
| `$04D0`     | `$0CD1` | `F5 04 52 55 4E 20`          | String literal      | 4 bytes, `"RUN "`       |
| `$04D6`     | `$0CD7` | `F3 00`                      | Variable reference  | STR array slot 0 (`F$`) |
| `$04D8`     | `$0CD9` | `28`                         | Character           | `"("`                   |
| `$04D9`     | `$0CDA` | `EF 00`                      | Variable reference  | INT slot 0 (`S%`)       |
| `$04DB`     | `$0CDC` | `29`                         | Character           | `")"`                   |
| `$04DC`     | `$0CDD` | `00`                         | Line terminator     | `$00`                   |

### Line 540

| File offset | Address | Bytes                  | Field              | Value                   |
| ----------- | ------- | ---------------------- | ------------------ | ----------------------- |
| `$04DD`     | `$0CDE` | `F3 0C`                | Next line          | `$0CF3`                 |
| `$04DF`     | `$0CE0` | `1C 02`                | Line number        | 540                     |
| `$04E1`     | `$0CE2` | `B0`                   | Keyword            | `PRINT`                 |
| `$04E2`     | `$0CE3` | `F0 00`                | Variable reference | STR slot 0 (`D$`)       |
| `$04E4`     | `$0CE5` | `F5 05 42 52 55 4E 20` | String literal     | 5 bytes, `"BRUN "`      |
| `$04EB`     | `$0CEC` | `F3 00`                | Variable reference | STR array slot 0 (`F$`) |
| `$04ED`     | `$0CEE` | `28`                   | Character          | `"("`                   |
| `$04EE`     | `$0CEF` | `EF 00`                | Variable reference | INT slot 0 (`S%`)       |
| `$04F0`     | `$0CF1` | `29`                   | Character          | `")"`                   |
| `$04F1`     | `$0CF2` | `00`                   | Line terminator    | `$00`                   |

### Line 550

| File offset | Address | Bytes                     | Field               | Value                   |
| ----------- | ------- | ------------------------- | ------------------- | ----------------------- |
| `$04F2`     | `$0CF3` | `1A 0D`                   | Next line           | `$0D1A`                 |
| `$04F4`     | `$0CF5` | `26 02`                   | Line number         | 550                     |
| `$04F6`     | `$0CF7` | `A5`                      | Keyword             | `IF`                    |
| `$04F7`     | `$0CF8` | `F3 00`                   | Variable reference  | STR array slot 0 (`F$`) |
| `$04F9`     | `$0CFA` | `28`                      | Character           | `"("`                   |
| `$04FA`     | `$0CFB` | `EF 00`                   | Variable reference  | INT slot 0 (`S%`)       |
| `$04FC`     | `$0CFD` | `29`                      | Character           | `")"`                   |
| `$04FD`     | `$0CFE` | `C5`                      | Keyword             | `=`                     |
| `$04FE`     | `$0CFF` | `F5 06 45 58 50 41 4E 44` | String literal      | 6 bytes, `"EXPAND"`     |
| `$0506`     | `$0D07` | `B9`                      | Keyword             | `THEN`                  |
| `$0507`     | `$0D08` | `B3`                      | Keyword             | `GET`                   |
| `$0508`     | `$0D09` | `F0 03`                   | Variable reference  | STR slot 3 (`K$`)       |
| `$050A`     | `$0D0B` | `3A`                      | Statement separator | `:`                     |
| `$050B`     | `$0D0C` | `AF`                      | Keyword             | `POKE`                  |
| `$050C`     | `$0D0D` | `EC 80 C0`                | 16-bit integer      | 49280                   |
| `$050F`     | `$0D10` | `BD`                      | Keyword             | `+`                     |
| `$0510`     | `$0D11` | `EF 04`                   | Variable reference  | INT slot 4 (`SL%`)      |
| `$0512`     | `$0D13` | `BF`                      | Keyword             | `*`                     |
| `$0513`     | `$0D14` | `F7 10`                   | 8-bit integer       | 16                      |
| `$0515`     | `$0D16` | `2C`                      | Character           | `","`                   |
| `$0516`     | `$0D17` | `F7 00`                   | 8-bit integer       | 0                       |
| `$0518`     | `$0D19` | `00`                      | Line terminator     | `$00`                   |

### Line 560

| File offset | Address | Bytes               | Field               | Value             |
| ----------- | ------- | ------------------- | ------------------- | ----------------- |
| `$0519`     | `$0D1A` | `32 0D`             | Next line           | `$0D32`           |
| `$051B`     | `$0D1C` | `30 02`             | Line number         | 560               |
| `$051D`     | `$0D1E` | `88`                | Keyword             | `TEXT`            |
| `$051E`     | `$0D1F` | `3A`                | Statement separator | `:`               |
| `$051F`     | `$0D20` | `B0`                | Keyword             | `PRINT`           |
| `$0520`     | `$0D21` | `F0 00`             | Variable reference  | STR slot 0 (`D$`) |
| `$0522`     | `$0D23` | `F5 04 52 55 4E 20` | String literal      | 4 bytes, `"RUN "` |
| `$0528`     | `$0D29` | `F0 02`             | Variable reference  | STR slot 2 (`V$`) |
| `$052A`     | `$0D2B` | `F5 04 44 45 4D 4F` | String literal      | 4 bytes, `"DEMO"` |
| `$0530`     | `$0D31` | `00`                | Line terminator     | `$00`             |

### Line 900

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0531`     | `$0D32` | `37 0D` | Next line       | `$0D37` |
| `$0533`     | `$0D34` | `84 03` | Line number     | 900     |
| `$0535`     | `$0D36` | `00`    | Line terminator | `$00`   |

### Line 910

| File offset | Address | Bytes                              | Field               | Value                   |
| ----------- | ------- | ---------------------------------- | ------------------- | ----------------------- |
| `$0536`     | `$0D37` | `88 0D`                            | Next line           | `$0D88`                 |
| `$0538`     | `$0D39` | `8E 03`                            | Line number         | 910                     |
| `$053A`     | `$0D3B` | `EF 07`                            | Variable reference  | INT slot 7 (`E%`)       |
| `$053C`     | `$0D3D` | `C5`                               | Keyword             | `=`                     |
| `$053D`     | `$0D3E` | `D6`                               | Keyword             | `PEEK`                  |
| `$053E`     | `$0D3F` | `28`                               | Character           | `"("`                   |
| `$053F`     | `$0D40` | `F7 DE`                            | 8-bit integer       | 222                     |
| `$0541`     | `$0D42` | `29`                               | Character           | `")"`                   |
| `$0542`     | `$0D43` | `3A`                               | Statement separator | `:`                     |
| `$0543`     | `$0D44` | `AF`                               | Keyword             | `POKE`                  |
| `$0544`     | `$0D45` | `F7 D8`                            | 8-bit integer       | 216                     |
| `$0546`     | `$0D47` | `2C`                               | Character           | `","`                   |
| `$0547`     | `$0D48` | `F7 00`                            | 8-bit integer       | 0                       |
| `$0549`     | `$0D4A` | `3A`                               | Statement separator | `:`                     |
| `$054A`     | `$0D4B` | `AF`                               | Keyword             | `POKE`                  |
| `$054B`     | `$0D4C` | `EC 0E C0`                         | 16-bit integer      | 49166                   |
| `$054E`     | `$0D4F` | `2C`                               | Character           | `","`                   |
| `$054F`     | `$0D50` | `F7 00`                            | 8-bit integer       | 0                       |
| `$0551`     | `$0D52` | `3A`                               | Statement separator | `:`                     |
| `$0552`     | `$0D53` | `B0`                               | Keyword             | `PRINT`                 |
| `$0553`     | `$0D54` | `F0 00`                            | Variable reference  | STR slot 0 (`D$`)       |
| `$0555`     | `$0D56` | `F5 07 50 52 45 46 49 58 20`       | String literal      | 7 bytes, `"PREFIX "`    |
| `$055E`     | `$0D5F` | `F0 01`                            | Variable reference  | STR slot 1 (`P$`)       |
| `$0560`     | `$0D61` | `3A`                               | Statement separator | `:`                     |
| `$0561`     | `$0D62` | `B0`                               | Keyword             | `PRINT`                 |
| `$0562`     | `$0D63` | `F0 04`                            | Variable reference  | STR slot 4 (`CR$`)      |
| `$0564`     | `$0D65` | `3B`                               | Character           | `";"`                   |
| `$0565`     | `$0D66` | `3A`                               | Statement separator | `:`                     |
| `$0566`     | `$0D67` | `88`                               | Keyword             | `TEXT`                  |
| `$0567`     | `$0D68` | `3A`                               | Statement separator | `:`                     |
| `$0568`     | `$0D69` | `96`                               | Keyword             | `HOME`                  |
| `$0569`     | `$0D6A` | `3A`                               | Statement separator | `:`                     |
| `$056A`     | `$0D6B` | `B0`                               | Keyword             | `PRINT`                 |
| `$056B`     | `$0D6C` | `F5 06 45 72 72 6F 72 20`          | String literal      | 6 bytes, `"Error "`     |
| `$0573`     | `$0D74` | `EF 07`                            | Variable reference  | INT slot 7 (`E%`)       |
| `$0575`     | `$0D76` | `F5 09 20 72 75 6E 6E 69 6E 67 20` | String literal      | 9 bytes, `" running "`  |
| `$0580`     | `$0D81` | `F3 00`                            | Variable reference  | STR array slot 0 (`F$`) |
| `$0582`     | `$0D83` | `28`                               | Character           | `"("`                   |
| `$0583`     | `$0D84` | `EF 00`                            | Variable reference  | INT slot 0 (`S%`)       |
| `$0585`     | `$0D86` | `29`                               | Character           | `")"`                   |
| `$0586`     | `$0D87` | `00`                               | Line terminator     | `$00`                   |

### Line 920

| File offset | Address | Bytes                                             | Field              | Value                        |
| ----------- | ------- | ------------------------------------------------- | ------------------ | ---------------------------- |
| `$0587`     | `$0D88` | `A5 0D`                                           | Next line          | `$0DA5`                      |
| `$0589`     | `$0D8A` | `98 03`                                           | Line number        | 920                          |
| `$058B`     | `$0D8C` | `A5`                                              | Keyword            | `IF`                         |
| `$058C`     | `$0D8D` | `EF 07`                                           | Variable reference | INT slot 7 (`E%`)            |
| `$058E`     | `$0D8F` | `C5`                                              | Keyword            | `=`                          |
| `$058F`     | `$0D90` | `F7 06`                                           | 8-bit integer      | 6                            |
| `$0591`     | `$0D92` | `B9`                                              | Keyword            | `THEN`                       |
| `$0592`     | `$0D93` | `B0`                                              | Keyword            | `PRINT`                      |
| `$0593`     | `$0D94` | `F5 0E 46 69 6C 65 20 6E 6F 74 20 66 6F 75 6E 64` | String literal     | 14 bytes, `"File not found"` |
| `$05A3`     | `$0DA4` | `00`                                              | Line terminator    | `$00`                        |

### Line 930

| File offset | Address | Bytes                                                | Field               | Value                         |
| ----------- | ------- | ---------------------------------------------------- | ------------------- | ----------------------------- |
| `$05A4`     | `$0DA5` | `C7 0D`                                              | Next line           | `$0DC7`                       |
| `$05A6`     | `$0DA7` | `A2 03`                                              | Line number         | 930                           |
| `$05A8`     | `$0DA9` | `B0`                                                 | Keyword             | `PRINT`                       |
| `$05A9`     | `$0DAA` | `F5 0F 41 20 6B 65 79 3A 20 74 68 65 20 6D 65 6E 75` | String literal      | 15 bytes, `"A key: the menu"` |
| `$05BA`     | `$0DBB` | `3B`                                                 | Character           | `";"`                         |
| `$05BB`     | `$0DBC` | `3A`                                                 | Statement separator | `:`                           |
| `$05BC`     | `$0DBD` | `B3`                                                 | Keyword             | `GET`                         |
| `$05BD`     | `$0DBE` | `F0 03`                                              | Variable reference  | STR slot 3 (`K$`)             |
| `$05BF`     | `$0DC0` | `3A`                                                 | Statement separator | `:`                           |
| `$05C0`     | `$0DC1` | `A4`                                                 | Keyword             | `GOTO`                        |
| `$05C1`     | `$0DC2` | `B2 0A 78 00`                                        | Line target         | Line 120 → `$0AB2`            |
| `$05C5`     | `$0DC6` | `00`                                                 | Line terminator     | `$00`                         |

### Line 1000

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$05C6`     | `$0DC7` | `CC 0D` | Next line       | `$0DCC` |
| `$05C8`     | `$0DC9` | `E8 03` | Line number     | 1000    |
| `$05CA`     | `$0DCB` | `00`    | Line terminator | `$00`   |

### Line 1010

| File offset | Address | Bytes      | Field               | Value              |
| ----------- | ------- | ---------- | ------------------- | ------------------ |
| `$05CB`     | `$0DCC` | `21 0E`    | Next line           | `$0E21`            |
| `$05CD`     | `$0DCE` | `F2 03`    | Line number         | 1010               |
| `$05CF`     | `$0DD0` | `AF`       | Keyword             | `POKE`             |
| `$05D0`     | `$0DD1` | `EC 06 C0` | 16-bit integer      | 49158              |
| `$05D3`     | `$0DD4` | `2C`       | Character           | `","`              |
| `$05D4`     | `$0DD5` | `F7 00`    | 8-bit integer       | 0                  |
| `$05D6`     | `$0DD7` | `3A`       | Statement separator | `:`                |
| `$05D7`     | `$0DD8` | `EF 04`    | Variable reference  | INT slot 4 (`SL%`) |
| `$05D9`     | `$0DDA` | `C5`       | Keyword             | `=`                |
| `$05DA`     | `$0DDB` | `F7 00`    | 8-bit integer       | 0                  |
| `$05DC`     | `$0DDD` | `3A`       | Statement separator | `:`                |
| `$05DD`     | `$0DDE` | `81`       | Keyword             | `FOR`              |
| `$05DE`     | `$0DDF` | `EF 01`    | Variable reference  | INT slot 1 (`I%`)  |
| `$05E0`     | `$0DE1` | `C5`       | Keyword             | `=`                |
| `$05E1`     | `$0DE2` | `F7 01`    | 8-bit integer       | 1                  |
| `$05E3`     | `$0DE4` | `B6`       | Keyword             | `TO`               |
| `$05E4`     | `$0DE5` | `F7 07`    | 8-bit integer       | 7                  |
| `$05E6`     | `$0DE7` | `3A`       | Statement separator | `:`                |
| `$05E7`     | `$0DE8` | `EE 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$05E9`     | `$0DEA` | `C5`       | Keyword             | `=`                |
| `$05EA`     | `$0DEB` | `EC 00 C0` | 16-bit integer      | 49152              |
| `$05ED`     | `$0DEE` | `BD`       | Keyword             | `+`                |
| `$05EE`     | `$0DEF` | `EF 01`    | Variable reference  | INT slot 1 (`I%`)  |
| `$05F0`     | `$0DF1` | `BF`       | Keyword             | `*`                |
| `$05F1`     | `$0DF2` | `EC 00 01` | 16-bit integer      | 256                |
| `$05F4`     | `$0DF5` | `3A`       | Statement separator | `:`                |
| `$05F5`     | `$0DF6` | `A5`       | Keyword             | `IF`               |
| `$05F6`     | `$0DF7` | `D6`       | Keyword             | `PEEK`             |
| `$05F7`     | `$0DF8` | `28`       | Character           | `"("`              |
| `$05F8`     | `$0DF9` | `EE 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$05FA`     | `$0DFB` | `BD`       | Keyword             | `+`                |
| `$05FB`     | `$0DFC` | `F7 F0`    | 8-bit integer       | 240                |
| `$05FD`     | `$0DFE` | `29`       | Character           | `")"`              |
| `$05FE`     | `$0DFF` | `C5`       | Keyword             | `=`                |
| `$05FF`     | `$0E00` | `F7 56`    | 8-bit integer       | 86                 |
| `$0601`     | `$0E02` | `C2`       | Keyword             | `AND`              |
| `$0602`     | `$0E03` | `D6`       | Keyword             | `PEEK`             |
| `$0603`     | `$0E04` | `28`       | Character           | `"("`              |
| `$0604`     | `$0E05` | `EE 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$0606`     | `$0E07` | `BD`       | Keyword             | `+`                |
| `$0607`     | `$0E08` | `F7 F1`    | 8-bit integer       | 241                |
| `$0609`     | `$0E0A` | `29`       | Character           | `")"`              |
| `$060A`     | `$0E0B` | `C5`       | Keyword             | `=`                |
| `$060B`     | `$0E0C` | `F7 43`    | 8-bit integer       | 67                 |
| `$060D`     | `$0E0E` | `B9`       | Keyword             | `THEN`             |
| `$060E`     | `$0E0F` | `EF 04`    | Variable reference  | INT slot 4 (`SL%`) |
| `$0610`     | `$0E11` | `C5`       | Keyword             | `=`                |
| `$0611`     | `$0E12` | `EF 01`    | Variable reference  | INT slot 1 (`I%`)  |
| `$0613`     | `$0E14` | `3A`       | Statement separator | `:`                |
| `$0614`     | `$0E15` | `EF 09`    | Variable reference  | INT slot 9 (`VC%`) |
| `$0616`     | `$0E17` | `C5`       | Keyword             | `=`                |
| `$0617`     | `$0E18` | `D6`       | Keyword             | `PEEK`             |
| `$0618`     | `$0E19` | `28`       | Character           | `"("`              |
| `$0619`     | `$0E1A` | `EE 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$061B`     | `$0E1C` | `BD`       | Keyword             | `+`                |
| `$061C`     | `$0E1D` | `F7 F2`    | 8-bit integer       | 242                |
| `$061E`     | `$0E1F` | `29`       | Character           | `")"`              |
| `$061F`     | `$0E20` | `00`       | Line terminator     | `$00`              |

### Line 1020

| File offset | Address | Bytes   | Field               | Value    |
| ----------- | ------- | ------- | ------------------- | -------- |
| `$0620`     | `$0E21` | `29 0E` | Next line           | `$0E29`  |
| `$0622`     | `$0E23` | `FC 03` | Line number         | 1020     |
| `$0624`     | `$0E25` | `82`    | Keyword             | `NEXT`   |
| `$0625`     | `$0E26` | `3A`    | Statement separator | `:`      |
| `$0626`     | `$0E27` | `A9`    | Keyword             | `RETURN` |
| `$0627`     | `$0E28` | `00`    | Line terminator     | `$00`    |

### Line 1100

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0628`     | `$0E29` | `2E 0E` | Next line       | `$0E2E` |
| `$062A`     | `$0E2B` | `4C 04` | Line number     | 1100    |
| `$062C`     | `$0E2D` | `00`    | Line terminator | `$00`   |

### Line 1105

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$062D`     | `$0E2E` | `33 0E` | Next line       | `$0E33` |
| `$062F`     | `$0E30` | `51 04` | Line number     | 1105    |
| `$0631`     | `$0E32` | `00`    | Line terminator | `$00`   |

### Line 1110

| File offset | Address | Bytes   | Field               | Value              |
| ----------- | ------- | ------- | ------------------- | ------------------ |
| `$0632`     | `$0E33` | `4C 0E` | Next line           | `$0E4C`            |
| `$0634`     | `$0E35` | `56 04` | Line number         | 1110               |
| `$0636`     | `$0E37` | `EF 08` | Variable reference  | INT slot 8 (`CO%`) |
| `$0638`     | `$0E39` | `C5`    | Keyword             | `=`                |
| `$0639`     | `$0E3A` | `EF 04` | Variable reference  | INT slot 4 (`SL%`) |
| `$063B`     | `$0E3C` | `C4`    | Keyword             | `>`                |
| `$063C`     | `$0E3D` | `F7 00` | 8-bit integer       | 0                  |
| `$063E`     | `$0E3F` | `C2`    | Keyword             | `AND`              |
| `$063F`     | `$0E40` | `EF 09` | Variable reference  | INT slot 9 (`VC%`) |
| `$0641`     | `$0E42` | `C4`    | Keyword             | `>`                |
| `$0642`     | `$0E43` | `F7 03` | 8-bit integer       | 3                  |
| `$0644`     | `$0E45` | `3A`    | Statement separator | `:`                |
| `$0645`     | `$0E46` | `F0 04` | Variable reference  | STR slot 4 (`CR$`) |
| `$0647`     | `$0E48` | `C5`    | Keyword             | `=`                |
| `$0648`     | `$0E49` | `F5 00` | String literal      | 0 bytes, `""`      |
| `$064A`     | `$0E4B` | `00`    | Line terminator     | `$00`              |

### Line 1115

| File offset | Address | Bytes                                          | Field               | Value                       |
| ----------- | ------- | ---------------------------------------------- | ------------------- | --------------------------- |
| `$064B`     | `$0E4C` | `94 0E`                                        | Next line           | `$0E94`                     |
| `$064D`     | `$0E4E` | `5B 04`                                        | Line number         | 1115                        |
| `$064F`     | `$0E50` | `B0`                                           | Keyword             | `PRINT`                     |
| `$0650`     | `$0E51` | `F0 00`                                        | Variable reference  | STR slot 0 (`D$`)           |
| `$0652`     | `$0E53` | `F5 0D 42 4C 4F 41 44 20 4D 45 4E 55 2E 46 58` | String literal      | 13 bytes, `"BLOAD MENU.FX"` |
| `$0661`     | `$0E62` | `3A`                                           | Statement separator | `:`                         |
| `$0662`     | `$0E63` | `AF`                                           | Keyword             | `POKE`                      |
| `$0663`     | `$0E64` | `EC 00 24`                                     | 16-bit integer      | 9216                        |
| `$0666`     | `$0E67` | `2C`                                           | Character           | `","`                       |
| `$0667`     | `$0E68` | `28`                                           | Character           | `"("`                       |
| `$0668`     | `$0E69` | `F7 C0`                                        | 8-bit integer       | 192                         |
| `$066A`     | `$0E6B` | `BD`                                           | Keyword             | `+`                         |
| `$066B`     | `$0E6C` | `EF 04`                                        | Variable reference  | INT slot 4 (`SL%`)          |
| `$066D`     | `$0E6E` | `29`                                           | Character           | `")"`                       |
| `$066E`     | `$0E6F` | `BF`                                           | Keyword             | `*`                         |
| `$066F`     | `$0E70` | `EF 08`                                        | Variable reference  | INT slot 8 (`CO%`)          |
| `$0671`     | `$0E72` | `3A`                                           | Statement separator | `:`                         |
| `$0672`     | `$0E73` | `AF`                                           | Keyword             | `POKE`                      |
| `$0673`     | `$0E74` | `EC F5 03`                                     | 16-bit integer      | 1013                        |
| `$0676`     | `$0E77` | `2C`                                           | Character           | `","`                       |
| `$0677`     | `$0E78` | `F7 4C`                                        | 8-bit integer       | 76                          |
| `$0679`     | `$0E7A` | `3A`                                           | Statement separator | `:`                         |
| `$067A`     | `$0E7B` | `AF`                                           | Keyword             | `POKE`                      |
| `$067B`     | `$0E7C` | `EC F6 03`                                     | 16-bit integer      | 1014                        |
| `$067E`     | `$0E7F` | `2C`                                           | Character           | `","`                       |
| `$067F`     | `$0E80` | `F7 01`                                        | 8-bit integer       | 1                           |
| `$0681`     | `$0E82` | `3A`                                           | Statement separator | `:`                         |
| `$0682`     | `$0E83` | `AF`                                           | Keyword             | `POKE`                      |
| `$0683`     | `$0E84` | `EC F7 03`                                     | 16-bit integer      | 1015                        |
| `$0686`     | `$0E87` | `2C`                                           | Character           | `","`                       |
| `$0687`     | `$0E88` | `F7 24`                                        | 8-bit integer       | 36                          |
| `$0689`     | `$0E8A` | `3A`                                           | Statement separator | `:`                         |
| `$068A`     | `$0E8B` | `A5`                                           | Keyword             | `IF`                        |
| `$068B`     | `$0E8C` | `EF 08`                                        | Variable reference  | INT slot 8 (`CO%`)          |
| `$068D`     | `$0E8E` | `C5`                                           | Keyword             | `=`                         |
| `$068E`     | `$0E8F` | `F7 00`                                        | 8-bit integer       | 0                           |
| `$0690`     | `$0E91` | `B9`                                           | Keyword             | `THEN`                      |
| `$0691`     | `$0E92` | `A9`                                           | Keyword             | `RETURN`                    |
| `$0692`     | `$0E93` | `00`                                           | Line terminator     | `$00`                       |

### Line 1120

| File offset | Address | Bytes            | Field               | Value              |
| ----------- | ------- | ---------------- | ------------------- | ------------------ |
| `$0693`     | `$0E94` | `B8 0E`          | Next line           | `$0EB8`            |
| `$0695`     | `$0E96` | `60 04`          | Line number         | 1120               |
| `$0697`     | `$0E98` | `B0`             | Keyword             | `PRINT`            |
| `$0698`     | `$0E99` | `F0 00`          | Variable reference  | STR slot 0 (`D$`)  |
| `$069A`     | `$0E9B` | `F5 03 50 52 23` | String literal      | 3 bytes, `"PR#"`   |
| `$069F`     | `$0EA0` | `EF 04`          | Variable reference  | INT slot 4 (`SL%`) |
| `$06A1`     | `$0EA2` | `3A`             | Statement separator | `:`                |
| `$06A2`     | `$0EA3` | `F0 04`          | Variable reference  | STR slot 4 (`CR$`) |
| `$06A4`     | `$0EA5` | `C5`             | Keyword             | `=`                |
| `$06A5`     | `$0EA6` | `DB`             | Keyword             | `CHR$`             |
| `$06A6`     | `$0EA7` | `28`             | Character           | `"("`              |
| `$06A7`     | `$0EA8` | `F7 03`          | 8-bit integer       | 3                  |
| `$06A9`     | `$0EAA` | `29`             | Character           | `")"`              |
| `$06AA`     | `$0EAB` | `BD`             | Keyword             | `+`                |
| `$06AB`     | `$0EAC` | `F5 01 30`       | String literal      | 1 bytes, `"0"`     |
| `$06AE`     | `$0EAF` | `BD`             | Keyword             | `+`                |
| `$06AF`     | `$0EB0` | `DB`             | Keyword             | `CHR$`             |
| `$06B0`     | `$0EB1` | `28`             | Character           | `"("`              |
| `$06B1`     | `$0EB2` | `F7 7F`          | 8-bit integer       | 127                |
| `$06B3`     | `$0EB4` | `29`             | Character           | `")"`              |
| `$06B4`     | `$0EB5` | `3A`             | Statement separator | `:`                |
| `$06B5`     | `$0EB6` | `A9`             | Keyword             | `RETURN`           |
| `$06B6`     | `$0EB7` | `00`             | Line terminator     | `$00`              |

### Line 2000

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$06B7`     | `$0EB8` | `BD 0E` | Next line       | `$0EBD` |
| `$06B9`     | `$0EBA` | `D0 07` | Line number     | 2000    |
| `$06BB`     | `$0EBC` | `00`    | Line terminator | `$00`   |

### Line 2001

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$06BC`     | `$0EBD` | `07 0F`                                                                                                                | Next line       | `$0F07`                                   |
| `$06BE`     | `$0EBF` | `D1 07`                                                                                                                | Line number     | 2001                                      |
| `$06C0`     | `$0EC1` | `83 06 0F`                                                                                                             | DATA            | Ends at `$0F06`                           |
| `$06C3`     | `$0EC4` | `F5 05 49 4E 54 52 4F`                                                                                                 | DATA item       | `"INTRO"`                                 |
| `$06CA`     | `$0ECB` | `EB 01`                                                                                                                | DATA item       | 1                                         |
| `$06CC`     | `$0ECD` | `F5 0F 44 65 6D 6F 73 63 65 6E 65 20 69 6E 74 72 6F`                                                                   | DATA item       | `"Demoscene intro"`                       |
| `$06DD`     | `$0EDE` | `F5 25 41 20 6C 6F 67 6F 2C 20 72 61 69 6E 62 6F 77 73 20 61 6E 64 20 6C 65 74 74 65 72 73 20 63 6F 6C 6F 75 72 65 64` | DATA item       | `"A logo, rainbows and letters coloured"` |
| `$0704`     | `$0F05` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$0705`     | `$0F06` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2002

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$0706`     | `$0F07` | `68 0F`                                                                                                                   | Next line       | `$0F68`                                    |
| `$0708`     | `$0F09` | `D2 07`                                                                                                                   | Line number     | 2002                                       |
| `$070A`     | `$0F0B` | `83 67 0F`                                                                                                                | DATA            | Ends at `$0F67`                            |
| `$070D`     | `$0F0E` | `F5 26 62 79 20 70 61 6C 65 74 74 65 20 63 79 63 6C 69 6E 67 2C 20 61 20 73 69 6E 65 20 73 63 72 6F 6C 6C 65 72 20 6F 66` | DATA item       | `"by palette cycling, a sine scroller of"` |
| `$0735`     | `$0F36` | `F5 23 73 70 72 69 74 65 73 2C 20 73 74 61 72 73 2C 20 61 20 4D 4F 44 20 61 6E 64 20 69 74 73 20 62 61 72 73 2E`          | DATA item       | `"sprites, stars, a MOD and its bars."`    |
| `$075A`     | `$0F5B` | `F5 09 45 73 63 20 71 75 69 74 73`                                                                                        | DATA item       | `"Esc quits"`                              |
| `$0765`     | `$0F66` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$0766`     | `$0F67` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2003

| File offset | Address | Bytes                                                                                                               | Field           | Value                                    |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------- | --------------- | ---------------------------------------- |
| `$0767`     | `$0F68` | `B3 0F`                                                                                                             | Next line       | `$0FB3`                                  |
| `$0769`     | `$0F6A` | `D3 07`                                                                                                             | Line number     | 2003                                     |
| `$076B`     | `$0F6C` | `83 B2 0F`                                                                                                          | DATA            | Ends at `$0FB2`                          |
| `$076E`     | `$0F6F` | `F5 07 43 59 43 4C 49 4E 47`                                                                                        | DATA item       | `"CYCLING"`                              |
| `$0777`     | `$0F78` | `EB 00`                                                                                                             | DATA item       | 0                                        |
| `$0779`     | `$0F7A` | `F5 0F 50 61 6C 65 74 74 65 20 63 79 63 6C 69 6E 67`                                                                | DATA item       | `"Palette cycling"`                      |
| `$078A`     | `$0F8B` | `F5 24 41 20 77 61 74 65 72 66 61 6C 6C 2C 20 61 20 6C 61 6B 65 2C 20 6C 61 76 61 20 61 6E 64 20 73 74 61 72 73 3A` | DATA item       | `"A waterfall, a lake, lava and stars:"` |
| `$07B0`     | `$0FB1` | `00`                                                                                                                | DATA terminator | `$00`                                    |
| `$07B1`     | `$0FB2` | `00`                                                                                                                | Line terminator | `$00`                                    |

### Line 2004

| File offset | Address | Bytes                                                                                                                        | Field           | Value                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------- |
| `$07B2`     | `$0FB3` | `1A 10`                                                                                                                      | Next line       | `$101A`                                     |
| `$07B4`     | `$0FB5` | `D4 07`                                                                                                                      | Line number     | 2004                                        |
| `$07B6`     | `$0FB7` | `83 19 10`                                                                                                                   | DATA            | Ends at `$1019`                             |
| `$07B9`     | `$0FBA` | `F5 27 6F 6E 6C 79 20 74 68 65 20 70 61 6C 65 74 74 65 20 6D 6F 76 65 73 2C 20 34 20 72 61 6E 67 65 73 20 63 79 63 6C 65 64` | DATA item       | `"only the palette moves, 4 ranges cycled"` |
| `$07E2`     | `$0FE3` | `F5 26 62 79 20 74 68 65 20 63 61 72 64 3B 20 74 68 65 20 36 35 30 32 20 77 61 69 74 73 20 66 6F 72 20 61 20 6B 65 79 2E`    | DATA item       | `"by the card; the 6502 waits for a key."`  |
| `$080A`     | `$100B` | `F5 0B 41 20 6B 65 79 20 71 75 69 74 73`                                                                                     | DATA item       | `"A key quits"`                             |
| `$0817`     | `$1018` | `00`                                                                                                                         | DATA terminator | `$00`                                       |
| `$0818`     | `$1019` | `00`                                                                                                                         | Line terminator | `$00`                                       |

### Line 2005

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$0819`     | `$101A` | `65 10`                                                                                                                   | Next line       | `$1065`                                    |
| `$081B`     | `$101C` | `D5 07`                                                                                                                   | Line number     | 2005                                       |
| `$081D`     | `$101E` | `83 64 10`                                                                                                                | DATA            | Ends at `$1064`                            |
| `$0820`     | `$1021` | `F5 04 4B 45 59 53`                                                                                                       | DATA item       | `"KEYS"`                                   |
| `$0826`     | `$1027` | `EB 01`                                                                                                                   | DATA item       | 1                                          |
| `$0828`     | `$1029` | `F5 10 53 61 6D 70 6C 65 64 20 6B 65 79 62 6F 61 72 64`                                                                   | DATA item       | `"Sampled keyboard"`                       |
| `$083A`     | `$103B` | `F5 26 41 20 73 6F 6E 67 27 73 20 73 61 6D 70 6C 65 73 20 70 6C 61 79 65 64 20 62 79 20 74 68 65 20 6B 65 79 73 20 6F 72` | DATA item       | `"A song's samples played by the keys or"` |
| `$0862`     | `$1063` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$0863`     | `$1064` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2006

| File offset | Address | Bytes                                                                                                                        | Field           | Value                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------- |
| `$0864`     | `$1065` | `DE 10`                                                                                                                      | Next line       | `$10DE`                                     |
| `$0866`     | `$1067` | `D6 07`                                                                                                                      | Line number     | 2006                                        |
| `$0868`     | `$1069` | `83 DD 10`                                                                                                                   | DATA            | Ends at `$10DD`                             |
| `$086B`     | `$106C` | `F5 26 74 68 65 20 6D 6F 75 73 65 3A 20 38 20 76 6F 69 63 65 73 2C 20 67 6C 6F 77 69 6E 67 20 6B 65 79 73 2C 20 74 68 65`    | DATA item       | `"the mouse: 8 voices, glowing keys, the"`  |
| `$0893`     | `$1094` | `F5 27 70 69 74 63 68 20 62 65 6E 74 20 62 79 20 3C 2D 20 2D 3E 2C 20 70 61 6E 6E 65 64 20 62 79 20 74 68 65 20 6B 65 79 2E` | DATA item       | `"pitch bent by <- ->, panned by the key."` |
| `$08BC`     | `$10BD` | `F5 1D 54 61 62 3A 20 61 6E 6F 74 68 65 72 20 73 6F 75 6E 64 20 20 45 73 63 20 71 75 69 74 73`                               | DATA item       | `"Tab: another sound  Esc quits"`           |
| `$08DB`     | `$10DC` | `00`                                                                                                                         | DATA terminator | `$00`                                       |
| `$08DC`     | `$10DD` | `00`                                                                                                                         | Line terminator | `$00`                                       |

### Line 2007

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$08DD`     | `$10DE` | `2B 11`                                                                                                                | Next line       | `$112B`                                   |
| `$08DF`     | `$10E0` | `D7 07`                                                                                                                | Line number     | 2007                                      |
| `$08E1`     | `$10E2` | `83 2A 11`                                                                                                             | DATA            | Ends at `$112A`                           |
| `$08E4`     | `$10E5` | `F5 08 42 52 45 41 4B 4F 55 54`                                                                                        | DATA item       | `"BREAKOUT"`                              |
| `$08EE`     | `$10EF` | `EB 00`                                                                                                                | DATA item       | 0                                         |
| `$08F0`     | `$10F1` | `F5 0F 53 74 65 72 65 6F 20 62 72 65 61 6B 6F 75 74`                                                                   | DATA item       | `"Stereo breakout"`                       |
| `$0901`     | `$1102` | `F5 25 42 72 69 63 6B 73 20 74 65 78 74 75 72 65 64 20 62 79 20 50 41 54 38 3B 20 74 68 65 20 68 69 74 73 20 61 72 65` | DATA item       | `"Bricks textured by PAT8; the hits are"` |
| `$0928`     | `$1129` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$0929`     | `$112A` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2008

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$092A`     | `$112B` | `AA 11`                                                                                                                   | Next line       | `$11AA`                                    |
| `$092C`     | `$112D` | `D8 07`                                                                                                                   | Line number     | 2008                                       |
| `$092E`     | `$112F` | `83 A9 11`                                                                                                                | DATA            | Ends at `$11A9`                            |
| `$0931`     | `$1132` | `F5 26 74 68 65 20 63 61 72 64 27 73 20 63 6F 6C 6C 69 73 69 6F 6E 20 6D 61 73 6B 73 2C 20 65 61 63 68 20 73 6F 75 6E 64` | DATA item       | `"the card's collision masks, each sound"` |
| `$0959`     | `$115A` | `F5 26 70 61 6E 6E 65 64 20 74 6F 20 74 68 65 20 62 61 6C 6C 2C 20 70 69 74 63 68 65 64 20 62 79 20 74 68 65 20 72 6F 77` | DATA item       | `"panned to the ball, pitched by the row"` |
| `$0981`     | `$1182` | `F5 24 3C 2D 20 2D 3E 2F 6D 6F 75 73 65 20 20 53 70 61 63 65 20 73 65 72 76 65 73 20 20 45 73 63 20 71 75 69 74 73`       | DATA item       | `"<- ->/mouse  Space serves  Esc quits"`   |
| `$09A7`     | `$11A8` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$09A8`     | `$11A9` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2010

| File offset | Address | Bytes                                                                                                                        | Field           | Value                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------- |
| `$09A9`     | `$11AA` | `F8 11`                                                                                                                      | Next line       | `$11F8`                                     |
| `$09AB`     | `$11AC` | `DA 07`                                                                                                                      | Line number     | 2010                                        |
| `$09AD`     | `$11AE` | `83 F7 11`                                                                                                                   | DATA            | Ends at `$11F7`                             |
| `$09B0`     | `$11B1` | `F5 08 49 4E 56 41 44 45 52 53`                                                                                              | DATA item       | `"INVADERS"`                                |
| `$09BA`     | `$11BB` | `EB 00`                                                                                                                      | DATA item       | 0                                           |
| `$09BC`     | `$11BD` | `F5 0E 53 70 61 63 65 20 69 6E 76 61 64 65 72 73`                                                                            | DATA item       | `"Space invaders"`                          |
| `$09CC`     | `$11CD` | `F5 27 41 20 66 6F 72 6D 61 74 69 6F 6E 20 6F 66 20 32 34 20 61 6C 69 65 6E 73 20 6D 61 72 63 68 69 6E 67 20 64 6F 77 6E 2C` | DATA item       | `"A formation of 24 aliens marching down,"` |
| `$09F5`     | `$11F6` | `00`                                                                                                                         | DATA terminator | `$00`                                       |
| `$09F6`     | `$11F7` | `00`                                                                                                                         | Line terminator | `$00`                                       |

### Line 2015

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$09F7`     | `$11F8` | `66 12`                                                                                                                   | Next line       | `$1266`                                    |
| `$09F9`     | `$11FA` | `DF 07`                                                                                                                   | Line number     | 2015                                       |
| `$09FB`     | `$11FC` | `83 65 12`                                                                                                                | DATA            | Ends at `$1265`                            |
| `$09FE`     | `$11FF` | `F5 26 61 6C 6C 20 68 61 72 64 77 61 72 65 20 73 70 72 69 74 65 73 3B 20 74 68 65 20 68 69 74 73 20 61 72 65 20 74 68 65` | DATA item       | `"all hardware sprites; the hits are the"` |
| `$0A26`     | `$1227` | `F5 17 63 61 72 64 27 73 20 63 6F 6C 6C 69 73 69 6F 6E 20 6D 61 73 6B 73 2E`                                              | DATA item       | `"card's collision masks."`                |
| `$0A3F`     | `$1240` | `F5 22 3C 2D 20 2D 3E 20 6D 6F 76 65 20 20 53 70 61 63 65 20 66 69 72 65 73 20 20 45 73 63 20 71 75 69 74 73`             | DATA item       | `"<- -> move  Space fires  Esc quits"`     |
| `$0A63`     | `$1264` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$0A64`     | `$1265` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2016

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$0A65`     | `$1266` | `A7 12`                                                                                                                   | Next line       | `$12A7`                                    |
| `$0A67`     | `$1268` | `E0 07`                                                                                                                   | Line number     | 2016                                       |
| `$0A69`     | `$126A` | `83 A6 12`                                                                                                                | DATA            | Ends at `$12A6`                            |
| `$0A6C`     | `$126D` | `F5 05 50 41 49 4E 54`                                                                                                    | DATA item       | `"PAINT"`                                  |
| `$0A73`     | `$1274` | `EB 00`                                                                                                                   | DATA item       | 0                                          |
| `$0A75`     | `$1276` | `F5 05 50 61 69 6E 74`                                                                                                    | DATA item       | `"Paint"`                                  |
| `$0A7C`     | `$127D` | `F5 26 41 20 70 61 69 6E 74 20 70 72 6F 67 72 61 6D 20 77 69 74 68 20 74 68 65 20 6D 6F 75 73 65 3A 20 50 41 54 38 27 73` | DATA item       | `"A paint program with the mouse: PAT8's"` |
| `$0AA4`     | `$12A5` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$0AA5`     | `$12A6` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2017

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$0AA6`     | `$12A7` | `14 13`                                                                                                                | Next line       | `$1314`                                   |
| `$0AA8`     | `$12A9` | `E1 07`                                                                                                                | Line number     | 2017                                      |
| `$0AAA`     | `$12AB` | `83 13 13`                                                                                                             | DATA            | Ends at `$1313`                           |
| `$0AAD`     | `$12AE` | `F5 25 66 69 6C 6C 20 70 61 74 74 65 72 6E 73 2C 20 43 4F 50 59 20 58 4F 52 20 72 75 62 62 65 72 20 62 61 6E 64 73 2C` | DATA item       | `"fill patterns, COPY XOR rubber bands,"` |
| `$0AD4`     | `$12D5` | `F5 23 46 49 4C 4C 65 64 20 73 74 72 6F 6B 65 73 2E 20 31 2D 34 20 74 6F 6F 6C 73 20 20 43 20 63 6C 65 61 72 73`       | DATA item       | `"FILLed strokes. 1-4 tools  C clears"`   |
| `$0AF9`     | `$12FA` | `F5 16 42 20 70 61 70 65 72 3D 70 65 6E 20 20 45 73 63 20 71 75 69 74 73`                                              | DATA item       | `"B paper=pen  Esc quits"`                |
| `$0B11`     | `$1312` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$0B12`     | `$1313` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2020

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$0B13`     | `$1314` | `5F 13`                                                                                                                   | Next line       | `$135F`                                    |
| `$0B15`     | `$1316` | `E4 07`                                                                                                                   | Line number     | 2020                                       |
| `$0B17`     | `$1318` | `83 5E 13`                                                                                                                | DATA            | Ends at `$135E`                            |
| `$0B1A`     | `$131B` | `F5 0A 50 4C 41 54 46 4F 52 4D 45 52`                                                                                     | DATA item       | `"PLATFORMER"`                             |
| `$0B26`     | `$1327` | `EB 00`                                                                                                                   | DATA item       | 0                                          |
| `$0B28`     | `$1329` | `F5 0A 50 6C 61 74 66 6F 72 6D 65 72`                                                                                     | DATA item       | `"Platformer"`                             |
| `$0B34`     | `$1335` | `F5 26 41 20 6C 65 76 65 6C 20 38 20 73 63 72 65 65 6E 73 20 77 69 64 65 20 73 63 72 6F 6C 6C 65 64 20 62 79 20 74 68 65` | DATA item       | `"A level 8 screens wide scrolled by the"` |
| `$0B5C`     | `$135D` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$0B5D`     | `$135E` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2025

| File offset | Address | Bytes                                                                                                                        | Field           | Value                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------- |
| `$0B5E`     | `$135F` | `C7 13`                                                                                                                      | Next line       | `$13C7`                                     |
| `$0B60`     | `$1361` | `E9 07`                                                                                                                      | Line number     | 2025                                        |
| `$0B62`     | `$1363` | `83 C6 13`                                                                                                                   | DATA            | Ends at `$13C6`                             |
| `$0B65`     | `$1366` | `F5 27 63 61 72 64 20 28 44 49 53 50 4C 41 59 29 3A 20 61 20 68 65 72 6F 2C 20 62 6C 6F 62 73 20 74 6F 20 73 74 6F 6D 70 2C` | DATA item       | `"card (DISPLAY): a hero, blobs to stomp,"` |
| `$0B8E`     | `$138F` | `F5 11 3F 20 62 6C 6F 63 6B 73 20 74 6F 20 62 75 6D 70 2E`                                                                   | DATA item       | `"? blocks to bump."`                       |
| `$0BA1`     | `$13A2` | `F5 21 3C 2D 20 2D 3E 20 72 75 6E 20 20 53 70 61 63 65 20 6A 75 6D 70 73 20 20 45 73 63 20 71 75 69 74 73`                   | DATA item       | `"<- -> run  Space jumps  Esc quits"`       |
| `$0BC4`     | `$13C5` | `00`                                                                                                                         | DATA terminator | `$00`                                       |
| `$0BC5`     | `$13C6` | `00`                                                                                                                         | Line terminator | `$00`                                       |

### Line 2030

| File offset | Address | Bytes                                                                                                                        | Field           | Value                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------- |
| `$0BC6`     | `$13C7` | `11 14`                                                                                                                      | Next line       | `$1411`                                     |
| `$0BC8`     | `$13C9` | `EE 07`                                                                                                                      | Line number     | 2030                                        |
| `$0BCA`     | `$13CB` | `83 10 14`                                                                                                                   | DATA            | Ends at `$1410`                             |
| `$0BCD`     | `$13CE` | `F5 04 57 41 4C 4B`                                                                                                          | DATA item       | `"WALK"`                                    |
| `$0BD3`     | `$13D4` | `EB 00`                                                                                                                      | DATA item       | 0                                           |
| `$0BD5`     | `$13D6` | `F5 0E 57 61 6C 6B 69 6E 67 20 73 70 72 69 74 65`                                                                            | DATA item       | `"Walking sprite"`                          |
| `$0BE5`     | `$13E6` | `F5 27 41 20 63 68 61 72 61 63 74 65 72 20 77 61 6C 6B 69 6E 67 3A 20 61 20 73 70 72 69 74 65 20 61 6E 69 6D 61 74 65 64 2C` | DATA item       | `"A character walking: a sprite animated,"` |
| `$0C0E`     | `$140F` | `00`                                                                                                                         | DATA terminator | `$00`                                       |
| `$0C0F`     | `$1410` | `00`                                                                                                                         | Line terminator | `$00`                                       |

### Line 2035

| File offset | Address | Bytes                                                                                                         | Field           | Value                                  |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------- | --------------- | -------------------------------------- |
| `$0C10`     | `$1411` | `75 14`                                                                                                       | Next line       | `$1475`                                |
| `$0C12`     | `$1413` | `F3 07`                                                                                                       | Line number     | 2035                                   |
| `$0C14`     | `$1415` | `83 74 14`                                                                                                    | DATA            | Ends at `$1474`                        |
| `$0C17`     | `$1418` | `F5 22 66 6C 69 70 70 65 64 2C 20 64 72 61 77 6E 20 62 65 68 69 6E 64 20 61 20 74 72 65 65 20 61 6E 64 20 61` | DATA item       | `"flipped, drawn behind a tree and a"` |
| `$0C3B`     | `$143C` | `F5 13 72 6F 63 6B 20 6F 66 20 74 68 65 20 62 69 74 6D 61 70 2E`                                              | DATA item       | `"rock of the bitmap."`                |
| `$0C50`     | `$1451` | `F5 20 48 6F 6C 64 20 3C 2D 20 6F 72 20 2D 3E 20 74 6F 20 77 61 6C 6B 20 20 45 73 63 20 71 75 69 74 73`       | DATA item       | `"Hold <- or -> to walk  Esc quits"`   |
| `$0C72`     | `$1473` | `00`                                                                                                          | DATA terminator | `$00`                                  |
| `$0C73`     | `$1474` | `00`                                                                                                          | Line terminator | `$00`                                  |

### Line 2040

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$0C74`     | `$1475` | `C4 14`                                                                                                          | Next line       | `$14C4`                                 |
| `$0C76`     | `$1477` | `F8 07`                                                                                                          | Line number     | 2040                                    |
| `$0C78`     | `$1479` | `83 C3 14`                                                                                                       | DATA            | Ends at `$14C3`                         |
| `$0C7B`     | `$147C` | `F5 0A 43 4F 4C 4C 49 53 49 4F 4E 53`                                                                            | DATA item       | `"COLLISIONS"`                          |
| `$0C87`     | `$1488` | `EB 00`                                                                                                          | DATA item       | 0                                       |
| `$0C89`     | `$148A` | `F5 11 53 70 72 69 74 65 20 63 6F 6C 6C 69 73 69 6F 6E 73`                                                       | DATA item       | `"Sprite collisions"`                   |
| `$0C9C`     | `$149D` | `F5 23 38 20 62 61 6C 6C 73 20 62 6F 75 6E 63 69 6E 67 20 61 63 72 6F 73 73 20 62 6C 6F 63 6B 73 3A 20 74 68 65` | DATA item       | `"8 balls bouncing across blocks: the"` |
| `$0CC1`     | `$14C2` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$0CC2`     | `$14C3` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2045

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$0CC3`     | `$14C4` | `22 15`                                                                                                                   | Next line       | `$1522`                                    |
| `$0CC5`     | `$14C6` | `FD 07`                                                                                                                   | Line number     | 2045                                       |
| `$0CC7`     | `$14C8` | `83 21 15`                                                                                                                | DATA            | Ends at `$1521`                            |
| `$0CCA`     | `$14CB` | `F5 26 70 61 6E 65 6C 20 6C 69 67 68 74 73 20 74 68 65 20 63 6F 6C 6C 69 73 69 6F 6E 20 62 69 74 73 2C 20 77 68 69 74 65` | DATA item       | `"panel lights the collision bits, white"` |
| `$0CF2`     | `$14F3` | `F5 1B 61 20 62 61 6C 6C 20 68 69 74 2C 20 72 65 64 20 74 68 65 20 62 69 74 6D 61 70 2E`                                  | DATA item       | `"a ball hit, red the bitmap."`            |
| `$0D0F`     | `$1510` | `F5 0E 41 20 6B 65 79 20 73 74 6F 70 73 20 69 74`                                                                         | DATA item       | `"A key stops it"`                         |
| `$0D1F`     | `$1520` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$0D20`     | `$1521` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2050

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$0D21`     | `$1522` | `68 15`                                                                                                          | Next line       | `$1568`                                 |
| `$0D23`     | `$1524` | `02 08`                                                                                                          | Line number     | 2050                                    |
| `$0D25`     | `$1526` | `83 67 15`                                                                                                       | DATA            | Ends at `$1567`                         |
| `$0D28`     | `$1529` | `F5 06 45 58 50 41 4E 44`                                                                                        | DATA item       | `"EXPAND"`                              |
| `$0D30`     | `$1531` | `EB 00`                                                                                                          | DATA item       | 0                                       |
| `$0D32`     | `$1533` | `F5 0C 31 62 70 70 20 74 6F 20 38 62 70 70`                                                                      | DATA item       | `"1bpp to 8bpp"`                        |
| `$0D40`     | `$1541` | `F5 23 45 58 50 41 4E 44 3A 20 61 20 31 62 70 70 20 66 72 61 6D 65 20 66 72 6F 6D 20 74 68 65 20 2F 2F 65 27 73` | DATA item       | `"EXPAND: a 1bpp frame from the //e's"` |
| `$0D65`     | `$1566` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$0D66`     | `$1567` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2055

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$0D67`     | `$1568` | `CA 15`                                                                                                                | Next line       | `$15CA`                                   |
| `$0D69`     | `$156A` | `07 08`                                                                                                                | Line number     | 2055                                      |
| `$0D6B`     | `$156C` | `83 C9 15`                                                                                                             | DATA            | Ends at `$15C9`                           |
| `$0D6E`     | `$156F` | `F5 25 6D 65 6D 6F 72 79 20 74 6F 20 38 62 70 70 20 69 6E 20 56 52 41 4D 2C 20 61 20 74 65 78 74 20 69 6E 20 74 68 65` | DATA item       | `"memory to 8bpp in VRAM, a text in the"` |
| `$0D95`     | `$1596` | `F5 1E 63 61 72 64 27 73 20 52 4F 4D 20 66 6F 6E 74 2C 20 69 6E 20 33 32 30 78 32 30 30 78 38 2E`                      | DATA item       | `"card's ROM font, in 320x200x8."`        |
| `$0DB5`     | `$15B6` | `F5 10 41 20 6B 65 79 20 63 6F 6D 65 73 20 62 61 63 6B`                                                                | DATA item       | `"A key comes back"`                      |
| `$0DC7`     | `$15C8` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$0DC8`     | `$15C9` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2080

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$0DC9`     | `$15CA` | `0D 16`                                                                                                          | Next line       | `$160D`                                 |
| `$0DCB`     | `$15CC` | `20 08`                                                                                                          | Line number     | 2080                                    |
| `$0DCD`     | `$15CE` | `83 0C 16`                                                                                                       | DATA            | Ends at `$160C`                         |
| `$0DD0`     | `$15D1` | `F5 05 46 4F 4E 54 53`                                                                                           | DATA item       | `"FONTS"`                               |
| `$0DD7`     | `$15D8` | `EB 00`                                                                                                          | DATA item       | 0                                       |
| `$0DD9`     | `$15DA` | `F5 0A 46 6F 75 72 20 66 6F 6E 74 73`                                                                            | DATA item       | `"Four fonts"`                          |
| `$0DE5`     | `$15E6` | `F5 23 46 6F 75 72 20 66 6F 6E 74 73 20 73 77 69 74 63 68 65 64 20 62 79 20 61 20 6B 65 79 3A 20 30 20 74 68 65` | DATA item       | `"Four fonts switched by a key: 0 the"` |
| `$0E0A`     | `$160B` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$0E0B`     | `$160C` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2085

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$0E0C`     | `$160D` | `70 16`                                                                                                          | Next line       | `$1670`                                 |
| `$0E0E`     | `$160F` | `25 08`                                                                                                          | Line number     | 2085                                    |
| `$0E10`     | `$1611` | `83 6F 16`                                                                                                       | DATA            | Ends at `$166F`                         |
| `$0E13`     | `$1614` | `F5 23 52 4F 4D 27 73 2C 20 31 2D 33 20 42 6F 73 73 2C 20 50 69 78 65 6C 6F 6E 2C 20 74 68 65 20 64 65 62 75 67` | DATA item       | `"ROM's, 1-3 Boss, Pixelon, the debug"` |
| `$0E38`     | `$1639` | `F5 20 62 61 72 27 73 2E 20 45 73 63 20 71 75 69 74 73 20 28 74 68 65 20 66 6F 6E 74 20 6B 65 70 74 3B`          | DATA item       | `"bar's. Esc quits (the font kept;"`    |
| `$0E5A`     | `$165B` | `F5 11 52 65 73 65 74 3A 20 74 68 65 20 52 4F 4D 27 73 29`                                                       | DATA item       | `"Reset: the ROM's)"`                   |
| `$0E6D`     | `$166E` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$0E6E`     | `$166F` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2090

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$0E6F`     | `$1670` | `BF 16`                                                                                                                | Next line       | `$16BF`                                   |
| `$0E71`     | `$1672` | `2A 08`                                                                                                                | Line number     | 2090                                      |
| `$0E73`     | `$1674` | `83 BE 16`                                                                                                             | DATA            | Ends at `$16BE`                           |
| `$0E76`     | `$1677` | `F5 0B 53 43 52 4F 4C 4C 2E 54 45 58 54`                                                                               | DATA item       | `"SCROLL.TEXT"`                           |
| `$0E83`     | `$1684` | `EB 00`                                                                                                                | DATA item       | 0                                         |
| `$0E85`     | `$1686` | `F5 0E 53 63 72 6F 6C 6C 69 6E 67 20 74 65 78 74`                                                                      | DATA item       | `"Scrolling text"`                        |
| `$0E95`     | `$1696` | `F5 25 54 68 65 20 74 65 78 74 20 73 63 72 65 65 6E 20 73 63 72 6F 6C 6C 65 64 20 62 79 20 74 68 65 20 63 61 72 64 2C` | DATA item       | `"The text screen scrolled by the card,"` |
| `$0EBC`     | `$16BD` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$0EBD`     | `$16BE` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2095

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$0EBE`     | `$16BF` | `14 17`                                                                                                          | Next line       | `$1714`                                 |
| `$0EC0`     | `$16C1` | `2F 08`                                                                                                          | Line number     | 2095                                    |
| `$0EC2`     | `$16C3` | `83 13 17`                                                                                                       | DATA            | Ends at `$1713`                         |
| `$0EC5`     | `$16C6` | `F5 23 61 20 64 6F 74 20 61 74 20 61 20 74 69 6D 65 2C 20 61 6E 79 20 77 61 79 2C 20 77 72 61 70 70 69 6E 67 2E` | DATA item       | `"a dot at a time, any way, wrapping."` |
| `$0EEA`     | `$16EB` | `F5 00`                                                                                                          | DATA item       | `""`                                    |
| `$0EEC`     | `$16ED` | `F5 23 41 72 72 6F 77 73 20 70 75 73 68 20 20 53 70 61 63 65 20 73 74 6F 70 73 20 20 45 73 63 20 71 75 69 74 73` | DATA item       | `"Arrows push  Space stops  Esc quits"` |
| `$0F11`     | `$1712` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$0F12`     | `$1713` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2100

| File offset | Address | Bytes                                                                                                         | Field           | Value                                  |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------- | --------------- | -------------------------------------- |
| `$0F13`     | `$1714` | `5E 17`                                                                                                       | Next line       | `$175E`                                |
| `$0F15`     | `$1716` | `34 08`                                                                                                       | Line number     | 2100                                   |
| `$0F17`     | `$1718` | `83 5D 17`                                                                                                    | DATA            | Ends at `$175D`                        |
| `$0F1A`     | `$171B` | `F5 0A 53 43 52 4F 4C 4C 2E 4C 4F 47`                                                                         | DATA item       | `"SCROLL.LOG"`                         |
| `$0F26`     | `$1727` | `EB 00`                                                                                                       | DATA item       | 0                                      |
| `$0F28`     | `$1729` | `F5 0D 53 63 72 6F 6C 6C 69 6E 67 20 6C 6F 67`                                                                | DATA item       | `"Scrolling log"`                      |
| `$0F37`     | `$1738` | `F5 22 41 20 6C 6F 67 20 77 69 6E 64 6F 77 20 73 63 72 6F 6C 6C 69 6E 67 20 75 70 20 61 73 20 6C 69 6E 65 73` | DATA item       | `"A log window scrolling up as lines"` |
| `$0F5B`     | `$175C` | `00`                                                                                                          | DATA terminator | `$00`                                  |
| `$0F5C`     | `$175D` | `00`                                                                                                          | Line terminator | `$00`                                  |

### Line 2105

| File offset | Address | Bytes                                                                                                                        | Field           | Value                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------- |
| `$0F5D`     | `$175E` | `B3 17`                                                                                                                      | Next line       | `$17B3`                                     |
| `$0F5F`     | `$1760` | `39 08`                                                                                                                      | Line number     | 2105                                        |
| `$0F61`     | `$1762` | `83 B2 17`                                                                                                                   | DATA            | Ends at `$17B2`                             |
| `$0F64`     | `$1765` | `F5 27 61 72 72 69 76 65 3A 20 61 20 72 69 6E 67 20 6F 66 20 56 52 41 4D 2C 20 6E 6F 74 68 69 6E 67 20 63 6F 70 69 65 64 2E` | DATA item       | `"arrive: a ring of VRAM, nothing copied."` |
| `$0F8D`     | `$178E` | `F5 00`                                                                                                                      | DATA item       | `""`                                        |
| `$0F8F`     | `$1790` | `F5 1F 53 70 61 63 65 3A 20 61 20 62 75 72 73 74 20 6F 66 20 32 30 20 20 45 73 63 20 71 75 69 74 73`                         | DATA item       | `"Space: a burst of 20  Esc quits"`         |
| `$0FB0`     | `$17B1` | `00`                                                                                                                         | DATA terminator | `$00`                                       |
| `$0FB1`     | `$17B2` | `00`                                                                                                                         | Line terminator | `$00`                                       |

### Line 2110

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$0FB2`     | `$17B3` | `0B 18`                                                                                                                | Next line       | `$180B`                                   |
| `$0FB4`     | `$17B5` | `3E 08`                                                                                                                | Line number     | 2110                                      |
| `$0FB6`     | `$17B7` | `83 0A 18`                                                                                                             | DATA            | Ends at `$180A`                           |
| `$0FB9`     | `$17BA` | `F5 0F 53 43 52 4F 4C 4C 2E 4C 4F 47 2E 54 45 58 54`                                                                   | DATA item       | `"SCROLL.LOG.TEXT"`                       |
| `$0FCA`     | `$17CB` | `EB 00`                                                                                                                | DATA item       | 0                                         |
| `$0FCC`     | `$17CD` | `F5 13 53 63 72 6F 6C 6C 69 6E 67 20 6C 6F 67 2C 20 74 65 78 74`                                                       | DATA item       | `"Scrolling log, text"`                   |
| `$0FE1`     | `$17E2` | `F5 25 54 68 65 20 6C 6F 67 20 69 6E 20 74 68 65 20 2F 2F 65 27 73 20 74 65 78 74 2C 20 61 20 64 6F 74 20 61 74 20 61` | DATA item       | `"The log in the //e's text, a dot at a"` |
| `$1008`     | `$1809` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$1009`     | `$180A` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2115

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$100A`     | `$180B` | `7F 18`                                                                                                                | Next line       | `$187F`                                   |
| `$100C`     | `$180D` | `43 08`                                                                                                                | Line number     | 2115                                      |
| `$100E`     | `$180F` | `83 7E 18`                                                                                                             | DATA            | Ends at `$187E`                           |
| `$1011`     | `$1812` | `F5 25 74 69 6D 65 3A 20 74 68 65 20 72 6F 77 20 68 61 6C 66 20 69 6E 2C 20 68 61 6C 66 20 6F 75 74 20 64 72 61 77 6E` | DATA item       | `"time: the row half in, half out drawn"` |
| `$1038`     | `$1839` | `F5 21 69 6E 20 73 6F 66 74 20 63 68 61 72 61 63 74 65 72 73 20 6F 66 20 61 20 52 41 4D 20 66 6F 6E 74 2E`             | DATA item       | `"in soft characters of a RAM font."`     |
| `$105B`     | `$185C` | `F5 1F 53 70 61 63 65 3A 20 61 20 62 75 72 73 74 20 6F 66 20 32 30 20 20 45 73 63 20 71 75 69 74 73`                   | DATA item       | `"Space: a burst of 20  Esc quits"`       |
| `$107C`     | `$187D` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$107D`     | `$187E` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2120

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$107E`     | `$187F` | `D2 18`                                                                                                                | Next line       | `$18D2`                                   |
| `$1080`     | `$1881` | `48 08`                                                                                                                | Line number     | 2120                                      |
| `$1082`     | `$1883` | `83 D1 18`                                                                                                             | DATA            | Ends at `$18D1`                           |
| `$1085`     | `$1886` | `F5 0A 43 4F 4C 4F 55 52 53 2E 34 30`                                                                                  | DATA item       | `"COLOURS.40"`                            |
| `$1091`     | `$1892` | `EB 01`                                                                                                                | DATA item       | 1                                         |
| `$1093`     | `$1894` | `F5 13 43 6F 6C 6F 75 72 73 2C 20 34 30 20 63 6F 6C 75 6D 6E 73`                                                       | DATA item       | `"Colours, 40 columns"`                   |
| `$10A8`     | `$18A9` | `F5 25 54 68 65 20 63 61 72 64 27 73 20 63 6F 6E 73 6F 6C 65 3A 20 74 68 65 20 2F 2F 65 27 73 20 74 65 78 74 20 69 6E` | DATA item       | `"The card's console: the //e's text in"` |
| `$10CF`     | `$18D0` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$10D0`     | `$18D1` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2125

| File offset | Address | Bytes                                                                                                               | Field           | Value                                    |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------- | --------------- | ---------------------------------------- |
| `$10D1`     | `$18D2` | `36 19`                                                                                                             | Next line       | `$1936`                                  |
| `$10D3`     | `$18D4` | `4D 08`                                                                                                             | Line number     | 2125                                     |
| `$10D5`     | `$18D6` | `83 35 19`                                                                                                          | DATA            | Ends at `$1935`                          |
| `$10D8`     | `$18D9` | `F5 24 31 36 20 63 6F 6C 6F 75 72 73 2C 20 61 20 70 65 6E 20 61 6E 64 20 61 20 62 61 63 6B 67 72 6F 75 6E 64 20 61` | DATA item       | `"16 colours, a pen and a background a"` |
| `$10FE`     | `$18FF` | `F5 1C 63 65 6C 6C 2E 20 49 74 20 65 6E 64 73 20 61 74 20 74 68 65 20 70 72 6F 6D 70 74 3A`                         | DATA item       | `"cell. It ends at the prompt:"`         |
| `$111C`     | `$191D` | `F5 15 52 55 4E 20 44 45 4D 4F 20 74 6F 20 63 6F 6D 65 20 62 61 63 6B`                                              | DATA item       | `"RUN DEMO to come back"`                |
| `$1133`     | `$1934` | `00`                                                                                                                | DATA terminator | `$00`                                    |
| `$1134`     | `$1935` | `00`                                                                                                                | Line terminator | `$00`                                    |

### Line 2130

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$1135`     | `$1936` | `89 19`                                                                                                                | Next line       | `$1989`                                   |
| `$1137`     | `$1938` | `52 08`                                                                                                                | Line number     | 2130                                      |
| `$1139`     | `$193A` | `83 88 19`                                                                                                             | DATA            | Ends at `$1988`                           |
| `$113C`     | `$193D` | `F5 0A 43 4F 4C 4F 55 52 53 2E 38 30`                                                                                  | DATA item       | `"COLOURS.80"`                            |
| `$1148`     | `$1949` | `EB 01`                                                                                                                | DATA item       | 1                                         |
| `$114A`     | `$194B` | `F5 13 43 6F 6C 6F 75 72 73 2C 20 38 30 20 63 6F 6C 75 6D 6E 73`                                                       | DATA item       | `"Colours, 80 columns"`                   |
| `$115F`     | `$1960` | `F5 25 54 68 65 20 63 61 72 64 27 73 20 63 6F 6E 73 6F 6C 65 20 69 6E 20 38 30 20 63 6F 6C 75 6D 6E 73 3A 20 61 6C 6C` | DATA item       | `"The card's console in 80 columns: all"` |
| `$1186`     | `$1987` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$1187`     | `$1988` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2135

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$1188`     | `$1989` | `DE 19`                                                                                                                   | Next line       | `$19DE`                                    |
| `$118A`     | `$198B` | `57 08`                                                                                                                   | Line number     | 2135                                       |
| `$118C`     | `$198D` | `83 DD 19`                                                                                                                | DATA            | Ends at `$19DD`                            |
| `$118F`     | `$1990` | `F5 26 74 68 65 20 70 65 6E 20 2F 20 62 61 63 6B 67 72 6F 75 6E 64 20 70 61 69 72 73 2E 20 49 74 20 65 6E 64 73 20 61 74` | DATA item       | `"the pen / background pairs. It ends at"` |
| `$11B7`     | `$19B8` | `F5 0B 74 68 65 20 70 72 6F 6D 70 74 3A`                                                                                  | DATA item       | `"the prompt:"`                            |
| `$11C4`     | `$19C5` | `F5 15 52 55 4E 20 44 45 4D 4F 20 74 6F 20 63 6F 6D 65 20 62 61 63 6B`                                                    | DATA item       | `"RUN DEMO to come back"`                  |
| `$11DB`     | `$19DC` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$11DC`     | `$19DD` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2140

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$11DD`     | `$19DE` | `28 1A`                                                                                                          | Next line       | `$1A28`                                 |
| `$11DF`     | `$19E0` | `5C 08`                                                                                                          | Line number     | 2140                                    |
| `$11E1`     | `$19E2` | `83 27 1A`                                                                                                       | DATA            | Ends at `$1A27`                         |
| `$11E4`     | `$19E5` | `F5 09 49 4D 55 2E 54 49 4D 45 52`                                                                               | DATA item       | `"IMU.TIMER"`                           |
| `$11EF`     | `$19F0` | `EB 00`                                                                                                          | DATA item       | 0                                       |
| `$11F1`     | `$19F2` | `F5 0D 56 65 63 74 6F 72 65 64 20 49 52 51 73`                                                                   | DATA item       | `"Vectored IRQs"`                       |
| `$1200`     | `$1A01` | `F5 23 54 68 65 20 49 4D 55 27 73 20 74 69 6D 65 72 20 74 69 63 6B 73 20 65 76 65 72 79 20 73 65 63 6F 6E 64 3B` | DATA item       | `"The IMU's timer ticks every second;"` |
| `$1225`     | `$1A26` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$1226`     | `$1A27` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2145

| File offset | Address | Bytes                                                                                                         | Field           | Value                                  |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------- | --------------- | -------------------------------------- |
| `$1227`     | `$1A28` | `86 1A`                                                                                                       | Next line       | `$1A86`                                |
| `$1229`     | `$1A2A` | `61 08`                                                                                                       | Line number     | 2145                                   |
| `$122B`     | `$1A2C` | `83 85 1A`                                                                                                    | DATA            | Ends at `$1A85`                        |
| `$122E`     | `$1A2F` | `F5 22 69 74 73 20 68 61 6E 64 6C 65 72 20 63 6F 75 6E 74 73 20 74 68 65 6D 20 61 74 20 74 68 65 20 74 6F 70` | DATA item       | `"its handler counts them at the top"` |
| `$1252`     | `$1A53` | `F5 1F 72 69 67 68 74 20 6F 66 20 74 68 65 20 73 63 72 65 65 6E 2C 20 6F 6E 20 61 6E 64 20 6F 6E 2E`          | DATA item       | `"right of the screen, on and on."`    |
| `$1273`     | `$1A74` | `F5 0E 52 65 73 65 74 20 73 74 6F 70 73 20 69 74`                                                             | DATA item       | `"Reset stops it"`                     |
| `$1283`     | `$1A84` | `00`                                                                                                          | DATA terminator | `$00`                                  |
| `$1284`     | `$1A85` | `00`                                                                                                          | Line terminator | `$00`                                  |

### Line 2150

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$1285`     | `$1A86` | `CC 1A`                                                                                                          | Next line       | `$1ACC`                                 |
| `$1287`     | `$1A88` | `66 08`                                                                                                          | Line number     | 2150                                    |
| `$1289`     | `$1A8A` | `83 CB 1A`                                                                                                       | DATA            | Ends at `$1ACB`                         |
| `$128C`     | `$1A8D` | `F5 08 50 4C 41 59 2E 4D 4F 44`                                                                                  | DATA item       | `"PLAY.MOD"`                            |
| `$1296`     | `$1A97` | `EB 02`                                                                                                          | DATA item       | 2                                       |
| `$1298`     | `$1A99` | `F5 0A 4D 4F 44 20 70 6C 61 79 65 72`                                                                            | DATA item       | `"MOD player"`                          |
| `$12A4`     | `$1AA5` | `F5 23 54 68 65 20 73 6F 75 6E 64 20 63 61 72 64 27 73 20 4D 4F 44 20 70 6C 61 79 65 72 20 61 6E 64 20 69 74 73` | DATA item       | `"The sound card's MOD player and its"` |
| `$12C9`     | `$1ACA` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$12CA`     | `$1ACB` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2155

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$12CB`     | `$1ACC` | `00 00`                                                                                                                   | Next line       | `$0000` (last line)                        |
| `$12CD`     | `$1ACE` | `6B 08`                                                                                                                   | Line number     | 2155                                       |
| `$12CF`     | `$1AD0` | `83 35 1B`                                                                                                                | DATA            | Ends at `$1B35`                            |
| `$12D2`     | `$1AD3` | `F5 26 74 72 61 63 6B 65 72 20 76 69 65 77 3A 20 6F 70 65 6E 20 61 20 73 6F 6E 67 20 6F 66 20 74 68 65 20 53 4F 4E 47 53` | DATA item       | `"tracker view: open a song of the SONGS"` |
| `$12FA`     | `$1AFB` | `F5 20 66 6F 6C 64 65 72 2E 20 49 74 20 65 6E 64 73 20 69 6E 20 69 74 73 20 6F 77 6E 20 6D 65 6E 75 3A`                   | DATA item       | `"folder. It ends in its own menu:"`       |
| `$131C`     | `$1B1D` | `F5 15 52 55 4E 20 44 45 4D 4F 20 74 6F 20 63 6F 6D 65 20 62 61 63 6B`                                                    | DATA item       | `"RUN DEMO to come back"`                  |
| `$1333`     | `$1B34` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$1334`     | `$1B35` | `00`                                                                                                                      | Line terminator | `$00`                                      |
