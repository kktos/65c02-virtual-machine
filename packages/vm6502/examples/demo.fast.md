# Applesoft2 fast-form program

Load address `$0801` · 6719 bytes · 92 lines · 36 DATA statements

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
| `$000F`     | `$0810` | `40 22` | Program end (exclusive)    | `$2240`   |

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
| `$006A`     | `$086B` | `CE 15 D1 07` | DATA pointer | `$15CE` (file offset `$0DCD`), line 2001, token at `$15CB` |
| `$006E`     | `$086F` | `18 16 D2 07` | DATA pointer | `$1618` (file offset `$0E17`), line 2002, token at `$1615` |
| `$0072`     | `$0873` | `79 16 D3 07` | DATA pointer | `$1679` (file offset `$0E78`), line 2003, token at `$1676` |
| `$0076`     | `$0877` | `C4 16 D4 07` | DATA pointer | `$16C4` (file offset `$0EC3`), line 2004, token at `$16C1` |
| `$007A`     | `$087B` | `2B 17 D5 07` | DATA pointer | `$172B` (file offset `$0F2A`), line 2005, token at `$1728` |
| `$007E`     | `$087F` | `76 17 D6 07` | DATA pointer | `$1776` (file offset `$0F75`), line 2006, token at `$1773` |
| `$0082`     | `$0883` | `EF 17 D7 07` | DATA pointer | `$17EF` (file offset `$0FEE`), line 2007, token at `$17EC` |
| `$0086`     | `$0887` | `3C 18 D8 07` | DATA pointer | `$183C` (file offset `$103B`), line 2008, token at `$1839` |
| `$008A`     | `$088B` | `BB 18 DA 07` | DATA pointer | `$18BB` (file offset `$10BA`), line 2010, token at `$18B8` |
| `$008E`     | `$088F` | `09 19 DF 07` | DATA pointer | `$1909` (file offset `$1108`), line 2015, token at `$1906` |
| `$0092`     | `$0893` | `77 19 E0 07` | DATA pointer | `$1977` (file offset `$1176`), line 2016, token at `$1974` |
| `$0096`     | `$0897` | `B8 19 E1 07` | DATA pointer | `$19B8` (file offset `$11B7`), line 2017, token at `$19B5` |
| `$009A`     | `$089B` | `25 1A E4 07` | DATA pointer | `$1A25` (file offset `$1224`), line 2020, token at `$1A22` |
| `$009E`     | `$089F` | `70 1A E9 07` | DATA pointer | `$1A70` (file offset `$126F`), line 2025, token at `$1A6D` |
| `$00A2`     | `$08A3` | `D8 1A EE 07` | DATA pointer | `$1AD8` (file offset `$12D7`), line 2030, token at `$1AD5` |
| `$00A6`     | `$08A7` | `22 1B F3 07` | DATA pointer | `$1B22` (file offset `$1321`), line 2035, token at `$1B1F` |
| `$00AA`     | `$08AB` | `86 1B F8 07` | DATA pointer | `$1B86` (file offset `$1385`), line 2040, token at `$1B83` |
| `$00AE`     | `$08AF` | `D5 1B FD 07` | DATA pointer | `$1BD5` (file offset `$13D4`), line 2045, token at `$1BD2` |
| `$00B2`     | `$08B3` | `33 1C 02 08` | DATA pointer | `$1C33` (file offset `$1432`), line 2050, token at `$1C30` |
| `$00B6`     | `$08B7` | `79 1C 07 08` | DATA pointer | `$1C79` (file offset `$1478`), line 2055, token at `$1C76` |
| `$00BA`     | `$08BB` | `DB 1C 20 08` | DATA pointer | `$1CDB` (file offset `$14DA`), line 2080, token at `$1CD8` |
| `$00BE`     | `$08BF` | `1E 1D 25 08` | DATA pointer | `$1D1E` (file offset `$151D`), line 2085, token at `$1D1B` |
| `$00C2`     | `$08C3` | `81 1D 2A 08` | DATA pointer | `$1D81` (file offset `$1580`), line 2090, token at `$1D7E` |
| `$00C6`     | `$08C7` | `D0 1D 2F 08` | DATA pointer | `$1DD0` (file offset `$15CF`), line 2095, token at `$1DCD` |
| `$00CA`     | `$08CB` | `25 1E 34 08` | DATA pointer | `$1E25` (file offset `$1624`), line 2100, token at `$1E22` |
| `$00CE`     | `$08CF` | `6F 1E 39 08` | DATA pointer | `$1E6F` (file offset `$166E`), line 2105, token at `$1E6C` |
| `$00D2`     | `$08D3` | `C4 1E 3E 08` | DATA pointer | `$1EC4` (file offset `$16C3`), line 2110, token at `$1EC1` |
| `$00D6`     | `$08D7` | `1C 1F 43 08` | DATA pointer | `$1F1C` (file offset `$171B`), line 2115, token at `$1F19` |
| `$00DA`     | `$08DB` | `90 1F 48 08` | DATA pointer | `$1F90` (file offset `$178F`), line 2120, token at `$1F8D` |
| `$00DE`     | `$08DF` | `E3 1F 4D 08` | DATA pointer | `$1FE3` (file offset `$17E2`), line 2125, token at `$1FE0` |
| `$00E2`     | `$08E3` | `47 20 52 08` | DATA pointer | `$2047` (file offset `$1846`), line 2130, token at `$2044` |
| `$00E6`     | `$08E7` | `9A 20 57 08` | DATA pointer | `$209A` (file offset `$1899`), line 2135, token at `$2097` |
| `$00EA`     | `$08EB` | `EF 20 5C 08` | DATA pointer | `$20EF` (file offset `$18EE`), line 2140, token at `$20EC` |
| `$00EE`     | `$08EF` | `39 21 61 08` | DATA pointer | `$2139` (file offset `$1938`), line 2145, token at `$2136` |
| `$00F2`     | `$08F3` | `97 21 66 08` | DATA pointer | `$2197` (file offset `$1996`), line 2150, token at `$2194` |
| `$00F6`     | `$08F7` | `DD 21 6B 08` | DATA pointer | `$21DD` (file offset `$19DC`), line 2155, token at `$21DA` |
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

| File offset | Address | Bytes                                                                                                                                                                                                                                                                                                               | Field                               | Value                                                                                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------- | ---------------------------------------------------------------------------------------------------------- |
| `$012F`     | `$0930` | `9D 09`                                                                                                                                                                                                                                                                                                             | Next line                           | `$099D`                                                                                                    |
| `$0131`     | `$0932` | `0A 00`                                                                                                                                                                                                                                                                                                             | Line number                         | 10                                                                                                         |
| `$0133`     | `$0934` | `00`                                                                                                                                                                                                                                                                                                                | Comment line (the runtime skips it) | `$00`                                                                                                      |
| `$0134`     | `$0935` | `AA`                                                                                                                                                                                                                                                                                                                | Keyword                             | `REM`                                                                                                      |
| `$0135`     | `$0936` | `20 44 45 4D 4F 3A 20 41 4E 20 41 50 50 4C 45 53 4F 46 54 32 20 4D 45 4E 55 20 4F 46 20 54 48 45 20 45 58 41 4D 50 4C 45 53 20 42 53 41 56 45 44 20 49 4E 20 54 48 45 20 44 49 53 4B 27 53 20 45 58 41 4D 50 4C 45 53 20 46 4F 4C 44 45 52 20 28 45 58 41 4D 50 4C 45 53 2F 2A 2E 41 53 4D 2C 20 2A 2E 42 41 53 29` | Comment text                        | `" DEMO: AN APPLESOFT2 MENU OF THE EXAMPLES BSAVED IN THE DISK'S EXAMPLES FOLDER (EXAMPLES/*.ASM, *.BAS)"` |
| `$019B`     | `$099C` | `00`                                                                                                                                                                                                                                                                                                                | Line terminator                     | `$00`                                                                                                      |

### Line 20

| File offset | Address | Bytes                                                                                                                                                                                                                                                                                                                                                                        | Field                               | Value                                                                                                                           |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------- | ------------------------------------------------------------------------------------------------------------------------------- |
| `$019C`     | `$099D` | `1D 0A`                                                                                                                                                                                                                                                                                                                                                                      | Next line                           | `$0A1D`                                                                                                                         |
| `$019E`     | `$099F` | `14 00`                                                                                                                                                                                                                                                                                                                                                                      | Line number                         | 20                                                                                                                              |
| `$01A0`     | `$09A1` | `00`                                                                                                                                                                                                                                                                                                                                                                         | Comment line (the runtime skips it) | `$00`                                                                                                                           |
| `$01A1`     | `$09A2` | `AA`                                                                                                                                                                                                                                                                                                                                                                         | Keyword                             | `REM`                                                                                                                           |
| `$01A2`     | `$09A3` | `20 42 55 49 4C 44 20 57 49 54 48 20 42 41 53 32 54 4F 4B 20 2D 2D 46 41 53 54 20 41 4E 44 20 43 4F 50 59 20 44 45 4D 4F 2E 46 41 53 54 20 54 4F 20 54 48 45 20 56 4F 4C 55 4D 45 27 53 20 52 4F 4F 54 2E 20 41 54 20 54 48 45 20 41 53 4F 46 54 32 20 53 48 45 4C 4C 20 54 59 50 45 20 42 41 53 49 43 2C 20 54 48 45 4E 20 52 55 4E 20 22 44 45 4D 4F 2E 46 41 53 54 22 2E` | Comment text                        | `" BUILD WITH BAS2TOK --FAST AND COPY DEMO.FAST TO THE VOLUME'S ROOT. AT THE ASOFT2 SHELL TYPE BASIC, THEN RUN \"DEMO.FAST\"."` |
| `$021B`     | `$0A1C` | `00`                                                                                                                                                                                                                                                                                                                                                                         | Line terminator                     | `$00`                                                                                                                           |

### Line 30

| File offset | Address | Bytes                                                                                                                                                                                                                                                                                                                                             | Field                               | Value                                                                                                                |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------- | -------------------------------------------------------------------------------------------------------------------- |
| `$021C`     | `$0A1D` | `94 0A`                                                                                                                                                                                                                                                                                                                                           | Next line                           | `$0A94`                                                                                                              |
| `$021E`     | `$0A1F` | `1E 00`                                                                                                                                                                                                                                                                                                                                           | Line number                         | 30                                                                                                                   |
| `$0220`     | `$0A21` | `00`                                                                                                                                                                                                                                                                                                                                              | Comment line (the runtime skips it) | `$00`                                                                                                                |
| `$0221`     | `$0A22` | `AA`                                                                                                                                                                                                                                                                                                                                              | Keyword                             | `REM`                                                                                                                |
| `$0222`     | `$0A23` | `20 41 20 42 49 4E 41 52 59 20 52 55 4E 2C 20 54 48 45 20 4D 45 4E 55 20 49 53 20 52 55 4E 20 41 47 41 49 4E 20 28 41 20 44 45 4D 4F 20 4D 41 59 20 48 41 56 45 20 55 53 45 44 20 41 50 50 4C 45 53 4F 46 54 27 53 20 5A 45 52 4F 20 50 41 47 45 29 3A 20 49 54 53 20 43 48 4F 49 43 45 20 4B 45 50 54 20 41 54 20 24 33 43 46 20 28 39 37 35 29` | Comment text                        | `" A BINARY RUN, THE MENU IS RUN AGAIN (A DEMO MAY HAVE USED APPLESOFT'S ZERO PAGE): ITS CHOICE KEPT AT $3CF (975)"` |
| `$0292`     | `$0A93` | `00`                                                                                                                                                                                                                                                                                                                                              | Line terminator                     | `$00`                                                                                                                |

### Line 32

| File offset | Address | Bytes                                                                                                                                                                                                                                                                                                                                                                                                               | Field                               | Value                                                                                                                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------ |
| `$0293`     | `$0A94` | `21 0B`                                                                                                                                                                                                                                                                                                                                                                                                             | Next line                           | `$0B21`                                                                                                                                    |
| `$0295`     | `$0A96` | `20 00`                                                                                                                                                                                                                                                                                                                                                                                                             | Line number                         | 32                                                                                                                                         |
| `$0297`     | `$0A98` | `00`                                                                                                                                                                                                                                                                                                                                                                                                                | Comment line (the runtime skips it) | `$00`                                                                                                                                      |
| `$0298`     | `$0A99` | `AA`                                                                                                                                                                                                                                                                                                                                                                                                                | Keyword                             | `REM`                                                                                                                                      |
| `$0299`     | `$0A9A` | `20 4C 4F 4D 45 4D 3A 20 24 32 43 30 30 2C 20 41 42 4F 56 45 20 4D 45 4E 55 2E 46 58 20 28 24 32 34 30 30 2D 24 32 42 46 46 2C 20 45 58 41 4D 50 4C 45 53 2F 44 45 4D 4F 2D 4D 45 4E 55 2E 41 53 4D 3A 20 54 48 45 20 26 20 43 4F 4D 4D 41 4E 44 53 20 44 52 41 57 49 4E 47 20 54 48 45 20 4D 45 4E 55 29 3B 20 54 48 49 53 20 50 52 4F 47 52 41 4D 20 4D 55 53 54 20 45 4E 44 20 42 45 4C 4F 57 20 24 32 34 30 30` | Comment text                        | `" LOMEM: $2C00, ABOVE MENU.FX ($2400-$2BFF, EXAMPLES/DEMO-MENU.ASM: THE & COMMANDS DRAWING THE MENU); THIS PROGRAM MUST END BELOW $2400"` |
| `$031F`     | `$0B20` | `00`                                                                                                                                                                                                                                                                                                                                                                                                                | Line terminator                     | `$00`                                                                                                                                      |

### Line 34

| File offset | Address | Bytes      | Field           | Value    |
| ----------- | ------- | ---------- | --------------- | -------- |
| `$0320`     | `$0B21` | `2A 0B`    | Next line       | `$0B2A`  |
| `$0322`     | `$0B23` | `22 00`    | Line number     | 34       |
| `$0324`     | `$0B25` | `A0`       | Keyword         | `LOMEM:` |
| `$0325`     | `$0B26` | `EE 00 2C` | 16-bit integer  | 11264    |
| `$0328`     | `$0B29` | `00`       | Line terminator | `$00`    |

### Line 35

| File offset | Address | Bytes                                                                                                                                                                                                                                                                                                      | Field                               | Value                                                                                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------- | ------------------------------------------------------------------------------------------------------- |
| `$0329`     | `$0B2A` | `94 0B`                                                                                                                                                                                                                                                                                                    | Next line                           | `$0B94`                                                                                                 |
| `$032B`     | `$0B2C` | `23 00`                                                                                                                                                                                                                                                                                                    | Line number                         | 35                                                                                                      |
| `$032D`     | `$0B2E` | `00`                                                                                                                                                                                                                                                                                                       | Comment line (the runtime skips it) | `$00`                                                                                                   |
| `$032E`     | `$0B2F` | `AA`                                                                                                                                                                                                                                                                                                       | Keyword                             | `REM`                                                                                                   |
| `$032F`     | `$0B30` | `20 4D 45 4E 55 2E 46 58 20 52 45 41 44 53 20 54 48 45 20 25 20 53 55 46 46 49 58 20 4F 4E 20 49 54 53 20 49 4E 54 45 47 45 52 20 41 52 47 55 4D 45 4E 54 53 3B 20 54 42 25 2C 20 4B 42 25 20 41 52 45 20 54 48 45 20 42 41 52 53 27 20 43 4F 4C 4F 55 52 53 20 28 46 47 20 2B 20 31 36 20 2A 20 42 47 29` | Comment text                        | `" MENU.FX READS THE % SUFFIX ON ITS INTEGER ARGUMENTS; TB%, KB% ARE THE BARS' COLOURS (FG + 16 * BG)"` |
| `$0392`     | `$0B93` | `00`                                                                                                                                                                                                                                                                                                       | Line terminator                     | `$00`                                                                                                   |

### Line 40

| File offset | Address | Bytes   | Field               | Value               |
| ----------- | ------- | ------- | ------------------- | ------------------- |
| `$0393`     | `$0B94` | `C2 0B` | Next line           | `$0BC2`             |
| `$0395`     | `$0B96` | `28 00` | Line number         | 40                  |
| `$0397`     | `$0B98` | `F4 03` | Variable reference  | STR slot 3 (`K$`)   |
| `$0399`     | `$0B9A` | `C5`    | Keyword             | `=`                 |
| `$039A`     | `$0B9B` | `F1 00` | String literal      | 0 bytes, `""`       |
| `$039C`     | `$0B9D` | `3A`    | Statement separator | `:`                 |
| `$039D`     | `$0B9E` | `F3 03` | Variable reference  | INT slot 3 (`K%`)   |
| `$039F`     | `$0BA0` | `C5`    | Keyword             | `=`                 |
| `$03A0`     | `$0BA1` | `EC 00` | 8-bit integer       | 0                   |
| `$03A2`     | `$0BA3` | `3A`    | Statement separator | `:`                 |
| `$03A3`     | `$0BA4` | `F3 06` | Variable reference  | INT slot 6 (`O%`)   |
| `$03A5`     | `$0BA6` | `C5`    | Keyword             | `=`                 |
| `$03A6`     | `$0BA7` | `EC 00` | 8-bit integer       | 0                   |
| `$03A8`     | `$0BA9` | `3A`    | Statement separator | `:`                 |
| `$03A9`     | `$0BAA` | `F3 00` | Variable reference  | INT slot 0 (`S%`)   |
| `$03AB`     | `$0BAC` | `C5`    | Keyword             | `=`                 |
| `$03AC`     | `$0BAD` | `EC 00` | 8-bit integer       | 0                   |
| `$03AE`     | `$0BAF` | `3A`    | Statement separator | `:`                 |
| `$03AF`     | `$0BB0` | `F3 01` | Variable reference  | INT slot 1 (`I%`)   |
| `$03B1`     | `$0BB2` | `C5`    | Keyword             | `=`                 |
| `$03B2`     | `$0BB3` | `EC 00` | 8-bit integer       | 0                   |
| `$03B4`     | `$0BB5` | `3A`    | Statement separator | `:`                 |
| `$03B5`     | `$0BB6` | `F3 0A` | Variable reference  | INT slot 10 (`TB%`) |
| `$03B7`     | `$0BB8` | `C5`    | Keyword             | `=`                 |
| `$03B8`     | `$0BB9` | `EC 2F` | 8-bit integer       | 47                  |
| `$03BA`     | `$0BBB` | `3A`    | Statement separator | `:`                 |
| `$03BB`     | `$0BBC` | `F3 0B` | Variable reference  | INT slot 11 (`KB%`) |
| `$03BD`     | `$0BBE` | `C5`    | Keyword             | `=`                 |
| `$03BE`     | `$0BBF` | `EC 2D` | 8-bit integer       | 45                  |
| `$03C0`     | `$0BC1` | `00`    | Line terminator     | `$00`               |

### Line 45

| File offset | Address | Bytes   | Field               | Value                   |
| ----------- | ------- | ------- | ------------------- | ----------------------- |
| `$03C1`     | `$0BC2` | `F5 0B` | Next line           | `$0BF5`                 |
| `$03C3`     | `$0BC4` | `2D 00` | Line number         | 45                      |
| `$03C5`     | `$0BC6` | `F4 00` | Variable reference  | STR slot 0 (`D$`)       |
| `$03C7`     | `$0BC8` | `C5`    | Keyword             | `=`                     |
| `$03C8`     | `$0BC9` | `DB`    | Keyword             | `CHR$`                  |
| `$03C9`     | `$0BCA` | `28`    | Character           | `"("`                   |
| `$03CA`     | `$0BCB` | `EC 04` | 8-bit integer       | 4                       |
| `$03CC`     | `$0BCD` | `29`    | Character           | `")"`                   |
| `$03CD`     | `$0BCE` | `3A`    | Statement separator | `:`                     |
| `$03CE`     | `$0BCF` | `F3 02` | Variable reference  | INT slot 2 (`N%`)       |
| `$03D0`     | `$0BD1` | `C5`    | Keyword             | `=`                     |
| `$03D1`     | `$0BD2` | `EC 12` | 8-bit integer       | 18                      |
| `$03D3`     | `$0BD4` | `3A`    | Statement separator | `:`                     |
| `$03D4`     | `$0BD5` | `85`    | Keyword             | `DIM`                   |
| `$03D5`     | `$0BD6` | `F7 00` | Variable reference  | STR array slot 0 (`F$`) |
| `$03D7`     | `$0BD8` | `28`    | Character           | `"("`                   |
| `$03D8`     | `$0BD9` | `F3 02` | Variable reference  | INT slot 2 (`N%`)       |
| `$03DA`     | `$0BDB` | `29`    | Character           | `")"`                   |
| `$03DB`     | `$0BDC` | `2C`    | Character           | `","`                   |
| `$03DC`     | `$0BDD` | `F6 00` | Variable reference  | INT array slot 0 (`K%`) |
| `$03DE`     | `$0BDF` | `28`    | Character           | `"("`                   |
| `$03DF`     | `$0BE0` | `F3 02` | Variable reference  | INT slot 2 (`N%`)       |
| `$03E1`     | `$0BE2` | `29`    | Character           | `")"`                   |
| `$03E2`     | `$0BE3` | `2C`    | Character           | `","`                   |
| `$03E3`     | `$0BE4` | `F7 01` | Variable reference  | STR array slot 1 (`T$`) |
| `$03E5`     | `$0BE6` | `28`    | Character           | `"("`                   |
| `$03E6`     | `$0BE7` | `F3 02` | Variable reference  | INT slot 2 (`N%`)       |
| `$03E8`     | `$0BE9` | `29`    | Character           | `")"`                   |
| `$03E9`     | `$0BEA` | `2C`    | Character           | `","`                   |
| `$03EA`     | `$0BEB` | `F7 02` | Variable reference  | STR array slot 2 (`L$`) |
| `$03EC`     | `$0BED` | `28`    | Character           | `"("`                   |
| `$03ED`     | `$0BEE` | `F3 02` | Variable reference  | INT slot 2 (`N%`)       |
| `$03EF`     | `$0BF0` | `2C`    | Character           | `","`                   |
| `$03F0`     | `$0BF1` | `EC 04` | 8-bit integer       | 4                       |
| `$03F2`     | `$0BF3` | `29`    | Character           | `")"`                   |
| `$03F3`     | `$0BF4` | `00`    | Line terminator     | `$00`                   |

### Line 50

| File offset | Address | Bytes   | Field               | Value                   |
| ----------- | ------- | ------- | ------------------- | ----------------------- |
| `$03F4`     | `$0BF5` | `35 0C` | Next line           | `$0C35`                 |
| `$03F6`     | `$0BF7` | `32 00` | Line number         | 50                      |
| `$03F8`     | `$0BF9` | `81`    | Keyword             | `FOR`                   |
| `$03F9`     | `$0BFA` | `F3 01` | Variable reference  | INT slot 1 (`I%`)       |
| `$03FB`     | `$0BFC` | `C5`    | Keyword             | `=`                     |
| `$03FC`     | `$0BFD` | `EC 01` | 8-bit integer       | 1                       |
| `$03FE`     | `$0BFF` | `B6`    | Keyword             | `TO`                    |
| `$03FF`     | `$0C00` | `F3 02` | Variable reference  | INT slot 2 (`N%`)       |
| `$0401`     | `$0C02` | `3A`    | Statement separator | `:`                     |
| `$0402`     | `$0C03` | `86`    | Keyword             | `READ`                  |
| `$0403`     | `$0C04` | `F7 00` | Variable reference  | STR array slot 0 (`F$`) |
| `$0405`     | `$0C06` | `28`    | Character           | `"("`                   |
| `$0406`     | `$0C07` | `F3 01` | Variable reference  | INT slot 1 (`I%`)       |
| `$0408`     | `$0C09` | `29`    | Character           | `")"`                   |
| `$0409`     | `$0C0A` | `2C`    | Character           | `","`                   |
| `$040A`     | `$0C0B` | `F6 00` | Variable reference  | INT array slot 0 (`K%`) |
| `$040C`     | `$0C0D` | `28`    | Character           | `"("`                   |
| `$040D`     | `$0C0E` | `F3 01` | Variable reference  | INT slot 1 (`I%`)       |
| `$040F`     | `$0C10` | `29`    | Character           | `")"`                   |
| `$0410`     | `$0C11` | `2C`    | Character           | `","`                   |
| `$0411`     | `$0C12` | `F7 01` | Variable reference  | STR array slot 1 (`T$`) |
| `$0413`     | `$0C14` | `28`    | Character           | `"("`                   |
| `$0414`     | `$0C15` | `F3 01` | Variable reference  | INT slot 1 (`I%`)       |
| `$0416`     | `$0C17` | `29`    | Character           | `")"`                   |
| `$0417`     | `$0C18` | `3A`    | Statement separator | `:`                     |
| `$0418`     | `$0C19` | `81`    | Keyword             | `FOR`                   |
| `$0419`     | `$0C1A` | `F3 07` | Variable reference  | INT slot 7 (`J%`)       |
| `$041B`     | `$0C1C` | `C5`    | Keyword             | `=`                     |
| `$041C`     | `$0C1D` | `EC 01` | 8-bit integer       | 1                       |
| `$041E`     | `$0C1F` | `B6`    | Keyword             | `TO`                    |
| `$041F`     | `$0C20` | `EC 04` | 8-bit integer       | 4                       |
| `$0421`     | `$0C22` | `3A`    | Statement separator | `:`                     |
| `$0422`     | `$0C23` | `86`    | Keyword             | `READ`                  |
| `$0423`     | `$0C24` | `F7 02` | Variable reference  | STR array slot 2 (`L$`) |
| `$0425`     | `$0C26` | `28`    | Character           | `"("`                   |
| `$0426`     | `$0C27` | `F3 01` | Variable reference  | INT slot 1 (`I%`)       |
| `$0428`     | `$0C29` | `2C`    | Character           | `","`                   |
| `$0429`     | `$0C2A` | `F3 07` | Variable reference  | INT slot 7 (`J%`)       |
| `$042B`     | `$0C2C` | `29`    | Character           | `")"`                   |
| `$042C`     | `$0C2D` | `3A`    | Statement separator | `:`                     |
| `$042D`     | `$0C2E` | `82`    | Keyword             | `NEXT`                  |
| `$042E`     | `$0C2F` | `F3 07` | Variable reference  | INT slot 7 (`J%`)       |
| `$0430`     | `$0C31` | `2C`    | Character           | `","`                   |
| `$0431`     | `$0C32` | `F3 01` | Variable reference  | INT slot 1 (`I%`)       |
| `$0433`     | `$0C34` | `00`    | Line terminator     | `$00`                   |

### Line 60

| File offset | Address | Bytes                                                                                          | Field               | Value                               |
| ----------- | ------- | ---------------------------------------------------------------------------------------------- | ------------------- | ----------------------------------- |
| `$0434`     | `$0C35` | `6C 0C`                                                                                        | Next line           | `$0C6C`                             |
| `$0436`     | `$0C37` | `3C 00`                                                                                        | Line number         | 60                                  |
| `$0438`     | `$0C39` | `A5`                                                                                           | Keyword             | `IF`                                |
| `$0439`     | `$0C3A` | `D6`                                                                                           | Keyword             | `PEEK`                              |
| `$043A`     | `$0C3B` | `28`                                                                                           | Character           | `"("`                               |
| `$043B`     | `$0C3C` | `EF 1F C0`                                                                                     | 16-bit integer      | `$C01F`                             |
| `$043E`     | `$0C3F` | `29`                                                                                           | Character           | `")"`                               |
| `$043F`     | `$0C40` | `C4`                                                                                           | Keyword             | `>`                                 |
| `$0440`     | `$0C41` | `EC 7F`                                                                                        | 8-bit integer       | 127                                 |
| `$0442`     | `$0C43` | `B9`                                                                                           | Keyword             | `THEN`                              |
| `$0443`     | `$0C44` | `B0`                                                                                           | Keyword             | `PRINT`                             |
| `$0444`     | `$0C45` | `DB`                                                                                           | Keyword             | `CHR$`                              |
| `$0445`     | `$0C46` | `28`                                                                                           | Character           | `"("`                               |
| `$0446`     | `$0C47` | `EC 15`                                                                                        | 8-bit integer       | 21                                  |
| `$0448`     | `$0C49` | `29`                                                                                           | Character           | `")"`                               |
| `$0449`     | `$0C4A` | `3A`                                                                                           | Statement separator | `:`                                 |
| `$044A`     | `$0C4B` | `AA`                                                                                           | Keyword             | `REM`                               |
| `$044B`     | `$0C4C` | `20 38 30 20 43 4F 4C 55 4D 4E 53 3A 20 43 54 52 4C 2D 55 2C 20 42 41 43 4B 20 54 4F 20 34 30` | Comment text        | `" 80 COLUMNS: CTRL-U, BACK TO 40"` |
| `$046A`     | `$0C6B` | `00`                                                                                           | Line terminator     | `$00`                               |

### Line 70

| File offset | Address | Bytes                                                                                                                                                                                                                                                                                             | Field                               | Value                                                                                                |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------- | ---------------------------------------------------------------------------------------------------- |
| `$046B`     | `$0C6C` | `D3 0C`                                                                                                                                                                                                                                                                                           | Next line                           | `$0CD3`                                                                                              |
| `$046D`     | `$0C6E` | `46 00`                                                                                                                                                                                                                                                                                           | Line number                         | 70                                                                                                   |
| `$046F`     | `$0C70` | `00`                                                                                                                                                                                                                                                                                              | Comment line (the runtime skips it) | `$00`                                                                                                |
| `$0470`     | `$0C71` | `AA`                                                                                                                                                                                                                                                                                              | Keyword                             | `REM`                                                                                                |
| `$0471`     | `$0C72` | `20 54 48 45 20 50 52 45 46 49 58 3A 20 54 48 45 20 45 58 41 4D 50 4C 45 53 20 46 4F 4C 44 45 52 20 28 46 52 4F 4D 20 54 48 45 20 56 4F 4C 55 4D 45 27 53 20 52 4F 4F 54 2C 20 45 58 41 4D 50 4C 45 53 29 3B 20 56 24 20 54 48 45 20 56 4F 4C 55 4D 45 2C 20 46 4F 52 20 50 4C 41 59 2E 4D 4F 44` | Comment text                        | `" THE PREFIX: THE EXAMPLES FOLDER (FROM THE VOLUME'S ROOT, EXAMPLES); V$ THE VOLUME, FOR PLAY.MOD"` |
| `$04D1`     | `$0CD2` | `00`                                                                                                                                                                                                                                                                                              | Line terminator                     | `$00`                                                                                                |

### Line 80

| File offset | Address | Bytes                                                | Field               | Value                         |
| ----------- | ------- | ---------------------------------------------------- | ------------------- | ----------------------------- |
| `$04D2`     | `$0CD3` | `23 0D`                                              | Next line           | `$0D23`                       |
| `$04D4`     | `$0CD5` | `50 00`                                              | Line number         | 80                            |
| `$04D6`     | `$0CD7` | `B0`                                                 | Keyword             | `PRINT`                       |
| `$04D7`     | `$0CD8` | `F4 00`                                              | Variable reference  | STR slot 0 (`D$`)             |
| `$04D9`     | `$0CDA` | `F1 06 50 52 45 46 49 58`                            | String literal      | 6 bytes, `"PREFIX"`           |
| `$04E1`     | `$0CE2` | `3A`                                                 | Statement separator | `:`                           |
| `$04E2`     | `$0CE3` | `84`                                                 | Keyword             | `INPUT`                       |
| `$04E3`     | `$0CE4` | `F4 01`                                              | Variable reference  | STR slot 1 (`P$`)             |
| `$04E5`     | `$0CE6` | `3A`                                                 | Statement separator | `:`                           |
| `$04E6`     | `$0CE7` | `A5`                                                 | Keyword             | `IF`                          |
| `$04E7`     | `$0CE8` | `DE`                                                 | Keyword             | `RIGHT$`                      |
| `$04E8`     | `$0CE9` | `28`                                                 | Character           | `"("`                         |
| `$04E9`     | `$0CEA` | `F4 01`                                              | Variable reference  | STR slot 1 (`P$`)             |
| `$04EB`     | `$0CEC` | `2C`                                                 | Character           | `","`                         |
| `$04EC`     | `$0CED` | `EC 09`                                              | 8-bit integer       | 9                             |
| `$04EE`     | `$0CEF` | `29`                                                 | Character           | `")"`                         |
| `$04EF`     | `$0CF0` | `C6`                                                 | Keyword             | `<`                           |
| `$04F0`     | `$0CF1` | `C4`                                                 | Keyword             | `>`                           |
| `$04F1`     | `$0CF2` | `F1 09 45 58 41 4D 50 4C 45 53 2F`                   | String literal      | 9 bytes, `"EXAMPLES/"`        |
| `$04FC`     | `$0CFD` | `B9`                                                 | Keyword             | `THEN`                        |
| `$04FD`     | `$0CFE` | `B0`                                                 | Keyword             | `PRINT`                       |
| `$04FE`     | `$0CFF` | `F4 00`                                              | Variable reference  | STR slot 0 (`D$`)             |
| `$0500`     | `$0D01` | `F1 0F 50 52 45 46 49 58 20 45 58 41 4D 50 4C 45 53` | String literal      | 15 bytes, `"PREFIX EXAMPLES"` |
| `$0511`     | `$0D12` | `3A`                                                 | Statement separator | `:`                           |
| `$0512`     | `$0D13` | `B0`                                                 | Keyword             | `PRINT`                       |
| `$0513`     | `$0D14` | `F4 00`                                              | Variable reference  | STR slot 0 (`D$`)             |
| `$0515`     | `$0D16` | `F1 06 50 52 45 46 49 58`                            | String literal      | 6 bytes, `"PREFIX"`           |
| `$051D`     | `$0D1E` | `3A`                                                 | Statement separator | `:`                           |
| `$051E`     | `$0D1F` | `84`                                                 | Keyword             | `INPUT`                       |
| `$051F`     | `$0D20` | `F4 01`                                              | Variable reference  | STR slot 1 (`P$`)             |
| `$0521`     | `$0D22` | `00`                                                 | Line terminator     | `$00`                         |

### Line 90

| File offset | Address | Bytes      | Field               | Value             |
| ----------- | ------- | ---------- | ------------------- | ----------------- |
| `$0522`     | `$0D23` | `5F 0D`    | Next line           | `$0D5F`           |
| `$0524`     | `$0D25` | `5A 00`    | Line number         | 90                |
| `$0526`     | `$0D27` | `F4 02`    | Variable reference  | STR slot 2 (`V$`) |
| `$0528`     | `$0D29` | `C5`       | Keyword             | `=`               |
| `$0529`     | `$0D2A` | `F1 01 2F` | String literal      | 1 bytes, `"/"`    |
| `$052C`     | `$0D2D` | `3A`       | Statement separator | `:`               |
| `$052D`     | `$0D2E` | `81`       | Keyword             | `FOR`             |
| `$052E`     | `$0D2F` | `F3 01`    | Variable reference  | INT slot 1 (`I%`) |
| `$0530`     | `$0D31` | `C5`       | Keyword             | `=`               |
| `$0531`     | `$0D32` | `EC 02`    | 8-bit integer       | 2                 |
| `$0533`     | `$0D34` | `B6`       | Keyword             | `TO`              |
| `$0534`     | `$0D35` | `D7`       | Keyword             | `LEN`             |
| `$0535`     | `$0D36` | `28`       | Character           | `"("`             |
| `$0536`     | `$0D37` | `F4 01`    | Variable reference  | STR slot 1 (`P$`) |
| `$0538`     | `$0D39` | `29`       | Character           | `")"`             |
| `$0539`     | `$0D3A` | `3A`       | Statement separator | `:`               |
| `$053A`     | `$0D3B` | `A5`       | Keyword             | `IF`              |
| `$053B`     | `$0D3C` | `DF`       | Keyword             | `MID$`            |
| `$053C`     | `$0D3D` | `28`       | Character           | `"("`             |
| `$053D`     | `$0D3E` | `F4 01`    | Variable reference  | STR slot 1 (`P$`) |
| `$053F`     | `$0D40` | `2C`       | Character           | `","`             |
| `$0540`     | `$0D41` | `F3 01`    | Variable reference  | INT slot 1 (`I%`) |
| `$0542`     | `$0D43` | `2C`       | Character           | `","`             |
| `$0543`     | `$0D44` | `EC 01`    | 8-bit integer       | 1                 |
| `$0545`     | `$0D46` | `29`       | Character           | `")"`             |
| `$0546`     | `$0D47` | `C5`       | Keyword             | `=`               |
| `$0547`     | `$0D48` | `F1 01 2F` | String literal      | 1 bytes, `"/"`    |
| `$054A`     | `$0D4B` | `C2`       | Keyword             | `AND`             |
| `$054B`     | `$0D4C` | `F4 02`    | Variable reference  | STR slot 2 (`V$`) |
| `$054D`     | `$0D4E` | `C5`       | Keyword             | `=`               |
| `$054E`     | `$0D4F` | `F1 01 2F` | String literal      | 1 bytes, `"/"`    |
| `$0551`     | `$0D52` | `B9`       | Keyword             | `THEN`            |
| `$0552`     | `$0D53` | `F4 02`    | Variable reference  | STR slot 2 (`V$`) |
| `$0554`     | `$0D55` | `C5`       | Keyword             | `=`               |
| `$0555`     | `$0D56` | `DD`       | Keyword             | `LEFT$`           |
| `$0556`     | `$0D57` | `28`       | Character           | `"("`             |
| `$0557`     | `$0D58` | `F4 01`    | Variable reference  | STR slot 1 (`P$`) |
| `$0559`     | `$0D5A` | `2C`       | Character           | `","`             |
| `$055A`     | `$0D5B` | `F3 01`    | Variable reference  | INT slot 1 (`I%`) |
| `$055C`     | `$0D5D` | `29`       | Character           | `")"`             |
| `$055D`     | `$0D5E` | `00`       | Line terminator     | `$00`             |

### Line 95

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$055E`     | `$0D5F` | `65 0D` | Next line       | `$0D65` |
| `$0560`     | `$0D61` | `5F 00` | Line number     | 95      |
| `$0562`     | `$0D63` | `82`    | Keyword         | `NEXT`  |
| `$0563`     | `$0D64` | `00`    | Line terminator | `$00`   |

### Line 100

| File offset | Address | Bytes         | Field               | Value               |
| ----------- | ------- | ------------- | ------------------- | ------------------- |
| `$0564`     | `$0D65` | `92 0D`       | Next line           | `$0D92`             |
| `$0566`     | `$0D67` | `64 00`       | Line number         | 100                 |
| `$0568`     | `$0D69` | `A8`          | Keyword             | `GOSUB`             |
| `$0569`     | `$0D6A` | `1E 13 E8 03` | Line target         | Line 1000 → `$131E` |
| `$056D`     | `$0D6E` | `3A`          | Statement separator | `:`                 |
| `$056E`     | `$0D6F` | `A8`          | Keyword             | `GOSUB`             |
| `$056F`     | `$0D70` | `E4 13 4C 04` | Line target         | Line 1100 → `$13E4` |
| `$0573`     | `$0D74` | `3A`          | Statement separator | `:`                 |
| `$0574`     | `$0D75` | `F3 00`       | Variable reference  | INT slot 0 (`S%`)   |
| `$0576`     | `$0D77` | `C5`          | Keyword             | `=`                 |
| `$0577`     | `$0D78` | `D6`          | Keyword             | `PEEK`              |
| `$0578`     | `$0D79` | `28`          | Character           | `"("`               |
| `$0579`     | `$0D7A` | `EF CF 03`    | 16-bit integer      | `$3CF`              |
| `$057C`     | `$0D7D` | `29`          | Character           | `")"`               |
| `$057D`     | `$0D7E` | `3A`          | Statement separator | `:`                 |
| `$057E`     | `$0D7F` | `A5`          | Keyword             | `IF`                |
| `$057F`     | `$0D80` | `F3 00`       | Variable reference  | INT slot 0 (`S%`)   |
| `$0581`     | `$0D82` | `C6`          | Keyword             | `<`                 |
| `$0582`     | `$0D83` | `EC 01`       | 8-bit integer       | 1                   |
| `$0584`     | `$0D85` | `C3`          | Keyword             | `OR`                |
| `$0585`     | `$0D86` | `F3 00`       | Variable reference  | INT slot 0 (`S%`)   |
| `$0587`     | `$0D88` | `C4`          | Keyword             | `>`                 |
| `$0588`     | `$0D89` | `F3 02`       | Variable reference  | INT slot 2 (`N%`)   |
| `$058A`     | `$0D8B` | `B9`          | Keyword             | `THEN`              |
| `$058B`     | `$0D8C` | `F3 00`       | Variable reference  | INT slot 0 (`S%`)   |
| `$058D`     | `$0D8E` | `C5`          | Keyword             | `=`                 |
| `$058E`     | `$0D8F` | `EC 01`       | 8-bit integer       | 1                   |
| `$0590`     | `$0D91` | `00`          | Line terminator     | `$00`               |

### Line 110

| File offset | Address | Bytes                        | Field                               | Value         |
| ----------- | ------- | ---------------------------- | ----------------------------------- | ------------- |
| `$0591`     | `$0D92` | `A2 0D`                      | Next line                           | `$0DA2`       |
| `$0593`     | `$0D94` | `6E 00`                      | Line number                         | 110           |
| `$0595`     | `$0D96` | `00`                         | Comment line (the runtime skips it) | `$00`         |
| `$0596`     | `$0D97` | `AA`                         | Keyword                             | `REM`         |
| `$0597`     | `$0D98` | `20 54 48 45 20 4D 45 4E 55` | Comment text                        | `" THE MENU"` |
| `$05A0`     | `$0DA1` | `00`                         | Line terminator                     | `$00`         |

### Line 120

| File offset | Address | Bytes         | Field           | Value              |
| ----------- | ------- | ------------- | --------------- | ------------------ |
| `$05A1`     | `$0DA2` | `AD 0D`       | Next line       | `$0DAD`            |
| `$05A3`     | `$0DA4` | `78 00`       | Line number     | 120                |
| `$05A5`     | `$0DA6` | `A1`          | Keyword         | `ONERR`            |
| `$05A6`     | `$0DA7` | `A4`          | Keyword         | `GOTO`             |
| `$05A7`     | `$0DA8` | `50 12 84 03` | Line target     | Line 900 → `$1250` |
| `$05AB`     | `$0DAC` | `00`          | Line terminator | `$00`              |

### Line 130

| File offset | Address | Bytes                              | Field                                 | Value     |
| ----------- | ------- | ---------------------------------- | ------------------------------------- | --------- |
| `$05AC`     | `$0DAD` | `C2 0D`                            | Next line                             | `$0DC2`   |
| `$05AE`     | `$0DAF` | `82 00`                            | Line number                           | 130       |
| `$05B0`     | `$0DB1` | `88`                               | Keyword                               | `TEXT`    |
| `$05B1`     | `$0DB2` | `3A`                               | Statement separator                   | `:`       |
| `$05B2`     | `$0DB3` | `A7`                               | Keyword                               | `&`       |
| `$05B3`     | `$0DB4` | `30 2C 30 2C 31 35 2C 30 2C 22 22` | Ampersand arguments (original tokens) | See bytes |
| `$05BE`     | `$0DBF` | `3A`                               | Statement separator                   | `:`       |
| `$05BF`     | `$0DC0` | `96`                               | Keyword                               | `HOME`    |
| `$05C0`     | `$0DC1` | `00`                               | Line terminator                       | `$00`     |

### Line 135

| File offset | Address | Bytes                                                                                                               | Field                                 | Value     |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------- | ------------------------------------- | --------- |
| `$05C1`     | `$0DC2` | `EE 0D`                                                                                                             | Next line                             | `$0DEE`   |
| `$05C3`     | `$0DC4` | `87 00`                                                                                                             | Line number                           | 135       |
| `$05C5`     | `$0DC6` | `A7`                                                                                                                | Keyword                               | `&`       |
| `$05C6`     | `$0DC7` | `30 2C 30 2C 54 42 25 2C 34 30 2C 22 20 56 4D 36 35 30 32 20 2F 2F 65 3A 20 74 68 65 20 65 78 61 6D 70 6C 65 73 22` | Ampersand arguments (original tokens) | See bytes |
| `$05EC`     | `$0DED` | `00`                                                                                                                | Line terminator                       | `$00`     |

### Line 160

| File offset | Address | Bytes                                                                                                                        | Field               | Value                                                 |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | ------------------- | ----------------------------------------------------- |
| `$05ED`     | `$0DEE` | `2D 0E`                                                                                                                      | Next line           | `$0E2D`                                               |
| `$05EF`     | `$0DF0` | `A0 00`                                                                                                                      | Line number         | 160                                                   |
| `$05F1`     | `$0DF2` | `A5`                                                                                                                         | Keyword             | `IF`                                                  |
| `$05F2`     | `$0DF3` | `F3 04`                                                                                                                      | Variable reference  | INT slot 4 (`SL%`)                                    |
| `$05F4`     | `$0DF5` | `C5`                                                                                                                         | Keyword             | `=`                                                   |
| `$05F5`     | `$0DF6` | `EC 00`                                                                                                                      | 8-bit integer       | 0                                                     |
| `$05F7`     | `$0DF8` | `B9`                                                                                                                         | Keyword             | `THEN`                                                |
| `$05F8`     | `$0DF9` | `9E`                                                                                                                         | Keyword             | `VTAB`                                                |
| `$05F9`     | `$0DFA` | `EC 17`                                                                                                                      | 8-bit integer       | 23                                                    |
| `$05FB`     | `$0DFC` | `3A`                                                                                                                         | Statement separator | `:`                                                   |
| `$05FC`     | `$0DFD` | `95`                                                                                                                         | Keyword             | `HTAB`                                                |
| `$05FD`     | `$0DFE` | `EC 01`                                                                                                                      | 8-bit integer       | 1                                                     |
| `$05FF`     | `$0E00` | `3A`                                                                                                                         | Statement separator | `:`                                                   |
| `$0600`     | `$0E01` | `B0`                                                                                                                         | Keyword             | `PRINT`                                               |
| `$0601`     | `$0E02` | `F1 27 4E 6F 20 76 69 64 65 6F 20 63 61 72 64 3A 20 6F 6E 6C 79 20 49 4D 55 2E 54 49 4D 45 52 2C 20 50 4C 41 59 2E 4D 4F 44` | String literal      | 39 bytes, `"No video card: only IMU.TIMER, PLAY.MOD"` |
| `$062A`     | `$0E2B` | `3B`                                                                                                                         | Character           | `";"`                                                 |
| `$062B`     | `$0E2C` | `00`                                                                                                                         | Line terminator     | `$00`                                                 |

### Line 170

| File offset | Address | Bytes                                                                                                                                                            | Field                                 | Value     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------- | --------- |
| `$062C`     | `$0E2D` | `68 0E`                                                                                                                                                          | Next line                             | `$0E68`   |
| `$062E`     | `$0E2F` | `AA 00`                                                                                                                                                          | Line number                           | 170       |
| `$0630`     | `$0E31` | `A7`                                                                                                                                                             | Keyword                               | `&`       |
| `$0631`     | `$0E32` | `32 33 2C 30 2C 4B 42 25 2C 34 30 2C 22 20 41 72 72 6F 77 73 3A 20 63 68 6F 6F 73 65 20 20 52 65 74 75 72 6E 3A 20 72 75 6E 20 20 45 73 63 3A 20 71 75 69 74 22` | Ampersand arguments (original tokens) | See bytes |
| `$0666`     | `$0E67` | `00`                                                                                                                                                             | Line terminator                       | `$00`     |

### Line 180

| File offset | Address | Bytes                                                                                                                                                                                                                                                                                                                                                                                                                           | Field                                 | Value                                                                                                                                          |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------- |
| `$0667`     | `$0E68` | `FF 0E`                                                                                                                                                                                                                                                                                                                                                                                                                         | Next line                             | `$0EFF`                                                                                                                                        |
| `$0669`     | `$0E6A` | `B4 00`                                                                                                                                                                                                                                                                                                                                                                                                                         | Line number                           | 180                                                                                                                                            |
| `$066B`     | `$0E6C` | `A7`                                                                                                                                                                                                                                                                                                                                                                                                                            | Keyword                               | `&`                                                                                                                                            |
| `$066C`     | `$0E6D` | `4D 53 25 2C 30`                                                                                                                                                                                                                                                                                                                                                                                                                | Ampersand arguments (original tokens) | See bytes                                                                                                                                      |
| `$0671`     | `$0E72` | `3A`                                                                                                                                                                                                                                                                                                                                                                                                                            | Statement separator                   | `:`                                                                                                                                            |
| `$0672`     | `$0E73` | `AA`                                                                                                                                                                                                                                                                                                                                                                                                                            | Keyword                               | `REM`                                                                                                                                          |
| `$0673`     | `$0E74` | `20 54 48 45 20 57 49 4E 44 4F 57 20 4F 46 20 31 37 20 52 4F 57 53 20 4F 4E 20 54 48 45 20 45 4E 54 52 49 45 53 2C 20 53 27 53 20 44 45 53 43 52 49 50 54 49 4F 4E 2C 20 54 48 45 20 43 55 52 53 4F 52 20 4F 4E 20 53 20 28 4D 45 4E 55 2E 46 58 20 52 45 41 44 53 20 46 24 2C 20 54 24 2C 20 4C 24 3B 20 49 54 20 53 43 52 4F 4C 4C 53 20 42 59 20 49 54 53 45 4C 46 20 57 49 54 48 20 4D 4F 52 45 20 54 48 41 4E 20 31 37 29` | Comment text                          | `" THE WINDOW OF 17 ROWS ON THE ENTRIES, S'S DESCRIPTION, THE CURSOR ON S (MENU.FX READS F$, T$, L$; IT SCROLLS BY ITSELF WITH MORE THAN 17)"` |
| `$06FD`     | `$0EFE` | `00`                                                                                                                                                                                                                                                                                                                                                                                                                            | Line terminator                       | `$00`                                                                                                                                          |

### Line 200

| File offset | Address | Bytes                                                                                                                                                                     | Field                               | Value                                                        |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------- | ------------------------------------------------------------ |
| `$06FE`     | `$0EFF` | `3E 0F`                                                                                                                                                                   | Next line                           | `$0F3E`                                                      |
| `$0700`     | `$0F01` | `C8 00`                                                                                                                                                                   | Line number                         | 200                                                          |
| `$0702`     | `$0F03` | `00`                                                                                                                                                                      | Comment line (the runtime skips it) | `$00`                                                        |
| `$0703`     | `$0F04` | `AA`                                                                                                                                                                      | Keyword                             | `REM`                                                        |
| `$0704`     | `$0F05` | `20 54 48 45 20 4B 45 59 53 3A 20 55 50 20 2F 20 4C 45 46 54 20 54 48 45 20 50 52 45 56 49 4F 55 53 2C 20 44 4F 57 4E 20 2F 20 52 49 47 48 54 20 54 48 45 20 4E 45 58 54` | Comment text                        | `" THE KEYS: UP / LEFT THE PREVIOUS, DOWN / RIGHT THE NEXT"` |
| `$073C`     | `$0F3D` | `00`                                                                                                                                                                      | Line terminator                     | `$00`                                                        |

### Line 210

| File offset | Address | Bytes   | Field               | Value             |
| ----------- | ------- | ------- | ------------------- | ----------------- |
| `$073D`     | `$0F3E` | `55 0F` | Next line           | `$0F55`           |
| `$073F`     | `$0F40` | `D2 00` | Line number         | 210               |
| `$0741`     | `$0F42` | `B3`    | Keyword             | `GET`             |
| `$0742`     | `$0F43` | `F4 03` | Variable reference  | STR slot 3 (`K$`) |
| `$0744`     | `$0F45` | `3A`    | Statement separator | `:`               |
| `$0745`     | `$0F46` | `F3 03` | Variable reference  | INT slot 3 (`K%`) |
| `$0747`     | `$0F48` | `C5`    | Keyword             | `=`               |
| `$0748`     | `$0F49` | `DA`    | Keyword             | `ASC`             |
| `$0749`     | `$0F4A` | `28`    | Character           | `"("`             |
| `$074A`     | `$0F4B` | `F4 03` | Variable reference  | STR slot 3 (`K$`) |
| `$074C`     | `$0F4D` | `29`    | Character           | `")"`             |
| `$074D`     | `$0F4E` | `3A`    | Statement separator | `:`               |
| `$074E`     | `$0F4F` | `F3 06` | Variable reference  | INT slot 6 (`O%`) |
| `$0750`     | `$0F51` | `C5`    | Keyword             | `=`               |
| `$0751`     | `$0F52` | `F3 00` | Variable reference  | INT slot 0 (`S%`) |
| `$0753`     | `$0F54` | `00`    | Line terminator     | `$00`             |

### Line 220

| File offset | Address | Bytes   | Field               | Value             |
| ----------- | ------- | ------- | ------------------- | ----------------- |
| `$0754`     | `$0F55` | `7C 0F` | Next line           | `$0F7C`           |
| `$0756`     | `$0F57` | `DC 00` | Line number         | 220               |
| `$0758`     | `$0F59` | `A5`    | Keyword             | `IF`              |
| `$0759`     | `$0F5A` | `F3 03` | Variable reference  | INT slot 3 (`K%`) |
| `$075B`     | `$0F5C` | `C5`    | Keyword             | `=`               |
| `$075C`     | `$0F5D` | `EC 0B` | 8-bit integer       | 11                |
| `$075E`     | `$0F5F` | `C3`    | Keyword             | `OR`              |
| `$075F`     | `$0F60` | `F3 03` | Variable reference  | INT slot 3 (`K%`) |
| `$0761`     | `$0F62` | `C5`    | Keyword             | `=`               |
| `$0762`     | `$0F63` | `EC 08` | 8-bit integer       | 8                 |
| `$0764`     | `$0F65` | `B9`    | Keyword             | `THEN`            |
| `$0765`     | `$0F66` | `F3 00` | Variable reference  | INT slot 0 (`S%`) |
| `$0767`     | `$0F68` | `C5`    | Keyword             | `=`               |
| `$0768`     | `$0F69` | `F3 00` | Variable reference  | INT slot 0 (`S%`) |
| `$076A`     | `$0F6B` | `BE`    | Keyword             | `-`               |
| `$076B`     | `$0F6C` | `EC 01` | 8-bit integer       | 1                 |
| `$076D`     | `$0F6E` | `3A`    | Statement separator | `:`               |
| `$076E`     | `$0F6F` | `A5`    | Keyword             | `IF`              |
| `$076F`     | `$0F70` | `F3 00` | Variable reference  | INT slot 0 (`S%`) |
| `$0771`     | `$0F72` | `C6`    | Keyword             | `<`               |
| `$0772`     | `$0F73` | `EC 01` | 8-bit integer       | 1                 |
| `$0774`     | `$0F75` | `B9`    | Keyword             | `THEN`            |
| `$0775`     | `$0F76` | `F3 00` | Variable reference  | INT slot 0 (`S%`) |
| `$0777`     | `$0F78` | `C5`    | Keyword             | `=`               |
| `$0778`     | `$0F79` | `F3 02` | Variable reference  | INT slot 2 (`N%`) |
| `$077A`     | `$0F7B` | `00`    | Line terminator     | `$00`             |

### Line 230

| File offset | Address | Bytes   | Field               | Value             |
| ----------- | ------- | ------- | ------------------- | ----------------- |
| `$077B`     | `$0F7C` | `A3 0F` | Next line           | `$0FA3`           |
| `$077D`     | `$0F7E` | `E6 00` | Line number         | 230               |
| `$077F`     | `$0F80` | `A5`    | Keyword             | `IF`              |
| `$0780`     | `$0F81` | `F3 03` | Variable reference  | INT slot 3 (`K%`) |
| `$0782`     | `$0F83` | `C5`    | Keyword             | `=`               |
| `$0783`     | `$0F84` | `EC 0A` | 8-bit integer       | 10                |
| `$0785`     | `$0F86` | `C3`    | Keyword             | `OR`              |
| `$0786`     | `$0F87` | `F3 03` | Variable reference  | INT slot 3 (`K%`) |
| `$0788`     | `$0F89` | `C5`    | Keyword             | `=`               |
| `$0789`     | `$0F8A` | `EC 15` | 8-bit integer       | 21                |
| `$078B`     | `$0F8C` | `B9`    | Keyword             | `THEN`            |
| `$078C`     | `$0F8D` | `F3 00` | Variable reference  | INT slot 0 (`S%`) |
| `$078E`     | `$0F8F` | `C5`    | Keyword             | `=`               |
| `$078F`     | `$0F90` | `F3 00` | Variable reference  | INT slot 0 (`S%`) |
| `$0791`     | `$0F92` | `BD`    | Keyword             | `+`               |
| `$0792`     | `$0F93` | `EC 01` | 8-bit integer       | 1                 |
| `$0794`     | `$0F95` | `3A`    | Statement separator | `:`               |
| `$0795`     | `$0F96` | `A5`    | Keyword             | `IF`              |
| `$0796`     | `$0F97` | `F3 00` | Variable reference  | INT slot 0 (`S%`) |
| `$0798`     | `$0F99` | `C4`    | Keyword             | `>`               |
| `$0799`     | `$0F9A` | `F3 02` | Variable reference  | INT slot 2 (`N%`) |
| `$079B`     | `$0F9C` | `B9`    | Keyword             | `THEN`            |
| `$079C`     | `$0F9D` | `F3 00` | Variable reference  | INT slot 0 (`S%`) |
| `$079E`     | `$0F9F` | `C5`    | Keyword             | `=`               |
| `$079F`     | `$0FA0` | `EC 01` | 8-bit integer       | 1                 |
| `$07A1`     | `$0FA2` | `00`    | Line terminator     | `$00`             |

### Line 240

| File offset | Address | Bytes         | Field              | Value              |
| ----------- | ------- | ------------- | ------------------ | ------------------ |
| `$07A2`     | `$0FA3` | `B4 0F`       | Next line          | `$0FB4`            |
| `$07A4`     | `$0FA5` | `F0 00`       | Line number        | 240                |
| `$07A6`     | `$0FA7` | `A5`          | Keyword            | `IF`               |
| `$07A7`     | `$0FA8` | `F3 03`       | Variable reference | INT slot 3 (`K%`)  |
| `$07A9`     | `$0FAA` | `C5`          | Keyword            | `=`                |
| `$07AA`     | `$0FAB` | `EC 0D`       | 8-bit integer      | 13                 |
| `$07AC`     | `$0FAD` | `B9`          | Keyword            | `THEN`             |
| `$07AD`     | `$0FAE` | `A4`          | Keyword            | `GOTO`             |
| `$07AE`     | `$0FAF` | `00 10 F4 01` | Line target        | Line 500 → `$1000` |
| `$07B2`     | `$0FB3` | `00`          | Line terminator    | `$00`              |

### Line 250

| File offset | Address | Bytes         | Field              | Value              |
| ----------- | ------- | ------------- | ------------------ | ------------------ |
| `$07B3`     | `$0FB4` | `C5 0F`       | Next line          | `$0FC5`            |
| `$07B5`     | `$0FB6` | `FA 00`       | Line number        | 250                |
| `$07B7`     | `$0FB8` | `A5`          | Keyword            | `IF`               |
| `$07B8`     | `$0FB9` | `F3 03`       | Variable reference | INT slot 3 (`K%`)  |
| `$07BA`     | `$0FBB` | `C5`          | Keyword            | `=`                |
| `$07BB`     | `$0FBC` | `EC 1B`       | 8-bit integer      | 27                 |
| `$07BD`     | `$0FBE` | `B9`          | Keyword            | `THEN`             |
| `$07BE`     | `$0FBF` | `A4`          | Keyword            | `GOTO`             |
| `$07BF`     | `$0FC0` | `E3 0F 18 01` | Line target        | Line 280 → `$0FE3` |
| `$07C3`     | `$0FC4` | `00`          | Line terminator    | `$00`              |

### Line 260

| File offset | Address | Bytes               | Field                                 | Value             |
| ----------- | ------- | ------------------- | ------------------------------------- | ----------------- |
| `$07C4`     | `$0FC5` | `D9 0F`             | Next line                             | `$0FD9`           |
| `$07C6`     | `$0FC7` | `04 01`             | Line number                           | 260               |
| `$07C8`     | `$0FC9` | `A5`                | Keyword                               | `IF`              |
| `$07C9`     | `$0FCA` | `F3 00`             | Variable reference                    | INT slot 0 (`S%`) |
| `$07CB`     | `$0FCC` | `C6`                | Keyword                               | `<`               |
| `$07CC`     | `$0FCD` | `C4`                | Keyword                               | `>`               |
| `$07CD`     | `$0FCE` | `F3 06`             | Variable reference                    | INT slot 6 (`O%`) |
| `$07CF`     | `$0FD0` | `B9`                | Keyword                               | `THEN`            |
| `$07D0`     | `$0FD1` | `A7`                | Keyword                               | `&`               |
| `$07D1`     | `$0FD2` | `4D 53 25 2C 4F 25` | Ampersand arguments (original tokens) | See bytes         |
| `$07D7`     | `$0FD8` | `00`                | Line terminator                       | `$00`             |

### Line 270

| File offset | Address | Bytes         | Field           | Value              |
| ----------- | ------- | ------------- | --------------- | ------------------ |
| `$07D8`     | `$0FD9` | `E3 0F`       | Next line       | `$0FE3`            |
| `$07DA`     | `$0FDB` | `0E 01`       | Line number     | 270                |
| `$07DC`     | `$0FDD` | `A4`          | Keyword         | `GOTO`             |
| `$07DD`     | `$0FDE` | `3E 0F D2 00` | Line target     | Line 210 → `$0F3E` |
| `$07E1`     | `$0FE2` | `00`          | Line terminator | `$00`              |

### Line 280

| File offset | Address | Bytes      | Field               | Value              |
| ----------- | ------- | ---------- | ------------------- | ------------------ |
| `$07E2`     | `$0FE3` | `00 10`    | Next line           | `$1000`            |
| `$07E4`     | `$0FE5` | `18 01`    | Line number         | 280                |
| `$07E6`     | `$0FE7` | `AF`       | Keyword             | `POKE`             |
| `$07E7`     | `$0FE8` | `EF CF 03` | 16-bit integer      | `$3CF`             |
| `$07EA`     | `$0FEB` | `2C`       | Character           | `","`              |
| `$07EB`     | `$0FEC` | `F3 00`    | Variable reference  | INT slot 0 (`S%`)  |
| `$07ED`     | `$0FEE` | `3A`       | Statement separator | `:`                |
| `$07EE`     | `$0FEF` | `AF`       | Keyword             | `POKE`             |
| `$07EF`     | `$0FF0` | `EF 0E C0` | 16-bit integer      | `$C00E`            |
| `$07F2`     | `$0FF3` | `2C`       | Character           | `","`              |
| `$07F3`     | `$0FF4` | `EC 00`    | 8-bit integer       | 0                  |
| `$07F5`     | `$0FF6` | `3A`       | Statement separator | `:`                |
| `$07F6`     | `$0FF7` | `B0`       | Keyword             | `PRINT`            |
| `$07F7`     | `$0FF8` | `F4 04`    | Variable reference  | STR slot 4 (`CR$`) |
| `$07F9`     | `$0FFA` | `3B`       | Character           | `";"`              |
| `$07FA`     | `$0FFB` | `3A`       | Statement separator | `:`                |
| `$07FB`     | `$0FFC` | `96`       | Keyword             | `HOME`             |
| `$07FC`     | `$0FFD` | `3A`       | Statement separator | `:`                |
| `$07FD`     | `$0FFE` | `80`       | Keyword             | `END`              |
| `$07FE`     | `$0FFF` | `00`       | Line terminator     | `$00`              |

### Line 500

| File offset | Address | Bytes                                                                                                                                                                                                                                                                                                                                                               | Field                               | Value                                                                                                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------- | -------------------------------------------------------------------------------------------------------------------------- |
| `$07FF`     | `$1000` | `7D 10`                                                                                                                                                                                                                                                                                                                                                             | Next line                           | `$107D`                                                                                                                    |
| `$0801`     | `$1002` | `F4 01`                                                                                                                                                                                                                                                                                                                                                             | Line number                         | 500                                                                                                                        |
| `$0803`     | `$1004` | `00`                                                                                                                                                                                                                                                                                                                                                                | Comment line (the runtime skips it) | `$00`                                                                                                                      |
| `$0804`     | `$1005` | `AA`                                                                                                                                                                                                                                                                                                                                                                | Keyword                             | `REM`                                                                                                                      |
| `$0805`     | `$1006` | `20 52 55 4E 20 49 54 2E 20 4B 28 53 29 3A 20 30 20 41 20 42 49 4E 41 52 59 2C 20 31 20 41 20 42 41 53 49 43 20 50 52 4F 47 52 41 4D 20 28 54 48 45 20 50 52 45 46 49 58 20 54 48 45 20 52 4F 4F 54 3A 20 52 55 4E 20 44 45 4D 4F 20 41 54 20 49 54 53 20 50 52 4F 4D 50 54 29 2C 20 32 20 4F 4E 45 20 41 54 20 54 48 45 20 56 4F 4C 55 4D 45 27 53 20 52 4F 4F 54` | Comment text                        | `" RUN IT. K(S): 0 A BINARY, 1 A BASIC PROGRAM (THE PREFIX THE ROOT: RUN DEMO AT ITS PROMPT), 2 ONE AT THE VOLUME'S ROOT"` |
| `$087B`     | `$107C` | `00`                                                                                                                                                                                                                                                                                                                                                                | Line terminator                     | `$00`                                                                                                                      |

### Line 510

| File offset | Address | Bytes                                                                                                                                                   | Field               | Value                                                  |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------- | ------------------------------------------------------ |
| `$087C`     | `$107D` | `E5 10`                                                                                                                                                 | Next line           | `$10E5`                                                |
| `$087E`     | `$107F` | `FE 01`                                                                                                                                                 | Line number         | 510                                                    |
| `$0880`     | `$1081` | `AF`                                                                                                                                                    | Keyword             | `POKE`                                                 |
| `$0881`     | `$1082` | `EF CF 03`                                                                                                                                              | 16-bit integer      | `$3CF`                                                 |
| `$0884`     | `$1085` | `2C`                                                                                                                                                    | Character           | `","`                                                  |
| `$0885`     | `$1086` | `F3 00`                                                                                                                                                 | Variable reference  | INT slot 0 (`S%`)                                      |
| `$0887`     | `$1088` | `3A`                                                                                                                                                    | Statement separator | `:`                                                    |
| `$0888`     | `$1089` | `AF`                                                                                                                                                    | Keyword             | `POKE`                                                 |
| `$0889`     | `$108A` | `EF 0E C0`                                                                                                                                              | 16-bit integer      | `$C00E`                                                |
| `$088C`     | `$108D` | `2C`                                                                                                                                                    | Character           | `","`                                                  |
| `$088D`     | `$108E` | `EC 00`                                                                                                                                                 | 8-bit integer       | 0                                                      |
| `$088F`     | `$1090` | `3A`                                                                                                                                                    | Statement separator | `:`                                                    |
| `$0890`     | `$1091` | `B0`                                                                                                                                                    | Keyword             | `PRINT`                                                |
| `$0891`     | `$1092` | `F4 04`                                                                                                                                                 | Variable reference  | STR slot 4 (`CR$`)                                     |
| `$0893`     | `$1094` | `3B`                                                                                                                                                    | Character           | `";"`                                                  |
| `$0894`     | `$1095` | `3A`                                                                                                                                                    | Statement separator | `:`                                                    |
| `$0895`     | `$1096` | `88`                                                                                                                                                    | Keyword             | `TEXT`                                                 |
| `$0896`     | `$1097` | `3A`                                                                                                                                                    | Statement separator | `:`                                                    |
| `$0897`     | `$1098` | `A5`                                                                                                                                                    | Keyword             | `IF`                                                   |
| `$0898`     | `$1099` | `F7 00`                                                                                                                                                 | Variable reference  | STR array slot 0 (`F$`)                                |
| `$089A`     | `$109B` | `28`                                                                                                                                                    | Character           | `"("`                                                  |
| `$089B`     | `$109C` | `F3 00`                                                                                                                                                 | Variable reference  | INT slot 0 (`S%`)                                      |
| `$089D`     | `$109E` | `29`                                                                                                                                                    | Character           | `")"`                                                  |
| `$089E`     | `$109F` | `C6`                                                                                                                                                    | Keyword             | `<`                                                    |
| `$089F`     | `$10A0` | `C4`                                                                                                                                                    | Keyword             | `>`                                                    |
| `$08A0`     | `$10A1` | `F1 0B 53 43 52 4F 4C 4C 2E 54 45 58 54`                                                                                                                | String literal      | 11 bytes, `"SCROLL.TEXT"`                              |
| `$08AD`     | `$10AE` | `B9`                                                                                                                                                    | Keyword             | `THEN`                                                 |
| `$08AE`     | `$10AF` | `96`                                                                                                                                                    | Keyword             | `HOME`                                                 |
| `$08AF`     | `$10B0` | `3A`                                                                                                                                                    | Statement separator | `:`                                                    |
| `$08B0`     | `$10B1` | `AA`                                                                                                                                                    | Keyword             | `REM`                                                  |
| `$08B1`     | `$10B2` | `20 53 43 52 4F 4C 4C 2E 54 45 58 54 20 53 43 52 4F 4C 4C 53 20 54 48 45 20 53 43 52 45 45 4E 20 41 53 20 49 54 20 49 53 3A 20 54 48 45 20 4D 45 4E 55` | Comment text        | `" SCROLL.TEXT SCROLLS THE SCREEN AS IT IS: THE MENU"` |
| `$08E3`     | `$10E4` | `00`                                                                                                                                                    | Line terminator     | `$00`                                                  |

### Line 515

| File offset | Address | Bytes                                             | Field               | Value                        |
| ----------- | ------- | ------------------------------------------------- | ------------------- | ---------------------------- |
| `$08E4`     | `$10E5` | `1D 11`                                           | Next line           | `$111D`                      |
| `$08E6`     | `$10E7` | `03 02`                                           | Line number         | 515                          |
| `$08E8`     | `$10E9` | `A5`                                              | Keyword             | `IF`                         |
| `$08E9`     | `$10EA` | `F7 00`                                           | Variable reference  | STR array slot 0 (`F$`)      |
| `$08EB`     | `$10EC` | `28`                                              | Character           | `"("`                        |
| `$08EC`     | `$10ED` | `F3 00`                                           | Variable reference  | INT slot 0 (`S%`)            |
| `$08EE`     | `$10EF` | `29`                                              | Character           | `")"`                        |
| `$08EF`     | `$10F0` | `C5`                                              | Keyword             | `=`                          |
| `$08F0`     | `$10F1` | `F1 05 49 4E 54 52 4F`                            | String literal      | 5 bytes, `"INTRO"`           |
| `$08F7`     | `$10F8` | `C2`                                              | Keyword             | `AND`                        |
| `$08F8`     | `$10F9` | `D6`                                              | Keyword             | `PEEK`                       |
| `$08F9`     | `$10FA` | `28`                                              | Character           | `"("`                        |
| `$08FA`     | `$10FB` | `EF 16 C0`                                        | 16-bit integer      | `$C016`                      |
| `$08FD`     | `$10FE` | `29`                                              | Character           | `")"`                        |
| `$08FE`     | `$10FF` | `C4`                                              | Keyword             | `>`                          |
| `$08FF`     | `$1100` | `EC 7F`                                           | 8-bit integer       | 127                          |
| `$0901`     | `$1102` | `B9`                                              | Keyword             | `THEN`                       |
| `$0902`     | `$1103` | `B0`                                              | Keyword             | `PRINT`                      |
| `$0903`     | `$1104` | `F4 00`                                           | Variable reference  | STR slot 0 (`D$`)            |
| `$0905`     | `$1106` | `F1 0E 52 55 4E 20 49 4E 54 52 4F 2E 46 41 53 54` | String literal      | 14 bytes, `"RUN INTRO.FAST"` |
| `$0915`     | `$1116` | `3A`                                              | Statement separator | `:`                          |
| `$0916`     | `$1117` | `A4`                                              | Keyword             | `GOTO`                       |
| `$0917`     | `$1118` | `38 12 30 02`                                     | Line target         | Line 560 → `$1238`           |
| `$091B`     | `$111C` | `00`                                              | Line terminator     | `$00`                        |

### Line 520

| File offset | Address | Bytes                                          | Field               | Value                       |
| ----------- | ------- | ---------------------------------------------- | ------------------- | --------------------------- |
| `$091C`     | `$111D` | `54 11`                                        | Next line           | `$1154`                     |
| `$091E`     | `$111F` | `08 02`                                        | Line number         | 520                         |
| `$0920`     | `$1121` | `A5`                                           | Keyword             | `IF`                        |
| `$0921`     | `$1122` | `F6 00`                                        | Variable reference  | INT array slot 0 (`K%`)     |
| `$0923`     | `$1124` | `28`                                           | Character           | `"("`                       |
| `$0924`     | `$1125` | `F3 00`                                        | Variable reference  | INT slot 0 (`S%`)           |
| `$0926`     | `$1127` | `29`                                           | Character           | `")"`                       |
| `$0927`     | `$1128` | `C5`                                           | Keyword             | `=`                         |
| `$0928`     | `$1129` | `EC 01`                                        | 8-bit integer       | 1                           |
| `$092A`     | `$112B` | `B9`                                           | Keyword             | `THEN`                      |
| `$092B`     | `$112C` | `B0`                                           | Keyword             | `PRINT`                     |
| `$092C`     | `$112D` | `F4 00`                                        | Variable reference  | STR slot 0 (`D$`)           |
| `$092E`     | `$112F` | `F1 07 50 52 45 46 49 58 20`                   | String literal      | 7 bytes, `"PREFIX "`        |
| `$0937`     | `$1138` | `F4 02`                                        | Variable reference  | STR slot 2 (`V$`)           |
| `$0939`     | `$113A` | `3A`                                           | Statement separator | `:`                         |
| `$093A`     | `$113B` | `B0`                                           | Keyword             | `PRINT`                     |
| `$093B`     | `$113C` | `F4 00`                                        | Variable reference  | STR slot 0 (`D$`)           |
| `$093D`     | `$113E` | `F1 0D 52 55 4E 20 45 58 41 4D 50 4C 45 53 2F` | String literal      | 13 bytes, `"RUN EXAMPLES/"` |
| `$094C`     | `$114D` | `F7 00`                                        | Variable reference  | STR array slot 0 (`F$`)     |
| `$094E`     | `$114F` | `28`                                           | Character           | `"("`                       |
| `$094F`     | `$1150` | `F3 00`                                        | Variable reference  | INT slot 0 (`S%`)           |
| `$0951`     | `$1152` | `29`                                           | Character           | `")"`                       |
| `$0952`     | `$1153` | `00`                                           | Line terminator     | `$00`                       |

### Line 525

| File offset | Address | Bytes                                                      | Field               | Value                           |
| ----------- | ------- | ---------------------------------------------------------- | ------------------- | ------------------------------- |
| `$0953`     | `$1154` | `A1 11`                                                    | Next line           | `$11A1`                         |
| `$0955`     | `$1156` | `0D 02`                                                    | Line number         | 525                             |
| `$0957`     | `$1158` | `A5`                                                       | Keyword             | `IF`                            |
| `$0958`     | `$1159` | `F7 00`                                                    | Variable reference  | STR array slot 0 (`F$`)         |
| `$095A`     | `$115B` | `28`                                                       | Character           | `"("`                           |
| `$095B`     | `$115C` | `F3 00`                                                    | Variable reference  | INT slot 0 (`S%`)               |
| `$095D`     | `$115E` | `29`                                                       | Character           | `")"`                           |
| `$095E`     | `$115F` | `C5`                                                       | Keyword             | `=`                             |
| `$095F`     | `$1160` | `F1 08 50 4C 41 59 2E 4D 4F 44`                            | String literal      | 8 bytes, `"PLAY.MOD"`           |
| `$0969`     | `$116A` | `C2`                                                       | Keyword             | `AND`                           |
| `$096A`     | `$116B` | `D6`                                                       | Keyword             | `PEEK`                          |
| `$096B`     | `$116C` | `28`                                                       | Character           | `"("`                           |
| `$096C`     | `$116D` | `EF 16 C0`                                                 | 16-bit integer      | `$C016`                         |
| `$096F`     | `$1170` | `29`                                                       | Character           | `")"`                           |
| `$0970`     | `$1171` | `C4`                                                       | Keyword             | `>`                             |
| `$0971`     | `$1172` | `EC 7F`                                                    | 8-bit integer       | 127                             |
| `$0973`     | `$1174` | `B9`                                                       | Keyword             | `THEN`                          |
| `$0974`     | `$1175` | `B0`                                                       | Keyword             | `PRINT`                         |
| `$0975`     | `$1176` | `F4 00`                                                    | Variable reference  | STR slot 0 (`D$`)               |
| `$0977`     | `$1178` | `F1 07 50 52 45 46 49 58 20`                               | String literal      | 7 bytes, `"PREFIX "`            |
| `$0980`     | `$1181` | `F4 02`                                                    | Variable reference  | STR slot 2 (`V$`)               |
| `$0982`     | `$1183` | `3A`                                                       | Statement separator | `:`                             |
| `$0983`     | `$1184` | `B0`                                                       | Keyword             | `PRINT`                         |
| `$0984`     | `$1185` | `F4 00`                                                    | Variable reference  | STR slot 0 (`D$`)               |
| `$0986`     | `$1187` | `F1 11 52 55 4E 20 50 4C 41 59 2E 4D 4F 44 2E 46 41 53 54` | String literal      | 17 bytes, `"RUN PLAY.MOD.FAST"` |
| `$0999`     | `$119A` | `3A`                                                       | Statement separator | `:`                             |
| `$099A`     | `$119B` | `A4`                                                       | Keyword             | `GOTO`                          |
| `$099B`     | `$119C` | `38 12 30 02`                                              | Line target         | Line 560 → `$1238`              |
| `$099F`     | `$11A0` | `00`                                                       | Line terminator     | `$00`                           |

### Line 530

| File offset | Address | Bytes                        | Field               | Value                   |
| ----------- | ------- | ---------------------------- | ------------------- | ----------------------- |
| `$09A0`     | `$11A1` | `CF 11`                      | Next line           | `$11CF`                 |
| `$09A2`     | `$11A3` | `12 02`                      | Line number         | 530                     |
| `$09A4`     | `$11A5` | `A5`                         | Keyword             | `IF`                    |
| `$09A5`     | `$11A6` | `F6 00`                      | Variable reference  | INT array slot 0 (`K%`) |
| `$09A7`     | `$11A8` | `28`                         | Character           | `"("`                   |
| `$09A8`     | `$11A9` | `F3 00`                      | Variable reference  | INT slot 0 (`S%`)       |
| `$09AA`     | `$11AB` | `29`                         | Character           | `")"`                   |
| `$09AB`     | `$11AC` | `C5`                         | Keyword             | `=`                     |
| `$09AC`     | `$11AD` | `EC 02`                      | 8-bit integer       | 2                       |
| `$09AE`     | `$11AF` | `B9`                         | Keyword             | `THEN`                  |
| `$09AF`     | `$11B0` | `B0`                         | Keyword             | `PRINT`                 |
| `$09B0`     | `$11B1` | `F4 00`                      | Variable reference  | STR slot 0 (`D$`)       |
| `$09B2`     | `$11B3` | `F1 07 50 52 45 46 49 58 20` | String literal      | 7 bytes, `"PREFIX "`    |
| `$09BB`     | `$11BC` | `F4 02`                      | Variable reference  | STR slot 2 (`V$`)       |
| `$09BD`     | `$11BE` | `3A`                         | Statement separator | `:`                     |
| `$09BE`     | `$11BF` | `B0`                         | Keyword             | `PRINT`                 |
| `$09BF`     | `$11C0` | `F4 00`                      | Variable reference  | STR slot 0 (`D$`)       |
| `$09C1`     | `$11C2` | `F1 04 52 55 4E 20`          | String literal      | 4 bytes, `"RUN "`       |
| `$09C7`     | `$11C8` | `F7 00`                      | Variable reference  | STR array slot 0 (`F$`) |
| `$09C9`     | `$11CA` | `28`                         | Character           | `"("`                   |
| `$09CA`     | `$11CB` | `F3 00`                      | Variable reference  | INT slot 0 (`S%`)       |
| `$09CC`     | `$11CD` | `29`                         | Character           | `")"`                   |
| `$09CD`     | `$11CE` | `00`                         | Line terminator     | `$00`                   |

### Line 540

| File offset | Address | Bytes                  | Field              | Value                   |
| ----------- | ------- | ---------------------- | ------------------ | ----------------------- |
| `$09CE`     | `$11CF` | `E4 11`                | Next line          | `$11E4`                 |
| `$09D0`     | `$11D1` | `1C 02`                | Line number        | 540                     |
| `$09D2`     | `$11D3` | `B0`                   | Keyword            | `PRINT`                 |
| `$09D3`     | `$11D4` | `F4 00`                | Variable reference | STR slot 0 (`D$`)       |
| `$09D5`     | `$11D6` | `F1 05 42 52 55 4E 20` | String literal     | 5 bytes, `"BRUN "`      |
| `$09DC`     | `$11DD` | `F7 00`                | Variable reference | STR array slot 0 (`F$`) |
| `$09DE`     | `$11DF` | `28`                   | Character          | `"("`                   |
| `$09DF`     | `$11E0` | `F3 00`                | Variable reference | INT slot 0 (`S%`)       |
| `$09E1`     | `$11E2` | `29`                   | Character          | `")"`                   |
| `$09E2`     | `$11E3` | `00`                   | Line terminator    | `$00`                   |

### Line 550

| File offset | Address | Bytes                                                                                                                              | Field               | Value                                           |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------------- | ------------------- | ----------------------------------------------- |
| `$09E3`     | `$11E4` | `38 12`                                                                                                                            | Next line           | `$1238`                                         |
| `$09E5`     | `$11E6` | `26 02`                                                                                                                            | Line number         | 550                                             |
| `$09E7`     | `$11E8` | `A5`                                                                                                                               | Keyword             | `IF`                                            |
| `$09E8`     | `$11E9` | `F7 00`                                                                                                                            | Variable reference  | STR array slot 0 (`F$`)                         |
| `$09EA`     | `$11EB` | `28`                                                                                                                               | Character           | `"("`                                           |
| `$09EB`     | `$11EC` | `F3 00`                                                                                                                            | Variable reference  | INT slot 0 (`S%`)                               |
| `$09ED`     | `$11EE` | `29`                                                                                                                               | Character           | `")"`                                           |
| `$09EE`     | `$11EF` | `C5`                                                                                                                               | Keyword             | `=`                                             |
| `$09EF`     | `$11F0` | `F1 06 45 58 50 41 4E 44`                                                                                                          | String literal      | 6 bytes, `"EXPAND"`                             |
| `$09F7`     | `$11F8` | `B9`                                                                                                                               | Keyword             | `THEN`                                          |
| `$09F8`     | `$11F9` | `B3`                                                                                                                               | Keyword             | `GET`                                           |
| `$09F9`     | `$11FA` | `F4 03`                                                                                                                            | Variable reference  | STR slot 3 (`K$`)                               |
| `$09FB`     | `$11FC` | `3A`                                                                                                                               | Statement separator | `:`                                             |
| `$09FC`     | `$11FD` | `AF`                                                                                                                               | Keyword             | `POKE`                                          |
| `$09FD`     | `$11FE` | `EF 80 C0`                                                                                                                         | 16-bit integer      | `$C080`                                         |
| `$0A00`     | `$1201` | `BD`                                                                                                                               | Keyword             | `+`                                             |
| `$0A01`     | `$1202` | `F3 04`                                                                                                                            | Variable reference  | INT slot 4 (`SL%`)                              |
| `$0A03`     | `$1204` | `BF`                                                                                                                               | Keyword             | `*`                                             |
| `$0A04`     | `$1205` | `ED 10`                                                                                                                            | 8-bit integer       | `$10`                                           |
| `$0A06`     | `$1207` | `2C`                                                                                                                               | Character           | `","`                                           |
| `$0A07`     | `$1208` | `EC 00`                                                                                                                            | 8-bit integer       | 0                                               |
| `$0A09`     | `$120A` | `3A`                                                                                                                               | Statement separator | `:`                                             |
| `$0A0A`     | `$120B` | `AA`                                                                                                                               | Keyword             | `REM`                                           |
| `$0A0B`     | `$120C` | `20 41 20 4B 45 59 3A 20 54 48 45 20 43 41 52 44 27 53 20 4D 4F 44 45 20 30 2C 20 54 48 45 20 2F 2F 45 27 53 20 53 43 52 45 45 4E` | Comment text        | `" A KEY: THE CARD'S MODE 0, THE //E'S SCREEN"` |
| `$0A36`     | `$1237` | `00`                                                                                                                               | Line terminator     | `$00`                                           |

### Line 560

| File offset | Address | Bytes               | Field               | Value             |
| ----------- | ------- | ------------------- | ------------------- | ----------------- |
| `$0A37`     | `$1238` | `50 12`             | Next line           | `$1250`           |
| `$0A39`     | `$123A` | `30 02`             | Line number         | 560               |
| `$0A3B`     | `$123C` | `88`                | Keyword             | `TEXT`            |
| `$0A3C`     | `$123D` | `3A`                | Statement separator | `:`               |
| `$0A3D`     | `$123E` | `B0`                | Keyword             | `PRINT`           |
| `$0A3E`     | `$123F` | `F4 00`             | Variable reference  | STR slot 0 (`D$`) |
| `$0A40`     | `$1241` | `F1 04 52 55 4E 20` | String literal      | 4 bytes, `"RUN "` |
| `$0A46`     | `$1247` | `F4 02`             | Variable reference  | STR slot 2 (`V$`) |
| `$0A48`     | `$1249` | `F1 04 44 45 4D 4F` | String literal      | 4 bytes, `"DEMO"` |
| `$0A4E`     | `$124F` | `00`                | Line terminator     | `$00`             |

### Line 900

| File offset | Address | Bytes                                                                                                   | Field                               | Value                                  |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------- | ----------------------------------- | -------------------------------------- |
| `$0A4F`     | `$1250` | `79 12`                                                                                                 | Next line                           | `$1279`                                |
| `$0A51`     | `$1252` | `84 03`                                                                                                 | Line number                         | 900                                    |
| `$0A53`     | `$1254` | `00`                                                                                                    | Comment line (the runtime skips it) | `$00`                                  |
| `$0A54`     | `$1255` | `AA`                                                                                                    | Keyword                             | `REM`                                  |
| `$0A55`     | `$1256` | `20 41 4E 20 45 52 52 4F 52 3A 20 49 54 53 20 43 4F 44 45 2C 20 54 48 45 4E 20 54 48 45 20 4D 45 4E 55` | Comment text                        | `" AN ERROR: ITS CODE, THEN THE MENU"` |
| `$0A77`     | `$1278` | `00`                                                                                                    | Line terminator                     | `$00`                                  |

### Line 901

| File offset | Address | Bytes   | Field               | Value             |
| ----------- | ------- | ------- | ------------------- | ----------------- |
| `$0A78`     | `$1279` | `8D 12` | Next line           | `$128D`           |
| `$0A7A`     | `$127B` | `85 03` | Line number         | 901               |
| `$0A7C`     | `$127D` | `F3 05` | Variable reference  | INT slot 5 (`E%`) |
| `$0A7E`     | `$127F` | `C5`    | Keyword             | `=`               |
| `$0A7F`     | `$1280` | `D6`    | Keyword             | `PEEK`            |
| `$0A80`     | `$1281` | `28`    | Character           | `"("`             |
| `$0A81`     | `$1282` | `ED DE` | 8-bit integer       | `$DE`             |
| `$0A83`     | `$1284` | `29`    | Character           | `")"`             |
| `$0A84`     | `$1285` | `3A`    | Statement separator | `:`               |
| `$0A85`     | `$1286` | `AF`    | Keyword             | `POKE`            |
| `$0A86`     | `$1287` | `ED D8` | 8-bit integer       | `$D8`             |
| `$0A88`     | `$1289` | `2C`    | Character           | `","`             |
| `$0A89`     | `$128A` | `EC 00` | 8-bit integer       | 0                 |
| `$0A8B`     | `$128C` | `00`    | Line terminator     | `$00`             |

### Line 905

| File offset | Address | Bytes         | Field              | Value              |
| ----------- | ------- | ------------- | ------------------ | ------------------ |
| `$0A8C`     | `$128D` | `9E 12`       | Next line          | `$129E`            |
| `$0A8E`     | `$128F` | `89 03`       | Line number        | 905                |
| `$0A90`     | `$1291` | `A5`          | Keyword            | `IF`               |
| `$0A91`     | `$1292` | `F3 05`       | Variable reference | INT slot 5 (`E%`)  |
| `$0A93`     | `$1294` | `C5`          | Keyword            | `=`                |
| `$0A94`     | `$1295` | `EC FF`       | 8-bit integer      | 255                |
| `$0A96`     | `$1297` | `B9`          | Keyword            | `THEN`             |
| `$0A97`     | `$1298` | `A4`          | Keyword            | `GOTO`             |
| `$0A98`     | `$1299` | `E3 0F 18 01` | Line target        | Line 280 → `$0FE3` |
| `$0A9C`     | `$129D` | `00`          | Line terminator    | `$00`              |

### Line 910

| File offset | Address | Bytes                              | Field               | Value                   |
| ----------- | ------- | ---------------------------------- | ------------------- | ----------------------- |
| `$0A9D`     | `$129E` | `DF 12`                            | Next line           | `$12DF`                 |
| `$0A9F`     | `$12A0` | `8E 03`                            | Line number         | 910                     |
| `$0AA1`     | `$12A2` | `AF`                               | Keyword             | `POKE`                  |
| `$0AA2`     | `$12A3` | `EF 0E C0`                         | 16-bit integer      | `$C00E`                 |
| `$0AA5`     | `$12A6` | `2C`                               | Character           | `","`                   |
| `$0AA6`     | `$12A7` | `EC 00`                            | 8-bit integer       | 0                       |
| `$0AA8`     | `$12A9` | `3A`                               | Statement separator | `:`                     |
| `$0AA9`     | `$12AA` | `B0`                               | Keyword             | `PRINT`                 |
| `$0AAA`     | `$12AB` | `F4 00`                            | Variable reference  | STR slot 0 (`D$`)       |
| `$0AAC`     | `$12AD` | `F1 07 50 52 45 46 49 58 20`       | String literal      | 7 bytes, `"PREFIX "`    |
| `$0AB5`     | `$12B6` | `F4 01`                            | Variable reference  | STR slot 1 (`P$`)       |
| `$0AB7`     | `$12B8` | `3A`                               | Statement separator | `:`                     |
| `$0AB8`     | `$12B9` | `B0`                               | Keyword             | `PRINT`                 |
| `$0AB9`     | `$12BA` | `F4 04`                            | Variable reference  | STR slot 4 (`CR$`)      |
| `$0ABB`     | `$12BC` | `3B`                               | Character           | `";"`                   |
| `$0ABC`     | `$12BD` | `3A`                               | Statement separator | `:`                     |
| `$0ABD`     | `$12BE` | `88`                               | Keyword             | `TEXT`                  |
| `$0ABE`     | `$12BF` | `3A`                               | Statement separator | `:`                     |
| `$0ABF`     | `$12C0` | `96`                               | Keyword             | `HOME`                  |
| `$0AC0`     | `$12C1` | `3A`                               | Statement separator | `:`                     |
| `$0AC1`     | `$12C2` | `B0`                               | Keyword             | `PRINT`                 |
| `$0AC2`     | `$12C3` | `F1 06 45 72 72 6F 72 20`          | String literal      | 6 bytes, `"Error "`     |
| `$0ACA`     | `$12CB` | `F3 05`                            | Variable reference  | INT slot 5 (`E%`)       |
| `$0ACC`     | `$12CD` | `F1 09 20 72 75 6E 6E 69 6E 67 20` | String literal      | 9 bytes, `" running "`  |
| `$0AD7`     | `$12D8` | `F7 00`                            | Variable reference  | STR array slot 0 (`F$`) |
| `$0AD9`     | `$12DA` | `28`                               | Character           | `"("`                   |
| `$0ADA`     | `$12DB` | `F3 00`                            | Variable reference  | INT slot 0 (`S%`)       |
| `$0ADC`     | `$12DD` | `29`                               | Character           | `")"`                   |
| `$0ADD`     | `$12DE` | `00`                               | Line terminator     | `$00`                   |

### Line 920

| File offset | Address | Bytes                                             | Field              | Value                        |
| ----------- | ------- | ------------------------------------------------- | ------------------ | ---------------------------- |
| `$0ADE`     | `$12DF` | `FC 12`                                           | Next line          | `$12FC`                      |
| `$0AE0`     | `$12E1` | `98 03`                                           | Line number        | 920                          |
| `$0AE2`     | `$12E3` | `A5`                                              | Keyword            | `IF`                         |
| `$0AE3`     | `$12E4` | `F3 05`                                           | Variable reference | INT slot 5 (`E%`)            |
| `$0AE5`     | `$12E6` | `C5`                                              | Keyword            | `=`                          |
| `$0AE6`     | `$12E7` | `EC 06`                                           | 8-bit integer      | 6                            |
| `$0AE8`     | `$12E9` | `B9`                                              | Keyword            | `THEN`                       |
| `$0AE9`     | `$12EA` | `B0`                                              | Keyword            | `PRINT`                      |
| `$0AEA`     | `$12EB` | `F1 0E 46 69 6C 65 20 6E 6F 74 20 66 6F 75 6E 64` | String literal     | 14 bytes, `"File not found"` |
| `$0AFA`     | `$12FB` | `00`                                              | Line terminator    | `$00`                        |

### Line 930

| File offset | Address | Bytes                                                | Field               | Value                         |
| ----------- | ------- | ---------------------------------------------------- | ------------------- | ----------------------------- |
| `$0AFB`     | `$12FC` | `1E 13`                                              | Next line           | `$131E`                       |
| `$0AFD`     | `$12FE` | `A2 03`                                              | Line number         | 930                           |
| `$0AFF`     | `$1300` | `B0`                                                 | Keyword             | `PRINT`                       |
| `$0B00`     | `$1301` | `F1 0F 41 20 6B 65 79 3A 20 74 68 65 20 6D 65 6E 75` | String literal      | 15 bytes, `"A key: the menu"` |
| `$0B11`     | `$1312` | `3B`                                                 | Character           | `";"`                         |
| `$0B12`     | `$1313` | `3A`                                                 | Statement separator | `:`                           |
| `$0B13`     | `$1314` | `B3`                                                 | Keyword             | `GET`                         |
| `$0B14`     | `$1315` | `F4 03`                                              | Variable reference  | STR slot 3 (`K$`)             |
| `$0B16`     | `$1317` | `3A`                                                 | Statement separator | `:`                           |
| `$0B17`     | `$1318` | `A4`                                                 | Keyword             | `GOTO`                        |
| `$0B18`     | `$1319` | `A2 0D 78 00`                                        | Line target         | Line 120 → `$0DA2`            |
| `$0B1C`     | `$131D` | `00`                                                 | Line terminator     | `$00`                         |

### Line 1000

| File offset | Address | Bytes                                                                                                                                                                                                                                                                                                   | Field                               | Value                                                                                                    |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------- | -------------------------------------------------------------------------------------------------------- |
| `$0B1D`     | `$131E` | `87 13`                                                                                                                                                                                                                                                                                                 | Next line                           | `$1387`                                                                                                  |
| `$0B1F`     | `$1320` | `E8 03`                                                                                                                                                                                                                                                                                                 | Line number                         | 1000                                                                                                     |
| `$0B21`     | `$1322` | `00`                                                                                                                                                                                                                                                                                                    | Comment line (the runtime skips it) | `$00`                                                                                                    |
| `$0B22`     | `$1323` | `AA`                                                                                                                                                                                                                                                                                                    | Keyword                             | `REM`                                                                                                    |
| `$0B23`     | `$1324` | `20 46 49 4E 44 20 54 48 45 20 56 49 44 45 4F 20 43 41 52 44 3A 20 22 56 43 22 20 41 54 20 24 43 4E 46 30 2C 20 49 54 53 20 56 45 52 53 49 4F 4E 20 56 43 20 41 54 20 24 43 4E 46 32 2C 20 53 4C 4F 54 43 58 52 4F 4D 20 4F 4E 20 46 49 52 53 54 3B 20 53 4C 20 30 20 57 49 54 48 4F 55 54 20 4F 4E 45` | Comment text                        | `" FIND THE VIDEO CARD: \"VC\" AT $CNF0, ITS VERSION VC AT $CNF2, SLOTCXROM ON FIRST; SL 0 WITHOUT ONE"` |
| `$0B85`     | `$1386` | `00`                                                                                                                                                                                                                                                                                                    | Line terminator                     | `$00`                                                                                                    |

### Line 1010

| File offset | Address | Bytes      | Field               | Value              |
| ----------- | ------- | ---------- | ------------------- | ------------------ |
| `$0B86`     | `$1387` | `DC 13`    | Next line           | `$13DC`            |
| `$0B88`     | `$1389` | `F2 03`    | Line number         | 1010               |
| `$0B8A`     | `$138B` | `AF`       | Keyword             | `POKE`             |
| `$0B8B`     | `$138C` | `EF 06 C0` | 16-bit integer      | `$C006`            |
| `$0B8E`     | `$138F` | `2C`       | Character           | `","`              |
| `$0B8F`     | `$1390` | `EC 00`    | 8-bit integer       | 0                  |
| `$0B91`     | `$1392` | `3A`       | Statement separator | `:`                |
| `$0B92`     | `$1393` | `F3 04`    | Variable reference  | INT slot 4 (`SL%`) |
| `$0B94`     | `$1395` | `C5`       | Keyword             | `=`                |
| `$0B95`     | `$1396` | `EC 00`    | 8-bit integer       | 0                  |
| `$0B97`     | `$1398` | `3A`       | Statement separator | `:`                |
| `$0B98`     | `$1399` | `81`       | Keyword             | `FOR`              |
| `$0B99`     | `$139A` | `F3 01`    | Variable reference  | INT slot 1 (`I%`)  |
| `$0B9B`     | `$139C` | `C5`       | Keyword             | `=`                |
| `$0B9C`     | `$139D` | `EC 01`    | 8-bit integer       | 1                  |
| `$0B9E`     | `$139F` | `B6`       | Keyword             | `TO`               |
| `$0B9F`     | `$13A0` | `EC 07`    | 8-bit integer       | 7                  |
| `$0BA1`     | `$13A2` | `3A`       | Statement separator | `:`                |
| `$0BA2`     | `$13A3` | `F2 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$0BA4`     | `$13A5` | `C5`       | Keyword             | `=`                |
| `$0BA5`     | `$13A6` | `EF 00 C0` | 16-bit integer      | `$C000`            |
| `$0BA8`     | `$13A9` | `BD`       | Keyword             | `+`                |
| `$0BA9`     | `$13AA` | `F3 01`    | Variable reference  | INT slot 1 (`I%`)  |
| `$0BAB`     | `$13AC` | `BF`       | Keyword             | `*`                |
| `$0BAC`     | `$13AD` | `EF 00 01` | 16-bit integer      | `$100`             |
| `$0BAF`     | `$13B0` | `3A`       | Statement separator | `:`                |
| `$0BB0`     | `$13B1` | `A5`       | Keyword             | `IF`               |
| `$0BB1`     | `$13B2` | `D6`       | Keyword             | `PEEK`             |
| `$0BB2`     | `$13B3` | `28`       | Character           | `"("`              |
| `$0BB3`     | `$13B4` | `F2 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$0BB5`     | `$13B6` | `BD`       | Keyword             | `+`                |
| `$0BB6`     | `$13B7` | `ED F0`    | 8-bit integer       | `$F0`              |
| `$0BB8`     | `$13B9` | `29`       | Character           | `")"`              |
| `$0BB9`     | `$13BA` | `C5`       | Keyword             | `=`                |
| `$0BBA`     | `$13BB` | `ED 56`    | 8-bit integer       | `$56`              |
| `$0BBC`     | `$13BD` | `C2`       | Keyword             | `AND`              |
| `$0BBD`     | `$13BE` | `D6`       | Keyword             | `PEEK`             |
| `$0BBE`     | `$13BF` | `28`       | Character           | `"("`              |
| `$0BBF`     | `$13C0` | `F2 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$0BC1`     | `$13C2` | `BD`       | Keyword             | `+`                |
| `$0BC2`     | `$13C3` | `ED F1`    | 8-bit integer       | `$F1`              |
| `$0BC4`     | `$13C5` | `29`       | Character           | `")"`              |
| `$0BC5`     | `$13C6` | `C5`       | Keyword             | `=`                |
| `$0BC6`     | `$13C7` | `ED 43`    | 8-bit integer       | `$43`              |
| `$0BC8`     | `$13C9` | `B9`       | Keyword             | `THEN`             |
| `$0BC9`     | `$13CA` | `F3 04`    | Variable reference  | INT slot 4 (`SL%`) |
| `$0BCB`     | `$13CC` | `C5`       | Keyword             | `=`                |
| `$0BCC`     | `$13CD` | `F3 01`    | Variable reference  | INT slot 1 (`I%`)  |
| `$0BCE`     | `$13CF` | `3A`       | Statement separator | `:`                |
| `$0BCF`     | `$13D0` | `F3 09`    | Variable reference  | INT slot 9 (`VC%`) |
| `$0BD1`     | `$13D2` | `C5`       | Keyword             | `=`                |
| `$0BD2`     | `$13D3` | `D6`       | Keyword             | `PEEK`             |
| `$0BD3`     | `$13D4` | `28`       | Character           | `"("`              |
| `$0BD4`     | `$13D5` | `F2 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$0BD6`     | `$13D7` | `BD`       | Keyword             | `+`                |
| `$0BD7`     | `$13D8` | `ED F2`    | 8-bit integer       | `$F2`              |
| `$0BD9`     | `$13DA` | `29`       | Character           | `")"`              |
| `$0BDA`     | `$13DB` | `00`       | Line terminator     | `$00`              |

### Line 1020

| File offset | Address | Bytes   | Field               | Value    |
| ----------- | ------- | ------- | ------------------- | -------- |
| `$0BDB`     | `$13DC` | `E4 13` | Next line           | `$13E4`  |
| `$0BDD`     | `$13DE` | `FC 03` | Line number         | 1020     |
| `$0BDF`     | `$13E0` | `82`    | Keyword             | `NEXT`   |
| `$0BE0`     | `$13E1` | `3A`    | Statement separator | `:`      |
| `$0BE1`     | `$13E2` | `A9`    | Keyword             | `RETURN` |
| `$0BE2`     | `$13E3` | `00`    | Line terminator     | `$00`    |

### Line 1100

| File offset | Address | Bytes                                                                                                                                                                                                                                                                                                                                                                  | Field                               | Value                                                                                                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------- | --------------------------------------------------------------------------------------------------------------------------- |
| `$0BE3`     | `$13E4` | `62 14`                                                                                                                                                                                                                                                                                                                                                                | Next line                           | `$1462`                                                                                                                     |
| `$0BE5`     | `$13E6` | `4C 04`                                                                                                                                                                                                                                                                                                                                                                | Line number                         | 1100                                                                                                                        |
| `$0BE7`     | `$13E8` | `00`                                                                                                                                                                                                                                                                                                                                                                   | Comment line (the runtime skips it) | `$00`                                                                                                                       |
| `$0BE8`     | `$13E9` | `AA`                                                                                                                                                                                                                                                                                                                                                                   | Keyword                             | `REM`                                                                                                                       |
| `$0BE9`     | `$13EA` | `20 54 48 45 20 43 4F 4C 4F 55 52 53 3A 20 54 48 45 20 43 41 52 44 27 53 20 43 4F 4E 53 4F 4C 45 20 28 56 45 52 53 49 4F 4E 20 34 20 4F 4E 2C 20 43 4F 20 31 29 2C 20 50 52 23 53 4C 2E 20 54 48 45 20 44 52 41 57 49 4E 47 3A 20 4D 45 4E 55 2E 46 58 27 53 20 26 20 41 4E 44 20 26 4D 2C 20 49 54 53 20 53 4C 4F 54 20 41 54 20 24 32 34 30 30 20 28 39 32 31 36 29` | Comment text                        | `" THE COLOURS: THE CARD'S CONSOLE (VERSION 4 ON, CO 1), PR#SL. THE DRAWING: MENU.FX'S & AND &M, ITS SLOT AT $2400 (9216)"` |
| `$0C60`     | `$1461` | `00`                                                                                                                                                                                                                                                                                                                                                                   | Line terminator                     | `$00`                                                                                                                       |

### Line 1105

| File offset | Address | Bytes                                                                                                                                                                                                                                                                                                                                                                           | Field                               | Value                                                                                                                          |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------- | ------------------------------------------------------------------------------------------------------------------------------ |
| `$0C61`     | `$1462` | `E3 14`                                                                                                                                                                                                                                                                                                                                                                         | Next line                           | `$14E3`                                                                                                                        |
| `$0C63`     | `$1464` | `51 04`                                                                                                                                                                                                                                                                                                                                                                         | Line number                         | 1105                                                                                                                           |
| `$0C65`     | `$1466` | `00`                                                                                                                                                                                                                                                                                                                                                                            | Comment line (the runtime skips it) | `$00`                                                                                                                          |
| `$0C66`     | `$1467` | `AA`                                                                                                                                                                                                                                                                                                                                                                            | Keyword                             | `REM`                                                                                                                          |
| `$0C67`     | `$1468` | `20 54 48 45 20 43 55 52 53 4F 52 20 41 20 53 54 45 41 44 59 20 4D 4F 55 53 45 54 45 58 54 20 4F 50 45 4E 20 41 50 50 4C 45 2C 20 53 45 54 20 42 59 20 4D 45 4E 55 2E 46 58 27 53 20 26 4D 3B 20 43 52 24 20 54 48 45 20 2F 2F 45 27 53 20 42 41 43 4B 20 28 43 54 52 4C 2D 43 2C 20 46 4C 41 47 53 20 30 2C 20 54 48 45 20 43 48 45 43 4B 45 52 42 4F 41 52 44 20 24 46 46 29` | Comment text                        | `" THE CURSOR A STEADY MOUSETEXT OPEN APPLE, SET BY MENU.FX'S &M; CR$ THE //E'S BACK (CTRL-C, FLAGS 0, THE CHECKERBOARD $FF)"` |
| `$0CE1`     | `$14E2` | `00`                                                                                                                                                                                                                                                                                                                                                                            | Line terminator                     | `$00`                                                                                                                          |

### Line 1110

| File offset | Address | Bytes   | Field               | Value              |
| ----------- | ------- | ------- | ------------------- | ------------------ |
| `$0CE2`     | `$14E3` | `FC 14` | Next line           | `$14FC`            |
| `$0CE4`     | `$14E5` | `56 04` | Line number         | 1110               |
| `$0CE6`     | `$14E7` | `F3 08` | Variable reference  | INT slot 8 (`CO%`) |
| `$0CE8`     | `$14E9` | `C5`    | Keyword             | `=`                |
| `$0CE9`     | `$14EA` | `F3 04` | Variable reference  | INT slot 4 (`SL%`) |
| `$0CEB`     | `$14EC` | `C4`    | Keyword             | `>`                |
| `$0CEC`     | `$14ED` | `EC 00` | 8-bit integer       | 0                  |
| `$0CEE`     | `$14EF` | `C2`    | Keyword             | `AND`              |
| `$0CEF`     | `$14F0` | `F3 09` | Variable reference  | INT slot 9 (`VC%`) |
| `$0CF1`     | `$14F2` | `C4`    | Keyword             | `>`                |
| `$0CF2`     | `$14F3` | `EC 03` | 8-bit integer       | 3                  |
| `$0CF4`     | `$14F5` | `3A`    | Statement separator | `:`                |
| `$0CF5`     | `$14F6` | `F4 04` | Variable reference  | STR slot 4 (`CR$`) |
| `$0CF7`     | `$14F8` | `C5`    | Keyword             | `=`                |
| `$0CF8`     | `$14F9` | `F1 00` | String literal      | 0 bytes, `""`      |
| `$0CFA`     | `$14FB` | `00`    | Line terminator     | `$00`              |

### Line 1115

| File offset | Address | Bytes                                          | Field               | Value                       |
| ----------- | ------- | ---------------------------------------------- | ------------------- | --------------------------- |
| `$0CFB`     | `$14FC` | `44 15`                                        | Next line           | `$1544`                     |
| `$0CFD`     | `$14FE` | `5B 04`                                        | Line number         | 1115                        |
| `$0CFF`     | `$1500` | `B0`                                           | Keyword             | `PRINT`                     |
| `$0D00`     | `$1501` | `F4 00`                                        | Variable reference  | STR slot 0 (`D$`)           |
| `$0D02`     | `$1503` | `F1 0D 42 4C 4F 41 44 20 4D 45 4E 55 2E 46 58` | String literal      | 13 bytes, `"BLOAD MENU.FX"` |
| `$0D11`     | `$1512` | `3A`                                           | Statement separator | `:`                         |
| `$0D12`     | `$1513` | `AF`                                           | Keyword             | `POKE`                      |
| `$0D13`     | `$1514` | `EF 00 24`                                     | 16-bit integer      | `$2400`                     |
| `$0D16`     | `$1517` | `2C`                                           | Character           | `","`                       |
| `$0D17`     | `$1518` | `28`                                           | Character           | `"("`                       |
| `$0D18`     | `$1519` | `ED C0`                                        | 8-bit integer       | `$C0`                       |
| `$0D1A`     | `$151B` | `BD`                                           | Keyword             | `+`                         |
| `$0D1B`     | `$151C` | `F3 04`                                        | Variable reference  | INT slot 4 (`SL%`)          |
| `$0D1D`     | `$151E` | `29`                                           | Character           | `")"`                       |
| `$0D1E`     | `$151F` | `BF`                                           | Keyword             | `*`                         |
| `$0D1F`     | `$1520` | `F3 08`                                        | Variable reference  | INT slot 8 (`CO%`)          |
| `$0D21`     | `$1522` | `3A`                                           | Statement separator | `:`                         |
| `$0D22`     | `$1523` | `AF`                                           | Keyword             | `POKE`                      |
| `$0D23`     | `$1524` | `EF F5 03`                                     | 16-bit integer      | `$3F5`                      |
| `$0D26`     | `$1527` | `2C`                                           | Character           | `","`                       |
| `$0D27`     | `$1528` | `ED 4C`                                        | 8-bit integer       | `$4C`                       |
| `$0D29`     | `$152A` | `3A`                                           | Statement separator | `:`                         |
| `$0D2A`     | `$152B` | `AF`                                           | Keyword             | `POKE`                      |
| `$0D2B`     | `$152C` | `EF F6 03`                                     | 16-bit integer      | `$3F6`                      |
| `$0D2E`     | `$152F` | `2C`                                           | Character           | `","`                       |
| `$0D2F`     | `$1530` | `ED 01`                                        | 8-bit integer       | `$1`                        |
| `$0D31`     | `$1532` | `3A`                                           | Statement separator | `:`                         |
| `$0D32`     | `$1533` | `AF`                                           | Keyword             | `POKE`                      |
| `$0D33`     | `$1534` | `EF F7 03`                                     | 16-bit integer      | `$3F7`                      |
| `$0D36`     | `$1537` | `2C`                                           | Character           | `","`                       |
| `$0D37`     | `$1538` | `ED 24`                                        | 8-bit integer       | `$24`                       |
| `$0D39`     | `$153A` | `3A`                                           | Statement separator | `:`                         |
| `$0D3A`     | `$153B` | `A5`                                           | Keyword             | `IF`                        |
| `$0D3B`     | `$153C` | `F3 08`                                        | Variable reference  | INT slot 8 (`CO%`)          |
| `$0D3D`     | `$153E` | `C5`                                           | Keyword             | `=`                         |
| `$0D3E`     | `$153F` | `EC 00`                                        | 8-bit integer       | 0                           |
| `$0D40`     | `$1541` | `B9`                                           | Keyword             | `THEN`                      |
| `$0D41`     | `$1542` | `A9`                                           | Keyword             | `RETURN`                    |
| `$0D42`     | `$1543` | `00`                                           | Line terminator     | `$00`                       |

### Line 1120

| File offset | Address | Bytes            | Field               | Value              |
| ----------- | ------- | ---------------- | ------------------- | ------------------ |
| `$0D43`     | `$1544` | `68 15`          | Next line           | `$1568`            |
| `$0D45`     | `$1546` | `60 04`          | Line number         | 1120               |
| `$0D47`     | `$1548` | `B0`             | Keyword             | `PRINT`            |
| `$0D48`     | `$1549` | `F4 00`          | Variable reference  | STR slot 0 (`D$`)  |
| `$0D4A`     | `$154B` | `F1 03 50 52 23` | String literal      | 3 bytes, `"PR#"`   |
| `$0D4F`     | `$1550` | `F3 04`          | Variable reference  | INT slot 4 (`SL%`) |
| `$0D51`     | `$1552` | `3A`             | Statement separator | `:`                |
| `$0D52`     | `$1553` | `F4 04`          | Variable reference  | STR slot 4 (`CR$`) |
| `$0D54`     | `$1555` | `C5`             | Keyword             | `=`                |
| `$0D55`     | `$1556` | `DB`             | Keyword             | `CHR$`             |
| `$0D56`     | `$1557` | `28`             | Character           | `"("`              |
| `$0D57`     | `$1558` | `EC 03`          | 8-bit integer       | 3                  |
| `$0D59`     | `$155A` | `29`             | Character           | `")"`              |
| `$0D5A`     | `$155B` | `BD`             | Keyword             | `+`                |
| `$0D5B`     | `$155C` | `F1 01 30`       | String literal      | 1 bytes, `"0"`     |
| `$0D5E`     | `$155F` | `BD`             | Keyword             | `+`                |
| `$0D5F`     | `$1560` | `DB`             | Keyword             | `CHR$`             |
| `$0D60`     | `$1561` | `28`             | Character           | `"("`              |
| `$0D61`     | `$1562` | `EC 7F`          | 8-bit integer       | 127                |
| `$0D63`     | `$1564` | `29`             | Character           | `")"`              |
| `$0D64`     | `$1565` | `3A`             | Statement separator | `:`                |
| `$0D65`     | `$1566` | `A9`             | Keyword             | `RETURN`           |
| `$0D66`     | `$1567` | `00`             | Line terminator     | `$00`              |

### Line 2000

| File offset | Address | Bytes                                                                                                                                                                                                                                                                     | Field                               | Value                                                                                        |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------- | -------------------------------------------------------------------------------------------- |
| `$0D67`     | `$1568` | `C7 15`                                                                                                                                                                                                                                                                   | Next line                           | `$15C7`                                                                                      |
| `$0D69`     | `$156A` | `D0 07`                                                                                                                                                                                                                                                                   | Line number                         | 2000                                                                                         |
| `$0D6B`     | `$156C` | `00`                                                                                                                                                                                                                                                                      | Comment line (the runtime skips it) | `$00`                                                                                        |
| `$0D6C`     | `$156D` | `AA`                                                                                                                                                                                                                                                                      | Keyword                             | `REM`                                                                                        |
| `$0D6D`     | `$156E` | `20 45 41 43 48 20 44 45 4D 4F 3A 20 49 54 53 20 46 49 4C 45 2C 20 49 54 53 20 4B 49 4E 44 20 28 53 45 45 20 35 30 30 29 2C 20 49 54 53 20 54 49 54 4C 45 2C 20 34 20 4C 49 4E 45 53 20 4F 46 20 44 45 53 43 52 49 50 54 49 4F 4E 20 28 33 38 20 43 4F 4C 55 4D 4E 53 29` | Comment text                        | `" EACH DEMO: ITS FILE, ITS KIND (SEE 500), ITS TITLE, 4 LINES OF DESCRIPTION (38 COLUMNS)"` |
| `$0DC5`     | `$15C6` | `00`                                                                                                                                                                                                                                                                      | Line terminator                     | `$00`                                                                                        |

### Line 2001

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$0DC6`     | `$15C7` | `11 16`                                                                                                                | Next line       | `$1611`                                   |
| `$0DC8`     | `$15C9` | `D1 07`                                                                                                                | Line number     | 2001                                      |
| `$0DCA`     | `$15CB` | `83 10 16`                                                                                                             | DATA            | Ends at `$1610`                           |
| `$0DCD`     | `$15CE` | `F5 05 49 4E 54 52 4F`                                                                                                 | DATA item       | `"INTRO"`                                 |
| `$0DD4`     | `$15D5` | `EB 01`                                                                                                                | DATA item       | 1                                         |
| `$0DD6`     | `$15D7` | `F5 0F 44 65 6D 6F 73 63 65 6E 65 20 69 6E 74 72 6F`                                                                   | DATA item       | `"Demoscene intro"`                       |
| `$0DE7`     | `$15E8` | `F5 25 41 20 6C 6F 67 6F 2C 20 72 61 69 6E 62 6F 77 73 20 61 6E 64 20 6C 65 74 74 65 72 73 20 63 6F 6C 6F 75 72 65 64` | DATA item       | `"A logo, rainbows and letters coloured"` |
| `$0E0E`     | `$160F` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$0E0F`     | `$1610` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2002

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$0E10`     | `$1611` | `72 16`                                                                                                                   | Next line       | `$1672`                                    |
| `$0E12`     | `$1613` | `D2 07`                                                                                                                   | Line number     | 2002                                       |
| `$0E14`     | `$1615` | `83 71 16`                                                                                                                | DATA            | Ends at `$1671`                            |
| `$0E17`     | `$1618` | `F5 26 62 79 20 70 61 6C 65 74 74 65 20 63 79 63 6C 69 6E 67 2C 20 61 20 73 69 6E 65 20 73 63 72 6F 6C 6C 65 72 20 6F 66` | DATA item       | `"by palette cycling, a sine scroller of"` |
| `$0E3F`     | `$1640` | `F5 23 73 70 72 69 74 65 73 2C 20 73 74 61 72 73 2C 20 61 20 4D 4F 44 20 61 6E 64 20 69 74 73 20 62 61 72 73 2E`          | DATA item       | `"sprites, stars, a MOD and its bars."`    |
| `$0E64`     | `$1665` | `F5 09 45 73 63 20 71 75 69 74 73`                                                                                        | DATA item       | `"Esc quits"`                              |
| `$0E6F`     | `$1670` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$0E70`     | `$1671` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2003

| File offset | Address | Bytes                                                                                                               | Field           | Value                                    |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------- | --------------- | ---------------------------------------- |
| `$0E71`     | `$1672` | `BD 16`                                                                                                             | Next line       | `$16BD`                                  |
| `$0E73`     | `$1674` | `D3 07`                                                                                                             | Line number     | 2003                                     |
| `$0E75`     | `$1676` | `83 BC 16`                                                                                                          | DATA            | Ends at `$16BC`                          |
| `$0E78`     | `$1679` | `F5 07 43 59 43 4C 49 4E 47`                                                                                        | DATA item       | `"CYCLING"`                              |
| `$0E81`     | `$1682` | `EB 00`                                                                                                             | DATA item       | 0                                        |
| `$0E83`     | `$1684` | `F5 0F 50 61 6C 65 74 74 65 20 63 79 63 6C 69 6E 67`                                                                | DATA item       | `"Palette cycling"`                      |
| `$0E94`     | `$1695` | `F5 24 41 20 77 61 74 65 72 66 61 6C 6C 2C 20 61 20 6C 61 6B 65 2C 20 6C 61 76 61 20 61 6E 64 20 73 74 61 72 73 3A` | DATA item       | `"A waterfall, a lake, lava and stars:"` |
| `$0EBA`     | `$16BB` | `00`                                                                                                                | DATA terminator | `$00`                                    |
| `$0EBB`     | `$16BC` | `00`                                                                                                                | Line terminator | `$00`                                    |

### Line 2004

| File offset | Address | Bytes                                                                                                                        | Field           | Value                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------- |
| `$0EBC`     | `$16BD` | `24 17`                                                                                                                      | Next line       | `$1724`                                     |
| `$0EBE`     | `$16BF` | `D4 07`                                                                                                                      | Line number     | 2004                                        |
| `$0EC0`     | `$16C1` | `83 23 17`                                                                                                                   | DATA            | Ends at `$1723`                             |
| `$0EC3`     | `$16C4` | `F5 27 6F 6E 6C 79 20 74 68 65 20 70 61 6C 65 74 74 65 20 6D 6F 76 65 73 2C 20 34 20 72 61 6E 67 65 73 20 63 79 63 6C 65 64` | DATA item       | `"only the palette moves, 4 ranges cycled"` |
| `$0EEC`     | `$16ED` | `F5 26 62 79 20 74 68 65 20 63 61 72 64 3B 20 74 68 65 20 36 35 30 32 20 77 61 69 74 73 20 66 6F 72 20 61 20 6B 65 79 2E`    | DATA item       | `"by the card; the 6502 waits for a key."`  |
| `$0F14`     | `$1715` | `F5 0B 41 20 6B 65 79 20 71 75 69 74 73`                                                                                     | DATA item       | `"A key quits"`                             |
| `$0F21`     | `$1722` | `00`                                                                                                                         | DATA terminator | `$00`                                       |
| `$0F22`     | `$1723` | `00`                                                                                                                         | Line terminator | `$00`                                       |

### Line 2005

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$0F23`     | `$1724` | `6F 17`                                                                                                                   | Next line       | `$176F`                                    |
| `$0F25`     | `$1726` | `D5 07`                                                                                                                   | Line number     | 2005                                       |
| `$0F27`     | `$1728` | `83 6E 17`                                                                                                                | DATA            | Ends at `$176E`                            |
| `$0F2A`     | `$172B` | `F5 04 4B 45 59 53`                                                                                                       | DATA item       | `"KEYS"`                                   |
| `$0F30`     | `$1731` | `EB 01`                                                                                                                   | DATA item       | 1                                          |
| `$0F32`     | `$1733` | `F5 10 53 61 6D 70 6C 65 64 20 6B 65 79 62 6F 61 72 64`                                                                   | DATA item       | `"Sampled keyboard"`                       |
| `$0F44`     | `$1745` | `F5 26 41 20 73 6F 6E 67 27 73 20 73 61 6D 70 6C 65 73 20 70 6C 61 79 65 64 20 62 79 20 74 68 65 20 6B 65 79 73 20 6F 72` | DATA item       | `"A song's samples played by the keys or"` |
| `$0F6C`     | `$176D` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$0F6D`     | `$176E` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2006

| File offset | Address | Bytes                                                                                                                        | Field           | Value                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------- |
| `$0F6E`     | `$176F` | `E8 17`                                                                                                                      | Next line       | `$17E8`                                     |
| `$0F70`     | `$1771` | `D6 07`                                                                                                                      | Line number     | 2006                                        |
| `$0F72`     | `$1773` | `83 E7 17`                                                                                                                   | DATA            | Ends at `$17E7`                             |
| `$0F75`     | `$1776` | `F5 26 74 68 65 20 6D 6F 75 73 65 3A 20 38 20 76 6F 69 63 65 73 2C 20 67 6C 6F 77 69 6E 67 20 6B 65 79 73 2C 20 74 68 65`    | DATA item       | `"the mouse: 8 voices, glowing keys, the"`  |
| `$0F9D`     | `$179E` | `F5 27 70 69 74 63 68 20 62 65 6E 74 20 62 79 20 3C 2D 20 2D 3E 2C 20 70 61 6E 6E 65 64 20 62 79 20 74 68 65 20 6B 65 79 2E` | DATA item       | `"pitch bent by <- ->, panned by the key."` |
| `$0FC6`     | `$17C7` | `F5 1D 54 61 62 3A 20 61 6E 6F 74 68 65 72 20 73 6F 75 6E 64 20 20 45 73 63 20 71 75 69 74 73`                               | DATA item       | `"Tab: another sound  Esc quits"`           |
| `$0FE5`     | `$17E6` | `00`                                                                                                                         | DATA terminator | `$00`                                       |
| `$0FE6`     | `$17E7` | `00`                                                                                                                         | Line terminator | `$00`                                       |

### Line 2007

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$0FE7`     | `$17E8` | `35 18`                                                                                                                | Next line       | `$1835`                                   |
| `$0FE9`     | `$17EA` | `D7 07`                                                                                                                | Line number     | 2007                                      |
| `$0FEB`     | `$17EC` | `83 34 18`                                                                                                             | DATA            | Ends at `$1834`                           |
| `$0FEE`     | `$17EF` | `F5 08 42 52 45 41 4B 4F 55 54`                                                                                        | DATA item       | `"BREAKOUT"`                              |
| `$0FF8`     | `$17F9` | `EB 00`                                                                                                                | DATA item       | 0                                         |
| `$0FFA`     | `$17FB` | `F5 0F 53 74 65 72 65 6F 20 62 72 65 61 6B 6F 75 74`                                                                   | DATA item       | `"Stereo breakout"`                       |
| `$100B`     | `$180C` | `F5 25 42 72 69 63 6B 73 20 74 65 78 74 75 72 65 64 20 62 79 20 50 41 54 38 3B 20 74 68 65 20 68 69 74 73 20 61 72 65` | DATA item       | `"Bricks textured by PAT8; the hits are"` |
| `$1032`     | `$1833` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$1033`     | `$1834` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2008

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$1034`     | `$1835` | `B4 18`                                                                                                                   | Next line       | `$18B4`                                    |
| `$1036`     | `$1837` | `D8 07`                                                                                                                   | Line number     | 2008                                       |
| `$1038`     | `$1839` | `83 B3 18`                                                                                                                | DATA            | Ends at `$18B3`                            |
| `$103B`     | `$183C` | `F5 26 74 68 65 20 63 61 72 64 27 73 20 63 6F 6C 6C 69 73 69 6F 6E 20 6D 61 73 6B 73 2C 20 65 61 63 68 20 73 6F 75 6E 64` | DATA item       | `"the card's collision masks, each sound"` |
| `$1063`     | `$1864` | `F5 26 70 61 6E 6E 65 64 20 74 6F 20 74 68 65 20 62 61 6C 6C 2C 20 70 69 74 63 68 65 64 20 62 79 20 74 68 65 20 72 6F 77` | DATA item       | `"panned to the ball, pitched by the row"` |
| `$108B`     | `$188C` | `F5 24 3C 2D 20 2D 3E 2F 6D 6F 75 73 65 20 20 53 70 61 63 65 20 73 65 72 76 65 73 20 20 45 73 63 20 71 75 69 74 73`       | DATA item       | `"<- ->/mouse  Space serves  Esc quits"`   |
| `$10B1`     | `$18B2` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$10B2`     | `$18B3` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2010

| File offset | Address | Bytes                                                                                                                        | Field           | Value                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------- |
| `$10B3`     | `$18B4` | `02 19`                                                                                                                      | Next line       | `$1902`                                     |
| `$10B5`     | `$18B6` | `DA 07`                                                                                                                      | Line number     | 2010                                        |
| `$10B7`     | `$18B8` | `83 01 19`                                                                                                                   | DATA            | Ends at `$1901`                             |
| `$10BA`     | `$18BB` | `F5 08 49 4E 56 41 44 45 52 53`                                                                                              | DATA item       | `"INVADERS"`                                |
| `$10C4`     | `$18C5` | `EB 00`                                                                                                                      | DATA item       | 0                                           |
| `$10C6`     | `$18C7` | `F5 0E 53 70 61 63 65 20 69 6E 76 61 64 65 72 73`                                                                            | DATA item       | `"Space invaders"`                          |
| `$10D6`     | `$18D7` | `F5 27 41 20 66 6F 72 6D 61 74 69 6F 6E 20 6F 66 20 32 34 20 61 6C 69 65 6E 73 20 6D 61 72 63 68 69 6E 67 20 64 6F 77 6E 2C` | DATA item       | `"A formation of 24 aliens marching down,"` |
| `$10FF`     | `$1900` | `00`                                                                                                                         | DATA terminator | `$00`                                       |
| `$1100`     | `$1901` | `00`                                                                                                                         | Line terminator | `$00`                                       |

### Line 2015

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$1101`     | `$1902` | `70 19`                                                                                                                   | Next line       | `$1970`                                    |
| `$1103`     | `$1904` | `DF 07`                                                                                                                   | Line number     | 2015                                       |
| `$1105`     | `$1906` | `83 6F 19`                                                                                                                | DATA            | Ends at `$196F`                            |
| `$1108`     | `$1909` | `F5 26 61 6C 6C 20 68 61 72 64 77 61 72 65 20 73 70 72 69 74 65 73 3B 20 74 68 65 20 68 69 74 73 20 61 72 65 20 74 68 65` | DATA item       | `"all hardware sprites; the hits are the"` |
| `$1130`     | `$1931` | `F5 17 63 61 72 64 27 73 20 63 6F 6C 6C 69 73 69 6F 6E 20 6D 61 73 6B 73 2E`                                              | DATA item       | `"card's collision masks."`                |
| `$1149`     | `$194A` | `F5 22 3C 2D 20 2D 3E 20 6D 6F 76 65 20 20 53 70 61 63 65 20 66 69 72 65 73 20 20 45 73 63 20 71 75 69 74 73`             | DATA item       | `"<- -> move  Space fires  Esc quits"`     |
| `$116D`     | `$196E` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$116E`     | `$196F` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2016

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$116F`     | `$1970` | `B1 19`                                                                                                                   | Next line       | `$19B1`                                    |
| `$1171`     | `$1972` | `E0 07`                                                                                                                   | Line number     | 2016                                       |
| `$1173`     | `$1974` | `83 B0 19`                                                                                                                | DATA            | Ends at `$19B0`                            |
| `$1176`     | `$1977` | `F5 05 50 41 49 4E 54`                                                                                                    | DATA item       | `"PAINT"`                                  |
| `$117D`     | `$197E` | `EB 00`                                                                                                                   | DATA item       | 0                                          |
| `$117F`     | `$1980` | `F5 05 50 61 69 6E 74`                                                                                                    | DATA item       | `"Paint"`                                  |
| `$1186`     | `$1987` | `F5 26 41 20 70 61 69 6E 74 20 70 72 6F 67 72 61 6D 20 77 69 74 68 20 74 68 65 20 6D 6F 75 73 65 3A 20 50 41 54 38 27 73` | DATA item       | `"A paint program with the mouse: PAT8's"` |
| `$11AE`     | `$19AF` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$11AF`     | `$19B0` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2017

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$11B0`     | `$19B1` | `1E 1A`                                                                                                                | Next line       | `$1A1E`                                   |
| `$11B2`     | `$19B3` | `E1 07`                                                                                                                | Line number     | 2017                                      |
| `$11B4`     | `$19B5` | `83 1D 1A`                                                                                                             | DATA            | Ends at `$1A1D`                           |
| `$11B7`     | `$19B8` | `F5 25 66 69 6C 6C 20 70 61 74 74 65 72 6E 73 2C 20 43 4F 50 59 20 58 4F 52 20 72 75 62 62 65 72 20 62 61 6E 64 73 2C` | DATA item       | `"fill patterns, COPY XOR rubber bands,"` |
| `$11DE`     | `$19DF` | `F5 23 46 49 4C 4C 65 64 20 73 74 72 6F 6B 65 73 2E 20 31 2D 34 20 74 6F 6F 6C 73 20 20 43 20 63 6C 65 61 72 73`       | DATA item       | `"FILLed strokes. 1-4 tools  C clears"`   |
| `$1203`     | `$1A04` | `F5 16 42 20 70 61 70 65 72 3D 70 65 6E 20 20 45 73 63 20 71 75 69 74 73`                                              | DATA item       | `"B paper=pen  Esc quits"`                |
| `$121B`     | `$1A1C` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$121C`     | `$1A1D` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2020

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$121D`     | `$1A1E` | `69 1A`                                                                                                                   | Next line       | `$1A69`                                    |
| `$121F`     | `$1A20` | `E4 07`                                                                                                                   | Line number     | 2020                                       |
| `$1221`     | `$1A22` | `83 68 1A`                                                                                                                | DATA            | Ends at `$1A68`                            |
| `$1224`     | `$1A25` | `F5 0A 50 4C 41 54 46 4F 52 4D 45 52`                                                                                     | DATA item       | `"PLATFORMER"`                             |
| `$1230`     | `$1A31` | `EB 00`                                                                                                                   | DATA item       | 0                                          |
| `$1232`     | `$1A33` | `F5 0A 50 6C 61 74 66 6F 72 6D 65 72`                                                                                     | DATA item       | `"Platformer"`                             |
| `$123E`     | `$1A3F` | `F5 26 41 20 6C 65 76 65 6C 20 38 20 73 63 72 65 65 6E 73 20 77 69 64 65 20 73 63 72 6F 6C 6C 65 64 20 62 79 20 74 68 65` | DATA item       | `"A level 8 screens wide scrolled by the"` |
| `$1266`     | `$1A67` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$1267`     | `$1A68` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2025

| File offset | Address | Bytes                                                                                                                        | Field           | Value                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------- |
| `$1268`     | `$1A69` | `D1 1A`                                                                                                                      | Next line       | `$1AD1`                                     |
| `$126A`     | `$1A6B` | `E9 07`                                                                                                                      | Line number     | 2025                                        |
| `$126C`     | `$1A6D` | `83 D0 1A`                                                                                                                   | DATA            | Ends at `$1AD0`                             |
| `$126F`     | `$1A70` | `F5 27 63 61 72 64 20 28 44 49 53 50 4C 41 59 29 3A 20 61 20 68 65 72 6F 2C 20 62 6C 6F 62 73 20 74 6F 20 73 74 6F 6D 70 2C` | DATA item       | `"card (DISPLAY): a hero, blobs to stomp,"` |
| `$1298`     | `$1A99` | `F5 11 3F 20 62 6C 6F 63 6B 73 20 74 6F 20 62 75 6D 70 2E`                                                                   | DATA item       | `"? blocks to bump."`                       |
| `$12AB`     | `$1AAC` | `F5 21 3C 2D 20 2D 3E 20 72 75 6E 20 20 53 70 61 63 65 20 6A 75 6D 70 73 20 20 45 73 63 20 71 75 69 74 73`                   | DATA item       | `"<- -> run  Space jumps  Esc quits"`       |
| `$12CE`     | `$1ACF` | `00`                                                                                                                         | DATA terminator | `$00`                                       |
| `$12CF`     | `$1AD0` | `00`                                                                                                                         | Line terminator | `$00`                                       |

### Line 2030

| File offset | Address | Bytes                                                                                                                        | Field           | Value                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------- |
| `$12D0`     | `$1AD1` | `1B 1B`                                                                                                                      | Next line       | `$1B1B`                                     |
| `$12D2`     | `$1AD3` | `EE 07`                                                                                                                      | Line number     | 2030                                        |
| `$12D4`     | `$1AD5` | `83 1A 1B`                                                                                                                   | DATA            | Ends at `$1B1A`                             |
| `$12D7`     | `$1AD8` | `F5 04 57 41 4C 4B`                                                                                                          | DATA item       | `"WALK"`                                    |
| `$12DD`     | `$1ADE` | `EB 00`                                                                                                                      | DATA item       | 0                                           |
| `$12DF`     | `$1AE0` | `F5 0E 57 61 6C 6B 69 6E 67 20 73 70 72 69 74 65`                                                                            | DATA item       | `"Walking sprite"`                          |
| `$12EF`     | `$1AF0` | `F5 27 41 20 63 68 61 72 61 63 74 65 72 20 77 61 6C 6B 69 6E 67 3A 20 61 20 73 70 72 69 74 65 20 61 6E 69 6D 61 74 65 64 2C` | DATA item       | `"A character walking: a sprite animated,"` |
| `$1318`     | `$1B19` | `00`                                                                                                                         | DATA terminator | `$00`                                       |
| `$1319`     | `$1B1A` | `00`                                                                                                                         | Line terminator | `$00`                                       |

### Line 2035

| File offset | Address | Bytes                                                                                                         | Field           | Value                                  |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------- | --------------- | -------------------------------------- |
| `$131A`     | `$1B1B` | `7F 1B`                                                                                                       | Next line       | `$1B7F`                                |
| `$131C`     | `$1B1D` | `F3 07`                                                                                                       | Line number     | 2035                                   |
| `$131E`     | `$1B1F` | `83 7E 1B`                                                                                                    | DATA            | Ends at `$1B7E`                        |
| `$1321`     | `$1B22` | `F5 22 66 6C 69 70 70 65 64 2C 20 64 72 61 77 6E 20 62 65 68 69 6E 64 20 61 20 74 72 65 65 20 61 6E 64 20 61` | DATA item       | `"flipped, drawn behind a tree and a"` |
| `$1345`     | `$1B46` | `F5 13 72 6F 63 6B 20 6F 66 20 74 68 65 20 62 69 74 6D 61 70 2E`                                              | DATA item       | `"rock of the bitmap."`                |
| `$135A`     | `$1B5B` | `F5 20 48 6F 6C 64 20 3C 2D 20 6F 72 20 2D 3E 20 74 6F 20 77 61 6C 6B 20 20 45 73 63 20 71 75 69 74 73`       | DATA item       | `"Hold <- or -> to walk  Esc quits"`   |
| `$137C`     | `$1B7D` | `00`                                                                                                          | DATA terminator | `$00`                                  |
| `$137D`     | `$1B7E` | `00`                                                                                                          | Line terminator | `$00`                                  |

### Line 2040

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$137E`     | `$1B7F` | `CE 1B`                                                                                                          | Next line       | `$1BCE`                                 |
| `$1380`     | `$1B81` | `F8 07`                                                                                                          | Line number     | 2040                                    |
| `$1382`     | `$1B83` | `83 CD 1B`                                                                                                       | DATA            | Ends at `$1BCD`                         |
| `$1385`     | `$1B86` | `F5 0A 43 4F 4C 4C 49 53 49 4F 4E 53`                                                                            | DATA item       | `"COLLISIONS"`                          |
| `$1391`     | `$1B92` | `EB 00`                                                                                                          | DATA item       | 0                                       |
| `$1393`     | `$1B94` | `F5 11 53 70 72 69 74 65 20 63 6F 6C 6C 69 73 69 6F 6E 73`                                                       | DATA item       | `"Sprite collisions"`                   |
| `$13A6`     | `$1BA7` | `F5 23 38 20 62 61 6C 6C 73 20 62 6F 75 6E 63 69 6E 67 20 61 63 72 6F 73 73 20 62 6C 6F 63 6B 73 3A 20 74 68 65` | DATA item       | `"8 balls bouncing across blocks: the"` |
| `$13CB`     | `$1BCC` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$13CC`     | `$1BCD` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2045

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$13CD`     | `$1BCE` | `2C 1C`                                                                                                                   | Next line       | `$1C2C`                                    |
| `$13CF`     | `$1BD0` | `FD 07`                                                                                                                   | Line number     | 2045                                       |
| `$13D1`     | `$1BD2` | `83 2B 1C`                                                                                                                | DATA            | Ends at `$1C2B`                            |
| `$13D4`     | `$1BD5` | `F5 26 70 61 6E 65 6C 20 6C 69 67 68 74 73 20 74 68 65 20 63 6F 6C 6C 69 73 69 6F 6E 20 62 69 74 73 2C 20 77 68 69 74 65` | DATA item       | `"panel lights the collision bits, white"` |
| `$13FC`     | `$1BFD` | `F5 1B 61 20 62 61 6C 6C 20 68 69 74 2C 20 72 65 64 20 74 68 65 20 62 69 74 6D 61 70 2E`                                  | DATA item       | `"a ball hit, red the bitmap."`            |
| `$1419`     | `$1C1A` | `F5 0E 41 20 6B 65 79 20 73 74 6F 70 73 20 69 74`                                                                         | DATA item       | `"A key stops it"`                         |
| `$1429`     | `$1C2A` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$142A`     | `$1C2B` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2050

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$142B`     | `$1C2C` | `72 1C`                                                                                                          | Next line       | `$1C72`                                 |
| `$142D`     | `$1C2E` | `02 08`                                                                                                          | Line number     | 2050                                    |
| `$142F`     | `$1C30` | `83 71 1C`                                                                                                       | DATA            | Ends at `$1C71`                         |
| `$1432`     | `$1C33` | `F5 06 45 58 50 41 4E 44`                                                                                        | DATA item       | `"EXPAND"`                              |
| `$143A`     | `$1C3B` | `EB 00`                                                                                                          | DATA item       | 0                                       |
| `$143C`     | `$1C3D` | `F5 0C 31 62 70 70 20 74 6F 20 38 62 70 70`                                                                      | DATA item       | `"1bpp to 8bpp"`                        |
| `$144A`     | `$1C4B` | `F5 23 45 58 50 41 4E 44 3A 20 61 20 31 62 70 70 20 66 72 61 6D 65 20 66 72 6F 6D 20 74 68 65 20 2F 2F 65 27 73` | DATA item       | `"EXPAND: a 1bpp frame from the //e's"` |
| `$146F`     | `$1C70` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$1470`     | `$1C71` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2055

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$1471`     | `$1C72` | `D4 1C`                                                                                                                | Next line       | `$1CD4`                                   |
| `$1473`     | `$1C74` | `07 08`                                                                                                                | Line number     | 2055                                      |
| `$1475`     | `$1C76` | `83 D3 1C`                                                                                                             | DATA            | Ends at `$1CD3`                           |
| `$1478`     | `$1C79` | `F5 25 6D 65 6D 6F 72 79 20 74 6F 20 38 62 70 70 20 69 6E 20 56 52 41 4D 2C 20 61 20 74 65 78 74 20 69 6E 20 74 68 65` | DATA item       | `"memory to 8bpp in VRAM, a text in the"` |
| `$149F`     | `$1CA0` | `F5 1E 63 61 72 64 27 73 20 52 4F 4D 20 66 6F 6E 74 2C 20 69 6E 20 33 32 30 78 32 30 30 78 38 2E`                      | DATA item       | `"card's ROM font, in 320x200x8."`        |
| `$14BF`     | `$1CC0` | `F5 10 41 20 6B 65 79 20 63 6F 6D 65 73 20 62 61 63 6B`                                                                | DATA item       | `"A key comes back"`                      |
| `$14D1`     | `$1CD2` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$14D2`     | `$1CD3` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2080

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$14D3`     | `$1CD4` | `17 1D`                                                                                                          | Next line       | `$1D17`                                 |
| `$14D5`     | `$1CD6` | `20 08`                                                                                                          | Line number     | 2080                                    |
| `$14D7`     | `$1CD8` | `83 16 1D`                                                                                                       | DATA            | Ends at `$1D16`                         |
| `$14DA`     | `$1CDB` | `F5 05 46 4F 4E 54 53`                                                                                           | DATA item       | `"FONTS"`                               |
| `$14E1`     | `$1CE2` | `EB 00`                                                                                                          | DATA item       | 0                                       |
| `$14E3`     | `$1CE4` | `F5 0A 46 6F 75 72 20 66 6F 6E 74 73`                                                                            | DATA item       | `"Four fonts"`                          |
| `$14EF`     | `$1CF0` | `F5 23 46 6F 75 72 20 66 6F 6E 74 73 20 73 77 69 74 63 68 65 64 20 62 79 20 61 20 6B 65 79 3A 20 30 20 74 68 65` | DATA item       | `"Four fonts switched by a key: 0 the"` |
| `$1514`     | `$1D15` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$1515`     | `$1D16` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2085

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$1516`     | `$1D17` | `7A 1D`                                                                                                          | Next line       | `$1D7A`                                 |
| `$1518`     | `$1D19` | `25 08`                                                                                                          | Line number     | 2085                                    |
| `$151A`     | `$1D1B` | `83 79 1D`                                                                                                       | DATA            | Ends at `$1D79`                         |
| `$151D`     | `$1D1E` | `F5 23 52 4F 4D 27 73 2C 20 31 2D 33 20 42 6F 73 73 2C 20 50 69 78 65 6C 6F 6E 2C 20 74 68 65 20 64 65 62 75 67` | DATA item       | `"ROM's, 1-3 Boss, Pixelon, the debug"` |
| `$1542`     | `$1D43` | `F5 20 62 61 72 27 73 2E 20 45 73 63 20 71 75 69 74 73 20 28 74 68 65 20 66 6F 6E 74 20 6B 65 70 74 3B`          | DATA item       | `"bar's. Esc quits (the font kept;"`    |
| `$1564`     | `$1D65` | `F5 11 52 65 73 65 74 3A 20 74 68 65 20 52 4F 4D 27 73 29`                                                       | DATA item       | `"Reset: the ROM's)"`                   |
| `$1577`     | `$1D78` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$1578`     | `$1D79` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2090

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$1579`     | `$1D7A` | `C9 1D`                                                                                                                | Next line       | `$1DC9`                                   |
| `$157B`     | `$1D7C` | `2A 08`                                                                                                                | Line number     | 2090                                      |
| `$157D`     | `$1D7E` | `83 C8 1D`                                                                                                             | DATA            | Ends at `$1DC8`                           |
| `$1580`     | `$1D81` | `F5 0B 53 43 52 4F 4C 4C 2E 54 45 58 54`                                                                               | DATA item       | `"SCROLL.TEXT"`                           |
| `$158D`     | `$1D8E` | `EB 00`                                                                                                                | DATA item       | 0                                         |
| `$158F`     | `$1D90` | `F5 0E 53 63 72 6F 6C 6C 69 6E 67 20 74 65 78 74`                                                                      | DATA item       | `"Scrolling text"`                        |
| `$159F`     | `$1DA0` | `F5 25 54 68 65 20 74 65 78 74 20 73 63 72 65 65 6E 20 73 63 72 6F 6C 6C 65 64 20 62 79 20 74 68 65 20 63 61 72 64 2C` | DATA item       | `"The text screen scrolled by the card,"` |
| `$15C6`     | `$1DC7` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$15C7`     | `$1DC8` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2095

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$15C8`     | `$1DC9` | `1E 1E`                                                                                                          | Next line       | `$1E1E`                                 |
| `$15CA`     | `$1DCB` | `2F 08`                                                                                                          | Line number     | 2095                                    |
| `$15CC`     | `$1DCD` | `83 1D 1E`                                                                                                       | DATA            | Ends at `$1E1D`                         |
| `$15CF`     | `$1DD0` | `F5 23 61 20 64 6F 74 20 61 74 20 61 20 74 69 6D 65 2C 20 61 6E 79 20 77 61 79 2C 20 77 72 61 70 70 69 6E 67 2E` | DATA item       | `"a dot at a time, any way, wrapping."` |
| `$15F4`     | `$1DF5` | `F5 00`                                                                                                          | DATA item       | `""`                                    |
| `$15F6`     | `$1DF7` | `F5 23 41 72 72 6F 77 73 20 70 75 73 68 20 20 53 70 61 63 65 20 73 74 6F 70 73 20 20 45 73 63 20 71 75 69 74 73` | DATA item       | `"Arrows push  Space stops  Esc quits"` |
| `$161B`     | `$1E1C` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$161C`     | `$1E1D` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2100

| File offset | Address | Bytes                                                                                                         | Field           | Value                                  |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------- | --------------- | -------------------------------------- |
| `$161D`     | `$1E1E` | `68 1E`                                                                                                       | Next line       | `$1E68`                                |
| `$161F`     | `$1E20` | `34 08`                                                                                                       | Line number     | 2100                                   |
| `$1621`     | `$1E22` | `83 67 1E`                                                                                                    | DATA            | Ends at `$1E67`                        |
| `$1624`     | `$1E25` | `F5 0A 53 43 52 4F 4C 4C 2E 4C 4F 47`                                                                         | DATA item       | `"SCROLL.LOG"`                         |
| `$1630`     | `$1E31` | `EB 00`                                                                                                       | DATA item       | 0                                      |
| `$1632`     | `$1E33` | `F5 0D 53 63 72 6F 6C 6C 69 6E 67 20 6C 6F 67`                                                                | DATA item       | `"Scrolling log"`                      |
| `$1641`     | `$1E42` | `F5 22 41 20 6C 6F 67 20 77 69 6E 64 6F 77 20 73 63 72 6F 6C 6C 69 6E 67 20 75 70 20 61 73 20 6C 69 6E 65 73` | DATA item       | `"A log window scrolling up as lines"` |
| `$1665`     | `$1E66` | `00`                                                                                                          | DATA terminator | `$00`                                  |
| `$1666`     | `$1E67` | `00`                                                                                                          | Line terminator | `$00`                                  |

### Line 2105

| File offset | Address | Bytes                                                                                                                        | Field           | Value                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------- |
| `$1667`     | `$1E68` | `BD 1E`                                                                                                                      | Next line       | `$1EBD`                                     |
| `$1669`     | `$1E6A` | `39 08`                                                                                                                      | Line number     | 2105                                        |
| `$166B`     | `$1E6C` | `83 BC 1E`                                                                                                                   | DATA            | Ends at `$1EBC`                             |
| `$166E`     | `$1E6F` | `F5 27 61 72 72 69 76 65 3A 20 61 20 72 69 6E 67 20 6F 66 20 56 52 41 4D 2C 20 6E 6F 74 68 69 6E 67 20 63 6F 70 69 65 64 2E` | DATA item       | `"arrive: a ring of VRAM, nothing copied."` |
| `$1697`     | `$1E98` | `F5 00`                                                                                                                      | DATA item       | `""`                                        |
| `$1699`     | `$1E9A` | `F5 1F 53 70 61 63 65 3A 20 61 20 62 75 72 73 74 20 6F 66 20 32 30 20 20 45 73 63 20 71 75 69 74 73`                         | DATA item       | `"Space: a burst of 20  Esc quits"`         |
| `$16BA`     | `$1EBB` | `00`                                                                                                                         | DATA terminator | `$00`                                       |
| `$16BB`     | `$1EBC` | `00`                                                                                                                         | Line terminator | `$00`                                       |

### Line 2110

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$16BC`     | `$1EBD` | `15 1F`                                                                                                                | Next line       | `$1F15`                                   |
| `$16BE`     | `$1EBF` | `3E 08`                                                                                                                | Line number     | 2110                                      |
| `$16C0`     | `$1EC1` | `83 14 1F`                                                                                                             | DATA            | Ends at `$1F14`                           |
| `$16C3`     | `$1EC4` | `F5 0F 53 43 52 4F 4C 4C 2E 4C 4F 47 2E 54 45 58 54`                                                                   | DATA item       | `"SCROLL.LOG.TEXT"`                       |
| `$16D4`     | `$1ED5` | `EB 00`                                                                                                                | DATA item       | 0                                         |
| `$16D6`     | `$1ED7` | `F5 13 53 63 72 6F 6C 6C 69 6E 67 20 6C 6F 67 2C 20 74 65 78 74`                                                       | DATA item       | `"Scrolling log, text"`                   |
| `$16EB`     | `$1EEC` | `F5 25 54 68 65 20 6C 6F 67 20 69 6E 20 74 68 65 20 2F 2F 65 27 73 20 74 65 78 74 2C 20 61 20 64 6F 74 20 61 74 20 61` | DATA item       | `"The log in the //e's text, a dot at a"` |
| `$1712`     | `$1F13` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$1713`     | `$1F14` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2115

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$1714`     | `$1F15` | `89 1F`                                                                                                                | Next line       | `$1F89`                                   |
| `$1716`     | `$1F17` | `43 08`                                                                                                                | Line number     | 2115                                      |
| `$1718`     | `$1F19` | `83 88 1F`                                                                                                             | DATA            | Ends at `$1F88`                           |
| `$171B`     | `$1F1C` | `F5 25 74 69 6D 65 3A 20 74 68 65 20 72 6F 77 20 68 61 6C 66 20 69 6E 2C 20 68 61 6C 66 20 6F 75 74 20 64 72 61 77 6E` | DATA item       | `"time: the row half in, half out drawn"` |
| `$1742`     | `$1F43` | `F5 21 69 6E 20 73 6F 66 74 20 63 68 61 72 61 63 74 65 72 73 20 6F 66 20 61 20 52 41 4D 20 66 6F 6E 74 2E`             | DATA item       | `"in soft characters of a RAM font."`     |
| `$1765`     | `$1F66` | `F5 1F 53 70 61 63 65 3A 20 61 20 62 75 72 73 74 20 6F 66 20 32 30 20 20 45 73 63 20 71 75 69 74 73`                   | DATA item       | `"Space: a burst of 20  Esc quits"`       |
| `$1786`     | `$1F87` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$1787`     | `$1F88` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2120

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$1788`     | `$1F89` | `DC 1F`                                                                                                                | Next line       | `$1FDC`                                   |
| `$178A`     | `$1F8B` | `48 08`                                                                                                                | Line number     | 2120                                      |
| `$178C`     | `$1F8D` | `83 DB 1F`                                                                                                             | DATA            | Ends at `$1FDB`                           |
| `$178F`     | `$1F90` | `F5 0A 43 4F 4C 4F 55 52 53 2E 34 30`                                                                                  | DATA item       | `"COLOURS.40"`                            |
| `$179B`     | `$1F9C` | `EB 01`                                                                                                                | DATA item       | 1                                         |
| `$179D`     | `$1F9E` | `F5 13 43 6F 6C 6F 75 72 73 2C 20 34 30 20 63 6F 6C 75 6D 6E 73`                                                       | DATA item       | `"Colours, 40 columns"`                   |
| `$17B2`     | `$1FB3` | `F5 25 54 68 65 20 63 61 72 64 27 73 20 63 6F 6E 73 6F 6C 65 3A 20 74 68 65 20 2F 2F 65 27 73 20 74 65 78 74 20 69 6E` | DATA item       | `"The card's console: the //e's text in"` |
| `$17D9`     | `$1FDA` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$17DA`     | `$1FDB` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2125

| File offset | Address | Bytes                                                                                                               | Field           | Value                                    |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------- | --------------- | ---------------------------------------- |
| `$17DB`     | `$1FDC` | `40 20`                                                                                                             | Next line       | `$2040`                                  |
| `$17DD`     | `$1FDE` | `4D 08`                                                                                                             | Line number     | 2125                                     |
| `$17DF`     | `$1FE0` | `83 3F 20`                                                                                                          | DATA            | Ends at `$203F`                          |
| `$17E2`     | `$1FE3` | `F5 24 31 36 20 63 6F 6C 6F 75 72 73 2C 20 61 20 70 65 6E 20 61 6E 64 20 61 20 62 61 63 6B 67 72 6F 75 6E 64 20 61` | DATA item       | `"16 colours, a pen and a background a"` |
| `$1808`     | `$2009` | `F5 1C 63 65 6C 6C 2E 20 49 74 20 65 6E 64 73 20 61 74 20 74 68 65 20 70 72 6F 6D 70 74 3A`                         | DATA item       | `"cell. It ends at the prompt:"`         |
| `$1826`     | `$2027` | `F5 15 52 55 4E 20 44 45 4D 4F 20 74 6F 20 63 6F 6D 65 20 62 61 63 6B`                                              | DATA item       | `"RUN DEMO to come back"`                |
| `$183D`     | `$203E` | `00`                                                                                                                | DATA terminator | `$00`                                    |
| `$183E`     | `$203F` | `00`                                                                                                                | Line terminator | `$00`                                    |

### Line 2130

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$183F`     | `$2040` | `93 20`                                                                                                                | Next line       | `$2093`                                   |
| `$1841`     | `$2042` | `52 08`                                                                                                                | Line number     | 2130                                      |
| `$1843`     | `$2044` | `83 92 20`                                                                                                             | DATA            | Ends at `$2092`                           |
| `$1846`     | `$2047` | `F5 0A 43 4F 4C 4F 55 52 53 2E 38 30`                                                                                  | DATA item       | `"COLOURS.80"`                            |
| `$1852`     | `$2053` | `EB 01`                                                                                                                | DATA item       | 1                                         |
| `$1854`     | `$2055` | `F5 13 43 6F 6C 6F 75 72 73 2C 20 38 30 20 63 6F 6C 75 6D 6E 73`                                                       | DATA item       | `"Colours, 80 columns"`                   |
| `$1869`     | `$206A` | `F5 25 54 68 65 20 63 61 72 64 27 73 20 63 6F 6E 73 6F 6C 65 20 69 6E 20 38 30 20 63 6F 6C 75 6D 6E 73 3A 20 61 6C 6C` | DATA item       | `"The card's console in 80 columns: all"` |
| `$1890`     | `$2091` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$1891`     | `$2092` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2135

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$1892`     | `$2093` | `E8 20`                                                                                                                   | Next line       | `$20E8`                                    |
| `$1894`     | `$2095` | `57 08`                                                                                                                   | Line number     | 2135                                       |
| `$1896`     | `$2097` | `83 E7 20`                                                                                                                | DATA            | Ends at `$20E7`                            |
| `$1899`     | `$209A` | `F5 26 74 68 65 20 70 65 6E 20 2F 20 62 61 63 6B 67 72 6F 75 6E 64 20 70 61 69 72 73 2E 20 49 74 20 65 6E 64 73 20 61 74` | DATA item       | `"the pen / background pairs. It ends at"` |
| `$18C1`     | `$20C2` | `F5 0B 74 68 65 20 70 72 6F 6D 70 74 3A`                                                                                  | DATA item       | `"the prompt:"`                            |
| `$18CE`     | `$20CF` | `F5 15 52 55 4E 20 44 45 4D 4F 20 74 6F 20 63 6F 6D 65 20 62 61 63 6B`                                                    | DATA item       | `"RUN DEMO to come back"`                  |
| `$18E5`     | `$20E6` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$18E6`     | `$20E7` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2140

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$18E7`     | `$20E8` | `32 21`                                                                                                          | Next line       | `$2132`                                 |
| `$18E9`     | `$20EA` | `5C 08`                                                                                                          | Line number     | 2140                                    |
| `$18EB`     | `$20EC` | `83 31 21`                                                                                                       | DATA            | Ends at `$2131`                         |
| `$18EE`     | `$20EF` | `F5 09 49 4D 55 2E 54 49 4D 45 52`                                                                               | DATA item       | `"IMU.TIMER"`                           |
| `$18F9`     | `$20FA` | `EB 00`                                                                                                          | DATA item       | 0                                       |
| `$18FB`     | `$20FC` | `F5 0D 56 65 63 74 6F 72 65 64 20 49 52 51 73`                                                                   | DATA item       | `"Vectored IRQs"`                       |
| `$190A`     | `$210B` | `F5 23 54 68 65 20 49 4D 55 27 73 20 74 69 6D 65 72 20 74 69 63 6B 73 20 65 76 65 72 79 20 73 65 63 6F 6E 64 3B` | DATA item       | `"The IMU's timer ticks every second;"` |
| `$192F`     | `$2130` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$1930`     | `$2131` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2145

| File offset | Address | Bytes                                                                                                         | Field           | Value                                  |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------- | --------------- | -------------------------------------- |
| `$1931`     | `$2132` | `90 21`                                                                                                       | Next line       | `$2190`                                |
| `$1933`     | `$2134` | `61 08`                                                                                                       | Line number     | 2145                                   |
| `$1935`     | `$2136` | `83 8F 21`                                                                                                    | DATA            | Ends at `$218F`                        |
| `$1938`     | `$2139` | `F5 22 69 74 73 20 68 61 6E 64 6C 65 72 20 63 6F 75 6E 74 73 20 74 68 65 6D 20 61 74 20 74 68 65 20 74 6F 70` | DATA item       | `"its handler counts them at the top"` |
| `$195C`     | `$215D` | `F5 1F 72 69 67 68 74 20 6F 66 20 74 68 65 20 73 63 72 65 65 6E 2C 20 6F 6E 20 61 6E 64 20 6F 6E 2E`          | DATA item       | `"right of the screen, on and on."`    |
| `$197D`     | `$217E` | `F5 0E 52 65 73 65 74 20 73 74 6F 70 73 20 69 74`                                                             | DATA item       | `"Reset stops it"`                     |
| `$198D`     | `$218E` | `00`                                                                                                          | DATA terminator | `$00`                                  |
| `$198E`     | `$218F` | `00`                                                                                                          | Line terminator | `$00`                                  |

### Line 2150

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$198F`     | `$2190` | `D6 21`                                                                                                          | Next line       | `$21D6`                                 |
| `$1991`     | `$2192` | `66 08`                                                                                                          | Line number     | 2150                                    |
| `$1993`     | `$2194` | `83 D5 21`                                                                                                       | DATA            | Ends at `$21D5`                         |
| `$1996`     | `$2197` | `F5 08 50 4C 41 59 2E 4D 4F 44`                                                                                  | DATA item       | `"PLAY.MOD"`                            |
| `$19A0`     | `$21A1` | `EB 02`                                                                                                          | DATA item       | 2                                       |
| `$19A2`     | `$21A3` | `F5 0A 4D 4F 44 20 70 6C 61 79 65 72`                                                                            | DATA item       | `"MOD player"`                          |
| `$19AE`     | `$21AF` | `F5 23 54 68 65 20 73 6F 75 6E 64 20 63 61 72 64 27 73 20 4D 4F 44 20 70 6C 61 79 65 72 20 61 6E 64 20 69 74 73` | DATA item       | `"The sound card's MOD player and its"` |
| `$19D3`     | `$21D4` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$19D4`     | `$21D5` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2155

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$19D5`     | `$21D6` | `00 00`                                                                                                                   | Next line       | `$0000` (last line)                        |
| `$19D7`     | `$21D8` | `6B 08`                                                                                                                   | Line number     | 2155                                       |
| `$19D9`     | `$21DA` | `83 3F 22`                                                                                                                | DATA            | Ends at `$223F`                            |
| `$19DC`     | `$21DD` | `F5 26 74 72 61 63 6B 65 72 20 76 69 65 77 3A 20 6F 70 65 6E 20 61 20 73 6F 6E 67 20 6F 66 20 74 68 65 20 53 4F 4E 47 53` | DATA item       | `"tracker view: open a song of the SONGS"` |
| `$1A04`     | `$2205` | `F5 20 66 6F 6C 64 65 72 2E 20 49 74 20 65 6E 64 73 20 69 6E 20 69 74 73 20 6F 77 6E 20 6D 65 6E 75 3A`                   | DATA item       | `"folder. It ends in its own menu:"`       |
| `$1A26`     | `$2227` | `F5 15 52 55 4E 20 44 45 4D 4F 20 74 6F 20 63 6F 6D 65 20 62 61 63 6B`                                                    | DATA item       | `"RUN DEMO to come back"`                  |
| `$1A3D`     | `$223E` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$1A3E`     | `$223F` | `00`                                                                                                                      | Line terminator | `$00`                                      |
