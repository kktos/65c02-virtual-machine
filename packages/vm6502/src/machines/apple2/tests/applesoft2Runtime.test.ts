// The Applesoft2 runtime (applesoft2/runtime.asm, tsAsm) run on the headless //e: a program compiled by the host
// compiler, the screen read back. Needs `tsasm` on the PATH to build the runtime (skipped without it).
import { beforeAll, describe, expect, it, vi } from "vitest";
import { parseHexData } from "@/lib/array.utils";
import { initCPU, setRunning, stepInstruction } from "@/virtualmachine/cpu/cpu.65c02";
import { MEMORY_OFFSET, REG_PC_OFFSET, STACK_METADATA_OFFSET } from "@/virtualmachine/cpu/shared-memory";
import { AppleBus } from "../apple.bus";
import { apple2e } from "../apple.machine";
import { compileApplesoft } from "../tools/applesoft-compiler";
import { tokenizeApplesoft } from "../tools/applesoft-tokenizer";

// Node's modules, whose types the app's tsconfig leaves out (as in the benches)
declare const process: {
	getBuiltinModule(id: "node:fs"): { readFileSync(path: string): Uint8Array };
	getBuiltinModule(id: "node:child_process"): {
		execFileSync(file: string, args: string[], options: { cwd?: string; stdio: "ignore" }): unknown;
	};
};
const { readFileSync } = process.getBuiltinModule("node:fs");
const { execFileSync } = process.getBuiltinModule("node:child_process");
const project = new URL("../applesoft2/", import.meta.url).pathname;
const RUNTIME = 0x6000;
const PROGRAM = 0x7000;
const DRIVER = 0x300;
const SPIN = DRIVER + 7; // where the driver waits once the runtime has returned
const KEYIN_LOOP = 0xc28b;

const hasTsasm = (() => {
	try {
		execFileSync("tsasm", ["--help"], { stdio: "ignore" });
		return true;
	} catch {
		return false;
	}
})();

let runtime: Uint8Array;

type Machine = { bus: AppleBus; regs: DataView };
const pc = (m: Machine) => m.regs.getUint16(REG_PC_OFFSET, true);

const boot = (): Machine => {
	vi.stubGlobal("self", { postMessage: () => {} });
	vi.stubGlobal("performance", { now: () => 0 });
	const size = apple2e.memory.size;
	const buffer = new SharedArrayBuffer(MEMORY_OFFSET + size);
	const regs = new DataView(buffer, 0, MEMORY_OFFSET);
	const mem = new Uint8Array(buffer, MEMORY_OFFSET, size);
	const bus = new AppleBus(mem);
	bus.setRegistersView(regs);
	for (const c of apple2e.memory.chunks ?? [])
		bus.load(c.addr, typeof c.data === "string" ? parseHexData(c.data) : (c.data as Uint8Array), c.bank, c.tag);
	initCPU(bus, regs, null, mem, new Uint8Array(buffer, STACK_METADATA_OFFSET, 256));
	setRunning(false);
	return { bus, regs };
};

const runUntil = (m: Machine, until: () => boolean, maxSteps = 5_000_000) => {
	for (let i = 0; i < maxSteps; i++) {
		if (until()) return;
		if (m.bus.readPhysical(pc(m)) === 0x00) throw new Error(`BRK at $${pc(m).toString(16)}`);
		stepInstruction();
	}
	throw new Error(`not reached (PC=$${pc(m).toString(16)})`);
};

/** The screen after the program ran on the runtime */
const run = (source: string): string => {
	const m = boot();
	runUntil(m, () => pc(m) === KEYIN_LOOP); // the BASIC prompt: the screen and CSW are set up
	const std = tokenizeApplesoft(source);
	const fast = compileApplesoft(std.bytes, std.address, PROGRAM);
	runtime.forEach((byte, i) => m.bus.write(RUNTIME + i, byte));
	fast.bytes.forEach((byte, i) => m.bus.write(PROGRAM + i, byte));
	// LDA #<program / LDX #>program / JSR RUNTIME / JMP *
	// oxfmt-ignore
	const driver = [0xa9, PROGRAM & 0xff, 0xa2, PROGRAM >> 8, 0x20, RUNTIME & 0xff, RUNTIME >> 8, 0x4c, SPIN & 0xff, SPIN >> 8];
	driver.forEach((byte, i) => m.bus.write(DRIVER + i, byte));
	m.regs.setUint16(REG_PC_OFFSET, DRIVER, true);
	runUntil(m, () => pc(m) === SPIN);
	return m.bus
		.getTextScreen()
		.map((line) => line.trim())
		.filter(Boolean)
		.join("\n");
};

describe.skipIf(!hasTsasm)("Applesoft2 runtime", () => {
	beforeAll(() => {
		execFileSync("tsasm", ["applesoft2.yaml"], { cwd: project, stdio: "ignore" });
		runtime = new Uint8Array(readFileSync(`${project}build/runtime.bin`));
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

	it("a statement not written yet: ?SYNTAX ERROR", () => {
		expect(run("10 INPUT A")).toContain("?SYNTAX ERROR");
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

	it("the errors: division by zero, overflow, a fraction, NEXT/RETURN without their opener, parentheses nested too deep", () => {
		expect(run("10 PRINT 1/0")).toContain("?DIVISION BY ZERO ERROR");
		expect(run("10 PRINT 20000+20000")).toContain("?OVERFLOW ERROR");
		expect(run("10 PRINT 300*300")).toContain("?OVERFLOW ERROR");
		expect(run("10 PRINT 7/2")).toContain("?SYNTAX ERROR");
		expect(run("10 NEXT")).toContain("?NEXT WITHOUT FOR ERROR");
		expect(run("10 RETURN")).toContain("?RETURN WITHOUT GOSUB ERROR");
		expect(run('10 PRINT "A"+1')).toContain("?TYPE MISMATCH ERROR");
		expect(run("10 PRINT (1+2")).toContain("?SYNTAX ERROR");
		expect(run(`10 PRINT ${"(".repeat(70)}1${")".repeat(70)}`)).toContain("?FORMULA TOO COMPLEX ERROR");
	});
});
