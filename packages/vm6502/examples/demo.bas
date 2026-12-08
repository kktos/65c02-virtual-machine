10 REM DEMO: A MENU OF THE EXAMPLES BSAVED IN THE DISK'S EXAMPLES FOLDER (EXAMPLES/*.ASM, *.BAS), UNDER BASIC.SYSTEM
20 REM DROP THIS FILE ON THE EMULATOR AT THE BASIC PROMPT (TYPED AFTER NEW, THEN RUN); SAVE DEMO IN THE EXAMPLES FOLDER
30 REM A BINARY RUN, THE MENU IS RUN AGAIN (A DEMO MAY HAVE USED APPLESOFT'S ZERO PAGE): ITS CHOICE KEPT AT $3CF (975)
40 D$ = CHR$(4): N = 17: DIM F$(N),K(N),T$(N),L$(N,4)
50 FOR I = 1 TO N: READ F$(I),K(I),T$(I): FOR J = 1 TO 4: READ L$(I,J): NEXT J,I
60 IF PEEK(49183) > 127 THEN PRINT CHR$(21): REM 80 COLUMNS: CTRL-U, BACK TO 40
70 REM THE PREFIX: THE EXAMPLES FOLDER (FROM THE VOLUME'S ROOT, EXAMPLES); V$ THE VOLUME, FOR PLAY.MOD
80 PRINT D$"PREFIX": INPUT P$: IF RIGHT$(P$,9) <> "EXAMPLES/" THEN PRINT D$"PREFIX EXAMPLES": PRINT D$"PREFIX": INPUT P$
90 V$ = "/": FOR I = 2 TO LEN(P$): IF MID$(P$,I,1) = "/" AND V$ = "/" THEN V$ = LEFT$(P$,I)
95 NEXT
100 GOSUB 1000: GOSUB 1100: S = PEEK(975): IF S < 1 OR S > N THEN S = 1
110 REM THE MENU
120 ONERR GOTO 900
130 TEXT: PRINT FG$(15)BG$(0)CU$;: HOME: IF CO = 0 THEN INVERSE
135 PRINT FG$(15)BG$(2)" VM6502 //e: the examples"SPC(15);: NORMAL: PRINT BG$(0);
140 FOR I = 1 TO N: GOSUB 300: NEXT
160 IF SL = 0 THEN VTAB 23: HTAB 1: PRINT "No video card: only IMU.TIMER, PLAY.MOD";
170 VTAB 24: HTAB 1: PRINT FG$(13)BG$(2)" Arrows: choose  Return: run  Esc: quit";: IF CO THEN POKE 2039,160
175 PRINT FG$(15)BG$(0);: REM THE BAR'S LAST CELL POKED, IN THE PEN'S COLOURS: PRINTED, THE SCREEN WOULD SCROLL
180 GOSUB 400
200 REM THE KEYS: UP / LEFT THE PREVIOUS, DOWN / RIGHT THE NEXT
210 GET K$: K = ASC(K$): O = S
220 IF K = 11 OR K = 8 THEN S = S - 1: IF S < 1 THEN S = N
230 IF K = 10 OR K = 21 THEN S = S + 1: IF S > N THEN S = 1
240 IF K = 13 THEN 500
250 IF K = 27 THEN POKE 975,S: PRINT FG$(15)BG$(0)CR$;: HOME: END
260 IF S <> O THEN I = O: GOSUB 300: I = S: GOSUB 300: GOSUB 400
270 GOTO 210
300 REM DEMO I'S LINE: ITS NAME IN YELLOW, ITS TITLE IN GREY; CHOSEN, WHITE ON BLUE (INVERSE WITHOUT THE COLOURS)
310 VTAB I + 1: HTAB 1: IF I = S THEN PRINT FG$(15)BG$(6);: IF CO = 0 THEN INVERSE
315 IF I <> S THEN PRINT FG$(13)BG$(0);
320 PRINT "  "F$(I)SPC(16 - LEN(F$(I)));: IF I <> S THEN PRINT FG$(10);
325 PRINT T$(I)SPC(22 - LEN(T$(I)));: NORMAL: PRINT FG$(15)BG$(0);: RETURN
400 REM THE CHOSEN DEMO'S DESCRIPTION, WHITE ON DARK GREY, ITS KEYS IN YELLOW; THEN GET'S CURSOR ON THE CHOSEN ROW, IN ITS FIRST COLUMN
410 FOR J = 1 TO 4: VTAB 18 + J: HTAB 1: C = 15: IF J = 4 THEN C = 13
420 PRINT FG$(C)BG$(5)" "L$(S,J)SPC(39 - LEN(L$(S,J)));: NEXT: PRINT FG$(15)BG$(0);: VTAB S + 1: HTAB 1: RETURN
500 REM RUN IT. K(S): 0 A BINARY, 1 A BASIC PROGRAM, 2 ONE AT THE VOLUME'S ROOT
510 POKE 975,S: PRINT FG$(15)BG$(0)CR$;: TEXT: IF F$(S) <> "SCROLL.TEXT" THEN HOME: REM SCROLL.TEXT SCROLLS THE SCREEN AS IT IS: THE MENU
520 IF K(S) = 1 THEN PRINT D$"RUN "F$(S)
530 IF K(S) = 2 THEN PRINT D$"PREFIX "V$: PRINT D$"RUN "F$(S)
540 PRINT D$"BRUN "F$(S)
550 IF F$(S) = "EXPAND" THEN GET K$: POKE 49280 + SL * 16,0: REM A KEY: THE CARD'S MODE 0, THE //E'S SCREEN
560 TEXT: PRINT D$"RUN DEMO"
900 REM AN ERROR: ITS CODE, THEN THE MENU
910 E = PEEK(222): POKE 216,0: PRINT D$"PREFIX "P$: PRINT FG$(15)BG$(0)CR$;: TEXT: HOME: PRINT "Error "E" running "F$(S)
920 IF E = 6 THEN PRINT "File not found"
930 PRINT "A key: the menu";: GET K$: GOTO 120
1000 REM FIND THE VIDEO CARD: "VC" AT $CNF0, ITS VERSION VC AT $CNF2, SLOTCXROM ON FIRST; SL 0 WITHOUT ONE
1010 POKE 49158,0: SL = 0: FOR I = 1 TO 7: B = 49152 + I * 256: IF PEEK(B + 240) = 86 AND PEEK(B + 241) = 67 THEN SL = I: VC = PEEK(B + 242)
1020 NEXT: RETURN
1100 REM THE COLOURS: THE CARD'S CONSOLE (VERSION 4 ON), PR#SL; FG$(C) / BG$(C) CTRL-F / CTRL-B + ENTRY C, EMPTY WITHOUT IT (CO 0)
1105 REM CU$ THE CURSOR A STEADY > IN THE CELL'S PLACE (CTRL-C, FLAGS 2), CR$ THE //E'S BACK (FLAGS 0, THE CHECKERBOARD $FF)
1110 DIM FG$(15),BG$(15): CO = SL > 0 AND VC > 3: IF CO = 0 THEN RETURN
1120 PRINT D$"PR#"SL: H$ = "0123456789ABCDEF": FOR I = 0 TO 15: FG$(I) = CHR$(6) + MID$(H$,I + 1,1): BG$(I) = CHR$(2) + MID$(H$,I + 1,1): NEXT
1130 CU$ = CHR$(3) + "2>": CR$ = CHR$(3) + "0" + CHR$(127): RETURN
2000 REM EACH DEMO: ITS FILE, ITS KIND (SEE 500), ITS TITLE, 4 LINES OF DESCRIPTION (38 COLUMNS)
2005 DATA "INTRO",1,"Demoscene intro","A logo, rainbows and letters coloured"
2007 DATA "by palette cycling, a sine scroller of","sprites, stars, a MOD and its bars.","Esc quits"
2008 DATA "CYCLING",0,"Palette cycling","A waterfall, a lake, lava and stars:"
2009 DATA "only the palette moves, 4 ranges cycled","by the card; the 6502 waits for a key.","A key quits"
2010 DATA "INVADERS",0,"Space invaders","A formation of 24 aliens marching down,"
2015 DATA "all hardware sprites; the hits are the","card's collision masks.","<- -> move  Space fires  Esc quits"
2020 DATA "PLATFORMER",0,"Platformer","A level 8 screens wide scrolled by the"
2025 DATA "card (DISPLAY): a hero, blobs to stomp,","? blocks to bump.","<- -> run  Space jumps  Esc quits"
2030 DATA "WALK",0,"Walking sprite","A character walking: a sprite animated,"
2035 DATA "flipped, drawn behind a tree and a","rock of the bitmap.","Hold <- or -> to walk  Esc quits"
2040 DATA "COLLISIONS",0,"Sprite collisions","8 balls bouncing across blocks: the"
2045 DATA "panel lights the collision bits, white","a ball hit, red the bitmap.","A key stops it"
2050 DATA "EXPAND",0,"1bpp to 8bpp","EXPAND: a 1bpp frame from the //e's"
2055 DATA "memory to 8bpp in VRAM, a text in the","card's ROM font, in 320x200x8.","A key comes back"
2060 DATA "FONT",0,"A RAM font","The //e's text in a font of its own:"
2065 DATA "Return of the Boss, by GameDevDan.","A key: ROM / RAM font  Esc quits","(the font kept; Reset: the ROM's)"
2070 DATA "FONT.PIXELON",0,"Another RAM font","The //e's text in a font of its own:"
2075 DATA "Pixelon, by StudioAktype.","A key: ROM / RAM font  Esc quits","(the font kept; Reset: the ROM's)"
2080 DATA "FONTS",0,"Four fonts","Four fonts switched by a key: 0 the"
2085 DATA "ROM's, 1-3 Boss, Pixelon, the debug","bar's. Esc quits (the font kept;","Reset: the ROM's)"
2090 DATA "SCROLL.TEXT",0,"Scrolling text","The text screen scrolled by the card,"
2095 DATA "a dot at a time, any way, wrapping.","","Arrows push  Space stops  Esc quits"
2100 DATA "SCROLL.LOG",0,"Scrolling log","A log window scrolling up as lines"
2105 DATA "arrive: a ring of VRAM, nothing copied.","","Space: a burst of 20  Esc quits"
2110 DATA "SCROLL.LOG.TEXT",0,"Scrolling log, text","The log in the //e's text, a dot at a"
2115 DATA "time: the row half in, half out drawn","in soft characters of a RAM font.","Space: a burst of 20  Esc quits"
2120 DATA "COLOURS.40",1,"Colours, 40 columns","The card's console: the //e's text in"
2125 DATA "16 colours, a pen and a background a","cell. It ends at the prompt:","RUN DEMO to come back"
2130 DATA "COLOURS.80",1,"Colours, 80 columns","The card's console in 80 columns: all"
2135 DATA "the pen / background pairs. It ends at","the prompt:","RUN DEMO to come back"
2140 DATA "IMU.TIMER",0,"Vectored IRQs","The IMU's timer ticks every second;"
2145 DATA "its handler counts them at the top","right of the screen, on and on.","Reset stops it"
2150 DATA "PLAY.MOD",2,"MOD player","The sound card's MOD player and its"
2155 DATA "tracker view: open a song of the SONGS","folder. It ends in its own menu:","RUN EXAMPLES/DEMO to come back"
