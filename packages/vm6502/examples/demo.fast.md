# Applesoft2 fast-form program

Load address `$2044` · 4893 bytes · 86 lines · 36 DATA statements

## Header

| File offset | Address | Bytes   | Field                      | Value     |
| ----------- | ------- | ------- | -------------------------- | --------- |
| `$0000`     | `$2044` | `A2 03` | Magic / version            | `$A2` / 3 |
| `$0002`     | `$2046` | `40 21` | First line                 | `$2140`   |
| `$0004`     | `$2048` | `AE 20` | DATA table                 | `$20AE`   |
| `$0006`     | `$204A` | `55 20` | Variable declaration table | `$2055`   |
| `$0008`     | `$204C` | `0D`    | REAL slots                 | 13        |
| `$0009`     | `$204D` | `00`    | INT slots                  | 0         |
| `$000A`     | `$204E` | `05`    | STR slots                  | 5         |
| `$000B`     | `$204F` | `01`    | REAL array slots           | 1         |
| `$000C`     | `$2050` | `00`    | INT array slots            | 0         |
| `$000D`     | `$2051` | `03`    | STR array slots            | 3         |
| `$000E`     | `$2052` | `00`    | FN slots                   | 0         |
| `$000F`     | `$2053` | `61 33` | Program end (exclusive)    | `$3361`   |

## Variable declarations

| File offset | Address | Bytes         | Field      | Value         |
| ----------- | ------- | ------------- | ---------- | ------------- |
| `$0011`     | `$2055` | `00 53 00 00` | REAL       | `S`, slot 0   |
| `$0015`     | `$2059` | `00 49 00 01` | REAL       | `I`, slot 1   |
| `$0019`     | `$205D` | `00 4E 00 02` | REAL       | `N`, slot 2   |
| `$001D`     | `$2061` | `00 4B 00 03` | REAL       | `K`, slot 3   |
| `$0021`     | `$2065` | `00 53 4C 04` | REAL       | `SL`, slot 4  |
| `$0025`     | `$2069` | `00 42 00 05` | REAL       | `B`, slot 5   |
| `$0029`     | `$206D` | `00 4F 00 06` | REAL       | `O`, slot 6   |
| `$002D`     | `$2071` | `00 4A 00 07` | REAL       | `J`, slot 7   |
| `$0031`     | `$2075` | `00 45 00 08` | REAL       | `E`, slot 8   |
| `$0035`     | `$2079` | `00 43 4F 09` | REAL       | `CO`, slot 9  |
| `$0039`     | `$207D` | `00 56 43 0A` | REAL       | `VC`, slot 10 |
| `$003D`     | `$2081` | `00 54 42 0B` | REAL       | `TB`, slot 11 |
| `$0041`     | `$2085` | `00 4B 42 0C` | REAL       | `KB`, slot 12 |
| `$0045`     | `$2089` | `02 44 00 00` | STR        | `D$`, slot 0  |
| `$0049`     | `$208D` | `02 50 00 01` | STR        | `P$`, slot 1  |
| `$004D`     | `$2091` | `02 56 00 02` | STR        | `V$`, slot 2  |
| `$0051`     | `$2095` | `02 4B 00 03` | STR        | `K$`, slot 3  |
| `$0055`     | `$2099` | `02 43 52 04` | STR        | `CR$`, slot 4 |
| `$0059`     | `$209D` | `03 4B 00 00` | REAL array | `K`, slot 0   |
| `$005D`     | `$20A1` | `05 46 00 00` | STR array  | `F$`, slot 0  |
| `$0061`     | `$20A5` | `05 54 00 01` | STR array  | `T$`, slot 1  |
| `$0065`     | `$20A9` | `05 4C 00 02` | STR array  | `L$`, slot 2  |
| `$0069`     | `$20AD` | `FF`          | Terminator | `$FF`         |

## DATA table

| File offset | Address | Bytes         | Field        | Value                                                      |
| ----------- | ------- | ------------- | ------------ | ---------------------------------------------------------- |
| `$006A`     | `$20AE` | `EF 26 D1 07` | DATA pointer | `$26EF` (file offset `$06AB`), line 2001, token at `$26EC` |
| `$006E`     | `$20B2` | `39 27 D2 07` | DATA pointer | `$2739` (file offset `$06F5`), line 2002, token at `$2736` |
| `$0072`     | `$20B6` | `9A 27 D3 07` | DATA pointer | `$279A` (file offset `$0756`), line 2003, token at `$2797` |
| `$0076`     | `$20BA` | `E5 27 D4 07` | DATA pointer | `$27E5` (file offset `$07A1`), line 2004, token at `$27E2` |
| `$007A`     | `$20BE` | `4C 28 D5 07` | DATA pointer | `$284C` (file offset `$0808`), line 2005, token at `$2849` |
| `$007E`     | `$20C2` | `97 28 D6 07` | DATA pointer | `$2897` (file offset `$0853`), line 2006, token at `$2894` |
| `$0082`     | `$20C6` | `10 29 D7 07` | DATA pointer | `$2910` (file offset `$08CC`), line 2007, token at `$290D` |
| `$0086`     | `$20CA` | `5D 29 D8 07` | DATA pointer | `$295D` (file offset `$0919`), line 2008, token at `$295A` |
| `$008A`     | `$20CE` | `DC 29 DA 07` | DATA pointer | `$29DC` (file offset `$0998`), line 2010, token at `$29D9` |
| `$008E`     | `$20D2` | `2A 2A DF 07` | DATA pointer | `$2A2A` (file offset `$09E6`), line 2015, token at `$2A27` |
| `$0092`     | `$20D6` | `98 2A E0 07` | DATA pointer | `$2A98` (file offset `$0A54`), line 2016, token at `$2A95` |
| `$0096`     | `$20DA` | `D9 2A E1 07` | DATA pointer | `$2AD9` (file offset `$0A95`), line 2017, token at `$2AD6` |
| `$009A`     | `$20DE` | `46 2B E4 07` | DATA pointer | `$2B46` (file offset `$0B02`), line 2020, token at `$2B43` |
| `$009E`     | `$20E2` | `91 2B E9 07` | DATA pointer | `$2B91` (file offset `$0B4D`), line 2025, token at `$2B8E` |
| `$00A2`     | `$20E6` | `F9 2B EE 07` | DATA pointer | `$2BF9` (file offset `$0BB5`), line 2030, token at `$2BF6` |
| `$00A6`     | `$20EA` | `43 2C F3 07` | DATA pointer | `$2C43` (file offset `$0BFF`), line 2035, token at `$2C40` |
| `$00AA`     | `$20EE` | `A7 2C F8 07` | DATA pointer | `$2CA7` (file offset `$0C63`), line 2040, token at `$2CA4` |
| `$00AE`     | `$20F2` | `F6 2C FD 07` | DATA pointer | `$2CF6` (file offset `$0CB2`), line 2045, token at `$2CF3` |
| `$00B2`     | `$20F6` | `54 2D 02 08` | DATA pointer | `$2D54` (file offset `$0D10`), line 2050, token at `$2D51` |
| `$00B6`     | `$20FA` | `9A 2D 07 08` | DATA pointer | `$2D9A` (file offset `$0D56`), line 2055, token at `$2D97` |
| `$00BA`     | `$20FE` | `FC 2D 20 08` | DATA pointer | `$2DFC` (file offset `$0DB8`), line 2080, token at `$2DF9` |
| `$00BE`     | `$2102` | `3F 2E 25 08` | DATA pointer | `$2E3F` (file offset `$0DFB`), line 2085, token at `$2E3C` |
| `$00C2`     | `$2106` | `A2 2E 2A 08` | DATA pointer | `$2EA2` (file offset `$0E5E`), line 2090, token at `$2E9F` |
| `$00C6`     | `$210A` | `F1 2E 2F 08` | DATA pointer | `$2EF1` (file offset `$0EAD`), line 2095, token at `$2EEE` |
| `$00CA`     | `$210E` | `46 2F 34 08` | DATA pointer | `$2F46` (file offset `$0F02`), line 2100, token at `$2F43` |
| `$00CE`     | `$2112` | `90 2F 39 08` | DATA pointer | `$2F90` (file offset `$0F4C`), line 2105, token at `$2F8D` |
| `$00D2`     | `$2116` | `E5 2F 3E 08` | DATA pointer | `$2FE5` (file offset `$0FA1`), line 2110, token at `$2FE2` |
| `$00D6`     | `$211A` | `3D 30 43 08` | DATA pointer | `$303D` (file offset `$0FF9`), line 2115, token at `$303A` |
| `$00DA`     | `$211E` | `B1 30 48 08` | DATA pointer | `$30B1` (file offset `$106D`), line 2120, token at `$30AE` |
| `$00DE`     | `$2122` | `04 31 4D 08` | DATA pointer | `$3104` (file offset `$10C0`), line 2125, token at `$3101` |
| `$00E2`     | `$2126` | `68 31 52 08` | DATA pointer | `$3168` (file offset `$1124`), line 2130, token at `$3165` |
| `$00E6`     | `$212A` | `BB 31 57 08` | DATA pointer | `$31BB` (file offset `$1177`), line 2135, token at `$31B8` |
| `$00EA`     | `$212E` | `10 32 5C 08` | DATA pointer | `$3210` (file offset `$11CC`), line 2140, token at `$320D` |
| `$00EE`     | `$2132` | `5A 32 61 08` | DATA pointer | `$325A` (file offset `$1216`), line 2145, token at `$3257` |
| `$00F2`     | `$2136` | `B8 32 66 08` | DATA pointer | `$32B8` (file offset `$1274`), line 2150, token at `$32B5` |
| `$00F6`     | `$213A` | `FE 32 6B 08` | DATA pointer | `$32FE` (file offset `$12BA`), line 2155, token at `$32FB` |
| `$00FA`     | `$213E` | `00 00`       | Terminator   | `$0000`                                                    |

## Lines

### Line 10

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$00FC`     | `$2140` | `45 21` | Next line       | `$2145` |
| `$00FE`     | `$2142` | `0A 00` | Line number     | 10      |
| `$0100`     | `$2144` | `00`    | Line terminator | `$00`   |

### Line 20

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0101`     | `$2145` | `4A 21` | Next line       | `$214A` |
| `$0103`     | `$2147` | `14 00` | Line number     | 20      |
| `$0105`     | `$2149` | `00`    | Line terminator | `$00`   |

### Line 30

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0106`     | `$214A` | `4F 21` | Next line       | `$214F` |
| `$0108`     | `$214C` | `1E 00` | Line number     | 30      |
| `$010A`     | `$214E` | `00`    | Line terminator | `$00`   |

### Line 32

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$010B`     | `$214F` | `54 21` | Next line       | `$2154` |
| `$010D`     | `$2151` | `20 00` | Line number     | 32      |
| `$010F`     | `$2153` | `00`    | Line terminator | `$00`   |

### Line 34

| File offset | Address | Bytes      | Field           | Value    |
| ----------- | ------- | ---------- | --------------- | -------- |
| `$0110`     | `$2154` | `5D 21`    | Next line       | `$215D`  |
| `$0112`     | `$2156` | `22 00`    | Line number     | 34       |
| `$0114`     | `$2158` | `A4`       | Keyword         | `LOMEM:` |
| `$0115`     | `$2159` | `EC 00 2C` | 16-bit integer  | 11264    |
| `$0118`     | `$215C` | `00`       | Line terminator | `$00`    |

### Line 35

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0119`     | `$215D` | `62 21` | Next line       | `$2162` |
| `$011B`     | `$215F` | `23 00` | Line number     | 35      |
| `$011D`     | `$2161` | `00`    | Line terminator | `$00`   |

### Line 40

| File offset | Address | Bytes   | Field               | Value               |
| ----------- | ------- | ------- | ------------------- | ------------------- |
| `$011E`     | `$2162` | `90 21` | Next line           | `$2190`             |
| `$0120`     | `$2164` | `28 00` | Line number         | 40                  |
| `$0122`     | `$2166` | `F0 03` | Variable reference  | STR slot 3 (`K$`)   |
| `$0124`     | `$2168` | `D0`    | Keyword             | `=`                 |
| `$0125`     | `$2169` | `F5 00` | String literal      | 0 bytes, `""`       |
| `$0127`     | `$216B` | `3A`    | Statement separator | `:`                 |
| `$0128`     | `$216C` | `EE 03` | Variable reference  | REAL slot 3 (`K`)   |
| `$012A`     | `$216E` | `D0`    | Keyword             | `=`                 |
| `$012B`     | `$216F` | `EB 00` | 8-bit integer       | 0                   |
| `$012D`     | `$2171` | `3A`    | Statement separator | `:`                 |
| `$012E`     | `$2172` | `EE 06` | Variable reference  | REAL slot 6 (`O`)   |
| `$0130`     | `$2174` | `D0`    | Keyword             | `=`                 |
| `$0131`     | `$2175` | `EB 00` | 8-bit integer       | 0                   |
| `$0133`     | `$2177` | `3A`    | Statement separator | `:`                 |
| `$0134`     | `$2178` | `EE 00` | Variable reference  | REAL slot 0 (`S`)   |
| `$0136`     | `$217A` | `D0`    | Keyword             | `=`                 |
| `$0137`     | `$217B` | `EB 00` | 8-bit integer       | 0                   |
| `$0139`     | `$217D` | `3A`    | Statement separator | `:`                 |
| `$013A`     | `$217E` | `EE 01` | Variable reference  | REAL slot 1 (`I`)   |
| `$013C`     | `$2180` | `D0`    | Keyword             | `=`                 |
| `$013D`     | `$2181` | `EB 00` | 8-bit integer       | 0                   |
| `$013F`     | `$2183` | `3A`    | Statement separator | `:`                 |
| `$0140`     | `$2184` | `EE 0B` | Variable reference  | REAL slot 11 (`TB`) |
| `$0142`     | `$2186` | `D0`    | Keyword             | `=`                 |
| `$0143`     | `$2187` | `EB 2F` | 8-bit integer       | 47                  |
| `$0145`     | `$2189` | `3A`    | Statement separator | `:`                 |
| `$0146`     | `$218A` | `EE 0C` | Variable reference  | REAL slot 12 (`KB`) |
| `$0148`     | `$218C` | `D0`    | Keyword             | `=`                 |
| `$0149`     | `$218D` | `EB 2D` | 8-bit integer       | 45                  |
| `$014B`     | `$218F` | `00`    | Line terminator     | `$00`               |

### Line 45

| File offset | Address | Bytes   | Field               | Value                   |
| ----------- | ------- | ------- | ------------------- | ----------------------- |
| `$014C`     | `$2190` | `C3 21` | Next line           | `$21C3`                 |
| `$014E`     | `$2192` | `2D 00` | Line number         | 45                      |
| `$0150`     | `$2194` | `F0 00` | Variable reference  | STR slot 0 (`D$`)       |
| `$0152`     | `$2196` | `D0`    | Keyword             | `=`                     |
| `$0153`     | `$2197` | `E7`    | Keyword             | `CHR$`                  |
| `$0154`     | `$2198` | `28`    | Character           | `"("`                   |
| `$0155`     | `$2199` | `EB 04` | 8-bit integer       | 4                       |
| `$0157`     | `$219B` | `29`    | Character           | `")"`                   |
| `$0158`     | `$219C` | `3A`    | Statement separator | `:`                     |
| `$0159`     | `$219D` | `EE 02` | Variable reference  | REAL slot 2 (`N`)       |
| `$015B`     | `$219F` | `D0`    | Keyword             | `=`                     |
| `$015C`     | `$21A0` | `EB 12` | 8-bit integer       | 18                      |
| `$015E`     | `$21A2` | `3A`    | Statement separator | `:`                     |
| `$015F`     | `$21A3` | `86`    | Keyword             | `DIM`                   |
| `$0160`     | `$21A4` | `F3 00` | Variable reference  | STR array slot 0 (`F$`) |
| `$0162`     | `$21A6` | `28`    | Character           | `"("`                   |
| `$0163`     | `$21A7` | `EE 02` | Variable reference  | REAL slot 2 (`N`)       |
| `$0165`     | `$21A9` | `29`    | Character           | `")"`                   |
| `$0166`     | `$21AA` | `2C`    | Character           | `","`                   |
| `$0167`     | `$21AB` | `F1 00` | Variable reference  | REAL array slot 0 (`K`) |
| `$0169`     | `$21AD` | `28`    | Character           | `"("`                   |
| `$016A`     | `$21AE` | `EE 02` | Variable reference  | REAL slot 2 (`N`)       |
| `$016C`     | `$21B0` | `29`    | Character           | `")"`                   |
| `$016D`     | `$21B1` | `2C`    | Character           | `","`                   |
| `$016E`     | `$21B2` | `F3 01` | Variable reference  | STR array slot 1 (`T$`) |
| `$0170`     | `$21B4` | `28`    | Character           | `"("`                   |
| `$0171`     | `$21B5` | `EE 02` | Variable reference  | REAL slot 2 (`N`)       |
| `$0173`     | `$21B7` | `29`    | Character           | `")"`                   |
| `$0174`     | `$21B8` | `2C`    | Character           | `","`                   |
| `$0175`     | `$21B9` | `F3 02` | Variable reference  | STR array slot 2 (`L$`) |
| `$0177`     | `$21BB` | `28`    | Character           | `"("`                   |
| `$0178`     | `$21BC` | `EE 02` | Variable reference  | REAL slot 2 (`N`)       |
| `$017A`     | `$21BE` | `2C`    | Character           | `","`                   |
| `$017B`     | `$21BF` | `EB 04` | 8-bit integer       | 4                       |
| `$017D`     | `$21C1` | `29`    | Character           | `")"`                   |
| `$017E`     | `$21C2` | `00`    | Line terminator     | `$00`                   |

### Line 50

| File offset | Address | Bytes   | Field               | Value                   |
| ----------- | ------- | ------- | ------------------- | ----------------------- |
| `$017F`     | `$21C3` | `03 22` | Next line           | `$2203`                 |
| `$0181`     | `$21C5` | `32 00` | Line number         | 50                      |
| `$0183`     | `$21C7` | `81`    | Keyword             | `FOR`                   |
| `$0184`     | `$21C8` | `EE 01` | Variable reference  | REAL slot 1 (`I`)       |
| `$0186`     | `$21CA` | `D0`    | Keyword             | `=`                     |
| `$0187`     | `$21CB` | `EB 01` | 8-bit integer       | 1                       |
| `$0189`     | `$21CD` | `C1`    | Keyword             | `TO`                    |
| `$018A`     | `$21CE` | `EE 02` | Variable reference  | REAL slot 2 (`N`)       |
| `$018C`     | `$21D0` | `3A`    | Statement separator | `:`                     |
| `$018D`     | `$21D1` | `87`    | Keyword             | `READ`                  |
| `$018E`     | `$21D2` | `F3 00` | Variable reference  | STR array slot 0 (`F$`) |
| `$0190`     | `$21D4` | `28`    | Character           | `"("`                   |
| `$0191`     | `$21D5` | `EE 01` | Variable reference  | REAL slot 1 (`I`)       |
| `$0193`     | `$21D7` | `29`    | Character           | `")"`                   |
| `$0194`     | `$21D8` | `2C`    | Character           | `","`                   |
| `$0195`     | `$21D9` | `F1 00` | Variable reference  | REAL array slot 0 (`K`) |
| `$0197`     | `$21DB` | `28`    | Character           | `"("`                   |
| `$0198`     | `$21DC` | `EE 01` | Variable reference  | REAL slot 1 (`I`)       |
| `$019A`     | `$21DE` | `29`    | Character           | `")"`                   |
| `$019B`     | `$21DF` | `2C`    | Character           | `","`                   |
| `$019C`     | `$21E0` | `F3 01` | Variable reference  | STR array slot 1 (`T$`) |
| `$019E`     | `$21E2` | `28`    | Character           | `"("`                   |
| `$019F`     | `$21E3` | `EE 01` | Variable reference  | REAL slot 1 (`I`)       |
| `$01A1`     | `$21E5` | `29`    | Character           | `")"`                   |
| `$01A2`     | `$21E6` | `3A`    | Statement separator | `:`                     |
| `$01A3`     | `$21E7` | `81`    | Keyword             | `FOR`                   |
| `$01A4`     | `$21E8` | `EE 07` | Variable reference  | REAL slot 7 (`J`)       |
| `$01A6`     | `$21EA` | `D0`    | Keyword             | `=`                     |
| `$01A7`     | `$21EB` | `EB 01` | 8-bit integer       | 1                       |
| `$01A9`     | `$21ED` | `C1`    | Keyword             | `TO`                    |
| `$01AA`     | `$21EE` | `EB 04` | 8-bit integer       | 4                       |
| `$01AC`     | `$21F0` | `3A`    | Statement separator | `:`                     |
| `$01AD`     | `$21F1` | `87`    | Keyword             | `READ`                  |
| `$01AE`     | `$21F2` | `F3 02` | Variable reference  | STR array slot 2 (`L$`) |
| `$01B0`     | `$21F4` | `28`    | Character           | `"("`                   |
| `$01B1`     | `$21F5` | `EE 01` | Variable reference  | REAL slot 1 (`I`)       |
| `$01B3`     | `$21F7` | `2C`    | Character           | `","`                   |
| `$01B4`     | `$21F8` | `EE 07` | Variable reference  | REAL slot 7 (`J`)       |
| `$01B6`     | `$21FA` | `29`    | Character           | `")"`                   |
| `$01B7`     | `$21FB` | `3A`    | Statement separator | `:`                     |
| `$01B8`     | `$21FC` | `82`    | Keyword             | `NEXT`                  |
| `$01B9`     | `$21FD` | `EE 07` | Variable reference  | REAL slot 7 (`J`)       |
| `$01BB`     | `$21FF` | `2C`    | Character           | `","`                   |
| `$01BC`     | `$2200` | `EE 01` | Variable reference  | REAL slot 1 (`I`)       |
| `$01BE`     | `$2202` | `00`    | Line terminator     | `$00`                   |

### Line 60

| File offset | Address | Bytes      | Field           | Value   |
| ----------- | ------- | ---------- | --------------- | ------- |
| `$01BF`     | `$2203` | `19 22`    | Next line       | `$2219` |
| `$01C1`     | `$2205` | `3C 00`    | Line number     | 60      |
| `$01C3`     | `$2207` | `AD`       | Keyword         | `IF`    |
| `$01C4`     | `$2208` | `E2`       | Keyword         | `PEEK`  |
| `$01C5`     | `$2209` | `28`       | Character       | `"("`   |
| `$01C6`     | `$220A` | `EC 1F C0` | 16-bit integer  | 49183   |
| `$01C9`     | `$220D` | `29`       | Character       | `")"`   |
| `$01CA`     | `$220E` | `CF`       | Keyword         | `>`     |
| `$01CB`     | `$220F` | `EB 7F`    | 8-bit integer   | 127     |
| `$01CD`     | `$2211` | `C4`       | Keyword         | `THEN`  |
| `$01CE`     | `$2212` | `BA`       | Keyword         | `PRINT` |
| `$01CF`     | `$2213` | `E7`       | Keyword         | `CHR$`  |
| `$01D0`     | `$2214` | `28`       | Character       | `"("`   |
| `$01D1`     | `$2215` | `EB 15`    | 8-bit integer   | 21      |
| `$01D3`     | `$2217` | `29`       | Character       | `")"`   |
| `$01D4`     | `$2218` | `00`       | Line terminator | `$00`   |

### Line 70

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$01D5`     | `$2219` | `1E 22` | Next line       | `$221E` |
| `$01D7`     | `$221B` | `46 00` | Line number     | 70      |
| `$01D9`     | `$221D` | `00`    | Line terminator | `$00`   |

### Line 80

| File offset | Address | Bytes                                                | Field               | Value                         |
| ----------- | ------- | ---------------------------------------------------- | ------------------- | ----------------------------- |
| `$01DA`     | `$221E` | `6E 22`                                              | Next line           | `$226E`                       |
| `$01DC`     | `$2220` | `50 00`                                              | Line number         | 80                            |
| `$01DE`     | `$2222` | `BA`                                                 | Keyword             | `PRINT`                       |
| `$01DF`     | `$2223` | `F0 00`                                              | Variable reference  | STR slot 0 (`D$`)             |
| `$01E1`     | `$2225` | `F5 06 50 52 45 46 49 58`                            | String literal      | 6 bytes, `"PREFIX"`           |
| `$01E9`     | `$222D` | `3A`                                                 | Statement separator | `:`                           |
| `$01EA`     | `$222E` | `84`                                                 | Keyword             | `INPUT`                       |
| `$01EB`     | `$222F` | `F0 01`                                              | Variable reference  | STR slot 1 (`P$`)             |
| `$01ED`     | `$2231` | `3A`                                                 | Statement separator | `:`                           |
| `$01EE`     | `$2232` | `AD`                                                 | Keyword             | `IF`                          |
| `$01EF`     | `$2233` | `E9`                                                 | Keyword             | `RIGHT$`                      |
| `$01F0`     | `$2234` | `28`                                                 | Character           | `"("`                         |
| `$01F1`     | `$2235` | `F0 01`                                              | Variable reference  | STR slot 1 (`P$`)             |
| `$01F3`     | `$2237` | `2C`                                                 | Character           | `","`                         |
| `$01F4`     | `$2238` | `EB 09`                                              | 8-bit integer       | 9                             |
| `$01F6`     | `$223A` | `29`                                                 | Character           | `")"`                         |
| `$01F7`     | `$223B` | `D1`                                                 | Keyword             | `<`                           |
| `$01F8`     | `$223C` | `CF`                                                 | Keyword             | `>`                           |
| `$01F9`     | `$223D` | `F5 09 45 58 41 4D 50 4C 45 53 2F`                   | String literal      | 9 bytes, `"EXAMPLES/"`        |
| `$0204`     | `$2248` | `C4`                                                 | Keyword             | `THEN`                        |
| `$0205`     | `$2249` | `BA`                                                 | Keyword             | `PRINT`                       |
| `$0206`     | `$224A` | `F0 00`                                              | Variable reference  | STR slot 0 (`D$`)             |
| `$0208`     | `$224C` | `F5 0F 50 52 45 46 49 58 20 45 58 41 4D 50 4C 45 53` | String literal      | 15 bytes, `"PREFIX EXAMPLES"` |
| `$0219`     | `$225D` | `3A`                                                 | Statement separator | `:`                           |
| `$021A`     | `$225E` | `BA`                                                 | Keyword             | `PRINT`                       |
| `$021B`     | `$225F` | `F0 00`                                              | Variable reference  | STR slot 0 (`D$`)             |
| `$021D`     | `$2261` | `F5 06 50 52 45 46 49 58`                            | String literal      | 6 bytes, `"PREFIX"`           |
| `$0225`     | `$2269` | `3A`                                                 | Statement separator | `:`                           |
| `$0226`     | `$226A` | `84`                                                 | Keyword             | `INPUT`                       |
| `$0227`     | `$226B` | `F0 01`                                              | Variable reference  | STR slot 1 (`P$`)             |
| `$0229`     | `$226D` | `00`                                                 | Line terminator     | `$00`                         |

### Line 90

| File offset | Address | Bytes      | Field               | Value             |
| ----------- | ------- | ---------- | ------------------- | ----------------- |
| `$022A`     | `$226E` | `AA 22`    | Next line           | `$22AA`           |
| `$022C`     | `$2270` | `5A 00`    | Line number         | 90                |
| `$022E`     | `$2272` | `F0 02`    | Variable reference  | STR slot 2 (`V$`) |
| `$0230`     | `$2274` | `D0`       | Keyword             | `=`               |
| `$0231`     | `$2275` | `F5 01 2F` | String literal      | 1 bytes, `"/"`    |
| `$0234`     | `$2278` | `3A`       | Statement separator | `:`               |
| `$0235`     | `$2279` | `81`       | Keyword             | `FOR`             |
| `$0236`     | `$227A` | `EE 01`    | Variable reference  | REAL slot 1 (`I`) |
| `$0238`     | `$227C` | `D0`       | Keyword             | `=`               |
| `$0239`     | `$227D` | `EB 02`    | 8-bit integer       | 2                 |
| `$023B`     | `$227F` | `C1`       | Keyword             | `TO`              |
| `$023C`     | `$2280` | `E3`       | Keyword             | `LEN`             |
| `$023D`     | `$2281` | `28`       | Character           | `"("`             |
| `$023E`     | `$2282` | `F0 01`    | Variable reference  | STR slot 1 (`P$`) |
| `$0240`     | `$2284` | `29`       | Character           | `")"`             |
| `$0241`     | `$2285` | `3A`       | Statement separator | `:`               |
| `$0242`     | `$2286` | `AD`       | Keyword             | `IF`              |
| `$0243`     | `$2287` | `EA`       | Keyword             | `MID$`            |
| `$0244`     | `$2288` | `28`       | Character           | `"("`             |
| `$0245`     | `$2289` | `F0 01`    | Variable reference  | STR slot 1 (`P$`) |
| `$0247`     | `$228B` | `2C`       | Character           | `","`             |
| `$0248`     | `$228C` | `EE 01`    | Variable reference  | REAL slot 1 (`I`) |
| `$024A`     | `$228E` | `2C`       | Character           | `","`             |
| `$024B`     | `$228F` | `EB 01`    | 8-bit integer       | 1                 |
| `$024D`     | `$2291` | `29`       | Character           | `")"`             |
| `$024E`     | `$2292` | `D0`       | Keyword             | `=`               |
| `$024F`     | `$2293` | `F5 01 2F` | String literal      | 1 bytes, `"/"`    |
| `$0252`     | `$2296` | `CD`       | Keyword             | `AND`             |
| `$0253`     | `$2297` | `F0 02`    | Variable reference  | STR slot 2 (`V$`) |
| `$0255`     | `$2299` | `D0`       | Keyword             | `=`               |
| `$0256`     | `$229A` | `F5 01 2F` | String literal      | 1 bytes, `"/"`    |
| `$0259`     | `$229D` | `C4`       | Keyword             | `THEN`            |
| `$025A`     | `$229E` | `F0 02`    | Variable reference  | STR slot 2 (`V$`) |
| `$025C`     | `$22A0` | `D0`       | Keyword             | `=`               |
| `$025D`     | `$22A1` | `E8`       | Keyword             | `LEFT$`           |
| `$025E`     | `$22A2` | `28`       | Character           | `"("`             |
| `$025F`     | `$22A3` | `F0 01`    | Variable reference  | STR slot 1 (`P$`) |
| `$0261`     | `$22A5` | `2C`       | Character           | `","`             |
| `$0262`     | `$22A6` | `EE 01`    | Variable reference  | REAL slot 1 (`I`) |
| `$0264`     | `$22A8` | `29`       | Character           | `")"`             |
| `$0265`     | `$22A9` | `00`       | Line terminator     | `$00`             |

### Line 95

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0266`     | `$22AA` | `B0 22` | Next line       | `$22B0` |
| `$0268`     | `$22AC` | `5F 00` | Line number     | 95      |
| `$026A`     | `$22AE` | `82`    | Keyword         | `NEXT`  |
| `$026B`     | `$22AF` | `00`    | Line terminator | `$00`   |

### Line 100

| File offset | Address | Bytes         | Field               | Value               |
| ----------- | ------- | ------------- | ------------------- | ------------------- |
| `$026C`     | `$22B0` | `DD 22`       | Next line           | `$22DD`             |
| `$026E`     | `$22B2` | `64 00`       | Line number         | 100                 |
| `$0270`     | `$22B4` | `B0`          | Keyword             | `GOSUB`             |
| `$0271`     | `$22B5` | `F2 25 E8 03` | Line target         | Line 1000 → `$25F2` |
| `$0275`     | `$22B9` | `3A`          | Statement separator | `:`                 |
| `$0276`     | `$22BA` | `B0`          | Keyword             | `GOSUB`             |
| `$0277`     | `$22BB` | `54 26 4C 04` | Line target         | Line 1100 → `$2654` |
| `$027B`     | `$22BF` | `3A`          | Statement separator | `:`                 |
| `$027C`     | `$22C0` | `EE 00`       | Variable reference  | REAL slot 0 (`S`)   |
| `$027E`     | `$22C2` | `D0`          | Keyword             | `=`                 |
| `$027F`     | `$22C3` | `E2`          | Keyword             | `PEEK`              |
| `$0280`     | `$22C4` | `28`          | Character           | `"("`               |
| `$0281`     | `$22C5` | `EC CF 03`    | 16-bit integer      | 975                 |
| `$0284`     | `$22C8` | `29`          | Character           | `")"`               |
| `$0285`     | `$22C9` | `3A`          | Statement separator | `:`                 |
| `$0286`     | `$22CA` | `AD`          | Keyword             | `IF`                |
| `$0287`     | `$22CB` | `EE 00`       | Variable reference  | REAL slot 0 (`S`)   |
| `$0289`     | `$22CD` | `D1`          | Keyword             | `<`                 |
| `$028A`     | `$22CE` | `EB 01`       | 8-bit integer       | 1                   |
| `$028C`     | `$22D0` | `CE`          | Keyword             | `OR`                |
| `$028D`     | `$22D1` | `EE 00`       | Variable reference  | REAL slot 0 (`S`)   |
| `$028F`     | `$22D3` | `CF`          | Keyword             | `>`                 |
| `$0290`     | `$22D4` | `EE 02`       | Variable reference  | REAL slot 2 (`N`)   |
| `$0292`     | `$22D6` | `C4`          | Keyword             | `THEN`              |
| `$0293`     | `$22D7` | `EE 00`       | Variable reference  | REAL slot 0 (`S`)   |
| `$0295`     | `$22D9` | `D0`          | Keyword             | `=`                 |
| `$0296`     | `$22DA` | `EB 01`       | 8-bit integer       | 1                   |
| `$0298`     | `$22DC` | `00`          | Line terminator     | `$00`               |

### Line 110

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0299`     | `$22DD` | `E2 22` | Next line       | `$22E2` |
| `$029B`     | `$22DF` | `6E 00` | Line number     | 110     |
| `$029D`     | `$22E1` | `00`    | Line terminator | `$00`   |

### Line 120

| File offset | Address | Bytes         | Field           | Value              |
| ----------- | ------- | ------------- | --------------- | ------------------ |
| `$029E`     | `$22E2` | `ED 22`       | Next line       | `$22ED`            |
| `$02A0`     | `$22E4` | `78 00`       | Line number     | 120                |
| `$02A2`     | `$22E6` | `A5`          | Keyword         | `ONERR`            |
| `$02A3`     | `$22E7` | `AB`          | Keyword         | `GOTO`             |
| `$02A4`     | `$22E8` | `5D 25 84 03` | Line target     | Line 900 → `$255D` |
| `$02A8`     | `$22EC` | `00`          | Line terminator | `$00`              |

### Line 130

| File offset | Address | Bytes                              | Field                                 | Value     |
| ----------- | ------- | ---------------------------------- | ------------------------------------- | --------- |
| `$02A9`     | `$22ED` | `02 23`                            | Next line                             | `$2302`   |
| `$02AB`     | `$22EF` | `82 00`                            | Line number                           | 130       |
| `$02AD`     | `$22F1` | `89`                               | Keyword                               | `TEXT`    |
| `$02AE`     | `$22F2` | `3A`                               | Statement separator                   | `:`       |
| `$02AF`     | `$22F3` | `AF`                               | Keyword                               | `&`       |
| `$02B0`     | `$22F4` | `30 2C 30 2C 31 35 2C 30 2C 22 22` | Ampersand arguments (original tokens) | See bytes |
| `$02BB`     | `$22FF` | `3A`                               | Statement separator                   | `:`       |
| `$02BC`     | `$2300` | `97`                               | Keyword                               | `HOME`    |
| `$02BD`     | `$2301` | `00`                               | Line terminator                       | `$00`     |

### Line 135

| File offset | Address | Bytes                                                                                                            | Field                                 | Value     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | ------------------------------------- | --------- |
| `$02BE`     | `$2302` | `2D 23`                                                                                                          | Next line                             | `$232D`   |
| `$02C0`     | `$2304` | `87 00`                                                                                                          | Line number                           | 135       |
| `$02C2`     | `$2306` | `AF`                                                                                                             | Keyword                               | `&`       |
| `$02C3`     | `$2307` | `30 2C 30 2C 54 42 2C 34 30 2C 22 20 56 4D 36 35 30 32 20 2F 2F 65 3A 20 74 68 65 20 65 78 61 6D 70 6C 65 73 22` | Ampersand arguments (original tokens) | See bytes |
| `$02E8`     | `$232C` | `00`                                                                                                             | Line terminator                       | `$00`     |

### Line 160

| File offset | Address | Bytes                                                                                                                        | Field               | Value                                                 |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | ------------------- | ----------------------------------------------------- |
| `$02E9`     | `$232D` | `6C 23`                                                                                                                      | Next line           | `$236C`                                               |
| `$02EB`     | `$232F` | `A0 00`                                                                                                                      | Line number         | 160                                                   |
| `$02ED`     | `$2331` | `AD`                                                                                                                         | Keyword             | `IF`                                                  |
| `$02EE`     | `$2332` | `EE 04`                                                                                                                      | Variable reference  | REAL slot 4 (`SL`)                                    |
| `$02F0`     | `$2334` | `D0`                                                                                                                         | Keyword             | `=`                                                   |
| `$02F1`     | `$2335` | `EB 00`                                                                                                                      | 8-bit integer       | 0                                                     |
| `$02F3`     | `$2337` | `C4`                                                                                                                         | Keyword             | `THEN`                                                |
| `$02F4`     | `$2338` | `A2`                                                                                                                         | Keyword             | `VTAB`                                                |
| `$02F5`     | `$2339` | `EB 17`                                                                                                                      | 8-bit integer       | 23                                                    |
| `$02F7`     | `$233B` | `3A`                                                                                                                         | Statement separator | `:`                                                   |
| `$02F8`     | `$233C` | `96`                                                                                                                         | Keyword             | `HTAB`                                                |
| `$02F9`     | `$233D` | `EB 01`                                                                                                                      | 8-bit integer       | 1                                                     |
| `$02FB`     | `$233F` | `3A`                                                                                                                         | Statement separator | `:`                                                   |
| `$02FC`     | `$2340` | `BA`                                                                                                                         | Keyword             | `PRINT`                                               |
| `$02FD`     | `$2341` | `F5 27 4E 6F 20 76 69 64 65 6F 20 63 61 72 64 3A 20 6F 6E 6C 79 20 49 4D 55 2E 54 49 4D 45 52 2C 20 50 4C 41 59 2E 4D 4F 44` | String literal      | 39 bytes, `"No video card: only IMU.TIMER, PLAY.MOD"` |
| `$0326`     | `$236A` | `3B`                                                                                                                         | Character           | `";"`                                                 |
| `$0327`     | `$236B` | `00`                                                                                                                         | Line terminator     | `$00`                                                 |

### Line 170

| File offset | Address | Bytes                                                                                                                                                         | Field                                 | Value     |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------- | --------- |
| `$0328`     | `$236C` | `A6 23`                                                                                                                                                       | Next line                             | `$23A6`   |
| `$032A`     | `$236E` | `AA 00`                                                                                                                                                       | Line number                           | 170       |
| `$032C`     | `$2370` | `AF`                                                                                                                                                          | Keyword                               | `&`       |
| `$032D`     | `$2371` | `32 33 2C 30 2C 4B 42 2C 34 30 2C 22 20 41 72 72 6F 77 73 3A 20 63 68 6F 6F 73 65 20 20 52 65 74 75 72 6E 3A 20 72 75 6E 20 20 45 73 63 3A 20 71 75 69 74 22` | Ampersand arguments (original tokens) | See bytes |
| `$0361`     | `$23A5` | `00`                                                                                                                                                          | Line terminator                       | `$00`     |

### Line 180

| File offset | Address | Bytes         | Field                                 | Value     |
| ----------- | ------- | ------------- | ------------------------------------- | --------- |
| `$0362`     | `$23A6` | `B0 23`       | Next line                             | `$23B0`   |
| `$0364`     | `$23A8` | `B4 00`       | Line number                           | 180       |
| `$0366`     | `$23AA` | `AF`          | Keyword                               | `&`       |
| `$0367`     | `$23AB` | `4D 53 2C 30` | Ampersand arguments (original tokens) | See bytes |
| `$036B`     | `$23AF` | `00`          | Line terminator                       | `$00`     |

### Line 200

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$036C`     | `$23B0` | `B5 23` | Next line       | `$23B5` |
| `$036E`     | `$23B2` | `C8 00` | Line number     | 200     |
| `$0370`     | `$23B4` | `00`    | Line terminator | `$00`   |

### Line 210

| File offset | Address | Bytes   | Field               | Value             |
| ----------- | ------- | ------- | ------------------- | ----------------- |
| `$0371`     | `$23B5` | `CC 23` | Next line           | `$23CC`           |
| `$0373`     | `$23B7` | `D2 00` | Line number         | 210               |
| `$0375`     | `$23B9` | `BE`    | Keyword             | `GET`             |
| `$0376`     | `$23BA` | `F0 03` | Variable reference  | STR slot 3 (`K$`) |
| `$0378`     | `$23BC` | `3A`    | Statement separator | `:`               |
| `$0379`     | `$23BD` | `EE 03` | Variable reference  | REAL slot 3 (`K`) |
| `$037B`     | `$23BF` | `D0`    | Keyword             | `=`               |
| `$037C`     | `$23C0` | `E6`    | Keyword             | `ASC`             |
| `$037D`     | `$23C1` | `28`    | Character           | `"("`             |
| `$037E`     | `$23C2` | `F0 03` | Variable reference  | STR slot 3 (`K$`) |
| `$0380`     | `$23C4` | `29`    | Character           | `")"`             |
| `$0381`     | `$23C5` | `3A`    | Statement separator | `:`               |
| `$0382`     | `$23C6` | `EE 06` | Variable reference  | REAL slot 6 (`O`) |
| `$0384`     | `$23C8` | `D0`    | Keyword             | `=`               |
| `$0385`     | `$23C9` | `EE 00` | Variable reference  | REAL slot 0 (`S`) |
| `$0387`     | `$23CB` | `00`    | Line terminator     | `$00`             |

### Line 220

| File offset | Address | Bytes   | Field               | Value             |
| ----------- | ------- | ------- | ------------------- | ----------------- |
| `$0388`     | `$23CC` | `F3 23` | Next line           | `$23F3`           |
| `$038A`     | `$23CE` | `DC 00` | Line number         | 220               |
| `$038C`     | `$23D0` | `AD`    | Keyword             | `IF`              |
| `$038D`     | `$23D1` | `EE 03` | Variable reference  | REAL slot 3 (`K`) |
| `$038F`     | `$23D3` | `D0`    | Keyword             | `=`               |
| `$0390`     | `$23D4` | `EB 0B` | 8-bit integer       | 11                |
| `$0392`     | `$23D6` | `CE`    | Keyword             | `OR`              |
| `$0393`     | `$23D7` | `EE 03` | Variable reference  | REAL slot 3 (`K`) |
| `$0395`     | `$23D9` | `D0`    | Keyword             | `=`               |
| `$0396`     | `$23DA` | `EB 08` | 8-bit integer       | 8                 |
| `$0398`     | `$23DC` | `C4`    | Keyword             | `THEN`            |
| `$0399`     | `$23DD` | `EE 00` | Variable reference  | REAL slot 0 (`S`) |
| `$039B`     | `$23DF` | `D0`    | Keyword             | `=`               |
| `$039C`     | `$23E0` | `EE 00` | Variable reference  | REAL slot 0 (`S`) |
| `$039E`     | `$23E2` | `C9`    | Keyword             | `-`               |
| `$039F`     | `$23E3` | `EB 01` | 8-bit integer       | 1                 |
| `$03A1`     | `$23E5` | `3A`    | Statement separator | `:`               |
| `$03A2`     | `$23E6` | `AD`    | Keyword             | `IF`              |
| `$03A3`     | `$23E7` | `EE 00` | Variable reference  | REAL slot 0 (`S`) |
| `$03A5`     | `$23E9` | `D1`    | Keyword             | `<`               |
| `$03A6`     | `$23EA` | `EB 01` | 8-bit integer       | 1                 |
| `$03A8`     | `$23EC` | `C4`    | Keyword             | `THEN`            |
| `$03A9`     | `$23ED` | `EE 00` | Variable reference  | REAL slot 0 (`S`) |
| `$03AB`     | `$23EF` | `D0`    | Keyword             | `=`               |
| `$03AC`     | `$23F0` | `EE 02` | Variable reference  | REAL slot 2 (`N`) |
| `$03AE`     | `$23F2` | `00`    | Line terminator     | `$00`             |

### Line 230

| File offset | Address | Bytes   | Field               | Value             |
| ----------- | ------- | ------- | ------------------- | ----------------- |
| `$03AF`     | `$23F3` | `1A 24` | Next line           | `$241A`           |
| `$03B1`     | `$23F5` | `E6 00` | Line number         | 230               |
| `$03B3`     | `$23F7` | `AD`    | Keyword             | `IF`              |
| `$03B4`     | `$23F8` | `EE 03` | Variable reference  | REAL slot 3 (`K`) |
| `$03B6`     | `$23FA` | `D0`    | Keyword             | `=`               |
| `$03B7`     | `$23FB` | `EB 0A` | 8-bit integer       | 10                |
| `$03B9`     | `$23FD` | `CE`    | Keyword             | `OR`              |
| `$03BA`     | `$23FE` | `EE 03` | Variable reference  | REAL slot 3 (`K`) |
| `$03BC`     | `$2400` | `D0`    | Keyword             | `=`               |
| `$03BD`     | `$2401` | `EB 15` | 8-bit integer       | 21                |
| `$03BF`     | `$2403` | `C4`    | Keyword             | `THEN`            |
| `$03C0`     | `$2404` | `EE 00` | Variable reference  | REAL slot 0 (`S`) |
| `$03C2`     | `$2406` | `D0`    | Keyword             | `=`               |
| `$03C3`     | `$2407` | `EE 00` | Variable reference  | REAL slot 0 (`S`) |
| `$03C5`     | `$2409` | `C8`    | Keyword             | `+`               |
| `$03C6`     | `$240A` | `EB 01` | 8-bit integer       | 1                 |
| `$03C8`     | `$240C` | `3A`    | Statement separator | `:`               |
| `$03C9`     | `$240D` | `AD`    | Keyword             | `IF`              |
| `$03CA`     | `$240E` | `EE 00` | Variable reference  | REAL slot 0 (`S`) |
| `$03CC`     | `$2410` | `CF`    | Keyword             | `>`               |
| `$03CD`     | `$2411` | `EE 02` | Variable reference  | REAL slot 2 (`N`) |
| `$03CF`     | `$2413` | `C4`    | Keyword             | `THEN`            |
| `$03D0`     | `$2414` | `EE 00` | Variable reference  | REAL slot 0 (`S`) |
| `$03D2`     | `$2416` | `D0`    | Keyword             | `=`               |
| `$03D3`     | `$2417` | `EB 01` | 8-bit integer       | 1                 |
| `$03D5`     | `$2419` | `00`    | Line terminator     | `$00`             |

### Line 240

| File offset | Address | Bytes         | Field              | Value              |
| ----------- | ------- | ------------- | ------------------ | ------------------ |
| `$03D6`     | `$241A` | `2B 24`       | Next line          | `$242B`            |
| `$03D8`     | `$241C` | `F0 00`       | Line number        | 240                |
| `$03DA`     | `$241E` | `AD`          | Keyword            | `IF`               |
| `$03DB`     | `$241F` | `EE 03`       | Variable reference | REAL slot 3 (`K`)  |
| `$03DD`     | `$2421` | `D0`          | Keyword            | `=`                |
| `$03DE`     | `$2422` | `EB 0D`       | 8-bit integer      | 13                 |
| `$03E0`     | `$2424` | `C4`          | Keyword            | `THEN`             |
| `$03E1`     | `$2425` | `AB`          | Keyword            | `GOTO`             |
| `$03E2`     | `$2426` | `6B 24 F4 01` | Line target        | Line 500 → `$246B` |
| `$03E6`     | `$242A` | `00`          | Line terminator    | `$00`              |

### Line 250

| File offset | Address | Bytes      | Field               | Value              |
| ----------- | ------- | ---------- | ------------------- | ------------------ |
| `$03E7`     | `$242B` | `4F 24`    | Next line           | `$244F`            |
| `$03E9`     | `$242D` | `FA 00`    | Line number         | 250                |
| `$03EB`     | `$242F` | `AD`       | Keyword             | `IF`               |
| `$03EC`     | `$2430` | `EE 03`    | Variable reference  | REAL slot 3 (`K`)  |
| `$03EE`     | `$2432` | `D0`       | Keyword             | `=`                |
| `$03EF`     | `$2433` | `EB 1B`    | 8-bit integer       | 27                 |
| `$03F1`     | `$2435` | `C4`       | Keyword             | `THEN`             |
| `$03F2`     | `$2436` | `B9`       | Keyword             | `POKE`             |
| `$03F3`     | `$2437` | `EC CF 03` | 16-bit integer      | 975                |
| `$03F6`     | `$243A` | `2C`       | Character           | `","`              |
| `$03F7`     | `$243B` | `EE 00`    | Variable reference  | REAL slot 0 (`S`)  |
| `$03F9`     | `$243D` | `3A`       | Statement separator | `:`                |
| `$03FA`     | `$243E` | `B9`       | Keyword             | `POKE`             |
| `$03FB`     | `$243F` | `EC 0E C0` | 16-bit integer      | 49166              |
| `$03FE`     | `$2442` | `2C`       | Character           | `","`              |
| `$03FF`     | `$2443` | `EB 00`    | 8-bit integer       | 0                  |
| `$0401`     | `$2445` | `3A`       | Statement separator | `:`                |
| `$0402`     | `$2446` | `BA`       | Keyword             | `PRINT`            |
| `$0403`     | `$2447` | `F0 04`    | Variable reference  | STR slot 4 (`CR$`) |
| `$0405`     | `$2449` | `3B`       | Character           | `";"`              |
| `$0406`     | `$244A` | `3A`       | Statement separator | `:`                |
| `$0407`     | `$244B` | `97`       | Keyword             | `HOME`             |
| `$0408`     | `$244C` | `3A`       | Statement separator | `:`                |
| `$0409`     | `$244D` | `80`       | Keyword             | `END`              |
| `$040A`     | `$244E` | `00`       | Line terminator     | `$00`              |

### Line 260

| File offset | Address | Bytes         | Field                                 | Value             |
| ----------- | ------- | ------------- | ------------------------------------- | ----------------- |
| `$040B`     | `$244F` | `61 24`       | Next line                             | `$2461`           |
| `$040D`     | `$2451` | `04 01`       | Line number                           | 260               |
| `$040F`     | `$2453` | `AD`          | Keyword                               | `IF`              |
| `$0410`     | `$2454` | `EE 00`       | Variable reference                    | REAL slot 0 (`S`) |
| `$0412`     | `$2456` | `D1`          | Keyword                               | `<`               |
| `$0413`     | `$2457` | `CF`          | Keyword                               | `>`               |
| `$0414`     | `$2458` | `EE 06`       | Variable reference                    | REAL slot 6 (`O`) |
| `$0416`     | `$245A` | `C4`          | Keyword                               | `THEN`            |
| `$0417`     | `$245B` | `AF`          | Keyword                               | `&`               |
| `$0418`     | `$245C` | `4D 53 2C 4F` | Ampersand arguments (original tokens) | See bytes         |
| `$041C`     | `$2460` | `00`          | Line terminator                       | `$00`             |

### Line 270

| File offset | Address | Bytes         | Field           | Value              |
| ----------- | ------- | ------------- | --------------- | ------------------ |
| `$041D`     | `$2461` | `6B 24`       | Next line       | `$246B`            |
| `$041F`     | `$2463` | `0E 01`       | Line number     | 270                |
| `$0421`     | `$2465` | `AB`          | Keyword         | `GOTO`             |
| `$0422`     | `$2466` | `B5 23 D2 00` | Line target     | Line 210 → `$23B5` |
| `$0426`     | `$246A` | `00`          | Line terminator | `$00`              |

### Line 500

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0427`     | `$246B` | `70 24` | Next line       | `$2470` |
| `$0429`     | `$246D` | `F4 01` | Line number     | 500     |
| `$042B`     | `$246F` | `00`    | Line terminator | `$00`   |

### Line 510

| File offset | Address | Bytes                                    | Field               | Value                     |
| ----------- | ------- | ---------------------------------------- | ------------------- | ------------------------- |
| `$042C`     | `$2470` | `A4 24`                                  | Next line           | `$24A4`                   |
| `$042E`     | `$2472` | `FE 01`                                  | Line number         | 510                       |
| `$0430`     | `$2474` | `B9`                                     | Keyword             | `POKE`                    |
| `$0431`     | `$2475` | `EC CF 03`                               | 16-bit integer      | 975                       |
| `$0434`     | `$2478` | `2C`                                     | Character           | `","`                     |
| `$0435`     | `$2479` | `EE 00`                                  | Variable reference  | REAL slot 0 (`S`)         |
| `$0437`     | `$247B` | `3A`                                     | Statement separator | `:`                       |
| `$0438`     | `$247C` | `B9`                                     | Keyword             | `POKE`                    |
| `$0439`     | `$247D` | `EC 0E C0`                               | 16-bit integer      | 49166                     |
| `$043C`     | `$2480` | `2C`                                     | Character           | `","`                     |
| `$043D`     | `$2481` | `EB 00`                                  | 8-bit integer       | 0                         |
| `$043F`     | `$2483` | `3A`                                     | Statement separator | `:`                       |
| `$0440`     | `$2484` | `BA`                                     | Keyword             | `PRINT`                   |
| `$0441`     | `$2485` | `F0 04`                                  | Variable reference  | STR slot 4 (`CR$`)        |
| `$0443`     | `$2487` | `3B`                                     | Character           | `";"`                     |
| `$0444`     | `$2488` | `3A`                                     | Statement separator | `:`                       |
| `$0445`     | `$2489` | `89`                                     | Keyword             | `TEXT`                    |
| `$0446`     | `$248A` | `3A`                                     | Statement separator | `:`                       |
| `$0447`     | `$248B` | `AD`                                     | Keyword             | `IF`                      |
| `$0448`     | `$248C` | `F3 00`                                  | Variable reference  | STR array slot 0 (`F$`)   |
| `$044A`     | `$248E` | `28`                                     | Character           | `"("`                     |
| `$044B`     | `$248F` | `EE 00`                                  | Variable reference  | REAL slot 0 (`S`)         |
| `$044D`     | `$2491` | `29`                                     | Character           | `")"`                     |
| `$044E`     | `$2492` | `D1`                                     | Keyword             | `<`                       |
| `$044F`     | `$2493` | `CF`                                     | Keyword             | `>`                       |
| `$0450`     | `$2494` | `F5 0B 53 43 52 4F 4C 4C 2E 54 45 58 54` | String literal      | 11 bytes, `"SCROLL.TEXT"` |
| `$045D`     | `$24A1` | `C4`                                     | Keyword             | `THEN`                    |
| `$045E`     | `$24A2` | `97`                                     | Keyword             | `HOME`                    |
| `$045F`     | `$24A3` | `00`                                     | Line terminator     | `$00`                     |

### Line 520

| File offset | Address | Bytes                                          | Field               | Value                       |
| ----------- | ------- | ---------------------------------------------- | ------------------- | --------------------------- |
| `$0460`     | `$24A4` | `DB 24`                                        | Next line           | `$24DB`                     |
| `$0462`     | `$24A6` | `08 02`                                        | Line number         | 520                         |
| `$0464`     | `$24A8` | `AD`                                           | Keyword             | `IF`                        |
| `$0465`     | `$24A9` | `F1 00`                                        | Variable reference  | REAL array slot 0 (`K`)     |
| `$0467`     | `$24AB` | `28`                                           | Character           | `"("`                       |
| `$0468`     | `$24AC` | `EE 00`                                        | Variable reference  | REAL slot 0 (`S`)           |
| `$046A`     | `$24AE` | `29`                                           | Character           | `")"`                       |
| `$046B`     | `$24AF` | `D0`                                           | Keyword             | `=`                         |
| `$046C`     | `$24B0` | `EB 01`                                        | 8-bit integer       | 1                           |
| `$046E`     | `$24B2` | `C4`                                           | Keyword             | `THEN`                      |
| `$046F`     | `$24B3` | `BA`                                           | Keyword             | `PRINT`                     |
| `$0470`     | `$24B4` | `F0 00`                                        | Variable reference  | STR slot 0 (`D$`)           |
| `$0472`     | `$24B6` | `F5 07 50 52 45 46 49 58 20`                   | String literal      | 7 bytes, `"PREFIX "`        |
| `$047B`     | `$24BF` | `F0 02`                                        | Variable reference  | STR slot 2 (`V$`)           |
| `$047D`     | `$24C1` | `3A`                                           | Statement separator | `:`                         |
| `$047E`     | `$24C2` | `BA`                                           | Keyword             | `PRINT`                     |
| `$047F`     | `$24C3` | `F0 00`                                        | Variable reference  | STR slot 0 (`D$`)           |
| `$0481`     | `$24C5` | `F5 0D 52 55 4E 20 45 58 41 4D 50 4C 45 53 2F` | String literal      | 13 bytes, `"RUN EXAMPLES/"` |
| `$0490`     | `$24D4` | `F3 00`                                        | Variable reference  | STR array slot 0 (`F$`)     |
| `$0492`     | `$24D6` | `28`                                           | Character           | `"("`                       |
| `$0493`     | `$24D7` | `EE 00`                                        | Variable reference  | REAL slot 0 (`S`)           |
| `$0495`     | `$24D9` | `29`                                           | Character           | `")"`                       |
| `$0496`     | `$24DA` | `00`                                           | Line terminator     | `$00`                       |

### Line 530

| File offset | Address | Bytes                        | Field               | Value                   |
| ----------- | ------- | ---------------------------- | ------------------- | ----------------------- |
| `$0497`     | `$24DB` | `09 25`                      | Next line           | `$2509`                 |
| `$0499`     | `$24DD` | `12 02`                      | Line number         | 530                     |
| `$049B`     | `$24DF` | `AD`                         | Keyword             | `IF`                    |
| `$049C`     | `$24E0` | `F1 00`                      | Variable reference  | REAL array slot 0 (`K`) |
| `$049E`     | `$24E2` | `28`                         | Character           | `"("`                   |
| `$049F`     | `$24E3` | `EE 00`                      | Variable reference  | REAL slot 0 (`S`)       |
| `$04A1`     | `$24E5` | `29`                         | Character           | `")"`                   |
| `$04A2`     | `$24E6` | `D0`                         | Keyword             | `=`                     |
| `$04A3`     | `$24E7` | `EB 02`                      | 8-bit integer       | 2                       |
| `$04A5`     | `$24E9` | `C4`                         | Keyword             | `THEN`                  |
| `$04A6`     | `$24EA` | `BA`                         | Keyword             | `PRINT`                 |
| `$04A7`     | `$24EB` | `F0 00`                      | Variable reference  | STR slot 0 (`D$`)       |
| `$04A9`     | `$24ED` | `F5 07 50 52 45 46 49 58 20` | String literal      | 7 bytes, `"PREFIX "`    |
| `$04B2`     | `$24F6` | `F0 02`                      | Variable reference  | STR slot 2 (`V$`)       |
| `$04B4`     | `$24F8` | `3A`                         | Statement separator | `:`                     |
| `$04B5`     | `$24F9` | `BA`                         | Keyword             | `PRINT`                 |
| `$04B6`     | `$24FA` | `F0 00`                      | Variable reference  | STR slot 0 (`D$`)       |
| `$04B8`     | `$24FC` | `F5 04 52 55 4E 20`          | String literal      | 4 bytes, `"RUN "`       |
| `$04BE`     | `$2502` | `F3 00`                      | Variable reference  | STR array slot 0 (`F$`) |
| `$04C0`     | `$2504` | `28`                         | Character           | `"("`                   |
| `$04C1`     | `$2505` | `EE 00`                      | Variable reference  | REAL slot 0 (`S`)       |
| `$04C3`     | `$2507` | `29`                         | Character           | `")"`                   |
| `$04C4`     | `$2508` | `00`                         | Line terminator     | `$00`                   |

### Line 540

| File offset | Address | Bytes                  | Field              | Value                   |
| ----------- | ------- | ---------------------- | ------------------ | ----------------------- |
| `$04C5`     | `$2509` | `1E 25`                | Next line          | `$251E`                 |
| `$04C7`     | `$250B` | `1C 02`                | Line number        | 540                     |
| `$04C9`     | `$250D` | `BA`                   | Keyword            | `PRINT`                 |
| `$04CA`     | `$250E` | `F0 00`                | Variable reference | STR slot 0 (`D$`)       |
| `$04CC`     | `$2510` | `F5 05 42 52 55 4E 20` | String literal     | 5 bytes, `"BRUN "`      |
| `$04D3`     | `$2517` | `F3 00`                | Variable reference | STR array slot 0 (`F$`) |
| `$04D5`     | `$2519` | `28`                   | Character          | `"("`                   |
| `$04D6`     | `$251A` | `EE 00`                | Variable reference | REAL slot 0 (`S`)       |
| `$04D8`     | `$251C` | `29`                   | Character          | `")"`                   |
| `$04D9`     | `$251D` | `00`                   | Line terminator    | `$00`                   |

### Line 550

| File offset | Address | Bytes                     | Field               | Value                   |
| ----------- | ------- | ------------------------- | ------------------- | ----------------------- |
| `$04DA`     | `$251E` | `45 25`                   | Next line           | `$2545`                 |
| `$04DC`     | `$2520` | `26 02`                   | Line number         | 550                     |
| `$04DE`     | `$2522` | `AD`                      | Keyword             | `IF`                    |
| `$04DF`     | `$2523` | `F3 00`                   | Variable reference  | STR array slot 0 (`F$`) |
| `$04E1`     | `$2525` | `28`                      | Character           | `"("`                   |
| `$04E2`     | `$2526` | `EE 00`                   | Variable reference  | REAL slot 0 (`S`)       |
| `$04E4`     | `$2528` | `29`                      | Character           | `")"`                   |
| `$04E5`     | `$2529` | `D0`                      | Keyword             | `=`                     |
| `$04E6`     | `$252A` | `F5 06 45 58 50 41 4E 44` | String literal      | 6 bytes, `"EXPAND"`     |
| `$04EE`     | `$2532` | `C4`                      | Keyword             | `THEN`                  |
| `$04EF`     | `$2533` | `BE`                      | Keyword             | `GET`                   |
| `$04F0`     | `$2534` | `F0 03`                   | Variable reference  | STR slot 3 (`K$`)       |
| `$04F2`     | `$2536` | `3A`                      | Statement separator | `:`                     |
| `$04F3`     | `$2537` | `B9`                      | Keyword             | `POKE`                  |
| `$04F4`     | `$2538` | `EC 80 C0`                | 16-bit integer      | 49280                   |
| `$04F7`     | `$253B` | `C8`                      | Keyword             | `+`                     |
| `$04F8`     | `$253C` | `EE 04`                   | Variable reference  | REAL slot 4 (`SL`)      |
| `$04FA`     | `$253E` | `CA`                      | Keyword             | `*`                     |
| `$04FB`     | `$253F` | `EB 10`                   | 8-bit integer       | 16                      |
| `$04FD`     | `$2541` | `2C`                      | Character           | `","`                   |
| `$04FE`     | `$2542` | `EB 00`                   | 8-bit integer       | 0                       |
| `$0500`     | `$2544` | `00`                      | Line terminator     | `$00`                   |

### Line 560

| File offset | Address | Bytes               | Field               | Value             |
| ----------- | ------- | ------------------- | ------------------- | ----------------- |
| `$0501`     | `$2545` | `5D 25`             | Next line           | `$255D`           |
| `$0503`     | `$2547` | `30 02`             | Line number         | 560               |
| `$0505`     | `$2549` | `89`                | Keyword             | `TEXT`            |
| `$0506`     | `$254A` | `3A`                | Statement separator | `:`               |
| `$0507`     | `$254B` | `BA`                | Keyword             | `PRINT`           |
| `$0508`     | `$254C` | `F0 00`             | Variable reference  | STR slot 0 (`D$`) |
| `$050A`     | `$254E` | `F5 04 52 55 4E 20` | String literal      | 4 bytes, `"RUN "` |
| `$0510`     | `$2554` | `F0 02`             | Variable reference  | STR slot 2 (`V$`) |
| `$0512`     | `$2556` | `F5 04 44 45 4D 4F` | String literal      | 4 bytes, `"DEMO"` |
| `$0518`     | `$255C` | `00`                | Line terminator     | `$00`             |

### Line 900

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0519`     | `$255D` | `62 25` | Next line       | `$2562` |
| `$051B`     | `$255F` | `84 03` | Line number     | 900     |
| `$051D`     | `$2561` | `00`    | Line terminator | `$00`   |

### Line 910

| File offset | Address | Bytes                              | Field               | Value                   |
| ----------- | ------- | ---------------------------------- | ------------------- | ----------------------- |
| `$051E`     | `$2562` | `B3 25`                            | Next line           | `$25B3`                 |
| `$0520`     | `$2564` | `8E 03`                            | Line number         | 910                     |
| `$0522`     | `$2566` | `EE 08`                            | Variable reference  | REAL slot 8 (`E`)       |
| `$0524`     | `$2568` | `D0`                               | Keyword             | `=`                     |
| `$0525`     | `$2569` | `E2`                               | Keyword             | `PEEK`                  |
| `$0526`     | `$256A` | `28`                               | Character           | `"("`                   |
| `$0527`     | `$256B` | `EB DE`                            | 8-bit integer       | 222                     |
| `$0529`     | `$256D` | `29`                               | Character           | `")"`                   |
| `$052A`     | `$256E` | `3A`                               | Statement separator | `:`                     |
| `$052B`     | `$256F` | `B9`                               | Keyword             | `POKE`                  |
| `$052C`     | `$2570` | `EB D8`                            | 8-bit integer       | 216                     |
| `$052E`     | `$2572` | `2C`                               | Character           | `","`                   |
| `$052F`     | `$2573` | `EB 00`                            | 8-bit integer       | 0                       |
| `$0531`     | `$2575` | `3A`                               | Statement separator | `:`                     |
| `$0532`     | `$2576` | `B9`                               | Keyword             | `POKE`                  |
| `$0533`     | `$2577` | `EC 0E C0`                         | 16-bit integer      | 49166                   |
| `$0536`     | `$257A` | `2C`                               | Character           | `","`                   |
| `$0537`     | `$257B` | `EB 00`                            | 8-bit integer       | 0                       |
| `$0539`     | `$257D` | `3A`                               | Statement separator | `:`                     |
| `$053A`     | `$257E` | `BA`                               | Keyword             | `PRINT`                 |
| `$053B`     | `$257F` | `F0 00`                            | Variable reference  | STR slot 0 (`D$`)       |
| `$053D`     | `$2581` | `F5 07 50 52 45 46 49 58 20`       | String literal      | 7 bytes, `"PREFIX "`    |
| `$0546`     | `$258A` | `F0 01`                            | Variable reference  | STR slot 1 (`P$`)       |
| `$0548`     | `$258C` | `3A`                               | Statement separator | `:`                     |
| `$0549`     | `$258D` | `BA`                               | Keyword             | `PRINT`                 |
| `$054A`     | `$258E` | `F0 04`                            | Variable reference  | STR slot 4 (`CR$`)      |
| `$054C`     | `$2590` | `3B`                               | Character           | `";"`                   |
| `$054D`     | `$2591` | `3A`                               | Statement separator | `:`                     |
| `$054E`     | `$2592` | `89`                               | Keyword             | `TEXT`                  |
| `$054F`     | `$2593` | `3A`                               | Statement separator | `:`                     |
| `$0550`     | `$2594` | `97`                               | Keyword             | `HOME`                  |
| `$0551`     | `$2595` | `3A`                               | Statement separator | `:`                     |
| `$0552`     | `$2596` | `BA`                               | Keyword             | `PRINT`                 |
| `$0553`     | `$2597` | `F5 06 45 72 72 6F 72 20`          | String literal      | 6 bytes, `"Error "`     |
| `$055B`     | `$259F` | `EE 08`                            | Variable reference  | REAL slot 8 (`E`)       |
| `$055D`     | `$25A1` | `F5 09 20 72 75 6E 6E 69 6E 67 20` | String literal      | 9 bytes, `" running "`  |
| `$0568`     | `$25AC` | `F3 00`                            | Variable reference  | STR array slot 0 (`F$`) |
| `$056A`     | `$25AE` | `28`                               | Character           | `"("`                   |
| `$056B`     | `$25AF` | `EE 00`                            | Variable reference  | REAL slot 0 (`S`)       |
| `$056D`     | `$25B1` | `29`                               | Character           | `")"`                   |
| `$056E`     | `$25B2` | `00`                               | Line terminator     | `$00`                   |

### Line 920

| File offset | Address | Bytes                                             | Field              | Value                        |
| ----------- | ------- | ------------------------------------------------- | ------------------ | ---------------------------- |
| `$056F`     | `$25B3` | `D0 25`                                           | Next line          | `$25D0`                      |
| `$0571`     | `$25B5` | `98 03`                                           | Line number        | 920                          |
| `$0573`     | `$25B7` | `AD`                                              | Keyword            | `IF`                         |
| `$0574`     | `$25B8` | `EE 08`                                           | Variable reference | REAL slot 8 (`E`)            |
| `$0576`     | `$25BA` | `D0`                                              | Keyword            | `=`                          |
| `$0577`     | `$25BB` | `EB 06`                                           | 8-bit integer      | 6                            |
| `$0579`     | `$25BD` | `C4`                                              | Keyword            | `THEN`                       |
| `$057A`     | `$25BE` | `BA`                                              | Keyword            | `PRINT`                      |
| `$057B`     | `$25BF` | `F5 0E 46 69 6C 65 20 6E 6F 74 20 66 6F 75 6E 64` | String literal     | 14 bytes, `"File not found"` |
| `$058B`     | `$25CF` | `00`                                              | Line terminator    | `$00`                        |

### Line 930

| File offset | Address | Bytes                                                | Field               | Value                         |
| ----------- | ------- | ---------------------------------------------------- | ------------------- | ----------------------------- |
| `$058C`     | `$25D0` | `F2 25`                                              | Next line           | `$25F2`                       |
| `$058E`     | `$25D2` | `A2 03`                                              | Line number         | 930                           |
| `$0590`     | `$25D4` | `BA`                                                 | Keyword             | `PRINT`                       |
| `$0591`     | `$25D5` | `F5 0F 41 20 6B 65 79 3A 20 74 68 65 20 6D 65 6E 75` | String literal      | 15 bytes, `"A key: the menu"` |
| `$05A2`     | `$25E6` | `3B`                                                 | Character           | `";"`                         |
| `$05A3`     | `$25E7` | `3A`                                                 | Statement separator | `:`                           |
| `$05A4`     | `$25E8` | `BE`                                                 | Keyword             | `GET`                         |
| `$05A5`     | `$25E9` | `F0 03`                                              | Variable reference  | STR slot 3 (`K$`)             |
| `$05A7`     | `$25EB` | `3A`                                                 | Statement separator | `:`                           |
| `$05A8`     | `$25EC` | `AB`                                                 | Keyword             | `GOTO`                        |
| `$05A9`     | `$25ED` | `E2 22 78 00`                                        | Line target         | Line 120 → `$22E2`            |
| `$05AD`     | `$25F1` | `00`                                                 | Line terminator     | `$00`                         |

### Line 1000

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$05AE`     | `$25F2` | `F7 25` | Next line       | `$25F7` |
| `$05B0`     | `$25F4` | `E8 03` | Line number     | 1000    |
| `$05B2`     | `$25F6` | `00`    | Line terminator | `$00`   |

### Line 1010

| File offset | Address | Bytes      | Field               | Value               |
| ----------- | ------- | ---------- | ------------------- | ------------------- |
| `$05B3`     | `$25F7` | `4C 26`    | Next line           | `$264C`             |
| `$05B5`     | `$25F9` | `F2 03`    | Line number         | 1010                |
| `$05B7`     | `$25FB` | `B9`       | Keyword             | `POKE`              |
| `$05B8`     | `$25FC` | `EC 06 C0` | 16-bit integer      | 49158               |
| `$05BB`     | `$25FF` | `2C`       | Character           | `","`               |
| `$05BC`     | `$2600` | `EB 00`    | 8-bit integer       | 0                   |
| `$05BE`     | `$2602` | `3A`       | Statement separator | `:`                 |
| `$05BF`     | `$2603` | `EE 04`    | Variable reference  | REAL slot 4 (`SL`)  |
| `$05C1`     | `$2605` | `D0`       | Keyword             | `=`                 |
| `$05C2`     | `$2606` | `EB 00`    | 8-bit integer       | 0                   |
| `$05C4`     | `$2608` | `3A`       | Statement separator | `:`                 |
| `$05C5`     | `$2609` | `81`       | Keyword             | `FOR`               |
| `$05C6`     | `$260A` | `EE 01`    | Variable reference  | REAL slot 1 (`I`)   |
| `$05C8`     | `$260C` | `D0`       | Keyword             | `=`                 |
| `$05C9`     | `$260D` | `EB 01`    | 8-bit integer       | 1                   |
| `$05CB`     | `$260F` | `C1`       | Keyword             | `TO`                |
| `$05CC`     | `$2610` | `EB 07`    | 8-bit integer       | 7                   |
| `$05CE`     | `$2612` | `3A`       | Statement separator | `:`                 |
| `$05CF`     | `$2613` | `EE 05`    | Variable reference  | REAL slot 5 (`B`)   |
| `$05D1`     | `$2615` | `D0`       | Keyword             | `=`                 |
| `$05D2`     | `$2616` | `EC 00 C0` | 16-bit integer      | 49152               |
| `$05D5`     | `$2619` | `C8`       | Keyword             | `+`                 |
| `$05D6`     | `$261A` | `EE 01`    | Variable reference  | REAL slot 1 (`I`)   |
| `$05D8`     | `$261C` | `CA`       | Keyword             | `*`                 |
| `$05D9`     | `$261D` | `EC 00 01` | 16-bit integer      | 256                 |
| `$05DC`     | `$2620` | `3A`       | Statement separator | `:`                 |
| `$05DD`     | `$2621` | `AD`       | Keyword             | `IF`                |
| `$05DE`     | `$2622` | `E2`       | Keyword             | `PEEK`              |
| `$05DF`     | `$2623` | `28`       | Character           | `"("`               |
| `$05E0`     | `$2624` | `EE 05`    | Variable reference  | REAL slot 5 (`B`)   |
| `$05E2`     | `$2626` | `C8`       | Keyword             | `+`                 |
| `$05E3`     | `$2627` | `EB F0`    | 8-bit integer       | 240                 |
| `$05E5`     | `$2629` | `29`       | Character           | `")"`               |
| `$05E6`     | `$262A` | `D0`       | Keyword             | `=`                 |
| `$05E7`     | `$262B` | `EB 56`    | 8-bit integer       | 86                  |
| `$05E9`     | `$262D` | `CD`       | Keyword             | `AND`               |
| `$05EA`     | `$262E` | `E2`       | Keyword             | `PEEK`              |
| `$05EB`     | `$262F` | `28`       | Character           | `"("`               |
| `$05EC`     | `$2630` | `EE 05`    | Variable reference  | REAL slot 5 (`B`)   |
| `$05EE`     | `$2632` | `C8`       | Keyword             | `+`                 |
| `$05EF`     | `$2633` | `EB F1`    | 8-bit integer       | 241                 |
| `$05F1`     | `$2635` | `29`       | Character           | `")"`               |
| `$05F2`     | `$2636` | `D0`       | Keyword             | `=`                 |
| `$05F3`     | `$2637` | `EB 43`    | 8-bit integer       | 67                  |
| `$05F5`     | `$2639` | `C4`       | Keyword             | `THEN`              |
| `$05F6`     | `$263A` | `EE 04`    | Variable reference  | REAL slot 4 (`SL`)  |
| `$05F8`     | `$263C` | `D0`       | Keyword             | `=`                 |
| `$05F9`     | `$263D` | `EE 01`    | Variable reference  | REAL slot 1 (`I`)   |
| `$05FB`     | `$263F` | `3A`       | Statement separator | `:`                 |
| `$05FC`     | `$2640` | `EE 0A`    | Variable reference  | REAL slot 10 (`VC`) |
| `$05FE`     | `$2642` | `D0`       | Keyword             | `=`                 |
| `$05FF`     | `$2643` | `E2`       | Keyword             | `PEEK`              |
| `$0600`     | `$2644` | `28`       | Character           | `"("`               |
| `$0601`     | `$2645` | `EE 05`    | Variable reference  | REAL slot 5 (`B`)   |
| `$0603`     | `$2647` | `C8`       | Keyword             | `+`                 |
| `$0604`     | `$2648` | `EB F2`    | 8-bit integer       | 242                 |
| `$0606`     | `$264A` | `29`       | Character           | `")"`               |
| `$0607`     | `$264B` | `00`       | Line terminator     | `$00`               |

### Line 1020

| File offset | Address | Bytes   | Field               | Value    |
| ----------- | ------- | ------- | ------------------- | -------- |
| `$0608`     | `$264C` | `54 26` | Next line           | `$2654`  |
| `$060A`     | `$264E` | `FC 03` | Line number         | 1020     |
| `$060C`     | `$2650` | `82`    | Keyword             | `NEXT`   |
| `$060D`     | `$2651` | `3A`    | Statement separator | `:`      |
| `$060E`     | `$2652` | `B1`    | Keyword             | `RETURN` |
| `$060F`     | `$2653` | `00`    | Line terminator     | `$00`    |

### Line 1100

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0610`     | `$2654` | `59 26` | Next line       | `$2659` |
| `$0612`     | `$2656` | `4C 04` | Line number     | 1100    |
| `$0614`     | `$2658` | `00`    | Line terminator | `$00`   |

### Line 1105

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0615`     | `$2659` | `5E 26` | Next line       | `$265E` |
| `$0617`     | `$265B` | `51 04` | Line number     | 1105    |
| `$0619`     | `$265D` | `00`    | Line terminator | `$00`   |

### Line 1110

| File offset | Address | Bytes   | Field               | Value               |
| ----------- | ------- | ------- | ------------------- | ------------------- |
| `$061A`     | `$265E` | `77 26` | Next line           | `$2677`             |
| `$061C`     | `$2660` | `56 04` | Line number         | 1110                |
| `$061E`     | `$2662` | `EE 09` | Variable reference  | REAL slot 9 (`CO`)  |
| `$0620`     | `$2664` | `D0`    | Keyword             | `=`                 |
| `$0621`     | `$2665` | `EE 04` | Variable reference  | REAL slot 4 (`SL`)  |
| `$0623`     | `$2667` | `CF`    | Keyword             | `>`                 |
| `$0624`     | `$2668` | `EB 00` | 8-bit integer       | 0                   |
| `$0626`     | `$266A` | `CD`    | Keyword             | `AND`               |
| `$0627`     | `$266B` | `EE 0A` | Variable reference  | REAL slot 10 (`VC`) |
| `$0629`     | `$266D` | `CF`    | Keyword             | `>`                 |
| `$062A`     | `$266E` | `EB 03` | 8-bit integer       | 3                   |
| `$062C`     | `$2670` | `3A`    | Statement separator | `:`                 |
| `$062D`     | `$2671` | `F0 04` | Variable reference  | STR slot 4 (`CR$`)  |
| `$062F`     | `$2673` | `D0`    | Keyword             | `=`                 |
| `$0630`     | `$2674` | `F5 00` | String literal      | 0 bytes, `""`       |
| `$0632`     | `$2676` | `00`    | Line terminator     | `$00`               |

### Line 1115

| File offset | Address | Bytes                                          | Field               | Value                       |
| ----------- | ------- | ---------------------------------------------- | ------------------- | --------------------------- |
| `$0633`     | `$2677` | `BF 26`                                        | Next line           | `$26BF`                     |
| `$0635`     | `$2679` | `5B 04`                                        | Line number         | 1115                        |
| `$0637`     | `$267B` | `BA`                                           | Keyword             | `PRINT`                     |
| `$0638`     | `$267C` | `F0 00`                                        | Variable reference  | STR slot 0 (`D$`)           |
| `$063A`     | `$267E` | `F5 0D 42 4C 4F 41 44 20 4D 45 4E 55 2E 46 58` | String literal      | 13 bytes, `"BLOAD MENU.FX"` |
| `$0649`     | `$268D` | `3A`                                           | Statement separator | `:`                         |
| `$064A`     | `$268E` | `B9`                                           | Keyword             | `POKE`                      |
| `$064B`     | `$268F` | `EC 00 24`                                     | 16-bit integer      | 9216                        |
| `$064E`     | `$2692` | `2C`                                           | Character           | `","`                       |
| `$064F`     | `$2693` | `28`                                           | Character           | `"("`                       |
| `$0650`     | `$2694` | `EB C0`                                        | 8-bit integer       | 192                         |
| `$0652`     | `$2696` | `C8`                                           | Keyword             | `+`                         |
| `$0653`     | `$2697` | `EE 04`                                        | Variable reference  | REAL slot 4 (`SL`)          |
| `$0655`     | `$2699` | `29`                                           | Character           | `")"`                       |
| `$0656`     | `$269A` | `CA`                                           | Keyword             | `*`                         |
| `$0657`     | `$269B` | `EE 09`                                        | Variable reference  | REAL slot 9 (`CO`)          |
| `$0659`     | `$269D` | `3A`                                           | Statement separator | `:`                         |
| `$065A`     | `$269E` | `B9`                                           | Keyword             | `POKE`                      |
| `$065B`     | `$269F` | `EC F5 03`                                     | 16-bit integer      | 1013                        |
| `$065E`     | `$26A2` | `2C`                                           | Character           | `","`                       |
| `$065F`     | `$26A3` | `EB 4C`                                        | 8-bit integer       | 76                          |
| `$0661`     | `$26A5` | `3A`                                           | Statement separator | `:`                         |
| `$0662`     | `$26A6` | `B9`                                           | Keyword             | `POKE`                      |
| `$0663`     | `$26A7` | `EC F6 03`                                     | 16-bit integer      | 1014                        |
| `$0666`     | `$26AA` | `2C`                                           | Character           | `","`                       |
| `$0667`     | `$26AB` | `EB 01`                                        | 8-bit integer       | 1                           |
| `$0669`     | `$26AD` | `3A`                                           | Statement separator | `:`                         |
| `$066A`     | `$26AE` | `B9`                                           | Keyword             | `POKE`                      |
| `$066B`     | `$26AF` | `EC F7 03`                                     | 16-bit integer      | 1015                        |
| `$066E`     | `$26B2` | `2C`                                           | Character           | `","`                       |
| `$066F`     | `$26B3` | `EB 24`                                        | 8-bit integer       | 36                          |
| `$0671`     | `$26B5` | `3A`                                           | Statement separator | `:`                         |
| `$0672`     | `$26B6` | `AD`                                           | Keyword             | `IF`                        |
| `$0673`     | `$26B7` | `EE 09`                                        | Variable reference  | REAL slot 9 (`CO`)          |
| `$0675`     | `$26B9` | `D0`                                           | Keyword             | `=`                         |
| `$0676`     | `$26BA` | `EB 00`                                        | 8-bit integer       | 0                           |
| `$0678`     | `$26BC` | `C4`                                           | Keyword             | `THEN`                      |
| `$0679`     | `$26BD` | `B1`                                           | Keyword             | `RETURN`                    |
| `$067A`     | `$26BE` | `00`                                           | Line terminator     | `$00`                       |

### Line 1120

| File offset | Address | Bytes            | Field               | Value              |
| ----------- | ------- | ---------------- | ------------------- | ------------------ |
| `$067B`     | `$26BF` | `E3 26`          | Next line           | `$26E3`            |
| `$067D`     | `$26C1` | `60 04`          | Line number         | 1120               |
| `$067F`     | `$26C3` | `BA`             | Keyword             | `PRINT`            |
| `$0680`     | `$26C4` | `F0 00`          | Variable reference  | STR slot 0 (`D$`)  |
| `$0682`     | `$26C6` | `F5 03 50 52 23` | String literal      | 3 bytes, `"PR#"`   |
| `$0687`     | `$26CB` | `EE 04`          | Variable reference  | REAL slot 4 (`SL`) |
| `$0689`     | `$26CD` | `3A`             | Statement separator | `:`                |
| `$068A`     | `$26CE` | `F0 04`          | Variable reference  | STR slot 4 (`CR$`) |
| `$068C`     | `$26D0` | `D0`             | Keyword             | `=`                |
| `$068D`     | `$26D1` | `E7`             | Keyword             | `CHR$`             |
| `$068E`     | `$26D2` | `28`             | Character           | `"("`              |
| `$068F`     | `$26D3` | `EB 03`          | 8-bit integer       | 3                  |
| `$0691`     | `$26D5` | `29`             | Character           | `")"`              |
| `$0692`     | `$26D6` | `C8`             | Keyword             | `+`                |
| `$0693`     | `$26D7` | `F5 01 30`       | String literal      | 1 bytes, `"0"`     |
| `$0696`     | `$26DA` | `C8`             | Keyword             | `+`                |
| `$0697`     | `$26DB` | `E7`             | Keyword             | `CHR$`             |
| `$0698`     | `$26DC` | `28`             | Character           | `"("`              |
| `$0699`     | `$26DD` | `EB 7F`          | 8-bit integer       | 127                |
| `$069B`     | `$26DF` | `29`             | Character           | `")"`              |
| `$069C`     | `$26E0` | `3A`             | Statement separator | `:`                |
| `$069D`     | `$26E1` | `B1`             | Keyword             | `RETURN`           |
| `$069E`     | `$26E2` | `00`             | Line terminator     | `$00`              |

### Line 2000

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$069F`     | `$26E3` | `E8 26` | Next line       | `$26E8` |
| `$06A1`     | `$26E5` | `D0 07` | Line number     | 2000    |
| `$06A3`     | `$26E7` | `00`    | Line terminator | `$00`   |

### Line 2001

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$06A4`     | `$26E8` | `32 27`                                                                                                                | Next line       | `$2732`                                   |
| `$06A6`     | `$26EA` | `D1 07`                                                                                                                | Line number     | 2001                                      |
| `$06A8`     | `$26EC` | `83 31 27`                                                                                                             | DATA            | Ends at `$2731`                           |
| `$06AB`     | `$26EF` | `F5 05 49 4E 54 52 4F`                                                                                                 | DATA item       | `"INTRO"`                                 |
| `$06B2`     | `$26F6` | `EB 01`                                                                                                                | DATA item       | 1                                         |
| `$06B4`     | `$26F8` | `F5 0F 44 65 6D 6F 73 63 65 6E 65 20 69 6E 74 72 6F`                                                                   | DATA item       | `"Demoscene intro"`                       |
| `$06C5`     | `$2709` | `F5 25 41 20 6C 6F 67 6F 2C 20 72 61 69 6E 62 6F 77 73 20 61 6E 64 20 6C 65 74 74 65 72 73 20 63 6F 6C 6F 75 72 65 64` | DATA item       | `"A logo, rainbows and letters coloured"` |
| `$06EC`     | `$2730` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$06ED`     | `$2731` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2002

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$06EE`     | `$2732` | `93 27`                                                                                                                   | Next line       | `$2793`                                    |
| `$06F0`     | `$2734` | `D2 07`                                                                                                                   | Line number     | 2002                                       |
| `$06F2`     | `$2736` | `83 92 27`                                                                                                                | DATA            | Ends at `$2792`                            |
| `$06F5`     | `$2739` | `F5 26 62 79 20 70 61 6C 65 74 74 65 20 63 79 63 6C 69 6E 67 2C 20 61 20 73 69 6E 65 20 73 63 72 6F 6C 6C 65 72 20 6F 66` | DATA item       | `"by palette cycling, a sine scroller of"` |
| `$071D`     | `$2761` | `F5 23 73 70 72 69 74 65 73 2C 20 73 74 61 72 73 2C 20 61 20 4D 4F 44 20 61 6E 64 20 69 74 73 20 62 61 72 73 2E`          | DATA item       | `"sprites, stars, a MOD and its bars."`    |
| `$0742`     | `$2786` | `F5 09 45 73 63 20 71 75 69 74 73`                                                                                        | DATA item       | `"Esc quits"`                              |
| `$074D`     | `$2791` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$074E`     | `$2792` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2003

| File offset | Address | Bytes                                                                                                               | Field           | Value                                    |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------- | --------------- | ---------------------------------------- |
| `$074F`     | `$2793` | `DE 27`                                                                                                             | Next line       | `$27DE`                                  |
| `$0751`     | `$2795` | `D3 07`                                                                                                             | Line number     | 2003                                     |
| `$0753`     | `$2797` | `83 DD 27`                                                                                                          | DATA            | Ends at `$27DD`                          |
| `$0756`     | `$279A` | `F5 07 43 59 43 4C 49 4E 47`                                                                                        | DATA item       | `"CYCLING"`                              |
| `$075F`     | `$27A3` | `EB 00`                                                                                                             | DATA item       | 0                                        |
| `$0761`     | `$27A5` | `F5 0F 50 61 6C 65 74 74 65 20 63 79 63 6C 69 6E 67`                                                                | DATA item       | `"Palette cycling"`                      |
| `$0772`     | `$27B6` | `F5 24 41 20 77 61 74 65 72 66 61 6C 6C 2C 20 61 20 6C 61 6B 65 2C 20 6C 61 76 61 20 61 6E 64 20 73 74 61 72 73 3A` | DATA item       | `"A waterfall, a lake, lava and stars:"` |
| `$0798`     | `$27DC` | `00`                                                                                                                | DATA terminator | `$00`                                    |
| `$0799`     | `$27DD` | `00`                                                                                                                | Line terminator | `$00`                                    |

### Line 2004

| File offset | Address | Bytes                                                                                                                        | Field           | Value                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------- |
| `$079A`     | `$27DE` | `45 28`                                                                                                                      | Next line       | `$2845`                                     |
| `$079C`     | `$27E0` | `D4 07`                                                                                                                      | Line number     | 2004                                        |
| `$079E`     | `$27E2` | `83 44 28`                                                                                                                   | DATA            | Ends at `$2844`                             |
| `$07A1`     | `$27E5` | `F5 27 6F 6E 6C 79 20 74 68 65 20 70 61 6C 65 74 74 65 20 6D 6F 76 65 73 2C 20 34 20 72 61 6E 67 65 73 20 63 79 63 6C 65 64` | DATA item       | `"only the palette moves, 4 ranges cycled"` |
| `$07CA`     | `$280E` | `F5 26 62 79 20 74 68 65 20 63 61 72 64 3B 20 74 68 65 20 36 35 30 32 20 77 61 69 74 73 20 66 6F 72 20 61 20 6B 65 79 2E`    | DATA item       | `"by the card; the 6502 waits for a key."`  |
| `$07F2`     | `$2836` | `F5 0B 41 20 6B 65 79 20 71 75 69 74 73`                                                                                     | DATA item       | `"A key quits"`                             |
| `$07FF`     | `$2843` | `00`                                                                                                                         | DATA terminator | `$00`                                       |
| `$0800`     | `$2844` | `00`                                                                                                                         | Line terminator | `$00`                                       |

### Line 2005

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$0801`     | `$2845` | `90 28`                                                                                                                   | Next line       | `$2890`                                    |
| `$0803`     | `$2847` | `D5 07`                                                                                                                   | Line number     | 2005                                       |
| `$0805`     | `$2849` | `83 8F 28`                                                                                                                | DATA            | Ends at `$288F`                            |
| `$0808`     | `$284C` | `F5 04 4B 45 59 53`                                                                                                       | DATA item       | `"KEYS"`                                   |
| `$080E`     | `$2852` | `EB 01`                                                                                                                   | DATA item       | 1                                          |
| `$0810`     | `$2854` | `F5 10 53 61 6D 70 6C 65 64 20 6B 65 79 62 6F 61 72 64`                                                                   | DATA item       | `"Sampled keyboard"`                       |
| `$0822`     | `$2866` | `F5 26 41 20 73 6F 6E 67 27 73 20 73 61 6D 70 6C 65 73 20 70 6C 61 79 65 64 20 62 79 20 74 68 65 20 6B 65 79 73 20 6F 72` | DATA item       | `"A song's samples played by the keys or"` |
| `$084A`     | `$288E` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$084B`     | `$288F` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2006

| File offset | Address | Bytes                                                                                                                        | Field           | Value                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------- |
| `$084C`     | `$2890` | `09 29`                                                                                                                      | Next line       | `$2909`                                     |
| `$084E`     | `$2892` | `D6 07`                                                                                                                      | Line number     | 2006                                        |
| `$0850`     | `$2894` | `83 08 29`                                                                                                                   | DATA            | Ends at `$2908`                             |
| `$0853`     | `$2897` | `F5 26 74 68 65 20 6D 6F 75 73 65 3A 20 38 20 76 6F 69 63 65 73 2C 20 67 6C 6F 77 69 6E 67 20 6B 65 79 73 2C 20 74 68 65`    | DATA item       | `"the mouse: 8 voices, glowing keys, the"`  |
| `$087B`     | `$28BF` | `F5 27 70 69 74 63 68 20 62 65 6E 74 20 62 79 20 3C 2D 20 2D 3E 2C 20 70 61 6E 6E 65 64 20 62 79 20 74 68 65 20 6B 65 79 2E` | DATA item       | `"pitch bent by <- ->, panned by the key."` |
| `$08A4`     | `$28E8` | `F5 1D 54 61 62 3A 20 61 6E 6F 74 68 65 72 20 73 6F 75 6E 64 20 20 45 73 63 20 71 75 69 74 73`                               | DATA item       | `"Tab: another sound  Esc quits"`           |
| `$08C3`     | `$2907` | `00`                                                                                                                         | DATA terminator | `$00`                                       |
| `$08C4`     | `$2908` | `00`                                                                                                                         | Line terminator | `$00`                                       |

### Line 2007

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$08C5`     | `$2909` | `56 29`                                                                                                                | Next line       | `$2956`                                   |
| `$08C7`     | `$290B` | `D7 07`                                                                                                                | Line number     | 2007                                      |
| `$08C9`     | `$290D` | `83 55 29`                                                                                                             | DATA            | Ends at `$2955`                           |
| `$08CC`     | `$2910` | `F5 08 42 52 45 41 4B 4F 55 54`                                                                                        | DATA item       | `"BREAKOUT"`                              |
| `$08D6`     | `$291A` | `EB 00`                                                                                                                | DATA item       | 0                                         |
| `$08D8`     | `$291C` | `F5 0F 53 74 65 72 65 6F 20 62 72 65 61 6B 6F 75 74`                                                                   | DATA item       | `"Stereo breakout"`                       |
| `$08E9`     | `$292D` | `F5 25 42 72 69 63 6B 73 20 74 65 78 74 75 72 65 64 20 62 79 20 50 41 54 38 3B 20 74 68 65 20 68 69 74 73 20 61 72 65` | DATA item       | `"Bricks textured by PAT8; the hits are"` |
| `$0910`     | `$2954` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$0911`     | `$2955` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2008

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$0912`     | `$2956` | `D5 29`                                                                                                                   | Next line       | `$29D5`                                    |
| `$0914`     | `$2958` | `D8 07`                                                                                                                   | Line number     | 2008                                       |
| `$0916`     | `$295A` | `83 D4 29`                                                                                                                | DATA            | Ends at `$29D4`                            |
| `$0919`     | `$295D` | `F5 26 74 68 65 20 63 61 72 64 27 73 20 63 6F 6C 6C 69 73 69 6F 6E 20 6D 61 73 6B 73 2C 20 65 61 63 68 20 73 6F 75 6E 64` | DATA item       | `"the card's collision masks, each sound"` |
| `$0941`     | `$2985` | `F5 26 70 61 6E 6E 65 64 20 74 6F 20 74 68 65 20 62 61 6C 6C 2C 20 70 69 74 63 68 65 64 20 62 79 20 74 68 65 20 72 6F 77` | DATA item       | `"panned to the ball, pitched by the row"` |
| `$0969`     | `$29AD` | `F5 24 3C 2D 20 2D 3E 2F 6D 6F 75 73 65 20 20 53 70 61 63 65 20 73 65 72 76 65 73 20 20 45 73 63 20 71 75 69 74 73`       | DATA item       | `"<- ->/mouse  Space serves  Esc quits"`   |
| `$098F`     | `$29D3` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$0990`     | `$29D4` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2010

| File offset | Address | Bytes                                                                                                                        | Field           | Value                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------- |
| `$0991`     | `$29D5` | `23 2A`                                                                                                                      | Next line       | `$2A23`                                     |
| `$0993`     | `$29D7` | `DA 07`                                                                                                                      | Line number     | 2010                                        |
| `$0995`     | `$29D9` | `83 22 2A`                                                                                                                   | DATA            | Ends at `$2A22`                             |
| `$0998`     | `$29DC` | `F5 08 49 4E 56 41 44 45 52 53`                                                                                              | DATA item       | `"INVADERS"`                                |
| `$09A2`     | `$29E6` | `EB 00`                                                                                                                      | DATA item       | 0                                           |
| `$09A4`     | `$29E8` | `F5 0E 53 70 61 63 65 20 69 6E 76 61 64 65 72 73`                                                                            | DATA item       | `"Space invaders"`                          |
| `$09B4`     | `$29F8` | `F5 27 41 20 66 6F 72 6D 61 74 69 6F 6E 20 6F 66 20 32 34 20 61 6C 69 65 6E 73 20 6D 61 72 63 68 69 6E 67 20 64 6F 77 6E 2C` | DATA item       | `"A formation of 24 aliens marching down,"` |
| `$09DD`     | `$2A21` | `00`                                                                                                                         | DATA terminator | `$00`                                       |
| `$09DE`     | `$2A22` | `00`                                                                                                                         | Line terminator | `$00`                                       |

### Line 2015

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$09DF`     | `$2A23` | `91 2A`                                                                                                                   | Next line       | `$2A91`                                    |
| `$09E1`     | `$2A25` | `DF 07`                                                                                                                   | Line number     | 2015                                       |
| `$09E3`     | `$2A27` | `83 90 2A`                                                                                                                | DATA            | Ends at `$2A90`                            |
| `$09E6`     | `$2A2A` | `F5 26 61 6C 6C 20 68 61 72 64 77 61 72 65 20 73 70 72 69 74 65 73 3B 20 74 68 65 20 68 69 74 73 20 61 72 65 20 74 68 65` | DATA item       | `"all hardware sprites; the hits are the"` |
| `$0A0E`     | `$2A52` | `F5 17 63 61 72 64 27 73 20 63 6F 6C 6C 69 73 69 6F 6E 20 6D 61 73 6B 73 2E`                                              | DATA item       | `"card's collision masks."`                |
| `$0A27`     | `$2A6B` | `F5 22 3C 2D 20 2D 3E 20 6D 6F 76 65 20 20 53 70 61 63 65 20 66 69 72 65 73 20 20 45 73 63 20 71 75 69 74 73`             | DATA item       | `"<- -> move  Space fires  Esc quits"`     |
| `$0A4B`     | `$2A8F` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$0A4C`     | `$2A90` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2016

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$0A4D`     | `$2A91` | `D2 2A`                                                                                                                   | Next line       | `$2AD2`                                    |
| `$0A4F`     | `$2A93` | `E0 07`                                                                                                                   | Line number     | 2016                                       |
| `$0A51`     | `$2A95` | `83 D1 2A`                                                                                                                | DATA            | Ends at `$2AD1`                            |
| `$0A54`     | `$2A98` | `F5 05 50 41 49 4E 54`                                                                                                    | DATA item       | `"PAINT"`                                  |
| `$0A5B`     | `$2A9F` | `EB 00`                                                                                                                   | DATA item       | 0                                          |
| `$0A5D`     | `$2AA1` | `F5 05 50 61 69 6E 74`                                                                                                    | DATA item       | `"Paint"`                                  |
| `$0A64`     | `$2AA8` | `F5 26 41 20 70 61 69 6E 74 20 70 72 6F 67 72 61 6D 20 77 69 74 68 20 74 68 65 20 6D 6F 75 73 65 3A 20 50 41 54 38 27 73` | DATA item       | `"A paint program with the mouse: PAT8's"` |
| `$0A8C`     | `$2AD0` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$0A8D`     | `$2AD1` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2017

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$0A8E`     | `$2AD2` | `3F 2B`                                                                                                                | Next line       | `$2B3F`                                   |
| `$0A90`     | `$2AD4` | `E1 07`                                                                                                                | Line number     | 2017                                      |
| `$0A92`     | `$2AD6` | `83 3E 2B`                                                                                                             | DATA            | Ends at `$2B3E`                           |
| `$0A95`     | `$2AD9` | `F5 25 66 69 6C 6C 20 70 61 74 74 65 72 6E 73 2C 20 43 4F 50 59 20 58 4F 52 20 72 75 62 62 65 72 20 62 61 6E 64 73 2C` | DATA item       | `"fill patterns, COPY XOR rubber bands,"` |
| `$0ABC`     | `$2B00` | `F5 23 46 49 4C 4C 65 64 20 73 74 72 6F 6B 65 73 2E 20 31 2D 34 20 74 6F 6F 6C 73 20 20 43 20 63 6C 65 61 72 73`       | DATA item       | `"FILLed strokes. 1-4 tools  C clears"`   |
| `$0AE1`     | `$2B25` | `F5 16 42 20 70 61 70 65 72 3D 70 65 6E 20 20 45 73 63 20 71 75 69 74 73`                                              | DATA item       | `"B paper=pen  Esc quits"`                |
| `$0AF9`     | `$2B3D` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$0AFA`     | `$2B3E` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2020

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$0AFB`     | `$2B3F` | `8A 2B`                                                                                                                   | Next line       | `$2B8A`                                    |
| `$0AFD`     | `$2B41` | `E4 07`                                                                                                                   | Line number     | 2020                                       |
| `$0AFF`     | `$2B43` | `83 89 2B`                                                                                                                | DATA            | Ends at `$2B89`                            |
| `$0B02`     | `$2B46` | `F5 0A 50 4C 41 54 46 4F 52 4D 45 52`                                                                                     | DATA item       | `"PLATFORMER"`                             |
| `$0B0E`     | `$2B52` | `EB 00`                                                                                                                   | DATA item       | 0                                          |
| `$0B10`     | `$2B54` | `F5 0A 50 6C 61 74 66 6F 72 6D 65 72`                                                                                     | DATA item       | `"Platformer"`                             |
| `$0B1C`     | `$2B60` | `F5 26 41 20 6C 65 76 65 6C 20 38 20 73 63 72 65 65 6E 73 20 77 69 64 65 20 73 63 72 6F 6C 6C 65 64 20 62 79 20 74 68 65` | DATA item       | `"A level 8 screens wide scrolled by the"` |
| `$0B44`     | `$2B88` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$0B45`     | `$2B89` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2025

| File offset | Address | Bytes                                                                                                                        | Field           | Value                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------- |
| `$0B46`     | `$2B8A` | `F2 2B`                                                                                                                      | Next line       | `$2BF2`                                     |
| `$0B48`     | `$2B8C` | `E9 07`                                                                                                                      | Line number     | 2025                                        |
| `$0B4A`     | `$2B8E` | `83 F1 2B`                                                                                                                   | DATA            | Ends at `$2BF1`                             |
| `$0B4D`     | `$2B91` | `F5 27 63 61 72 64 20 28 44 49 53 50 4C 41 59 29 3A 20 61 20 68 65 72 6F 2C 20 62 6C 6F 62 73 20 74 6F 20 73 74 6F 6D 70 2C` | DATA item       | `"card (DISPLAY): a hero, blobs to stomp,"` |
| `$0B76`     | `$2BBA` | `F5 11 3F 20 62 6C 6F 63 6B 73 20 74 6F 20 62 75 6D 70 2E`                                                                   | DATA item       | `"? blocks to bump."`                       |
| `$0B89`     | `$2BCD` | `F5 21 3C 2D 20 2D 3E 20 72 75 6E 20 20 53 70 61 63 65 20 6A 75 6D 70 73 20 20 45 73 63 20 71 75 69 74 73`                   | DATA item       | `"<- -> run  Space jumps  Esc quits"`       |
| `$0BAC`     | `$2BF0` | `00`                                                                                                                         | DATA terminator | `$00`                                       |
| `$0BAD`     | `$2BF1` | `00`                                                                                                                         | Line terminator | `$00`                                       |

### Line 2030

| File offset | Address | Bytes                                                                                                                        | Field           | Value                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------- |
| `$0BAE`     | `$2BF2` | `3C 2C`                                                                                                                      | Next line       | `$2C3C`                                     |
| `$0BB0`     | `$2BF4` | `EE 07`                                                                                                                      | Line number     | 2030                                        |
| `$0BB2`     | `$2BF6` | `83 3B 2C`                                                                                                                   | DATA            | Ends at `$2C3B`                             |
| `$0BB5`     | `$2BF9` | `F5 04 57 41 4C 4B`                                                                                                          | DATA item       | `"WALK"`                                    |
| `$0BBB`     | `$2BFF` | `EB 00`                                                                                                                      | DATA item       | 0                                           |
| `$0BBD`     | `$2C01` | `F5 0E 57 61 6C 6B 69 6E 67 20 73 70 72 69 74 65`                                                                            | DATA item       | `"Walking sprite"`                          |
| `$0BCD`     | `$2C11` | `F5 27 41 20 63 68 61 72 61 63 74 65 72 20 77 61 6C 6B 69 6E 67 3A 20 61 20 73 70 72 69 74 65 20 61 6E 69 6D 61 74 65 64 2C` | DATA item       | `"A character walking: a sprite animated,"` |
| `$0BF6`     | `$2C3A` | `00`                                                                                                                         | DATA terminator | `$00`                                       |
| `$0BF7`     | `$2C3B` | `00`                                                                                                                         | Line terminator | `$00`                                       |

### Line 2035

| File offset | Address | Bytes                                                                                                         | Field           | Value                                  |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------- | --------------- | -------------------------------------- |
| `$0BF8`     | `$2C3C` | `A0 2C`                                                                                                       | Next line       | `$2CA0`                                |
| `$0BFA`     | `$2C3E` | `F3 07`                                                                                                       | Line number     | 2035                                   |
| `$0BFC`     | `$2C40` | `83 9F 2C`                                                                                                    | DATA            | Ends at `$2C9F`                        |
| `$0BFF`     | `$2C43` | `F5 22 66 6C 69 70 70 65 64 2C 20 64 72 61 77 6E 20 62 65 68 69 6E 64 20 61 20 74 72 65 65 20 61 6E 64 20 61` | DATA item       | `"flipped, drawn behind a tree and a"` |
| `$0C23`     | `$2C67` | `F5 13 72 6F 63 6B 20 6F 66 20 74 68 65 20 62 69 74 6D 61 70 2E`                                              | DATA item       | `"rock of the bitmap."`                |
| `$0C38`     | `$2C7C` | `F5 20 48 6F 6C 64 20 3C 2D 20 6F 72 20 2D 3E 20 74 6F 20 77 61 6C 6B 20 20 45 73 63 20 71 75 69 74 73`       | DATA item       | `"Hold <- or -> to walk  Esc quits"`   |
| `$0C5A`     | `$2C9E` | `00`                                                                                                          | DATA terminator | `$00`                                  |
| `$0C5B`     | `$2C9F` | `00`                                                                                                          | Line terminator | `$00`                                  |

### Line 2040

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$0C5C`     | `$2CA0` | `EF 2C`                                                                                                          | Next line       | `$2CEF`                                 |
| `$0C5E`     | `$2CA2` | `F8 07`                                                                                                          | Line number     | 2040                                    |
| `$0C60`     | `$2CA4` | `83 EE 2C`                                                                                                       | DATA            | Ends at `$2CEE`                         |
| `$0C63`     | `$2CA7` | `F5 0A 43 4F 4C 4C 49 53 49 4F 4E 53`                                                                            | DATA item       | `"COLLISIONS"`                          |
| `$0C6F`     | `$2CB3` | `EB 00`                                                                                                          | DATA item       | 0                                       |
| `$0C71`     | `$2CB5` | `F5 11 53 70 72 69 74 65 20 63 6F 6C 6C 69 73 69 6F 6E 73`                                                       | DATA item       | `"Sprite collisions"`                   |
| `$0C84`     | `$2CC8` | `F5 23 38 20 62 61 6C 6C 73 20 62 6F 75 6E 63 69 6E 67 20 61 63 72 6F 73 73 20 62 6C 6F 63 6B 73 3A 20 74 68 65` | DATA item       | `"8 balls bouncing across blocks: the"` |
| `$0CA9`     | `$2CED` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$0CAA`     | `$2CEE` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2045

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$0CAB`     | `$2CEF` | `4D 2D`                                                                                                                   | Next line       | `$2D4D`                                    |
| `$0CAD`     | `$2CF1` | `FD 07`                                                                                                                   | Line number     | 2045                                       |
| `$0CAF`     | `$2CF3` | `83 4C 2D`                                                                                                                | DATA            | Ends at `$2D4C`                            |
| `$0CB2`     | `$2CF6` | `F5 26 70 61 6E 65 6C 20 6C 69 67 68 74 73 20 74 68 65 20 63 6F 6C 6C 69 73 69 6F 6E 20 62 69 74 73 2C 20 77 68 69 74 65` | DATA item       | `"panel lights the collision bits, white"` |
| `$0CDA`     | `$2D1E` | `F5 1B 61 20 62 61 6C 6C 20 68 69 74 2C 20 72 65 64 20 74 68 65 20 62 69 74 6D 61 70 2E`                                  | DATA item       | `"a ball hit, red the bitmap."`            |
| `$0CF7`     | `$2D3B` | `F5 0E 41 20 6B 65 79 20 73 74 6F 70 73 20 69 74`                                                                         | DATA item       | `"A key stops it"`                         |
| `$0D07`     | `$2D4B` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$0D08`     | `$2D4C` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2050

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$0D09`     | `$2D4D` | `93 2D`                                                                                                          | Next line       | `$2D93`                                 |
| `$0D0B`     | `$2D4F` | `02 08`                                                                                                          | Line number     | 2050                                    |
| `$0D0D`     | `$2D51` | `83 92 2D`                                                                                                       | DATA            | Ends at `$2D92`                         |
| `$0D10`     | `$2D54` | `F5 06 45 58 50 41 4E 44`                                                                                        | DATA item       | `"EXPAND"`                              |
| `$0D18`     | `$2D5C` | `EB 00`                                                                                                          | DATA item       | 0                                       |
| `$0D1A`     | `$2D5E` | `F5 0C 31 62 70 70 20 74 6F 20 38 62 70 70`                                                                      | DATA item       | `"1bpp to 8bpp"`                        |
| `$0D28`     | `$2D6C` | `F5 23 45 58 50 41 4E 44 3A 20 61 20 31 62 70 70 20 66 72 61 6D 65 20 66 72 6F 6D 20 74 68 65 20 2F 2F 65 27 73` | DATA item       | `"EXPAND: a 1bpp frame from the //e's"` |
| `$0D4D`     | `$2D91` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$0D4E`     | `$2D92` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2055

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$0D4F`     | `$2D93` | `F5 2D`                                                                                                                | Next line       | `$2DF5`                                   |
| `$0D51`     | `$2D95` | `07 08`                                                                                                                | Line number     | 2055                                      |
| `$0D53`     | `$2D97` | `83 F4 2D`                                                                                                             | DATA            | Ends at `$2DF4`                           |
| `$0D56`     | `$2D9A` | `F5 25 6D 65 6D 6F 72 79 20 74 6F 20 38 62 70 70 20 69 6E 20 56 52 41 4D 2C 20 61 20 74 65 78 74 20 69 6E 20 74 68 65` | DATA item       | `"memory to 8bpp in VRAM, a text in the"` |
| `$0D7D`     | `$2DC1` | `F5 1E 63 61 72 64 27 73 20 52 4F 4D 20 66 6F 6E 74 2C 20 69 6E 20 33 32 30 78 32 30 30 78 38 2E`                      | DATA item       | `"card's ROM font, in 320x200x8."`        |
| `$0D9D`     | `$2DE1` | `F5 10 41 20 6B 65 79 20 63 6F 6D 65 73 20 62 61 63 6B`                                                                | DATA item       | `"A key comes back"`                      |
| `$0DAF`     | `$2DF3` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$0DB0`     | `$2DF4` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2080

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$0DB1`     | `$2DF5` | `38 2E`                                                                                                          | Next line       | `$2E38`                                 |
| `$0DB3`     | `$2DF7` | `20 08`                                                                                                          | Line number     | 2080                                    |
| `$0DB5`     | `$2DF9` | `83 37 2E`                                                                                                       | DATA            | Ends at `$2E37`                         |
| `$0DB8`     | `$2DFC` | `F5 05 46 4F 4E 54 53`                                                                                           | DATA item       | `"FONTS"`                               |
| `$0DBF`     | `$2E03` | `EB 00`                                                                                                          | DATA item       | 0                                       |
| `$0DC1`     | `$2E05` | `F5 0A 46 6F 75 72 20 66 6F 6E 74 73`                                                                            | DATA item       | `"Four fonts"`                          |
| `$0DCD`     | `$2E11` | `F5 23 46 6F 75 72 20 66 6F 6E 74 73 20 73 77 69 74 63 68 65 64 20 62 79 20 61 20 6B 65 79 3A 20 30 20 74 68 65` | DATA item       | `"Four fonts switched by a key: 0 the"` |
| `$0DF2`     | `$2E36` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$0DF3`     | `$2E37` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2085

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$0DF4`     | `$2E38` | `9B 2E`                                                                                                          | Next line       | `$2E9B`                                 |
| `$0DF6`     | `$2E3A` | `25 08`                                                                                                          | Line number     | 2085                                    |
| `$0DF8`     | `$2E3C` | `83 9A 2E`                                                                                                       | DATA            | Ends at `$2E9A`                         |
| `$0DFB`     | `$2E3F` | `F5 23 52 4F 4D 27 73 2C 20 31 2D 33 20 42 6F 73 73 2C 20 50 69 78 65 6C 6F 6E 2C 20 74 68 65 20 64 65 62 75 67` | DATA item       | `"ROM's, 1-3 Boss, Pixelon, the debug"` |
| `$0E20`     | `$2E64` | `F5 20 62 61 72 27 73 2E 20 45 73 63 20 71 75 69 74 73 20 28 74 68 65 20 66 6F 6E 74 20 6B 65 70 74 3B`          | DATA item       | `"bar's. Esc quits (the font kept;"`    |
| `$0E42`     | `$2E86` | `F5 11 52 65 73 65 74 3A 20 74 68 65 20 52 4F 4D 27 73 29`                                                       | DATA item       | `"Reset: the ROM's)"`                   |
| `$0E55`     | `$2E99` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$0E56`     | `$2E9A` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2090

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$0E57`     | `$2E9B` | `EA 2E`                                                                                                                | Next line       | `$2EEA`                                   |
| `$0E59`     | `$2E9D` | `2A 08`                                                                                                                | Line number     | 2090                                      |
| `$0E5B`     | `$2E9F` | `83 E9 2E`                                                                                                             | DATA            | Ends at `$2EE9`                           |
| `$0E5E`     | `$2EA2` | `F5 0B 53 43 52 4F 4C 4C 2E 54 45 58 54`                                                                               | DATA item       | `"SCROLL.TEXT"`                           |
| `$0E6B`     | `$2EAF` | `EB 00`                                                                                                                | DATA item       | 0                                         |
| `$0E6D`     | `$2EB1` | `F5 0E 53 63 72 6F 6C 6C 69 6E 67 20 74 65 78 74`                                                                      | DATA item       | `"Scrolling text"`                        |
| `$0E7D`     | `$2EC1` | `F5 25 54 68 65 20 74 65 78 74 20 73 63 72 65 65 6E 20 73 63 72 6F 6C 6C 65 64 20 62 79 20 74 68 65 20 63 61 72 64 2C` | DATA item       | `"The text screen scrolled by the card,"` |
| `$0EA4`     | `$2EE8` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$0EA5`     | `$2EE9` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2095

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$0EA6`     | `$2EEA` | `3F 2F`                                                                                                          | Next line       | `$2F3F`                                 |
| `$0EA8`     | `$2EEC` | `2F 08`                                                                                                          | Line number     | 2095                                    |
| `$0EAA`     | `$2EEE` | `83 3E 2F`                                                                                                       | DATA            | Ends at `$2F3E`                         |
| `$0EAD`     | `$2EF1` | `F5 23 61 20 64 6F 74 20 61 74 20 61 20 74 69 6D 65 2C 20 61 6E 79 20 77 61 79 2C 20 77 72 61 70 70 69 6E 67 2E` | DATA item       | `"a dot at a time, any way, wrapping."` |
| `$0ED2`     | `$2F16` | `F5 00`                                                                                                          | DATA item       | `""`                                    |
| `$0ED4`     | `$2F18` | `F5 23 41 72 72 6F 77 73 20 70 75 73 68 20 20 53 70 61 63 65 20 73 74 6F 70 73 20 20 45 73 63 20 71 75 69 74 73` | DATA item       | `"Arrows push  Space stops  Esc quits"` |
| `$0EF9`     | `$2F3D` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$0EFA`     | `$2F3E` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2100

| File offset | Address | Bytes                                                                                                         | Field           | Value                                  |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------- | --------------- | -------------------------------------- |
| `$0EFB`     | `$2F3F` | `89 2F`                                                                                                       | Next line       | `$2F89`                                |
| `$0EFD`     | `$2F41` | `34 08`                                                                                                       | Line number     | 2100                                   |
| `$0EFF`     | `$2F43` | `83 88 2F`                                                                                                    | DATA            | Ends at `$2F88`                        |
| `$0F02`     | `$2F46` | `F5 0A 53 43 52 4F 4C 4C 2E 4C 4F 47`                                                                         | DATA item       | `"SCROLL.LOG"`                         |
| `$0F0E`     | `$2F52` | `EB 00`                                                                                                       | DATA item       | 0                                      |
| `$0F10`     | `$2F54` | `F5 0D 53 63 72 6F 6C 6C 69 6E 67 20 6C 6F 67`                                                                | DATA item       | `"Scrolling log"`                      |
| `$0F1F`     | `$2F63` | `F5 22 41 20 6C 6F 67 20 77 69 6E 64 6F 77 20 73 63 72 6F 6C 6C 69 6E 67 20 75 70 20 61 73 20 6C 69 6E 65 73` | DATA item       | `"A log window scrolling up as lines"` |
| `$0F43`     | `$2F87` | `00`                                                                                                          | DATA terminator | `$00`                                  |
| `$0F44`     | `$2F88` | `00`                                                                                                          | Line terminator | `$00`                                  |

### Line 2105

| File offset | Address | Bytes                                                                                                                        | Field           | Value                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------- |
| `$0F45`     | `$2F89` | `DE 2F`                                                                                                                      | Next line       | `$2FDE`                                     |
| `$0F47`     | `$2F8B` | `39 08`                                                                                                                      | Line number     | 2105                                        |
| `$0F49`     | `$2F8D` | `83 DD 2F`                                                                                                                   | DATA            | Ends at `$2FDD`                             |
| `$0F4C`     | `$2F90` | `F5 27 61 72 72 69 76 65 3A 20 61 20 72 69 6E 67 20 6F 66 20 56 52 41 4D 2C 20 6E 6F 74 68 69 6E 67 20 63 6F 70 69 65 64 2E` | DATA item       | `"arrive: a ring of VRAM, nothing copied."` |
| `$0F75`     | `$2FB9` | `F5 00`                                                                                                                      | DATA item       | `""`                                        |
| `$0F77`     | `$2FBB` | `F5 1F 53 70 61 63 65 3A 20 61 20 62 75 72 73 74 20 6F 66 20 32 30 20 20 45 73 63 20 71 75 69 74 73`                         | DATA item       | `"Space: a burst of 20  Esc quits"`         |
| `$0F98`     | `$2FDC` | `00`                                                                                                                         | DATA terminator | `$00`                                       |
| `$0F99`     | `$2FDD` | `00`                                                                                                                         | Line terminator | `$00`                                       |

### Line 2110

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$0F9A`     | `$2FDE` | `36 30`                                                                                                                | Next line       | `$3036`                                   |
| `$0F9C`     | `$2FE0` | `3E 08`                                                                                                                | Line number     | 2110                                      |
| `$0F9E`     | `$2FE2` | `83 35 30`                                                                                                             | DATA            | Ends at `$3035`                           |
| `$0FA1`     | `$2FE5` | `F5 0F 53 43 52 4F 4C 4C 2E 4C 4F 47 2E 54 45 58 54`                                                                   | DATA item       | `"SCROLL.LOG.TEXT"`                       |
| `$0FB2`     | `$2FF6` | `EB 00`                                                                                                                | DATA item       | 0                                         |
| `$0FB4`     | `$2FF8` | `F5 13 53 63 72 6F 6C 6C 69 6E 67 20 6C 6F 67 2C 20 74 65 78 74`                                                       | DATA item       | `"Scrolling log, text"`                   |
| `$0FC9`     | `$300D` | `F5 25 54 68 65 20 6C 6F 67 20 69 6E 20 74 68 65 20 2F 2F 65 27 73 20 74 65 78 74 2C 20 61 20 64 6F 74 20 61 74 20 61` | DATA item       | `"The log in the //e's text, a dot at a"` |
| `$0FF0`     | `$3034` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$0FF1`     | `$3035` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2115

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$0FF2`     | `$3036` | `AA 30`                                                                                                                | Next line       | `$30AA`                                   |
| `$0FF4`     | `$3038` | `43 08`                                                                                                                | Line number     | 2115                                      |
| `$0FF6`     | `$303A` | `83 A9 30`                                                                                                             | DATA            | Ends at `$30A9`                           |
| `$0FF9`     | `$303D` | `F5 25 74 69 6D 65 3A 20 74 68 65 20 72 6F 77 20 68 61 6C 66 20 69 6E 2C 20 68 61 6C 66 20 6F 75 74 20 64 72 61 77 6E` | DATA item       | `"time: the row half in, half out drawn"` |
| `$1020`     | `$3064` | `F5 21 69 6E 20 73 6F 66 74 20 63 68 61 72 61 63 74 65 72 73 20 6F 66 20 61 20 52 41 4D 20 66 6F 6E 74 2E`             | DATA item       | `"in soft characters of a RAM font."`     |
| `$1043`     | `$3087` | `F5 1F 53 70 61 63 65 3A 20 61 20 62 75 72 73 74 20 6F 66 20 32 30 20 20 45 73 63 20 71 75 69 74 73`                   | DATA item       | `"Space: a burst of 20  Esc quits"`       |
| `$1064`     | `$30A8` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$1065`     | `$30A9` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2120

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$1066`     | `$30AA` | `FD 30`                                                                                                                | Next line       | `$30FD`                                   |
| `$1068`     | `$30AC` | `48 08`                                                                                                                | Line number     | 2120                                      |
| `$106A`     | `$30AE` | `83 FC 30`                                                                                                             | DATA            | Ends at `$30FC`                           |
| `$106D`     | `$30B1` | `F5 0A 43 4F 4C 4F 55 52 53 2E 34 30`                                                                                  | DATA item       | `"COLOURS.40"`                            |
| `$1079`     | `$30BD` | `EB 01`                                                                                                                | DATA item       | 1                                         |
| `$107B`     | `$30BF` | `F5 13 43 6F 6C 6F 75 72 73 2C 20 34 30 20 63 6F 6C 75 6D 6E 73`                                                       | DATA item       | `"Colours, 40 columns"`                   |
| `$1090`     | `$30D4` | `F5 25 54 68 65 20 63 61 72 64 27 73 20 63 6F 6E 73 6F 6C 65 3A 20 74 68 65 20 2F 2F 65 27 73 20 74 65 78 74 20 69 6E` | DATA item       | `"The card's console: the //e's text in"` |
| `$10B7`     | `$30FB` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$10B8`     | `$30FC` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2125

| File offset | Address | Bytes                                                                                                               | Field           | Value                                    |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------- | --------------- | ---------------------------------------- |
| `$10B9`     | `$30FD` | `61 31`                                                                                                             | Next line       | `$3161`                                  |
| `$10BB`     | `$30FF` | `4D 08`                                                                                                             | Line number     | 2125                                     |
| `$10BD`     | `$3101` | `83 60 31`                                                                                                          | DATA            | Ends at `$3160`                          |
| `$10C0`     | `$3104` | `F5 24 31 36 20 63 6F 6C 6F 75 72 73 2C 20 61 20 70 65 6E 20 61 6E 64 20 61 20 62 61 63 6B 67 72 6F 75 6E 64 20 61` | DATA item       | `"16 colours, a pen and a background a"` |
| `$10E6`     | `$312A` | `F5 1C 63 65 6C 6C 2E 20 49 74 20 65 6E 64 73 20 61 74 20 74 68 65 20 70 72 6F 6D 70 74 3A`                         | DATA item       | `"cell. It ends at the prompt:"`         |
| `$1104`     | `$3148` | `F5 15 52 55 4E 20 44 45 4D 4F 20 74 6F 20 63 6F 6D 65 20 62 61 63 6B`                                              | DATA item       | `"RUN DEMO to come back"`                |
| `$111B`     | `$315F` | `00`                                                                                                                | DATA terminator | `$00`                                    |
| `$111C`     | `$3160` | `00`                                                                                                                | Line terminator | `$00`                                    |

### Line 2130

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$111D`     | `$3161` | `B4 31`                                                                                                                | Next line       | `$31B4`                                   |
| `$111F`     | `$3163` | `52 08`                                                                                                                | Line number     | 2130                                      |
| `$1121`     | `$3165` | `83 B3 31`                                                                                                             | DATA            | Ends at `$31B3`                           |
| `$1124`     | `$3168` | `F5 0A 43 4F 4C 4F 55 52 53 2E 38 30`                                                                                  | DATA item       | `"COLOURS.80"`                            |
| `$1130`     | `$3174` | `EB 01`                                                                                                                | DATA item       | 1                                         |
| `$1132`     | `$3176` | `F5 13 43 6F 6C 6F 75 72 73 2C 20 38 30 20 63 6F 6C 75 6D 6E 73`                                                       | DATA item       | `"Colours, 80 columns"`                   |
| `$1147`     | `$318B` | `F5 25 54 68 65 20 63 61 72 64 27 73 20 63 6F 6E 73 6F 6C 65 20 69 6E 20 38 30 20 63 6F 6C 75 6D 6E 73 3A 20 61 6C 6C` | DATA item       | `"The card's console in 80 columns: all"` |
| `$116E`     | `$31B2` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$116F`     | `$31B3` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2135

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$1170`     | `$31B4` | `09 32`                                                                                                                   | Next line       | `$3209`                                    |
| `$1172`     | `$31B6` | `57 08`                                                                                                                   | Line number     | 2135                                       |
| `$1174`     | `$31B8` | `83 08 32`                                                                                                                | DATA            | Ends at `$3208`                            |
| `$1177`     | `$31BB` | `F5 26 74 68 65 20 70 65 6E 20 2F 20 62 61 63 6B 67 72 6F 75 6E 64 20 70 61 69 72 73 2E 20 49 74 20 65 6E 64 73 20 61 74` | DATA item       | `"the pen / background pairs. It ends at"` |
| `$119F`     | `$31E3` | `F5 0B 74 68 65 20 70 72 6F 6D 70 74 3A`                                                                                  | DATA item       | `"the prompt:"`                            |
| `$11AC`     | `$31F0` | `F5 15 52 55 4E 20 44 45 4D 4F 20 74 6F 20 63 6F 6D 65 20 62 61 63 6B`                                                    | DATA item       | `"RUN DEMO to come back"`                  |
| `$11C3`     | `$3207` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$11C4`     | `$3208` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2140

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$11C5`     | `$3209` | `53 32`                                                                                                          | Next line       | `$3253`                                 |
| `$11C7`     | `$320B` | `5C 08`                                                                                                          | Line number     | 2140                                    |
| `$11C9`     | `$320D` | `83 52 32`                                                                                                       | DATA            | Ends at `$3252`                         |
| `$11CC`     | `$3210` | `F5 09 49 4D 55 2E 54 49 4D 45 52`                                                                               | DATA item       | `"IMU.TIMER"`                           |
| `$11D7`     | `$321B` | `EB 00`                                                                                                          | DATA item       | 0                                       |
| `$11D9`     | `$321D` | `F5 0D 56 65 63 74 6F 72 65 64 20 49 52 51 73`                                                                   | DATA item       | `"Vectored IRQs"`                       |
| `$11E8`     | `$322C` | `F5 23 54 68 65 20 49 4D 55 27 73 20 74 69 6D 65 72 20 74 69 63 6B 73 20 65 76 65 72 79 20 73 65 63 6F 6E 64 3B` | DATA item       | `"The IMU's timer ticks every second;"` |
| `$120D`     | `$3251` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$120E`     | `$3252` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2145

| File offset | Address | Bytes                                                                                                         | Field           | Value                                  |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------- | --------------- | -------------------------------------- |
| `$120F`     | `$3253` | `B1 32`                                                                                                       | Next line       | `$32B1`                                |
| `$1211`     | `$3255` | `61 08`                                                                                                       | Line number     | 2145                                   |
| `$1213`     | `$3257` | `83 B0 32`                                                                                                    | DATA            | Ends at `$32B0`                        |
| `$1216`     | `$325A` | `F5 22 69 74 73 20 68 61 6E 64 6C 65 72 20 63 6F 75 6E 74 73 20 74 68 65 6D 20 61 74 20 74 68 65 20 74 6F 70` | DATA item       | `"its handler counts them at the top"` |
| `$123A`     | `$327E` | `F5 1F 72 69 67 68 74 20 6F 66 20 74 68 65 20 73 63 72 65 65 6E 2C 20 6F 6E 20 61 6E 64 20 6F 6E 2E`          | DATA item       | `"right of the screen, on and on."`    |
| `$125B`     | `$329F` | `F5 0E 52 65 73 65 74 20 73 74 6F 70 73 20 69 74`                                                             | DATA item       | `"Reset stops it"`                     |
| `$126B`     | `$32AF` | `00`                                                                                                          | DATA terminator | `$00`                                  |
| `$126C`     | `$32B0` | `00`                                                                                                          | Line terminator | `$00`                                  |

### Line 2150

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$126D`     | `$32B1` | `F7 32`                                                                                                          | Next line       | `$32F7`                                 |
| `$126F`     | `$32B3` | `66 08`                                                                                                          | Line number     | 2150                                    |
| `$1271`     | `$32B5` | `83 F6 32`                                                                                                       | DATA            | Ends at `$32F6`                         |
| `$1274`     | `$32B8` | `F5 08 50 4C 41 59 2E 4D 4F 44`                                                                                  | DATA item       | `"PLAY.MOD"`                            |
| `$127E`     | `$32C2` | `EB 02`                                                                                                          | DATA item       | 2                                       |
| `$1280`     | `$32C4` | `F5 0A 4D 4F 44 20 70 6C 61 79 65 72`                                                                            | DATA item       | `"MOD player"`                          |
| `$128C`     | `$32D0` | `F5 23 54 68 65 20 73 6F 75 6E 64 20 63 61 72 64 27 73 20 4D 4F 44 20 70 6C 61 79 65 72 20 61 6E 64 20 69 74 73` | DATA item       | `"The sound card's MOD player and its"` |
| `$12B1`     | `$32F5` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$12B2`     | `$32F6` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2155

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$12B3`     | `$32F7` | `00 00`                                                                                                                   | Next line       | `$0000` (last line)                        |
| `$12B5`     | `$32F9` | `6B 08`                                                                                                                   | Line number     | 2155                                       |
| `$12B7`     | `$32FB` | `83 60 33`                                                                                                                | DATA            | Ends at `$3360`                            |
| `$12BA`     | `$32FE` | `F5 26 74 72 61 63 6B 65 72 20 76 69 65 77 3A 20 6F 70 65 6E 20 61 20 73 6F 6E 67 20 6F 66 20 74 68 65 20 53 4F 4E 47 53` | DATA item       | `"tracker view: open a song of the SONGS"` |
| `$12E2`     | `$3326` | `F5 20 66 6F 6C 64 65 72 2E 20 49 74 20 65 6E 64 73 20 69 6E 20 69 74 73 20 6F 77 6E 20 6D 65 6E 75 3A`                   | DATA item       | `"folder. It ends in its own menu:"`       |
| `$1304`     | `$3348` | `F5 15 52 55 4E 20 44 45 4D 4F 20 74 6F 20 63 6F 6D 65 20 62 61 63 6B`                                                    | DATA item       | `"RUN DEMO to come back"`                  |
| `$131B`     | `$335F` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$131C`     | `$3360` | `00`                                                                                                                      | Line terminator | `$00`                                      |
