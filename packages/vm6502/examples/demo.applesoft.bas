5 DEFINT C,E,I-K,N,S,V: REM B HOLDS ADDRESSES ABOVE 32767
10 REM DEMO: AN APPLESOFT2 MENU OF THE EXAMPLES BSAVED IN THE DISK'S EXAMPLES FOLDER (EXAMPLES/*.ASM, *.BAS)
20 REM BUILD WITH BAS2TOK --FAST AND COPY DEMO.FAST TO THE VOLUME'S ROOT. AT THE ASOFT2 SHELL TYPE BASIC, THEN RUN "DEMO.FAST".
30 REM A BINARY RUN, THE MENU IS RUN AGAIN (A DEMO MAY HAVE USED APPLESOFT'S ZERO PAGE): ITS CHOICE KEPT AT $3CF (975)
32 REM LOMEM: $2C00, ABOVE MENU.FX ($2400-$2BFF, EXAMPLES/DEMO-MENU.ASM: THE & COMMANDS DRAWING THE MENU); THIS PROGRAM MUST END BELOW $2400
34 LOMEM: 11264
35 REM MENU.FX READS THE % SUFFIX ON ITS INTEGER ARGUMENTS; TB%, KB% ARE THE BARS' COLOURS (FG + 16 * BG)
40 K$ = "": K = 0: O% = 0: S% = 0: I = 0: TB% = 47: KB% = 45
45 D$ = CHR$(4): N = 18: DIM F$(N),K(N),T$(N),L$(N,4)
50 FOR I = 1 TO N: READ F$(I),K(I),T$(I): FOR J = 1 TO 4: READ L$(I,J): NEXT J,I
60 IF PEEK($C01F) > 127 THEN PRINT CHR$(21): REM 80 COLUMNS: CTRL-U, BACK TO 40
70 REM THE PREFIX: THE EXAMPLES FOLDER (FROM THE VOLUME'S ROOT, EXAMPLES); V$ THE VOLUME, FOR PLAY.MOD
80 PRINT D$"PREFIX": INPUT P$: IF RIGHT$(P$,9) <> "EXAMPLES/" THEN PRINT D$"PREFIX EXAMPLES": PRINT D$"PREFIX": INPUT P$
90 V$ = "/": FOR I = 2 TO LEN(P$): IF MID$(P$,I,1) = "/" AND V$ = "/" THEN V$ = LEFT$(P$,I)
95 NEXT
100 GOSUB 1000: GOSUB 1100: S% = PEEK($3CF): IF S% < 1 OR S% > N THEN S% = 1
110 REM THE MENU
120 ONERR GOTO 900
130 TEXT: & 0,0,15,0,"": HOME
135 & 0,0,TB%,40," VM6502 //e: the examples"
160 IF SL = 0 THEN VTAB 23: HTAB 1: PRINT "No video card: only IMU.TIMER, PLAY.MOD";
170 & 23,0,KB%,40," Arrows: choose  Return: run  Esc: quit"
180 &M S%,0: REM THE WINDOW OF 17 ROWS ON THE ENTRIES, S'S DESCRIPTION, THE CURSOR ON S (MENU.FX READS F$, T$, L$; IT SCROLLS BY ITSELF WITH MORE THAN 17)
200 REM THE KEYS: UP / LEFT THE PREVIOUS, DOWN / RIGHT THE NEXT
210 GET K$: K = ASC(K$): O% = S%
220 IF K = 11 OR K = 8 THEN S% = S% - 1: IF S% < 1 THEN S% = N
230 IF K = 10 OR K = 21 THEN S% = S% + 1: IF S% > N THEN S% = 1
240 IF K = 13 THEN 500
250 IF K = 27 THEN 280
260 IF S% <> O% THEN &M S%,O%
270 GOTO 210
280 POKE $3CF,S%: POKE $C00E,0: PRINT CR$;: HOME: END
500 REM RUN IT. K(S): 0 A BINARY, 1 A BASIC PROGRAM (THE PREFIX THE ROOT: RUN DEMO AT ITS PROMPT), 2 ONE AT THE VOLUME'S ROOT
510 POKE $3CF,S%: POKE $C00E,0: PRINT CR$;: TEXT: IF F$(S%) <> "SCROLL.TEXT" THEN HOME: REM SCROLL.TEXT SCROLLS THE SCREEN AS IT IS: THE MENU
515 IF F$(S%) = "INTRO" AND PEEK($C016) > 127 THEN PRINT D$"RUN INTRO.FAST": GOTO 560
520 IF K(S%) = 1 THEN PRINT D$"PREFIX "V$: PRINT D$"RUN EXAMPLES/"F$(S%)
525 IF F$(S%) = "PLAY.MOD" AND PEEK($C016) > 127 THEN PRINT D$"PREFIX "V$: PRINT D$"RUN PLAY.MOD.FAST": GOTO 560
530 IF K(S%) = 2 THEN PRINT D$"PREFIX "V$: PRINT D$"RUN "F$(S%)
540 PRINT D$"BRUN "F$(S%)
550 IF F$(S%) = "EXPAND" THEN GET K$: POKE $C080 + SL * $10,0: REM A KEY: THE CARD'S MODE 0, THE //E'S SCREEN
560 TEXT: PRINT D$"RUN "V$"DEMO"
900 REM AN ERROR: ITS CODE, THEN THE MENU
901 E = PEEK($DE): POKE $D8,0
905 IF E = 255 THEN GOTO 280
910 POKE $C00E,0: PRINT D$"PREFIX "P$: PRINT CR$;: TEXT: HOME: PRINT "Error "E" running "F$(S%)
920 IF E = 6 THEN PRINT "File not found"
930 PRINT "A key: the menu";: GET K$: GOTO 120
1000 REM FIND THE VIDEO CARD: "VC" AT $CNF0, ITS VERSION VC AT $CNF2, SLOTCXROM ON FIRST; SL 0 WITHOUT ONE
1010 POKE $C006,0: SL = 0: FOR I = 1 TO 7: B = $C000 + I * $100: IF PEEK(B + $F0) = $56 AND PEEK(B + $F1) = $43 THEN SL = I: VC = PEEK(B + $F2)
1020 NEXT: RETURN
1100 REM THE COLOURS: THE CARD'S CONSOLE (VERSION 4 ON, CO 1), PR#SL. THE DRAWING: MENU.FX'S & AND &M, ITS SLOT AT $2400 (9216)
1105 REM THE CURSOR A STEADY MOUSETEXT OPEN APPLE, SET BY MENU.FX'S &M; CR$ THE //E'S BACK (CTRL-C, FLAGS 0, THE CHECKERBOARD $FF)
1110 CO = SL > 0 AND VC > 3: CR$ = ""
1115 PRINT D$"BLOAD MENU.FX": POKE $2400,($C0 + SL) * CO: POKE $3F5,$4C: POKE $3F6,$01: POKE $3F7,$24: IF CO = 0 THEN RETURN
1120 PRINT D$"PR#"SL: CR$ = CHR$(3) + "0" + CHR$(127): RETURN
2000 REM EACH DEMO: ITS FILE, ITS KIND (SEE 500), ITS TITLE, 4 LINES OF DESCRIPTION (38 COLUMNS)
2001 DATA "INTRO",1,"Demoscene intro","A logo, rainbows and letters coloured"
2002 DATA "by palette cycling, a sine scroller of","sprites, stars, a MOD and its bars.","Esc quits"
2003 DATA "CYCLING",0,"Palette cycling","A waterfall, a lake, lava and stars:"
2004 DATA "only the palette moves, 4 ranges cycled","by the card; the 6502 waits for a key.","A key quits"
2005 DATA "KEYS",1,"Sampled keyboard","A song's samples played by the keys or"
2006 DATA "the mouse: 8 voices, glowing keys, the","pitch bent by <- ->, panned by the key.","Tab: another sound  Esc quits"
2007 DATA "BREAKOUT",0,"Stereo breakout","Bricks textured by PAT8; the hits are"
2008 DATA "the card's collision masks, each sound","panned to the ball, pitched by the row","<- ->/mouse  Space serves  Esc quits"
2010 DATA "INVADERS",0,"Space invaders","A formation of 24 aliens marching down,"
2015 DATA "all hardware sprites; the hits are the","card's collision masks.","<- -> move  Space fires  Esc quits"
2016 DATA "PAINT",0,"Paint","A paint program with the mouse: PAT8's"
2017 DATA "fill patterns, COPY XOR rubber bands,","FILLed strokes. 1-4 tools  C clears","B paper=pen  Esc quits"
2020 DATA "PLATFORMER",0,"Platformer","A level 8 screens wide scrolled by the"
2025 DATA "card (DISPLAY): a hero, blobs to stomp,","? blocks to bump.","<- -> run  Space jumps  Esc quits"
2030 DATA "WALK",0,"Walking sprite","A character walking: a sprite animated,"
2035 DATA "flipped, drawn behind a tree and a","rock of the bitmap.","Hold <- or -> to walk  Esc quits"
2040 DATA "COLLISIONS",0,"Sprite collisions","8 balls bouncing across blocks: the"
2045 DATA "panel lights the collision bits, white","a ball hit, red the bitmap.","A key stops it"
2050 DATA "EXPAND",0,"1bpp to 8bpp","EXPAND: a 1bpp frame from the //e's"
2055 DATA "memory to 8bpp in VRAM, a text in the","card's ROM font, in 320x200x8.","A key comes back"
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
2155 DATA "tracker view: open a song of the SONGS","folder. It ends in its own menu:","RUN DEMO to come back"
