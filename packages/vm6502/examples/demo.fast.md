# Applesoft2 fast-form program

Load address `$0801` · 6705 bytes · 92 lines · 36 DATA statements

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
| `$000F`     | `$0810` | `32 22` | Program end (exclusive)    | `$2232`   |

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
| `$006A`     | `$086B` | `C0 15 D1 07` | DATA pointer | `$15C0` (file offset `$0DBF`), line 2001, token at `$15BD` |
| `$006E`     | `$086F` | `0A 16 D2 07` | DATA pointer | `$160A` (file offset `$0E09`), line 2002, token at `$1607` |
| `$0072`     | `$0873` | `6B 16 D3 07` | DATA pointer | `$166B` (file offset `$0E6A`), line 2003, token at `$1668` |
| `$0076`     | `$0877` | `B6 16 D4 07` | DATA pointer | `$16B6` (file offset `$0EB5`), line 2004, token at `$16B3` |
| `$007A`     | `$087B` | `1D 17 D5 07` | DATA pointer | `$171D` (file offset `$0F1C`), line 2005, token at `$171A` |
| `$007E`     | `$087F` | `68 17 D6 07` | DATA pointer | `$1768` (file offset `$0F67`), line 2006, token at `$1765` |
| `$0082`     | `$0883` | `E1 17 D7 07` | DATA pointer | `$17E1` (file offset `$0FE0`), line 2007, token at `$17DE` |
| `$0086`     | `$0887` | `2E 18 D8 07` | DATA pointer | `$182E` (file offset `$102D`), line 2008, token at `$182B` |
| `$008A`     | `$088B` | `AD 18 DA 07` | DATA pointer | `$18AD` (file offset `$10AC`), line 2010, token at `$18AA` |
| `$008E`     | `$088F` | `FB 18 DF 07` | DATA pointer | `$18FB` (file offset `$10FA`), line 2015, token at `$18F8` |
| `$0092`     | `$0893` | `69 19 E0 07` | DATA pointer | `$1969` (file offset `$1168`), line 2016, token at `$1966` |
| `$0096`     | `$0897` | `AA 19 E1 07` | DATA pointer | `$19AA` (file offset `$11A9`), line 2017, token at `$19A7` |
| `$009A`     | `$089B` | `17 1A E4 07` | DATA pointer | `$1A17` (file offset `$1216`), line 2020, token at `$1A14` |
| `$009E`     | `$089F` | `62 1A E9 07` | DATA pointer | `$1A62` (file offset `$1261`), line 2025, token at `$1A5F` |
| `$00A2`     | `$08A3` | `CA 1A EE 07` | DATA pointer | `$1ACA` (file offset `$12C9`), line 2030, token at `$1AC7` |
| `$00A6`     | `$08A7` | `14 1B F3 07` | DATA pointer | `$1B14` (file offset `$1313`), line 2035, token at `$1B11` |
| `$00AA`     | `$08AB` | `78 1B F8 07` | DATA pointer | `$1B78` (file offset `$1377`), line 2040, token at `$1B75` |
| `$00AE`     | `$08AF` | `C7 1B FD 07` | DATA pointer | `$1BC7` (file offset `$13C6`), line 2045, token at `$1BC4` |
| `$00B2`     | `$08B3` | `25 1C 02 08` | DATA pointer | `$1C25` (file offset `$1424`), line 2050, token at `$1C22` |
| `$00B6`     | `$08B7` | `6B 1C 07 08` | DATA pointer | `$1C6B` (file offset `$146A`), line 2055, token at `$1C68` |
| `$00BA`     | `$08BB` | `CD 1C 20 08` | DATA pointer | `$1CCD` (file offset `$14CC`), line 2080, token at `$1CCA` |
| `$00BE`     | `$08BF` | `10 1D 25 08` | DATA pointer | `$1D10` (file offset `$150F`), line 2085, token at `$1D0D` |
| `$00C2`     | `$08C3` | `73 1D 2A 08` | DATA pointer | `$1D73` (file offset `$1572`), line 2090, token at `$1D70` |
| `$00C6`     | `$08C7` | `C2 1D 2F 08` | DATA pointer | `$1DC2` (file offset `$15C1`), line 2095, token at `$1DBF` |
| `$00CA`     | `$08CB` | `17 1E 34 08` | DATA pointer | `$1E17` (file offset `$1616`), line 2100, token at `$1E14` |
| `$00CE`     | `$08CF` | `61 1E 39 08` | DATA pointer | `$1E61` (file offset `$1660`), line 2105, token at `$1E5E` |
| `$00D2`     | `$08D3` | `B6 1E 3E 08` | DATA pointer | `$1EB6` (file offset `$16B5`), line 2110, token at `$1EB3` |
| `$00D6`     | `$08D7` | `0E 1F 43 08` | DATA pointer | `$1F0E` (file offset `$170D`), line 2115, token at `$1F0B` |
| `$00DA`     | `$08DB` | `82 1F 48 08` | DATA pointer | `$1F82` (file offset `$1781`), line 2120, token at `$1F7F` |
| `$00DE`     | `$08DF` | `D5 1F 4D 08` | DATA pointer | `$1FD5` (file offset `$17D4`), line 2125, token at `$1FD2` |
| `$00E2`     | `$08E3` | `39 20 52 08` | DATA pointer | `$2039` (file offset `$1838`), line 2130, token at `$2036` |
| `$00E6`     | `$08E7` | `8C 20 57 08` | DATA pointer | `$208C` (file offset `$188B`), line 2135, token at `$2089` |
| `$00EA`     | `$08EB` | `E1 20 5C 08` | DATA pointer | `$20E1` (file offset `$18E0`), line 2140, token at `$20DE` |
| `$00EE`     | `$08EF` | `2B 21 61 08` | DATA pointer | `$212B` (file offset `$192A`), line 2145, token at `$2128` |
| `$00F2`     | `$08F3` | `89 21 66 08` | DATA pointer | `$2189` (file offset `$1988`), line 2150, token at `$2186` |
| `$00F6`     | `$08F7` | `CF 21 6B 08` | DATA pointer | `$21CF` (file offset `$19CE`), line 2155, token at `$21CC` |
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

| File offset | Address | Bytes                                                                                                                                                                                                                                                                                                               | Field           | Value                                                                                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------- | ---------------------------------------------------------------------------------------------------------- |
| `$012F`     | `$0930` | `9C 09`                                                                                                                                                                                                                                                                                                             | Next line       | `$099C`                                                                                                    |
| `$0131`     | `$0932` | `0A 00`                                                                                                                                                                                                                                                                                                             | Line number     | 10                                                                                                         |
| `$0133`     | `$0934` | `AA`                                                                                                                                                                                                                                                                                                                | Keyword         | `REM`                                                                                                      |
| `$0134`     | `$0935` | `20 44 45 4D 4F 3A 20 41 4E 20 41 50 50 4C 45 53 4F 46 54 32 20 4D 45 4E 55 20 4F 46 20 54 48 45 20 45 58 41 4D 50 4C 45 53 20 42 53 41 56 45 44 20 49 4E 20 54 48 45 20 44 49 53 4B 27 53 20 45 58 41 4D 50 4C 45 53 20 46 4F 4C 44 45 52 20 28 45 58 41 4D 50 4C 45 53 2F 2A 2E 41 53 4D 2C 20 2A 2E 42 41 53 29` | Comment text    | `" DEMO: AN APPLESOFT2 MENU OF THE EXAMPLES BSAVED IN THE DISK'S EXAMPLES FOLDER (EXAMPLES/*.ASM, *.BAS)"` |
| `$019A`     | `$099B` | `00`                                                                                                                                                                                                                                                                                                                | Line terminator | `$00`                                                                                                      |

### Line 20

| File offset | Address | Bytes                                                                                                                                                                                                                                                                                                                                                                        | Field           | Value                                                                                                                           |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------------------------------------------------------------------------------------------- |
| `$019B`     | `$099C` | `1B 0A`                                                                                                                                                                                                                                                                                                                                                                      | Next line       | `$0A1B`                                                                                                                         |
| `$019D`     | `$099E` | `14 00`                                                                                                                                                                                                                                                                                                                                                                      | Line number     | 20                                                                                                                              |
| `$019F`     | `$09A0` | `AA`                                                                                                                                                                                                                                                                                                                                                                         | Keyword         | `REM`                                                                                                                           |
| `$01A0`     | `$09A1` | `20 42 55 49 4C 44 20 57 49 54 48 20 42 41 53 32 54 4F 4B 20 2D 2D 46 41 53 54 20 41 4E 44 20 43 4F 50 59 20 44 45 4D 4F 2E 46 41 53 54 20 54 4F 20 54 48 45 20 56 4F 4C 55 4D 45 27 53 20 52 4F 4F 54 2E 20 41 54 20 54 48 45 20 41 53 4F 46 54 32 20 53 48 45 4C 4C 20 54 59 50 45 20 42 41 53 49 43 2C 20 54 48 45 4E 20 52 55 4E 20 22 44 45 4D 4F 2E 46 41 53 54 22 2E` | Comment text    | `" BUILD WITH BAS2TOK --FAST AND COPY DEMO.FAST TO THE VOLUME'S ROOT. AT THE ASOFT2 SHELL TYPE BASIC, THEN RUN \"DEMO.FAST\"."` |
| `$0219`     | `$0A1A` | `00`                                                                                                                                                                                                                                                                                                                                                                         | Line terminator | `$00`                                                                                                                           |

### Line 30

| File offset | Address | Bytes                                                                                                                                                                                                                                                                                                                                             | Field           | Value                                                                                                                |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------- | -------------------------------------------------------------------------------------------------------------------- |
| `$021A`     | `$0A1B` | `91 0A`                                                                                                                                                                                                                                                                                                                                           | Next line       | `$0A91`                                                                                                              |
| `$021C`     | `$0A1D` | `1E 00`                                                                                                                                                                                                                                                                                                                                           | Line number     | 30                                                                                                                   |
| `$021E`     | `$0A1F` | `AA`                                                                                                                                                                                                                                                                                                                                              | Keyword         | `REM`                                                                                                                |
| `$021F`     | `$0A20` | `20 41 20 42 49 4E 41 52 59 20 52 55 4E 2C 20 54 48 45 20 4D 45 4E 55 20 49 53 20 52 55 4E 20 41 47 41 49 4E 20 28 41 20 44 45 4D 4F 20 4D 41 59 20 48 41 56 45 20 55 53 45 44 20 41 50 50 4C 45 53 4F 46 54 27 53 20 5A 45 52 4F 20 50 41 47 45 29 3A 20 49 54 53 20 43 48 4F 49 43 45 20 4B 45 50 54 20 41 54 20 24 33 43 46 20 28 39 37 35 29` | Comment text    | `" A BINARY RUN, THE MENU IS RUN AGAIN (A DEMO MAY HAVE USED APPLESOFT'S ZERO PAGE): ITS CHOICE KEPT AT $3CF (975)"` |
| `$028F`     | `$0A90` | `00`                                                                                                                                                                                                                                                                                                                                              | Line terminator | `$00`                                                                                                                |

### Line 32

| File offset | Address | Bytes                                                                                                                                                                                                                                                                                                                                                                                                               | Field           | Value                                                                                                                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------------------------------------------------------------------------------------------------------ |
| `$0290`     | `$0A91` | `1D 0B`                                                                                                                                                                                                                                                                                                                                                                                                             | Next line       | `$0B1D`                                                                                                                                    |
| `$0292`     | `$0A93` | `20 00`                                                                                                                                                                                                                                                                                                                                                                                                             | Line number     | 32                                                                                                                                         |
| `$0294`     | `$0A95` | `AA`                                                                                                                                                                                                                                                                                                                                                                                                                | Keyword         | `REM`                                                                                                                                      |
| `$0295`     | `$0A96` | `20 4C 4F 4D 45 4D 3A 20 24 32 43 30 30 2C 20 41 42 4F 56 45 20 4D 45 4E 55 2E 46 58 20 28 24 32 34 30 30 2D 24 32 42 46 46 2C 20 45 58 41 4D 50 4C 45 53 2F 44 45 4D 4F 2D 4D 45 4E 55 2E 41 53 4D 3A 20 54 48 45 20 26 20 43 4F 4D 4D 41 4E 44 53 20 44 52 41 57 49 4E 47 20 54 48 45 20 4D 45 4E 55 29 3B 20 54 48 49 53 20 50 52 4F 47 52 41 4D 20 4D 55 53 54 20 45 4E 44 20 42 45 4C 4F 57 20 24 32 34 30 30` | Comment text    | `" LOMEM: $2C00, ABOVE MENU.FX ($2400-$2BFF, EXAMPLES/DEMO-MENU.ASM: THE & COMMANDS DRAWING THE MENU); THIS PROGRAM MUST END BELOW $2400"` |
| `$031B`     | `$0B1C` | `00`                                                                                                                                                                                                                                                                                                                                                                                                                | Line terminator | `$00`                                                                                                                                      |

### Line 34

| File offset | Address | Bytes      | Field           | Value    |
| ----------- | ------- | ---------- | --------------- | -------- |
| `$031C`     | `$0B1D` | `26 0B`    | Next line       | `$0B26`  |
| `$031E`     | `$0B1F` | `22 00`    | Line number     | 34       |
| `$0320`     | `$0B21` | `A0`       | Keyword         | `LOMEM:` |
| `$0321`     | `$0B22` | `EE 00 2C` | 16-bit integer  | 11264    |
| `$0324`     | `$0B25` | `00`       | Line terminator | `$00`    |

### Line 35

| File offset | Address | Bytes                                                                                                                                                                                                                                                                                                      | Field           | Value                                                                                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------------------------------------------------------------------- |
| `$0325`     | `$0B26` | `8F 0B`                                                                                                                                                                                                                                                                                                    | Next line       | `$0B8F`                                                                                                 |
| `$0327`     | `$0B28` | `23 00`                                                                                                                                                                                                                                                                                                    | Line number     | 35                                                                                                      |
| `$0329`     | `$0B2A` | `AA`                                                                                                                                                                                                                                                                                                       | Keyword         | `REM`                                                                                                   |
| `$032A`     | `$0B2B` | `20 4D 45 4E 55 2E 46 58 20 52 45 41 44 53 20 54 48 45 20 25 20 53 55 46 46 49 58 20 4F 4E 20 49 54 53 20 49 4E 54 45 47 45 52 20 41 52 47 55 4D 45 4E 54 53 3B 20 54 42 25 2C 20 4B 42 25 20 41 52 45 20 54 48 45 20 42 41 52 53 27 20 43 4F 4C 4F 55 52 53 20 28 46 47 20 2B 20 31 36 20 2A 20 42 47 29` | Comment text    | `" MENU.FX READS THE % SUFFIX ON ITS INTEGER ARGUMENTS; TB%, KB% ARE THE BARS' COLOURS (FG + 16 * BG)"` |
| `$038D`     | `$0B8E` | `00`                                                                                                                                                                                                                                                                                                       | Line terminator | `$00`                                                                                                   |

### Line 40

| File offset | Address | Bytes   | Field               | Value               |
| ----------- | ------- | ------- | ------------------- | ------------------- |
| `$038E`     | `$0B8F` | `BD 0B` | Next line           | `$0BBD`             |
| `$0390`     | `$0B91` | `28 00` | Line number         | 40                  |
| `$0392`     | `$0B93` | `F4 03` | Variable reference  | STR slot 3 (`K$`)   |
| `$0394`     | `$0B95` | `C5`    | Keyword             | `=`                 |
| `$0395`     | `$0B96` | `F1 00` | String literal      | 0 bytes, `""`       |
| `$0397`     | `$0B98` | `3A`    | Statement separator | `:`                 |
| `$0398`     | `$0B99` | `F3 03` | Variable reference  | INT slot 3 (`K%`)   |
| `$039A`     | `$0B9B` | `C5`    | Keyword             | `=`                 |
| `$039B`     | `$0B9C` | `EC 00` | 8-bit integer       | 0                   |
| `$039D`     | `$0B9E` | `3A`    | Statement separator | `:`                 |
| `$039E`     | `$0B9F` | `F3 06` | Variable reference  | INT slot 6 (`O%`)   |
| `$03A0`     | `$0BA1` | `C5`    | Keyword             | `=`                 |
| `$03A1`     | `$0BA2` | `EC 00` | 8-bit integer       | 0                   |
| `$03A3`     | `$0BA4` | `3A`    | Statement separator | `:`                 |
| `$03A4`     | `$0BA5` | `F3 00` | Variable reference  | INT slot 0 (`S%`)   |
| `$03A6`     | `$0BA7` | `C5`    | Keyword             | `=`                 |
| `$03A7`     | `$0BA8` | `EC 00` | 8-bit integer       | 0                   |
| `$03A9`     | `$0BAA` | `3A`    | Statement separator | `:`                 |
| `$03AA`     | `$0BAB` | `F3 01` | Variable reference  | INT slot 1 (`I%`)   |
| `$03AC`     | `$0BAD` | `C5`    | Keyword             | `=`                 |
| `$03AD`     | `$0BAE` | `EC 00` | 8-bit integer       | 0                   |
| `$03AF`     | `$0BB0` | `3A`    | Statement separator | `:`                 |
| `$03B0`     | `$0BB1` | `F3 0A` | Variable reference  | INT slot 10 (`TB%`) |
| `$03B2`     | `$0BB3` | `C5`    | Keyword             | `=`                 |
| `$03B3`     | `$0BB4` | `EC 2F` | 8-bit integer       | 47                  |
| `$03B5`     | `$0BB6` | `3A`    | Statement separator | `:`                 |
| `$03B6`     | `$0BB7` | `F3 0B` | Variable reference  | INT slot 11 (`KB%`) |
| `$03B8`     | `$0BB9` | `C5`    | Keyword             | `=`                 |
| `$03B9`     | `$0BBA` | `EC 2D` | 8-bit integer       | 45                  |
| `$03BB`     | `$0BBC` | `00`    | Line terminator     | `$00`               |

### Line 45

| File offset | Address | Bytes   | Field               | Value                   |
| ----------- | ------- | ------- | ------------------- | ----------------------- |
| `$03BC`     | `$0BBD` | `F0 0B` | Next line           | `$0BF0`                 |
| `$03BE`     | `$0BBF` | `2D 00` | Line number         | 45                      |
| `$03C0`     | `$0BC1` | `F4 00` | Variable reference  | STR slot 0 (`D$`)       |
| `$03C2`     | `$0BC3` | `C5`    | Keyword             | `=`                     |
| `$03C3`     | `$0BC4` | `DB`    | Keyword             | `CHR$`                  |
| `$03C4`     | `$0BC5` | `28`    | Character           | `"("`                   |
| `$03C5`     | `$0BC6` | `EC 04` | 8-bit integer       | 4                       |
| `$03C7`     | `$0BC8` | `29`    | Character           | `")"`                   |
| `$03C8`     | `$0BC9` | `3A`    | Statement separator | `:`                     |
| `$03C9`     | `$0BCA` | `F3 02` | Variable reference  | INT slot 2 (`N%`)       |
| `$03CB`     | `$0BCC` | `C5`    | Keyword             | `=`                     |
| `$03CC`     | `$0BCD` | `EC 12` | 8-bit integer       | 18                      |
| `$03CE`     | `$0BCF` | `3A`    | Statement separator | `:`                     |
| `$03CF`     | `$0BD0` | `85`    | Keyword             | `DIM`                   |
| `$03D0`     | `$0BD1` | `F7 00` | Variable reference  | STR array slot 0 (`F$`) |
| `$03D2`     | `$0BD3` | `28`    | Character           | `"("`                   |
| `$03D3`     | `$0BD4` | `F3 02` | Variable reference  | INT slot 2 (`N%`)       |
| `$03D5`     | `$0BD6` | `29`    | Character           | `")"`                   |
| `$03D6`     | `$0BD7` | `2C`    | Character           | `","`                   |
| `$03D7`     | `$0BD8` | `F6 00` | Variable reference  | INT array slot 0 (`K%`) |
| `$03D9`     | `$0BDA` | `28`    | Character           | `"("`                   |
| `$03DA`     | `$0BDB` | `F3 02` | Variable reference  | INT slot 2 (`N%`)       |
| `$03DC`     | `$0BDD` | `29`    | Character           | `")"`                   |
| `$03DD`     | `$0BDE` | `2C`    | Character           | `","`                   |
| `$03DE`     | `$0BDF` | `F7 01` | Variable reference  | STR array slot 1 (`T$`) |
| `$03E0`     | `$0BE1` | `28`    | Character           | `"("`                   |
| `$03E1`     | `$0BE2` | `F3 02` | Variable reference  | INT slot 2 (`N%`)       |
| `$03E3`     | `$0BE4` | `29`    | Character           | `")"`                   |
| `$03E4`     | `$0BE5` | `2C`    | Character           | `","`                   |
| `$03E5`     | `$0BE6` | `F7 02` | Variable reference  | STR array slot 2 (`L$`) |
| `$03E7`     | `$0BE8` | `28`    | Character           | `"("`                   |
| `$03E8`     | `$0BE9` | `F3 02` | Variable reference  | INT slot 2 (`N%`)       |
| `$03EA`     | `$0BEB` | `2C`    | Character           | `","`                   |
| `$03EB`     | `$0BEC` | `EC 04` | 8-bit integer       | 4                       |
| `$03ED`     | `$0BEE` | `29`    | Character           | `")"`                   |
| `$03EE`     | `$0BEF` | `00`    | Line terminator     | `$00`                   |

### Line 50

| File offset | Address | Bytes   | Field               | Value                   |
| ----------- | ------- | ------- | ------------------- | ----------------------- |
| `$03EF`     | `$0BF0` | `30 0C` | Next line           | `$0C30`                 |
| `$03F1`     | `$0BF2` | `32 00` | Line number         | 50                      |
| `$03F3`     | `$0BF4` | `81`    | Keyword             | `FOR`                   |
| `$03F4`     | `$0BF5` | `F3 01` | Variable reference  | INT slot 1 (`I%`)       |
| `$03F6`     | `$0BF7` | `C5`    | Keyword             | `=`                     |
| `$03F7`     | `$0BF8` | `EC 01` | 8-bit integer       | 1                       |
| `$03F9`     | `$0BFA` | `B6`    | Keyword             | `TO`                    |
| `$03FA`     | `$0BFB` | `F3 02` | Variable reference  | INT slot 2 (`N%`)       |
| `$03FC`     | `$0BFD` | `3A`    | Statement separator | `:`                     |
| `$03FD`     | `$0BFE` | `86`    | Keyword             | `READ`                  |
| `$03FE`     | `$0BFF` | `F7 00` | Variable reference  | STR array slot 0 (`F$`) |
| `$0400`     | `$0C01` | `28`    | Character           | `"("`                   |
| `$0401`     | `$0C02` | `F3 01` | Variable reference  | INT slot 1 (`I%`)       |
| `$0403`     | `$0C04` | `29`    | Character           | `")"`                   |
| `$0404`     | `$0C05` | `2C`    | Character           | `","`                   |
| `$0405`     | `$0C06` | `F6 00` | Variable reference  | INT array slot 0 (`K%`) |
| `$0407`     | `$0C08` | `28`    | Character           | `"("`                   |
| `$0408`     | `$0C09` | `F3 01` | Variable reference  | INT slot 1 (`I%`)       |
| `$040A`     | `$0C0B` | `29`    | Character           | `")"`                   |
| `$040B`     | `$0C0C` | `2C`    | Character           | `","`                   |
| `$040C`     | `$0C0D` | `F7 01` | Variable reference  | STR array slot 1 (`T$`) |
| `$040E`     | `$0C0F` | `28`    | Character           | `"("`                   |
| `$040F`     | `$0C10` | `F3 01` | Variable reference  | INT slot 1 (`I%`)       |
| `$0411`     | `$0C12` | `29`    | Character           | `")"`                   |
| `$0412`     | `$0C13` | `3A`    | Statement separator | `:`                     |
| `$0413`     | `$0C14` | `81`    | Keyword             | `FOR`                   |
| `$0414`     | `$0C15` | `F3 07` | Variable reference  | INT slot 7 (`J%`)       |
| `$0416`     | `$0C17` | `C5`    | Keyword             | `=`                     |
| `$0417`     | `$0C18` | `EC 01` | 8-bit integer       | 1                       |
| `$0419`     | `$0C1A` | `B6`    | Keyword             | `TO`                    |
| `$041A`     | `$0C1B` | `EC 04` | 8-bit integer       | 4                       |
| `$041C`     | `$0C1D` | `3A`    | Statement separator | `:`                     |
| `$041D`     | `$0C1E` | `86`    | Keyword             | `READ`                  |
| `$041E`     | `$0C1F` | `F7 02` | Variable reference  | STR array slot 2 (`L$`) |
| `$0420`     | `$0C21` | `28`    | Character           | `"("`                   |
| `$0421`     | `$0C22` | `F3 01` | Variable reference  | INT slot 1 (`I%`)       |
| `$0423`     | `$0C24` | `2C`    | Character           | `","`                   |
| `$0424`     | `$0C25` | `F3 07` | Variable reference  | INT slot 7 (`J%`)       |
| `$0426`     | `$0C27` | `29`    | Character           | `")"`                   |
| `$0427`     | `$0C28` | `3A`    | Statement separator | `:`                     |
| `$0428`     | `$0C29` | `82`    | Keyword             | `NEXT`                  |
| `$0429`     | `$0C2A` | `F3 07` | Variable reference  | INT slot 7 (`J%`)       |
| `$042B`     | `$0C2C` | `2C`    | Character           | `","`                   |
| `$042C`     | `$0C2D` | `F3 01` | Variable reference  | INT slot 1 (`I%`)       |
| `$042E`     | `$0C2F` | `00`    | Line terminator     | `$00`                   |

### Line 60

| File offset | Address | Bytes                                                                                          | Field               | Value                               |
| ----------- | ------- | ---------------------------------------------------------------------------------------------- | ------------------- | ----------------------------------- |
| `$042F`     | `$0C30` | `67 0C`                                                                                        | Next line           | `$0C67`                             |
| `$0431`     | `$0C32` | `3C 00`                                                                                        | Line number         | 60                                  |
| `$0433`     | `$0C34` | `A5`                                                                                           | Keyword             | `IF`                                |
| `$0434`     | `$0C35` | `D6`                                                                                           | Keyword             | `PEEK`                              |
| `$0435`     | `$0C36` | `28`                                                                                           | Character           | `"("`                               |
| `$0436`     | `$0C37` | `EF 1F C0`                                                                                     | 16-bit integer      | `$C01F`                             |
| `$0439`     | `$0C3A` | `29`                                                                                           | Character           | `")"`                               |
| `$043A`     | `$0C3B` | `C4`                                                                                           | Keyword             | `>`                                 |
| `$043B`     | `$0C3C` | `EC 7F`                                                                                        | 8-bit integer       | 127                                 |
| `$043D`     | `$0C3E` | `B9`                                                                                           | Keyword             | `THEN`                              |
| `$043E`     | `$0C3F` | `B0`                                                                                           | Keyword             | `PRINT`                             |
| `$043F`     | `$0C40` | `DB`                                                                                           | Keyword             | `CHR$`                              |
| `$0440`     | `$0C41` | `28`                                                                                           | Character           | `"("`                               |
| `$0441`     | `$0C42` | `EC 15`                                                                                        | 8-bit integer       | 21                                  |
| `$0443`     | `$0C44` | `29`                                                                                           | Character           | `")"`                               |
| `$0444`     | `$0C45` | `3A`                                                                                           | Statement separator | `:`                                 |
| `$0445`     | `$0C46` | `AA`                                                                                           | Keyword             | `REM`                               |
| `$0446`     | `$0C47` | `20 38 30 20 43 4F 4C 55 4D 4E 53 3A 20 43 54 52 4C 2D 55 2C 20 42 41 43 4B 20 54 4F 20 34 30` | Comment text        | `" 80 COLUMNS: CTRL-U, BACK TO 40"` |
| `$0465`     | `$0C66` | `00`                                                                                           | Line terminator     | `$00`                               |

### Line 70

| File offset | Address | Bytes                                                                                                                                                                                                                                                                                             | Field           | Value                                                                                                |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------- | ---------------------------------------------------------------------------------------------------- |
| `$0466`     | `$0C67` | `CD 0C`                                                                                                                                                                                                                                                                                           | Next line       | `$0CCD`                                                                                              |
| `$0468`     | `$0C69` | `46 00`                                                                                                                                                                                                                                                                                           | Line number     | 70                                                                                                   |
| `$046A`     | `$0C6B` | `AA`                                                                                                                                                                                                                                                                                              | Keyword         | `REM`                                                                                                |
| `$046B`     | `$0C6C` | `20 54 48 45 20 50 52 45 46 49 58 3A 20 54 48 45 20 45 58 41 4D 50 4C 45 53 20 46 4F 4C 44 45 52 20 28 46 52 4F 4D 20 54 48 45 20 56 4F 4C 55 4D 45 27 53 20 52 4F 4F 54 2C 20 45 58 41 4D 50 4C 45 53 29 3B 20 56 24 20 54 48 45 20 56 4F 4C 55 4D 45 2C 20 46 4F 52 20 50 4C 41 59 2E 4D 4F 44` | Comment text    | `" THE PREFIX: THE EXAMPLES FOLDER (FROM THE VOLUME'S ROOT, EXAMPLES); V$ THE VOLUME, FOR PLAY.MOD"` |
| `$04CB`     | `$0CCC` | `00`                                                                                                                                                                                                                                                                                              | Line terminator | `$00`                                                                                                |

### Line 80

| File offset | Address | Bytes                                                | Field               | Value                         |
| ----------- | ------- | ---------------------------------------------------- | ------------------- | ----------------------------- |
| `$04CC`     | `$0CCD` | `1D 0D`                                              | Next line           | `$0D1D`                       |
| `$04CE`     | `$0CCF` | `50 00`                                              | Line number         | 80                            |
| `$04D0`     | `$0CD1` | `B0`                                                 | Keyword             | `PRINT`                       |
| `$04D1`     | `$0CD2` | `F4 00`                                              | Variable reference  | STR slot 0 (`D$`)             |
| `$04D3`     | `$0CD4` | `F1 06 50 52 45 46 49 58`                            | String literal      | 6 bytes, `"PREFIX"`           |
| `$04DB`     | `$0CDC` | `3A`                                                 | Statement separator | `:`                           |
| `$04DC`     | `$0CDD` | `84`                                                 | Keyword             | `INPUT`                       |
| `$04DD`     | `$0CDE` | `F4 01`                                              | Variable reference  | STR slot 1 (`P$`)             |
| `$04DF`     | `$0CE0` | `3A`                                                 | Statement separator | `:`                           |
| `$04E0`     | `$0CE1` | `A5`                                                 | Keyword             | `IF`                          |
| `$04E1`     | `$0CE2` | `DE`                                                 | Keyword             | `RIGHT$`                      |
| `$04E2`     | `$0CE3` | `28`                                                 | Character           | `"("`                         |
| `$04E3`     | `$0CE4` | `F4 01`                                              | Variable reference  | STR slot 1 (`P$`)             |
| `$04E5`     | `$0CE6` | `2C`                                                 | Character           | `","`                         |
| `$04E6`     | `$0CE7` | `EC 09`                                              | 8-bit integer       | 9                             |
| `$04E8`     | `$0CE9` | `29`                                                 | Character           | `")"`                         |
| `$04E9`     | `$0CEA` | `C6`                                                 | Keyword             | `<`                           |
| `$04EA`     | `$0CEB` | `C4`                                                 | Keyword             | `>`                           |
| `$04EB`     | `$0CEC` | `F1 09 45 58 41 4D 50 4C 45 53 2F`                   | String literal      | 9 bytes, `"EXAMPLES/"`        |
| `$04F6`     | `$0CF7` | `B9`                                                 | Keyword             | `THEN`                        |
| `$04F7`     | `$0CF8` | `B0`                                                 | Keyword             | `PRINT`                       |
| `$04F8`     | `$0CF9` | `F4 00`                                              | Variable reference  | STR slot 0 (`D$`)             |
| `$04FA`     | `$0CFB` | `F1 0F 50 52 45 46 49 58 20 45 58 41 4D 50 4C 45 53` | String literal      | 15 bytes, `"PREFIX EXAMPLES"` |
| `$050B`     | `$0D0C` | `3A`                                                 | Statement separator | `:`                           |
| `$050C`     | `$0D0D` | `B0`                                                 | Keyword             | `PRINT`                       |
| `$050D`     | `$0D0E` | `F4 00`                                              | Variable reference  | STR slot 0 (`D$`)             |
| `$050F`     | `$0D10` | `F1 06 50 52 45 46 49 58`                            | String literal      | 6 bytes, `"PREFIX"`           |
| `$0517`     | `$0D18` | `3A`                                                 | Statement separator | `:`                           |
| `$0518`     | `$0D19` | `84`                                                 | Keyword             | `INPUT`                       |
| `$0519`     | `$0D1A` | `F4 01`                                              | Variable reference  | STR slot 1 (`P$`)             |
| `$051B`     | `$0D1C` | `00`                                                 | Line terminator     | `$00`                         |

### Line 90

| File offset | Address | Bytes      | Field               | Value             |
| ----------- | ------- | ---------- | ------------------- | ----------------- |
| `$051C`     | `$0D1D` | `59 0D`    | Next line           | `$0D59`           |
| `$051E`     | `$0D1F` | `5A 00`    | Line number         | 90                |
| `$0520`     | `$0D21` | `F4 02`    | Variable reference  | STR slot 2 (`V$`) |
| `$0522`     | `$0D23` | `C5`       | Keyword             | `=`               |
| `$0523`     | `$0D24` | `F1 01 2F` | String literal      | 1 bytes, `"/"`    |
| `$0526`     | `$0D27` | `3A`       | Statement separator | `:`               |
| `$0527`     | `$0D28` | `81`       | Keyword             | `FOR`             |
| `$0528`     | `$0D29` | `F3 01`    | Variable reference  | INT slot 1 (`I%`) |
| `$052A`     | `$0D2B` | `C5`       | Keyword             | `=`               |
| `$052B`     | `$0D2C` | `EC 02`    | 8-bit integer       | 2                 |
| `$052D`     | `$0D2E` | `B6`       | Keyword             | `TO`              |
| `$052E`     | `$0D2F` | `D7`       | Keyword             | `LEN`             |
| `$052F`     | `$0D30` | `28`       | Character           | `"("`             |
| `$0530`     | `$0D31` | `F4 01`    | Variable reference  | STR slot 1 (`P$`) |
| `$0532`     | `$0D33` | `29`       | Character           | `")"`             |
| `$0533`     | `$0D34` | `3A`       | Statement separator | `:`               |
| `$0534`     | `$0D35` | `A5`       | Keyword             | `IF`              |
| `$0535`     | `$0D36` | `DF`       | Keyword             | `MID$`            |
| `$0536`     | `$0D37` | `28`       | Character           | `"("`             |
| `$0537`     | `$0D38` | `F4 01`    | Variable reference  | STR slot 1 (`P$`) |
| `$0539`     | `$0D3A` | `2C`       | Character           | `","`             |
| `$053A`     | `$0D3B` | `F3 01`    | Variable reference  | INT slot 1 (`I%`) |
| `$053C`     | `$0D3D` | `2C`       | Character           | `","`             |
| `$053D`     | `$0D3E` | `EC 01`    | 8-bit integer       | 1                 |
| `$053F`     | `$0D40` | `29`       | Character           | `")"`             |
| `$0540`     | `$0D41` | `C5`       | Keyword             | `=`               |
| `$0541`     | `$0D42` | `F1 01 2F` | String literal      | 1 bytes, `"/"`    |
| `$0544`     | `$0D45` | `C2`       | Keyword             | `AND`             |
| `$0545`     | `$0D46` | `F4 02`    | Variable reference  | STR slot 2 (`V$`) |
| `$0547`     | `$0D48` | `C5`       | Keyword             | `=`               |
| `$0548`     | `$0D49` | `F1 01 2F` | String literal      | 1 bytes, `"/"`    |
| `$054B`     | `$0D4C` | `B9`       | Keyword             | `THEN`            |
| `$054C`     | `$0D4D` | `F4 02`    | Variable reference  | STR slot 2 (`V$`) |
| `$054E`     | `$0D4F` | `C5`       | Keyword             | `=`               |
| `$054F`     | `$0D50` | `DD`       | Keyword             | `LEFT$`           |
| `$0550`     | `$0D51` | `28`       | Character           | `"("`             |
| `$0551`     | `$0D52` | `F4 01`    | Variable reference  | STR slot 1 (`P$`) |
| `$0553`     | `$0D54` | `2C`       | Character           | `","`             |
| `$0554`     | `$0D55` | `F3 01`    | Variable reference  | INT slot 1 (`I%`) |
| `$0556`     | `$0D57` | `29`       | Character           | `")"`             |
| `$0557`     | `$0D58` | `00`       | Line terminator     | `$00`             |

### Line 95

| File offset | Address | Bytes   | Field           | Value   |
| ----------- | ------- | ------- | --------------- | ------- |
| `$0558`     | `$0D59` | `5F 0D` | Next line       | `$0D5F` |
| `$055A`     | `$0D5B` | `5F 00` | Line number     | 95      |
| `$055C`     | `$0D5D` | `82`    | Keyword         | `NEXT`  |
| `$055D`     | `$0D5E` | `00`    | Line terminator | `$00`   |

### Line 100

| File offset | Address | Bytes         | Field               | Value               |
| ----------- | ------- | ------------- | ------------------- | ------------------- |
| `$055E`     | `$0D5F` | `8C 0D`       | Next line           | `$0D8C`             |
| `$0560`     | `$0D61` | `64 00`       | Line number         | 100                 |
| `$0562`     | `$0D63` | `A8`          | Keyword             | `GOSUB`             |
| `$0563`     | `$0D64` | `14 13 E8 03` | Line target         | Line 1000 → `$1314` |
| `$0567`     | `$0D68` | `3A`          | Statement separator | `:`                 |
| `$0568`     | `$0D69` | `A8`          | Keyword             | `GOSUB`             |
| `$0569`     | `$0D6A` | `D9 13 4C 04` | Line target         | Line 1100 → `$13D9` |
| `$056D`     | `$0D6E` | `3A`          | Statement separator | `:`                 |
| `$056E`     | `$0D6F` | `F3 00`       | Variable reference  | INT slot 0 (`S%`)   |
| `$0570`     | `$0D71` | `C5`          | Keyword             | `=`                 |
| `$0571`     | `$0D72` | `D6`          | Keyword             | `PEEK`              |
| `$0572`     | `$0D73` | `28`          | Character           | `"("`               |
| `$0573`     | `$0D74` | `EF CF 03`    | 16-bit integer      | `$3CF`              |
| `$0576`     | `$0D77` | `29`          | Character           | `")"`               |
| `$0577`     | `$0D78` | `3A`          | Statement separator | `:`                 |
| `$0578`     | `$0D79` | `A5`          | Keyword             | `IF`                |
| `$0579`     | `$0D7A` | `F3 00`       | Variable reference  | INT slot 0 (`S%`)   |
| `$057B`     | `$0D7C` | `C6`          | Keyword             | `<`                 |
| `$057C`     | `$0D7D` | `EC 01`       | 8-bit integer       | 1                   |
| `$057E`     | `$0D7F` | `C3`          | Keyword             | `OR`                |
| `$057F`     | `$0D80` | `F3 00`       | Variable reference  | INT slot 0 (`S%`)   |
| `$0581`     | `$0D82` | `C4`          | Keyword             | `>`                 |
| `$0582`     | `$0D83` | `F3 02`       | Variable reference  | INT slot 2 (`N%`)   |
| `$0584`     | `$0D85` | `B9`          | Keyword             | `THEN`              |
| `$0585`     | `$0D86` | `F3 00`       | Variable reference  | INT slot 0 (`S%`)   |
| `$0587`     | `$0D88` | `C5`          | Keyword             | `=`                 |
| `$0588`     | `$0D89` | `EC 01`       | 8-bit integer       | 1                   |
| `$058A`     | `$0D8B` | `00`          | Line terminator     | `$00`               |

### Line 110

| File offset | Address | Bytes                        | Field           | Value         |
| ----------- | ------- | ---------------------------- | --------------- | ------------- |
| `$058B`     | `$0D8C` | `9B 0D`                      | Next line       | `$0D9B`       |
| `$058D`     | `$0D8E` | `6E 00`                      | Line number     | 110           |
| `$058F`     | `$0D90` | `AA`                         | Keyword         | `REM`         |
| `$0590`     | `$0D91` | `20 54 48 45 20 4D 45 4E 55` | Comment text    | `" THE MENU"` |
| `$0599`     | `$0D9A` | `00`                         | Line terminator | `$00`         |

### Line 120

| File offset | Address | Bytes         | Field           | Value              |
| ----------- | ------- | ------------- | --------------- | ------------------ |
| `$059A`     | `$0D9B` | `A6 0D`       | Next line       | `$0DA6`            |
| `$059C`     | `$0D9D` | `78 00`       | Line number     | 120                |
| `$059E`     | `$0D9F` | `A1`          | Keyword         | `ONERR`            |
| `$059F`     | `$0DA0` | `A4`          | Keyword         | `GOTO`             |
| `$05A0`     | `$0DA1` | `47 12 84 03` | Line target     | Line 900 → `$1247` |
| `$05A4`     | `$0DA5` | `00`          | Line terminator | `$00`              |

### Line 130

| File offset | Address | Bytes                              | Field                                 | Value     |
| ----------- | ------- | ---------------------------------- | ------------------------------------- | --------- |
| `$05A5`     | `$0DA6` | `BB 0D`                            | Next line                             | `$0DBB`   |
| `$05A7`     | `$0DA8` | `82 00`                            | Line number                           | 130       |
| `$05A9`     | `$0DAA` | `88`                               | Keyword                               | `TEXT`    |
| `$05AA`     | `$0DAB` | `3A`                               | Statement separator                   | `:`       |
| `$05AB`     | `$0DAC` | `A7`                               | Keyword                               | `&`       |
| `$05AC`     | `$0DAD` | `30 2C 30 2C 31 35 2C 30 2C 22 22` | Ampersand arguments (original tokens) | See bytes |
| `$05B7`     | `$0DB8` | `3A`                               | Statement separator                   | `:`       |
| `$05B8`     | `$0DB9` | `96`                               | Keyword                               | `HOME`    |
| `$05B9`     | `$0DBA` | `00`                               | Line terminator                       | `$00`     |

### Line 135

| File offset | Address | Bytes                                                                                                               | Field                                 | Value     |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------- | ------------------------------------- | --------- |
| `$05BA`     | `$0DBB` | `E7 0D`                                                                                                             | Next line                             | `$0DE7`   |
| `$05BC`     | `$0DBD` | `87 00`                                                                                                             | Line number                           | 135       |
| `$05BE`     | `$0DBF` | `A7`                                                                                                                | Keyword                               | `&`       |
| `$05BF`     | `$0DC0` | `30 2C 30 2C 54 42 25 2C 34 30 2C 22 20 56 4D 36 35 30 32 20 2F 2F 65 3A 20 74 68 65 20 65 78 61 6D 70 6C 65 73 22` | Ampersand arguments (original tokens) | See bytes |
| `$05E5`     | `$0DE6` | `00`                                                                                                                | Line terminator                       | `$00`     |

### Line 160

| File offset | Address | Bytes                                                                                                                        | Field               | Value                                                 |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | ------------------- | ----------------------------------------------------- |
| `$05E6`     | `$0DE7` | `26 0E`                                                                                                                      | Next line           | `$0E26`                                               |
| `$05E8`     | `$0DE9` | `A0 00`                                                                                                                      | Line number         | 160                                                   |
| `$05EA`     | `$0DEB` | `A5`                                                                                                                         | Keyword             | `IF`                                                  |
| `$05EB`     | `$0DEC` | `F3 04`                                                                                                                      | Variable reference  | INT slot 4 (`SL%`)                                    |
| `$05ED`     | `$0DEE` | `C5`                                                                                                                         | Keyword             | `=`                                                   |
| `$05EE`     | `$0DEF` | `EC 00`                                                                                                                      | 8-bit integer       | 0                                                     |
| `$05F0`     | `$0DF1` | `B9`                                                                                                                         | Keyword             | `THEN`                                                |
| `$05F1`     | `$0DF2` | `9E`                                                                                                                         | Keyword             | `VTAB`                                                |
| `$05F2`     | `$0DF3` | `EC 17`                                                                                                                      | 8-bit integer       | 23                                                    |
| `$05F4`     | `$0DF5` | `3A`                                                                                                                         | Statement separator | `:`                                                   |
| `$05F5`     | `$0DF6` | `95`                                                                                                                         | Keyword             | `HTAB`                                                |
| `$05F6`     | `$0DF7` | `EC 01`                                                                                                                      | 8-bit integer       | 1                                                     |
| `$05F8`     | `$0DF9` | `3A`                                                                                                                         | Statement separator | `:`                                                   |
| `$05F9`     | `$0DFA` | `B0`                                                                                                                         | Keyword             | `PRINT`                                               |
| `$05FA`     | `$0DFB` | `F1 27 4E 6F 20 76 69 64 65 6F 20 63 61 72 64 3A 20 6F 6E 6C 79 20 49 4D 55 2E 54 49 4D 45 52 2C 20 50 4C 41 59 2E 4D 4F 44` | String literal      | 39 bytes, `"No video card: only IMU.TIMER, PLAY.MOD"` |
| `$0623`     | `$0E24` | `3B`                                                                                                                         | Character           | `";"`                                                 |
| `$0624`     | `$0E25` | `00`                                                                                                                         | Line terminator     | `$00`                                                 |

### Line 170

| File offset | Address | Bytes                                                                                                                                                            | Field                                 | Value     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------- | --------- |
| `$0625`     | `$0E26` | `61 0E`                                                                                                                                                          | Next line                             | `$0E61`   |
| `$0627`     | `$0E28` | `AA 00`                                                                                                                                                          | Line number                           | 170       |
| `$0629`     | `$0E2A` | `A7`                                                                                                                                                             | Keyword                               | `&`       |
| `$062A`     | `$0E2B` | `32 33 2C 30 2C 4B 42 25 2C 34 30 2C 22 20 41 72 72 6F 77 73 3A 20 63 68 6F 6F 73 65 20 20 52 65 74 75 72 6E 3A 20 72 75 6E 20 20 45 73 63 3A 20 71 75 69 74 22` | Ampersand arguments (original tokens) | See bytes |
| `$065F`     | `$0E60` | `00`                                                                                                                                                             | Line terminator                       | `$00`     |

### Line 180

| File offset | Address | Bytes                                                                                                                                                                                                                                                                                                                                                                                                                           | Field                                 | Value                                                                                                                                          |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------- |
| `$0660`     | `$0E61` | `F8 0E`                                                                                                                                                                                                                                                                                                                                                                                                                         | Next line                             | `$0EF8`                                                                                                                                        |
| `$0662`     | `$0E63` | `B4 00`                                                                                                                                                                                                                                                                                                                                                                                                                         | Line number                           | 180                                                                                                                                            |
| `$0664`     | `$0E65` | `A7`                                                                                                                                                                                                                                                                                                                                                                                                                            | Keyword                               | `&`                                                                                                                                            |
| `$0665`     | `$0E66` | `4D 53 25 2C 30`                                                                                                                                                                                                                                                                                                                                                                                                                | Ampersand arguments (original tokens) | See bytes                                                                                                                                      |
| `$066A`     | `$0E6B` | `3A`                                                                                                                                                                                                                                                                                                                                                                                                                            | Statement separator                   | `:`                                                                                                                                            |
| `$066B`     | `$0E6C` | `AA`                                                                                                                                                                                                                                                                                                                                                                                                                            | Keyword                               | `REM`                                                                                                                                          |
| `$066C`     | `$0E6D` | `20 54 48 45 20 57 49 4E 44 4F 57 20 4F 46 20 31 37 20 52 4F 57 53 20 4F 4E 20 54 48 45 20 45 4E 54 52 49 45 53 2C 20 53 27 53 20 44 45 53 43 52 49 50 54 49 4F 4E 2C 20 54 48 45 20 43 55 52 53 4F 52 20 4F 4E 20 53 20 28 4D 45 4E 55 2E 46 58 20 52 45 41 44 53 20 46 24 2C 20 54 24 2C 20 4C 24 3B 20 49 54 20 53 43 52 4F 4C 4C 53 20 42 59 20 49 54 53 45 4C 46 20 57 49 54 48 20 4D 4F 52 45 20 54 48 41 4E 20 31 37 29` | Comment text                          | `" THE WINDOW OF 17 ROWS ON THE ENTRIES, S'S DESCRIPTION, THE CURSOR ON S (MENU.FX READS F$, T$, L$; IT SCROLLS BY ITSELF WITH MORE THAN 17)"` |
| `$06F6`     | `$0EF7` | `00`                                                                                                                                                                                                                                                                                                                                                                                                                            | Line terminator                       | `$00`                                                                                                                                          |

### Line 200

| File offset | Address | Bytes                                                                                                                                                                     | Field           | Value                                                        |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------------------------ |
| `$06F7`     | `$0EF8` | `36 0F`                                                                                                                                                                   | Next line       | `$0F36`                                                      |
| `$06F9`     | `$0EFA` | `C8 00`                                                                                                                                                                   | Line number     | 200                                                          |
| `$06FB`     | `$0EFC` | `AA`                                                                                                                                                                      | Keyword         | `REM`                                                        |
| `$06FC`     | `$0EFD` | `20 54 48 45 20 4B 45 59 53 3A 20 55 50 20 2F 20 4C 45 46 54 20 54 48 45 20 50 52 45 56 49 4F 55 53 2C 20 44 4F 57 4E 20 2F 20 52 49 47 48 54 20 54 48 45 20 4E 45 58 54` | Comment text    | `" THE KEYS: UP / LEFT THE PREVIOUS, DOWN / RIGHT THE NEXT"` |
| `$0734`     | `$0F35` | `00`                                                                                                                                                                      | Line terminator | `$00`                                                        |

### Line 210

| File offset | Address | Bytes   | Field               | Value             |
| ----------- | ------- | ------- | ------------------- | ----------------- |
| `$0735`     | `$0F36` | `4D 0F` | Next line           | `$0F4D`           |
| `$0737`     | `$0F38` | `D2 00` | Line number         | 210               |
| `$0739`     | `$0F3A` | `B3`    | Keyword             | `GET`             |
| `$073A`     | `$0F3B` | `F4 03` | Variable reference  | STR slot 3 (`K$`) |
| `$073C`     | `$0F3D` | `3A`    | Statement separator | `:`               |
| `$073D`     | `$0F3E` | `F3 03` | Variable reference  | INT slot 3 (`K%`) |
| `$073F`     | `$0F40` | `C5`    | Keyword             | `=`               |
| `$0740`     | `$0F41` | `DA`    | Keyword             | `ASC`             |
| `$0741`     | `$0F42` | `28`    | Character           | `"("`             |
| `$0742`     | `$0F43` | `F4 03` | Variable reference  | STR slot 3 (`K$`) |
| `$0744`     | `$0F45` | `29`    | Character           | `")"`             |
| `$0745`     | `$0F46` | `3A`    | Statement separator | `:`               |
| `$0746`     | `$0F47` | `F3 06` | Variable reference  | INT slot 6 (`O%`) |
| `$0748`     | `$0F49` | `C5`    | Keyword             | `=`               |
| `$0749`     | `$0F4A` | `F3 00` | Variable reference  | INT slot 0 (`S%`) |
| `$074B`     | `$0F4C` | `00`    | Line terminator     | `$00`             |

### Line 220

| File offset | Address | Bytes   | Field               | Value             |
| ----------- | ------- | ------- | ------------------- | ----------------- |
| `$074C`     | `$0F4D` | `74 0F` | Next line           | `$0F74`           |
| `$074E`     | `$0F4F` | `DC 00` | Line number         | 220               |
| `$0750`     | `$0F51` | `A5`    | Keyword             | `IF`              |
| `$0751`     | `$0F52` | `F3 03` | Variable reference  | INT slot 3 (`K%`) |
| `$0753`     | `$0F54` | `C5`    | Keyword             | `=`               |
| `$0754`     | `$0F55` | `EC 0B` | 8-bit integer       | 11                |
| `$0756`     | `$0F57` | `C3`    | Keyword             | `OR`              |
| `$0757`     | `$0F58` | `F3 03` | Variable reference  | INT slot 3 (`K%`) |
| `$0759`     | `$0F5A` | `C5`    | Keyword             | `=`               |
| `$075A`     | `$0F5B` | `EC 08` | 8-bit integer       | 8                 |
| `$075C`     | `$0F5D` | `B9`    | Keyword             | `THEN`            |
| `$075D`     | `$0F5E` | `F3 00` | Variable reference  | INT slot 0 (`S%`) |
| `$075F`     | `$0F60` | `C5`    | Keyword             | `=`               |
| `$0760`     | `$0F61` | `F3 00` | Variable reference  | INT slot 0 (`S%`) |
| `$0762`     | `$0F63` | `BE`    | Keyword             | `-`               |
| `$0763`     | `$0F64` | `EC 01` | 8-bit integer       | 1                 |
| `$0765`     | `$0F66` | `3A`    | Statement separator | `:`               |
| `$0766`     | `$0F67` | `A5`    | Keyword             | `IF`              |
| `$0767`     | `$0F68` | `F3 00` | Variable reference  | INT slot 0 (`S%`) |
| `$0769`     | `$0F6A` | `C6`    | Keyword             | `<`               |
| `$076A`     | `$0F6B` | `EC 01` | 8-bit integer       | 1                 |
| `$076C`     | `$0F6D` | `B9`    | Keyword             | `THEN`            |
| `$076D`     | `$0F6E` | `F3 00` | Variable reference  | INT slot 0 (`S%`) |
| `$076F`     | `$0F70` | `C5`    | Keyword             | `=`               |
| `$0770`     | `$0F71` | `F3 02` | Variable reference  | INT slot 2 (`N%`) |
| `$0772`     | `$0F73` | `00`    | Line terminator     | `$00`             |

### Line 230

| File offset | Address | Bytes   | Field               | Value             |
| ----------- | ------- | ------- | ------------------- | ----------------- |
| `$0773`     | `$0F74` | `9B 0F` | Next line           | `$0F9B`           |
| `$0775`     | `$0F76` | `E6 00` | Line number         | 230               |
| `$0777`     | `$0F78` | `A5`    | Keyword             | `IF`              |
| `$0778`     | `$0F79` | `F3 03` | Variable reference  | INT slot 3 (`K%`) |
| `$077A`     | `$0F7B` | `C5`    | Keyword             | `=`               |
| `$077B`     | `$0F7C` | `EC 0A` | 8-bit integer       | 10                |
| `$077D`     | `$0F7E` | `C3`    | Keyword             | `OR`              |
| `$077E`     | `$0F7F` | `F3 03` | Variable reference  | INT slot 3 (`K%`) |
| `$0780`     | `$0F81` | `C5`    | Keyword             | `=`               |
| `$0781`     | `$0F82` | `EC 15` | 8-bit integer       | 21                |
| `$0783`     | `$0F84` | `B9`    | Keyword             | `THEN`            |
| `$0784`     | `$0F85` | `F3 00` | Variable reference  | INT slot 0 (`S%`) |
| `$0786`     | `$0F87` | `C5`    | Keyword             | `=`               |
| `$0787`     | `$0F88` | `F3 00` | Variable reference  | INT slot 0 (`S%`) |
| `$0789`     | `$0F8A` | `BD`    | Keyword             | `+`               |
| `$078A`     | `$0F8B` | `EC 01` | 8-bit integer       | 1                 |
| `$078C`     | `$0F8D` | `3A`    | Statement separator | `:`               |
| `$078D`     | `$0F8E` | `A5`    | Keyword             | `IF`              |
| `$078E`     | `$0F8F` | `F3 00` | Variable reference  | INT slot 0 (`S%`) |
| `$0790`     | `$0F91` | `C4`    | Keyword             | `>`               |
| `$0791`     | `$0F92` | `F3 02` | Variable reference  | INT slot 2 (`N%`) |
| `$0793`     | `$0F94` | `B9`    | Keyword             | `THEN`            |
| `$0794`     | `$0F95` | `F3 00` | Variable reference  | INT slot 0 (`S%`) |
| `$0796`     | `$0F97` | `C5`    | Keyword             | `=`               |
| `$0797`     | `$0F98` | `EC 01` | 8-bit integer       | 1                 |
| `$0799`     | `$0F9A` | `00`    | Line terminator     | `$00`             |

### Line 240

| File offset | Address | Bytes         | Field              | Value              |
| ----------- | ------- | ------------- | ------------------ | ------------------ |
| `$079A`     | `$0F9B` | `AC 0F`       | Next line          | `$0FAC`            |
| `$079C`     | `$0F9D` | `F0 00`       | Line number        | 240                |
| `$079E`     | `$0F9F` | `A5`          | Keyword            | `IF`               |
| `$079F`     | `$0FA0` | `F3 03`       | Variable reference | INT slot 3 (`K%`)  |
| `$07A1`     | `$0FA2` | `C5`          | Keyword            | `=`                |
| `$07A2`     | `$0FA3` | `EC 0D`       | 8-bit integer      | 13                 |
| `$07A4`     | `$0FA5` | `B9`          | Keyword            | `THEN`             |
| `$07A5`     | `$0FA6` | `A4`          | Keyword            | `GOTO`             |
| `$07A6`     | `$0FA7` | `F8 0F F4 01` | Line target        | Line 500 → `$0FF8` |
| `$07AA`     | `$0FAB` | `00`          | Line terminator    | `$00`              |

### Line 250

| File offset | Address | Bytes         | Field              | Value              |
| ----------- | ------- | ------------- | ------------------ | ------------------ |
| `$07AB`     | `$0FAC` | `BD 0F`       | Next line          | `$0FBD`            |
| `$07AD`     | `$0FAE` | `FA 00`       | Line number        | 250                |
| `$07AF`     | `$0FB0` | `A5`          | Keyword            | `IF`               |
| `$07B0`     | `$0FB1` | `F3 03`       | Variable reference | INT slot 3 (`K%`)  |
| `$07B2`     | `$0FB3` | `C5`          | Keyword            | `=`                |
| `$07B3`     | `$0FB4` | `EC 1B`       | 8-bit integer      | 27                 |
| `$07B5`     | `$0FB6` | `B9`          | Keyword            | `THEN`             |
| `$07B6`     | `$0FB7` | `A4`          | Keyword            | `GOTO`             |
| `$07B7`     | `$0FB8` | `DB 0F 18 01` | Line target        | Line 280 → `$0FDB` |
| `$07BB`     | `$0FBC` | `00`          | Line terminator    | `$00`              |

### Line 260

| File offset | Address | Bytes               | Field                                 | Value             |
| ----------- | ------- | ------------------- | ------------------------------------- | ----------------- |
| `$07BC`     | `$0FBD` | `D1 0F`             | Next line                             | `$0FD1`           |
| `$07BE`     | `$0FBF` | `04 01`             | Line number                           | 260               |
| `$07C0`     | `$0FC1` | `A5`                | Keyword                               | `IF`              |
| `$07C1`     | `$0FC2` | `F3 00`             | Variable reference                    | INT slot 0 (`S%`) |
| `$07C3`     | `$0FC4` | `C6`                | Keyword                               | `<`               |
| `$07C4`     | `$0FC5` | `C4`                | Keyword                               | `>`               |
| `$07C5`     | `$0FC6` | `F3 06`             | Variable reference                    | INT slot 6 (`O%`) |
| `$07C7`     | `$0FC8` | `B9`                | Keyword                               | `THEN`            |
| `$07C8`     | `$0FC9` | `A7`                | Keyword                               | `&`               |
| `$07C9`     | `$0FCA` | `4D 53 25 2C 4F 25` | Ampersand arguments (original tokens) | See bytes         |
| `$07CF`     | `$0FD0` | `00`                | Line terminator                       | `$00`             |

### Line 270

| File offset | Address | Bytes         | Field           | Value              |
| ----------- | ------- | ------------- | --------------- | ------------------ |
| `$07D0`     | `$0FD1` | `DB 0F`       | Next line       | `$0FDB`            |
| `$07D2`     | `$0FD3` | `0E 01`       | Line number     | 270                |
| `$07D4`     | `$0FD5` | `A4`          | Keyword         | `GOTO`             |
| `$07D5`     | `$0FD6` | `36 0F D2 00` | Line target     | Line 210 → `$0F36` |
| `$07D9`     | `$0FDA` | `00`          | Line terminator | `$00`              |

### Line 280

| File offset | Address | Bytes      | Field               | Value              |
| ----------- | ------- | ---------- | ------------------- | ------------------ |
| `$07DA`     | `$0FDB` | `F8 0F`    | Next line           | `$0FF8`            |
| `$07DC`     | `$0FDD` | `18 01`    | Line number         | 280                |
| `$07DE`     | `$0FDF` | `AF`       | Keyword             | `POKE`             |
| `$07DF`     | `$0FE0` | `EF CF 03` | 16-bit integer      | `$3CF`             |
| `$07E2`     | `$0FE3` | `2C`       | Character           | `","`              |
| `$07E3`     | `$0FE4` | `F3 00`    | Variable reference  | INT slot 0 (`S%`)  |
| `$07E5`     | `$0FE6` | `3A`       | Statement separator | `:`                |
| `$07E6`     | `$0FE7` | `AF`       | Keyword             | `POKE`             |
| `$07E7`     | `$0FE8` | `EF 0E C0` | 16-bit integer      | `$C00E`            |
| `$07EA`     | `$0FEB` | `2C`       | Character           | `","`              |
| `$07EB`     | `$0FEC` | `EC 00`    | 8-bit integer       | 0                  |
| `$07ED`     | `$0FEE` | `3A`       | Statement separator | `:`                |
| `$07EE`     | `$0FEF` | `B0`       | Keyword             | `PRINT`            |
| `$07EF`     | `$0FF0` | `F4 04`    | Variable reference  | STR slot 4 (`CR$`) |
| `$07F1`     | `$0FF2` | `3B`       | Character           | `";"`              |
| `$07F2`     | `$0FF3` | `3A`       | Statement separator | `:`                |
| `$07F3`     | `$0FF4` | `96`       | Keyword             | `HOME`             |
| `$07F4`     | `$0FF5` | `3A`       | Statement separator | `:`                |
| `$07F5`     | `$0FF6` | `80`       | Keyword             | `END`              |
| `$07F6`     | `$0FF7` | `00`       | Line terminator     | `$00`              |

### Line 500

| File offset | Address | Bytes                                                                                                                                                                                                                                                                                                                                                               | Field           | Value                                                                                                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------- | -------------------------------------------------------------------------------------------------------------------------- |
| `$07F7`     | `$0FF8` | `74 10`                                                                                                                                                                                                                                                                                                                                                             | Next line       | `$1074`                                                                                                                    |
| `$07F9`     | `$0FFA` | `F4 01`                                                                                                                                                                                                                                                                                                                                                             | Line number     | 500                                                                                                                        |
| `$07FB`     | `$0FFC` | `AA`                                                                                                                                                                                                                                                                                                                                                                | Keyword         | `REM`                                                                                                                      |
| `$07FC`     | `$0FFD` | `20 52 55 4E 20 49 54 2E 20 4B 28 53 29 3A 20 30 20 41 20 42 49 4E 41 52 59 2C 20 31 20 41 20 42 41 53 49 43 20 50 52 4F 47 52 41 4D 20 28 54 48 45 20 50 52 45 46 49 58 20 54 48 45 20 52 4F 4F 54 3A 20 52 55 4E 20 44 45 4D 4F 20 41 54 20 49 54 53 20 50 52 4F 4D 50 54 29 2C 20 32 20 4F 4E 45 20 41 54 20 54 48 45 20 56 4F 4C 55 4D 45 27 53 20 52 4F 4F 54` | Comment text    | `" RUN IT. K(S): 0 A BINARY, 1 A BASIC PROGRAM (THE PREFIX THE ROOT: RUN DEMO AT ITS PROMPT), 2 ONE AT THE VOLUME'S ROOT"` |
| `$0872`     | `$1073` | `00`                                                                                                                                                                                                                                                                                                                                                                | Line terminator | `$00`                                                                                                                      |

### Line 510

| File offset | Address | Bytes                                                                                                                                                   | Field               | Value                                                  |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------- | ------------------------------------------------------ |
| `$0873`     | `$1074` | `DC 10`                                                                                                                                                 | Next line           | `$10DC`                                                |
| `$0875`     | `$1076` | `FE 01`                                                                                                                                                 | Line number         | 510                                                    |
| `$0877`     | `$1078` | `AF`                                                                                                                                                    | Keyword             | `POKE`                                                 |
| `$0878`     | `$1079` | `EF CF 03`                                                                                                                                              | 16-bit integer      | `$3CF`                                                 |
| `$087B`     | `$107C` | `2C`                                                                                                                                                    | Character           | `","`                                                  |
| `$087C`     | `$107D` | `F3 00`                                                                                                                                                 | Variable reference  | INT slot 0 (`S%`)                                      |
| `$087E`     | `$107F` | `3A`                                                                                                                                                    | Statement separator | `:`                                                    |
| `$087F`     | `$1080` | `AF`                                                                                                                                                    | Keyword             | `POKE`                                                 |
| `$0880`     | `$1081` | `EF 0E C0`                                                                                                                                              | 16-bit integer      | `$C00E`                                                |
| `$0883`     | `$1084` | `2C`                                                                                                                                                    | Character           | `","`                                                  |
| `$0884`     | `$1085` | `EC 00`                                                                                                                                                 | 8-bit integer       | 0                                                      |
| `$0886`     | `$1087` | `3A`                                                                                                                                                    | Statement separator | `:`                                                    |
| `$0887`     | `$1088` | `B0`                                                                                                                                                    | Keyword             | `PRINT`                                                |
| `$0888`     | `$1089` | `F4 04`                                                                                                                                                 | Variable reference  | STR slot 4 (`CR$`)                                     |
| `$088A`     | `$108B` | `3B`                                                                                                                                                    | Character           | `";"`                                                  |
| `$088B`     | `$108C` | `3A`                                                                                                                                                    | Statement separator | `:`                                                    |
| `$088C`     | `$108D` | `88`                                                                                                                                                    | Keyword             | `TEXT`                                                 |
| `$088D`     | `$108E` | `3A`                                                                                                                                                    | Statement separator | `:`                                                    |
| `$088E`     | `$108F` | `A5`                                                                                                                                                    | Keyword             | `IF`                                                   |
| `$088F`     | `$1090` | `F7 00`                                                                                                                                                 | Variable reference  | STR array slot 0 (`F$`)                                |
| `$0891`     | `$1092` | `28`                                                                                                                                                    | Character           | `"("`                                                  |
| `$0892`     | `$1093` | `F3 00`                                                                                                                                                 | Variable reference  | INT slot 0 (`S%`)                                      |
| `$0894`     | `$1095` | `29`                                                                                                                                                    | Character           | `")"`                                                  |
| `$0895`     | `$1096` | `C6`                                                                                                                                                    | Keyword             | `<`                                                    |
| `$0896`     | `$1097` | `C4`                                                                                                                                                    | Keyword             | `>`                                                    |
| `$0897`     | `$1098` | `F1 0B 53 43 52 4F 4C 4C 2E 54 45 58 54`                                                                                                                | String literal      | 11 bytes, `"SCROLL.TEXT"`                              |
| `$08A4`     | `$10A5` | `B9`                                                                                                                                                    | Keyword             | `THEN`                                                 |
| `$08A5`     | `$10A6` | `96`                                                                                                                                                    | Keyword             | `HOME`                                                 |
| `$08A6`     | `$10A7` | `3A`                                                                                                                                                    | Statement separator | `:`                                                    |
| `$08A7`     | `$10A8` | `AA`                                                                                                                                                    | Keyword             | `REM`                                                  |
| `$08A8`     | `$10A9` | `20 53 43 52 4F 4C 4C 2E 54 45 58 54 20 53 43 52 4F 4C 4C 53 20 54 48 45 20 53 43 52 45 45 4E 20 41 53 20 49 54 20 49 53 3A 20 54 48 45 20 4D 45 4E 55` | Comment text        | `" SCROLL.TEXT SCROLLS THE SCREEN AS IT IS: THE MENU"` |
| `$08DA`     | `$10DB` | `00`                                                                                                                                                    | Line terminator     | `$00`                                                  |

### Line 515

| File offset | Address | Bytes                                             | Field               | Value                        |
| ----------- | ------- | ------------------------------------------------- | ------------------- | ---------------------------- |
| `$08DB`     | `$10DC` | `14 11`                                           | Next line           | `$1114`                      |
| `$08DD`     | `$10DE` | `03 02`                                           | Line number         | 515                          |
| `$08DF`     | `$10E0` | `A5`                                              | Keyword             | `IF`                         |
| `$08E0`     | `$10E1` | `F7 00`                                           | Variable reference  | STR array slot 0 (`F$`)      |
| `$08E2`     | `$10E3` | `28`                                              | Character           | `"("`                        |
| `$08E3`     | `$10E4` | `F3 00`                                           | Variable reference  | INT slot 0 (`S%`)            |
| `$08E5`     | `$10E6` | `29`                                              | Character           | `")"`                        |
| `$08E6`     | `$10E7` | `C5`                                              | Keyword             | `=`                          |
| `$08E7`     | `$10E8` | `F1 05 49 4E 54 52 4F`                            | String literal      | 5 bytes, `"INTRO"`           |
| `$08EE`     | `$10EF` | `C2`                                              | Keyword             | `AND`                        |
| `$08EF`     | `$10F0` | `D6`                                              | Keyword             | `PEEK`                       |
| `$08F0`     | `$10F1` | `28`                                              | Character           | `"("`                        |
| `$08F1`     | `$10F2` | `EF 16 C0`                                        | 16-bit integer      | `$C016`                      |
| `$08F4`     | `$10F5` | `29`                                              | Character           | `")"`                        |
| `$08F5`     | `$10F6` | `C4`                                              | Keyword             | `>`                          |
| `$08F6`     | `$10F7` | `EC 7F`                                           | 8-bit integer       | 127                          |
| `$08F8`     | `$10F9` | `B9`                                              | Keyword             | `THEN`                       |
| `$08F9`     | `$10FA` | `B0`                                              | Keyword             | `PRINT`                      |
| `$08FA`     | `$10FB` | `F4 00`                                           | Variable reference  | STR slot 0 (`D$`)            |
| `$08FC`     | `$10FD` | `F1 0E 52 55 4E 20 49 4E 54 52 4F 2E 46 41 53 54` | String literal      | 14 bytes, `"RUN INTRO.FAST"` |
| `$090C`     | `$110D` | `3A`                                              | Statement separator | `:`                          |
| `$090D`     | `$110E` | `A4`                                              | Keyword             | `GOTO`                       |
| `$090E`     | `$110F` | `2F 12 30 02`                                     | Line target         | Line 560 → `$122F`           |
| `$0912`     | `$1113` | `00`                                              | Line terminator     | `$00`                        |

### Line 520

| File offset | Address | Bytes                                          | Field               | Value                       |
| ----------- | ------- | ---------------------------------------------- | ------------------- | --------------------------- |
| `$0913`     | `$1114` | `4B 11`                                        | Next line           | `$114B`                     |
| `$0915`     | `$1116` | `08 02`                                        | Line number         | 520                         |
| `$0917`     | `$1118` | `A5`                                           | Keyword             | `IF`                        |
| `$0918`     | `$1119` | `F6 00`                                        | Variable reference  | INT array slot 0 (`K%`)     |
| `$091A`     | `$111B` | `28`                                           | Character           | `"("`                       |
| `$091B`     | `$111C` | `F3 00`                                        | Variable reference  | INT slot 0 (`S%`)           |
| `$091D`     | `$111E` | `29`                                           | Character           | `")"`                       |
| `$091E`     | `$111F` | `C5`                                           | Keyword             | `=`                         |
| `$091F`     | `$1120` | `EC 01`                                        | 8-bit integer       | 1                           |
| `$0921`     | `$1122` | `B9`                                           | Keyword             | `THEN`                      |
| `$0922`     | `$1123` | `B0`                                           | Keyword             | `PRINT`                     |
| `$0923`     | `$1124` | `F4 00`                                        | Variable reference  | STR slot 0 (`D$`)           |
| `$0925`     | `$1126` | `F1 07 50 52 45 46 49 58 20`                   | String literal      | 7 bytes, `"PREFIX "`        |
| `$092E`     | `$112F` | `F4 02`                                        | Variable reference  | STR slot 2 (`V$`)           |
| `$0930`     | `$1131` | `3A`                                           | Statement separator | `:`                         |
| `$0931`     | `$1132` | `B0`                                           | Keyword             | `PRINT`                     |
| `$0932`     | `$1133` | `F4 00`                                        | Variable reference  | STR slot 0 (`D$`)           |
| `$0934`     | `$1135` | `F1 0D 52 55 4E 20 45 58 41 4D 50 4C 45 53 2F` | String literal      | 13 bytes, `"RUN EXAMPLES/"` |
| `$0943`     | `$1144` | `F7 00`                                        | Variable reference  | STR array slot 0 (`F$`)     |
| `$0945`     | `$1146` | `28`                                           | Character           | `"("`                       |
| `$0946`     | `$1147` | `F3 00`                                        | Variable reference  | INT slot 0 (`S%`)           |
| `$0948`     | `$1149` | `29`                                           | Character           | `")"`                       |
| `$0949`     | `$114A` | `00`                                           | Line terminator     | `$00`                       |

### Line 525

| File offset | Address | Bytes                                                      | Field               | Value                           |
| ----------- | ------- | ---------------------------------------------------------- | ------------------- | ------------------------------- |
| `$094A`     | `$114B` | `98 11`                                                    | Next line           | `$1198`                         |
| `$094C`     | `$114D` | `0D 02`                                                    | Line number         | 525                             |
| `$094E`     | `$114F` | `A5`                                                       | Keyword             | `IF`                            |
| `$094F`     | `$1150` | `F7 00`                                                    | Variable reference  | STR array slot 0 (`F$`)         |
| `$0951`     | `$1152` | `28`                                                       | Character           | `"("`                           |
| `$0952`     | `$1153` | `F3 00`                                                    | Variable reference  | INT slot 0 (`S%`)               |
| `$0954`     | `$1155` | `29`                                                       | Character           | `")"`                           |
| `$0955`     | `$1156` | `C5`                                                       | Keyword             | `=`                             |
| `$0956`     | `$1157` | `F1 08 50 4C 41 59 2E 4D 4F 44`                            | String literal      | 8 bytes, `"PLAY.MOD"`           |
| `$0960`     | `$1161` | `C2`                                                       | Keyword             | `AND`                           |
| `$0961`     | `$1162` | `D6`                                                       | Keyword             | `PEEK`                          |
| `$0962`     | `$1163` | `28`                                                       | Character           | `"("`                           |
| `$0963`     | `$1164` | `EF 16 C0`                                                 | 16-bit integer      | `$C016`                         |
| `$0966`     | `$1167` | `29`                                                       | Character           | `")"`                           |
| `$0967`     | `$1168` | `C4`                                                       | Keyword             | `>`                             |
| `$0968`     | `$1169` | `EC 7F`                                                    | 8-bit integer       | 127                             |
| `$096A`     | `$116B` | `B9`                                                       | Keyword             | `THEN`                          |
| `$096B`     | `$116C` | `B0`                                                       | Keyword             | `PRINT`                         |
| `$096C`     | `$116D` | `F4 00`                                                    | Variable reference  | STR slot 0 (`D$`)               |
| `$096E`     | `$116F` | `F1 07 50 52 45 46 49 58 20`                               | String literal      | 7 bytes, `"PREFIX "`            |
| `$0977`     | `$1178` | `F4 02`                                                    | Variable reference  | STR slot 2 (`V$`)               |
| `$0979`     | `$117A` | `3A`                                                       | Statement separator | `:`                             |
| `$097A`     | `$117B` | `B0`                                                       | Keyword             | `PRINT`                         |
| `$097B`     | `$117C` | `F4 00`                                                    | Variable reference  | STR slot 0 (`D$`)               |
| `$097D`     | `$117E` | `F1 11 52 55 4E 20 50 4C 41 59 2E 4D 4F 44 2E 46 41 53 54` | String literal      | 17 bytes, `"RUN PLAY.MOD.FAST"` |
| `$0990`     | `$1191` | `3A`                                                       | Statement separator | `:`                             |
| `$0991`     | `$1192` | `A4`                                                       | Keyword             | `GOTO`                          |
| `$0992`     | `$1193` | `2F 12 30 02`                                              | Line target         | Line 560 → `$122F`              |
| `$0996`     | `$1197` | `00`                                                       | Line terminator     | `$00`                           |

### Line 530

| File offset | Address | Bytes                        | Field               | Value                   |
| ----------- | ------- | ---------------------------- | ------------------- | ----------------------- |
| `$0997`     | `$1198` | `C6 11`                      | Next line           | `$11C6`                 |
| `$0999`     | `$119A` | `12 02`                      | Line number         | 530                     |
| `$099B`     | `$119C` | `A5`                         | Keyword             | `IF`                    |
| `$099C`     | `$119D` | `F6 00`                      | Variable reference  | INT array slot 0 (`K%`) |
| `$099E`     | `$119F` | `28`                         | Character           | `"("`                   |
| `$099F`     | `$11A0` | `F3 00`                      | Variable reference  | INT slot 0 (`S%`)       |
| `$09A1`     | `$11A2` | `29`                         | Character           | `")"`                   |
| `$09A2`     | `$11A3` | `C5`                         | Keyword             | `=`                     |
| `$09A3`     | `$11A4` | `EC 02`                      | 8-bit integer       | 2                       |
| `$09A5`     | `$11A6` | `B9`                         | Keyword             | `THEN`                  |
| `$09A6`     | `$11A7` | `B0`                         | Keyword             | `PRINT`                 |
| `$09A7`     | `$11A8` | `F4 00`                      | Variable reference  | STR slot 0 (`D$`)       |
| `$09A9`     | `$11AA` | `F1 07 50 52 45 46 49 58 20` | String literal      | 7 bytes, `"PREFIX "`    |
| `$09B2`     | `$11B3` | `F4 02`                      | Variable reference  | STR slot 2 (`V$`)       |
| `$09B4`     | `$11B5` | `3A`                         | Statement separator | `:`                     |
| `$09B5`     | `$11B6` | `B0`                         | Keyword             | `PRINT`                 |
| `$09B6`     | `$11B7` | `F4 00`                      | Variable reference  | STR slot 0 (`D$`)       |
| `$09B8`     | `$11B9` | `F1 04 52 55 4E 20`          | String literal      | 4 bytes, `"RUN "`       |
| `$09BE`     | `$11BF` | `F7 00`                      | Variable reference  | STR array slot 0 (`F$`) |
| `$09C0`     | `$11C1` | `28`                         | Character           | `"("`                   |
| `$09C1`     | `$11C2` | `F3 00`                      | Variable reference  | INT slot 0 (`S%`)       |
| `$09C3`     | `$11C4` | `29`                         | Character           | `")"`                   |
| `$09C4`     | `$11C5` | `00`                         | Line terminator     | `$00`                   |

### Line 540

| File offset | Address | Bytes                  | Field              | Value                   |
| ----------- | ------- | ---------------------- | ------------------ | ----------------------- |
| `$09C5`     | `$11C6` | `DB 11`                | Next line          | `$11DB`                 |
| `$09C7`     | `$11C8` | `1C 02`                | Line number        | 540                     |
| `$09C9`     | `$11CA` | `B0`                   | Keyword            | `PRINT`                 |
| `$09CA`     | `$11CB` | `F4 00`                | Variable reference | STR slot 0 (`D$`)       |
| `$09CC`     | `$11CD` | `F1 05 42 52 55 4E 20` | String literal     | 5 bytes, `"BRUN "`      |
| `$09D3`     | `$11D4` | `F7 00`                | Variable reference | STR array slot 0 (`F$`) |
| `$09D5`     | `$11D6` | `28`                   | Character          | `"("`                   |
| `$09D6`     | `$11D7` | `F3 00`                | Variable reference | INT slot 0 (`S%`)       |
| `$09D8`     | `$11D9` | `29`                   | Character          | `")"`                   |
| `$09D9`     | `$11DA` | `00`                   | Line terminator    | `$00`                   |

### Line 550

| File offset | Address | Bytes                                                                                                                              | Field               | Value                                           |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------------- | ------------------- | ----------------------------------------------- |
| `$09DA`     | `$11DB` | `2F 12`                                                                                                                            | Next line           | `$122F`                                         |
| `$09DC`     | `$11DD` | `26 02`                                                                                                                            | Line number         | 550                                             |
| `$09DE`     | `$11DF` | `A5`                                                                                                                               | Keyword             | `IF`                                            |
| `$09DF`     | `$11E0` | `F7 00`                                                                                                                            | Variable reference  | STR array slot 0 (`F$`)                         |
| `$09E1`     | `$11E2` | `28`                                                                                                                               | Character           | `"("`                                           |
| `$09E2`     | `$11E3` | `F3 00`                                                                                                                            | Variable reference  | INT slot 0 (`S%`)                               |
| `$09E4`     | `$11E5` | `29`                                                                                                                               | Character           | `")"`                                           |
| `$09E5`     | `$11E6` | `C5`                                                                                                                               | Keyword             | `=`                                             |
| `$09E6`     | `$11E7` | `F1 06 45 58 50 41 4E 44`                                                                                                          | String literal      | 6 bytes, `"EXPAND"`                             |
| `$09EE`     | `$11EF` | `B9`                                                                                                                               | Keyword             | `THEN`                                          |
| `$09EF`     | `$11F0` | `B3`                                                                                                                               | Keyword             | `GET`                                           |
| `$09F0`     | `$11F1` | `F4 03`                                                                                                                            | Variable reference  | STR slot 3 (`K$`)                               |
| `$09F2`     | `$11F3` | `3A`                                                                                                                               | Statement separator | `:`                                             |
| `$09F3`     | `$11F4` | `AF`                                                                                                                               | Keyword             | `POKE`                                          |
| `$09F4`     | `$11F5` | `EF 80 C0`                                                                                                                         | 16-bit integer      | `$C080`                                         |
| `$09F7`     | `$11F8` | `BD`                                                                                                                               | Keyword             | `+`                                             |
| `$09F8`     | `$11F9` | `F3 04`                                                                                                                            | Variable reference  | INT slot 4 (`SL%`)                              |
| `$09FA`     | `$11FB` | `BF`                                                                                                                               | Keyword             | `*`                                             |
| `$09FB`     | `$11FC` | `ED 10`                                                                                                                            | 8-bit integer       | `$10`                                           |
| `$09FD`     | `$11FE` | `2C`                                                                                                                               | Character           | `","`                                           |
| `$09FE`     | `$11FF` | `EC 00`                                                                                                                            | 8-bit integer       | 0                                               |
| `$0A00`     | `$1201` | `3A`                                                                                                                               | Statement separator | `:`                                             |
| `$0A01`     | `$1202` | `AA`                                                                                                                               | Keyword             | `REM`                                           |
| `$0A02`     | `$1203` | `20 41 20 4B 45 59 3A 20 54 48 45 20 43 41 52 44 27 53 20 4D 4F 44 45 20 30 2C 20 54 48 45 20 2F 2F 45 27 53 20 53 43 52 45 45 4E` | Comment text        | `" A KEY: THE CARD'S MODE 0, THE //E'S SCREEN"` |
| `$0A2D`     | `$122E` | `00`                                                                                                                               | Line terminator     | `$00`                                           |

### Line 560

| File offset | Address | Bytes               | Field               | Value             |
| ----------- | ------- | ------------------- | ------------------- | ----------------- |
| `$0A2E`     | `$122F` | `47 12`             | Next line           | `$1247`           |
| `$0A30`     | `$1231` | `30 02`             | Line number         | 560               |
| `$0A32`     | `$1233` | `88`                | Keyword             | `TEXT`            |
| `$0A33`     | `$1234` | `3A`                | Statement separator | `:`               |
| `$0A34`     | `$1235` | `B0`                | Keyword             | `PRINT`           |
| `$0A35`     | `$1236` | `F4 00`             | Variable reference  | STR slot 0 (`D$`) |
| `$0A37`     | `$1238` | `F1 04 52 55 4E 20` | String literal      | 4 bytes, `"RUN "` |
| `$0A3D`     | `$123E` | `F4 02`             | Variable reference  | STR slot 2 (`V$`) |
| `$0A3F`     | `$1240` | `F1 04 44 45 4D 4F` | String literal      | 4 bytes, `"DEMO"` |
| `$0A45`     | `$1246` | `00`                | Line terminator     | `$00`             |

### Line 900

| File offset | Address | Bytes                                                                                                   | Field           | Value                                  |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------- | --------------- | -------------------------------------- |
| `$0A46`     | `$1247` | `6F 12`                                                                                                 | Next line       | `$126F`                                |
| `$0A48`     | `$1249` | `84 03`                                                                                                 | Line number     | 900                                    |
| `$0A4A`     | `$124B` | `AA`                                                                                                    | Keyword         | `REM`                                  |
| `$0A4B`     | `$124C` | `20 41 4E 20 45 52 52 4F 52 3A 20 49 54 53 20 43 4F 44 45 2C 20 54 48 45 4E 20 54 48 45 20 4D 45 4E 55` | Comment text    | `" AN ERROR: ITS CODE, THEN THE MENU"` |
| `$0A6D`     | `$126E` | `00`                                                                                                    | Line terminator | `$00`                                  |

### Line 901

| File offset | Address | Bytes   | Field               | Value             |
| ----------- | ------- | ------- | ------------------- | ----------------- |
| `$0A6E`     | `$126F` | `83 12` | Next line           | `$1283`           |
| `$0A70`     | `$1271` | `85 03` | Line number         | 901               |
| `$0A72`     | `$1273` | `F3 05` | Variable reference  | INT slot 5 (`E%`) |
| `$0A74`     | `$1275` | `C5`    | Keyword             | `=`               |
| `$0A75`     | `$1276` | `D6`    | Keyword             | `PEEK`            |
| `$0A76`     | `$1277` | `28`    | Character           | `"("`             |
| `$0A77`     | `$1278` | `ED DE` | 8-bit integer       | `$DE`             |
| `$0A79`     | `$127A` | `29`    | Character           | `")"`             |
| `$0A7A`     | `$127B` | `3A`    | Statement separator | `:`               |
| `$0A7B`     | `$127C` | `AF`    | Keyword             | `POKE`            |
| `$0A7C`     | `$127D` | `ED D8` | 8-bit integer       | `$D8`             |
| `$0A7E`     | `$127F` | `2C`    | Character           | `","`             |
| `$0A7F`     | `$1280` | `EC 00` | 8-bit integer       | 0                 |
| `$0A81`     | `$1282` | `00`    | Line terminator     | `$00`             |

### Line 905

| File offset | Address | Bytes         | Field              | Value              |
| ----------- | ------- | ------------- | ------------------ | ------------------ |
| `$0A82`     | `$1283` | `94 12`       | Next line          | `$1294`            |
| `$0A84`     | `$1285` | `89 03`       | Line number        | 905                |
| `$0A86`     | `$1287` | `A5`          | Keyword            | `IF`               |
| `$0A87`     | `$1288` | `F3 05`       | Variable reference | INT slot 5 (`E%`)  |
| `$0A89`     | `$128A` | `C5`          | Keyword            | `=`                |
| `$0A8A`     | `$128B` | `EC FF`       | 8-bit integer      | 255                |
| `$0A8C`     | `$128D` | `B9`          | Keyword            | `THEN`             |
| `$0A8D`     | `$128E` | `A4`          | Keyword            | `GOTO`             |
| `$0A8E`     | `$128F` | `DB 0F 18 01` | Line target        | Line 280 → `$0FDB` |
| `$0A92`     | `$1293` | `00`          | Line terminator    | `$00`              |

### Line 910

| File offset | Address | Bytes                              | Field               | Value                   |
| ----------- | ------- | ---------------------------------- | ------------------- | ----------------------- |
| `$0A93`     | `$1294` | `D5 12`                            | Next line           | `$12D5`                 |
| `$0A95`     | `$1296` | `8E 03`                            | Line number         | 910                     |
| `$0A97`     | `$1298` | `AF`                               | Keyword             | `POKE`                  |
| `$0A98`     | `$1299` | `EF 0E C0`                         | 16-bit integer      | `$C00E`                 |
| `$0A9B`     | `$129C` | `2C`                               | Character           | `","`                   |
| `$0A9C`     | `$129D` | `EC 00`                            | 8-bit integer       | 0                       |
| `$0A9E`     | `$129F` | `3A`                               | Statement separator | `:`                     |
| `$0A9F`     | `$12A0` | `B0`                               | Keyword             | `PRINT`                 |
| `$0AA0`     | `$12A1` | `F4 00`                            | Variable reference  | STR slot 0 (`D$`)       |
| `$0AA2`     | `$12A3` | `F1 07 50 52 45 46 49 58 20`       | String literal      | 7 bytes, `"PREFIX "`    |
| `$0AAB`     | `$12AC` | `F4 01`                            | Variable reference  | STR slot 1 (`P$`)       |
| `$0AAD`     | `$12AE` | `3A`                               | Statement separator | `:`                     |
| `$0AAE`     | `$12AF` | `B0`                               | Keyword             | `PRINT`                 |
| `$0AAF`     | `$12B0` | `F4 04`                            | Variable reference  | STR slot 4 (`CR$`)      |
| `$0AB1`     | `$12B2` | `3B`                               | Character           | `";"`                   |
| `$0AB2`     | `$12B3` | `3A`                               | Statement separator | `:`                     |
| `$0AB3`     | `$12B4` | `88`                               | Keyword             | `TEXT`                  |
| `$0AB4`     | `$12B5` | `3A`                               | Statement separator | `:`                     |
| `$0AB5`     | `$12B6` | `96`                               | Keyword             | `HOME`                  |
| `$0AB6`     | `$12B7` | `3A`                               | Statement separator | `:`                     |
| `$0AB7`     | `$12B8` | `B0`                               | Keyword             | `PRINT`                 |
| `$0AB8`     | `$12B9` | `F1 06 45 72 72 6F 72 20`          | String literal      | 6 bytes, `"Error "`     |
| `$0AC0`     | `$12C1` | `F3 05`                            | Variable reference  | INT slot 5 (`E%`)       |
| `$0AC2`     | `$12C3` | `F1 09 20 72 75 6E 6E 69 6E 67 20` | String literal      | 9 bytes, `" running "`  |
| `$0ACD`     | `$12CE` | `F7 00`                            | Variable reference  | STR array slot 0 (`F$`) |
| `$0ACF`     | `$12D0` | `28`                               | Character           | `"("`                   |
| `$0AD0`     | `$12D1` | `F3 00`                            | Variable reference  | INT slot 0 (`S%`)       |
| `$0AD2`     | `$12D3` | `29`                               | Character           | `")"`                   |
| `$0AD3`     | `$12D4` | `00`                               | Line terminator     | `$00`                   |

### Line 920

| File offset | Address | Bytes                                             | Field              | Value                        |
| ----------- | ------- | ------------------------------------------------- | ------------------ | ---------------------------- |
| `$0AD4`     | `$12D5` | `F2 12`                                           | Next line          | `$12F2`                      |
| `$0AD6`     | `$12D7` | `98 03`                                           | Line number        | 920                          |
| `$0AD8`     | `$12D9` | `A5`                                              | Keyword            | `IF`                         |
| `$0AD9`     | `$12DA` | `F3 05`                                           | Variable reference | INT slot 5 (`E%`)            |
| `$0ADB`     | `$12DC` | `C5`                                              | Keyword            | `=`                          |
| `$0ADC`     | `$12DD` | `EC 06`                                           | 8-bit integer      | 6                            |
| `$0ADE`     | `$12DF` | `B9`                                              | Keyword            | `THEN`                       |
| `$0ADF`     | `$12E0` | `B0`                                              | Keyword            | `PRINT`                      |
| `$0AE0`     | `$12E1` | `F1 0E 46 69 6C 65 20 6E 6F 74 20 66 6F 75 6E 64` | String literal     | 14 bytes, `"File not found"` |
| `$0AF0`     | `$12F1` | `00`                                              | Line terminator    | `$00`                        |

### Line 930

| File offset | Address | Bytes                                                | Field               | Value                         |
| ----------- | ------- | ---------------------------------------------------- | ------------------- | ----------------------------- |
| `$0AF1`     | `$12F2` | `14 13`                                              | Next line           | `$1314`                       |
| `$0AF3`     | `$12F4` | `A2 03`                                              | Line number         | 930                           |
| `$0AF5`     | `$12F6` | `B0`                                                 | Keyword             | `PRINT`                       |
| `$0AF6`     | `$12F7` | `F1 0F 41 20 6B 65 79 3A 20 74 68 65 20 6D 65 6E 75` | String literal      | 15 bytes, `"A key: the menu"` |
| `$0B07`     | `$1308` | `3B`                                                 | Character           | `";"`                         |
| `$0B08`     | `$1309` | `3A`                                                 | Statement separator | `:`                           |
| `$0B09`     | `$130A` | `B3`                                                 | Keyword             | `GET`                         |
| `$0B0A`     | `$130B` | `F4 03`                                              | Variable reference  | STR slot 3 (`K$`)             |
| `$0B0C`     | `$130D` | `3A`                                                 | Statement separator | `:`                           |
| `$0B0D`     | `$130E` | `A4`                                                 | Keyword             | `GOTO`                        |
| `$0B0E`     | `$130F` | `9B 0D 78 00`                                        | Line target         | Line 120 → `$0D9B`            |
| `$0B12`     | `$1313` | `00`                                                 | Line terminator     | `$00`                         |

### Line 1000

| File offset | Address | Bytes                                                                                                                                                                                                                                                                                                   | Field           | Value                                                                                                    |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------- | -------------------------------------------------------------------------------------------------------- |
| `$0B13`     | `$1314` | `7C 13`                                                                                                                                                                                                                                                                                                 | Next line       | `$137C`                                                                                                  |
| `$0B15`     | `$1316` | `E8 03`                                                                                                                                                                                                                                                                                                 | Line number     | 1000                                                                                                     |
| `$0B17`     | `$1318` | `AA`                                                                                                                                                                                                                                                                                                    | Keyword         | `REM`                                                                                                    |
| `$0B18`     | `$1319` | `20 46 49 4E 44 20 54 48 45 20 56 49 44 45 4F 20 43 41 52 44 3A 20 22 56 43 22 20 41 54 20 24 43 4E 46 30 2C 20 49 54 53 20 56 45 52 53 49 4F 4E 20 56 43 20 41 54 20 24 43 4E 46 32 2C 20 53 4C 4F 54 43 58 52 4F 4D 20 4F 4E 20 46 49 52 53 54 3B 20 53 4C 20 30 20 57 49 54 48 4F 55 54 20 4F 4E 45` | Comment text    | `" FIND THE VIDEO CARD: \"VC\" AT $CNF0, ITS VERSION VC AT $CNF2, SLOTCXROM ON FIRST; SL 0 WITHOUT ONE"` |
| `$0B7A`     | `$137B` | `00`                                                                                                                                                                                                                                                                                                    | Line terminator | `$00`                                                                                                    |

### Line 1010

| File offset | Address | Bytes      | Field               | Value              |
| ----------- | ------- | ---------- | ------------------- | ------------------ |
| `$0B7B`     | `$137C` | `D1 13`    | Next line           | `$13D1`            |
| `$0B7D`     | `$137E` | `F2 03`    | Line number         | 1010               |
| `$0B7F`     | `$1380` | `AF`       | Keyword             | `POKE`             |
| `$0B80`     | `$1381` | `EF 06 C0` | 16-bit integer      | `$C006`            |
| `$0B83`     | `$1384` | `2C`       | Character           | `","`              |
| `$0B84`     | `$1385` | `EC 00`    | 8-bit integer       | 0                  |
| `$0B86`     | `$1387` | `3A`       | Statement separator | `:`                |
| `$0B87`     | `$1388` | `F3 04`    | Variable reference  | INT slot 4 (`SL%`) |
| `$0B89`     | `$138A` | `C5`       | Keyword             | `=`                |
| `$0B8A`     | `$138B` | `EC 00`    | 8-bit integer       | 0                  |
| `$0B8C`     | `$138D` | `3A`       | Statement separator | `:`                |
| `$0B8D`     | `$138E` | `81`       | Keyword             | `FOR`              |
| `$0B8E`     | `$138F` | `F3 01`    | Variable reference  | INT slot 1 (`I%`)  |
| `$0B90`     | `$1391` | `C5`       | Keyword             | `=`                |
| `$0B91`     | `$1392` | `EC 01`    | 8-bit integer       | 1                  |
| `$0B93`     | `$1394` | `B6`       | Keyword             | `TO`               |
| `$0B94`     | `$1395` | `EC 07`    | 8-bit integer       | 7                  |
| `$0B96`     | `$1397` | `3A`       | Statement separator | `:`                |
| `$0B97`     | `$1398` | `F2 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$0B99`     | `$139A` | `C5`       | Keyword             | `=`                |
| `$0B9A`     | `$139B` | `EF 00 C0` | 16-bit integer      | `$C000`            |
| `$0B9D`     | `$139E` | `BD`       | Keyword             | `+`                |
| `$0B9E`     | `$139F` | `F3 01`    | Variable reference  | INT slot 1 (`I%`)  |
| `$0BA0`     | `$13A1` | `BF`       | Keyword             | `*`                |
| `$0BA1`     | `$13A2` | `EF 00 01` | 16-bit integer      | `$100`             |
| `$0BA4`     | `$13A5` | `3A`       | Statement separator | `:`                |
| `$0BA5`     | `$13A6` | `A5`       | Keyword             | `IF`               |
| `$0BA6`     | `$13A7` | `D6`       | Keyword             | `PEEK`             |
| `$0BA7`     | `$13A8` | `28`       | Character           | `"("`              |
| `$0BA8`     | `$13A9` | `F2 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$0BAA`     | `$13AB` | `BD`       | Keyword             | `+`                |
| `$0BAB`     | `$13AC` | `ED F0`    | 8-bit integer       | `$F0`              |
| `$0BAD`     | `$13AE` | `29`       | Character           | `")"`              |
| `$0BAE`     | `$13AF` | `C5`       | Keyword             | `=`                |
| `$0BAF`     | `$13B0` | `ED 56`    | 8-bit integer       | `$56`              |
| `$0BB1`     | `$13B2` | `C2`       | Keyword             | `AND`              |
| `$0BB2`     | `$13B3` | `D6`       | Keyword             | `PEEK`             |
| `$0BB3`     | `$13B4` | `28`       | Character           | `"("`              |
| `$0BB4`     | `$13B5` | `F2 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$0BB6`     | `$13B7` | `BD`       | Keyword             | `+`                |
| `$0BB7`     | `$13B8` | `ED F1`    | 8-bit integer       | `$F1`              |
| `$0BB9`     | `$13BA` | `29`       | Character           | `")"`              |
| `$0BBA`     | `$13BB` | `C5`       | Keyword             | `=`                |
| `$0BBB`     | `$13BC` | `ED 43`    | 8-bit integer       | `$43`              |
| `$0BBD`     | `$13BE` | `B9`       | Keyword             | `THEN`             |
| `$0BBE`     | `$13BF` | `F3 04`    | Variable reference  | INT slot 4 (`SL%`) |
| `$0BC0`     | `$13C1` | `C5`       | Keyword             | `=`                |
| `$0BC1`     | `$13C2` | `F3 01`    | Variable reference  | INT slot 1 (`I%`)  |
| `$0BC3`     | `$13C4` | `3A`       | Statement separator | `:`                |
| `$0BC4`     | `$13C5` | `F3 09`    | Variable reference  | INT slot 9 (`VC%`) |
| `$0BC6`     | `$13C7` | `C5`       | Keyword             | `=`                |
| `$0BC7`     | `$13C8` | `D6`       | Keyword             | `PEEK`             |
| `$0BC8`     | `$13C9` | `28`       | Character           | `"("`              |
| `$0BC9`     | `$13CA` | `F2 00`    | Variable reference  | REAL slot 0 (`B`)  |
| `$0BCB`     | `$13CC` | `BD`       | Keyword             | `+`                |
| `$0BCC`     | `$13CD` | `ED F2`    | 8-bit integer       | `$F2`              |
| `$0BCE`     | `$13CF` | `29`       | Character           | `")"`              |
| `$0BCF`     | `$13D0` | `00`       | Line terminator     | `$00`              |

### Line 1020

| File offset | Address | Bytes   | Field               | Value    |
| ----------- | ------- | ------- | ------------------- | -------- |
| `$0BD0`     | `$13D1` | `D9 13` | Next line           | `$13D9`  |
| `$0BD2`     | `$13D3` | `FC 03` | Line number         | 1020     |
| `$0BD4`     | `$13D5` | `82`    | Keyword             | `NEXT`   |
| `$0BD5`     | `$13D6` | `3A`    | Statement separator | `:`      |
| `$0BD6`     | `$13D7` | `A9`    | Keyword             | `RETURN` |
| `$0BD7`     | `$13D8` | `00`    | Line terminator     | `$00`    |

### Line 1100

| File offset | Address | Bytes                                                                                                                                                                                                                                                                                                                                                                  | Field           | Value                                                                                                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------------------------------------------------------------------------------------------- |
| `$0BD8`     | `$13D9` | `56 14`                                                                                                                                                                                                                                                                                                                                                                | Next line       | `$1456`                                                                                                                     |
| `$0BDA`     | `$13DB` | `4C 04`                                                                                                                                                                                                                                                                                                                                                                | Line number     | 1100                                                                                                                        |
| `$0BDC`     | `$13DD` | `AA`                                                                                                                                                                                                                                                                                                                                                                   | Keyword         | `REM`                                                                                                                       |
| `$0BDD`     | `$13DE` | `20 54 48 45 20 43 4F 4C 4F 55 52 53 3A 20 54 48 45 20 43 41 52 44 27 53 20 43 4F 4E 53 4F 4C 45 20 28 56 45 52 53 49 4F 4E 20 34 20 4F 4E 2C 20 43 4F 20 31 29 2C 20 50 52 23 53 4C 2E 20 54 48 45 20 44 52 41 57 49 4E 47 3A 20 4D 45 4E 55 2E 46 58 27 53 20 26 20 41 4E 44 20 26 4D 2C 20 49 54 53 20 53 4C 4F 54 20 41 54 20 24 32 34 30 30 20 28 39 32 31 36 29` | Comment text    | `" THE COLOURS: THE CARD'S CONSOLE (VERSION 4 ON, CO 1), PR#SL. THE DRAWING: MENU.FX'S & AND &M, ITS SLOT AT $2400 (9216)"` |
| `$0C54`     | `$1455` | `00`                                                                                                                                                                                                                                                                                                                                                                   | Line terminator | `$00`                                                                                                                       |

### Line 1105

| File offset | Address | Bytes                                                                                                                                                                                                                                                                                                                                                                           | Field           | Value                                                                                                                          |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------------------------------------------------------------------------------------------ |
| `$0C55`     | `$1456` | `D6 14`                                                                                                                                                                                                                                                                                                                                                                         | Next line       | `$14D6`                                                                                                                        |
| `$0C57`     | `$1458` | `51 04`                                                                                                                                                                                                                                                                                                                                                                         | Line number     | 1105                                                                                                                           |
| `$0C59`     | `$145A` | `AA`                                                                                                                                                                                                                                                                                                                                                                            | Keyword         | `REM`                                                                                                                          |
| `$0C5A`     | `$145B` | `20 54 48 45 20 43 55 52 53 4F 52 20 41 20 53 54 45 41 44 59 20 4D 4F 55 53 45 54 45 58 54 20 4F 50 45 4E 20 41 50 50 4C 45 2C 20 53 45 54 20 42 59 20 4D 45 4E 55 2E 46 58 27 53 20 26 4D 3B 20 43 52 24 20 54 48 45 20 2F 2F 45 27 53 20 42 41 43 4B 20 28 43 54 52 4C 2D 43 2C 20 46 4C 41 47 53 20 30 2C 20 54 48 45 20 43 48 45 43 4B 45 52 42 4F 41 52 44 20 24 46 46 29` | Comment text    | `" THE CURSOR A STEADY MOUSETEXT OPEN APPLE, SET BY MENU.FX'S &M; CR$ THE //E'S BACK (CTRL-C, FLAGS 0, THE CHECKERBOARD $FF)"` |
| `$0CD4`     | `$14D5` | `00`                                                                                                                                                                                                                                                                                                                                                                            | Line terminator | `$00`                                                                                                                          |

### Line 1110

| File offset | Address | Bytes   | Field               | Value              |
| ----------- | ------- | ------- | ------------------- | ------------------ |
| `$0CD5`     | `$14D6` | `EF 14` | Next line           | `$14EF`            |
| `$0CD7`     | `$14D8` | `56 04` | Line number         | 1110               |
| `$0CD9`     | `$14DA` | `F3 08` | Variable reference  | INT slot 8 (`CO%`) |
| `$0CDB`     | `$14DC` | `C5`    | Keyword             | `=`                |
| `$0CDC`     | `$14DD` | `F3 04` | Variable reference  | INT slot 4 (`SL%`) |
| `$0CDE`     | `$14DF` | `C4`    | Keyword             | `>`                |
| `$0CDF`     | `$14E0` | `EC 00` | 8-bit integer       | 0                  |
| `$0CE1`     | `$14E2` | `C2`    | Keyword             | `AND`              |
| `$0CE2`     | `$14E3` | `F3 09` | Variable reference  | INT slot 9 (`VC%`) |
| `$0CE4`     | `$14E5` | `C4`    | Keyword             | `>`                |
| `$0CE5`     | `$14E6` | `EC 03` | 8-bit integer       | 3                  |
| `$0CE7`     | `$14E8` | `3A`    | Statement separator | `:`                |
| `$0CE8`     | `$14E9` | `F4 04` | Variable reference  | STR slot 4 (`CR$`) |
| `$0CEA`     | `$14EB` | `C5`    | Keyword             | `=`                |
| `$0CEB`     | `$14EC` | `F1 00` | String literal      | 0 bytes, `""`      |
| `$0CED`     | `$14EE` | `00`    | Line terminator     | `$00`              |

### Line 1115

| File offset | Address | Bytes                                          | Field               | Value                       |
| ----------- | ------- | ---------------------------------------------- | ------------------- | --------------------------- |
| `$0CEE`     | `$14EF` | `37 15`                                        | Next line           | `$1537`                     |
| `$0CF0`     | `$14F1` | `5B 04`                                        | Line number         | 1115                        |
| `$0CF2`     | `$14F3` | `B0`                                           | Keyword             | `PRINT`                     |
| `$0CF3`     | `$14F4` | `F4 00`                                        | Variable reference  | STR slot 0 (`D$`)           |
| `$0CF5`     | `$14F6` | `F1 0D 42 4C 4F 41 44 20 4D 45 4E 55 2E 46 58` | String literal      | 13 bytes, `"BLOAD MENU.FX"` |
| `$0D04`     | `$1505` | `3A`                                           | Statement separator | `:`                         |
| `$0D05`     | `$1506` | `AF`                                           | Keyword             | `POKE`                      |
| `$0D06`     | `$1507` | `EF 00 24`                                     | 16-bit integer      | `$2400`                     |
| `$0D09`     | `$150A` | `2C`                                           | Character           | `","`                       |
| `$0D0A`     | `$150B` | `28`                                           | Character           | `"("`                       |
| `$0D0B`     | `$150C` | `ED C0`                                        | 8-bit integer       | `$C0`                       |
| `$0D0D`     | `$150E` | `BD`                                           | Keyword             | `+`                         |
| `$0D0E`     | `$150F` | `F3 04`                                        | Variable reference  | INT slot 4 (`SL%`)          |
| `$0D10`     | `$1511` | `29`                                           | Character           | `")"`                       |
| `$0D11`     | `$1512` | `BF`                                           | Keyword             | `*`                         |
| `$0D12`     | `$1513` | `F3 08`                                        | Variable reference  | INT slot 8 (`CO%`)          |
| `$0D14`     | `$1515` | `3A`                                           | Statement separator | `:`                         |
| `$0D15`     | `$1516` | `AF`                                           | Keyword             | `POKE`                      |
| `$0D16`     | `$1517` | `EF F5 03`                                     | 16-bit integer      | `$3F5`                      |
| `$0D19`     | `$151A` | `2C`                                           | Character           | `","`                       |
| `$0D1A`     | `$151B` | `ED 4C`                                        | 8-bit integer       | `$4C`                       |
| `$0D1C`     | `$151D` | `3A`                                           | Statement separator | `:`                         |
| `$0D1D`     | `$151E` | `AF`                                           | Keyword             | `POKE`                      |
| `$0D1E`     | `$151F` | `EF F6 03`                                     | 16-bit integer      | `$3F6`                      |
| `$0D21`     | `$1522` | `2C`                                           | Character           | `","`                       |
| `$0D22`     | `$1523` | `ED 01`                                        | 8-bit integer       | `$1`                        |
| `$0D24`     | `$1525` | `3A`                                           | Statement separator | `:`                         |
| `$0D25`     | `$1526` | `AF`                                           | Keyword             | `POKE`                      |
| `$0D26`     | `$1527` | `EF F7 03`                                     | 16-bit integer      | `$3F7`                      |
| `$0D29`     | `$152A` | `2C`                                           | Character           | `","`                       |
| `$0D2A`     | `$152B` | `ED 24`                                        | 8-bit integer       | `$24`                       |
| `$0D2C`     | `$152D` | `3A`                                           | Statement separator | `:`                         |
| `$0D2D`     | `$152E` | `A5`                                           | Keyword             | `IF`                        |
| `$0D2E`     | `$152F` | `F3 08`                                        | Variable reference  | INT slot 8 (`CO%`)          |
| `$0D30`     | `$1531` | `C5`                                           | Keyword             | `=`                         |
| `$0D31`     | `$1532` | `EC 00`                                        | 8-bit integer       | 0                           |
| `$0D33`     | `$1534` | `B9`                                           | Keyword             | `THEN`                      |
| `$0D34`     | `$1535` | `A9`                                           | Keyword             | `RETURN`                    |
| `$0D35`     | `$1536` | `00`                                           | Line terminator     | `$00`                       |

### Line 1120

| File offset | Address | Bytes            | Field               | Value              |
| ----------- | ------- | ---------------- | ------------------- | ------------------ |
| `$0D36`     | `$1537` | `5B 15`          | Next line           | `$155B`            |
| `$0D38`     | `$1539` | `60 04`          | Line number         | 1120               |
| `$0D3A`     | `$153B` | `B0`             | Keyword             | `PRINT`            |
| `$0D3B`     | `$153C` | `F4 00`          | Variable reference  | STR slot 0 (`D$`)  |
| `$0D3D`     | `$153E` | `F1 03 50 52 23` | String literal      | 3 bytes, `"PR#"`   |
| `$0D42`     | `$1543` | `F3 04`          | Variable reference  | INT slot 4 (`SL%`) |
| `$0D44`     | `$1545` | `3A`             | Statement separator | `:`                |
| `$0D45`     | `$1546` | `F4 04`          | Variable reference  | STR slot 4 (`CR$`) |
| `$0D47`     | `$1548` | `C5`             | Keyword             | `=`                |
| `$0D48`     | `$1549` | `DB`             | Keyword             | `CHR$`             |
| `$0D49`     | `$154A` | `28`             | Character           | `"("`              |
| `$0D4A`     | `$154B` | `EC 03`          | 8-bit integer       | 3                  |
| `$0D4C`     | `$154D` | `29`             | Character           | `")"`              |
| `$0D4D`     | `$154E` | `BD`             | Keyword             | `+`                |
| `$0D4E`     | `$154F` | `F1 01 30`       | String literal      | 1 bytes, `"0"`     |
| `$0D51`     | `$1552` | `BD`             | Keyword             | `+`                |
| `$0D52`     | `$1553` | `DB`             | Keyword             | `CHR$`             |
| `$0D53`     | `$1554` | `28`             | Character           | `"("`              |
| `$0D54`     | `$1555` | `EC 7F`          | 8-bit integer       | 127                |
| `$0D56`     | `$1557` | `29`             | Character           | `")"`              |
| `$0D57`     | `$1558` | `3A`             | Statement separator | `:`                |
| `$0D58`     | `$1559` | `A9`             | Keyword             | `RETURN`           |
| `$0D59`     | `$155A` | `00`             | Line terminator     | `$00`              |

### Line 2000

| File offset | Address | Bytes                                                                                                                                                                                                                                                                     | Field           | Value                                                                                        |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------- | -------------------------------------------------------------------------------------------- |
| `$0D5A`     | `$155B` | `B9 15`                                                                                                                                                                                                                                                                   | Next line       | `$15B9`                                                                                      |
| `$0D5C`     | `$155D` | `D0 07`                                                                                                                                                                                                                                                                   | Line number     | 2000                                                                                         |
| `$0D5E`     | `$155F` | `AA`                                                                                                                                                                                                                                                                      | Keyword         | `REM`                                                                                        |
| `$0D5F`     | `$1560` | `20 45 41 43 48 20 44 45 4D 4F 3A 20 49 54 53 20 46 49 4C 45 2C 20 49 54 53 20 4B 49 4E 44 20 28 53 45 45 20 35 30 30 29 2C 20 49 54 53 20 54 49 54 4C 45 2C 20 34 20 4C 49 4E 45 53 20 4F 46 20 44 45 53 43 52 49 50 54 49 4F 4E 20 28 33 38 20 43 4F 4C 55 4D 4E 53 29` | Comment text    | `" EACH DEMO: ITS FILE, ITS KIND (SEE 500), ITS TITLE, 4 LINES OF DESCRIPTION (38 COLUMNS)"` |
| `$0DB7`     | `$15B8` | `00`                                                                                                                                                                                                                                                                      | Line terminator | `$00`                                                                                        |

### Line 2001

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$0DB8`     | `$15B9` | `03 16`                                                                                                                | Next line       | `$1603`                                   |
| `$0DBA`     | `$15BB` | `D1 07`                                                                                                                | Line number     | 2001                                      |
| `$0DBC`     | `$15BD` | `83 02 16`                                                                                                             | DATA            | Ends at `$1602`                           |
| `$0DBF`     | `$15C0` | `F5 05 49 4E 54 52 4F`                                                                                                 | DATA item       | `"INTRO"`                                 |
| `$0DC6`     | `$15C7` | `EB 01`                                                                                                                | DATA item       | 1                                         |
| `$0DC8`     | `$15C9` | `F5 0F 44 65 6D 6F 73 63 65 6E 65 20 69 6E 74 72 6F`                                                                   | DATA item       | `"Demoscene intro"`                       |
| `$0DD9`     | `$15DA` | `F5 25 41 20 6C 6F 67 6F 2C 20 72 61 69 6E 62 6F 77 73 20 61 6E 64 20 6C 65 74 74 65 72 73 20 63 6F 6C 6F 75 72 65 64` | DATA item       | `"A logo, rainbows and letters coloured"` |
| `$0E00`     | `$1601` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$0E01`     | `$1602` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2002

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$0E02`     | `$1603` | `64 16`                                                                                                                   | Next line       | `$1664`                                    |
| `$0E04`     | `$1605` | `D2 07`                                                                                                                   | Line number     | 2002                                       |
| `$0E06`     | `$1607` | `83 63 16`                                                                                                                | DATA            | Ends at `$1663`                            |
| `$0E09`     | `$160A` | `F5 26 62 79 20 70 61 6C 65 74 74 65 20 63 79 63 6C 69 6E 67 2C 20 61 20 73 69 6E 65 20 73 63 72 6F 6C 6C 65 72 20 6F 66` | DATA item       | `"by palette cycling, a sine scroller of"` |
| `$0E31`     | `$1632` | `F5 23 73 70 72 69 74 65 73 2C 20 73 74 61 72 73 2C 20 61 20 4D 4F 44 20 61 6E 64 20 69 74 73 20 62 61 72 73 2E`          | DATA item       | `"sprites, stars, a MOD and its bars."`    |
| `$0E56`     | `$1657` | `F5 09 45 73 63 20 71 75 69 74 73`                                                                                        | DATA item       | `"Esc quits"`                              |
| `$0E61`     | `$1662` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$0E62`     | `$1663` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2003

| File offset | Address | Bytes                                                                                                               | Field           | Value                                    |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------- | --------------- | ---------------------------------------- |
| `$0E63`     | `$1664` | `AF 16`                                                                                                             | Next line       | `$16AF`                                  |
| `$0E65`     | `$1666` | `D3 07`                                                                                                             | Line number     | 2003                                     |
| `$0E67`     | `$1668` | `83 AE 16`                                                                                                          | DATA            | Ends at `$16AE`                          |
| `$0E6A`     | `$166B` | `F5 07 43 59 43 4C 49 4E 47`                                                                                        | DATA item       | `"CYCLING"`                              |
| `$0E73`     | `$1674` | `EB 00`                                                                                                             | DATA item       | 0                                        |
| `$0E75`     | `$1676` | `F5 0F 50 61 6C 65 74 74 65 20 63 79 63 6C 69 6E 67`                                                                | DATA item       | `"Palette cycling"`                      |
| `$0E86`     | `$1687` | `F5 24 41 20 77 61 74 65 72 66 61 6C 6C 2C 20 61 20 6C 61 6B 65 2C 20 6C 61 76 61 20 61 6E 64 20 73 74 61 72 73 3A` | DATA item       | `"A waterfall, a lake, lava and stars:"` |
| `$0EAC`     | `$16AD` | `00`                                                                                                                | DATA terminator | `$00`                                    |
| `$0EAD`     | `$16AE` | `00`                                                                                                                | Line terminator | `$00`                                    |

### Line 2004

| File offset | Address | Bytes                                                                                                                        | Field           | Value                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------- |
| `$0EAE`     | `$16AF` | `16 17`                                                                                                                      | Next line       | `$1716`                                     |
| `$0EB0`     | `$16B1` | `D4 07`                                                                                                                      | Line number     | 2004                                        |
| `$0EB2`     | `$16B3` | `83 15 17`                                                                                                                   | DATA            | Ends at `$1715`                             |
| `$0EB5`     | `$16B6` | `F5 27 6F 6E 6C 79 20 74 68 65 20 70 61 6C 65 74 74 65 20 6D 6F 76 65 73 2C 20 34 20 72 61 6E 67 65 73 20 63 79 63 6C 65 64` | DATA item       | `"only the palette moves, 4 ranges cycled"` |
| `$0EDE`     | `$16DF` | `F5 26 62 79 20 74 68 65 20 63 61 72 64 3B 20 74 68 65 20 36 35 30 32 20 77 61 69 74 73 20 66 6F 72 20 61 20 6B 65 79 2E`    | DATA item       | `"by the card; the 6502 waits for a key."`  |
| `$0F06`     | `$1707` | `F5 0B 41 20 6B 65 79 20 71 75 69 74 73`                                                                                     | DATA item       | `"A key quits"`                             |
| `$0F13`     | `$1714` | `00`                                                                                                                         | DATA terminator | `$00`                                       |
| `$0F14`     | `$1715` | `00`                                                                                                                         | Line terminator | `$00`                                       |

### Line 2005

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$0F15`     | `$1716` | `61 17`                                                                                                                   | Next line       | `$1761`                                    |
| `$0F17`     | `$1718` | `D5 07`                                                                                                                   | Line number     | 2005                                       |
| `$0F19`     | `$171A` | `83 60 17`                                                                                                                | DATA            | Ends at `$1760`                            |
| `$0F1C`     | `$171D` | `F5 04 4B 45 59 53`                                                                                                       | DATA item       | `"KEYS"`                                   |
| `$0F22`     | `$1723` | `EB 01`                                                                                                                   | DATA item       | 1                                          |
| `$0F24`     | `$1725` | `F5 10 53 61 6D 70 6C 65 64 20 6B 65 79 62 6F 61 72 64`                                                                   | DATA item       | `"Sampled keyboard"`                       |
| `$0F36`     | `$1737` | `F5 26 41 20 73 6F 6E 67 27 73 20 73 61 6D 70 6C 65 73 20 70 6C 61 79 65 64 20 62 79 20 74 68 65 20 6B 65 79 73 20 6F 72` | DATA item       | `"A song's samples played by the keys or"` |
| `$0F5E`     | `$175F` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$0F5F`     | `$1760` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2006

| File offset | Address | Bytes                                                                                                                        | Field           | Value                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------- |
| `$0F60`     | `$1761` | `DA 17`                                                                                                                      | Next line       | `$17DA`                                     |
| `$0F62`     | `$1763` | `D6 07`                                                                                                                      | Line number     | 2006                                        |
| `$0F64`     | `$1765` | `83 D9 17`                                                                                                                   | DATA            | Ends at `$17D9`                             |
| `$0F67`     | `$1768` | `F5 26 74 68 65 20 6D 6F 75 73 65 3A 20 38 20 76 6F 69 63 65 73 2C 20 67 6C 6F 77 69 6E 67 20 6B 65 79 73 2C 20 74 68 65`    | DATA item       | `"the mouse: 8 voices, glowing keys, the"`  |
| `$0F8F`     | `$1790` | `F5 27 70 69 74 63 68 20 62 65 6E 74 20 62 79 20 3C 2D 20 2D 3E 2C 20 70 61 6E 6E 65 64 20 62 79 20 74 68 65 20 6B 65 79 2E` | DATA item       | `"pitch bent by <- ->, panned by the key."` |
| `$0FB8`     | `$17B9` | `F5 1D 54 61 62 3A 20 61 6E 6F 74 68 65 72 20 73 6F 75 6E 64 20 20 45 73 63 20 71 75 69 74 73`                               | DATA item       | `"Tab: another sound  Esc quits"`           |
| `$0FD7`     | `$17D8` | `00`                                                                                                                         | DATA terminator | `$00`                                       |
| `$0FD8`     | `$17D9` | `00`                                                                                                                         | Line terminator | `$00`                                       |

### Line 2007

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$0FD9`     | `$17DA` | `27 18`                                                                                                                | Next line       | `$1827`                                   |
| `$0FDB`     | `$17DC` | `D7 07`                                                                                                                | Line number     | 2007                                      |
| `$0FDD`     | `$17DE` | `83 26 18`                                                                                                             | DATA            | Ends at `$1826`                           |
| `$0FE0`     | `$17E1` | `F5 08 42 52 45 41 4B 4F 55 54`                                                                                        | DATA item       | `"BREAKOUT"`                              |
| `$0FEA`     | `$17EB` | `EB 00`                                                                                                                | DATA item       | 0                                         |
| `$0FEC`     | `$17ED` | `F5 0F 53 74 65 72 65 6F 20 62 72 65 61 6B 6F 75 74`                                                                   | DATA item       | `"Stereo breakout"`                       |
| `$0FFD`     | `$17FE` | `F5 25 42 72 69 63 6B 73 20 74 65 78 74 75 72 65 64 20 62 79 20 50 41 54 38 3B 20 74 68 65 20 68 69 74 73 20 61 72 65` | DATA item       | `"Bricks textured by PAT8; the hits are"` |
| `$1024`     | `$1825` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$1025`     | `$1826` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2008

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$1026`     | `$1827` | `A6 18`                                                                                                                   | Next line       | `$18A6`                                    |
| `$1028`     | `$1829` | `D8 07`                                                                                                                   | Line number     | 2008                                       |
| `$102A`     | `$182B` | `83 A5 18`                                                                                                                | DATA            | Ends at `$18A5`                            |
| `$102D`     | `$182E` | `F5 26 74 68 65 20 63 61 72 64 27 73 20 63 6F 6C 6C 69 73 69 6F 6E 20 6D 61 73 6B 73 2C 20 65 61 63 68 20 73 6F 75 6E 64` | DATA item       | `"the card's collision masks, each sound"` |
| `$1055`     | `$1856` | `F5 26 70 61 6E 6E 65 64 20 74 6F 20 74 68 65 20 62 61 6C 6C 2C 20 70 69 74 63 68 65 64 20 62 79 20 74 68 65 20 72 6F 77` | DATA item       | `"panned to the ball, pitched by the row"` |
| `$107D`     | `$187E` | `F5 24 3C 2D 20 2D 3E 2F 6D 6F 75 73 65 20 20 53 70 61 63 65 20 73 65 72 76 65 73 20 20 45 73 63 20 71 75 69 74 73`       | DATA item       | `"<- ->/mouse  Space serves  Esc quits"`   |
| `$10A3`     | `$18A4` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$10A4`     | `$18A5` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2010

| File offset | Address | Bytes                                                                                                                        | Field           | Value                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------- |
| `$10A5`     | `$18A6` | `F4 18`                                                                                                                      | Next line       | `$18F4`                                     |
| `$10A7`     | `$18A8` | `DA 07`                                                                                                                      | Line number     | 2010                                        |
| `$10A9`     | `$18AA` | `83 F3 18`                                                                                                                   | DATA            | Ends at `$18F3`                             |
| `$10AC`     | `$18AD` | `F5 08 49 4E 56 41 44 45 52 53`                                                                                              | DATA item       | `"INVADERS"`                                |
| `$10B6`     | `$18B7` | `EB 00`                                                                                                                      | DATA item       | 0                                           |
| `$10B8`     | `$18B9` | `F5 0E 53 70 61 63 65 20 69 6E 76 61 64 65 72 73`                                                                            | DATA item       | `"Space invaders"`                          |
| `$10C8`     | `$18C9` | `F5 27 41 20 66 6F 72 6D 61 74 69 6F 6E 20 6F 66 20 32 34 20 61 6C 69 65 6E 73 20 6D 61 72 63 68 69 6E 67 20 64 6F 77 6E 2C` | DATA item       | `"A formation of 24 aliens marching down,"` |
| `$10F1`     | `$18F2` | `00`                                                                                                                         | DATA terminator | `$00`                                       |
| `$10F2`     | `$18F3` | `00`                                                                                                                         | Line terminator | `$00`                                       |

### Line 2015

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$10F3`     | `$18F4` | `62 19`                                                                                                                   | Next line       | `$1962`                                    |
| `$10F5`     | `$18F6` | `DF 07`                                                                                                                   | Line number     | 2015                                       |
| `$10F7`     | `$18F8` | `83 61 19`                                                                                                                | DATA            | Ends at `$1961`                            |
| `$10FA`     | `$18FB` | `F5 26 61 6C 6C 20 68 61 72 64 77 61 72 65 20 73 70 72 69 74 65 73 3B 20 74 68 65 20 68 69 74 73 20 61 72 65 20 74 68 65` | DATA item       | `"all hardware sprites; the hits are the"` |
| `$1122`     | `$1923` | `F5 17 63 61 72 64 27 73 20 63 6F 6C 6C 69 73 69 6F 6E 20 6D 61 73 6B 73 2E`                                              | DATA item       | `"card's collision masks."`                |
| `$113B`     | `$193C` | `F5 22 3C 2D 20 2D 3E 20 6D 6F 76 65 20 20 53 70 61 63 65 20 66 69 72 65 73 20 20 45 73 63 20 71 75 69 74 73`             | DATA item       | `"<- -> move  Space fires  Esc quits"`     |
| `$115F`     | `$1960` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$1160`     | `$1961` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2016

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$1161`     | `$1962` | `A3 19`                                                                                                                   | Next line       | `$19A3`                                    |
| `$1163`     | `$1964` | `E0 07`                                                                                                                   | Line number     | 2016                                       |
| `$1165`     | `$1966` | `83 A2 19`                                                                                                                | DATA            | Ends at `$19A2`                            |
| `$1168`     | `$1969` | `F5 05 50 41 49 4E 54`                                                                                                    | DATA item       | `"PAINT"`                                  |
| `$116F`     | `$1970` | `EB 00`                                                                                                                   | DATA item       | 0                                          |
| `$1171`     | `$1972` | `F5 05 50 61 69 6E 74`                                                                                                    | DATA item       | `"Paint"`                                  |
| `$1178`     | `$1979` | `F5 26 41 20 70 61 69 6E 74 20 70 72 6F 67 72 61 6D 20 77 69 74 68 20 74 68 65 20 6D 6F 75 73 65 3A 20 50 41 54 38 27 73` | DATA item       | `"A paint program with the mouse: PAT8's"` |
| `$11A0`     | `$19A1` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$11A1`     | `$19A2` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2017

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$11A2`     | `$19A3` | `10 1A`                                                                                                                | Next line       | `$1A10`                                   |
| `$11A4`     | `$19A5` | `E1 07`                                                                                                                | Line number     | 2017                                      |
| `$11A6`     | `$19A7` | `83 0F 1A`                                                                                                             | DATA            | Ends at `$1A0F`                           |
| `$11A9`     | `$19AA` | `F5 25 66 69 6C 6C 20 70 61 74 74 65 72 6E 73 2C 20 43 4F 50 59 20 58 4F 52 20 72 75 62 62 65 72 20 62 61 6E 64 73 2C` | DATA item       | `"fill patterns, COPY XOR rubber bands,"` |
| `$11D0`     | `$19D1` | `F5 23 46 49 4C 4C 65 64 20 73 74 72 6F 6B 65 73 2E 20 31 2D 34 20 74 6F 6F 6C 73 20 20 43 20 63 6C 65 61 72 73`       | DATA item       | `"FILLed strokes. 1-4 tools  C clears"`   |
| `$11F5`     | `$19F6` | `F5 16 42 20 70 61 70 65 72 3D 70 65 6E 20 20 45 73 63 20 71 75 69 74 73`                                              | DATA item       | `"B paper=pen  Esc quits"`                |
| `$120D`     | `$1A0E` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$120E`     | `$1A0F` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2020

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$120F`     | `$1A10` | `5B 1A`                                                                                                                   | Next line       | `$1A5B`                                    |
| `$1211`     | `$1A12` | `E4 07`                                                                                                                   | Line number     | 2020                                       |
| `$1213`     | `$1A14` | `83 5A 1A`                                                                                                                | DATA            | Ends at `$1A5A`                            |
| `$1216`     | `$1A17` | `F5 0A 50 4C 41 54 46 4F 52 4D 45 52`                                                                                     | DATA item       | `"PLATFORMER"`                             |
| `$1222`     | `$1A23` | `EB 00`                                                                                                                   | DATA item       | 0                                          |
| `$1224`     | `$1A25` | `F5 0A 50 6C 61 74 66 6F 72 6D 65 72`                                                                                     | DATA item       | `"Platformer"`                             |
| `$1230`     | `$1A31` | `F5 26 41 20 6C 65 76 65 6C 20 38 20 73 63 72 65 65 6E 73 20 77 69 64 65 20 73 63 72 6F 6C 6C 65 64 20 62 79 20 74 68 65` | DATA item       | `"A level 8 screens wide scrolled by the"` |
| `$1258`     | `$1A59` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$1259`     | `$1A5A` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2025

| File offset | Address | Bytes                                                                                                                        | Field           | Value                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------- |
| `$125A`     | `$1A5B` | `C3 1A`                                                                                                                      | Next line       | `$1AC3`                                     |
| `$125C`     | `$1A5D` | `E9 07`                                                                                                                      | Line number     | 2025                                        |
| `$125E`     | `$1A5F` | `83 C2 1A`                                                                                                                   | DATA            | Ends at `$1AC2`                             |
| `$1261`     | `$1A62` | `F5 27 63 61 72 64 20 28 44 49 53 50 4C 41 59 29 3A 20 61 20 68 65 72 6F 2C 20 62 6C 6F 62 73 20 74 6F 20 73 74 6F 6D 70 2C` | DATA item       | `"card (DISPLAY): a hero, blobs to stomp,"` |
| `$128A`     | `$1A8B` | `F5 11 3F 20 62 6C 6F 63 6B 73 20 74 6F 20 62 75 6D 70 2E`                                                                   | DATA item       | `"? blocks to bump."`                       |
| `$129D`     | `$1A9E` | `F5 21 3C 2D 20 2D 3E 20 72 75 6E 20 20 53 70 61 63 65 20 6A 75 6D 70 73 20 20 45 73 63 20 71 75 69 74 73`                   | DATA item       | `"<- -> run  Space jumps  Esc quits"`       |
| `$12C0`     | `$1AC1` | `00`                                                                                                                         | DATA terminator | `$00`                                       |
| `$12C1`     | `$1AC2` | `00`                                                                                                                         | Line terminator | `$00`                                       |

### Line 2030

| File offset | Address | Bytes                                                                                                                        | Field           | Value                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------- |
| `$12C2`     | `$1AC3` | `0D 1B`                                                                                                                      | Next line       | `$1B0D`                                     |
| `$12C4`     | `$1AC5` | `EE 07`                                                                                                                      | Line number     | 2030                                        |
| `$12C6`     | `$1AC7` | `83 0C 1B`                                                                                                                   | DATA            | Ends at `$1B0C`                             |
| `$12C9`     | `$1ACA` | `F5 04 57 41 4C 4B`                                                                                                          | DATA item       | `"WALK"`                                    |
| `$12CF`     | `$1AD0` | `EB 00`                                                                                                                      | DATA item       | 0                                           |
| `$12D1`     | `$1AD2` | `F5 0E 57 61 6C 6B 69 6E 67 20 73 70 72 69 74 65`                                                                            | DATA item       | `"Walking sprite"`                          |
| `$12E1`     | `$1AE2` | `F5 27 41 20 63 68 61 72 61 63 74 65 72 20 77 61 6C 6B 69 6E 67 3A 20 61 20 73 70 72 69 74 65 20 61 6E 69 6D 61 74 65 64 2C` | DATA item       | `"A character walking: a sprite animated,"` |
| `$130A`     | `$1B0B` | `00`                                                                                                                         | DATA terminator | `$00`                                       |
| `$130B`     | `$1B0C` | `00`                                                                                                                         | Line terminator | `$00`                                       |

### Line 2035

| File offset | Address | Bytes                                                                                                         | Field           | Value                                  |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------- | --------------- | -------------------------------------- |
| `$130C`     | `$1B0D` | `71 1B`                                                                                                       | Next line       | `$1B71`                                |
| `$130E`     | `$1B0F` | `F3 07`                                                                                                       | Line number     | 2035                                   |
| `$1310`     | `$1B11` | `83 70 1B`                                                                                                    | DATA            | Ends at `$1B70`                        |
| `$1313`     | `$1B14` | `F5 22 66 6C 69 70 70 65 64 2C 20 64 72 61 77 6E 20 62 65 68 69 6E 64 20 61 20 74 72 65 65 20 61 6E 64 20 61` | DATA item       | `"flipped, drawn behind a tree and a"` |
| `$1337`     | `$1B38` | `F5 13 72 6F 63 6B 20 6F 66 20 74 68 65 20 62 69 74 6D 61 70 2E`                                              | DATA item       | `"rock of the bitmap."`                |
| `$134C`     | `$1B4D` | `F5 20 48 6F 6C 64 20 3C 2D 20 6F 72 20 2D 3E 20 74 6F 20 77 61 6C 6B 20 20 45 73 63 20 71 75 69 74 73`       | DATA item       | `"Hold <- or -> to walk  Esc quits"`   |
| `$136E`     | `$1B6F` | `00`                                                                                                          | DATA terminator | `$00`                                  |
| `$136F`     | `$1B70` | `00`                                                                                                          | Line terminator | `$00`                                  |

### Line 2040

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$1370`     | `$1B71` | `C0 1B`                                                                                                          | Next line       | `$1BC0`                                 |
| `$1372`     | `$1B73` | `F8 07`                                                                                                          | Line number     | 2040                                    |
| `$1374`     | `$1B75` | `83 BF 1B`                                                                                                       | DATA            | Ends at `$1BBF`                         |
| `$1377`     | `$1B78` | `F5 0A 43 4F 4C 4C 49 53 49 4F 4E 53`                                                                            | DATA item       | `"COLLISIONS"`                          |
| `$1383`     | `$1B84` | `EB 00`                                                                                                          | DATA item       | 0                                       |
| `$1385`     | `$1B86` | `F5 11 53 70 72 69 74 65 20 63 6F 6C 6C 69 73 69 6F 6E 73`                                                       | DATA item       | `"Sprite collisions"`                   |
| `$1398`     | `$1B99` | `F5 23 38 20 62 61 6C 6C 73 20 62 6F 75 6E 63 69 6E 67 20 61 63 72 6F 73 73 20 62 6C 6F 63 6B 73 3A 20 74 68 65` | DATA item       | `"8 balls bouncing across blocks: the"` |
| `$13BD`     | `$1BBE` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$13BE`     | `$1BBF` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2045

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$13BF`     | `$1BC0` | `1E 1C`                                                                                                                   | Next line       | `$1C1E`                                    |
| `$13C1`     | `$1BC2` | `FD 07`                                                                                                                   | Line number     | 2045                                       |
| `$13C3`     | `$1BC4` | `83 1D 1C`                                                                                                                | DATA            | Ends at `$1C1D`                            |
| `$13C6`     | `$1BC7` | `F5 26 70 61 6E 65 6C 20 6C 69 67 68 74 73 20 74 68 65 20 63 6F 6C 6C 69 73 69 6F 6E 20 62 69 74 73 2C 20 77 68 69 74 65` | DATA item       | `"panel lights the collision bits, white"` |
| `$13EE`     | `$1BEF` | `F5 1B 61 20 62 61 6C 6C 20 68 69 74 2C 20 72 65 64 20 74 68 65 20 62 69 74 6D 61 70 2E`                                  | DATA item       | `"a ball hit, red the bitmap."`            |
| `$140B`     | `$1C0C` | `F5 0E 41 20 6B 65 79 20 73 74 6F 70 73 20 69 74`                                                                         | DATA item       | `"A key stops it"`                         |
| `$141B`     | `$1C1C` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$141C`     | `$1C1D` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2050

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$141D`     | `$1C1E` | `64 1C`                                                                                                          | Next line       | `$1C64`                                 |
| `$141F`     | `$1C20` | `02 08`                                                                                                          | Line number     | 2050                                    |
| `$1421`     | `$1C22` | `83 63 1C`                                                                                                       | DATA            | Ends at `$1C63`                         |
| `$1424`     | `$1C25` | `F5 06 45 58 50 41 4E 44`                                                                                        | DATA item       | `"EXPAND"`                              |
| `$142C`     | `$1C2D` | `EB 00`                                                                                                          | DATA item       | 0                                       |
| `$142E`     | `$1C2F` | `F5 0C 31 62 70 70 20 74 6F 20 38 62 70 70`                                                                      | DATA item       | `"1bpp to 8bpp"`                        |
| `$143C`     | `$1C3D` | `F5 23 45 58 50 41 4E 44 3A 20 61 20 31 62 70 70 20 66 72 61 6D 65 20 66 72 6F 6D 20 74 68 65 20 2F 2F 65 27 73` | DATA item       | `"EXPAND: a 1bpp frame from the //e's"` |
| `$1461`     | `$1C62` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$1462`     | `$1C63` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2055

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$1463`     | `$1C64` | `C6 1C`                                                                                                                | Next line       | `$1CC6`                                   |
| `$1465`     | `$1C66` | `07 08`                                                                                                                | Line number     | 2055                                      |
| `$1467`     | `$1C68` | `83 C5 1C`                                                                                                             | DATA            | Ends at `$1CC5`                           |
| `$146A`     | `$1C6B` | `F5 25 6D 65 6D 6F 72 79 20 74 6F 20 38 62 70 70 20 69 6E 20 56 52 41 4D 2C 20 61 20 74 65 78 74 20 69 6E 20 74 68 65` | DATA item       | `"memory to 8bpp in VRAM, a text in the"` |
| `$1491`     | `$1C92` | `F5 1E 63 61 72 64 27 73 20 52 4F 4D 20 66 6F 6E 74 2C 20 69 6E 20 33 32 30 78 32 30 30 78 38 2E`                      | DATA item       | `"card's ROM font, in 320x200x8."`        |
| `$14B1`     | `$1CB2` | `F5 10 41 20 6B 65 79 20 63 6F 6D 65 73 20 62 61 63 6B`                                                                | DATA item       | `"A key comes back"`                      |
| `$14C3`     | `$1CC4` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$14C4`     | `$1CC5` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2080

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$14C5`     | `$1CC6` | `09 1D`                                                                                                          | Next line       | `$1D09`                                 |
| `$14C7`     | `$1CC8` | `20 08`                                                                                                          | Line number     | 2080                                    |
| `$14C9`     | `$1CCA` | `83 08 1D`                                                                                                       | DATA            | Ends at `$1D08`                         |
| `$14CC`     | `$1CCD` | `F5 05 46 4F 4E 54 53`                                                                                           | DATA item       | `"FONTS"`                               |
| `$14D3`     | `$1CD4` | `EB 00`                                                                                                          | DATA item       | 0                                       |
| `$14D5`     | `$1CD6` | `F5 0A 46 6F 75 72 20 66 6F 6E 74 73`                                                                            | DATA item       | `"Four fonts"`                          |
| `$14E1`     | `$1CE2` | `F5 23 46 6F 75 72 20 66 6F 6E 74 73 20 73 77 69 74 63 68 65 64 20 62 79 20 61 20 6B 65 79 3A 20 30 20 74 68 65` | DATA item       | `"Four fonts switched by a key: 0 the"` |
| `$1506`     | `$1D07` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$1507`     | `$1D08` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2085

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$1508`     | `$1D09` | `6C 1D`                                                                                                          | Next line       | `$1D6C`                                 |
| `$150A`     | `$1D0B` | `25 08`                                                                                                          | Line number     | 2085                                    |
| `$150C`     | `$1D0D` | `83 6B 1D`                                                                                                       | DATA            | Ends at `$1D6B`                         |
| `$150F`     | `$1D10` | `F5 23 52 4F 4D 27 73 2C 20 31 2D 33 20 42 6F 73 73 2C 20 50 69 78 65 6C 6F 6E 2C 20 74 68 65 20 64 65 62 75 67` | DATA item       | `"ROM's, 1-3 Boss, Pixelon, the debug"` |
| `$1534`     | `$1D35` | `F5 20 62 61 72 27 73 2E 20 45 73 63 20 71 75 69 74 73 20 28 74 68 65 20 66 6F 6E 74 20 6B 65 70 74 3B`          | DATA item       | `"bar's. Esc quits (the font kept;"`    |
| `$1556`     | `$1D57` | `F5 11 52 65 73 65 74 3A 20 74 68 65 20 52 4F 4D 27 73 29`                                                       | DATA item       | `"Reset: the ROM's)"`                   |
| `$1569`     | `$1D6A` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$156A`     | `$1D6B` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2090

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$156B`     | `$1D6C` | `BB 1D`                                                                                                                | Next line       | `$1DBB`                                   |
| `$156D`     | `$1D6E` | `2A 08`                                                                                                                | Line number     | 2090                                      |
| `$156F`     | `$1D70` | `83 BA 1D`                                                                                                             | DATA            | Ends at `$1DBA`                           |
| `$1572`     | `$1D73` | `F5 0B 53 43 52 4F 4C 4C 2E 54 45 58 54`                                                                               | DATA item       | `"SCROLL.TEXT"`                           |
| `$157F`     | `$1D80` | `EB 00`                                                                                                                | DATA item       | 0                                         |
| `$1581`     | `$1D82` | `F5 0E 53 63 72 6F 6C 6C 69 6E 67 20 74 65 78 74`                                                                      | DATA item       | `"Scrolling text"`                        |
| `$1591`     | `$1D92` | `F5 25 54 68 65 20 74 65 78 74 20 73 63 72 65 65 6E 20 73 63 72 6F 6C 6C 65 64 20 62 79 20 74 68 65 20 63 61 72 64 2C` | DATA item       | `"The text screen scrolled by the card,"` |
| `$15B8`     | `$1DB9` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$15B9`     | `$1DBA` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2095

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$15BA`     | `$1DBB` | `10 1E`                                                                                                          | Next line       | `$1E10`                                 |
| `$15BC`     | `$1DBD` | `2F 08`                                                                                                          | Line number     | 2095                                    |
| `$15BE`     | `$1DBF` | `83 0F 1E`                                                                                                       | DATA            | Ends at `$1E0F`                         |
| `$15C1`     | `$1DC2` | `F5 23 61 20 64 6F 74 20 61 74 20 61 20 74 69 6D 65 2C 20 61 6E 79 20 77 61 79 2C 20 77 72 61 70 70 69 6E 67 2E` | DATA item       | `"a dot at a time, any way, wrapping."` |
| `$15E6`     | `$1DE7` | `F5 00`                                                                                                          | DATA item       | `""`                                    |
| `$15E8`     | `$1DE9` | `F5 23 41 72 72 6F 77 73 20 70 75 73 68 20 20 53 70 61 63 65 20 73 74 6F 70 73 20 20 45 73 63 20 71 75 69 74 73` | DATA item       | `"Arrows push  Space stops  Esc quits"` |
| `$160D`     | `$1E0E` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$160E`     | `$1E0F` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2100

| File offset | Address | Bytes                                                                                                         | Field           | Value                                  |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------- | --------------- | -------------------------------------- |
| `$160F`     | `$1E10` | `5A 1E`                                                                                                       | Next line       | `$1E5A`                                |
| `$1611`     | `$1E12` | `34 08`                                                                                                       | Line number     | 2100                                   |
| `$1613`     | `$1E14` | `83 59 1E`                                                                                                    | DATA            | Ends at `$1E59`                        |
| `$1616`     | `$1E17` | `F5 0A 53 43 52 4F 4C 4C 2E 4C 4F 47`                                                                         | DATA item       | `"SCROLL.LOG"`                         |
| `$1622`     | `$1E23` | `EB 00`                                                                                                       | DATA item       | 0                                      |
| `$1624`     | `$1E25` | `F5 0D 53 63 72 6F 6C 6C 69 6E 67 20 6C 6F 67`                                                                | DATA item       | `"Scrolling log"`                      |
| `$1633`     | `$1E34` | `F5 22 41 20 6C 6F 67 20 77 69 6E 64 6F 77 20 73 63 72 6F 6C 6C 69 6E 67 20 75 70 20 61 73 20 6C 69 6E 65 73` | DATA item       | `"A log window scrolling up as lines"` |
| `$1657`     | `$1E58` | `00`                                                                                                          | DATA terminator | `$00`                                  |
| `$1658`     | `$1E59` | `00`                                                                                                          | Line terminator | `$00`                                  |

### Line 2105

| File offset | Address | Bytes                                                                                                                        | Field           | Value                                       |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------- |
| `$1659`     | `$1E5A` | `AF 1E`                                                                                                                      | Next line       | `$1EAF`                                     |
| `$165B`     | `$1E5C` | `39 08`                                                                                                                      | Line number     | 2105                                        |
| `$165D`     | `$1E5E` | `83 AE 1E`                                                                                                                   | DATA            | Ends at `$1EAE`                             |
| `$1660`     | `$1E61` | `F5 27 61 72 72 69 76 65 3A 20 61 20 72 69 6E 67 20 6F 66 20 56 52 41 4D 2C 20 6E 6F 74 68 69 6E 67 20 63 6F 70 69 65 64 2E` | DATA item       | `"arrive: a ring of VRAM, nothing copied."` |
| `$1689`     | `$1E8A` | `F5 00`                                                                                                                      | DATA item       | `""`                                        |
| `$168B`     | `$1E8C` | `F5 1F 53 70 61 63 65 3A 20 61 20 62 75 72 73 74 20 6F 66 20 32 30 20 20 45 73 63 20 71 75 69 74 73`                         | DATA item       | `"Space: a burst of 20  Esc quits"`         |
| `$16AC`     | `$1EAD` | `00`                                                                                                                         | DATA terminator | `$00`                                       |
| `$16AD`     | `$1EAE` | `00`                                                                                                                         | Line terminator | `$00`                                       |

### Line 2110

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$16AE`     | `$1EAF` | `07 1F`                                                                                                                | Next line       | `$1F07`                                   |
| `$16B0`     | `$1EB1` | `3E 08`                                                                                                                | Line number     | 2110                                      |
| `$16B2`     | `$1EB3` | `83 06 1F`                                                                                                             | DATA            | Ends at `$1F06`                           |
| `$16B5`     | `$1EB6` | `F5 0F 53 43 52 4F 4C 4C 2E 4C 4F 47 2E 54 45 58 54`                                                                   | DATA item       | `"SCROLL.LOG.TEXT"`                       |
| `$16C6`     | `$1EC7` | `EB 00`                                                                                                                | DATA item       | 0                                         |
| `$16C8`     | `$1EC9` | `F5 13 53 63 72 6F 6C 6C 69 6E 67 20 6C 6F 67 2C 20 74 65 78 74`                                                       | DATA item       | `"Scrolling log, text"`                   |
| `$16DD`     | `$1EDE` | `F5 25 54 68 65 20 6C 6F 67 20 69 6E 20 74 68 65 20 2F 2F 65 27 73 20 74 65 78 74 2C 20 61 20 64 6F 74 20 61 74 20 61` | DATA item       | `"The log in the //e's text, a dot at a"` |
| `$1704`     | `$1F05` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$1705`     | `$1F06` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2115

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$1706`     | `$1F07` | `7B 1F`                                                                                                                | Next line       | `$1F7B`                                   |
| `$1708`     | `$1F09` | `43 08`                                                                                                                | Line number     | 2115                                      |
| `$170A`     | `$1F0B` | `83 7A 1F`                                                                                                             | DATA            | Ends at `$1F7A`                           |
| `$170D`     | `$1F0E` | `F5 25 74 69 6D 65 3A 20 74 68 65 20 72 6F 77 20 68 61 6C 66 20 69 6E 2C 20 68 61 6C 66 20 6F 75 74 20 64 72 61 77 6E` | DATA item       | `"time: the row half in, half out drawn"` |
| `$1734`     | `$1F35` | `F5 21 69 6E 20 73 6F 66 74 20 63 68 61 72 61 63 74 65 72 73 20 6F 66 20 61 20 52 41 4D 20 66 6F 6E 74 2E`             | DATA item       | `"in soft characters of a RAM font."`     |
| `$1757`     | `$1F58` | `F5 1F 53 70 61 63 65 3A 20 61 20 62 75 72 73 74 20 6F 66 20 32 30 20 20 45 73 63 20 71 75 69 74 73`                   | DATA item       | `"Space: a burst of 20  Esc quits"`       |
| `$1778`     | `$1F79` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$1779`     | `$1F7A` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2120

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$177A`     | `$1F7B` | `CE 1F`                                                                                                                | Next line       | `$1FCE`                                   |
| `$177C`     | `$1F7D` | `48 08`                                                                                                                | Line number     | 2120                                      |
| `$177E`     | `$1F7F` | `83 CD 1F`                                                                                                             | DATA            | Ends at `$1FCD`                           |
| `$1781`     | `$1F82` | `F5 0A 43 4F 4C 4F 55 52 53 2E 34 30`                                                                                  | DATA item       | `"COLOURS.40"`                            |
| `$178D`     | `$1F8E` | `EB 01`                                                                                                                | DATA item       | 1                                         |
| `$178F`     | `$1F90` | `F5 13 43 6F 6C 6F 75 72 73 2C 20 34 30 20 63 6F 6C 75 6D 6E 73`                                                       | DATA item       | `"Colours, 40 columns"`                   |
| `$17A4`     | `$1FA5` | `F5 25 54 68 65 20 63 61 72 64 27 73 20 63 6F 6E 73 6F 6C 65 3A 20 74 68 65 20 2F 2F 65 27 73 20 74 65 78 74 20 69 6E` | DATA item       | `"The card's console: the //e's text in"` |
| `$17CB`     | `$1FCC` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$17CC`     | `$1FCD` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2125

| File offset | Address | Bytes                                                                                                               | Field           | Value                                    |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------- | --------------- | ---------------------------------------- |
| `$17CD`     | `$1FCE` | `32 20`                                                                                                             | Next line       | `$2032`                                  |
| `$17CF`     | `$1FD0` | `4D 08`                                                                                                             | Line number     | 2125                                     |
| `$17D1`     | `$1FD2` | `83 31 20`                                                                                                          | DATA            | Ends at `$2031`                          |
| `$17D4`     | `$1FD5` | `F5 24 31 36 20 63 6F 6C 6F 75 72 73 2C 20 61 20 70 65 6E 20 61 6E 64 20 61 20 62 61 63 6B 67 72 6F 75 6E 64 20 61` | DATA item       | `"16 colours, a pen and a background a"` |
| `$17FA`     | `$1FFB` | `F5 1C 63 65 6C 6C 2E 20 49 74 20 65 6E 64 73 20 61 74 20 74 68 65 20 70 72 6F 6D 70 74 3A`                         | DATA item       | `"cell. It ends at the prompt:"`         |
| `$1818`     | `$2019` | `F5 15 52 55 4E 20 44 45 4D 4F 20 74 6F 20 63 6F 6D 65 20 62 61 63 6B`                                              | DATA item       | `"RUN DEMO to come back"`                |
| `$182F`     | `$2030` | `00`                                                                                                                | DATA terminator | `$00`                                    |
| `$1830`     | `$2031` | `00`                                                                                                                | Line terminator | `$00`                                    |

### Line 2130

| File offset | Address | Bytes                                                                                                                  | Field           | Value                                     |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ----------------------------------------- |
| `$1831`     | `$2032` | `85 20`                                                                                                                | Next line       | `$2085`                                   |
| `$1833`     | `$2034` | `52 08`                                                                                                                | Line number     | 2130                                      |
| `$1835`     | `$2036` | `83 84 20`                                                                                                             | DATA            | Ends at `$2084`                           |
| `$1838`     | `$2039` | `F5 0A 43 4F 4C 4F 55 52 53 2E 38 30`                                                                                  | DATA item       | `"COLOURS.80"`                            |
| `$1844`     | `$2045` | `EB 01`                                                                                                                | DATA item       | 1                                         |
| `$1846`     | `$2047` | `F5 13 43 6F 6C 6F 75 72 73 2C 20 38 30 20 63 6F 6C 75 6D 6E 73`                                                       | DATA item       | `"Colours, 80 columns"`                   |
| `$185B`     | `$205C` | `F5 25 54 68 65 20 63 61 72 64 27 73 20 63 6F 6E 73 6F 6C 65 20 69 6E 20 38 30 20 63 6F 6C 75 6D 6E 73 3A 20 61 6C 6C` | DATA item       | `"The card's console in 80 columns: all"` |
| `$1882`     | `$2083` | `00`                                                                                                                   | DATA terminator | `$00`                                     |
| `$1883`     | `$2084` | `00`                                                                                                                   | Line terminator | `$00`                                     |

### Line 2135

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$1884`     | `$2085` | `DA 20`                                                                                                                   | Next line       | `$20DA`                                    |
| `$1886`     | `$2087` | `57 08`                                                                                                                   | Line number     | 2135                                       |
| `$1888`     | `$2089` | `83 D9 20`                                                                                                                | DATA            | Ends at `$20D9`                            |
| `$188B`     | `$208C` | `F5 26 74 68 65 20 70 65 6E 20 2F 20 62 61 63 6B 67 72 6F 75 6E 64 20 70 61 69 72 73 2E 20 49 74 20 65 6E 64 73 20 61 74` | DATA item       | `"the pen / background pairs. It ends at"` |
| `$18B3`     | `$20B4` | `F5 0B 74 68 65 20 70 72 6F 6D 70 74 3A`                                                                                  | DATA item       | `"the prompt:"`                            |
| `$18C0`     | `$20C1` | `F5 15 52 55 4E 20 44 45 4D 4F 20 74 6F 20 63 6F 6D 65 20 62 61 63 6B`                                                    | DATA item       | `"RUN DEMO to come back"`                  |
| `$18D7`     | `$20D8` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$18D8`     | `$20D9` | `00`                                                                                                                      | Line terminator | `$00`                                      |

### Line 2140

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$18D9`     | `$20DA` | `24 21`                                                                                                          | Next line       | `$2124`                                 |
| `$18DB`     | `$20DC` | `5C 08`                                                                                                          | Line number     | 2140                                    |
| `$18DD`     | `$20DE` | `83 23 21`                                                                                                       | DATA            | Ends at `$2123`                         |
| `$18E0`     | `$20E1` | `F5 09 49 4D 55 2E 54 49 4D 45 52`                                                                               | DATA item       | `"IMU.TIMER"`                           |
| `$18EB`     | `$20EC` | `EB 00`                                                                                                          | DATA item       | 0                                       |
| `$18ED`     | `$20EE` | `F5 0D 56 65 63 74 6F 72 65 64 20 49 52 51 73`                                                                   | DATA item       | `"Vectored IRQs"`                       |
| `$18FC`     | `$20FD` | `F5 23 54 68 65 20 49 4D 55 27 73 20 74 69 6D 65 72 20 74 69 63 6B 73 20 65 76 65 72 79 20 73 65 63 6F 6E 64 3B` | DATA item       | `"The IMU's timer ticks every second;"` |
| `$1921`     | `$2122` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$1922`     | `$2123` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2145

| File offset | Address | Bytes                                                                                                         | Field           | Value                                  |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------- | --------------- | -------------------------------------- |
| `$1923`     | `$2124` | `82 21`                                                                                                       | Next line       | `$2182`                                |
| `$1925`     | `$2126` | `61 08`                                                                                                       | Line number     | 2145                                   |
| `$1927`     | `$2128` | `83 81 21`                                                                                                    | DATA            | Ends at `$2181`                        |
| `$192A`     | `$212B` | `F5 22 69 74 73 20 68 61 6E 64 6C 65 72 20 63 6F 75 6E 74 73 20 74 68 65 6D 20 61 74 20 74 68 65 20 74 6F 70` | DATA item       | `"its handler counts them at the top"` |
| `$194E`     | `$214F` | `F5 1F 72 69 67 68 74 20 6F 66 20 74 68 65 20 73 63 72 65 65 6E 2C 20 6F 6E 20 61 6E 64 20 6F 6E 2E`          | DATA item       | `"right of the screen, on and on."`    |
| `$196F`     | `$2170` | `F5 0E 52 65 73 65 74 20 73 74 6F 70 73 20 69 74`                                                             | DATA item       | `"Reset stops it"`                     |
| `$197F`     | `$2180` | `00`                                                                                                          | DATA terminator | `$00`                                  |
| `$1980`     | `$2181` | `00`                                                                                                          | Line terminator | `$00`                                  |

### Line 2150

| File offset | Address | Bytes                                                                                                            | Field           | Value                                   |
| ----------- | ------- | ---------------------------------------------------------------------------------------------------------------- | --------------- | --------------------------------------- |
| `$1981`     | `$2182` | `C8 21`                                                                                                          | Next line       | `$21C8`                                 |
| `$1983`     | `$2184` | `66 08`                                                                                                          | Line number     | 2150                                    |
| `$1985`     | `$2186` | `83 C7 21`                                                                                                       | DATA            | Ends at `$21C7`                         |
| `$1988`     | `$2189` | `F5 08 50 4C 41 59 2E 4D 4F 44`                                                                                  | DATA item       | `"PLAY.MOD"`                            |
| `$1992`     | `$2193` | `EB 02`                                                                                                          | DATA item       | 2                                       |
| `$1994`     | `$2195` | `F5 0A 4D 4F 44 20 70 6C 61 79 65 72`                                                                            | DATA item       | `"MOD player"`                          |
| `$19A0`     | `$21A1` | `F5 23 54 68 65 20 73 6F 75 6E 64 20 63 61 72 64 27 73 20 4D 4F 44 20 70 6C 61 79 65 72 20 61 6E 64 20 69 74 73` | DATA item       | `"The sound card's MOD player and its"` |
| `$19C5`     | `$21C6` | `00`                                                                                                             | DATA terminator | `$00`                                   |
| `$19C6`     | `$21C7` | `00`                                                                                                             | Line terminator | `$00`                                   |

### Line 2155

| File offset | Address | Bytes                                                                                                                     | Field           | Value                                      |
| ----------- | ------- | ------------------------------------------------------------------------------------------------------------------------- | --------------- | ------------------------------------------ |
| `$19C7`     | `$21C8` | `00 00`                                                                                                                   | Next line       | `$0000` (last line)                        |
| `$19C9`     | `$21CA` | `6B 08`                                                                                                                   | Line number     | 2155                                       |
| `$19CB`     | `$21CC` | `83 31 22`                                                                                                                | DATA            | Ends at `$2231`                            |
| `$19CE`     | `$21CF` | `F5 26 74 72 61 63 6B 65 72 20 76 69 65 77 3A 20 6F 70 65 6E 20 61 20 73 6F 6E 67 20 6F 66 20 74 68 65 20 53 4F 4E 47 53` | DATA item       | `"tracker view: open a song of the SONGS"` |
| `$19F6`     | `$21F7` | `F5 20 66 6F 6C 64 65 72 2E 20 49 74 20 65 6E 64 73 20 69 6E 20 69 74 73 20 6F 77 6E 20 6D 65 6E 75 3A`                   | DATA item       | `"folder. It ends in its own menu:"`       |
| `$1A18`     | `$2219` | `F5 15 52 55 4E 20 44 45 4D 4F 20 74 6F 20 63 6F 6D 65 20 62 61 63 6B`                                                    | DATA item       | `"RUN DEMO to come back"`                  |
| `$1A2F`     | `$2230` | `00`                                                                                                                      | DATA terminator | `$00`                                      |
| `$1A30`     | `$2231` | `00`                                                                                                                      | Line terminator | `$00`                                      |
