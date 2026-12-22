# Applesoft2 fast-form program

Load address `$0801` · 6702 bytes · 89 lines · 36 DATA statements

## Header

| File offset | Address | Bytes   | Field                      | Value     |
| ----------- | ------- | ------- | -------------------------- | --------- |
| `$0000`     | `$0801` | `A2 08` | Magic / version            | `$A2` / 8 |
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
| `$000F`     | `$0810` | `2F 22` | Program end (exclusive)    | `$222F`   |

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
| `$006A`     | `$086B` | `BD 15 D1 07` | DATA pointer | `$15BD` (file offset `$0DBC`), line 2001, token at `$15BA` |
| `$006E`     | `$086F` | `07 16 D2 07` | DATA pointer | `$1607` (file offset `$0E06`), line 2002, token at `$1604` |
| `$0072`     | `$0873` | `68 16 D3 07` | DATA pointer | `$1668` (file offset `$0E67`), line 2003, token at `$1665` |
| `$0076`     | `$0877` | `B3 16 D4 07` | DATA pointer | `$16B3` (file offset `$0EB2`), line 2004, token at `$16B0` |
| `$007A`     | `$087B` | `1A 17 D5 07` | DATA pointer | `$171A` (file offset `$0F19`), line 2005, token at `$1717` |
| `$007E`     | `$087F` | `65 17 D6 07` | DATA pointer | `$1765` (file offset `$0F64`), line 2006, token at `$1762` |
| `$0082`     | `$0883` | `DE 17 D7 07` | DATA pointer | `$17DE` (file offset `$0FDD`), line 2007, token at `$17DB` |
| `$0086`     | `$0887` | `2B 18 D8 07` | DATA pointer | `$182B` (file offset `$102A`), line 2008, token at `$1828` |
| `$008A`     | `$088B` | `AA 18 DA 07` | DATA pointer | `$18AA` (file offset `$10A9`), line 2010, token at `$18A7` |
| `$008E`     | `$088F` | `F8 18 DF 07` | DATA pointer | `$18F8` (file offset `$10F7`), line 2015, token at `$18F5` |
| `$0092`     | `$0893` | `66 19 E0 07` | DATA pointer | `$1966` (file offset `$1165`), line 2016, token at `$1963` |
| `$0096`     | `$0897` | `A7 19 E1 07` | DATA pointer | `$19A7` (file offset `$11A6`), line 2017, token at `$19A4` |
| `$009A`     | `$089B` | `14 1A E4 07` | DATA pointer | `$1A14` (file offset `$1213`), line 2020, token at `$1A11` |
| `$009E`     | `$089F` | `5F 1A E9 07` | DATA pointer | `$1A5F` (file offset `$125E`), line 2025, token at `$1A5C` |
| `$00A2`     | `$08A3` | `C7 1A EE 07` | DATA pointer | `$1AC7` (file offset `$12C6`), line 2030, token at `$1AC4` |
| `$00A6`     | `$08A7` | `11 1B F3 07` | DATA pointer | `$1B11` (file offset `$1310`), line 2035, token at `$1B0E` |
| `$00AA`     | `$08AB` | `75 1B F8 07` | DATA pointer | `$1B75` (file offset `$1374`), line 2040, token at `$1B72` |
| `$00AE`     | `$08AF` | `C4 1B FD 07` | DATA pointer | `$1BC4` (file offset `$13C3`), line 2045, token at `$1BC1` |
| `$00B2`     | `$08B3` | `22 1C 02 08` | DATA pointer | `$1C22` (file offset `$1421`), line 2050, token at `$1C1F` |
| `$00B6`     | `$08B7` | `68 1C 07 08` | DATA pointer | `$1C68` (file offset `$1467`), line 2055, token at `$1C65` |
| `$00BA`     | `$08BB` | `CA 1C 20 08` | DATA pointer | `$1CCA` (file offset `$14C9`), line 2080, token at `$1CC7` |
| `$00BE`     | `$08BF` | `0D 1D 25 08` | DATA pointer | `$1D0D` (file offset `$150C`), line 2085, token at `$1D0A` |
| `$00C2`     | `$08C3` | `70 1D 2A 08` | DATA pointer | `$1D70` (file offset `$156F`), line 2090, token at `$1D6D` |
| `$00C6`     | `$08C7` | `BF 1D 2F 08` | DATA pointer | `$1DBF` (file offset `$15BE`), line 2095, token at `$1DBC` |
| `$00CA`     | `$08CB` | `14 1E 34 08` | DATA pointer | `$1E14` (file offset `$1613`), line 2100, token at `$1E11` |
| `$00CE`     | `$08CF` | `5E 1E 39 08` | DATA pointer | `$1E5E` (file offset `$165D`), line 2105, token at `$1E5B` |
| `$00D2`     | `$08D3` | `B3 1E 3E 08` | DATA pointer | `$1EB3` (file offset `$16B2`), line 2110, token at `$1EB0` |
| `$00D6`     | `$08D7` | `0B 1F 43 08` | DATA pointer | `$1F0B` (file offset `$170A`), line 2115, token at `$1F08` |
| `$00DA`     | `$08DB` | `7F 1F 48 08` | DATA pointer | `$1F7F` (file offset `$177E`), line 2120, token at `$1F7C` |
| `$00DE`     | `$08DF` | `D2 1F 4D 08` | DATA pointer | `$1FD2` (file offset `$17D1`), line 2125, token at `$1FCF` |
| `$00E2`     | `$08E3` | `36 20 52 08` | DATA pointer | `$2036` (file offset `$1835`), line 2130, token at `$2033` |
| `$00E6`     | `$08E7` | `89 20 57 08` | DATA pointer | `$2089` (file offset `$1888`), line 2135, token at `$2086` |
| `$00EA`     | `$08EB` | `DE 20 5C 08` | DATA pointer | `$20DE` (file offset `$18DD`), line 2140, token at `$20DB` |
| `$00EE`     | `$08EF` | `28 21 61 08` | DATA pointer | `$2128` (file offset `$1927`), line 2145, token at `$2125` |
| `$00F2`     | `$08F3` | `86 21 66 08` | DATA pointer | `$2186` (file offset `$1985`), line 2150, token at `$2183` |
| `$00F6`     | `$08F7` | `CC 21 6B 08` | DATA pointer | `$21CC` (file offset `$19CB`), line 2155, token at `$21C9` |
| `$00FA`     | `$08FB` | `00 00`       | Terminator   | `$0000`                                                    |

## Lines

### Line 5

| File offset | Address | Bytes                                                                                       | Field               | Value                              |
| ----------- | ------- | ------------------------------------------------------------------------------------------- | ------------------- | ---------------------------------- |
| `$00FC`     | `$08FD` | `30 09`                                                                                     | Next line           | `$0930`                            |
| `$00FE`     | `$08FF` | `05 00`                                                                                     | Line number         | 5                                  |
| `$0100`     | `$0901` | `B4`                                                                                        | Keyword             | `DEFINT`                           |
| `$0101`     | `$0902` | `43`                                                                                        | Character           | `"C"`                              |
| `$0102`     | `$0903` | `2C`                                                                                        | Character           | `","`                              |
| `$0103`     | `$0904` | `45`                                                                                        | Character           | `"E"`                              |
| `$0104`     | `$0905` | `2C`                                                                                        | Character           | `","`                              |
| `$0105`     | `$0906` | `49`                                                                                        | Character           | `"I"`                              |
| `$0106`     | `$0907` | `BE`                                                                                        | Keyword             | `-`                                |
| `$0107`     | `$0908` | `4B`                                                                                        | Character           | `"K"`                              |
| `$0108`     | `$0909` | `2C`                                                                                        | Character           | `","`                              |
| `$0109`     | `$090A` | `4E`                                                                                        | Character           | `"N"`                              |
| `$010A`     | `$090B` | `2C`                                                                                        | Character           | `","`                              |
| `$010B`     | `$090C` | `53`                                                                                        | Character           | `"S"`                              |
| `$010C`     | `$090D` | `2C`                                                                                        | Character           | `","`                              |
| `$010D`     | `$090E` | `56`                                                                                        | Character           | `"V"`                              |
| `$010E`     | `$090F` | `3A`                                                                                        | Statement separator | `:`                                |
| `$010F`     | `$0910` | `AA`                                                                                        | Keyword             | `REM`                              |
| `$0110`     | `$0911` | `20 42 20 48 4F 4C 44 53 20 41 44 44 52 45 53 53 45 53 20 41 42 4F 56 45 20 33 32 37 36 37` | Comment text        | `" B HOLDS ADDRESSES ABOVE 32767"` |
| `$012E`     | `$092F` | `00`                                                                                        | Line terminator     | `$00`                              |

### Line 10

| File offset | Address | Bytes                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                        | Field                               | Value                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `$012F`     | `$0930` | `10 0B`                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                      | Next line                           | `$0B10`                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                 |
| `$0131`     | `$0932` | `0A 00`                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                      | Line number                         | 10                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                      |
| `$0133`     | `$0934` | `00`                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                         | Comment line (the runtime skips it) | `$00`                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                   |
| `$0134`     | `$0935` | `AA`                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                         | Keyword                             | `REM`                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                   |
| `$0135`     | `$0936` | `0D 09 44 45 4D 4F 3A 20 41 4E 20 41 50 50 4C 45 53 4F 46 54 32 20 4D 45 4E 55 20 4F 46 20 54 48 45 20 45 58 41 4D 50 4C 45 53 20 42 53 41 56 45 44 20 49 4E 20 54 48 45 20 44 49 53 4B 27 53 20 45 58 41 4D 50 4C 45 53 20 46 4F 4C 44 45 52 20 28 45 58 41 4D 50 4C 45 53 2F 2A 2E 41 53 4D 2C 20 2A 2E 42 41 53 29 0D 09 42 55 49 4C 44 20 57 49 54 48 20 42 41 53 32 54 4F 4B 20 2D 2D 46 41 53 54 20 41 4E 44 20 43 4F 50 59 20 44 45 4D 4F 2E 46 41 53 54 20 54 4F 20 54 48 45 20 56 4F 4C 55 4D 45 27 53 20 52 4F 4F 54 2E 20 41 54 20 54 48 45 20 41 53 4F 46 54 32 20 53 48 45 4C 4C 20 54 59 50 45 20 42 41 53 49 43 2C 20 54 48 45 4E 20 52 55 4E 20 22 44 45 4D 4F 2E 46 41 53 54 22 2E 0D 09 41 20 42 49 4E 41 52 59 20 52 55 4E 2C 20 54 48 45 20 4D 45 4E 55 20 49 53 20 52 55 4E 20 41 47 41 49 4E 20 28 41 20 44 45 4D 4F 20 4D 41 59 20 48 41 56 45 20 55 53 45 44 20 41 50 50 4C 45 53 4F 46 54 27 53 20 5A 45 52 4F 20 50 41 47 45 29 3A 20 49 54 53 20 43 48 4F 49 43 45 20 4B 45 50 54 20 41 54 20 24 33 43 46 20 28 39 37 35 29 0D 09 4C 4F 4D 45 4D 3A 20 24 32 43 30 30 2C 20 41 42 4F 56 45 20 4D 45 4E 55 2E 46 58 20 28 24 32 34 30 30 2D 24 32 42 46 46 2C 20 45 58 41 4D 50 4C 45 53 2F 44 45 4D 4F 2D 4D 45 4E 55 2E 41 53 4D 3A 20 54 48 45 20 26 20 43 4F 4D 4D 41 4E 44 53 20 44 52 41 57 49 4E 47 20 54 48 45 20 4D 45 4E 55 29 3B 20 54 48 49 53 20 50 52 4F 47 52 41 4D 20 4D 55 53 54 20 45 4E 44 20 42 45 4C 4F 57 20 24 32 34 30 30` | Comment text                        | `"\r\tDEMO: AN APPLESOFT2 MENU OF THE EXAMPLES BSAVED IN THE DISK'S EXAMPLES FOLDER (EXAMPLES/*.ASM, *.BAS)\r\tBUILD WITH BAS2TOK --FAST AND COPY DEMO.FAST TO THE VOLUME'S ROOT. AT THE ASOFT2 SHELL TYPE BASIC, THEN RUN \"DEMO.FAST\".\r\tA BINARY RUN, THE MENU IS RUN AGAIN (A DEMO MAY HAVE USED APPLESOFT'S ZERO PAGE): ITS CHOICE KEPT AT $3CF (975)\r\tLOMEM: $2C00, ABOVE MENU.FX ($2400-$2BFF, EXAMPLES/DEMO-MENU.ASM: THE & COMMANDS DRAWING THE MENU); THIS PROGRAM MUST END BELOW $2400"` |
| `$030E`     | `$0B0F` | `00`                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                         | Line terminator                     | `$00`                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                   |

### Line 34

| File offset | Address | Bytes      | Field           | Value    |
| ----------- | ------- | ---------- | --------------- | -------- |
| `$030F`     | `$0B10` | `19 0B`    | Next line       | `$0B19`  |
| `$0311`     | `$0B12` | `22 00`    | Line number     | 34       |
| `$0313`     | `$0B14` | `A0`       | Keyword         | `LOMEM:` |
| `$0314`     | `$0B15` | `EE 00 2C` | 16-bit integer  | 11264    |
| `$0317`     | `$0B18` | `00`       | Line terminator | `$00`    |

### Line 35

| File offset | Address | Bytes                                                                                                                                                                                                                                                                                                      | Field                               | Value                                                                                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------- | ------------------------------------------------------------------------------------------------------- |
| `$0318`     | `$0B19` | `83 0B`                                                                                                                                                                                                                                                                                                    | Next line                           | `$0B83`                                                                                                 |
| `$031A`     | `$0B1B` | `23 00`                                                                                                                                                                                                                                                                                                    | Line number                         | 35                                                                                                      |
| `$031C`     | `$0B1D` | `00`                                                                                                                                                                                                                                                                                                       | Comment line (the runtime skips it) | `$00`                                                                                                   |
| `$031D`     | `$0B1E` | `AA`                                                                                                                                                                                                                                                                                                       | Keyword                             | `REM`                                                                                                   |
| `$031E`     | `$0B1F` | `20 4D 45 4E 55 2E 46 58 20 52 45 41 44 53 20 54 48 45 20 25 20 53 55 46 46 49 58 20 4F 4E 20 49 54 53 20 49 4E 54 45 47 45 52 20 41 52 47 55 4D 45 4E 54 53 3B 20 54 42 25 2C 20 4B 42 25 20 41 52 45 20 54 48 45 20 42 41 52 53 27 20 43 4F 4C 4F 55 52 53 20 28 46 47 20 2B 20 31 36 20 2A 20 42 47 29` | Comment text                        | `" MENU.FX READS THE % SUFFIX ON ITS INTEGER ARGUMENTS; TB%, KB% ARE THE BARS' COLOURS (FG + 16 * BG)"` |
| `$0381`     | `$0B82` | `00`                                                                                                                                                                                                                                                                                                       | Line terminator                     | `$00`                                                                                                   |

### Line 40

| File offset | Address | Bytes   | Field               | Value               |
| ----------- | ------- | ------- | ------------------- | ------------------- |
| `$0382`     | `$0B83` | `B1 0B` | Next line           | `$0BB1`             |
| `$0384`     | `$0B85` | `28 00` | Line number         | 40                  |
| `$0386`     | `$0B87` | `F4 03` | Variable reference  | STR slot 3 (`K$`)   |
| `$0388`     | `$0B89` | `C5`    | Keyword             | `=`                 |
| `$0389`     | `$0B8A` | `F1 00` | String literal      | 0 bytes, `""`       |
| `$038B`     | `$0B8C` | `3A`    | Statement separator | `:`                 |
| `$038C`     | `$0B8D` | `F3 03` | Variable reference  | INT slot 3 (`K%`)   |
| `$038E`     | `$0B8F` | `C5`    | Keyword             | `=`                 |
| `$038F`     | `$0B90` | `EC 00` | 8-bit integer       | 0                   |
| `$0391`     | `$0B92` | `3A`    | Statement separator | `:`                 |
| `$0392`     | `$0B93` | `F3 06` | Variable reference  | INT slot 6 (`O%`)   |
| `$0394`     | `$0B95` | `C5`    | Keyword             | `=`                 |
| `$0395`     | `$0B96` | `EC 00` | 8-bit integer       | 0                   |
| `$0397`     | `$0B98` | `3A`    | Statement separator | `:`                 |
| `$0398`     | `$0B99` | `F3 00` | Variable reference  | INT slot 0 (`S%`)   |
| `$039A`     | `$0B9B` | `C5`    | Keyword             | `=`                 |
| `$039B`     | `$0B9C` | `EC 00` | 8-bit integer       | 0                   |
| `$039D`     | `$0B9E` | `3A`    | Statement separator | `:`                 |
| `$039E`     | `$0B9F` | `F3 01` | Variable reference  | INT slot 1 (`I%`)   |
| `$03A0`     | `$0BA1` | `C5`    | Keyword             | `=`                 |
| `$03A1`     | `$0BA2` | `EC 00` | 8-bit integer       | 0                   |
| `$03A3`     | `$0BA4` | `3A`    | Statement separator | `:`                 |
| `$03A4`     | `$0BA5` | `F3 0A` | Variable reference  | INT slot 10 (`TB%`) |
| `$03A6`     | `$0BA7` | `C5`    | Keyword             | `=`                 |
| `$03A7`     | `$0BA8` | `EC 2F` | 8-bit integer       | 47                  |
| `$03A9`     | `$0BAA` | `3A`    | Statement separator | `:`                 |
| `$03AA`     | `$0BAB` | `F3 0B` | Variable reference  | INT slot 11 (`KB%`) |
| `$03AC`     | `$0BAD` | `C5`    | Keyword             | `=`                 |
| `$03AD`     | `$0BAE` | `EC 2D` | 8-bit integer       | 45                  |
| `$03AF`     | `$0BB0` | `00`    | Line terminator     | `$00`               |

### Line 45

| File offset | Address | Bytes   | Field               | Value                   |
| ----------- | ------- | ------- | ------------------- | ----------------------- |
| `$03B0`     | `$0BB1` | `E4 0B` | Next line           | `$0BE4`                 |
| `$03B2`     | `$0BB3` | `2D 00` | Line number         | 45                      |
| `$03B4`     | `$0BB5` | `F4 00` | Variable reference  | STR slot 0 (`D$`)       |
| `$03B6`     | `$0BB7` | `C5`    | Keyword             | `=`                     |
| `$03B7`     | `$0BB8` | `DB`    | Keyword             | `CHR$`                  |
| `$03B8`     | `$0BB9` | `28`    | Character           | `"("`                   |
| `$03B9`     | `$0BBA` | `EC 04` | 8-bit integer       | 4                       |
| `$03BB`     | `$0BBC` | `29`    | Character           | `")"`                   |
| `$03BC`     | `$0BBD` | `3A`    | Statement separator | `:`                     |
| `$03BD`     | `$0BBE` | `F3 02` | Variable reference  | INT slot 2 (`N%`)       |
| `$03BF`     | `$0BC0` | `C5`    | Keyword             | `=`                     |
| `$03C0`     | `$0BC1` | `EC 12` | 8-bit integer       | 18                      |
| `$03C2`     | `$0BC3` | `3A`    | Statement separator | `:`                     |
| `$03C3`     | `$0BC4` | `85`    | Keyword             | `DIM`                   |
| `$03C4`     | `$0BC5` | `F7 00` | Variable reference  | STR array slot 0 (`F$`) |
| `$03C6`     | `$0BC7` | `28`    | Character           | `"("`                   |
| `$03C7`     | `$0BC8` | `F3 02` | Variable reference  | INT slot 2 (`N%`)       |
| `$03C9`     | `$0BCA` | `29`    | Character           | `")"`                   |
| `$03CA`     | `$0BCB` | `2C`    | Character           | `","`                   |
| `$03CB`     | `$0BCC` | `F6 00` | Variable reference  | INT array slot 0 (`K%`) |
| `$03CD`     | `$0BCE` | `28`    | Character           | `"("`                   |
| `$03CE`     | `$0BCF` | `F3 02` | Variable reference  | INT slot 2 (`N%`)       |
| `$03D0`     | `$0BD1` | `29`    | Character           | `")"`                   |
| `$03D1`     | `$0BD2` | `2C`    | Character           | `","`                   |
| `$03D2`     | `$0BD3` | `F7 01` | Variable reference  | STR array slot 1 (`T$`) |
| `$03D4`     | `$0BD5` | `28`    | Character           | `"("`                   |
| `$03D5`     | `$0BD6` | `F3 02` | Variable reference  | INT slot 2 (`N%`)       |
| `$03D7`     | `$0BD8` | `29`    | Character           | `")"`                   |
| `$03D8`     | `$0BD9` | `2C`    | Character           | `","`                   |
| `$03D9`     | `$0BDA` | `F7 02` | Variable reference  | STR array slot 2 (`L$`) |
| `$03DB`     | `$0BDC` | `28`    | Character           | `"("`                   |
| `$03DC`     | `$0BDD` | `F3 02` | Variable reference  | INT slot 2 (`N%`)       |
| `$03DE`     | `$0BDF` | `2C`    | Character           | `","`                   |
| `$03DF`     | `$0BE0` | `EC 04` | 8-bit integer       | 4                       |
| `$03E1`     | `$0BE2` | `29`    | Character           | `")"`                   |
| `$03E2`     | `$0BE3` | `00`    | Line terminator     | `$00`                   |

### Line 50

| File offset | Address | Bytes   | Field               | Value                   |
| ----------- | ------- | ------- | ------------------- | ----------------------- |
| `$03E3`     | `$0BE4` | `24 0C` | Next line           | `$0C24`                 |
| `$03E5`     | `$0BE6` | `32 00` | Line number         | 50                      |
| `$03E7`     | `$0BE8` | `81`    | Keyword             | `FOR`                   |
| `$03E8`     | `$0BE9` | `F3 01` | Variable reference  | INT slot 1 (`I%`)       |
| `$03EA`     | `$0BEB` | `C5`    | Keyword             | `=`                     |
| `$03EB`     | `$0BEC` | `EC 01` | 8-bit integer       | 1                       |
| `$03ED`     | `$0BEE` | `B6`    | Keyword             | `TO`                    |
| `$03EE`     | `$0BEF` | `F3 02` | Variable reference  | INT slot 2 (`N%`)       |
| `$03F0`     | `$0BF1` | `3A`    | Statement separator | `:`                     |
| `$03F1`     | `$0BF2` | `86`    | Keyword             | `READ`                  |
| `$03F2`     | `$0BF3` | `F7 00` | Variable reference  | STR array slot 0 (`F$`) |
| `$03F4`     | `$0BF5` | `28`    | Character           | `"("`                   |
| `$03F5`     | `$0BF6` | `F3 01` | Variable reference  | INT slot 1 (`I%`)       |
| `$03F7`     | `$0BF8` | `29`    | Character           | `")"`                   |
| `$03F8`     | `$0BF9` | `2C`    | Character           | `","`                   |
| `$03F9`     | `$0BFA` | `F6 00` | Variable reference  | INT array slot 0 (`K%`) |
| `$03FB`     | `$0BFC` | `28`    | Character           | `"("`                   |
| `$03FC`     | `$0BFD` | `F3 01` | Variable reference  | INT slot 1 (`I%`)       |
| `$03FE`     | `$0BFF` | `29`    | Character           | `")"`                   |
| `$03FF`     | `$0C00` | `2C`    | Character           | `","`                   |
| `$0400`     | `$0C01` | `F7 01` | Variable reference  | STR array slot 1 (`T$`) |
| `$0402`     | `$0C03` | `28`    | Character           | `"("`                   |
| `$0403`     | `$0C04` | `F3 01` | Variable reference  | INT slot 1 (`I%`)       |
| `$0405`     | `$0C06` | `29`    | Character           | `")"`                   |
| `$0406`     | `$0C07` | `3A`    | Statement separator | `:`                     |
| `$0407`     | `$0C08` | `81`    | Keyword             | `FOR`                   |
| `$0408`     | `$0C09` | `F3 07` | Variable reference  | INT slot 7 (`J%`)       |
| `$040A`     | `$0C0B` | `C5`    | Keyword             | `=`                     |
| `$040B`     | `$0C0C` | `EC 01` | 8-bit integer       | 1                       |
| `$040D`     | `$0C0E` | `B6`    | Keyword             | `TO`                    |
| `$040E`     | `$0C0F` | `EC 04` | 8-bit integer       | 4                       |
| `$0410`     | `$0C11` | `3A`    | Statement separator | `:`                     |
| `$0411`     | `$0C12` | `86`    | Keyword             | `READ`                  |
| `$0412`     | `$0C13` | `F7 02` | Variable reference  | STR array slot 2 (`L$`) |
| `$0414`     | `$0C15` | `28`    | Character           | `"("`                   |
| `$0415`     | `$0C16` | `F3 01` | Variable reference  | INT slot 1 (`I%`)       |
| `$0417`     | `$0C18` | `2C`    | Character           | `","`                   |
| `$0418`     | `$0C19` | `F3 07` | Variable reference  | INT slot 7 (`J%`)       |
| `$041A`     | `$0C1B` | `29`    | Character           | `")"`                   |
| `$041B`     | `$0C1C` | `3A`    | Statement separator | `:`                     |
| `$041C`     | `$0C1D` | `82`    | Keyword             | `NEXT`                  |
| `$041D`     | `$0C1E` | `F3 07` | Variable reference  | INT slot 7 (`J%`)       |
| `$041F`     | `$0C20` | `2C`    | Character           | `","`                   |
| `$0420`     | `$0C21` | `F3 01` | Variable reference  | INT slot 1 (`I%`)       |
| `$0422`     | `$0C23` | `00`    | Line terminator     | `$00`                   |

### Line 60

| File offset | Address | Bytes                                                                                          | Field               | Value                               |
| ----------- | ------- | ---------------------------------------------------------------------------------------------- | ------------------- | ----------------------------------- |
| `$0423`     | `$0C24` | `5B 0C`                                                                                        | Next line           | `$0C5B`                             |
| `$0425`     | `$0C26` | `3C 00`                                                                                        | Line number         | 60                                  |
| `$0427`     | `$0C28` | `A5`                                                                                           | Keyword             | `IF`                                |
| `$0428`     | `$0C29` | `D6`                                                                                           | Keyword             | `PEEK`                              |
| `$0429`     | `$0C2A` | `28`                                                                                           | Character           | `"("`                               |
| `$042A`     | `$0C2B` | `EF 1F C0`                                                                                     | 16-bit integer      | `$C01F`                             |
| `$042D`     | `$0C2E` | `29`                                                                                           | Character           | `")"`                               |
| `$042E`     | `$0C2F` | `C4`                                                                                           | Keyword             | `>`                                 |
| `$042F`     | `$0C30` | `EC 7F`                                                                                        | 8-bit integer       | 127                                 |
| `$0431`     | `$0C32` | `B9`                                                                                           | Keyword             | `THEN`                              |
| `$0432`     | `$0C33` | `B0`                                                                                           | Keyword             | `PRINT`                             |
| `$0433`     | `$0C34` | `DB`                                                                                           | Keyword             | `CHR$`                              |
| `$0434`     | `$0C35` | `28`                                                                                           | Character           | `"("`                               |
| `$0435`     | `$0C36` | `EC 15`                                                                                        | 8-bit integer       | 21                                  |
| `$0437`     | `$0C38` | `29`                                                                                           | Character           | `")"`                               |
| `$0438`     | `$0C39` | `3A`                                                                                           | Statement separator | `:`                                 |
| `$0439`     | `$0C3A` | `AA`                                                                                           | Keyword             | `REM`                               |
| `$043A`     | `$0C3B` | `20 38 30 20 43 4F 4C 55 4D 4E 53 3A 20 43 54 52 4C 2D 55 2C 20 42 41 43 4B 20 54 4F 20 34 30` | Comment text        | `" 80 COLUMNS: CTRL-U, BACK TO 40"` |
| `$0459`     | `$0C5A` | `00`                                                                                           | Line terminator     | `$00`                               |

### Line 70

| File offset | Address | Bytes                                                                                                                                                                                                                                                                                             | Field                               | Value                                                                                                |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------- | ---------------------------------------------------------------------------------------------------- |
| `$045A`     | `$0C5B` | `C2 0C`                                                                                                                                                                                                                                                                                           | Next line                           | `$0CC2`                                                                                              |
| `$045C`     | `$0C5D` | `46 00`                                                                                                                                                                                                                                                                                           | Line number                         | 70                                                                                                   |
| `$045E`     | `$0C5F` | `00`                                                                                                                                                                                                                                                                                              | Comment line (the runtime skips it) | `$00`                                                                                                |
| `$045F`     | `$0C60` | `AA`                                                                                                                                                                                                                                                                                              | Keyword                             | `REM`                                                                                                |
| `$0460`     | `$0C61` | `20 54 48 45 20 50 52 45 46 49 58 3A 20 54 48 45 20 45 58 41 4D 50 4C 45 53 20 46 4F 4C 44 45 52 20 28 46 52 4F 4D 20 54 48 45 20 56 4F 4C 55 4D 45 27 53 20 52 4F 4F 54 2C 20 45 58 41 4D 50 4C 45 53 29 3B 20 56 24 20 54 48 45 20 56 4F 4C 55 4D 45 2C 20 46 4F 52 20 50 4C 41 59 2E 4D 4F 44` | Comment text                        | `" THE PREFIX: THE EXAMPLES FOLDER (FROM THE VOLUME'S ROOT, EXAMPLES); V$ THE VOLUME, FOR PLAY.MOD"` |
| `$04C0`     | `$0CC1` | `00`                                                                                                                                                                                                                                                                                              | Line terminator                     | `$00`                                                                                                |

### Line 80

| File offset | Address | Bytes                                                | Field               | Value                         |
| ----------- | ------- | ---------------------------------------------------- | ------------------- | ----------------------------- |
| `$04C1`     | `$0CC2` | `12 0D`                                              | Next line           | `$0D12`                       |
| `$04C3`     | `$0CC4` | `50 00`                                              | Line number         | 80                            |
| `$04C5`     | `$0CC6` | `B0`                                                 | Keyword             | `PRINT`                       |
| `$04C6`     | `$0CC7` | `F4 00`                                              | Variable reference  | STR slot 0 (`D$`)             |
| `$04C8`     | `$0CC9` | `F1 06 50 52 45 46 49 58`                            | String literal      | 6 bytes, `"PREFIX"`           |
| `$04D0`     | `$0CD1` | `3A`                                                 | Statement separator | `:`                           |
| `$04D1`     | `$0CD2` | `84`                                                 | Keyword             | `INPUT`                       |
| `$04D2`     | `$0CD3` | `F4 01`                                              | Variable reference  | STR slot 1 (`P$`)             |
| `$04D4`     | `$0CD5` | `3A`                                                 | Statement separator | `:`                           |
| `$04D5`     | `$0CD6` | `A5`                                                 | Keyword             | `IF`                          |
| `$04D6`     | `$0CD7` | `DE`                                                 | Keyword             | `RIGHT$`                      |
| `$04D7`     | `$0CD8` | `28`                                                 | Character           | `"("`                         |
| `$04D8`     | `$0CD9` | `F4 01`                                              | Variable reference  | STR slot 1 (`P$`)             |
| `$04DA`     | `$0CDB` | `2C`                                                 | Character           | `","`                         |
| `$04DB`     | `$0CDC` | `EC 09`                                              | 8-bit integer       | 9                             |
| `$04DD`     | `$0CDE` | `29`                                                 | Character           | `")"`                         |
| `$04DE`     | `$0CDF` | `C6`                                                 | Keyword             | `<`                           |
| `$04DF`     | `$0CE0` | `C4`                                                 | Keyword             | `>`                           |
| `$04E0`     | `$0CE1` | `F1 09 45 58 41 4D 50 4C 45 53 2F`                   | String literal      | 9 bytes, `"EXAMPLES/"`        |
| `$04EB`     | `$0CEC` | `B9`                                                 | Keyword             | `THEN`                        |
| `$04EC`     | `$0CED` | `B0`                                                 | Keyword             | `PRINT`                       |
| `$04ED`     | `$0CEE` | `F4 00`                                              | Variable reference  | STR slot 0 (`D$`)             |
| `$04EF`     | `$0CF0` | `F1 0F 50 52 45 46 49 58 20 45 58 41 4D 50 4C 45 53` | String literal      | 15 bytes, `"PREFIX EXAMPLES"` |
| `$0500`     | `$0D01` | `3A`                                                 | Statement separator | `:`                           |
| `$0501`     | `$0D02` | `B0`                                                 | Keyword             | `PRINT`                       |
| `$0502`     | `$0D03` | `F4 00`                                              | Variable reference  | STR slot 0 (`D$`)             |
| `$0504`     | `$0D05` | `F1 06 50 52 45 46 49 58`                            | String literal      | 6 bytes, `"PREFIX"`           |
| `$050C`     | `$0D0D` | `3A`                                                 | Statement separator | `:`                           |
| `$050D`     | `$0D0E` | `84`                                                 | Keyword             | `INPUT`                       |
| `$050E`     | `$0D0F` | `F4 01`                                              | Variable reference  | STR slot 1 (`P$`)             |
| `$0510`     | `$0D11` | `00`                                                 | Line terminator     | `$00`                         |

### Line 90

| File offset | Address | Bytes      | Field               | Value             |
| ----------- | ------- | ---------- | ------------------- | ----------------- |
| `$0511`     | `$0D12` | `4E 0D`    | Next line           | `$0D4E`           |
| `$0513`     | `$0D14` | `5A 00`    | Line number         | 90                |
| `$0515`     | `$0D16` | `F4 02`    | Variable reference  | STR slot 2 (`V$`) |
| `$0517`     | `$0D18` | `C5`       | Keyword             | `=`               |
| `$0518`     | `$0D19` | `F1 01 2F` | String literal      | 1 bytes, `"/"`    |
| `$051B`     | `$0D1C` | `3A`       | Statement separator | `:`               |
| `$051C`     | `$0D1D` | `81`       | Keyword             | `FOR`             |
| `$051D`     | `$0D1E` | `F3 01`    | Variable reference  | INT slot 1 (`I%`) |
| `$051F`     | `$0D20` | `C5`       | Keyword             | `=`               |
| `$0520`     | `$0D21` | `EC 02`    | 8-bit integer       | 2                 |
| `$0522`     | `$0D23` | `B6`       | Keyword             | `TO`              |
| `$0523`     | `$0D24` | `D7`       | Keyword             | `LEN`             |
| `$0524`     | `$0D25` | `28`       | Character           | `"("`             |
| `$0525`     | `$0D26` | `F4 01`    | Variable reference  | STR slot 1 (`P$`) |
| `$0527`     | `$0D28` | `29`       | Character           | `")"`             |
| `$0528`     | `$0D29` | `3A`       | Statement separator | `:`               |
| `$0529`     | `$0D2A` | `A5`       | Keyword             | `IF`              |
| `$052A`     | `$0D2B` | `DF`       | Keyword             | `MID$`            |
| `$052B`     | `$0D2C` | `28`       | Character           | `"("`             |
| `$052C`     | `$0D2D` | `F4 01`    | Variable reference  | STR slot 1 (`P$`) |
| `$052E`     | `$0D2F` | `2C`       | Character           | `","`             |
| `$052F`     | `$0D30` | `F3 01`    | Variable reference  | INT slot 1 (`I%`) |
| `$0531`     | `$0D32` | `2C`       | Character           | `","`             |
| `$0532`     | `$0D33` | `EC 01`    | 8-bit integer       | 1                 |
| `$0534`     | `$0D35` | `29`       | Character           | `")"`             |
| `$0535`     | `$0D36` | `C5`       | Keyword             | `=`               |
| `$0536`     | `$0D37` | `F1 01 2F` | String literal      | 1 bytes, `"/"`    |
| `$0539`     | `$0D3A` | `C2`       | Keyword             | `AND`             |
| `$053A`     | `$0D3B` | `F4 02`    | Variable reference  | STR slot 2 (`V$`) |
| `$053C`     | `$0D3D` | `C5`       | Keyword             | `=`               |
| `$053D`     | `$0D3E` | `F1 01 2F` | String literal      | 1 bytes, `"/"`    |
| `$0540`     | `$0D41` | `B9`       | Keyword             | `THEN`            |
| `$0541`     | `$0D42` | `F4 02`    | Variable reference  | STR slot 2 (`V$`) |
| `$0543`     | `$0D44` | `C5`       | Keyword             | `=`               |
| `$0544`     | `$0D45` | `DD`       | Keyword             | `LEFT$`           |
| `$0545`     | `$0D46` | `28`       | Character           | `"("`             |
| `$0546`     | `$0D47` | `F4 01`    | Variable reference  | STR slot 1 (`P$`) |
| `$0548`     | `$0D49` | `2C`       | Character           | `","`             |
| `$0549`     | `$0D4A` | `F3 01`    | Variable reference  | INT slot 1 (`I%`) |
| `$054B`     | `$0D4C` | `29`       | Character           | `")"`             |
| `$054C`     | `$0D4D` | `00`       | Line terminator     | `$00`             |

### Line 95

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$054D`     | `$0D4E` | `54 0D` | Next line       | `$0D54` |
| `$054F`     | `$0D50` | `5F 00` | Line number     | 95      |
| `$0551`     | `$0D52` | `82`    | Keyword         | `NEXT`  |
| `$0552`     | `$0D53` | `00`    | Line terminator | `$00`   |

### Line 100

| File offset | Address | Bytes         | Field               | Value               |
| ----------- | ------- | ------------- | ------------------- | ------------------- |
| `$0553`     | `$0D54` | `81 0D`       | Next line           | `$0D81`             |
| `$0555`     | `$0D56` | `64 00`       | Line number         | 100                 |
| `$0557`     | `$0D58` | `A8`          | Keyword             | `GOSUB`             |
| `$0558`     | `$0D59` | `0D 13 E8 03` | Line target         | Line 1000 → `$130D` |
| `$055C`     | `$0D5D` | `3A`          | Statement separator | `:`                 |
| `$055D`     | `$0D5E` | `A8`          | Keyword             | `GOSUB`             |
| `$055E`     | `$0D5F` | `D3 13 4C 04` | Line target         | Line 1100 → `$13D3` |
| `$0562`     | `$0D63` | `3A`          | Statement separator | `:`                 |
| `$0563`     | `$0D64` | `F3 00`       | Variable reference  | INT slot 0 (`S%`)   |
| `$0565`     | `$0D66` | `C5`          | Keyword             | `=`                 |
| `$0566`     | `$0D67` | `D6`          | Keyword             | `PEEK`              |
| `$0567`     | `$0D68` | `28`          | Character           | `"("`               |
| `$0568`     | `$0D69` | `EF CF 03`    | 16-bit integer      | `$3CF`              |
| `$056B`     | `$0D6C` | `29`          | Character           | `")"`               |
| `$056C`     | `$0D6D` | `3A`          | Statement separator | `:`                 |
| `$056D`     | `$0D6E` | `A5`          | Keyword             | `IF`                |
| `$056E`     | `$0D6F` | `F3 00`       | Variable reference  | INT slot 0 (`S%`)   |
| `$0570`     | `$0D71` | `C6`          | Keyword             | `<`                 |
| `$0571`     | `$0D72` | `EC 01`       | 8-bit integer       | 1                   |
| `$0573`     | `$0D74` | `C3`          | Keyword             | `OR`                |
| `$0574`     | `$0D75` | `F3 00`       | Variable reference  | INT slot 0 (`S%`)   |
| `$0576`     | `$0D77` | `C4`          | Keyword             | `>`                 |
| `$0577`     | `$0D78` | `F3 02`       | Variable reference  | INT slot 2 (`N%`)   |
| `$0579`     | `$0D7A` | `B9`          | Keyword             | `THEN`              |
| `$057A`     | `$0D7B` | `F3 00`       | Variable reference  | INT slot 0 (`S%`)   |
| `$057C`     | `$0D7D` | `C5`          | Keyword             | `=`                 |
| `$057D`     | `$0D7E` | `EC 01`       | 8-bit integer       | 1                   |
| `$057F`     | `$0D80` | `00`          | Line terminator     | `$00`               |

### Line 110

| File offset | Address | Bytes                        | Field                               | Value         |
| ----------- | ------- | ---------------------------- | ----------------------------------- | ------------- |
| `$0580`     | `$0D81` | `91 0D`                      | Next line                           | `$0D91`       |
| `$0582`     | `$0D83` | `6E 00`                      | Line number                         | 110           |
| `$0584`     | `$0D85` | `00`                         | Comment line (the runtime skips it) | `$00`         |
| `$0585`     | `$0D86` | `AA`                         | Keyword                             | `REM`         |
| `$0586`     | `$0D87` | `20 54 48 45 20 4D 45 4E 55` | Comment text                        | `" THE MENU"` |
| `$058F`     | `$0D90` | `00`                         | Line terminator                     | `$00`         |

### Line 120

| File offset | Address | Bytes         | Field           | Value              |
| ----------- | ------- | ------------- | --------------- | ------------------ |
| `$0590`     | `$0D91` | `9C 0D`       | Next line       | `$0D9C`            |
| `$0592`     | `$0D93` | `78 00`       | Line number     | 120                |
| `$0594`     | `$0D95` | `A1`          | Keyword         | `ONERR`            |
| `$0595`     | `$0D96` | `A4`          | Keyword         | `GOTO`             |
| `$0596`     | `$0D97` | `3F 12 84 03` | Line target     | Line 900 → `$123F` |
| `$059A`     | `$0D9B` | `00`          | Line terminator | `$00`              |

### Line 130

| File offset | Address | Bytes                              | Field                                 | Value     |
| ----------- | ------- | ---------------------------------- | ------------------------------------- | --------- |
| `$059B`     | `$0D9C` | `B1 0D`                            | Next line                             | `$0DB1`   |
| `$059D`     | `$0D9E` | `82 00`                            | Line number                           | 130       |
| `$059F`     | `$0DA0` | `88`                               | Keyword                               | `TEXT`    |
| `$05A0`     | `$0DA1` | `3A`                               | Statement separator                   | `:`       |
| `$05A1`     | `$0DA2` | `A7`                               | Keyword                               | `&`       |
| `$05A2`     | `$0DA3` | `30 2C 30 2C 31 35 2C 30 2C 22 22` | Ampersand arguments (original tokens) | See bytes |
| `$05AD`     | `$0DAE` | `3A`                               | Statement separator                   | `:`       |
| `$05AE`     | `$0DAF` | `96`                               | Keyword                               | `HOME`    |
| `$05AF`     | `$0DB0` | `00`                               | Line terminator                       | `$00`     |

### Line 135

| File offset | Address | Bytes                                                                                                               | Field                                 | Value     |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------- | ------------------------------------- | --------- |
| `$05B0`     | `$0DB1` | `DD 0D`                                                                                                             | Next line                             | `$0DDD`   |
| `$05B2`     | `$0DB3` | `87 00`                                                                                                             | Line number                           | 135       |
| `$05B4`     | `$0DB5` | `A7`                                                                                                                | Keyword                               | `&`       |
| `$05B5`     | `$0DB6` | `30 2C 30 2C 54 42 25 2C 34 30 2C 22 20 56 4D 36 35 30 32 20 2F 2F 65 3A 20 74 68 65 20 65 78 61 6D 70 6C 65 73 22` | Ampersand arguments (original tokens) | See bytes |
| `$05DB`     | `$0DDC` | `00`                                                                                                                | Line terminator                       | `$00`     |

### Line 160

| File offset | Address | Bytes                                                                                                                        | Field               | Value                                                 |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | ------------------- | ----------------------------------------------------- |
| `$05DC`     | `$0DDD` | `1C 0E`                                                                                                                      | Next line           | `$0E1C`                                               |
| `$05DE`     | `$0DDF` | `A0 00`                                                                                                                      | Line number         | 160                                                   |
| `$05E0`     | `$0DE1` | `A5`                                                                                                                         | Keyword             | `IF`                                                  |
| `$05E1`     | `$0DE2` | `F3 04`                                                                                                                      | Variable reference  | INT slot 4 (`SL%`)                                    |
| `$05E3`     | `$0DE4` | `C5`                                                                                                                         | Keyword             | `=`                                                   |
| `$05E4`     | `$0DE5` | `EC 00`                                                                                                                      | 8-bit integer       | 0                                                     |
| `$05E6`     | `$0DE7` | `B9`                                                                                                                         | Keyword             | `THEN`                                                |
| `$05E7`     | `$0DE8` | `9E`                                                                                                                         | Keyword             | `VTAB`                                                |
| `$05E8`     | `$0DE9` | `EC 17`                                                                                                                      | 8-bit integer       | 23                                                    |
| `$05EA`     | `$0DEB` | `3A`                                                                                                                         | Statement separator | `:`                                                   |
| `$05EB`     | `$0DEC` | `95`                                                                                                                         | Keyword             | `HTAB`                                                |
| `$05EC`     | `$0DED` | `EC 01`                                                                                                                      | 8-bit integer       | 1                                                     |
| `$05EE`     | `$0DEF` | `3A`                                                                                                                         | Statement separator | `:`                                                   |
| `$05EF`     | `$0DF0` | `B0`                                                                                                                         | Keyword             | `PRINT`                                               |
| `$05F0`     | `$0DF1` | `F1 27 4E 6F 20 76 69 64 65 6F 20 63 61 72 64 3A 20 6F 6E 6C 79 20 49 4D 55 2E 54 49 4D 45 52 2C 20 50 4C 41 59 2E 4D 4F 44` | String literal      | 39 bytes, `"No video card: only IMU.TIMER, PLAY.MOD"` |
| `$0619`     | `$0E1A` | `3B`                                                                                                                         | Character           | `";"`                                                 |
| `$061A`     | `$0E1B` | `00`                                                                                                                         | Line terminator     | `$00`                                                 |

### Line 170

| File offset | Address | Bytes                                                                                                                                                            | Field                                 | Value     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------- | --------- |
| `$061B`     | `$0E1C` | `57 0E`                                                                                                                                                          | Next line                             | `$0E57`   |
| `$061D`     | `$0E1E` | `AA 00`                                                                                                                                                          | Line number                           | 170       |
| `$061F`     | `$0E20` | `A7`                                                                                                                                                             | Keyword                               | `&`       |
| `$0620`     | `$0E21` | `32 33 2C 30 2C 4B 42 25 2C 34 30 2C 22 20 41 72 72 6F 77 73 3A 20 63 68 6F 6F 73 65 20 20 52 65 74 75 72 6E 3A 20 72 75 6E 20 20 45 73 63 3A 20 71 75 69 74 22` | Ampersand arguments (original tokens) | See bytes |
| `$0655`     | `$0E56` | `00`                                                                                                                                                             | Line terminator                       | `$00`     |

### Line 180

| File offset | Address | Bytes                                                                                                                                                                                                                                                                                                                                                                                                                           | Field                                 | Value                                                                                                                                          |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------- |
| `$0656`     | `$0E57` | `EE 0E`                                                                                                                                                                                                                                                                                                                                                                                                                         | Next line                             | `$0EEE`                                                                                                                                        |
| `$0658`     | `$0E59` | `B4 00`                                                                                                                                                                                                                                                                                                                                                                                                                         | Line number                           | 180                                                                                                                                            |
| `$065A`     | `$0E5B` | `A7`                                                                                                                                                                                                                                                                                                                                                                                                                            | Keyword                               | `&`                                                                                                                                            |
| `$065B`     | `$0E5C` | `4D 53 25 2C 30`                                                                                                                                                                                                                                                                                                                                                                                                                | Ampersand arguments (original tokens) | See bytes                                                                                                                                      |
| `$0660`     | `$0E61` | `3A`                                                                                                                                                                                                                                                                                                                                                                                                                            | Statement separator                   | `:`                                                                                                                                            |
| `$0661`     | `$0E62` | `AA`                                                                                                                                                                                                                                                                                                                                                                                                                            | Keyword                               | `REM`                                                                                                                                          |
| `$0662`     | `$0E63` | `20 54 48 45 20 57 49 4E 44 4F 57 20 4F 46 20 31 37 20 52 4F 57 53 20 4F 4E 20 54 48 45 20 45 4E 54 52 49 45 53 2C 20 53 27 53 20 44 45 53 43 52 49 50 54 49 4F 4E 2C 20 54 48 45 20 43 55 52 53 4F 52 20 4F 4E 20 53 20 28 4D 45 4E 55 2E 46 58 20 52 45 41 44 53 20 46 24 2C 20 54 24 2C 20 4C 24 3B 20 49 54 20 53 43 52 4F 4C 4C 53 20 42 59 20 49 54 53 45 4C 46 20 57 49 54 48 20 4D 4F 52 45 20 54 48 41 4E 20 31 37 29` | Comment text                          | `" THE WINDOW OF 17 ROWS ON THE ENTRIES, S'S DESCRIPTION, THE CURSOR ON S (MENU.FX READS F$, T$, L$; IT SCROLLS BY ITSELF WITH MORE THAN 17)"` |
| `$06EC`     | `$0EED` | `00`                                                                                                                                                                                                                                                                                                                                                                                                                            | Line terminator                       | `$00`                                                                                                                                          |

### Line 200

| File offset | Address | Bytes                                                                                                                                                                     | Field                               | Value                                                        |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------- | ------------------------------------------------------------ |
| `$06ED`     | `$0EEE` | `2D 0F`                                                                                                                                                                   | Next line                           | `$0F2D`                                                      |
| `$06EF`     | `$0EF0` | `C8 00`                                                                                                                                                                   | Line number                         | 200                                                          |
| `$06F1`     | `$0EF2` | `00`                                                                                                                                                                      | Comment line (the runtime skips it) | `$00`                                                        |
| `$06F2`     | `$0EF3` | `AA`                                                                                                                                                                      | Keyword                             | `REM`                                                        |
| `$06F3`     | `$0EF4` | `20 54 48 45 20 4B 45 59 53 3A 20 55 50 20 2F 20 4C 45 46 54 20 54 48 45 20 50 52 45 56 49 4F 55 53 2C 20 44 4F 57 4E 20 2F 20 52 49 47 48 54 20 54 48 45 20 4E 45 58 54` | Comment text                        | `" THE KEYS: UP / LEFT THE PREVIOUS, DOWN / RIGHT THE NEXT"` |
| `$072B`     | `$0F2C` | `00`                                                                                                                                                                      | Line terminator                     | `$00`                                                        |

### Line 210

| File offset | Address | Bytes   | Field               | Value             |
| ----------- | ------- | ------- | ------------------- | ----------------- |
| `$072C`     | `$0F2D` | `44 0F` | Next line           | `$0F44`           |
| `$072E`     | `$0F2F` | `D2 00` | Line number         | 210               |
| `$0730`     | `$0F31` | `B3`    | Keyword             | `GET`             |
| `$0731`     | `$0F32` | `F4 03` | Variable reference  | STR slot 3 (`K$`) |
| `$0733`     | `$0F34` | `3A`    | Statement separator | `:`               |
| `$0734`     | `$0F35` | `F3 03` | Variable reference  | INT slot 3 (`K%`) |
| `$0736`     | `$0F37` | `C5`    | Keyword             | `=`               |
| `$0737`     | `$0F38` | `DA`    | Keyword             | `ASC`             |
| `$0738`     | `$0F39` | `28`    | Character           | `"("`             |
| `$0739`     | `$0F3A` | `F4 03` | Variable reference  | STR slot 3 (`K$`) |
| `$073B`     | `$0F3C` | `29`    | Character           | `")"`             |
| `$073C`     | `$0F3D` | `3A`    | Statement separator | `:`               |
| `$073D`     | `$0F3E` | `F3 06` | Variable reference  | INT slot 6 (`O%`) |
| `$073F`     | `$0F40` | `C5`    | Keyword             | `=`               |
| `$0740`     | `$0F41` | `F3 00` | Variable reference  | INT slot 0 (`S%`) |
| `$0742`     | `$0F43` | `00`    | Line terminator     | `$00`             |

### Line 220

| File offset | Address | Bytes   | Field               | Value             |
| ----------- | ------- | ------- | ------------------- | ----------------- |
| `$0743`     | `$0F44` | `6B 0F` | Next line           | `$0F6B`           |
| `$0745`     | `$0F46` | `DC 00` | Line number         | 220               |
| `$0747`     | `$0F48` | `A5`    | Keyword             | `IF`              |
| `$0748`     | `$0F49` | `F3 03` | Variable reference  | INT slot 3 (`K%`) |
| `$074A`     | `$0F4B` | `C5`    | Keyword             | `=`               |
| `$074B`     | `$0F4C` | `EC 0B` | 8-bit integer       | 11                |
| `$074D`     | `$0F4E` | `C3`    | Keyword             | `OR`              |
| `$074E`     | `$0F4F` | `F3 03` | Variable reference  | INT slot 3 (`K%`) |
| `$0750`     | `$0F51` | `C5`    | Keyword             | `=`               |
| `$0751`     | `$0F52` | `EC 08` | 8-bit integer       | 8                 |
| `$0753`     | `$0F54` | `B9`    | Keyword             | `THEN`            |
| `$0754`     | `$0F55` | `F3 00` | Variable reference  | INT slot 0 (`S%`) |
| `$0756`     | `$0F57` | `C5`    | Keyword             | `=`               |
| `$0757`     | `$0F58` | `F3 00` | Variable reference  | INT slot 0 (`S%`) |
| `$0759`     | `$0F5A` | `BE`    | Keyword             | `-`               |
| `$075A`     | `$0F5B` | `EC 01` | 8-bit integer       | 1                 |
| `$075C`     | `$0F5D` | `3A`    | Statement separator | `:`               |
| `$075D`     | `$0F5E` | `A5`    | Keyword             | `IF`              |
| `$075E`     | `$0F5F` | `F3 00` | Variable reference  | INT slot 0 (`S%`) |
| `$0760`     | `$0F61` | `C6`    | Keyword             | `<`               |
| `$0761`     | `$0F62` | `EC 01` | 8-bit integer       | 1                 |
| `$0763`     | `$0F64` | `B9`    | Keyword             | `THEN`            |
| `$0764`     | `$0F65` | `F3 00` | Variable reference  | INT slot 0 (`S%`) |
| `$0766`     | `$0F67` | `C5`    | Keyword             | `=`               |
| `$0767`     | `$0F68` | `F3 02` | Variable reference  | INT slot 2 (`N%`) |
| `$0769`     | `$0F6A` | `00`    | Line terminator     | `$00`             |

### Line 230

| File offset | Address | Bytes   | Field               | Value             |
| ----------- | ------- | ------- | ------------------- | ----------------- |
| `$076A`     | `$0F6B` | `92 0F` | Next line           | `$0F92`           |
| `$076C`     | `$0F6D` | `E6 00` | Line number         | 230               |
| `$076E`     | `$0F6F` | `A5`    | Keyword             | `IF`              |
| `$076F`     | `$0F70` | `F3 03` | Variable reference  | INT slot 3 (`K%`) |
| `$0771`     | `$0F72` | `C5`    | Keyword             | `=`               |
| `$0772`     | `$0F73` | `EC 0A` | 8-bit integer       | 10                |
| `$0774`     | `$0F75` | `C3`    | Keyword             | `OR`              |
| `$0775`     | `$0F76` | `F3 03` | Variable reference  | INT slot 3 (`K%`) |
| `$0777`     | `$0F78` | `C5`    | Keyword             | `=`               |
| `$0778`     | `$0F79` | `EC 15` | 8-bit integer       | 21                |
| `$077A`     | `$0F7B` | `B9`    | Keyword             | `THEN`            |
| `$077B`     | `$0F7C` | `F3 00` | Variable reference  | INT slot 0 (`S%`) |
| `$077D`     | `$0F7E` | `C5`    | Keyword             | `=`               |
| `$077E`     | `$0F7F` | `F3 00` | Variable reference  | INT slot 0 (`S%`) |
| `$0780`     | `$0F81` | `BD`    | Keyword             | `+`               |
| `$0781`     | `$0F82` | `EC 01` | 8-bit integer       | 1                 |
| `$0783`     | `$0F84` | `3A`    | Statement separator | `:`               |
| `$0784`     | `$0F85` | `A5`    | Keyword             | `IF`              |
| `$0785`     | `$0F86` | `F3 00` | Variable reference  | INT slot 0 (`S%`) |
| `$0787`     | `$0F88` | `C4`    | Keyword             | `>`               |
| `$0788`     | `$0F89` | `F3 02` | Variable reference  | INT slot 2 (`N%`) |
| `$078A`     | `$0F8B` | `B9`    | Keyword             | `THEN`            |
| `$078B`     | `$0F8C` | `F3 00` | Variable reference  | INT slot 0 (`S%`) |
| `$078D`     | `$0F8E` | `C5`    | Keyword             | `=`               |
| `$078E`     | `$0F8F` | `EC 01` | 8-bit integer       | 1                 |
| `$0790`     | `$0F91` | `00`    | Line terminator     | `$00`             |

### Line 240

| File offset | Address | Bytes         | Field              | Value              |
| ----------- | ------- | ------------- | ------------------ | ------------------ |
| `$0791`     | `$0F92` | `A3 0F`       | Next line          | `$0FA3`            |
| `$0793`     | `$0F94` | `F0 00`       | Line number        | 240                |
| `$0795`     | `$0F96` | `A5`          | Keyword            | `IF`               |
| `$0796`     | `$0F97` | `F3 03`       | Variable reference | INT slot 3 (`K%`)  |
| `$0798`     | `$0F99` | `C5`          | Keyword            | `=`                |
| `$0799`     | `$0F9A` | `EC 0D`       | 8-bit integer      | 13                 |
| `$079B`     | `$0F9C` | `B9`          | Keyword            | `THEN`             |
| `$079C`     | `$0F9D` | `A4`          | Keyword            | `GOTO`             |
| `$079D`     | `$0F9E` | `EF 0F F4 01` | Line target        | Line 500 → `$0FEF` |
| `$07A1`     | `$0FA2` | `00`          | Line terminator    | `$00`              |

### Line 250

| File offset | Address | Bytes         | Field              | Value              |
| ----------- | ------- | ------------- | ------------------ | ------------------ |
| `$07A2`     | `$0FA3` | `B4 0F`       | Next line          | `$0FB4`            |
| `$07A4`     | `$0FA5` | `FA 00`       | Line number        | 250                |
| `$07A6`     | `$0FA7` | `A5`          | Keyword            | `IF`               |
| `$07A7`     | `$0FA8` | `F3 03`       | Variable reference | INT slot 3 (`K%`)  |
| `$07A9`     | `$0FAA` | `C5`          | Keyword            | `=`                |
| `$07AA`     | `$0FAB` | `EC 1B`       | 8-bit integer      | 27                 |
| `$07AC`     | `$0FAD` | `B9`          | Keyword            | `THEN`             |
| `$07AD`     | `$0FAE` | `A4`          | Keyword            | `GOTO`             |
| `$07AE`     | `$0FAF` | `D2 0F 18 01` | Line target        | Line 280 → `$0FD2` |
| `$07B2`     | `$0FB3` | `00`          | Line terminator    | `$00`              |

### Line 260

| File offset | Address | Bytes               | Field                                 | Value             |
| ----------- | ------- | ------------------- | ------------------------------------- | ----------------- |
| `$07B3`     | `$0FB4` | `C8 0F`             | Next line                             | `$0FC8`           |
| `$07B5`     | `$0FB6` | `04 01`             | Line number                           | 260               |
| `$07B7`     | `$0FB8` | `A5`                | Keyword                               | `IF`              |
| `$07B8`     | `$0FB9` | `F3 00`             | Variable reference                    | INT slot 0 (`S%`) |
| `$07BA`     | `$0FBB` | `C6`                | Keyword                               | `<`               |
| `$07BB`     | `$0FBC` | `C4`                | Keyword                               | `>`               |
| `$07BC`     | `$0FBD` | `F3 06`             | Variable reference                    | INT slot 6 (`O%`) |
| `$07BE`     | `$0FBF` | `B9`                | Keyword                               | `THEN`            |
| `$07BF`     | `$0FC0` | `A7`                | Keyword                               | `&`               |
| `$07C0`     | `$0FC1` | `4D 53 25 2C 4F 25` | Ampersand arguments (original tokens) | See bytes         |
| `$07C6`     | `$0FC7` | `00`                | Line terminator                       | `$00`             |

### Line 270

| File offset | Address | Bytes         | Field           | Value              |
| ----------- | ------- | ------------- | --------------- | ------------------ |
| `$07C7`     | `$0FC8` | `D2 0F`       | Next line       | `$0FD2`            |
| `$07C9`     | `$0FCA` | `0E 01`       | Line number     | 270                |
| `$07CB`     | `$0FCC` | `A4`          | Keyword         | `GOTO`             |
| `$07CC`     | `$0FCD` | `2D 0F D2 00` | Line target     | Line 210 → `$0F2D` |
| `$07D0`     | `$0FD1` | `00`          | Line terminator | `$00`              |

### Line 280

| File offset | Address | Bytes      | Field               | Value              |
| ----------- | ------- | ---------- | ------------------- | ------------------ |
| `$07D1`     | `$0FD2` | `EF 0F`    | Next line           | `$0FEF`            |
| `$07D3`     | `$0FD4` | `18 01`    | Line number         | 280                |
| `$07D5`     | `$0FD6` | `AF`       | Keyword             | `POKE`             |
| `$07D6`     | `$0FD7` | `EF CF 03` | 16-bit integer      | `$3CF`             |
| `$07D9`     | `$0FDA` | `2C`       | Character           | `","`              |
| `$07DA`     | `$0FDB` | `F3 00`    | Variable reference  | INT slot 0 (`S%`)  |
| `$07DC`     | `$0FDD` | `3A`       | Statement separator | `:`                |
| `$07DD`     | `$0FDE` | `AF`       | Keyword             | `POKE`             |
| `$07DE`     | `$0FDF` | `EF 0E C0` | 16-bit integer      | `$C00E`            |
| `$07E1`     | `$0FE2` | `2C`       | Character           | `","`              |
| `$07E2`     | `$0FE3` | `EC 00`    | 8-bit integer       | 0                  |
| `$07E4`     | `$0FE5` | `3A`       | Statement separator | `:`                |
| `$07E5`     | `$0FE6` | `B0`       | Keyword             | `PRINT`            |
| `$07E6`     | `$0FE7` | `F4 04`    | Variable reference  | STR slot 4 (`CR$`) |
| `$07E8`     | `$0FE9` | `3B`       | Character           | `";"`              |
| `$07E9`     | `$0FEA` | `3A`       | Statement separator | `:`                |
| `$07EA`     | `$0FEB` | `96`       | Keyword             | `HOME`             |
| `$07EB`     | `$0FEC` | `3A`       | Statement separator | `:`                |
| `$07EC`     | `$0FED` | `80`       | Keyword             | `END`              |
| `$07ED`     | `$0FEE` | `00`       | Line terminator     | `$00`              |

### Line 500

| File offset | Address | Bytes                                                                                                                                                                                                                                                                                                                                                               | Field                               | Value                                                                                                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------- | -------------------------------------------------------------------------------------------------------------------------- |
| `$07EE`     | `$0FEF` | `6C 10`                                                                                                                                                                                                                                                                                                                                                             | Next line                           | `$106C`                                                                                                                    |
| `$07F0`     | `$0FF1` | `F4 01`                                                                                                                                                                                                                                                                                                                                                             | Line number                         | 500                                                                                                                        |
| `$07F2`     | `$0FF3` | `00`                                                                                                                                                                                                                                                                                                                                                                | Comment line (the runtime skips it) | `$00`                                                                                                                      |
| `$07F3`     | `$0FF4` | `AA`                                                                                                                                                                                                                                                                                                                                                                | Keyword                             | `REM`                                                                                                                      |
| `$07F4`     | `$0FF5` | `20 52 55 4E 20 49 54 2E 20 4B 28 53 29 3A 20 30 20 41 20 42 49 4E 41 52 59 2C 20 31 20 41 20 42 41 53 49 43 20 50 52 4F 47 52 41 4D 20 28 54 48 45 20 50 52 45 46 49 58 20 54 48 45 20 52 4F 4F 54 3A 20 52 55 4E 20 44 45 4D 4F 20 41 54 20 49 54 53 20 50 52 4F 4D 50 54 29 2C 20 32 20 4F 4E 45 20 41 54 20 54 48 45 20 56 4F 4C 55 4D 45 27 53 20 52 4F 4F 54` | Comment text                        | `" RUN IT. K(S): 0 A BINARY, 1 A BASIC PROGRAM (THE PREFIX THE ROOT: RUN DEMO AT ITS PROMPT), 2 ONE AT THE VOLUME'S ROOT"` |
| `$086A`     | `$106B` | `00`                                                                                                                                                                                                                                                                                                                                                                | Line terminator                     | `$00`                                                                                                                      |

### Line 510

| File offset | Address | Bytes                                                                                                                                                   | Field               | Value                                                  |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------- | ------------------------------------------------------ |
| `$086B`     | `$106C` | `D4 10`                                                                                                                                                 | Next line           | `$10D4`                                                |
| `$086D`     | `$106E` | `FE 01`                                                                                                                                                 | Line number         | 510                                                    |
| `$086F`     | `$1070` | `AF`                                                                                                                                                    | Keyword             | `POKE`                                                 |
| `$0870`     | `$1071` | `EF CF 03`                                                                                                                                              | 16-bit integer      | `$3CF`                                                 |
| `$0873`     | `$1074` | `2C`                                                                                                                                                    | Character           | `","`                                                  |
| `$0874`     | `$1075` | `F3 00`                                                                                                                                                 | Variable reference  | INT slot 0 (`S%`)                                      |
| `$0876`     | `$1077` | `3A`                                                                                                                                                    | Statement separator | `:`                                                    |
| `$0877`     | `$1078` | `AF`                                                                                                                                                    | Keyword             | `POKE`                                                 |
| `$0878`     | `$1079` | `EF 0E C0`                                                                                                                                              | 16-bit integer      | `$C00E`                                                |
| `$087B`     | `$107C` | `2C`                                                                                                                                                    | Character           | `","`                                                  |
| `$087C`     | `$107D` | `EC 00`                                                                                                                                                 | 8-bit integer       | 0                                                      |
| `$087E`     | `$107F` | `3A`                                                                                                                                                    | Statement separator | `:`                                                    |
| `$087F`     | `$1080` | `B0`                                                                                                                                                    | Keyword             | `PRINT`                                                |
| `$0880`     | `$1081` | `F4 04`                                                                                                                                                 | Variable reference  | STR slot 4 (`CR$`)                                     |
| `$0882`     | `$1083` | `3B`                                                                                                                                                    | Character           | `";"`                                                  |
| `$0883`     | `$1084` | `3A`                                                                                                                                                    | Statement separator | `:`                                                    |
| `$0884`     | `$1085` | `88`                                                                                                                                                    | Keyword             | `TEXT`                                                 |
| `$0885`     | `$1086` | `3A`                                                                                                                                                    | Statement separator | `:`                                                    |
| `$0886`     | `$1087` | `A5`                                                                                                                                                    | Keyword             | `IF`                                                   |
| `$0887`     | `$1088` | `F7 00`                                                                                                                                                 | Variable reference  | STR array slot 0 (`F$`)                                |
| `$0889`     | `$108A` | `28`                                                                                                                                                    | Character           | `"("`                                                  |
| `$088A`     | `$108B` | `F3 00`                                                                                                                                                 | Variable reference  | INT slot 0 (`S%`)                                      |
| `$088C`     | `$108D` | `29`                                                                                                                                                    | Character           | `")"`                                                  |
| `$088D`     | `$108E` | `C6`                                                                                                                                                    | Keyword             | `<`                                                    |
| `$088E`     | `$108F` | `C4`                                                                                                                                                    | Keyword             | `>`                                                    |
| `$088F`     | `$1090` | `F1 0B 53 43 52 4F 4C 4C 2E 54 45 58 54`                                                                                                                | String literal      | 11 bytes, `"SCROLL.TEXT"`                              |
| `$089C`     | `$109D` | `B9`                                                                                                                                                    | Keyword             | `THEN`                                                 |
| `$089D`     | `$109E` | `96`                                                                                                                                                    | Keyword             | `HOME`                                                 |
| `$089E`     | `$109F` | `3A`                                                                                                                                                    | Statement separator | `:`                                                    |
| `$089F`     | `$10A0` | `AA`                                                                                                                                                    | Keyword             | `REM`                                                  |
| `$08A0`     | `$10A1` | `20 53 43 52 4F 4C 4C 2E 54 45 58 54 20 53 43 52 4F 4C 4C 53 20 54 48 45 20 53 43 52 45 45 4E 20 41 53 20 49 54 20 49 53 3A 20 54 48 45 20 4D 45 4E 55` | Comment text        | `" SCROLL.TEXT SCROLLS THE SCREEN AS IT IS: THE MENU"` |
| `$08D2`     | `$10D3` | `00`                                                                                                                                                    | Line terminator     | `$00`                                                  |

### Line 515

| File offset | Address | Bytes                                             | Field               | Value                        |
| ----------- | ------- | ------------------------------------------------- | ------------------- | ---------------------------- |
| `$08D3`     | `$10D4` | `0C 11`                                           | Next line           | `$110C`                      |
| `$08D5`     | `$10D6` | `03 02`                                           | Line number         | 515                          |
| `$08D7`     | `$10D8` | `A5`                                              | Keyword             | `IF`                         |
| `$08D8`     | `$10D9` | `F7 00`                                           | Variable reference  | STR array slot 0 (`F$`)      |
| `$08DA`     | `$10DB` | `28`                                              | Character           | `"("`                        |
| `$08DB`     | `$10DC` | `F3 00`                                           | Variable reference  | INT slot 0 (`S%`)            |
| `$08DD`     | `$10DE` | `29`                                              | Character           | `")"`                        |
| `$08DE`     | `$10DF` | `C5`                                              | Keyword             | `=`                          |
| `$08DF`     | `$10E0` | `F1 05 49 4E 54 52 4F`                            | String literal      | 5 bytes, `"INTRO"`           |
| `$08E6`     | `$10E7` | `C2`                                              | Keyword             | `AND`                        |
| `$08E7`     | `$10E8` | `D6`                                              | Keyword             | `PEEK`                       |
| `$08E8`     | `$10E9` | `28`                                              | Character           | `"("`                        |
| `$08E9`     | `$10EA` | `EF 16 C0`                                        | 16-bit integer      | `$C016`                      |
| `$08EC`     | `$10ED` | `29`                                              | Character           | `")"`                        |
| `$08ED`     | `$10EE` | `C4`                                              | Keyword             | `>`                          |
| `$08EE`     | `$10EF` | `EC 7F`                                           | 8-bit integer       | 127                          |
| `$08F0`     | `$10F1` | `B9`                                              | Keyword             | `THEN`                       |
| `$08F1`     | `$10F2` | `B0`                                              | Keyword             | `PRINT`                      |
| `$08F2`     | `$10F3` | `F4 00`                                           | Variable reference  | STR slot 0 (`D$`)            |
| `$08F4`     | `$10F5` | `F1 0E 52 55 4E 20 49 4E 54 52 4F 2E 46 41 53 54` | String literal      | 14 bytes, `"RUN INTRO.FAST"` |
| `$0904`     | `$1105` | `3A`                                              | Statement separator | `:`                          |
| `$0905`     | `$1106` | `A4`                                              | Keyword             | `GOTO`                       |
| `$0906`     | `$1107` | `27 12 30 02`                                     | Line target         | Line 560 → `$1227`           |
| `$090A`     | `$110B` | `00`                                              | Line terminator     | `$00`                        |

### Line 520

| File offset | Address | Bytes                                          | Field               | Value                       |
| ----------- | ------- | ---------------------------------------------- | ------------------- | --------------------------- |
| `$090B`     | `$110C` | `43 11`                                        | Next line           | `$1143`                     |
| `$090D`     | `$110E` | `08 02`                                        | Line number         | 520                         |
| `$090F`     | `$1110` | `A5`                                           | Keyword             | `IF`                        |
| `$0910`     | `$1111` | `F6 00`                                        | Variable reference  | INT array slot 0 (`K%`)     |
| `$0912`     | `$1113` | `28`                                           | Character           | `"("`                       |
| `$0913`     | `$1114` | `F3 00`                                        | Variable reference  | INT slot 0 (`S%`)           |
| `$0915`     | `$1116` | `29`                                           | Character           | `")"`                       |
| `$0916`     | `$1117` | `C5`                                           | Keyword             | `=`                         |
| `$0917`     | `$1118` | `EC 01`                                        | 8-bit integer       | 1                           |
| `$0919`     | `$111A` | `B9`                                           | Keyword             | `THEN`                      |
| `$091A`     | `$111B` | `B0`                                           | Keyword             | `PRINT`                     |
| `$091B`     | `$111C` | `F4 00`                                        | Variable reference  | STR slot 0 (`D$`)           |
| `$091D`     | `$111E` | `F1 07 50 52 45 46 49 58 20`                   | String literal      | 7 bytes, `"PREFIX "`        |
| `$0926`     | `$1127` | `F4 02`                                        | Variable reference  | STR slot 2 (`V$`)           |
| `$0928`     | `$1129` | `3A`                                           | Statement separator | `:`                         |
| `$0929`     | `$112A` | `B0`                                           | Keyword             | `PRINT`                     |
| `$092A`     | `$112B` | `F4 00`                                        | Variable reference  | STR slot 0 (`D$`)           |
| `$092C`     | `$112D` | `F1 0D 52 55 4E 20 45 58 41 4D 50 4C 45 53 2F` | String literal      | 13 bytes, `"RUN EXAMPLES/"` |
| `$093B`     | `$113C` | `F7 00`                                        | Variable reference  | STR array slot 0 (`F$`)     |
| `$093D`     | `$113E` | `28`                                           | Character           | `"("`                       |
| `$093E`     | `$113F` | `F3 00`                                        | Variable reference  | INT slot 0 (`S%`)           |
| `$0940`     | `$1141` | `29`                                           | Character           | `")"`                       |
| `$0941`     | `$1142` | `00`                                           | Line terminator     | `$00`                       |

### Line 525

| File offset | Address | Bytes                                                      | Field               | Value                           |
| ----------- | ------- | ---------------------------------------------------------- | ------------------- | ------------------------------- |
| `$0942`     | `$1143` | `90 11`                                                    | Next line           | `$1190`                         |
| `$0944`     | `$1145` | `0D 02`                                                    | Line number         | 525                             |
| `$0946`     | `$1147` | `A5`                                                       | Keyword             | `IF`                            |
| `$0947`     | `$1148` | `F7 00`                                                    | Variable reference  | STR array slot 0 (`F$`)         |
| `$0949`     | `$114A` | `28`                                                       | Character           | `"("`                           |
| `$094A`     | `$114B` | `F3 00`                                                    | Variable reference  | INT slot 0 (`S%`)               |
| `$094C`     | `$114D` | `29`                                                       | Character           | `")"`                           |
| `$094D`     | `$114E` | `C5`                                                       | Keyword             | `=`                             |
| `$094E`     | `$114F` | `F1 08 50 4C 41 59 2E 4D 4F 44`                            | String literal      | 8 bytes, `"PLAY.MOD"`           |
| `$0958`     | `$1159` | `C2`                                                       | Keyword             | `AND`                           |
| `$0959`     | `$115A` | `D6`                                                       | Keyword             | `PEEK`                          |
| `$095A`     | `$115B` | `28`                                                       | Character           | `"("`                           |
| `$095B`     | `$115C` | `EF 16 C0`                                                 | 16-bit integer      | `$C016`                         |
| `$095E`     | `$115F` | `29`                                                       | Character           | `")"`                           |
| `$095F`     | `$1160` | `C4`                                                       | Keyword             | `>`                             |
| `$0960`     | `$1161` | `EC 7F`                                                    | 8-bit integer       | 127                             |
| `$0962`     | `$1163` | `B9`                                                       | Keyword             | `THEN`                          |
| `$0963`     | `$1164` | `B0`                                                       | Keyword             | `PRINT`                         |
| `$0964`     | `$1165` | `F4 00`                                                    | Variable reference  | STR slot 0 (`D$`)               |
| `$0966`     | `$1167` | `F1 07 50 52 45 46 49 58 20`                               | String literal      | 7 bytes, `"PREFIX "`            |
| `$096F`     | `$1170` | `F4 02`                                                    | Variable reference  | STR slot 2 (`V$`)               |
| `$0971`     | `$1172` | `3A`                                                       | Statement separator | `:`                             |
| `$0972`     | `$1173` | `B0`                                                       | Keyword             | `PRINT`                         |
| `$0973`     | `$1174` | `F4 00`                                                    | Variable reference  | STR slot 0 (`D$`)               |
| `$0975`     | `$1176` | `F1 11 52 55 4E 20 50 4C 41 59 2E 4D 4F 44 2E 46 41 53 54` | String literal      | 17 bytes, `"RUN PLAY.MOD.FAST"` |
| `$0988`     | `$1189` | `3A`                                                       | Statement separator | `:`                             |
| `$0989`     | `$118A` | `A4`                                                       | Keyword             | `GOTO`                          |
| `$098A`     | `$118B` | `27 12 30 02`                                              | Line target         | Line 560 → `$1227`              |
| `$098E`     | `$118F` | `00`                                                       | Line terminator     | `$00`                           |

### Line 530

| File offset | Address | Bytes                        | Field               | Value                   |
| ----------- | ------- | ---------------------------- | ------------------- | ----------------------- |
| `$098F`     | `$1190` | `BE 11`                      | Next line           | `$11BE`                 |
| `$0991`     | `$1192` | `12 02`                      | Line number         | 530                     |
| `$0993`     | `$1194` | `A5`                         | Keyword             | `IF`                    |
| `$0994`     | `$1195` | `F6 00`                      | Variable reference  | INT array slot 0 (`K%`) |
| `$0996`     | `$1197` | `28`                         | Character           | `"("`                   |
| `$0997`     | `$1198` | `F3 00`                      | Variable reference  | INT slot 0 (`S%`)       |
| `$0999`     | `$119A` | `29`                         | Character           | `")"`                   |
| `$099A`     | `$119B` | `C5`                         | Keyword             | `=`                     |
| `$099B`     | `$119C` | `EC 02`                      | 8-bit integer       | 2                       |
| `$099D`     | `$119E` | `B9`                         | Keyword             | `THEN`                  |
| `$099E`     | `$119F` | `B0`                         | Keyword             | `PRINT`                 |
| `$099F`     | `$11A0` | `F4 00`                      | Variable reference  | STR slot 0 (`D$`)       |
| `$09A1`     | `$11A2` | `F1 07 50 52 45 46 49 58 20` | String literal      | 7 bytes, `"PREFIX "`    |
| `$09AA`     | `$11AB` | `F4 02`                      | Variable reference  | STR slot 2 (`V$`)       |
| `$09AC`     | `$11AD` | `3A`                         | Statement separator | `:`                     |
| `$09AD`     | `$11AE` | `B0`                         | Keyword             | `PRINT`                 |
| `$09AE`     | `$11AF` | `F4 00`                      | Variable reference  | STR slot 0 (`D$`)       |
| `$09B0`     | `$11B1` | `F1 04 52 55 4E 20`          | String literal      | 4 bytes, `"RUN "`       |
| `$09B6`     | `$11B7` | `F7 00`                      | Variable reference  | STR array slot 0 (`F$`) |
| `$09B8`     | `$11B9` | `28`                         | Character           | `"("`                   |
| `$09B9`     | `$11BA` | `F3 00`                      | Variable reference  | INT slot 0 (`S%`)       |
| `$09BB`     | `$11BC` | `29`                         | Character           | `")"`                   |
| `$09BC`     | `$11BD` | `00`                         | Line terminator     | `$00`                   |

### Line 540

| File offset | Address | Bytes                  | Field              | Value                   |
| ----------- | ------- | ---------------------- | ------------------ | ----------------------- |
| `$09BD`     | `$11BE` | `D3 11`                | Next line          | `$11D3`                 |
| `$09BF`     | `$11C0` | `1C 02`                | Line number        | 540                     |
| `$09C1`     | `$11C2` | `B0`                   | Keyword            | `PRINT`                 |
| `$09C2`     | `$11C3` | `F4 00`                | Variable reference | STR slot 0 (`D$`)       |
| `$09C4`     | `$11C5` | `F1 05 42 52 55 4E 20` | String literal     | 5 bytes, `"BRUN "`      |
| `$09CB`     | `$11CC` | `F7 00`                | Variable reference | STR array slot 0 (`F$`) |
| `$09CD`     | `$11CE` | `28`                   | Character          | `"("`                   |
| `$09CE`     | `$11CF` | `F3 00`                | Variable reference | INT slot 0 (`S%`)       |
| `$09D0`     | `$11D1` | `29`                   | Character          | `")"`                   |
| `$09D1`     | `$11D2` | `00`                   | Line terminator    | `$00`                   |

### Line 550

| File offset | Address | Bytes                                                                                                                              | Field               | Value                                           |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------------- | ------------------- | ----------------------------------------------- |
| `$09D2`     | `$11D3` | `27 12`                                                                                                                            | Next line           | `$1227`                                         |
| `$09D4`     | `$11D5` | `26 02`                                                                                                                            | Line number         | 550                                             |
| `$09D6`     | `$11D7` | `A5`                                                                                                                               | Keyword             | `IF`                                            |
| `$09D7`     | `$11D8` | `F7 00`                                                                                                                            | Variable reference  | STR array slot 0 (`F$`)                         |
| `$09D9`     | `$11DA` | `28`                                                                                                                               | Character           | `"("`                                           |
| `$09DA`     | `$11DB` | `F3 00`                                                                                                                            | Variable reference  | INT slot 0 (`S%`)                               |
| `$09DC`     | `$11DD` | `29`                                                                                                                               | Character           | `")"`                                           |
| `$09DD`     | `$11DE` | `C5`                                                                                                                               | Keyword             | `=`                                             |
| `$09DE`     | `$11DF` | `F1 06 45 58 50 41 4E 44`                                                                                                          | String literal      | 6 bytes, `"EXPAND"`                             |
| `$09E6`     | `$11E7` | `B9`                                                                                                                               | Keyword             | `THEN`                                          |
| `$09E7`     | `$11E8` | `B3`                                                                                                                               | Keyword             | `GET`                                           |
| `$09E8`     | `$11E9` | `F4 03`                                                                                                                            | Variable reference  | STR slot 3 (`K$`)                               |
| `$09EA`     | `$11EB` | `3A`                                                                                                                               | Statement separator | `:`                                             |
| `$09EB`     | `$11EC` | `AF`                                                                                                                               | Keyword             | `POKE`                                          |
| `$09EC`     | `$11ED` | `EF 80 C0`                                                                                                                         | 16-bit integer      | `$C080`                                         |
| `$09EF`     | `$11F0` | `BD`                                                                                                                               | Keyword             | `+`                                             |
| `$09F0`     | `$11F1` | `F3 04`                                                                                                                            | Variable reference  | INT slot 4 (`SL%`)                              |
| `$09F2`     | `$11F3` | `BF`                                                                                                                               | Keyword             | `*`                                             |
| `$09F3`     | `$11F4` | `ED 10`                                                                                                                            | 8-bit integer       | `$10`                                           |
| `$09F5`     | `$11F6` | `2C`                                                                                                                               | Character           | `","`                                           |
| `$09F6`     | `$11F7` | `EC 00`                                                                                                                            | 8-bit integer       | 0                                               |
| `$09F8`     | `$11F9` | `3A`                                                                                                                               | Statement separator | `:`                                             |
| `$09F9`     | `$11FA` | `AA`                                                                                                                               | Keyword             | `REM`                                           |
| `$09FA`     | `$11FB` | `20 41 20 4B 45 59 3A 20 54 48 45 20 43 41 52 44 27 53 20 4D 4F 44 45 20 30 2C 20 54 48 45 20 2F 2F 45 27 53 20 53 43 52 45 45 4E` | Comment text        | `" A KEY: THE CARD'S MODE 0, THE //E'S SCREEN"` |
| `$0A25`     | `$1226` | `00`                                                                                                                               | Line terminator     | `$00`                                           |

### Line 560

| File offset | Address | Bytes               | Field               | Value             |
| ----------- | ------- | ------------------- | ------------------- | ----------------- |
| `$0A26`     | `$1227` | `3F 12`             | Next line           | `$123F`           |
| `$0A28`     | `$1229` | `30 02`             | Line number         | 560               |
| `$0A2A`     | `$122B` | `88`                | Keyword             | `TEXT`            |
| `$0A2B`     | `$122C` | `3A`                | Statement separator | `:`               |
| `$0A2C`     | `$122D` | `B0`                | Keyword             | `PRINT`           |
| `$0A2D`     | `$122E` | `F4 00`             | Variable reference  | STR slot 0 (`D$`) |
| `$0A2F`     | `$1230` | `F1 04 52 55 4E 20` | String literal      | 4 bytes, `"RUN "` |
| `$0A35`     | `$1236` | `F4 02`             | Variable reference  | STR slot 2 (`V$`) |
| `$0A37`     | `$1238` | `F1 04 44 45 4D 4F` | String literal      | 4 bytes, `"DEMO"` |
| `$0A3D`     | `$123E` | `00`                | Line terminator     | `$00`             |

### Line 900

| File offset | Address | Bytes                                                                                                   | Field                               | Value                                  |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------- | ----------------------------------- | -------------------------------------- |
| `$0A3E`     | `$123F` | `68 12`                                                                                                 | Next line                           | `$1268`                                |
| `$0A40`     | `$1241` | `84 03`                                                                                                 | Line number                         | 900                                    |
| `$0A42`     | `$1243` | `00`                                                                                                    | Comment line (the runtime skips it) | `$00`                                  |
| `$0A43`     | `$1244` | `AA`                                                                                                    | Keyword                             | `REM`                                  |
| `$0A44`     | `$1245` | `20 41 4E 20 45 52 52 4F 52 3A 20 49 54 53 20 43 4F 44 45 2C 20 54 48 45 4E 20 54 48 45 20 4D 45 4E 55` | Comment text                        | `" AN ERROR: ITS CODE, THEN THE MENU"` |
| `$0A66`     | `$1267` | `00`                                                                                                    | Line terminator                     | `$00`                                  |

### Line 901

| File offset | Address | Bytes   | Field               | Value             |
| ----------- | ------- | ------- | ------------------- | ----------------- |
| `$0A67`     | `$1268` | `7C 12` | Next line           | `$127C`           |
| `$0A69`     | `$126A` | `85 03` | Line number         | 901               |
| `$0A6B`     | `$126C` | `F3 05` | Variable reference  | INT slot 5 (`E%`) |
| `$0A6D`     | `$126E` | `C5`    | Keyword             | `=`               |
| `$0A6E`     | `$126F` | `D6`    | Keyword             | `PEEK`            |
| `$0A6F`     | `$1270` | `28`    | Character           | `"("`             |
| `$0A70`     | `$1271` | `ED DE` | 8-bit integer       | `$DE`             |
| `$0A72`     | `$1273` | `29`    | Character           | `")"`             |
| `$0A73`     | `$1274` | `3A`    | Statement separator | `:`               |
| `$0A74`     | `$1275` | `AF`    | Keyword             | `POKE`            |
| `$0A75`     | `$1276` | `ED D8` | 8-bit integer       | `$D8`             |
| `$0A77`     | `$1278` | `2C`    | Character           | `","`             |
| `$0A78`     | `$1279` | `EC 00` | 8-bit integer       | 0                 |
| `$0A7A`     | `$127B` | `00`    | Line terminator     | `$00`             |

### Line 905

| File offset | Address | Bytes         | Field              | Value              |
| ----------- | ------- | ------------- | ------------------ | ------------------ |
| `$0A7B`     | `$127C` | `8D 12`       | Next line          | `$128D`            |
| `$0A7D`     | `$127E` | `89 03`       | Line number        | 905                |
| `$0A7F`     | `$1280` | `A5`          | Keyword            | `IF`               |
| `$0A80`     | `$1281` | `F3 05`       | Variable reference | INT slot 5 (`E%`)  |
| `$0A82`     | `$1283` | `C5`          | Keyword            | `=`                |
| `$0A83`     | `$1284` | `EC FF`       | 8-bit integer      | 255                |
| `$0A85`     | `$1286` | `B9`          | Keyword            | `THEN`             |
| `$0A86`     | `$1287` | `A4`          | Keyword            | `GOTO`             |
| `$0A87`     | `$1288` | `D2 0F 18 01` | Line target        | Line 280 → `$0FD2` |
| `$0A8B`     | `$128C` | `00`          | Line terminator    | `$00`              |

### Line 910

| File offset | Address | Bytes                              | Field               | Value                   |
| ----------- | ------- | ---------------------------------- | ------------------- | ----------------------- |
| `$0A8C`     | `$128D` | `CE 12`                            | Next line           | `$12CE`                 |
| `$0A8E`     | `$128F` | `8E 03`                            | Line number         | 910                     |
| `$0A90`     | `$1291` | `AF`                               | Keyword             | `POKE`                  |
| `$0A91`     | `$1292` | `EF 0E C0`                         | 16-bit integer      | `$C00E`                 |
| `$0A94`     | `$1295` | `2C`                               | Character           | `","`                   |
| `$0A95`     | `$1296` | `EC 00`                            | 8-bit integer       | 0                       |
| `$0A97`     | `$1298` | `3A`                               | Statement separator | `:`                     |
| `$0A98`     | `$1299` | `B0`                               | Keyword             | `PRINT`                 |
| `$0A99`     | `$129A` | `F4 00`                            | Variable reference  | STR slot 0 (`D$`)       |
| `$0A9B`     | `$129C` | `F1 07 50 52 45 46 49 58 20`       | String literal      | 7 bytes, `"PREFIX "`    |
| `$0AA4`     | `$12A5` | `F4 01`                            | Variable reference  | STR slot 1 (`P$`)       |
| `$0AA6`     | `$12A7` | `3A`                               | Statement separator | `:`                     |
| `$0AA7`     | `$12A8` | `B0`                               | Keyword             | `PRINT`                 |
| `$0AA8`     | `$12A9` | `F4 04`                            | Variable reference  | STR slot 4 (`CR$`)      |
| `$0AAA`     | `$12AB` | `3B`                               | Character           | `";"`                   |
| `$0AAB`     | `$12AC` | `3A`                               | Statement separator | `:`                     |
| `$0AAC`     | `$12AD` | `88`                               | Keyword             | `TEXT`                  |
| `$0AAD`     | `$12AE` | `3A`                               | Statement separator | `:`                     |
| `$0AAE`     | `$12AF` | `96`                               | Keyword             | `HOME`                  |
| `$0AAF`     | `$12B0` | `3A`                               | Statement separator | `:`                     |
| `$0AB0`     | `$12B1` | `B0`                               | Keyword             | `PRINT`                 |
| `$0AB1`     | `$12B2` | `F1 06 45 72 72 6F 72 20`          | String literal      | 6 bytes, `"Error "`     |
| `$0AB9`     | `$12BA` | `F3 05`                            | Variable reference  | INT slot 5 (`E%`)       |
| `$0ABB`     | `$12BC` | `F1 09 20 72 75 6E 6E 69 6E 67 20` | String literal      | 9 bytes, `" running "`  |
| `$0AC6`     | `$12C7` | `F7 00`                            | Variable reference  | STR array slot 0 (`F$`) |
| `$0AC8`     | `$12C9` | `28`                               | Character           | `"("`                   |
| `$0AC9`     | `$12CA` | `F3 00`                            | Variable reference  | INT slot 0 (`S%`)       |
| `$0ACB`     | `$12CC` | `29`                               | Character           | `")"`                   |
| `$0ACC`     | `$12CD` | `00`                               | Line terminator     | `$00`                   |

### Line 920

| File offset | Address | Bytes                                             | Field              | Value                        |
| ----------- | ------- | ------------------------------------------------- | ------------------ | ---------------------------- |
| `$0ACD`     | `$12CE` | `EB 12`                                           | Next line          | `$12EB`                      |
| `$0ACF`     | `$12D0` | `98 03`                                           | Line number        | 920                          |
| `$0AD1`     | `$12D2` | `A5`                                              | Keyword            | `IF`                         |
| `$0AD2`     | `$12D3` | `F3 05`                                           | Variable reference | INT slot 5 (`E%`)            |
| `$0AD4`     | `$12D5` | `C5`                                              | Keyword            | `=`                          |
| `$0AD5`     | `$12D6` | `EC 06`                                           | 8-bit integer      | 6                            |
| `$0AD7`     | `$12D8` | `B9`                                              | Keyword            | `THEN`                       |
| `$0AD8`     | `$12D9` | `B0`                                              | Keyword            | `PRINT`                      |
| `$0AD9`     | `$12DA` | `F1 0E 46 69 6C 65 20 6E 6F 74 20 66 6F 75 6E 64` | String literal     | 14 bytes, `"File not found"` |
| `$0AE9`     | `$12EA` | `00`                                              | Line terminator    | `$00`                        |

### Line 930

| File offset | Address | Bytes                                                | Field               | Value                         |
| ----------- | ------- | ---------------------------------------------------- | ------------------- | ----------------------------- |
| `$0AEA`     | `$12EB` | `0D 13`                                              | Next line           | `$130D`                       |
| `$0AEC`     | `$12ED` | `A2 03`                                              | Line number         | 930                           |
| `$0AEE`     | `$12EF` | `B0`                                                 | Keyword             | `PRINT`                       |
| `$0AEF`     | `$12F0` | `F1 0F 41 20 6B 65 79 3A 20 74 68 65 20 6D 65 6E 75` | String literal      | 15 bytes, `"A key: the menu"` |
| `$0B00`     | `$1301` | `3B`                                                 | Character           | `";"`                         |
| `$0B01`     | `$1302` | `3A`                                                 | Statement separator | `:`                           |
| `$0B02`     | `$1303` | `B3`                                                 | Keyword             | `GET`                         |
| `$0B03`     | `$1304` | `F4 03`                                              | Variable reference  | STR slot 3 (`K$`)             |
| `$0B05`     | `$1306` | `3A`                                                 | Statement separator | `:`                           |
| `$0B06`     | `$1307` | `A4`                                                 | Keyword             | `GOTO`                        |
| `$0B07`     | `$1308` | `91 0D 78 00`                                        | Line target         | Line 120 → `$0D91`            |
| `$0B0B`     | `$130C` | `00`                                                 | Line terminator     | `$00`                         |

### Line 1000

| File offset | Address | Bytes                                                                                                                                                                                                                                                                                                   | Field                               | Value                                                                                                    |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------- | -------------------------------------------------------------------------------------------------------- |
| `$0B0C`     | `$130D` | `76 13`                                                                                                                                                                                                                                                                                                 | Next line                           | `$1376`                                                                                                  |
| `$0B0E`     | `$130F` | `E8 03`                                                                                                                                                                                                                                                                                                 | Line number                         | 1000                                                                                                     |
| `$0B10`     | `$1311` | `00`                                                                                                                                                                                                                                                                                                    | Comment line (the runtime skips it) | `$00`                                                                                                    |
| `$0B11`     | `$1312` | `AA`                                                                                                                                                                                                                                                                                                    | Keyword                             | `REM`                                                                                                    |
| `$0B12`     | `$1313` | `20 46 49 4E 44 20 54 48 45 20 56 49 44 45 4F 20 43 41 52 44 3A 20 22 56 43 22 20 41 54 20 24 43 4E 46 30 2C 20 49 54 53 20 56 45 52 53 49 4F 4E 20 56 43 20 41 54 20 24 43 4E 46 32 2C 20 53 4C 4F 54 43 58 52 4F 4D 20 4F 4E 20 46 49 52 53 54 3B 20 53 4C 20 30 20 57 49 54 48 4F 55 54 20 4F 4E 45` | Comment text                        | `" FIND THE VIDEO CARD: \"VC\" AT $CNF0, ITS VERSION VC AT $CNF2, SLOTCXROM ON FIRST; SL 0 WITHOUT ONE"` |
| `$0B74`     | `$1375` | `00`                                                                                                                                                                                                                                                                                                    | Line terminator                     | `$00`                                                                                                    |

### Line 1010

| File offset | Address | Bytes      | Field               | Value              |
| ----------- | ------- | ---------- | ------------------- | ------------------ |
| `$0B75`     | `$1376` | `CB 13`    | Next line           | `$13CB`            |
| `$0B77`     | `$1378` | `F2 03`    | Line number         | 1010               |
| `$0B79`     | `$137A` | `AF`       | Keyword             | `POKE`             |
| `$0B7A`     | `$137B` | `EF 06 C0` | 16-bit integer      | `$C006`            |
| `$0B7D`     | `$137E` | `2C`       | Character           | `","`              |
| `$0B7E`     | `$137F` | `EC 00`    | 8-bit integer       | 0                  |
| `$0B80`     | `$1381` | `3A`       | Statement separator | `:`                |
| `$0B81`     | `$1382` | `F3 04`    | Variable reference  | INT slot 4 (`SL%`) |
| `$0B83`     | `$1384` | `C5`       | Keyword             | `=`                |
| `$0B84`     | `$1385` | `EC 00`    | 8-bit integer       | 0                  |
| `$0B86`     | `$1387` | `3A`       | Statement separator | `:`                |
| `$0B87`     | `$1388` | `81`       | Keyword             | `FOR`              |
| `$0B88`     | `$1389` | `F3 01`    | Variable reference  | INT slot 1 (`I%`)  |
| `$0B8A`     | `$138B` | `C5`       | Keyword             | `=`                |
| `$0B8B`     | `$138C` | `EC 01`    | 8-bit integer       | 1                  |
| `$0B8D`     | `$138E` | `B6`       | Keyword             | `TO`               |
| `$0B8E`     | `$138F` | `EC 07`    | 8-bit integer       | 7                  |
| `$0B90`     | `$1391` | `3A`       | Statement separator | `:`                |
| `$0B91`     | `$1392` | `F2 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$0B93`     | `$1394` | `C5`       | Keyword             | `=`                |
| `$0B94`     | `$1395` | `EF 00 C0` | 16-bit integer      | `$C000`            |
| `$0B97`     | `$1398` | `BD`       | Keyword             | `+`                |
| `$0B98`     | `$1399` | `F3 01`    | Variable reference  | INT slot 1 (`I%`)  |
| `$0B9A`     | `$139B` | `BF`       | Keyword             | `*`                |
| `$0B9B`     | `$139C` | `EF 00 01` | 16-bit integer      | `$100`             |
| `$0B9E`     | `$139F` | `3A`       | Statement separator | `:`                |
| `$0B9F`     | `$13A0` | `A5`       | Keyword             | `IF`               |
| `$0BA0`     | `$13A1` | `D6`       | Keyword             | `PEEK`             |
| `$0BA1`     | `$13A2` | `28`       | Character           | `"("`              |
| `$0BA2`     | `$13A3` | `F2 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$0BA4`     | `$13A5` | `BD`       | Keyword             | `+`                |
| `$0BA5`     | `$13A6` | `ED F0`    | 8-bit integer       | `$F0`              |
| `$0BA7`     | `$13A8` | `29`       | Character           | `")"`              |
| `$0BA8`     | `$13A9` | `C5`       | Keyword             | `=`                |
| `$0BA9`     | `$13AA` | `ED 56`    | 8-bit integer       | `$56`              |
| `$0BAB`     | `$13AC` | `C2`       | Keyword             | `AND`              |
| `$0BAC`     | `$13AD` | `D6`       | Keyword             | `PEEK`             |
| `$0BAD`     | `$13AE` | `28`       | Character           | `"("`              |
| `$0BAE`     | `$13AF` | `F2 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$0BB0`     | `$13B1` | `BD`       | Keyword             | `+`                |
| `$0BB1`     | `$13B2` | `ED F1`    | 8-bit integer       | `$F1`              |
| `$0BB3`     | `$13B4` | `29`       | Character           | `")"`              |
| `$0BB4`     | `$13B5` | `C5`       | Keyword             | `=`                |
| `$0BB5`     | `$13B6` | `ED 43`    | 8-bit integer       | `$43`              |
| `$0BB7`     | `$13B8` | `B9`       | Keyword             | `THEN`             |
| `$0BB8`     | `$13B9` | `F3 04`    | Variable reference  | INT slot 4 (`SL%`) |
| `$0BBA`     | `$13BB` | `C5`       | Keyword             | `=`                |
| `$0BBB`     | `$13BC` | `F3 01`    | Variable reference  | INT slot 1 (`I%`)  |
| `$0BBD`     | `$13BE` | `3A`       | Statement separator | `:`                |
| `$0BBE`     | `$13BF` | `F3 09`    | Variable reference  | INT slot 9 (`VC%`) |
| `$0BC0`     | `$13C1` | `C5`       | Keyword             | `=`                |
| `$0BC1`     | `$13C2` | `D6`       | Keyword             | `PEEK`             |
| `$0BC2`     | `$13C3` | `28`       | Character           | `"("`              |
| `$0BC3`     | `$13C4` | `F2 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$0BC5`     | `$13C6` | `BD`       | Keyword             | `+`                |
| `$0BC6`     | `$13C7` | `ED F2`    | 8-bit integer       | `$F2`              |
| `$0BC8`     | `$13C9` | `29`       | Character           | `")"`              |
| `$0BC9`     | `$13CA` | `00`       | Line terminator     | `$00`              |

### Line 1020

| File offset | Address | Bytes   | Field               | Value    |
| ----------- | ------- | ------- | ------------------- | -------- |
| `$0BCA`     | `$13CB` | `D3 13` | Next line           | `$13D3`  |
| `$0BCC`     | `$13CD` | `FC 03` | Line number         | 1020     |
| `$0BCE`     | `$13CF` | `82`    | Keyword             | `NEXT`   |
| `$0BCF`     | `$13D0` | `3A`    | Statement separator | `:`      |
| `$0BD0`     | `$13D1` | `A9`    | Keyword             | `RETURN` |
| `$0BD1`     | `$13D2` | `00`    | Line terminator     | `$00`    |

### Line 1100

| File offset | Address | Bytes                                                                                                                                                                                                                                                                                                                                                                  | Field                               | Value                                                                                                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------- | --------------------------------------------------------------------------------------------------------------------------- |
| `$0BD2`     | `$13D3` | `51 14`                                                                                                                                                                                                                                                                                                                                                                | Next line                           | `$1451`                                                                                                                     |
| `$0BD4`     | `$13D5` | `4C 04`                                                                                                                                                                                                                                                                                                                                                                | Line number                         | 1100                                                                                                                        |
| `$0BD6`     | `$13D7` | `00`                                                                                                                                                                                                                                                                                                                                                                   | Comment line (the runtime skips it) | `$00`                                                                                                                       |
| `$0BD7`     | `$13D8` | `AA`                                                                                                                                                                                                                                                                                                                                                                   | Keyword                             | `REM`                                                                                                                       |
| `$0BD8`     | `$13D9` | `20 54 48 45 20 43 4F 4C 4F 55 52 53 3A 20 54 48 45 20 43 41 52 44 27 53 20 43 4F 4E 53 4F 4C 45 20 28 56 45 52 53 49 4F 4E 20 34 20 4F 4E 2C 20 43 4F 20 31 29 2C 20 50 52 23 53 4C 2E 20 54 48 45 20 44 52 41 57 49 4E 47 3A 20 4D 45 4E 55 2E 46 58 27 53 20 26 20 41 4E 44 20 26 4D 2C 20 49 54 53 20 53 4C 4F 54 20 41 54 20 24 32 34 30 30 20 28 39 32 31 36 29` | Comment text                        | `" THE COLOURS: THE CARD'S CONSOLE (VERSION 4 ON, CO 1), PR#SL. THE DRAWING: MENU.FX'S & AND &M, ITS SLOT AT $2400 (9216)"` |
| `$0C4F`     | `$1450` | `00`                                                                                                                                                                                                                                                                                                                                                                   | Line terminator                     | `$00`                                                                                                                       |

### Line 1105

| File offset | Address | Bytes                                                                                                                                                                                                                                                                                                                                                                           | Field                               | Value                                                                                                                          |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------- | ------------------------------------------------------------------------------------------------------------------------------ |
| `$0C50`     | `$1451` | `D2 14`                                                                                                                                                                                                                                                                                                                                                                         | Next line                           | `$14D2`                                                                                                                        |
| `$0C52`     | `$1453` | `51 04`                                                                                                                                                                                                                                                                                                                                                                         | Line number                         | 1105                                                                                                                           |
| `$0C54`     | `$1455` | `00`                                                                                                                                                                                                                                                                                                                                                                            | Comment line (the runtime skips it) | `$00`                                                                                                                          |
| `$0C55`     | `$1456` | `AA`                                                                                                                                                                                                                                                                                                                                                                            | Keyword                             | `REM`                                                                                                                          |
| `$0C56`     | `$1457` | `20 54 48 45 20 43 55 52 53 4F 52 20 41 20 53 54 45 41 44 59 20 4D 4F 55 53 45 54 45 58 54 20 4F 50 45 4E 20 41 50 50 4C 45 2C 20 53 45 54 20 42 59 20 4D 45 4E 55 2E 46 58 27 53 20 26 4D 3B 20 43 52 24 20 54 48 45 20 2F 2F 45 27 53 20 42 41 43 4B 20 28 43 54 52 4C 2D 43 2C 20 46 4C 41 47 53 20 30 2C 20 54 48 45 20 43 48 45 43 4B 45 52 42 4F 41 52 44 20 24 46 46 29` | Comment text                        | `" THE CURSOR A STEADY MOUSETEXT OPEN APPLE, SET BY MENU.FX'S &M; CR$ THE //E'S BACK (CTRL-C, FLAGS 0, THE CHECKERBOARD $FF)"` |
| `$0CD0`     | `$14D1` | `00`                                                                                                                                                                                                                                                                                                                                                                            | Line terminator                     | `$00`                                                                                                                          |

### Line 1110

| File offset | Address | Bytes   | Field               | Value              |
| ----------- | ------- | ------- | ------------------- | ------------------ |
| `$0CD1`     | `$14D2` | `EB 14` | Next line           | `$14EB`            |
| `$0CD3`     | `$14D4` | `56 04` | Line number         | 1110               |
| `$0CD5`     | `$14D6` | `F3 08` | Variable reference  | INT slot 8 (`CO%`) |
| `$0CD7`     | `$14D8` | `C5`    | Keyword             | `=`                |
| `$0CD8`     | `$14D9` | `F3 04` | Variable reference  | INT slot 4 (`SL%`) |
| `$0CDA`     | `$14DB` | `C4`    | Keyword             | `>`                |
| `$0CDB`     | `$14DC` | `EC 00` | 8-bit integer       | 0                  |
| `$0CDD`     | `$14DE` | `C2`    | Keyword             | `AND`              |
| `$0CDE`     | `$14DF` | `F3 09` | Variable reference  | INT slot 9 (`VC%`) |
| `$0CE0`     | `$14E1` | `C4`    | Keyword             | `>`                |
| `$0CE1`     | `$14E2` | `EC 03` | 8-bit integer       | 3                  |
| `$0CE3`     | `$14E4` | `3A`    | Statement separator | `:`                |
| `$0CE4`     | `$14E5` | `F4 04` | Variable reference  | STR slot 4 (`CR$`) |
| `$0CE6`     | `$14E7` | `C5`    | Keyword             | `=`                |
| `$0CE7`     | `$14E8` | `F1 00` | String literal      | 0 bytes, `""`      |
| `$0CE9`     | `$14EA` | `00`    | Line terminator     | `$00`              |

### Line 1115

| File offset | Address | Bytes                                          | Field               | Value                       |
| ----------- | ------- | ---------------------------------------------- | ------------------- | --------------------------- |
| `$0CEA`     | `$14EB` | `33 15`                                        | Next line           | `$1533`                     |
| `$0CEC`     | `$14ED` | `5B 04`                                        | Line number         | 1115                        |
| `$0CEE`     | `$14EF` | `B0`                                           | Keyword             | `PRINT`                     |
| `$0CEF`     | `$14F0` | `F4 00`                                        | Variable reference  | STR slot 0 (`D$`)           |
| `$0CF1`     | `$14F2` | `F1 0D 42 4C 4F 41 44 20 4D 45 4E 55 2E 46 58` | String literal      | 13 bytes, `"BLOAD MENU.FX"` |
| `$0D00`     | `$1501` | `3A`                                           | Statement separator | `:`                         |
| `$0D01`     | `$1502` | `AF`                                           | Keyword             | `POKE`                      |
| `$0D02`     | `$1503` | `EF 00 24`                                     | 16-bit integer      | `$2400`                     |
| `$0D05`     | `$1506` | `2C`                                           | Character           | `","`                       |
| `$0D06`     | `$1507` | `28`                                           | Character           | `"("`                       |
| `$0D07`     | `$1508` | `ED C0`                                        | 8-bit integer       | `$C0`                       |
| `$0D09`     | `$150A` | `BD`                                           | Keyword             | `+`                         |
| `$0D0A`     | `$150B` | `F3 04`                                        | Variable reference  | INT slot 4 (`SL%`)          |
| `$0D0C`     | `$150D` | `29`                                           | Character           | `")"`                       |
| `$0D0D`     | `$150E` | `BF`                                           | Keyword             | `*`                         |
| `$0D0E`     | `$150F` | `F3 08`                                        | Variable reference  | INT slot 8 (`CO%`)          |
| `$0D10`     | `$1511` | `3A`                                           | Statement separator | `:`                         |
| `$0D11`     | `$1512` | `AF`                                           | Keyword             | `POKE`                      |
| `$0D12`     | `$1513` | `EF F5 03`                                     | 16-bit integer      | `$3F5`                      |
| `$0D15`     | `$1516` | `2C`                                           | Character           | `","`                       |
| `$0D16`     | `$1517` | `ED 4C`                                        | 8-bit integer       | `$4C`                       |
| `$0D18`     | `$1519` | `3A`                                           | Statement separator | `:`                         |
| `$0D19`     | `$151A` | `AF`                                           | Keyword             | `POKE`                      |
| `$0D1A`     | `$151B` | `EF F6 03`                                     | 16-bit integer      | `$3F6`                      |
| `$0D1D`     | `$151E` | `2C`                                           | Character           | `","`                       |
| `$0D1E`     | `$151F` | `ED 01`                                        | 8-bit integer       | `$1`                        |
| `$0D20`     | `$1521` | `3A`                                           | Statement separator | `:`                         |
| `$0D21`     | `$1522` | `AF`                                           | Keyword             | `POKE`                      |
| `$0D22`     | `$1523` | `EF F7 03`                                     | 16-bit integer      | `$3F7`                      |
| `$0D25`     | `$1526` | `2C`                                           | Character           | `","`                       |
| `$0D26`     | `$1527` | `ED 24`                                        | 8-bit integer       | `$24`                       |
| `$0D28`     | `$1529` | `3A`                                           | Statement separator | `:`                         |
| `$0D29`     | `$152A` | `A5`                                           | Keyword             | `IF`                        |
| `$0D2A`     | `$152B` | `F3 08`                                        | Variable reference  | INT slot 8 (`CO%`)          |
| `$0D2C`     | `$152D` | `C5`                                           | Keyword             | `=`                         |
| `$0D2D`     | `$152E` | `EC 00`                                        | 8-bit integer       | 0                           |
| `$0D2F`     | `$1530` | `B9`                                           | Keyword             | `THEN`                      |
| `$0D30`     | `$1531` | `A9`                                           | Keyword             | `RETURN`                    |
| `$0D31`     | `$1532` | `00`                                           | Line terminator     | `$00`                       |

### Line 1120

| File offset | Address | Bytes            | Field               | Value              |
| ----------- | ------- | ---------------- | ------------------- | ------------------ |
| `$0D32`     | `$1533` | `57 15`          | Next line           | `$1557`            |
| `$0D34`     | `$1535` | `60 04`          | Line number         | 1120               |
| `$0D36`     | `$1537` | `B0`             | Keyword             | `PRINT`            |
| `$0D37`     | `$1538` | `F4 00`          | Variable reference  | STR slot 0 (`D$`)  |
| `$0D39`     | `$153A` | `F1 03 50 52 23` | String literal      | 3 bytes, `"PR#"`   |
| `$0D3E`     | `$153F` | `F3 04`          | Variable reference  | INT slot 4 (`SL%`) |
| `$0D40`     | `$1541` | `3A`             | Statement separator | `:`                |
| `$0D41`     | `$1542` | `F4 04`          | Variable reference  | STR slot 4 (`CR$`) |
| `$0D43`     | `$1544` | `C5`             | Keyword             | `=`                |
| `$0D44`     | `$1545` | `DB`             | Keyword             | `CHR$`             |
| `$0D45`     | `$1546` | `28`             | Character           | `"("`              |
| `$0D46`     | `$1547` | `EC 03`          | 8-bit integer       | 3                  |
| `$0D48`     | `$1549` | `29`             | Character           | `")"`              |
| `$0D49`     | `$154A` | `BD`             | Keyword             | `+`                |
| `$0D4A`     | `$154B` | `F1 01 30`       | String literal      | 1 bytes, `"0"`     |
| `$0D4D`     | `$154E` | `BD`             | Keyword             | `+`                |
| `$0D4E`     | `$154F` | `DB`             | Keyword             | `CHR$`             |
| `$0D4F`     | `$1550` | `28`             | Character           | `"("`              |
| `$0D50`     | `$1551` | `EC 7F`          | 8-bit integer       | 127                |
| `$0D52`     | `$1553` | `29`             | Character           | `")"`              |
| `$0D53`     | `$1554` | `3A`             | Statement separator | `:`                |
| `$0D54`     | `$1555` | `A9`             | Keyword             | `RETURN`           |
| `$0D55`     | `$1556` | `00`             | Line terminator     | `$00`              |

### Line 2000

| File offset | Address | Bytes                                                                                                                                                                                                                                                                     | Field                               | Value                                                                                        |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------- | -------------------------------------------------------------------------------------------- |
| `$0D56`     | `$1557` | `B6 15`                                                                                                                                                                                                                                                                   | Next line                           | `$15B6`                                                                                      |
| `$0D58`     | `$1559` | `D0 07`                                                                                                                                                                                                                                                                   | Line number                         | 2000                                                                                         |
| `$0D5A`     | `$155B` | `00`                                                                                                                                                                                                                                                                      | Comment line (the runtime skips it) | `$00`                                                                                        |
| `$0D5B`     | `$155C` | `AA`                                                                                                                                                                                                                                                                      | Keyword                             | `REM`                                                                                        |
| `$0D5C`     | `$155D` | `20 45 41 43 48 20 44 45 4D 4F 3A 20 49 54 53 20 46 49 4C 45 2C 20 49 54 53 20 4B 49 4E 44 20 28 53 45 45 20 35 30 30 29 2C 20 49 54 53 20 54 49 54 4C 45 2C 20 34 20 4C 49 4E 45 53 20 4F 46 20 44 45 53 43 52 49 50 54 49 4F 4E 20 28 33 38 20 43 4F 4C 55 4D 4E 53 29` | Comment text                        | `" EACH DEMO: ITS FILE, ITS KIND (SEE 500), ITS TITLE, 4 LINES OF DESCRIPTION (38 COLUMNS)"` |
| `$0DB4`     | `$15B5` | `00`                                                                                                                                                                                                                                                                      | Line terminator                     | `$00`                                                                                        |

### Line 2001

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$0DB5`     | `$15B6` | `00 16`                                                                                                                | Next line       | `$1600`                                   |
| `$0DB7`     | `$15B8` | `D1 07`                                                                                                                | Line number     | 2001                                      |
| `$0DB9`     | `$15BA` | `83 FF 15`                                                                                                             | DATA            | Ends at `$15FF`                           |
| `$0DBC`     | `$15BD` | `F5 05 49 4E 54 52 4F`                                                                                                 | DATA item       | `"INTRO"`                                 |
| `$0DC3`     | `$15C4` | `EB 01`                                                                                                                | DATA item       | 1                                         |
| `$0DC5`     | `$15C6` | `F5 0F 44 65 6D 6F 73 63 65 6E 65 20 69 6E 74 72 6F`                                                                   | DATA item       | `"Demoscene intro"`                       |
| `$0DD6`     | `$15D7` | `F5 25 41 20 6C 6F 67 6F 2C 20 72 61 69 6E 62 6F 77 73 20 61 6E 64 20 6C 65 74 74 65 72 73 20 63 6F 6C 6F 75 72 65 64` | DATA item       | `"A logo, rainbows and letters coloured"` |
| `$0DFD`     | `$15FE` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$0DFE`     | `$15FF` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2002

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$0DFF`     | `$1600` | `61 16`                                                                                                                   | Next line       | `$1661`                                    |
| `$0E01`     | `$1602` | `D2 07`                                                                                                                   | Line number     | 2002                                       |
| `$0E03`     | `$1604` | `83 60 16`                                                                                                                | DATA            | Ends at `$1660`                            |
| `$0E06`     | `$1607` | `F5 26 62 79 20 70 61 6C 65 74 74 65 20 63 79 63 6C 69 6E 67 2C 20 61 20 73 69 6E 65 20 73 63 72 6F 6C 6C 65 72 20 6F 66` | DATA item       | `"by palette cycling, a sine scroller of"` |
| `$0E2E`     | `$162F` | `F5 23 73 70 72 69 74 65 73 2C 20 73 74 61 72 73 2C 20 61 20 4D 4F 44 20 61 6E 64 20 69 74 73 20 62 61 72 73 2E`          | DATA item       | `"sprites, stars, a MOD and its bars."`    |
| `$0E53`     | `$1654` | `F5 09 45 73 63 20 71 75 69 74 73`                                                                                        | DATA item       | `"Esc quits"`                              |
| `$0E5E`     | `$165F` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$0E5F`     | `$1660` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2003

| File offset | Address | Bytes                                                                                                               | Field           | Value                                    |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------- | --------------- | ---------------------------------------- |
| `$0E60`     | `$1661` | `AC 16`                                                                                                             | Next line       | `$16AC`                                  |
| `$0E62`     | `$1663` | `D3 07`                                                                                                             | Line number     | 2003                                     |
| `$0E64`     | `$1665` | `83 AB 16`                                                                                                          | DATA            | Ends at `$16AB`                          |
| `$0E67`     | `$1668` | `F5 07 43 59 43 4C 49 4E 47`                                                                                        | DATA item       | `"CYCLING"`                              |
| `$0E70`     | `$1671` | `EB 00`                                                                                                             | DATA item       | 0                                        |
| `$0E72`     | `$1673` | `F5 0F 50 61 6C 65 74 74 65 20 63 79 63 6C 69 6E 67`                                                                | DATA item       | `"Palette cycling"`                      |
| `$0E83`     | `$1684` | `F5 24 41 20 77 61 74 65 72 66 61 6C 6C 2C 20 61 20 6C 61 6B 65 2C 20 6C 61 76 61 20 61 6E 64 20 73 74 61 72 73 3A` | DATA item       | `"A waterfall, a lake, lava and stars:"` |
| `$0EA9`     | `$16AA` | `00`                                                                                                                | DATA terminator | `$00`                                    |
| `$0EAA`     | `$16AB` | `00`                                                                                                                | Line terminator | `$00`                                    |

### Line 2004

| File offset | Address | Bytes                                                                                                                        | Field           | Value                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------- |
| `$0EAB`     | `$16AC` | `13 17`                                                                                                                      | Next line       | `$1713`                                     |
| `$0EAD`     | `$16AE` | `D4 07`                                                                                                                      | Line number     | 2004                                        |
| `$0EAF`     | `$16B0` | `83 12 17`                                                                                                                   | DATA            | Ends at `$1712`                             |
| `$0EB2`     | `$16B3` | `F5 27 6F 6E 6C 79 20 74 68 65 20 70 61 6C 65 74 74 65 20 6D 6F 76 65 73 2C 20 34 20 72 61 6E 67 65 73 20 63 79 63 6C 65 64` | DATA item       | `"only the palette moves, 4 ranges cycled"` |
| `$0EDB`     | `$16DC` | `F5 26 62 79 20 74 68 65 20 63 61 72 64 3B 20 74 68 65 20 36 35 30 32 20 77 61 69 74 73 20 66 6F 72 20 61 20 6B 65 79 2E`    | DATA item       | `"by the card; the 6502 waits for a key."`  |
| `$0F03`     | `$1704` | `F5 0B 41 20 6B 65 79 20 71 75 69 74 73`                                                                                     | DATA item       | `"A key quits"`                             |
| `$0F10`     | `$1711` | `00`                                                                                                                         | DATA terminator | `$00`                                       |
| `$0F11`     | `$1712` | `00`                                                                                                                         | Line terminator | `$00`                                       |

### Line 2005

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$0F12`     | `$1713` | `5E 17`                                                                                                                   | Next line       | `$175E`                                    |
| `$0F14`     | `$1715` | `D5 07`                                                                                                                   | Line number     | 2005                                       |
| `$0F16`     | `$1717` | `83 5D 17`                                                                                                                | DATA            | Ends at `$175D`                            |
| `$0F19`     | `$171A` | `F5 04 4B 45 59 53`                                                                                                       | DATA item       | `"KEYS"`                                   |
| `$0F1F`     | `$1720` | `EB 01`                                                                                                                   | DATA item       | 1                                          |
| `$0F21`     | `$1722` | `F5 10 53 61 6D 70 6C 65 64 20 6B 65 79 62 6F 61 72 64`                                                                   | DATA item       | `"Sampled keyboard"`                       |
| `$0F33`     | `$1734` | `F5 26 41 20 73 6F 6E 67 27 73 20 73 61 6D 70 6C 65 73 20 70 6C 61 79 65 64 20 62 79 20 74 68 65 20 6B 65 79 73 20 6F 72` | DATA item       | `"A song's samples played by the keys or"` |
| `$0F5B`     | `$175C` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$0F5C`     | `$175D` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2006

| File offset | Address | Bytes                                                                                                                        | Field           | Value                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------- |
| `$0F5D`     | `$175E` | `D7 17`                                                                                                                      | Next line       | `$17D7`                                     |
| `$0F5F`     | `$1760` | `D6 07`                                                                                                                      | Line number     | 2006                                        |
| `$0F61`     | `$1762` | `83 D6 17`                                                                                                                   | DATA            | Ends at `$17D6`                             |
| `$0F64`     | `$1765` | `F5 26 74 68 65 20 6D 6F 75 73 65 3A 20 38 20 76 6F 69 63 65 73 2C 20 67 6C 6F 77 69 6E 67 20 6B 65 79 73 2C 20 74 68 65`    | DATA item       | `"the mouse: 8 voices, glowing keys, the"`  |
| `$0F8C`     | `$178D` | `F5 27 70 69 74 63 68 20 62 65 6E 74 20 62 79 20 3C 2D 20 2D 3E 2C 20 70 61 6E 6E 65 64 20 62 79 20 74 68 65 20 6B 65 79 2E` | DATA item       | `"pitch bent by <- ->, panned by the key."` |
| `$0FB5`     | `$17B6` | `F5 1D 54 61 62 3A 20 61 6E 6F 74 68 65 72 20 73 6F 75 6E 64 20 20 45 73 63 20 71 75 69 74 73`                               | DATA item       | `"Tab: another sound  Esc quits"`           |
| `$0FD4`     | `$17D5` | `00`                                                                                                                         | DATA terminator | `$00`                                       |
| `$0FD5`     | `$17D6` | `00`                                                                                                                         | Line terminator | `$00`                                       |

### Line 2007

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$0FD6`     | `$17D7` | `24 18`                                                                                                                | Next line       | `$1824`                                   |
| `$0FD8`     | `$17D9` | `D7 07`                                                                                                                | Line number     | 2007                                      |
| `$0FDA`     | `$17DB` | `83 23 18`                                                                                                             | DATA            | Ends at `$1823`                           |
| `$0FDD`     | `$17DE` | `F5 08 42 52 45 41 4B 4F 55 54`                                                                                        | DATA item       | `"BREAKOUT"`                              |
| `$0FE7`     | `$17E8` | `EB 00`                                                                                                                | DATA item       | 0                                         |
| `$0FE9`     | `$17EA` | `F5 0F 53 74 65 72 65 6F 20 62 72 65 61 6B 6F 75 74`                                                                   | DATA item       | `"Stereo breakout"`                       |
| `$0FFA`     | `$17FB` | `F5 25 42 72 69 63 6B 73 20 74 65 78 74 75 72 65 64 20 62 79 20 50 41 54 38 3B 20 74 68 65 20 68 69 74 73 20 61 72 65` | DATA item       | `"Bricks textured by PAT8; the hits are"` |
| `$1021`     | `$1822` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$1022`     | `$1823` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2008

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$1023`     | `$1824` | `A3 18`                                                                                                                   | Next line       | `$18A3`                                    |
| `$1025`     | `$1826` | `D8 07`                                                                                                                   | Line number     | 2008                                       |
| `$1027`     | `$1828` | `83 A2 18`                                                                                                                | DATA            | Ends at `$18A2`                            |
| `$102A`     | `$182B` | `F5 26 74 68 65 20 63 61 72 64 27 73 20 63 6F 6C 6C 69 73 69 6F 6E 20 6D 61 73 6B 73 2C 20 65 61 63 68 20 73 6F 75 6E 64` | DATA item       | `"the card's collision masks, each sound"` |
| `$1052`     | `$1853` | `F5 26 70 61 6E 6E 65 64 20 74 6F 20 74 68 65 20 62 61 6C 6C 2C 20 70 69 74 63 68 65 64 20 62 79 20 74 68 65 20 72 6F 77` | DATA item       | `"panned to the ball, pitched by the row"` |
| `$107A`     | `$187B` | `F5 24 3C 2D 20 2D 3E 2F 6D 6F 75 73 65 20 20 53 70 61 63 65 20 73 65 72 76 65 73 20 20 45 73 63 20 71 75 69 74 73`       | DATA item       | `"<- ->/mouse  Space serves  Esc quits"`   |
| `$10A0`     | `$18A1` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$10A1`     | `$18A2` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2010

| File offset | Address | Bytes                                                                                                                        | Field           | Value                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------- |
| `$10A2`     | `$18A3` | `F1 18`                                                                                                                      | Next line       | `$18F1`                                     |
| `$10A4`     | `$18A5` | `DA 07`                                                                                                                      | Line number     | 2010                                        |
| `$10A6`     | `$18A7` | `83 F0 18`                                                                                                                   | DATA            | Ends at `$18F0`                             |
| `$10A9`     | `$18AA` | `F5 08 49 4E 56 41 44 45 52 53`                                                                                              | DATA item       | `"INVADERS"`                                |
| `$10B3`     | `$18B4` | `EB 00`                                                                                                                      | DATA item       | 0                                           |
| `$10B5`     | `$18B6` | `F5 0E 53 70 61 63 65 20 69 6E 76 61 64 65 72 73`                                                                            | DATA item       | `"Space invaders"`                          |
| `$10C5`     | `$18C6` | `F5 27 41 20 66 6F 72 6D 61 74 69 6F 6E 20 6F 66 20 32 34 20 61 6C 69 65 6E 73 20 6D 61 72 63 68 69 6E 67 20 64 6F 77 6E 2C` | DATA item       | `"A formation of 24 aliens marching down,"` |
| `$10EE`     | `$18EF` | `00`                                                                                                                         | DATA terminator | `$00`                                       |
| `$10EF`     | `$18F0` | `00`                                                                                                                         | Line terminator | `$00`                                       |

### Line 2015

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$10F0`     | `$18F1` | `5F 19`                                                                                                                   | Next line       | `$195F`                                    |
| `$10F2`     | `$18F3` | `DF 07`                                                                                                                   | Line number     | 2015                                       |
| `$10F4`     | `$18F5` | `83 5E 19`                                                                                                                | DATA            | Ends at `$195E`                            |
| `$10F7`     | `$18F8` | `F5 26 61 6C 6C 20 68 61 72 64 77 61 72 65 20 73 70 72 69 74 65 73 3B 20 74 68 65 20 68 69 74 73 20 61 72 65 20 74 68 65` | DATA item       | `"all hardware sprites; the hits are the"` |
| `$111F`     | `$1920` | `F5 17 63 61 72 64 27 73 20 63 6F 6C 6C 69 73 69 6F 6E 20 6D 61 73 6B 73 2E`                                              | DATA item       | `"card's collision masks."`                |
| `$1138`     | `$1939` | `F5 22 3C 2D 20 2D 3E 20 6D 6F 76 65 20 20 53 70 61 63 65 20 66 69 72 65 73 20 20 45 73 63 20 71 75 69 74 73`             | DATA item       | `"<- -> move  Space fires  Esc quits"`     |
| `$115C`     | `$195D` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$115D`     | `$195E` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2016

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$115E`     | `$195F` | `A0 19`                                                                                                                   | Next line       | `$19A0`                                    |
| `$1160`     | `$1961` | `E0 07`                                                                                                                   | Line number     | 2016                                       |
| `$1162`     | `$1963` | `83 9F 19`                                                                                                                | DATA            | Ends at `$199F`                            |
| `$1165`     | `$1966` | `F5 05 50 41 49 4E 54`                                                                                                    | DATA item       | `"PAINT"`                                  |
| `$116C`     | `$196D` | `EB 00`                                                                                                                   | DATA item       | 0                                          |
| `$116E`     | `$196F` | `F5 05 50 61 69 6E 74`                                                                                                    | DATA item       | `"Paint"`                                  |
| `$1175`     | `$1976` | `F5 26 41 20 70 61 69 6E 74 20 70 72 6F 67 72 61 6D 20 77 69 74 68 20 74 68 65 20 6D 6F 75 73 65 3A 20 50 41 54 38 27 73` | DATA item       | `"A paint program with the mouse: PAT8's"` |
| `$119D`     | `$199E` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$119E`     | `$199F` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2017

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$119F`     | `$19A0` | `0D 1A`                                                                                                                | Next line       | `$1A0D`                                   |
| `$11A1`     | `$19A2` | `E1 07`                                                                                                                | Line number     | 2017                                      |
| `$11A3`     | `$19A4` | `83 0C 1A`                                                                                                             | DATA            | Ends at `$1A0C`                           |
| `$11A6`     | `$19A7` | `F5 25 66 69 6C 6C 20 70 61 74 74 65 72 6E 73 2C 20 43 4F 50 59 20 58 4F 52 20 72 75 62 62 65 72 20 62 61 6E 64 73 2C` | DATA item       | `"fill patterns, COPY XOR rubber bands,"` |
| `$11CD`     | `$19CE` | `F5 23 46 49 4C 4C 65 64 20 73 74 72 6F 6B 65 73 2E 20 31 2D 34 20 74 6F 6F 6C 73 20 20 43 20 63 6C 65 61 72 73`       | DATA item       | `"FILLed strokes. 1-4 tools  C clears"`   |
| `$11F2`     | `$19F3` | `F5 16 42 20 70 61 70 65 72 3D 70 65 6E 20 20 45 73 63 20 71 75 69 74 73`                                              | DATA item       | `"B paper=pen  Esc quits"`                |
| `$120A`     | `$1A0B` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$120B`     | `$1A0C` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2020

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$120C`     | `$1A0D` | `58 1A`                                                                                                                   | Next line       | `$1A58`                                    |
| `$120E`     | `$1A0F` | `E4 07`                                                                                                                   | Line number     | 2020                                       |
| `$1210`     | `$1A11` | `83 57 1A`                                                                                                                | DATA            | Ends at `$1A57`                            |
| `$1213`     | `$1A14` | `F5 0A 50 4C 41 54 46 4F 52 4D 45 52`                                                                                     | DATA item       | `"PLATFORMER"`                             |
| `$121F`     | `$1A20` | `EB 00`                                                                                                                   | DATA item       | 0                                          |
| `$1221`     | `$1A22` | `F5 0A 50 6C 61 74 66 6F 72 6D 65 72`                                                                                     | DATA item       | `"Platformer"`                             |
| `$122D`     | `$1A2E` | `F5 26 41 20 6C 65 76 65 6C 20 38 20 73 63 72 65 65 6E 73 20 77 69 64 65 20 73 63 72 6F 6C 6C 65 64 20 62 79 20 74 68 65` | DATA item       | `"A level 8 screens wide scrolled by the"` |
| `$1255`     | `$1A56` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$1256`     | `$1A57` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2025

| File offset | Address | Bytes                                                                                                                        | Field           | Value                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------- |
| `$1257`     | `$1A58` | `C0 1A`                                                                                                                      | Next line       | `$1AC0`                                     |
| `$1259`     | `$1A5A` | `E9 07`                                                                                                                      | Line number     | 2025                                        |
| `$125B`     | `$1A5C` | `83 BF 1A`                                                                                                                   | DATA            | Ends at `$1ABF`                             |
| `$125E`     | `$1A5F` | `F5 27 63 61 72 64 20 28 44 49 53 50 4C 41 59 29 3A 20 61 20 68 65 72 6F 2C 20 62 6C 6F 62 73 20 74 6F 20 73 74 6F 6D 70 2C` | DATA item       | `"card (DISPLAY): a hero, blobs to stomp,"` |
| `$1287`     | `$1A88` | `F5 11 3F 20 62 6C 6F 63 6B 73 20 74 6F 20 62 75 6D 70 2E`                                                                   | DATA item       | `"? blocks to bump."`                       |
| `$129A`     | `$1A9B` | `F5 21 3C 2D 20 2D 3E 20 72 75 6E 20 20 53 70 61 63 65 20 6A 75 6D 70 73 20 20 45 73 63 20 71 75 69 74 73`                   | DATA item       | `"<- -> run  Space jumps  Esc quits"`       |
| `$12BD`     | `$1ABE` | `00`                                                                                                                         | DATA terminator | `$00`                                       |
| `$12BE`     | `$1ABF` | `00`                                                                                                                         | Line terminator | `$00`                                       |

### Line 2030

| File offset | Address | Bytes                                                                                                                        | Field           | Value                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------- |
| `$12BF`     | `$1AC0` | `0A 1B`                                                                                                                      | Next line       | `$1B0A`                                     |
| `$12C1`     | `$1AC2` | `EE 07`                                                                                                                      | Line number     | 2030                                        |
| `$12C3`     | `$1AC4` | `83 09 1B`                                                                                                                   | DATA            | Ends at `$1B09`                             |
| `$12C6`     | `$1AC7` | `F5 04 57 41 4C 4B`                                                                                                          | DATA item       | `"WALK"`                                    |
| `$12CC`     | `$1ACD` | `EB 00`                                                                                                                      | DATA item       | 0                                           |
| `$12CE`     | `$1ACF` | `F5 0E 57 61 6C 6B 69 6E 67 20 73 70 72 69 74 65`                                                                            | DATA item       | `"Walking sprite"`                          |
| `$12DE`     | `$1ADF` | `F5 27 41 20 63 68 61 72 61 63 74 65 72 20 77 61 6C 6B 69 6E 67 3A 20 61 20 73 70 72 69 74 65 20 61 6E 69 6D 61 74 65 64 2C` | DATA item       | `"A character walking: a sprite animated,"` |
| `$1307`     | `$1B08` | `00`                                                                                                                         | DATA terminator | `$00`                                       |
| `$1308`     | `$1B09` | `00`                                                                                                                         | Line terminator | `$00`                                       |

### Line 2035

| File offset | Address | Bytes                                                                                                         | Field           | Value                                  |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------- | --------------- | -------------------------------------- |
| `$1309`     | `$1B0A` | `6E 1B`                                                                                                       | Next line       | `$1B6E`                                |
| `$130B`     | `$1B0C` | `F3 07`                                                                                                       | Line number     | 2035                                   |
| `$130D`     | `$1B0E` | `83 6D 1B`                                                                                                    | DATA            | Ends at `$1B6D`                        |
| `$1310`     | `$1B11` | `F5 22 66 6C 69 70 70 65 64 2C 20 64 72 61 77 6E 20 62 65 68 69 6E 64 20 61 20 74 72 65 65 20 61 6E 64 20 61` | DATA item       | `"flipped, drawn behind a tree and a"` |
| `$1334`     | `$1B35` | `F5 13 72 6F 63 6B 20 6F 66 20 74 68 65 20 62 69 74 6D 61 70 2E`                                              | DATA item       | `"rock of the bitmap."`                |
| `$1349`     | `$1B4A` | `F5 20 48 6F 6C 64 20 3C 2D 20 6F 72 20 2D 3E 20 74 6F 20 77 61 6C 6B 20 20 45 73 63 20 71 75 69 74 73`       | DATA item       | `"Hold <- or -> to walk  Esc quits"`   |
| `$136B`     | `$1B6C` | `00`                                                                                                          | DATA terminator | `$00`                                  |
| `$136C`     | `$1B6D` | `00`                                                                                                          | Line terminator | `$00`                                  |

### Line 2040

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$136D`     | `$1B6E` | `BD 1B`                                                                                                          | Next line       | `$1BBD`                                 |
| `$136F`     | `$1B70` | `F8 07`                                                                                                          | Line number     | 2040                                    |
| `$1371`     | `$1B72` | `83 BC 1B`                                                                                                       | DATA            | Ends at `$1BBC`                         |
| `$1374`     | `$1B75` | `F5 0A 43 4F 4C 4C 49 53 49 4F 4E 53`                                                                            | DATA item       | `"COLLISIONS"`                          |
| `$1380`     | `$1B81` | `EB 00`                                                                                                          | DATA item       | 0                                       |
| `$1382`     | `$1B83` | `F5 11 53 70 72 69 74 65 20 63 6F 6C 6C 69 73 69 6F 6E 73`                                                       | DATA item       | `"Sprite collisions"`                   |
| `$1395`     | `$1B96` | `F5 23 38 20 62 61 6C 6C 73 20 62 6F 75 6E 63 69 6E 67 20 61 63 72 6F 73 73 20 62 6C 6F 63 6B 73 3A 20 74 68 65` | DATA item       | `"8 balls bouncing across blocks: the"` |
| `$13BA`     | `$1BBB` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$13BB`     | `$1BBC` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2045

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$13BC`     | `$1BBD` | `1B 1C`                                                                                                                   | Next line       | `$1C1B`                                    |
| `$13BE`     | `$1BBF` | `FD 07`                                                                                                                   | Line number     | 2045                                       |
| `$13C0`     | `$1BC1` | `83 1A 1C`                                                                                                                | DATA            | Ends at `$1C1A`                            |
| `$13C3`     | `$1BC4` | `F5 26 70 61 6E 65 6C 20 6C 69 67 68 74 73 20 74 68 65 20 63 6F 6C 6C 69 73 69 6F 6E 20 62 69 74 73 2C 20 77 68 69 74 65` | DATA item       | `"panel lights the collision bits, white"` |
| `$13EB`     | `$1BEC` | `F5 1B 61 20 62 61 6C 6C 20 68 69 74 2C 20 72 65 64 20 74 68 65 20 62 69 74 6D 61 70 2E`                                  | DATA item       | `"a ball hit, red the bitmap."`            |
| `$1408`     | `$1C09` | `F5 0E 41 20 6B 65 79 20 73 74 6F 70 73 20 69 74`                                                                         | DATA item       | `"A key stops it"`                         |
| `$1418`     | `$1C19` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$1419`     | `$1C1A` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2050

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$141A`     | `$1C1B` | `61 1C`                                                                                                          | Next line       | `$1C61`                                 |
| `$141C`     | `$1C1D` | `02 08`                                                                                                          | Line number     | 2050                                    |
| `$141E`     | `$1C1F` | `83 60 1C`                                                                                                       | DATA            | Ends at `$1C60`                         |
| `$1421`     | `$1C22` | `F5 06 45 58 50 41 4E 44`                                                                                        | DATA item       | `"EXPAND"`                              |
| `$1429`     | `$1C2A` | `EB 00`                                                                                                          | DATA item       | 0                                       |
| `$142B`     | `$1C2C` | `F5 0C 31 62 70 70 20 74 6F 20 38 62 70 70`                                                                      | DATA item       | `"1bpp to 8bpp"`                        |
| `$1439`     | `$1C3A` | `F5 23 45 58 50 41 4E 44 3A 20 61 20 31 62 70 70 20 66 72 61 6D 65 20 66 72 6F 6D 20 74 68 65 20 2F 2F 65 27 73` | DATA item       | `"EXPAND: a 1bpp frame from the //e's"` |
| `$145E`     | `$1C5F` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$145F`     | `$1C60` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2055

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$1460`     | `$1C61` | `C3 1C`                                                                                                                | Next line       | `$1CC3`                                   |
| `$1462`     | `$1C63` | `07 08`                                                                                                                | Line number     | 2055                                      |
| `$1464`     | `$1C65` | `83 C2 1C`                                                                                                             | DATA            | Ends at `$1CC2`                           |
| `$1467`     | `$1C68` | `F5 25 6D 65 6D 6F 72 79 20 74 6F 20 38 62 70 70 20 69 6E 20 56 52 41 4D 2C 20 61 20 74 65 78 74 20 69 6E 20 74 68 65` | DATA item       | `"memory to 8bpp in VRAM, a text in the"` |
| `$148E`     | `$1C8F` | `F5 1E 63 61 72 64 27 73 20 52 4F 4D 20 66 6F 6E 74 2C 20 69 6E 20 33 32 30 78 32 30 30 78 38 2E`                      | DATA item       | `"card's ROM font, in 320x200x8."`        |
| `$14AE`     | `$1CAF` | `F5 10 41 20 6B 65 79 20 63 6F 6D 65 73 20 62 61 63 6B`                                                                | DATA item       | `"A key comes back"`                      |
| `$14C0`     | `$1CC1` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$14C1`     | `$1CC2` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2080

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$14C2`     | `$1CC3` | `06 1D`                                                                                                          | Next line       | `$1D06`                                 |
| `$14C4`     | `$1CC5` | `20 08`                                                                                                          | Line number     | 2080                                    |
| `$14C6`     | `$1CC7` | `83 05 1D`                                                                                                       | DATA            | Ends at `$1D05`                         |
| `$14C9`     | `$1CCA` | `F5 05 46 4F 4E 54 53`                                                                                           | DATA item       | `"FONTS"`                               |
| `$14D0`     | `$1CD1` | `EB 00`                                                                                                          | DATA item       | 0                                       |
| `$14D2`     | `$1CD3` | `F5 0A 46 6F 75 72 20 66 6F 6E 74 73`                                                                            | DATA item       | `"Four fonts"`                          |
| `$14DE`     | `$1CDF` | `F5 23 46 6F 75 72 20 66 6F 6E 74 73 20 73 77 69 74 63 68 65 64 20 62 79 20 61 20 6B 65 79 3A 20 30 20 74 68 65` | DATA item       | `"Four fonts switched by a key: 0 the"` |
| `$1503`     | `$1D04` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$1504`     | `$1D05` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2085

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$1505`     | `$1D06` | `69 1D`                                                                                                          | Next line       | `$1D69`                                 |
| `$1507`     | `$1D08` | `25 08`                                                                                                          | Line number     | 2085                                    |
| `$1509`     | `$1D0A` | `83 68 1D`                                                                                                       | DATA            | Ends at `$1D68`                         |
| `$150C`     | `$1D0D` | `F5 23 52 4F 4D 27 73 2C 20 31 2D 33 20 42 6F 73 73 2C 20 50 69 78 65 6C 6F 6E 2C 20 74 68 65 20 64 65 62 75 67` | DATA item       | `"ROM's, 1-3 Boss, Pixelon, the debug"` |
| `$1531`     | `$1D32` | `F5 20 62 61 72 27 73 2E 20 45 73 63 20 71 75 69 74 73 20 28 74 68 65 20 66 6F 6E 74 20 6B 65 70 74 3B`          | DATA item       | `"bar's. Esc quits (the font kept;"`    |
| `$1553`     | `$1D54` | `F5 11 52 65 73 65 74 3A 20 74 68 65 20 52 4F 4D 27 73 29`                                                       | DATA item       | `"Reset: the ROM's)"`                   |
| `$1566`     | `$1D67` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$1567`     | `$1D68` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2090

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$1568`     | `$1D69` | `B8 1D`                                                                                                                | Next line       | `$1DB8`                                   |
| `$156A`     | `$1D6B` | `2A 08`                                                                                                                | Line number     | 2090                                      |
| `$156C`     | `$1D6D` | `83 B7 1D`                                                                                                             | DATA            | Ends at `$1DB7`                           |
| `$156F`     | `$1D70` | `F5 0B 53 43 52 4F 4C 4C 2E 54 45 58 54`                                                                               | DATA item       | `"SCROLL.TEXT"`                           |
| `$157C`     | `$1D7D` | `EB 00`                                                                                                                | DATA item       | 0                                         |
| `$157E`     | `$1D7F` | `F5 0E 53 63 72 6F 6C 6C 69 6E 67 20 74 65 78 74`                                                                      | DATA item       | `"Scrolling text"`                        |
| `$158E`     | `$1D8F` | `F5 25 54 68 65 20 74 65 78 74 20 73 63 72 65 65 6E 20 73 63 72 6F 6C 6C 65 64 20 62 79 20 74 68 65 20 63 61 72 64 2C` | DATA item       | `"The text screen scrolled by the card,"` |
| `$15B5`     | `$1DB6` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$15B6`     | `$1DB7` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2095

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$15B7`     | `$1DB8` | `0D 1E`                                                                                                          | Next line       | `$1E0D`                                 |
| `$15B9`     | `$1DBA` | `2F 08`                                                                                                          | Line number     | 2095                                    |
| `$15BB`     | `$1DBC` | `83 0C 1E`                                                                                                       | DATA            | Ends at `$1E0C`                         |
| `$15BE`     | `$1DBF` | `F5 23 61 20 64 6F 74 20 61 74 20 61 20 74 69 6D 65 2C 20 61 6E 79 20 77 61 79 2C 20 77 72 61 70 70 69 6E 67 2E` | DATA item       | `"a dot at a time, any way, wrapping."` |
| `$15E3`     | `$1DE4` | `F5 00`                                                                                                          | DATA item       | `""`                                    |
| `$15E5`     | `$1DE6` | `F5 23 41 72 72 6F 77 73 20 70 75 73 68 20 20 53 70 61 63 65 20 73 74 6F 70 73 20 20 45 73 63 20 71 75 69 74 73` | DATA item       | `"Arrows push  Space stops  Esc quits"` |
| `$160A`     | `$1E0B` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$160B`     | `$1E0C` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2100

| File offset | Address | Bytes                                                                                                         | Field           | Value                                  |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------- | --------------- | -------------------------------------- |
| `$160C`     | `$1E0D` | `57 1E`                                                                                                       | Next line       | `$1E57`                                |
| `$160E`     | `$1E0F` | `34 08`                                                                                                       | Line number     | 2100                                   |
| `$1610`     | `$1E11` | `83 56 1E`                                                                                                    | DATA            | Ends at `$1E56`                        |
| `$1613`     | `$1E14` | `F5 0A 53 43 52 4F 4C 4C 2E 4C 4F 47`                                                                         | DATA item       | `"SCROLL.LOG"`                         |
| `$161F`     | `$1E20` | `EB 00`                                                                                                       | DATA item       | 0                                      |
| `$1621`     | `$1E22` | `F5 0D 53 63 72 6F 6C 6C 69 6E 67 20 6C 6F 67`                                                                | DATA item       | `"Scrolling log"`                      |
| `$1630`     | `$1E31` | `F5 22 41 20 6C 6F 67 20 77 69 6E 64 6F 77 20 73 63 72 6F 6C 6C 69 6E 67 20 75 70 20 61 73 20 6C 69 6E 65 73` | DATA item       | `"A log window scrolling up as lines"` |
| `$1654`     | `$1E55` | `00`                                                                                                          | DATA terminator | `$00`                                  |
| `$1655`     | `$1E56` | `00`                                                                                                          | Line terminator | `$00`                                  |

### Line 2105

| File offset | Address | Bytes                                                                                                                        | Field           | Value                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------- |
| `$1656`     | `$1E57` | `AC 1E`                                                                                                                      | Next line       | `$1EAC`                                     |
| `$1658`     | `$1E59` | `39 08`                                                                                                                      | Line number     | 2105                                        |
| `$165A`     | `$1E5B` | `83 AB 1E`                                                                                                                   | DATA            | Ends at `$1EAB`                             |
| `$165D`     | `$1E5E` | `F5 27 61 72 72 69 76 65 3A 20 61 20 72 69 6E 67 20 6F 66 20 56 52 41 4D 2C 20 6E 6F 74 68 69 6E 67 20 63 6F 70 69 65 64 2E` | DATA item       | `"arrive: a ring of VRAM, nothing copied."` |
| `$1686`     | `$1E87` | `F5 00`                                                                                                                      | DATA item       | `""`                                        |
| `$1688`     | `$1E89` | `F5 1F 53 70 61 63 65 3A 20 61 20 62 75 72 73 74 20 6F 66 20 32 30 20 20 45 73 63 20 71 75 69 74 73`                         | DATA item       | `"Space: a burst of 20  Esc quits"`         |
| `$16A9`     | `$1EAA` | `00`                                                                                                                         | DATA terminator | `$00`                                       |
| `$16AA`     | `$1EAB` | `00`                                                                                                                         | Line terminator | `$00`                                       |

### Line 2110

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$16AB`     | `$1EAC` | `04 1F`                                                                                                                | Next line       | `$1F04`                                   |
| `$16AD`     | `$1EAE` | `3E 08`                                                                                                                | Line number     | 2110                                      |
| `$16AF`     | `$1EB0` | `83 03 1F`                                                                                                             | DATA            | Ends at `$1F03`                           |
| `$16B2`     | `$1EB3` | `F5 0F 53 43 52 4F 4C 4C 2E 4C 4F 47 2E 54 45 58 54`                                                                   | DATA item       | `"SCROLL.LOG.TEXT"`                       |
| `$16C3`     | `$1EC4` | `EB 00`                                                                                                                | DATA item       | 0                                         |
| `$16C5`     | `$1EC6` | `F5 13 53 63 72 6F 6C 6C 69 6E 67 20 6C 6F 67 2C 20 74 65 78 74`                                                       | DATA item       | `"Scrolling log, text"`                   |
| `$16DA`     | `$1EDB` | `F5 25 54 68 65 20 6C 6F 67 20 69 6E 20 74 68 65 20 2F 2F 65 27 73 20 74 65 78 74 2C 20 61 20 64 6F 74 20 61 74 20 61` | DATA item       | `"The log in the //e's text, a dot at a"` |
| `$1701`     | `$1F02` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$1702`     | `$1F03` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2115

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$1703`     | `$1F04` | `78 1F`                                                                                                                | Next line       | `$1F78`                                   |
| `$1705`     | `$1F06` | `43 08`                                                                                                                | Line number     | 2115                                      |
| `$1707`     | `$1F08` | `83 77 1F`                                                                                                             | DATA            | Ends at `$1F77`                           |
| `$170A`     | `$1F0B` | `F5 25 74 69 6D 65 3A 20 74 68 65 20 72 6F 77 20 68 61 6C 66 20 69 6E 2C 20 68 61 6C 66 20 6F 75 74 20 64 72 61 77 6E` | DATA item       | `"time: the row half in, half out drawn"` |
| `$1731`     | `$1F32` | `F5 21 69 6E 20 73 6F 66 74 20 63 68 61 72 61 63 74 65 72 73 20 6F 66 20 61 20 52 41 4D 20 66 6F 6E 74 2E`             | DATA item       | `"in soft characters of a RAM font."`     |
| `$1754`     | `$1F55` | `F5 1F 53 70 61 63 65 3A 20 61 20 62 75 72 73 74 20 6F 66 20 32 30 20 20 45 73 63 20 71 75 69 74 73`                   | DATA item       | `"Space: a burst of 20  Esc quits"`       |
| `$1775`     | `$1F76` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$1776`     | `$1F77` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2120

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$1777`     | `$1F78` | `CB 1F`                                                                                                                | Next line       | `$1FCB`                                   |
| `$1779`     | `$1F7A` | `48 08`                                                                                                                | Line number     | 2120                                      |
| `$177B`     | `$1F7C` | `83 CA 1F`                                                                                                             | DATA            | Ends at `$1FCA`                           |
| `$177E`     | `$1F7F` | `F5 0A 43 4F 4C 4F 55 52 53 2E 34 30`                                                                                  | DATA item       | `"COLOURS.40"`                            |
| `$178A`     | `$1F8B` | `EB 01`                                                                                                                | DATA item       | 1                                         |
| `$178C`     | `$1F8D` | `F5 13 43 6F 6C 6F 75 72 73 2C 20 34 30 20 63 6F 6C 75 6D 6E 73`                                                       | DATA item       | `"Colours, 40 columns"`                   |
| `$17A1`     | `$1FA2` | `F5 25 54 68 65 20 63 61 72 64 27 73 20 63 6F 6E 73 6F 6C 65 3A 20 74 68 65 20 2F 2F 65 27 73 20 74 65 78 74 20 69 6E` | DATA item       | `"The card's console: the //e's text in"` |
| `$17C8`     | `$1FC9` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$17C9`     | `$1FCA` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2125

| File offset | Address | Bytes                                                                                                               | Field           | Value                                    |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------- | --------------- | ---------------------------------------- |
| `$17CA`     | `$1FCB` | `2F 20`                                                                                                             | Next line       | `$202F`                                  |
| `$17CC`     | `$1FCD` | `4D 08`                                                                                                             | Line number     | 2125                                     |
| `$17CE`     | `$1FCF` | `83 2E 20`                                                                                                          | DATA            | Ends at `$202E`                          |
| `$17D1`     | `$1FD2` | `F5 24 31 36 20 63 6F 6C 6F 75 72 73 2C 20 61 20 70 65 6E 20 61 6E 64 20 61 20 62 61 63 6B 67 72 6F 75 6E 64 20 61` | DATA item       | `"16 colours, a pen and a background a"` |
| `$17F7`     | `$1FF8` | `F5 1C 63 65 6C 6C 2E 20 49 74 20 65 6E 64 73 20 61 74 20 74 68 65 20 70 72 6F 6D 70 74 3A`                         | DATA item       | `"cell. It ends at the prompt:"`         |
| `$1815`     | `$2016` | `F5 15 52 55 4E 20 44 45 4D 4F 20 74 6F 20 63 6F 6D 65 20 62 61 63 6B`                                              | DATA item       | `"RUN DEMO to come back"`                |
| `$182C`     | `$202D` | `00`                                                                                                                | DATA terminator | `$00`                                    |
| `$182D`     | `$202E` | `00`                                                                                                                | Line terminator | `$00`                                    |

### Line 2130

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$182E`     | `$202F` | `82 20`                                                                                                                | Next line       | `$2082`                                   |
| `$1830`     | `$2031` | `52 08`                                                                                                                | Line number     | 2130                                      |
| `$1832`     | `$2033` | `83 81 20`                                                                                                             | DATA            | Ends at `$2081`                           |
| `$1835`     | `$2036` | `F5 0A 43 4F 4C 4F 55 52 53 2E 38 30`                                                                                  | DATA item       | `"COLOURS.80"`                            |
| `$1841`     | `$2042` | `EB 01`                                                                                                                | DATA item       | 1                                         |
| `$1843`     | `$2044` | `F5 13 43 6F 6C 6F 75 72 73 2C 20 38 30 20 63 6F 6C 75 6D 6E 73`                                                       | DATA item       | `"Colours, 80 columns"`                   |
| `$1858`     | `$2059` | `F5 25 54 68 65 20 63 61 72 64 27 73 20 63 6F 6E 73 6F 6C 65 20 69 6E 20 38 30 20 63 6F 6C 75 6D 6E 73 3A 20 61 6C 6C` | DATA item       | `"The card's console in 80 columns: all"` |
| `$187F`     | `$2080` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$1880`     | `$2081` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2135

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$1881`     | `$2082` | `D7 20`                                                                                                                   | Next line       | `$20D7`                                    |
| `$1883`     | `$2084` | `57 08`                                                                                                                   | Line number     | 2135                                       |
| `$1885`     | `$2086` | `83 D6 20`                                                                                                                | DATA            | Ends at `$20D6`                            |
| `$1888`     | `$2089` | `F5 26 74 68 65 20 70 65 6E 20 2F 20 62 61 63 6B 67 72 6F 75 6E 64 20 70 61 69 72 73 2E 20 49 74 20 65 6E 64 73 20 61 74` | DATA item       | `"the pen / background pairs. It ends at"` |
| `$18B0`     | `$20B1` | `F5 0B 74 68 65 20 70 72 6F 6D 70 74 3A`                                                                                  | DATA item       | `"the prompt:"`                            |
| `$18BD`     | `$20BE` | `F5 15 52 55 4E 20 44 45 4D 4F 20 74 6F 20 63 6F 6D 65 20 62 61 63 6B`                                                    | DATA item       | `"RUN DEMO to come back"`                  |
| `$18D4`     | `$20D5` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$18D5`     | `$20D6` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2140

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$18D6`     | `$20D7` | `21 21`                                                                                                          | Next line       | `$2121`                                 |
| `$18D8`     | `$20D9` | `5C 08`                                                                                                          | Line number     | 2140                                    |
| `$18DA`     | `$20DB` | `83 20 21`                                                                                                       | DATA            | Ends at `$2120`                         |
| `$18DD`     | `$20DE` | `F5 09 49 4D 55 2E 54 49 4D 45 52`                                                                               | DATA item       | `"IMU.TIMER"`                           |
| `$18E8`     | `$20E9` | `EB 00`                                                                                                          | DATA item       | 0                                       |
| `$18EA`     | `$20EB` | `F5 0D 56 65 63 74 6F 72 65 64 20 49 52 51 73`                                                                   | DATA item       | `"Vectored IRQs"`                       |
| `$18F9`     | `$20FA` | `F5 23 54 68 65 20 49 4D 55 27 73 20 74 69 6D 65 72 20 74 69 63 6B 73 20 65 76 65 72 79 20 73 65 63 6F 6E 64 3B` | DATA item       | `"The IMU's timer ticks every second;"` |
| `$191E`     | `$211F` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$191F`     | `$2120` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2145

| File offset | Address | Bytes                                                                                                         | Field           | Value                                  |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------- | --------------- | -------------------------------------- |
| `$1920`     | `$2121` | `7F 21`                                                                                                       | Next line       | `$217F`                                |
| `$1922`     | `$2123` | `61 08`                                                                                                       | Line number     | 2145                                   |
| `$1924`     | `$2125` | `83 7E 21`                                                                                                    | DATA            | Ends at `$217E`                        |
| `$1927`     | `$2128` | `F5 22 69 74 73 20 68 61 6E 64 6C 65 72 20 63 6F 75 6E 74 73 20 74 68 65 6D 20 61 74 20 74 68 65 20 74 6F 70` | DATA item       | `"its handler counts them at the top"` |
| `$194B`     | `$214C` | `F5 1F 72 69 67 68 74 20 6F 66 20 74 68 65 20 73 63 72 65 65 6E 2C 20 6F 6E 20 61 6E 64 20 6F 6E 2E`          | DATA item       | `"right of the screen, on and on."`    |
| `$196C`     | `$216D` | `F5 0E 52 65 73 65 74 20 73 74 6F 70 73 20 69 74`                                                             | DATA item       | `"Reset stops it"`                     |
| `$197C`     | `$217D` | `00`                                                                                                          | DATA terminator | `$00`                                  |
| `$197D`     | `$217E` | `00`                                                                                                          | Line terminator | `$00`                                  |

### Line 2150

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$197E`     | `$217F` | `C5 21`                                                                                                          | Next line       | `$21C5`                                 |
| `$1980`     | `$2181` | `66 08`                                                                                                          | Line number     | 2150                                    |
| `$1982`     | `$2183` | `83 C4 21`                                                                                                       | DATA            | Ends at `$21C4`                         |
| `$1985`     | `$2186` | `F5 08 50 4C 41 59 2E 4D 4F 44`                                                                                  | DATA item       | `"PLAY.MOD"`                            |
| `$198F`     | `$2190` | `EB 02`                                                                                                          | DATA item       | 2                                       |
| `$1991`     | `$2192` | `F5 0A 4D 4F 44 20 70 6C 61 79 65 72`                                                                            | DATA item       | `"MOD player"`                          |
| `$199D`     | `$219E` | `F5 23 54 68 65 20 73 6F 75 6E 64 20 63 61 72 64 27 73 20 4D 4F 44 20 70 6C 61 79 65 72 20 61 6E 64 20 69 74 73` | DATA item       | `"The sound card's MOD player and its"` |
| `$19C2`     | `$21C3` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$19C3`     | `$21C4` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2155

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$19C4`     | `$21C5` | `00 00`                                                                                                                   | Next line       | `$0000` (last line)                        |
| `$19C6`     | `$21C7` | `6B 08`                                                                                                                   | Line number     | 2155                                       |
| `$19C8`     | `$21C9` | `83 2E 22`                                                                                                                | DATA            | Ends at `$222E`                            |
| `$19CB`     | `$21CC` | `F5 26 74 72 61 63 6B 65 72 20 76 69 65 77 3A 20 6F 70 65 6E 20 61 20 73 6F 6E 67 20 6F 66 20 74 68 65 20 53 4F 4E 47 53` | DATA item       | `"tracker view: open a song of the SONGS"` |
| `$19F3`     | `$21F4` | `F5 20 66 6F 6C 64 65 72 2E 20 49 74 20 65 6E 64 73 20 69 6E 20 69 74 73 20 6F 77 6E 20 6D 65 6E 75 3A`                   | DATA item       | `"folder. It ends in its own menu:"`       |
| `$1A15`     | `$2216` | `F5 15 52 55 4E 20 44 45 4D 4F 20 74 6F 20 63 6F 6D 65 20 62 61 63 6B`                                                    | DATA item       | `"RUN DEMO to come back"`                  |
| `$1A2C`     | `$222D` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$1A2D`     | `$222E` | `00`                                                                                                                      | Line terminator | `$00`                                      |
