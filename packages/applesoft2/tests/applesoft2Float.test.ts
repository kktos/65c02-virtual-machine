// Applesoft2's float library (applesoft2/float.asm) against the ROM's own Applesoft, on the same inputs: the same zero
// page ($5E-$BF), the same A, the same text at $0100 after each routine. Needs `tsasm` on the PATH (skipped without it).
import { beforeAll, describe, expect, it } from "vitest";
import { REG_PC_OFFSET } from "@/virtualmachine/cpu/shared-memory";
import {
	boot,
	buildRuntime,
	cardOn,
	dispatcherSymbols,
	DRIVER,
	installRuntime,
	romOn,
	hasTsasm,
	KEYIN_LOOP,
	type Machine,
	pc,
	runtimeSymbols,
	runUntil,
} from "./applesoft2.helpers";

const SPIN = DRIVER + 20;
let inCard = false; // the routine called is ours, in the card (the ROM's: the ROM mapped)
const PACKED = 0x340; // a packed float the routine reads or writes
const TEXT = 0x350; // the text FIN reads
const OUT = 0x3f0; // where the driver stores A

/** The ROM's entry points */
const ROM = {
	MOVFM: 0xeaf9,
	MOVMF: 0xeb2b,
	MOVFA: 0xeb53,
	MOVAF: 0xeb63,
	ROUND: 0xeb72,
	CONUPK: 0xe9e3,
	FADD: 0xe7be,
	FADDT: 0xe7c1,
	FSUB: 0xe7a7,
	FSUBT: 0xe7aa,
	FMULT: 0xe97f,
	FMULTT: 0xe982,
	FDIV: 0xea66,
	FDIVT: 0xea69,
	MUL10: 0xea39,
	DIV10: 0xea55,
	SIGN: 0xeb82,
	SGN: 0xeb90,
	FLOAT: 0xeb93,
	GIVAYF: 0xe2f2,
	FCOMP: 0xebb2,
	QINT: 0xebf2,
	INT: 0xec23,
	NEGOP: 0xeed0,
	ADDACC: 0xecd5,
	NORMFAC: 0xe82e,
	FIN: 0xec4a,
	FOUT: 0xed34,
	LOG: 0xe941,
	SQR: 0xee8d,
	FPWRT: 0xee97,
	EXP: 0xef09,
	RND: 0xefae,
	COS: 0xefea,
	SIN: 0xeff1,
	TAN: 0xf03a,
	ATN: 0xf09e,
} as const;
type Routine = keyof typeof ROM;
const POINTERS = new Set<Routine>(["DIV10", "FIN", "FOUT"]);
/** The polynomial evaluation leaves a pointer to its constants at $AD/$AE (the ROM's, ours) */
const POLY_USERS = new Set<Routine>(["LOG", "SQR", "FPWRT", "EXP", "RND", "COS", "SIN", "TAN", "ATN"]);

/** The value as the FAC holds it: exponent, mantissa (top bit set), sign byte ($00 or $FF); zero is all zeros. */
const unpack = (x: number): { exp: number; mant: number[]; sign: number } => {
	if (x === 0) return { exp: 0, mant: [0, 0, 0, 0], sign: 0 };
	const a = Math.abs(x);
	const e = Math.floor(Math.log2(a)) + 1;
	const m = Math.min(Math.floor((a / 2 ** e) * 2 ** 32), 2 ** 32 - 1);
	return {
		exp: e + 128,
		mant: [(m >>> 24) & 255, (m >>> 16) & 255, (m >>> 8) & 255, m & 255],
		sign: x < 0 ? 0xff : 0,
	};
};
/** The packed form in memory: the mantissa's top bit is the sign. */
const pack = (x: number) => {
	const u = unpack(x);
	return x === 0
		? [0, 0, 0, 0, 0]
		: [u.exp, (u.mant[0]! & 0x7f) | (u.sign & 0x80), u.mant[1]!, u.mant[2]!, u.mant[3]!];
};

const VALUES = [
	0,
	1,
	-1,
	0.5,
	-0.5,
	2,
	3,
	7,
	10,
	100,
	-100,
	3.14159265,
	-2.71828183,
	1e10,
	-1e10,
	123456.789,
	1e-10,
	-1e-10,
	0.1,
	1 / 3,
	255,
	256,
	65535,
	32767,
	-32768,
	1e30,
	-1e-30,
	2.5e5,
	1.0000001,
	0.99999999,
	1e9,
	99999999.9,
	4294967295,
];

let symbols: Record<string, number>;
let runtime: Uint8Array;
let m: Machine;

type Inputs = {
	fac?: number;
	facext?: number;
	arg?: number;
	a?: number;
	x?: number;
	y?: number;
	packed?: number; // the float at PACKED
	text?: string; // FIN's text, at TEXT
	zp?: Record<number, number>;
};
type Snapshot = { a: number; mem: number[] };

const setFac = (fac: number, ext: number) => {
	const u = unpack(fac);
	[u.exp, ...u.mant, u.sign].forEach((b, i) => m.bus.write(0x9d + i, b));
	m.bus.write(0xac, ext);
};
const setArg = (arg: number) => {
	const u = unpack(arg);
	[u.exp, ...u.mant, u.sign].forEach((b, i) => m.bus.write(0xa5 + i, b));
};

/** Runs `routine` at `target` with the inputs, from a clean zero page; what it left. */
const call = (routine: Routine, target: number, inputs: Inputs, inline: number[] = []): Snapshot => {
	if (inCard) cardOn(m);
	else romOn(m);
	for (let a = 0x5e; a < 0xb0; a++) m.bus.write(a, 0);
	m.bus.write(0x0d, 0);
	m.bus.write(0x83, 0);
	for (let a = 0x100; a < 0x140; a++) m.bus.write(a, 0);
	if (inputs.fac !== undefined) setFac(inputs.fac, inputs.facext ?? 0);
	if (inputs.arg !== undefined) {
		setArg(inputs.arg);
		// the signs compared, as CONUPK leaves them (FADDT, FMULTT, FDIVT take them from the caller)
		m.bus.write(0xab, m.bus.read(0xaa) ^ m.bus.read(0xa2));
	}
	for (const [a, v] of Object.entries(inputs.zp ?? {})) m.bus.write(Number(a), v);
	if (inputs.packed !== undefined) pack(inputs.packed).forEach((b, i) => m.bus.write(PACKED + i, b));
	if (inputs.text !== undefined) {
		[...inputs.text].forEach((c, i) => m.bus.write(TEXT + i, c.charCodeAt(0)));
		m.bus.write(TEXT + inputs.text.length, 0);
		m.bus.write(0xb8, (TEXT - 1) & 255);
		m.bus.write(0xb9, (TEXT - 1) >> 8);
	}
	// [JSR CHRGET] | CLC LDY #y LDX #x LDA #a, then JSR target [inline bytes] STA OUT JMP SPIN
	const code: number[] = [];
	if (routine === "FIN") code.push(0x20, 0xb1, 0x00);
	else code.push(0x18, 0xa0, inputs.y ?? 0, 0xa2, inputs.x ?? 0, 0xa9, inputs.a ?? 0); // A last: the T entries take Z from it
	code.push(0x20, target & 255, target >> 8);
	code.push(...inline);
	code.push(0x8d, OUT & 255, OUT >> 8, 0x4c, SPIN & 255, SPIN >> 8);
	expect(code.length).toBeLessThanOrEqual(SPIN - DRIVER + 3);
	code.forEach((b, i) => m.bus.write(DRIVER + i, b));
	m.bus.write(SPIN, 0x4c);
	m.bus.write(SPIN + 1, SPIN & 255);
	m.bus.write(SPIN + 2, SPIN >> 8);
	m.regs.setUint16(REG_PC_OFFSET, DRIVER, true);
	runUntil(m, () => pc(m) === SPIN);
	romOn(m);
	const mem: number[] = [];
	for (let a = 0x5e; a < 0xc0; a++) mem.push(m.bus.read(a));
	for (let a = 0x100; a < 0x140; a++) mem.push(m.bus.read(a));
	for (let a = PACKED; a < PACKED + 5; a++) mem.push(m.bus.read(a));
	return { a: m.bus.read(OUT), mem };
};

const hex = (v: number[]) => v.map((b) => b.toString(16).padStart(2, "0")).join(" ");

/** The ROM's and ours on the same inputs; `a`: A compared too (the routines that answer in it). */
const same = (routine: Routine, inputs: Inputs, a = false) => {
	const where = `${routine} ${JSON.stringify(inputs)}`;
	let rom: Snapshot;
	let ours: Snapshot;
	try {
		inCard = false;
		rom = call(routine, ROM[routine], inputs);
		m.bus.write(0x3ff, 1);
		inCard = true;
		const target = symbols[routine];
		if (target === undefined) {
			// A ROM routine: reached through ShellService::Call, with the address and the bank after the selector.
			const { entry, shellSelectors, mapRom } = dispatcherSymbols();
			const address = ROM[routine as keyof typeof ROM];
			expect(address).toBeDefined();
			ours = call(routine, entry, inputs, [shellSelectors.CALL!, address & 255, address >> 8, mapRom]);
		} else {
			ours = call(routine, target, inputs);
		}
	} catch (e) {
		throw new Error(`${where}: ${(e as Error).message}${m.bus.read(0x3ff) ? " (ours)" : " (ROM)"}`);
	} finally {
		inCard = false;
		m.bus.write(0x3ff, 0);
	}
	// $5E-$61: the pointers to the constants (the ROM's, ours), where the routine read one of its own
	const mask = (v: number[]) =>
		POINTERS.has(routine) || POLY_USERS.has(routine)
			? v.map((b, i) => (i < 4 || (POLY_USERS.has(routine) && (i === 0xad - 0x5e || i === 0xae - 0x5e)) ? 0 : b))
			: v;
	expect(hex(mask(ours.mem)), where).toBe(hex(mask(rom.mem)));
	if (a) expect(ours.a, where).toBe(rom.a);
};

/** Pairs whose result is out of the floats' range or divides by zero: the ROM's error path, tested with the errors */
const safe = (op: "+" | "-" | "*" | "/", f: number, g: number) => {
	if (op === "/" && f === 0) return false; // ARG / FAC: the FAC (f) is the divisor
	const r = op === "*" ? f * g : op === "/" ? g / f : g + f;
	return Math.abs(r) < 1e37 && (r === 0 || Math.abs(r) > 1e-37);
};

describe.skipIf(!hasTsasm)("Applesoft2 float library, against the ROM's", () => {
	beforeAll(() => {
		runtime = buildRuntime();
		symbols = runtimeSymbols();
		m = boot();
		runUntil(m, () => pc(m) === KEYIN_LOOP);
		installRuntime(m, runtime, false); // (the main card: the routines are called with the main zero page)
	});

	it("the moves: MOVFM, MOVMF, MOVFA, MOVAF, CONUPK, ROUND", () => {
		for (const v of VALUES) {
			same("MOVFM", { packed: v, a: PACKED & 255, y: PACKED >> 8 });
			same("MOVMF", { fac: v, facext: 0x90, x: PACKED & 255, y: PACKED >> 8 });
			same("MOVMF", { fac: v, facext: 0x10, x: PACKED & 255, y: PACKED >> 8 });
			same("MOVFA", { arg: v, fac: 5 });
			same("MOVAF", { fac: v, facext: 0xc0 });
			same("ROUND", { fac: v, facext: 0x80 });
			same("ROUND", { fac: v, facext: 0x7f });
			same("CONUPK", { fac: 3, packed: v, a: PACKED & 255, y: PACKED >> 8 });
		}
		same("ROUND", { fac: 4294967295, facext: 0xff }); // the mantissa wraps to $00000000: one more bit
	});

	it("FADDT, FSUBT: every pair of the values, the rounding byte varied", () => {
		for (const f of VALUES)
			for (const g of VALUES) {
				if (!safe("+", f, g)) continue;
				const ext = ((Math.abs(f) * 7 + Math.abs(g) * 13) % 256) | 0;
				same("FADDT", { fac: f, arg: g, facext: ext, a: unpack(f).exp });
				same("FSUBT", { fac: f, arg: g, facext: ext });
			}
	});

	it("FADD, FSUB from memory", () => {
		for (const f of VALUES.slice(0, 20))
			for (const g of VALUES.slice(0, 20)) {
				if (!safe("+", f, g)) continue;
				same("FADD", { fac: f, packed: g, a: PACKED & 255, y: PACKED >> 8 });
				same("FSUB", { fac: f, packed: g, a: PACKED & 255, y: PACKED >> 8 });
			}
	});

	it("FMULTT and FMULT", () => {
		for (const f of VALUES)
			for (const g of VALUES) {
				if (!safe("*", f, g)) continue;
				same("FMULTT", { fac: f, arg: g, facext: 0x55, a: unpack(f).exp });
				same("FMULT", { fac: f, packed: g, a: PACKED & 255, y: PACKED >> 8 });
			}
	});

	it("FDIVT and FDIV", () => {
		for (const f of VALUES)
			for (const g of VALUES) {
				if (!safe("/", f, g)) continue;
				same("FDIVT", { fac: f, arg: g, facext: 0xa5, a: unpack(f).exp });
				same("FDIV", { fac: f, packed: g, a: PACKED & 255, y: PACKED >> 8 });
			}
	});

	it("MUL10, DIV10, NEGOP, SIGN, SGN", () => {
		for (const v of VALUES) {
			if (Math.abs(v) < 1e37) same("MUL10", { fac: v, facext: 0x33 });
			same("DIV10", { fac: v, facext: 0x33 });
			same("NEGOP", { fac: v });
			same("SIGN", { fac: v }, true);
			same("SGN", { fac: v });
		}
	});

	it("FLOAT (a signed byte), GIVAYF (16 bits), NORMFAC", () => {
		for (const a of [0, 1, 2, 3, 100, 127, 128, 129, 200, 255]) same("FLOAT", { a });
		for (const [a, y] of [
			[0, 0],
			[0, 1],
			[1, 0],
			[0x7f, 0xff],
			[0x80, 0],
			[0xff, 0xff],
			[0x12, 0x34],
		] as const)
			same("GIVAYF", { a, y });
		for (const v of VALUES) same("NORMFAC", { zp: { 0x9d: 0x90, 0x9e: 0, 0x9f: 0x12, 0xa0: 0x34, 0xa1: v & 255 } });
	});

	it("FCOMP: A is 0, 1 or $FF", () => {
		for (const f of VALUES)
			for (const g of VALUES) same("FCOMP", { fac: f, packed: g, a: PACKED & 255, y: PACKED >> 8 }, true);
	});

	it("QINT and INT", () => {
		for (const v of [...VALUES, 2.5, -2.5, 0.99, -0.99, -1e5 - 0.5, 1e9 + 0.5, -3e9]) {
			same("QINT", { fac: v });
			same("INT", { fac: v });
		}
	});

	const SEED = { 0xc9: 0x80, 0xca: 0x4f, 0xcb: 0xc7, 0xcc: 0x52, 0xcd: 0x58 };
	const ANGLES = [...VALUES.filter((v) => Math.abs(v) < 1e5), 1.5707963, 0.7853981, -2.35, 6.2831853, 12345.678];

	it("SQR, LOG, EXP, ATN, SIN, COS, TAN: the ROM's digits", () => {
		for (const v of VALUES) {
			if (v >= 0) same("SQR", { fac: v, facext: 0x21 });
			if (v > 0) same("LOG", { fac: v, facext: 0x21 });
			if (Math.abs(v) < 80) same("EXP", { fac: v, facext: 0x21 });
			same("ATN", { fac: v, facext: 0x21 });
		}
		for (const v of ANGLES) {
			same("SIN", { fac: v, facext: 0x21 });
			same("COS", { fac: v, facext: 0x21 });
			if (v !== 0) same("TAN", { fac: v, facext: 0x21 });
		}
		same("EXP", { fac: -200 }); // a negative argument below -256 is 0, in both
		same("EXP", { fac: -1000 });
	});

	it("FPWRT: ARG ^ FAC", () => {
		for (const f of VALUES)
			for (const g of VALUES) {
				const r = g ** f;
				const intExp = Number.isInteger(f);
				if (g < 0 && !intExp) continue;
				if (g === 0 && f < 0) continue;
				if (!Number.isFinite(r) || (r !== 0 && (Math.abs(r) > 1e37 || Math.abs(r) < 1e-37))) continue;
				if (g !== 0 && f !== 0 && Math.abs(f * Math.log(Math.abs(g))) > 80) continue;
				same("FPWRT", { fac: f, arg: g, facext: 0x21, a: unpack(f).exp });
			}
	});

	it("RND: the seed, the sequence, a negative argument, 0", () => {
		for (const v of [1, 0.5, 100, 0, -1, -5, -0.25]) same("RND", { fac: v, zp: SEED });
		for (const v of [1, 0, -1])
			same("RND", { fac: v, zp: { 0xc9: 0x7e, 0xca: 0x12, 0xcb: 0x34, 0xcc: 0x56, 0xcd: 0x78 } });
	});

	it("ADDACC: FAC + a digit", () => {
		for (const v of VALUES.slice(0, 12)) for (const d of [0, 1, 5, 9]) same("ADDACC", { fac: v, a: d });
	});

	const TEXTS = [
		"0",
		"1",
		"-1",
		"+5",
		"123",
		"1.5",
		".5",
		"-.25",
		"3.14159265",
		"1E5",
		"1E-5",
		"1.5E+3",
		"-2.5E-3",
		"123456789012",
		"0.000001",
		"1E37",
		"12.5E2",
		"00012",
		"1.",
		"7 ",
		"42:",
		"2.5E",
		"1E+",
		"65535",
		"32767",
		"0.1",
		"99999999999",
		"1E-30",
	];

	it("FIN: the text to a float", () => {
		for (const text of TEXTS) same("FIN", { text });
	});

	it("FOUT: the float to text, as the ROM's PRINT writes it", () => {
		for (const v of [...VALUES, 0.001, 1e-5, 123456789, 1e9, 1e12, -123.456, 1 / 7, 100000, 1e8, 12345678.9]) {
			same("FOUT", { fac: v }, true);
		}
	});
});
