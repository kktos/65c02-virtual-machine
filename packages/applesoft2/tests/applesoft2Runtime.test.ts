// The Applesoft2 runtime (applesoft2/src/shell/commands/basic/runtime/runtime.asm, tsAsm) run on the headless //e: a program compiled by the host
// compiler, the screen read back. Needs `tsasm` on the PATH to build the runtime (skipped without it).
import { beforeAll, describe, expect, it } from "vitest";
import { REG_PC_OFFSET } from "@/virtualmachine/cpu/shared-memory";
import { compileApplesoft } from "applesoft2/compiler";
import { TOKENS } from "@/lib/disk/applesoft.utils";
import { tokenizeApplesoft } from "applesoft2/tokenizer";
import {
	assembleMenuFx,
	boot,
	memoryHash,
	probe,
	buildRuntime,
	cardOn,
	DRIVER,
	installRuntime,
	romOn,
	STUB_RUN,
	hasTsasm,
	project,
	readFileSync,
	KEYIN_LOOP,
	MENU_FX,
	pc,
	PROGRAM,
	RUNTIME,
	runRom,
	runtimeSymbols,
	runUntil,
	screenOutput,
	SPIN,
	typeKeys,
	type Machine,
	BASIC_HEAP_TOP,
} from "./applesoft2.helpers";

let runtime: Uint8Array;

/** The screen after the program ran on the runtime; `keys`: what INPUT and GET read (\n is Return) */
const run = (source: string, keys?: string, setup?: (m: Machine) => void): string => {
	const m = boot(keys !== undefined);
	runUntil(m, () => pc(m) === KEYIN_LOOP); // the BASIC prompt: the screen and CSW are set up
	if (keys !== undefined) typeKeys(m, keys);
	const std = tokenizeApplesoft(source);
	const fast = compileApplesoft(std.bytes, std.address, PROGRAM);
	installRuntime(m, runtime);
	setup?.(m);
	fast.bytes.forEach((byte, i) => m.bus.write(PROGRAM + i, byte));
	// LDA #<program / LDX #>program / JSR STUB_RUN / JMP *
	// oxfmt-ignore
	const driver = [0xa9, PROGRAM & 0xff, 0xa2, PROGRAM >> 8, 0x20, STUB_RUN & 0xff, STUB_RUN >> 8, 0x4c, SPIN & 0xff, SPIN >> 8];
	driver.forEach((byte, i) => m.bus.write(DRIVER + i, byte));
	m.regs.setUint16(REG_PC_OFFSET, DRIVER, true);
	runUntil(m, () => pc(m) === SPIN, 40_000_000);
	return screenOutput(m).join("\n") + memoryHash(m);
};

/** The same program on the ROM's Applesoft, the oracle: the screens must be the same. */
const same = (source: string, keys?: string) => {
	let ours: string;
	try {
		ours = run(source, keys);
	} catch (e) {
		throw new Error(`${source}: ${(e as Error).message}`);
	}
	expect(ours, source).toBe(runRom(source, keys));
};

describe.skipIf(!hasTsasm)("Applesoft2 runtime", () => {
	beforeAll(() => {
		runtime = buildRuntime();
	});

	it("the keywords LIST prints are the tokenizer's", () => {
		const listed = JSON.parse(
			new TextDecoder().decode(readFileSync(new URL("src/shell/commands/basic/runtime/core/keywords.json", project))),
		);
		expect(listed).toEqual(TOKENS);
	});

	it("PRINTs string literals, a `;` ending the item list holding the carriage return", () => {
		const screen = run('10 PRINT "HELLO"\n20 PRINT "A";"B"\n30 PRINT "C";\n40 PRINT "D"');
		expect(screen).toContain("HELLO\nAB\nCD");
	});

	it("GOTO jumps to its line, END stops", () => {
		const screen = run('10 PRINT "ONE": GOTO 30\n20 PRINT "SKIPPED"\n30 PRINT "THREE": END\n40 PRINT "NEVER"');
		expect(screen).toContain("ONE\nTHREE");
		expect(screen).not.toMatch(/SKIPPED|NEVER/);
	});

	it("GOTO a line that does not exist: ?UNDEF'D STATEMENT when it runs", () => {
		const screen = run('10 PRINT "BEFORE"\n20 GOTO 99');
		expect(screen).toContain("BEFORE\n?UNDEF'D STATEMENT ERROR");
	});

	it("PRINTs integer constants, 8 and 16 bits", () => {
		expect(run("10 PRINT 0\n20 PRINT 7;\n30 PRINT 255\n40 PRINT 256\n50 PRINT 65535")).toContain(
			"0\n7255\n256\n65535",
		);
	});

	it("LET on integer and string variables, with or without the keyword", () => {
		const screen = run(
			'10 A%=1234: LET B%=A%: C$="HI": D$=C$\n20 PRINT A%;" ";B%\n30 PRINT C$;D$;"!"\n40 PRINT E%;"[";F$;"]"',
		);
		expect(screen).toContain("1234 1234\nHIHI!\n0[]");
	});

	it("an integer variable above 32767: ?ILLEGAL QUANTITY; a type that does not fit: ?TYPE MISMATCH", () => {
		expect(run("10 A%=40000")).toContain("?ILLEGAL QUANTITY ERROR");
		expect(run('10 A%="X"')).toContain("?TYPE MISMATCH ERROR");
		expect(run("10 A$=5")).toContain("?TYPE MISMATCH ERROR");
	});

	it("& runs MENU.FX (examples/demo-menu.asm), its arguments read by its own code: numbers, variables, strings, arrays", () => {
		const code = assembleMenuFx();
		const load = (m: Machine) => code.forEach((byte, i) => m.bus.write(MENU_FX + i, byte));
		const vector = `POKE 1013,76: POKE 1014,${(MENU_FX + 1) & 0xff}: POKE 1015,${(MENU_FX + 1) >> 8}`;
		const cell = (row: number, col: number) => {
			const base = row < 8 ? 0x400 + 0x80 * row : row < 16 ? 0x428 + 0x80 * (row - 8) : 0x450 + 0x80 * (row - 16);
			return base + col;
		};
		// & row, col, colour, width, string: a variable for the colour and for the string, a literal; the text page's cells
		const draw = `10 ${vector}\n20 C=15: I%=15: A$="HI": & 0,0,C,6,A$: & 10,2,I%,3,"ABC"\n30 VTAB 23: PRINT PEEK(${cell(0, 0)});" ";PEEK(${cell(0, 1)});" ";PEEK(${cell(0, 2)});" ";PEEK(${cell(10, 2)})`;
		const WHITE = "200 201 160 193"; // H I, a padding space, A: white on black, the high bit set
		expect(run(draw, undefined, load)).toContain(WHITE);
		expect(run(draw.replace("20 C=", "20 LOMEM: 33024: C="), undefined, load)).toContain(WHITE);
		expect(runRom(draw, undefined, undefined, load)).toContain(WHITE); // the same code on the ROM's Applesoft
		// (the & leaves the monitor's line pointer on the row drawn, as with the ROM's: a VTAB before PRINTing)
		// a colour above 255: ?ILLEGAL QUANTITY; a string where a byte is wanted: ?TYPE MISMATCH
		expect(run(`10 ${vector}\n20 & 0,0,300,6,"HI"`, undefined, load)).toContain("?ILLEGAL QUANTITY ERROR");
		expect(run(`10 ${vector}\n20 & 0,0,"A",6,"HI"`, undefined, load)).toContain("?TYPE MISMATCH ERROR");
		expect(run(`10 ${vector}\n20 &M 1,0`, undefined, load)).toContain("?SYNTAX ERROR"); // no F$ array
		// &M sel, old: F$(1) in column 2 of its row (not chosen: 'A' as it is), L$(sel, 2) on row 19 (inverse: 'Y' is 25: needs
		// L$'s first subscript's size, 4, not its second's)
		const menuSource = `10 ${vector}\n20 DIM F$(3),T$(3),L$(3,4): F$(1)="AB": T$(1)="TITLE": L$(2,2)="Y"\n30 &M 2,0\n40 VTAB 23: PRINT PEEK(${cell(1, 2)});" ";PEEK(${cell(19, 1)})`;
		expect(run(menuSource, undefined, load)).toContain("193 25");
		expect(runRom(menuSource, undefined, undefined, load)).toContain("193 25");
	});

	it("a statement not written yet: ?SYNTAX ERROR", () => {
		expect(run("10 SHLOAD")).toContain("?SYNTAX ERROR");
		expect(run("10 NEW")).toContain("?SYNTAX ERROR");
	});

	it("CLEAR: the variables, the arrays and the strings back to nothing", () => {
		const program = '10 A=5: B%=7: C$="HI": DIM D(3): D(1)=9\n20 CLEAR\n30 PRINT A;B%;"[";C$;"]";D(1)';
		expect(run(program)).toContain("00[]0");
		expect(run(program)).toBe(runRom(program));
	});

	it("HIMEM: the heap's top moves, the variables are cleared; too high or too low: ?OUT OF MEMORY", () => {
		expect(run("10 PRINT FRE(0)")).toBe(String(BASIC_HEAP_TOP - 0x8000));
		expect(run(`10 HIMEM: ${BASIC_HEAP_TOP}: A$="4"+"2": PRINT "[";VAL(A$);"]"`)).toContain("[42]");
		expect(run(`10 HIMEM: ${BASIC_HEAP_TOP + 1}`)).toContain("?OUT OF MEMORY ERROR");
		const loweredHimem = BASIC_HEAP_TOP - 0x80;
		const program = `10 HIMEM: ${loweredHimem}\n20 A$="HELLO": B$=A$+" WORLD"\n30 PRINT B$;" ";PEEK(52)*256+PEEK(51)<=${loweredHimem}`;
		expect(run(program)).toContain("HELLO WORLD");
		expect(run(`10 HIMEM: ${loweredHimem}: A$="X": PRINT FRE(0)<${loweredHimem}`)).toContain("1");
		expect(run("10 HIMEM: 50000")).toContain("?OUT OF MEMORY ERROR");
		expect(run("10 HIMEM: 100")).toContain("?OUT OF MEMORY ERROR");
	});

	it("LOMEM: the variables start there, never inside the program", () => {
		const program = '10 LOMEM: 30000: A=1.5: B%=7: C$="HI"\n20 PRINT A;B%;C$';
		expect(run(program)).toContain("1.57HI");
		expect(run(`10 LOMEM: ${BASIC_HEAP_TOP - 0x40}: HIMEM: ${BASIC_HEAP_TOP - 0x80}`)).toContain("?OUT OF MEMORY ERROR");
	});

	it("+ - * / with the priorities, parentheses and the unary minus", () => {
		const screen = run(
			"10 PRINT 1+2*3\n20 PRINT (1+2)*3\n30 PRINT 10-4-3\n40 PRINT -5+2\n50 PRINT 100/5/2\n60 PRINT -3*-4\n70 PRINT 2*(3+(4-1))*2",
		);
		expect(screen).toContain("7\n9\n3\n-3\n10\n12\n24");
	});

	it("variables in expressions, signed values stored and printed", () => {
		const screen = run('10 A%=7: B%=-3\n20 C%=A%*B%+1\n30 PRINT C%;" ";A%-B%;" ";-A%\n40 PRINT 255*128');
		expect(screen).toContain("-20 10 -7\n32640");
	});

	it("comparisons, AND, OR, NOT give 1 or 0", () => {
		const screen = run("10 PRINT 1<2;2<1;3=3;3<>3;2>=2;5<=4\n20 PRINT 1 AND 0;1 OR 0;NOT 0;NOT 5;1+1=2 AND 2<3");
		expect(screen).toContain("101010\n01101");
	});

	it("IF..THEN a statement or a line, IF..GOTO; a false IF skips the line", () => {
		const screen = run(
			'10 A%=5\n20 IF A%>3 THEN PRINT "BIG": PRINT "TWO"\n30 IF A%<3 THEN PRINT "NO": PRINT "NO2"\n40 IF A%=5 THEN 60\n50 PRINT "SKIPPED"\n60 IF A% GOTO 80\n70 PRINT "NEVER"\n80 PRINT "END"',
		);
		expect(screen).toContain("BIG\nTWO\nEND");
		expect(screen).not.toMatch(/NO|SKIPPED|NEVER/);
	});

	it("FOR/NEXT on an integer variable: up, down with a STEP, nested, NEXT I,J", () => {
		const screen = run(
			'10 FOR I%=1 TO 3: PRINT I%;: NEXT\n20 PRINT\n30 FOR I%=10 TO 1 STEP -4: PRINT I%;" ";: NEXT I%\n40 PRINT\n50 FOR I%=1 TO 2: FOR J%=1 TO 2: PRINT I%*10+J%;" ";: NEXT J%,I%\n60 PRINT\n70 FOR K%=5 TO 1: PRINT "ONCE": NEXT',
		);
		expect(screen).toContain("123\n10 6 2\n11 12 21 22\nONCE");
	});

	it("GOSUB/RETURN, nested, with a FOR left open inside; ON..GOTO and ON..GOSUB", () => {
		const screen = run(
			'10 GOSUB 100: PRINT "B"\n20 ON 2 GOSUB 200,210,220: PRINT "C"\n30 FOR I%=1 TO 3: ON I% GOTO 40,50,60\n40 PRINT "ONE": NEXT\n50 PRINT "TWO": GOTO 70\n60 PRINT "NEVER"\n70 ON 0 GOTO 10: ON 9 GOTO 10: PRINT "FALL": END\n100 PRINT "A": GOSUB 110: RETURN\n110 PRINT "A2": RETURN\n200 PRINT "S1": RETURN\n210 PRINT "S2": RETURN\n220 RETURN',
		);
		expect(screen).toContain("A\nA2\nB\nS2\nC\nONE\nTWO\nFALL");
	});

	it("the errors: division by zero, NEXT/RETURN without their opener, parentheses nested too deep", () => {
		expect(run("10 PRINT 1/0")).toContain("?DIVISION BY ZERO ERROR");
		expect(run("10 NEXT")).toContain("?NEXT WITHOUT FOR ERROR");
		expect(run("10 RETURN")).toContain("?RETURN WITHOUT GOSUB ERROR");
		expect(run('10 PRINT "A"+1')).toContain("?TYPE MISMATCH ERROR");
		expect(run("10 PRINT (1+2")).toContain("?SYNTAX ERROR");
		expect(run(`10 PRINT ${"(".repeat(70)}1${")".repeat(70)}`)).toContain("?FORMULA TOO COMPLEX ERROR");
	});

	it("integers that do not fit become reals, a division with a remainder too", () => {
		same(
			"10 PRINT 20000+20000\n20 PRINT 300*300\n30 PRINT 7/2\n40 PRINT -20000-20000\n50 PRINT 65535\n60 PRINT 100000/3",
		);
	});

	it("real constants and variables, mixed with integers", () => {
		same(
			'10 A=3.14159: B=2: C%=7\n20 PRINT A\n30 PRINT A*B;" ";A+C%;" ";C%/B;" ";A-B\n40 PRINT 1/3;" ";-1/3;" ";1E10;" ";1E-5;" ";123456789.5\n50 D=A: E=-D: PRINT E;D\n60 PRINT 1E38*10',
		);
	});

	it("real comparisons, AND, OR, NOT, IF", () => {
		same(
			'10 A=1.5: B=2.5\n20 PRINT A<B;A>B;A=1.5;A<>B;A<=1.5;B>=3;A<2;3>A\n30 PRINT A AND B;A AND 0;0 OR A;NOT A;NOT 0.0\n40 IF A THEN PRINT "T"\n50 IF A-1.5 THEN PRINT "F"\n60 IF B>A AND A>1 THEN PRINT "BOTH"',
		);
	});

	it("integer variables take the floor of a real, beyond 16 bits is ?ILLEGAL QUANTITY", () => {
		same("10 A%=-1.5: PRINT A%: A%=1.9: PRINT A%: A%=7/2: PRINT A%: A%=-32767.5: PRINT A%: A%=40000");
		same("10 A%=32768");
		same("10 A%=-32768");
		same('10 A=5.5: B%=A: PRINT B%;" ";B%*2.5');
	});

	it("FOR on a real variable: steps, down, nested, NEXT I,J, a limit that is a real", () => {
		same(
			'10 FOR I=1 TO 2 STEP .5: PRINT I;" ";: NEXT\n20 PRINT\n30 FOR X=1 TO 0 STEP -.25: PRINT X;" ";: NEXT X\n40 PRINT\n50 FOR A=1 TO 2: FOR J=1 TO 2: PRINT A*10+J;" ";: NEXT J,A\n60 PRINT\n70 FOR K=1 TO 3.5: PRINT K;: NEXT: PRINT " ";K\n80 FOR Z=5 TO 1: PRINT "ONCE": NEXT',
		);
	});

	it("GOSUB with a real FOR left open inside, the RETURN dropping it", () => {
		same(
			'10 GOSUB 100: PRINT "B"\n20 FOR I=1 TO 2: PRINT I;: NEXT: PRINT\n30 END\n100 FOR R=1 TO 3: GOSUB 200: RETURN\n200 PRINT "S";R: RETURN',
		);
	});

	it("SGN, INT, ABS", () => {
		same(
			"10 PRINT SGN(-3);SGN(0);SGN(2.5);SGN(-.5)\n20 PRINT INT(3.7);INT(-3.7);INT(5);INT(1E10+.5)\n30 PRINT ABS(-3);ABS(3);ABS(-2.5);ABS(0)\n40 A=-7.25: PRINT ABS(A);INT(A);SGN(A)\n50 PRINT INT(ABS(-3.5)*2)+1;ABS(INT(-2.5)*(3-5))",
		);
		expect(run('10 PRINT SGN("A")')).toContain("?TYPE MISMATCH ERROR");
		expect(run("10 PRINT SGN 5")).toContain("?SYNTAX ERROR");
	});

	it("PRINT with `,` zones, TAB( and SPC(", () => {
		same(
			'10 PRINT "A","B","C"\n20 PRINT "AAAAAAAAAAAAAAAAAAAAAAAAA","B"\n30 PRINT "XXXXXXXXXXXXXXXXXXXX","B";\n40 PRINT "Z"\n50 PRINT 1,2.5,-3',
		);
		same(
			'10 PRINT "AB";TAB(1);"C"\n20 PRINT "AB";TAB(5);"C"\n30 PRINT "AB";TAB(2);"C"\n40 PRINT "AB";TAB(3);"C";TAB(0);"D"\n50 PRINT "A";SPC(3);"B";SPC(0);"C"\n60 PRINT TAB(10);"X";SPC(2+1);"Y"',
		);
		same("10 PRINT TAB(300)");
		same("10 PRINT SPC(-1)");
	});

	it("the real errors, as the ROM's: division by zero, overflow", () => {
		same("10 PRINT 1.5/0");
		same("10 A=1E38: PRINT A*A");
		same("10 A=1E38: PRINT A+A+A+A");
		same('10 PRINT "A"*1.5');
	});

	it("functions nested, parentheses and operators around them", () => {
		same("10 PRINT ((INT(2.5)+ABS(-1))*SGN(3))/2;INT(ABS(-INT(-2.5)));-ABS(-4)+1");
	});

	it("^: priority, signs, integer and real operands", () => {
		same("10 PRINT 2^3;2^10;2^0.5;2^-1;(-2)^3;-2^2;2^3^2;10^-3;0^5;5^0;1.5^2.5;3*2^2+1");
		same("10 A=2: B=0.5: C%=3: PRINT A^C%;B^A;C%^C%;A^B;(A+1)^(B+1)");
		same("10 PRINT 2^100");
		same("10 PRINT (-8)^0.5");
		same("10 PRINT 0^-1");
		same("10 PRINT 10^40");
	});

	it("SQR, LOG, EXP, SIN, COS, TAN, ATN", () => {
		same("10 PRINT SQR(2);SQR(16);SQR(0);SQR(0.25);SQR(1E10);SQR(3)*SQR(3)");
		same("10 PRINT LOG(2);LOG(1);LOG(10);LOG(0.5);LOG(1E20);LOG(EXP(1))");
		same("10 PRINT EXP(0);EXP(1);EXP(-1);EXP(10);EXP(0.5);EXP(-50);EXP(-300)");
		same("10 PRINT SIN(0);SIN(1);SIN(-1);SIN(3.14159265);SIN(100);SIN(1.5707963)");
		same("10 PRINT COS(0);COS(1);COS(-1);COS(3.14159265);COS(100)");
		// (a constant keeps the digits FIN left past its 32 bits in the ROM, ours is rounded: the variable is the same in both)
		same("10 A=1.5707963: PRINT COS(A);SIN(A);TAN(A)");
		same("10 PRINT TAN(1);TAN(-1);TAN(0.5);TAN(3);TAN(100)");
		same("10 PRINT ATN(0);ATN(1);ATN(-1);ATN(0.5);ATN(100);ATN(-1E10);4*ATN(1)");
		same("10 A%=3: PRINT SQR(A%);SIN(A%);COS(A%);ATN(A%);EXP(A%);LOG(A%)");
		same("10 PRINT SIN(COS(ATN(SQR(2)))) + EXP(LOG(5))^2");
	});

	it("RND: the sequence, RND(0) repeats, a negative argument seeds", () => {
		same("10 PRINT RND(1);RND(1);RND(1);RND(0);RND(0)");
		same("10 PRINT RND(-5);RND(1);RND(-5);RND(1)");
		same("10 FOR I=1 TO 5: PRINT INT(RND(1)*100);: NEXT");
		same("10 X=RND(7.5): PRINT X");
	});

	it("the numeric functions' errors, as the ROM's", () => {
		same("10 PRINT SQR(-1)");
		same("10 PRINT LOG(0)");
		same("10 PRINT LOG(-2)");
		same("10 PRINT EXP(100)");
		same("10 PRINT SIN()");
		same('10 PRINT SQR("A")');
		same('10 PRINT 2^"A"');
	});

	it("strings: + and the comparisons", () => {
		same('10 A$="HEL": B$="LO": C$=A$+B$: PRINT C$;LEN(C$);"[";A$+"";B$+B$;"]"');
		same('10 PRINT "A"<"B";"B"<"A";"A"="A";"AB">"A";"A">"AB";"";"A"<>"A";"ABC"<="ABD";""=""');
		same(
			'10 A$="X": IF A$="X" THEN PRINT "YES"\n20 IF A$<>"X" THEN PRINT "NO"\n30 IF "B">"A" AND "A"<"B" THEN PRINT "OK"',
		);
		same('10 A$="A"+"B"+"C"+"D": PRINT A$;LEN(A$+A$)');
		same('10 A$="X": B$=A$: A$=A$+"Y": PRINT A$;B$');
	});

	it("strings: the errors", () => {
		same('10 PRINT "A"+1');
		same('10 PRINT 1+"A"');
		same('10 PRINT "A"-"B"');
		same('10 PRINT "A"*2');
		same('10 PRINT -"A"');
		same('10 PRINT NOT "A"');
		same('10 PRINT "A" AND 1');
		same('10 A=1: A="X"');
		same("10 A$=1");
		same('10 A$="X": FOR I=1 TO 8: A$=A$+A$: NEXT: PRINT LEN(A$): A$=A$+A$');
	});

	it("LEN, ASC, CHR$, STR$, VAL", () => {
		same('10 PRINT LEN("");LEN("HELLO");LEN("A"+"BC");ASC("A");ASC("HELLO");CHR$(65);CHR$(48)+CHR$(49)');
		same(
			'10 PRINT STR$(5);"|";STR$(-5);"|";STR$(1.5);"|";STR$(1E10);"|";STR$(0);"|";STR$(1/3);"|";STR$(40000);"|";LEN(STR$(123))',
		);
		same('10 PRINT VAL("12");VAL("-3.5");VAL(" 7");VAL("1E3");VAL("ABC");VAL("");VAL("12ABC");VAL("+4");VAL(".5")');
		same('10 A$="25": B=VAL(A$)*2: PRINT B;VAL(STR$(B)+"1")');
		same('10 PRINT ASC("")');
		same("10 PRINT CHR$(256)");
		same("10 PRINT CHR$(-1)");
		same("10 PRINT LEN(5)");
		same("10 PRINT VAL(5)");
		same('10 PRINT STR$("A")');
	});

	it("LEFT$, RIGHT$, MID$", () => {
		same(
			'10 A$="HELLO WORLD": PRINT LEFT$(A$,5);"|";RIGHT$(A$,5);"|";MID$(A$,7);"|";MID$(A$,3,4);"|";MID$(A$,1,1)',
		);
		same('10 A$="ABC": PRINT LEFT$(A$,9);"|";RIGHT$(A$,9);"|";MID$(A$,9);"|";MID$(A$,2,0);"|";MID$(A$,2,99)');
		same('10 A$="ABCDEF": PRINT LEFT$(A$,2.7);RIGHT$(A$,1+1);MID$(A$,2,LEN(A$)-3)');
		same('10 A$="ABCDEF": PRINT LEFT$(RIGHT$(A$,4),2);MID$(LEFT$(A$,5)+"XY",4,3);LEFT$(A$+A$,LEN(A$)+1)');
		same('10 A$="ABC": PRINT LEFT$(A$,0)');
		same('10 A$="ABC": PRINT RIGHT$(A$,0)');
		same('10 A$="ABC": PRINT MID$(A$,0)');
		same('10 A$="ABC": PRINT LEFT$(A$,-1)');
		same('10 A$="ABC": PRINT LEFT$(A$,256)');
		same('10 A$="ABC": PRINT LEFT$(A$)');
		same('10 A$="ABC": PRINT LEFT$(1,1)');
		same('10 A$="ABC": PRINT LEFT$(A$,"X")');
		same('10 A$="ABC": PRINT RIGHT$(A$,1,1)');
	});

	it("the heap: temporaries collected, variables and values in flight kept", () => {
		same(
			'10 B$="KEEP"+"ME": C$=B$\n20 FOR I=1 TO 700: A$=STR$(I)+"-"+B$+"-"+STR$(I*2): NEXT\n30 PRINT A$;B$;C$;LEN(A$)',
		);
		// a value in flight (the left of a +, the argument of a function) when the heap fills
		same(
			'10 A$="0123456789": FOR I=1 TO 600: B$=A$+LEFT$(A$,3)+MID$(A$,I-INT(I/9)*9+1,2)+RIGHT$(STR$(I),2): NEXT: PRINT B$;A$',
		);
		same(
			"10 FOR I=0 TO 9: A$=A$+CHR$(65+I): NEXT\n20 FOR J=1 TO 500: B$=A$+A$+A$: NEXT\n30 PRINT A$;LEN(B$);LEFT$(B$,12)",
		);
		same(
			'10 FOR I=1 TO 40: S$=S$+STR$(I)+",": T$=T$+RIGHT$(S$,3): NEXT\n20 FOR J=1 TO 300: U$=T$+S$: NEXT\n30 PRINT LEN(S$);LEN(T$);LEN(U$);RIGHT$(U$,6)',
		);
	}, 120_000);

	it("allocates and collects blocks for strings from 251 to 255 bytes", () => {
		const screen = run(
			`10 A$="${"X".repeat(125)}": A$=A$+A$
20 FOR I=1 TO 5: B$="": F=FRE(0): B$=A$+LEFT$("12345",I)
30 PRINT F-FRE(0)=254+I;: NEXT`,
		);
		expect(screen).toBe("11111");
	});

	it("FRE collects and gives a number", () => {
		const screen = run('10 A$="X": FOR I=1 TO 300: B$=STR$(I)+A$: NEXT: F=FRE(0): PRINT F>0;F<65536;B$');
		expect(screen).toContain("11300X");
		const heap = run("10 A=FRE(0): FOR I=1 TO 50: B$=STR$(I)+STR$(I): NEXT: PRINT FRE(0)-A");
		expect(heap).toContain("-8"); // (the last B$ is alive: 4 bytes and its header)
	});

	it("arrays: DIM, elements of the three classes, several dimensions, the auto-dimension of 10", () => {
		same(
			'10 DIM A(3),B%(2),C$(2): A(1)=1.5: A(3)=-2: B%(2)=7: C$(1)="HI"\n20 PRINT A(0);A(1);A(2);A(3);B%(0);B%(2);"[";C$(0);C$(1);"]"\n30 A(2)=A(1)+A(3): PRINT A(2);A(A(1)+1.5)',
		);
		same(
			"10 DIM A(2,3,4): FOR I=0 TO 2: FOR J=0 TO 3: FOR K=0 TO 4: A(I,J,K)=I*100+J*10+K: NEXT: NEXT: NEXT\n20 PRINT A(0,0,0);A(2,3,4);A(1,2,3);A(2,0,1);A(0,3,0)",
		);
		same('10 A(5)=3: A(10)=4: PRINT A(5);A(10);A(0): B$(2)="X": PRINT B$(2);B%(1);C(1,1)');
		same("10 DIM A(1.5),B(0): A(1.9)=2: B(0)=5: PRINT A(1);B(0)");
		same("10 DIM A(2): A(1)=5: B=A(A(1)-4)+A(A(1)-3): PRINT B;A(A(0)+1)");
		same("10 DIM A,B: A=3: PRINT A;B");
	});

	it("array strings: elements own their strings across assignments and the collector", () => {
		same(
			'10 DIM A$(3): A$(1)="ONE": A$(2)=A$(1)+"TWO": A$(3)=A$(2): A$(1)=STR$(5)+"X"\n20 PRINT A$(1);A$(2);A$(3);LEN(A$(0))\n30 FOR I=1 TO 500: A$(0)=STR$(I)+A$(1): NEXT: PRINT A$(0);A$(1);A$(2);A$(3)',
		);
	}, 120_000);

	it("array errors, as the ROM's: subscripts, a second DIM, memory", () => {
		same("10 DIM A(3): PRINT A(4)");
		same("10 DIM A(3): PRINT A(-1)");
		same("10 DIM A(3): PRINT A(-0.5)");
		same("10 DIM A(3): PRINT A(1,1)");
		same("10 DIM A(3,3): PRINT A(1)");
		same("10 DIM A(3,3): PRINT A(1,4)");
		same("10 DIM A(3): DIM A(4)");
		same("10 A(1)=5: DIM A(4)");
		same("10 DIM A(-1)");
		same("10 DIM A(40000)");
		same('10 DIM A("X")');
		same('10 DIM A(3): A(1)="X"');
		same("10 DIM A$(3): A$(1)=5");
		same("10 PRINT A(1);A(10);A(11)");
		same("10 DIM A(1) B(1)");
		same("10 DIM A(30000)");
		expect(run("10 DIM A(100,100)")).toContain("?OUT OF MEMORY ERROR");
	});

	it("DEFINT: unsuffixed names of its letters are integers, LIST shows it", () => {
		// the ROM has no DEFINT: what `A%` gives is the oracle
		const ref = (source: string) => runRom(source);
		expect(run("10 DEFINT A-C: A=7/2: B=3: PRINT A;B;A*B;C+1")).toBe(
			ref("10 A%=7/2: B%=3: PRINT A%;B%;A%*B%;C%+1"),
		);
		expect(run("10 DEFINT I-N: DIM K(3): K(2)=5.9: PRINT K(2)")).toBe(ref("10 DIM K%(3): K%(2)=5.9: PRINT K%(2)"));
		expect(run("10 DEFINT A-Z: DEF FN F(X)=X*2.5: Y=FN F(3): PRINT Y")).toBe(
			ref("10 DEF FN F(X)=X*2.5: Y%=FN F(3): PRINT Y%"),
		);
		expect(run("10 DEFINT A-C,X: A=1: PRINT A: LIST")).toContain("10  DEFINT A - C,X:A%= 1: PRINT"); // LIST names a variable by its class: A%
	});

	it("DEF FN and FN calls", () => {
		same("10 DEF FN Q(X)=X*2: DEF FN R(Y)=FN Q(Y)+1\n20 PRINT FN Q(4);FN R(3);FN Q(1.5)\n30 X=7: PRINT FN Q(3);X");
		same("10 DEF FN Q(X)=X*2+Y: Y=5: X=7: PRINT FN Q(3);X;FN Q(X)");
		same('10 DEF FN S(X)=LEN(STR$(X)+"A:B"): PRINT FN S(12345):PRINT FN S(1)');
		same("10 DEF FN Q(X)=X*2: DEF FN Q(X)=X*3: PRINT FN Q(2)");
		same("10 PRINT FN Q(1)");
		same('10 DEF FN Q(X)=X*2: PRINT FN Q("A")');
		same("10 DEF FN Q(X)=X*2: PRINT FN Q");
		same("10 DEF FN Q(X%)=X*2");
		same("10 DEF Q(X)=X");
		same("10 DIM A(3): A(2)=9: DEF FN G(I)=A(I): PRINT FN G(2);FN G(1)");
	});

	it("REM: the rest of the line is skipped, LIST prints its text as typed", () => {
		same('10 PRINT 1: REM X: PRINT 2\n20 IF 1 THEN REM Y: PRINT 3\n30 PRINT 4');
		same('10 GOSUB 100: GOTO 200\n100 REM SUB: PRINT "NO"\n110 PRINT "SUB": RETURN\n200 REM\n210 PRINT "END"');
		same(
			'10 REM HELLO: "X\n20 A=1:REM  TWO SPACES\n30 IF A THEN REM Y\n40 REM\n50 REMARK\n60 REM A LONG COMMENT THAT GOES PAST THE WRAP COLUMN OF LIST\n70 LIST',
		);
	});

	it("runs past multiline REMs and lists a carriage return at the wrap column once", () => {
		const atWrap = "X".repeat(23);
		const output = run(
			`10 REM ${atWrap}\r\n\tFIRST\rSECOND\r\n20 PRINT "BEFORE": REM TEXT\r\n  PRINT "SKIPPED" ${"X".repeat(300)}\r\n30 PRINT "AFTER": LIST 10`,
		);
		expect(output).toContain("BEFORE\nAFTER");
		expect(output).toContain(`${atWrap}\n        FIRST\nSECOND`);
		expect(output).not.toContain("SKIPPED");
	});

	// (the fast form keeps no spelling: a long name's end and how a number was typed are not in the program to list)
	it("LIST: the ranges, the keywords' spaces, the wrap", () => {
		const prog =
			'10 PRINT 1;\n20 PRINT 2;: PRINT 3\n30 PRINT "HI: THERE";A\n40 PRINT 1\n50 IF A=1 THEN 70\n60 DIM A(3),B$(2)\n70 GOTO 90\n80 DATA A,B:PRINT "A:B"\n90 PRINT 15;-3;A(1,2)\n100 ';
		same(`${prog}LIST`);
		for (const range of ["20", "20,30", "20-30", "-30", "20-", "20,", "25,35", "5", "30-20", "100"])
			same(`${prog}LIST ${range}`);
		same(`${prog}LIST 40:PRINT "AFTER"`);
		same(
			'10 PRINT 1+2*3^2-A/(B+1)+1+1+1+1+1;"THIS IS A VERY LONG LINE THAT WRAPS AROUND":PRINT "MORE AND MORE":PRINT "AND MORE"\n20 PRINT "123456789012345678901234567890123456789012345678901234567890"\n30 LIST',
		);
		same('10 PRINT "A";: LIST');
		same('10 PRINT "A";: LIST 5');
		same('10 PRINT "";\n20 DATA\n30 PRINT A$;"X"\n40 LIST');
		same('10 LIST 63999:END\n63999 PRINT "LAST LINE"');
		expect(run("10 LIST 64000")).toContain("?SYNTAX ERROR");
		expect(run('10 ONERR GOTO 30\n20 LIST 64000: END\n30 PRINT PEEK(222);"/";PEEK(218)')).toMatch(/16\s*\/\s*20/);
		same("10 LIST 70000");
		same("10 LIST 1 2");
	});

	it("LIST attaches function parentheses and only assignment equals signs", () => {
		const lines = [
			"10 LIST 20-:END",
			'20 LET A$=""',
			"30 FOR I=1 TO A=2",
			"40 DEF FN Q(X)=X=1",
			"50 IF A=1 THEN B=2:C=3",
			"60 A((B=2.5))=C=1",
			"70 A(SCRN(A=0,0))=1",
			"80 PRINT TAB(3);SPC(2)",
			"90 PRINT FN Q(1);LEN(A$)",
			"100 PRINT LOG(ABS(A));COS(I)",
			"110 PRINT (A=1);A<=B",
			'120 PRINT "LOG (I):A = 1"',
		];
		expect(run(lines.join("\n"))).toContain(
			[
				' 20  LET A$= ""',
				" 30  FOR I= 1 TO A = 2",
				" 40  DEF  FN Q(X)= X = 1",
				" 50  IF A = 1 THEN B= 2:C= 3",
				" 60 A((B = 2.5))= C = 1",
				" 70 A( SCRN(A = 0,0))= 1",
				" 80  PRINT  TAB(3); SPC(2)",
				" 90  PRINT  FN Q(1); LEN(A$)",
				" 100  PRINT  LOG( ABS(A)); COS(I)",
				" 110  PRINT (A = 1);A <  = B",
				' 120  PRINT "LOG (I):A = 1"',
			].join("\n"),
		);
	});

	it("errors say their line, as the ROM's; STOP is BREAK IN n", () => {
		same('10 PRINT "A"\n20 PRINT 1/0');
		same("10 PRINT 5;\n20 A%=40000");
		same('10 PRINT "A"\n20 STOP\n30 PRINT "B"');
	});

	it("Ctrl-C breaks before the first statement and leaves other keys pending for GET", () => {
		expect(run('10 PRINT "SKIPPED"\n20 END', "\x03").trim()).toBe("BREAK IN 10");
		expect(run('10 PRINT "BEFORE": GET A$: PRINT A$', "X")).toContain("BEFORE\nX");
	});

	it("ONERR GOTO, RESUME, ERRNUM and ERRLIN (PEEK 222, 218, 219), against the ROM's", () => {
		same(
			'10 ONERR GOTO 100\n20 PRINT PEEK(216)\n30 PRINT 1/0\n40 PRINT "DONE": END\n100 PRINT PEEK(222);" ";PEEK(218)+256*PEEK(219): POKE 216,0: RESUME',
		);
		same(
			'10 ONERR GOTO 100\n15 B=40000\n20 A%=B\n30 PRINT "AFTER";A%: END\n100 PRINT PEEK(222);PEEK(218): B=5: RESUME',
		);
		same('10 ONERR GOTO 100\n15 Z=-1\n20 PRINT 7: X=LOG(Z): PRINT 8: END\n100 PRINT "E";PEEK(222): Z=4: RESUME');
		same('10 ONERR GOTO 100\n20 STOP\n30 PRINT "X": END\n100 PRINT PEEK(222): POKE 216,0: RESUME');
		expect(run("10 ONERR GOTO 99")).toContain("?UNDEF'D STATEMENT ERROR IN 10");
	});

	it("CONT goes on after a STOP (once); with nothing to continue: ?CAN'T CONTINUE", () => {
		const m = boot();
		runUntil(m, () => pc(m) === KEYIN_LOOP);
		const std = tokenizeApplesoft('10 PRINT "A"\n20 STOP\n30 PRINT "B"');
		const fast = compileApplesoft(std.bytes, std.address, PROGRAM);
		installRuntime(m, runtime);
		fast.bytes.forEach((byte, i) => m.bus.write(PROGRAM + i, byte));
		const cont = runtimeSymbols().CONTINUE as number;
		const call = (at: number, ...args: number[]) => {
			// [LDA #lo, LDX #hi,] JSR at / JMP SPIN
			const code = [
				...args.flatMap((v, i) => [i ? 0xa2 : 0xa9, v]),
				0x20,
				at & 0xff,
				at >> 8,
				0x4c,
				SPIN & 0xff,
				SPIN >> 8,
			];
			code.forEach((byte, i) => m.bus.write(DRIVER + 16 + i, byte));
			m.regs.setUint16(REG_PC_OFFSET, DRIVER + 16, true);
			runUntil(m, () => pc(m) === SPIN, 40_000_000);
		};
		// (the stub does these for START: the aux zero page gets the monitor's; CONTINUE is called straight)
		const monitorZp = Array.from({ length: 0x1a }, (_, i) => m.bus.read(0x20 + i));
		m.bus.altZp = true;
		monitorZp.forEach((byte, i) => m.bus.write(0x20 + i, byte));
		cardOn(m);
		call(RUNTIME, PROGRAM & 0xff, PROGRAM >> 8);
		call(cont);
		call(cont);
		romOn(m);
		m.bus.altZp = false;
		expect(screenOutput(m).join("\n")).toContain("A\nBREAK IN 20\nB\n?CAN'T CONTINUE ERROR");
	});

	it("DATA, READ and RESTORE", () => {
		same('10 DATA 1,2.5,-3,"HI, THERE",  X Y ,\n20 READ A,B,C%,A$,B$,C$\n30 PRINT A;B;C%;A$;"|";B$;"|";C$');
		same("10 FOR I=1 TO 3: READ A: PRINT A;: NEXT\n20 DATA 1,2\n30 DATA 3,4\n40 RESTORE\n50 READ B: PRINT B");
		same(
			"10 DATA 1: DATA 2\n20 READ A,B: RESTORE: READ C: PRINT A;B;C\n30 DIM D(2),S$(1)\n40 READ D(1),S$(1): PRINT D(1);S$(1)",
		);
		same("10 READ A,B\n20 DATA 5");
		same("10 DATA 1,\n20 READ A,B,C: PRINT A;B;C");
		same("10 DATA\n20 READ A$,B$: PRINT A$;B$\n30 DATA X");
		same('10 READ A$\n20 DATA "UNTERMINATED');
		same("10 READ A%\n20 DATA 40000");
		same("10 READ A\n20 DATA X");
		same("10 READ A$ B\n20 DATA X");
		same("10 READ A,B\n20 DATA 1E3,.5E1\n30 PRINT A;B");
		same('10 READ A$,B\n20 DATA "A:B", 12 ,3\n30 PRINT A$;B');
	});

	it("reads compiled DATA according to the destination and raises conversion errors when read", () => {
		const output = run(
			'10 DATA 0012,-2.5E 1,"x,y",1E999\n20 READ A,B:PRINT A;B\n30 RESTORE:READ A$,B$,C$,D$\n40 PRINT A$;"/";B$;"/";C$;"/";D$',
		);
		expect(output).toContain("12/-25/x,y/1E999");
		same("10 DATA 1.9999999999,-1.9999999999\n20 READ A%,B%:PRINT A%;B%\n30 RESTORE:READ A,B:PRINT A;B");
		same("10 DATA 1,X\n20 READ A,B");
		same('10 DATA "x"extra\n20 READ A$');
		same("10 DATA 1E999\n20 READ A");
	});

	it("LIST reconstructs DATA from binary numbers and string fields", () => {
		const output = run('10 DATA 0012,-2.5E1,"X,Y",,A:PRINT "OK"\n20 LIST 10');
		expect(output).toContain("OK");
		expect(output).toContain('DATA  12,-25,"X,Y",,A');
	});

	it("skips a compiled DATA stream longer than 255 bytes and reads across its pages", () => {
		const fields = Array.from({ length: 70 }, () => ".5").join(",");
		const output = run(
			`10 DATA ${fields}:PRINT "OK"\n20 FOR I=1 TO 70:READ V:NEXT:PRINT V\n30 RESTORE:READ V$:PRINT V$`,
		);
		expect(output).toContain("OK\n.5\n.5");
	});

	it("INPUT, against the ROM's", () => {
		same("10 INPUT A\n20 PRINT A", "5\n");
		same('10 INPUT "X";A\n20 PRINT A', "5\n");
		same('10 INPUT "X";A,B\n20 PRINT A;B', "5\n6\n");
		same("10 INPUT A,B\n20 PRINT A;B", "5,6\n");
		same("10 INPUT A\n20 PRINT A", "7,8\n");
		same("10 INPUT A$\n20 PRINT A$", "HI, THERE\n");
		same('10 INPUT A$,B$\n20 PRINT A$;"|";B$', '"HI, T",  X Y\n');
		same('10 INPUT A$\n20 PRINT A$;"|"', "\n");
		same("10 INPUT A$\n20 PRINT A$", "AB\x08C\n");
		same('10 INPUT "A";A$;B$\n20 PRINT A$', "AB\n");
		same("10 INPUT A%\n20 PRINT A%", "1.5\n");
		same("10 DIM A(2),S$(2)\n20 INPUT A(1),S$(2)\n30 PRINT A(1);S$(2)", "-2.5E1,HELLO\n");
		same("10 FOR I=1 TO 3: INPUT A$: PRINT A$: NEXT", "ONE\nTWO\nTHREE\n");
	});

	it("INPUT: ?REENTER starts the statement again", () => {
		expect(run('10 INPUT "N";A\n20 PRINT A', "X\n\n7\n")).toBe("NX\n?REENTER\nN\n?REENTER\nN7\n7");
	});

	it("GET, against the ROM's", () => {
		same("10 GET A$\n20 PRINT A$", "Q");
		same("10 GET A\n20 PRINT A", "7");
		same("10 GET A$\n20 PRINT ASC(A$)", "\n");
		same("10 GET A$,B$\n20 PRINT A$;B$", ',"');
	});

	it("strings read with INPUT and GET are copies", () => {
		const screen = run("10 FOR I=1 TO 2: INPUT A$(I): NEXT\n20 GET B$\n30 PRINT A$(1);A$(2);B$", "AA\nBB\nZ");
		expect(screen).toContain("AABBZ");
	});

	it("POKE, PEEK, CALL, WAIT, USR, &, against the ROM's", () => {
		same("10 POKE 768,7: POKE 769,300-100\n20 PRINT PEEK(768);PEEK(769);PEEK(768.9)");
		same("10 POKE -16384+16384,1\n20 PRINT PEEK(-16384)>=0");
		same("10 POKE 768,256");
		same("10 POKE 70000,1");
		same("10 POKE 768");
		same("10 POKE 768,5: POKE 769,PEEK(768)*2\n20 PRINT PEEK(769)");
		same("10 FOR I=1 TO 3: POKE 800+I,I*I: NEXT\n20 PRINT PEEK(801)+PEEK(802)+PEEK(803)");
		same('10 POKE 768,96: CALL 768\n20 PRINT "BACK"');
		same('10 CALL -936\n20 PRINT "CLEAR"');
		same('10 POKE 768,1: WAIT 768,1\n20 PRINT "WAITED"');
		same('10 POKE 768,3: WAIT 768,2,1\n20 PRINT "X"; : POKE 768,2: WAIT 768,2,1: PRINT "Y"');
		// USR: JMP $0300 at $0A (the ROM's stub is set by the program), a routine that RTSes: the FAC is the argument
		same("10 POKE 10,76: POKE 11,0: POKE 12,3: POKE 768,96\n20 PRINT USR(7.5);USR(-2)");
		// &: the vector at $03F5 jumps to LDA #0 / LDX #16 / RTS. Applesoft2 reads A even when Z is clear.
		same(
			'10 POKE 1013,76: POKE 1014,0: POKE 1015,3: POKE 768,169: POKE 769,0: POKE 770,162: POKE 771,16: POKE 772,96\n20 &: PRINT "A"',
		);
	});

	it("the screen statements, against the ROM's", () => {
		same('10 HOME: PRINT "X": VTAB 5: HTAB 10: PRINT "HERE"');
		same('10 HTAB 3: PRINT "A";: HTAB 20: PRINT "B"');
		same('10 HTAB 45: PRINT "A"');
		same('10 HTAB 0: PRINT "A"');
		same('10 VTAB 24: PRINT "A"');
		same("10 VTAB 25");
		same("10 VTAB 0");
		same('10 FLASH: PRINT "F": INVERSE: PRINT "I": NORMAL: PRINT "N"');
		same('10 TEXT: PRINT POS(0);: PRINT "AB";: PRINT POS(0)');
		same("10 GR: COLOR=3: PLOT 5,6: PLOT 39,47\n20 TEXT: HOME: PRINT PEEK(1024+128*3+5)");
		same("10 GR: COLOR=12: PLOT 5,6\n20 PRINT SCRN(5,6);SCRN(5,7);SCRN(0,0)");
		same(
			"10 GR: COLOR=9: HLIN 2,30 AT 10: HLIN 8,3 AT 12\n20 PRINT SCRN(2,10);SCRN(30,10);SCRN(31,10);SCRN(5,12);SCRN(2,12)",
		);
		same(
			"10 GR: COLOR=7: VLIN 4,20 AT 9: VLIN 30,25 AT 11\n20 PRINT SCRN(9,4);SCRN(9,20);SCRN(9,21);SCRN(11,27);SCRN(11,31)",
		);
		same("10 GR: PLOT 40,0");
		same("10 GR: PLOT 0,48");
		same("10 GR: HLIN 0,40 AT 0");
		same("10 GR: VLIN 0,1 AT 40");
		same("10 COLOR=256");
		same("10 GR: PRINT SCRN(40,0);SCRN(0,48);SCRN(39,47)");
		same("10 A=SCRN(256,0)");
		same("10 A=SCRN(0)");
		same("10 PRINT PDL(0)>=0;PDL(1)>=0");
		same("10 PRINT PDL(256)");
		same('10 PR#0\n20 IN#0\n30 PRINT "OK"');
		same('10 GOSUB 100: PRINT "A": END\n100 GOSUB 200: PRINT "B": RETURN\n200 POP: PRINT "C": RETURN');
		same("10 POP");
		same("10 FOR I=1 TO 2: GOSUB 100: NEXT: END\n100 POP: PRINT I: RETURN");
	});

	it("the hi-res statements, against the ROM's (the screen memory summed)", () => {
		const sum = (_page: number) => "";
		probe.range = [0x2000, 0x2000]; // hi-res page 1 (page 2 is where the tests put the runtime: no HGR2)
		same(`10 HGR: HCOLOR=3: HPLOT 10,20 TO 100,50 TO 5,5${sum(8192)}`);
		same(`10 HGR: HCOLOR=7: HPLOT TO 50,50${sum(8192)}`);
		same(`10 HGR: HCOLOR=1: X=10: Y=30: FOR I=1 TO 5: HPLOT X+I*20,Y TO X+I*20,Y+I*9: NEXT${sum(8192)}`);
		same("10 HCOLOR=8");
		same("10 HGR: HPLOT 280,0");
		same("10 HGR: HPLOT 0,192");
		same("10 HGR: HPLOT -1,0");
		same("10 HGR: HPLOT 279,191");
		same("10 HGR: HPLOT 1,2 TO 300,5");
		same("10 HGR: HPLOT 1");
		// the variables are not touched by the graphics (the runtime's zero page is not the ROM's)
		same(
			'10 A=5: B%=7: C$="HI": HGR: HCOLOR=3: HPLOT 3,4 TO 90,80: SCALE=3: ROT=16\n20 PRINT A;B%;C$;PEEK(231);PEEK(249)',
		);
		// a shape table at $7000 (past the runtime): one shape; DRAW, XDRAW, the rotation and the scale
		const table =
			"10 FOR I=0 TO 8: READ B: POKE 28672+I,B: NEXT: POKE 232,0: POKE 233,112\n20 DATA 1,0,4,0,45,27,54,5,0\n";
		same(
			`${table}30 HGR: HCOLOR=3: SCALE=2: ROT=0: DRAW 1 AT 50,50: XDRAW 1 AT 50,50: DRAW 1 AT 100,60${sum(8192)}`,
		);
		same(`${table}30 HGR: HCOLOR=2: SCALE=1: ROT=16: DRAW 1 AT 70,70: SCALE=3: ROT=32: DRAW 1${sum(8192)}`);
		same(`${table}30 HGR: DRAW 2 AT 5,5`);
		same(`${table}30 HGR: DRAW 1 AT 300,5`);
		probe.range = undefined;
	});

	it("random expressions on integers and reals, against the ROM", () => {
		let seed = 0x5eed;
		const random = () => {
			seed = (seed * 1103515245 + 12345) & 0x7fffffff;
			return seed / 0x80000000;
		};
		const pick = <T>(list: T[]) => list[Math.floor(random() * list.length)] as T;
		const operands = [
			"A",
			"B",
			"C%",
			"D%",
			"2",
			"3",
			"7",
			"100",
			"0.5",
			"7.25",
			"1.5E3",
			"300",
			"40000",
			"-4",
			"255",
		];
		const operators = ["+", "-", "*", "/", "<", "=", ">", "<=", "AND", "OR"];
		const expression = (depth: number): string => {
			if (depth === 0 || random() < 0.2) return pick(operands);
			const r = random();
			if (r < 0.15) return `(${expression(depth - 1)})`;
			if (r < 0.25) return `${pick(["ABS", "INT", "SGN"])}(${expression(depth - 1)})`;
			if (r < 0.3) return `-${expression(depth - 1)}`;
			const op = pick(operators);
			// a divisor that cannot be zero
			return `${expression(depth - 1)}${op === "AND" || op === "OR" ? ` ${op} ` : op}${op === "/" ? pick(["2", "3", "7", "0.5", "C%+100", "A*A+1"]) : expression(depth - 1)}`;
		};
		// (the screen holds 23 lines: a few programs)
		for (let n = 0; n < 6; n++) {
			const lines = ["10 A=2.5: B=-1.25: C%=12: D%=-7"];
			for (let i = 0; i < 20; i++) lines.push(`${20 + i * 10} PRINT ${expression(3)}`);
			same(lines.join("\n"));
		}
	});

	it("the ROM's routines, through the dispatcher: EXP near its limit, ^ out of range, the screen and ROM back after a run", () => {
		same("10 PRINT EXP(88);EXP(87.5);EXP(-88.7);EXP(-100)");
		for (const e of ["2^100", "10^37", "(-2)^3", "2^-3", "0^0"]) same(`10 PRINT ${e}`);
		same("10 PRINT EXP(88.04)");
		same("10 PRINT 10^38");
		same("10 PRINT 10^-60;1.5^300");
		const m = boot();
		runUntil(m, () => pc(m) === KEYIN_LOOP);
		installRuntime(m, runtime);
		expect(m.bus.lcReadRam).toBe(false);
		const std = tokenizeApplesoft('10 PRINT "OK"');
		const fast = compileApplesoft(std.bytes, std.address, PROGRAM);
		fast.bytes.forEach((byte, i) => m.bus.write(PROGRAM + i, byte));
		// oxfmt-ignore
		[0xa9, PROGRAM & 0xff, 0xa2, PROGRAM >> 8, 0x20, STUB_RUN & 0xff, STUB_RUN >> 8, 0x4c, SPIN & 0xff, SPIN >> 8].forEach((byte, i) => m.bus.write(DRIVER + i, byte));
		m.regs.setUint16(REG_PC_OFFSET, DRIVER, true);
		runUntil(m, () => pc(m) === SPIN, 40_000_000);
		expect(m.bus.lcReadRam).toBe(false); // the ROM is mapped again: the caller finds its BASIC
		expect(screenOutput(m).join("\n")).toContain("OK");
	});
});
