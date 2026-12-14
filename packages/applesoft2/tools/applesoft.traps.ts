/*
 * Applesoft's float routines in JS: native traps on the ROM's entry points (used by the vm6502 Apple IIe).
 * The arithmetic (FADD, FSUB, FMULT, FDIV, their T entries, MUL10, DIV10), the moves between FAC, ARG and memory
 * (MOVFM, MOVMF, MOVAF, MOVFA, CONUPK), FLOAT, QINT, INT, SGN, FCOMP, ROUND, NORMALIZE, and FIN's digit (ADDACC):
 * the list at the end, APPLESOFT_MATH_ENTRIES.
 *
 * A port of the ROM's code, not a float library: the same 5-byte floats, the same algorithms (its rounding byte
 * FACEXT, its truncations, its quirks), each instruction's effect on the registers, the flags and the stack
 * (the return addresses its JSRs push) kept. What it leaves is what the ROM leaves: the zero page, A, X, Y, P, SP
 * (checked against the ROM by tests/applesoft.traps.test.ts). An error (?OVERFLOW, ?DIVISION BY ZERO) goes on to
 * the ROM's ERROR ($D412) as the ROM does.
 *
 * FAC $9D-$A2 (exponent, mantissa $9E-$A1, sign), ARG $A5-$AA, SGNCPR $AB (the signs compared), FACEXT $AC.
 */
type MathContext = {
	a: number;
	x: number;
	y: number;
	p: number;
	sp: number;
	pc: number;
	read(address: number): number;
	write(address: number, value: number): void;
};

type MathTrap = (ctx: MathContext) => number | false;

const FLAG_C = 0x01;
const FLAG_Z = 0x02;
const FLAG_D = 0x08;
const FLAG_V = 0x40;
const FLAG_N = 0x80;

const ERROR = 0xd412;
const ERR_OVERFLOW = 0x45;
const ERR_ZERODIV = 0x85;

/** What a trapped call is charged: its RTS's. Never more than the ROM's code (ZERO_FAC, the shortest: 14). */
const CYCLES = 6;

// The CPU's state while a routine runs (one at a time: the worker is single-threaded)
let A = 0;
let X = 0;
let Y = 0;
let SP = 0;
let C = 0;
let Z = false;
let N = false;
let V = false;
let P_OTHER = 0; // the flags the routines don't change (I, D, B, bit 5)
let rd: (address: number) => number;
let wr: (address: number, value: number) => void;

/** A jump to the ROM's ERROR: X is the error code. */
class RomError {}
const romError = new RomError();

const nz = (v: number) => {
	Z = v === 0;
	N = v > 0x7f;
	return v;
};
const zp = (a: number) => rd(a & 0xff);
const setZp = (a: number, v: number) => wr(a & 0xff, v);

const adc = (m: number) => {
	const s = A + m + C;
	V = ((A ^ s) & (m ^ s) & 0x80) !== 0;
	C = s > 0xff ? 1 : 0;
	A = nz(s & 0xff);
};
const sbc = (m: number) => adc(m ^ 0xff);
const cmp = (r: number, m: number) => {
	C = r >= m ? 1 : 0;
	nz((r - m) & 0xff);
};
const rol = (a: number) => {
	const v = zp(a);
	const r = ((v << 1) | C) & 0xff;
	C = v >> 7;
	setZp(a, nz(r));
};
const ror = (a: number) => {
	const v = zp(a);
	const r = (v >> 1) | (C << 7);
	C = v & 1;
	setZp(a, nz(r));
};
const asl = (a: number) => {
	const v = zp(a);
	C = v >> 7;
	setZp(a, nz((v << 1) & 0xff));
};
const lsr = (a: number) => {
	const v = zp(a);
	C = v & 1;
	setZp(a, nz(v >> 1));
};
const inc = (a: number) => setZp(a, nz((zp(a) + 1) & 0xff));
const lda = (a: number) => (A = nz(zp(a)));
const ldx = (a: number) => (X = nz(zp(a)));
const ldy = (a: number) => (Y = nz(zp(a)));

const push = (v: number) => {
	wr(0x100 | SP, v);
	SP = (SP - 1) & 0xff;
};
const pull = () => {
	SP = (SP + 1) & 0xff;
	return rd(0x100 | SP);
};
const flags = () => (N ? FLAG_N : 0) | (V ? FLAG_V : 0) | (Z ? FLAG_Z : 0) | C | P_OTHER;
const php = () => push(flags() | 0x30);
const plp = () => {
	const p = pull();
	N = (p & FLAG_N) !== 0;
	V = (p & FLAG_V) !== 0;
	Z = (p & FLAG_Z) !== 0;
	C = p & FLAG_C;
};

/** `JSR fn` at `at`: its return address pushed, `fn` run to its RTS. `fn` true: it dropped it itself (PLA PLA). */
const jsr = (at: number, fn: () => boolean | void) => {
	const ret = at + 2;
	push(ret >> 8);
	push(ret & 0xff);
	if (fn() !== true) SP = (SP + 2) & 0xff;
};

// --- The routines, by their ROM address ---

/** E9E3 CONUPK: ARG from the packed float at (Y,A). */
function conupk() {
	setZp(0x5e, A);
	setZp(0x5f, Y);
	const ptr = A | (Y << 8);
	const at = (i: number) => rd((ptr + i) & 0xffff);
	setZp(0xa9, at(4));
	setZp(0xa8, at(3));
	setZp(0xa7, at(2));
	const sign = at(1);
	setZp(0xaa, sign);
	setZp(0xab, sign ^ zp(0xa2));
	setZp(0xa6, sign | 0x80);
	Y = 0;
	setZp(0xa5, at(0));
	lda(0x9d);
}

/** EB53 MOVFA: FAC = ARG. */
function movfa() {
	setZp(0xa2, zp(0xaa));
	for (X = 5; X !== 0; X--) setZp(0x9c + X, (A = zp(0xa4 + X)));
	nz(0);
	setZp(0xac, 0);
}

/** E84E ZERO_FAC */
function zeroFac() {
	A = nz(0);
	setZp(0x9d, 0);
	setZp(0xa2, 0);
}

/** E8D5 OVERFLOW */
function overflow(): never {
	X = nz(ERR_OVERFLOW);
	throw romError;
}

/** E88D: the mantissa's carry out (C) shifted back in, the exponent up. */
function normalizeCarry() {
	if (!C) return;
	inc(0x9d);
	if (Z) overflow();
	ror(0x9e);
	ror(0x9f);
	ror(0xa0);
	ror(0xa1);
	ror(0xac);
}

/** E82E NORMALIZE_FAC */
function normalizeFac() {
	Y = 0;
	A = nz(0);
	C = 0;
	for (;;) {
		ldx(0x9e);
		if (!Z) break;
		setZp(0x9e, ldx(0x9f));
		setZp(0x9f, ldx(0xa0));
		setZp(0xa0, ldx(0xa1));
		setZp(0xa1, ldx(0xac));
		setZp(0xac, Y);
		adc(0x08);
		cmp(A, 0x20);
		if (Z) return zeroFac();
	}
	// E880: shifted left to its top bit
	while (!N) {
		adc(0x01);
		asl(0xac);
		rol(0xa1);
		rol(0xa0);
		rol(0x9f);
		rol(0x9e);
	}
	C = 1;
	sbc(zp(0x9d));
	if (C) return zeroFac();
	A ^= 0xff;
	adc(0x01);
	setZp(0x9d, A);
	normalizeCarry();
}

/** E89E COMPLEMENT_FAC */
function complementFac() {
	setZp(0xa2, (A = nz(zp(0xa2) ^ 0xff)));
	complementMantissa();
}

/** E8A4: the mantissa and FACEXT complemented (two's complement), not the sign. */
function complementMantissa() {
	for (const a of [0x9e, 0x9f, 0xa0, 0xa1, 0xac]) setZp(a, (A = nz(zp(a) ^ 0xff)));
	inc(0xac);
	if (!Z) return;
	incrementMantissa();
}

/** E8C6: the mantissa + 1 */
function incrementMantissa() {
	for (const a of [0xa1, 0xa0, 0x9f, 0x9e]) {
		inc(a);
		if (!Z) return;
	}
}

/** E8F0 SHIFT_RIGHT: the float at X (exponent's address) right by -A bits, its extension in $AC. */
function shiftRight() {
	for (;;) {
		adc(0x08);
		if (!N && !Z) break;
		shiftRightByte();
	}
	sbc(0x08);
	Y = nz(A);
	lda(0xac);
	if (C) {
		C = 0;
		return;
	}
	shiftRightBits();
}

/** E8DC: the float at X right by one byte. */
function shiftRightByte() {
	setZp(0xac, ldy(X + 4));
	setZp(X + 4, ldy(X + 3));
	setZp(X + 3, ldy(X + 2));
	setZp(X + 2, ldy(X + 1));
	setZp(X + 1, ldy(0xa4));
}

/** E8FD: the float at X right by -Y bits, its top bit kept (a signed shift), the extension in A. */
function shiftRightBits() {
	for (;;) {
		asl(X + 1);
		if (C) inc(X + 1);
		ror(X + 1);
		ror(X + 1);
		shiftRightBitsLow();
		Y = nz((Y + 1) & 0xff);
		if (Z) break;
	}
	C = 0;
}

/** E907: from the second step of SHIFT_RIGHT's bit loop (its top byte already shifted). */
function shiftRightFrom907() {
	shiftRightBitsLow();
	Y = nz((Y + 1) & 0xff);
	if (Z) C = 0;
	else shiftRightBits();
}

/** Bytes 2-4 and A right by one bit. */
function shiftRightBitsLow() {
	ror(X + 2);
	ror(X + 3);
	ror(X + 4);
	const v = A;
	A = nz((v >> 1) | (C << 7));
	C = v & 1;
}

/** E7AA FSUBT: FAC = ARG - FAC */
function fsubt() {
	setZp(0xa2, (A = nz(zp(0xa2) ^ 0xff)));
	A = nz(A ^ zp(0xaa));
	setZp(0xab, A);
	lda(0x9d);
	faddt();
}

/** E7C1 FADDT: FAC = ARG + FAC, A and Z the FAC's exponent. */
function faddt() {
	if (Z) return movfa();
	setZp(0x92, ldx(0xac));
	X = nz(0xa5);
	lda(0xa5);
	faddtFrom(); // E7CE
}

/** E7CE: FADDT with A the ARG's exponent, X the float to shift if it is ARG (MUL10 comes in here). */
function faddtFrom() {
	Y = nz(A);
	if (Z) return; // E79F: ARG is 0
	C = 1;
	sbc(zp(0x9d));
	if (!Z) {
		if (C) {
			// ARG the bigger: the FAC shifted
			setZp(0x9d, Y);
			setZp(0xa2, ldy(0xaa));
			A = nz(A ^ 0xff);
			adc(0x00);
			Y = nz(0);
			setZp(0x92, 0);
			X = nz(0x9d);
		} else {
			Y = nz(0);
			setZp(0xac, 0);
		}
		// E7EE
		cmp(A, 0xf9);
		if (N) {
			jsr(0xe7b9, shiftRight);
		} else {
			Y = nz(A);
			lda(0xac);
			lsr(X + 1);
			jsr(0xe7f7, shiftRightFrom907);
		}
	}
	// E7FA
	const sgncpr = zp(0xab);
	N = sgncpr > 0x7f;
	V = (sgncpr & 0x40) !== 0;
	Z = (sgncpr & A) === 0;
	if (!N) {
		// E855: the mantissas added
		adc(zp(0x92));
		setZp(0xac, A);
		for (const [f, a] of [
			[0xa1, 0xa9],
			[0xa0, 0xa8],
			[0x9f, 0xa7],
			[0x9e, 0xa6],
		] as const) {
			lda(f);
			adc(zp(a));
			setZp(f, A);
		}
		return normalizeCarry();
	}
	// The mantissas subtracted: the other (Y) - the shifted one (X)
	Y = nz(0x9d);
	cmp(X, 0xa5);
	if (!Z) Y = nz(0xa5);
	C = 1;
	A = nz(A ^ 0xff);
	adc(zp(0x92));
	setZp(0xac, A);
	for (let i = 4; i >= 1; i--) {
		A = nz(zp(Y + i));
		sbc(zp(X + i));
		setZp(0x9d + i, A);
	}
	if (!C) jsr(0xe82b, complementFac);
	normalizeFac();
}

/** EA0E ADD_EXPONENTS: true when it zeroed the FAC and dropped its caller's return (an underflow). */
function addExponents(): boolean {
	lda(0xa5);
	if (Z) return underflow();
	C = 0;
	adc(zp(0x9d));
	if (C) {
		if (N) overflow();
		C = 0;
	} else if (!N) return underflow();
	adc(0x80);
	setZp(0x9d, A);
	if (Z) {
		setZp(0xa2, A); // E852
		return false;
	}
	setZp(0xa2, lda(0xab));
	return false;
}

/** EA31: PLA PLA, then ZERO_FAC (its RTS returns from the caller). */
function underflow() {
	pull();
	A = nz(pull());
	zeroFac();
	return true;
}

/** EAE6: the result ($62-$65) to the FAC, normalized. */
function resultToFac() {
	for (let i = 0; i < 4; i++) setZp(0x9e + i, lda(0x62 + i));
	normalizeFac();
}

/** E9B0 MULTIPLY1: the product + ARG times the byte in A, shifted right 8 bits. */
function multiply1() {
	if (Z) {
		// E8DA SHIFT_RIGHT1 on the product
		X = nz(0x61);
		shiftRightByte();
		return shiftRight();
	}
	multiply2();
}

/** E9B5 */
function multiply2() {
	C = A & 1;
	A = nz((A >> 1) | 0x80);
	for (;;) {
		Y = nz(A);
		if (C) {
			C = 0;
			for (const [p, a] of [
				[0x65, 0xa9],
				[0x64, 0xa8],
				[0x63, 0xa7],
				[0x62, 0xa6],
			] as const) {
				lda(p);
				adc(zp(a));
				setZp(p, A);
			}
		}
		for (const p of [0x62, 0x63, 0x64, 0x65, 0xac]) ror(p);
		A = nz(Y);
		C = A & 1;
		A = nz(A >> 1);
		if (Z) return;
	}
}

/** E982 FMULTT: FAC = ARG * FAC, A and Z the FAC's exponent. */
function fmultt() {
	if (Z) return;
	let dropped = false;
	jsr(0xe987, () => (dropped = addExponents()));
	if (dropped) return;
	A = nz(0);
	for (const p of [0x62, 0x63, 0x64, 0x65]) setZp(p, 0);
	lda(0xac);
	jsr(0xe996, multiply1);
	lda(0xa1);
	jsr(0xe99b, multiply1);
	lda(0xa0);
	jsr(0xe9a0, multiply1);
	lda(0x9f);
	jsr(0xe9a5, multiply1);
	lda(0x9e);
	jsr(0xe9aa, multiply2);
	resultToFac();
}

/** EB72 ROUND_FAC */
function roundFac() {
	lda(0x9d);
	if (Z) return;
	asl(0xac);
	if (!C) return;
	jsr(0xeb7a, incrementMantissa);
	if (!Z) return;
	C = 1;
	normalizeCarry(); // E88F
}

/** EA69 FDIVT: FAC = ARG / FAC, A and Z the FAC's exponent. */
function fdivt() {
	if (Z) {
		X = nz(ERR_ZERODIV);
		throw romError;
	}
	jsr(0xea6b, roundFac);
	A = nz(0);
	C = 1;
	sbc(zp(0x9d));
	setZp(0x9d, A);
	let dropped = false;
	jsr(0xea75, () => (dropped = addExponents()));
	if (dropped) return;
	inc(0x9d);
	if (Z) overflow();
	X = nz(0xfc);
	A = nz(0x01);
	// EA80: compare ARG's mantissa with the FAC's
	let compare = true;
	for (;;) {
		if (compare) {
			for (let i = 0; i < 4; i++) {
				ldy(0xa6 + i);
				cmp(Y, zp(0x9e + i));
				if (!Z) break;
			}
		}
		// EA96
		php();
		const out = A >> 7;
		A = nz(((A << 1) | C) & 0xff);
		C = out;
		if (C) {
			X = nz((X + 1) & 0xff);
			setZp(0x65 + X, A);
			if (Z) A = nz(0x40);
			else if (!N) {
				// EAD5: the last 2 bits, to FACEXT
				C = (A >> 2) & 1;
				A = nz((A << 6) & 0xff);
				setZp(0xac, A);
				plp();
				return resultToFac();
			} else A = nz(0x01);
		}
		// EAA3
		plp();
		if (C) {
			// EAB4: ARG - FAC
			Y = nz(A);
			for (let i = 3; i >= 0; i--) {
				lda(0xa6 + i);
				sbc(zp(0x9e + i));
				setZp(0xa6 + i, A);
			}
			A = nz(Y);
		}
		// EAA6: ARG's mantissa left
		asl(0xa9);
		rol(0xa8);
		rol(0xa7);
		rol(0xa6);
		compare = !C && N;
	}
}

const rolA = () => {
	const out = A >> 7;
	A = nz(((A << 1) | C) & 0xff);
	C = out;
};

/** ($zp),Y: the pointer read from the zero page at each access, as the CPU does (a store may change it). */
const indirect = (zpAddr: number) => ((zp(zpAddr) | (zp(zpAddr + 1) << 8)) + Y) & 0xffff;

/** E829: C clear, the mantissa complemented first (a negative value), then normalized. */
function normalizeFrom829() {
	if (!C) jsr(0xe82b, complementFac);
	normalizeFac();
}

/** EB66: ARG = FAC, unrounded. */
function movafNoRound() {
	for (X = 6; X !== 0; X--) setZp(0xa4 + X, (A = zp(0x9c + X)));
	nz(0);
	setZp(0xac, 0);
}

/** EB63 MOVAF: ARG = FAC, rounded. */
function movaf() {
	jsr(0xeb63, roundFac);
	movafNoRound();
}

/** EAF9 MOVFM: FAC = the packed float at (Y,A). */
function movfm() {
	setZp(0x5e, A);
	setZp(0x5f, Y);
	Y = 4;
	setZp(0xa1, (A = rd(indirect(0x5e))));
	Y = 3;
	setZp(0xa0, (A = rd(indirect(0x5e))));
	Y = 2;
	setZp(0x9f, (A = rd(indirect(0x5e))));
	Y = 1;
	setZp(0xa2, (A = rd(indirect(0x5e))));
	setZp(0x9e, A | 0x80);
	Y = 0;
	setZp(0x9d, (A = nz(rd(indirect(0x5e)))));
	setZp(0xac, Y);
}

/** EB2B MOVMF: the FAC, rounded, packed at (Y,X). */
function movmf() {
	jsr(0xeb2b, roundFac);
	setZp(0x5e, X);
	setZp(0x5f, Y);
	Y = 4;
	wr(indirect(0x5e), lda(0xa1));
	Y = 3;
	wr(indirect(0x5e), lda(0xa0));
	Y = 2;
	wr(indirect(0x5e), lda(0x9f));
	Y = 1;
	A = nz((zp(0xa2) | 0x7f) & zp(0x9e));
	wr(indirect(0x5e), A);
	Y = 0;
	wr(indirect(0x5e), lda(0x9d));
	setZp(0xac, Y);
}

/** EB1E: MOVMF to TEMP3 ($98), through a BIT $93A2 skipping EB21's LDX. */
function movmfTemp3() {
	X = nz(0x98);
	const m = rd(0x93a2);
	N = m > 0x7f;
	V = (m & 0x40) !== 0;
	Z = (A & m) === 0;
	Y = nz(0);
	movmf();
}

/** EB21: MOVMF to TEMP2 ($93). */
function movmfTemp2() {
	X = nz(0x93);
	Y = nz(0);
	movmf();
}

/** EB27: MOVMF to the variable at FORPNT ($85). */
function movmfForpnt() {
	ldx(0x85);
	ldy(0x86);
	movmf();
}

/** EB82 SIGN: A = 0, 1 or $FF. */
function sign() {
	lda(0x9d);
	if (Z) return;
	signFrom86();
}

/** EB86 */
function signFrom86() {
	lda(0xa2);
	signFrom88();
}

/** EB88: A's top bit (and C) to 1 or $FF. */
function signFrom88() {
	rolA();
	A = nz(C ? 0xff : 0x01);
}

/** EB90 SGN */
function sgn() {
	jsr(0xeb90, sign);
	float();
}

/** EB93 FLOAT: FAC = A, a signed byte. */
function float() {
	setZp(0x9e, A);
	A = nz(0);
	setZp(0x9f, 0);
	X = nz(0x88);
	A = nz(zp(0x9e) ^ 0xff);
	rolA();
	A = nz(0);
	setZp(0xa1, 0);
	setZp(0xa0, 0);
	setZp(0x9d, X);
	setZp(0xac, 0);
	setZp(0xa2, 0);
	normalizeFrom829();
}

/** EBB2 FCOMP: the packed float at (Y,A) compared with the FAC: A = 0 (equal), 1 (FAC above) or $FF. */
function fcomp() {
	setZp(0x60, A);
	setZp(0x61, Y);
	Y = 0;
	A = nz(rd(indirect(0x60)));
	Y = nz(1);
	X = nz(A);
	if (Z) return sign();
	A = nz(rd(indirect(0x60)) ^ zp(0xa2));
	if (N) return signFrom86();
	cmp(X, zp(0x9d));
	if (!Z) return fcompDiffer();
	A = nz(rd(indirect(0x60)) | 0x80);
	cmp(A, zp(0x9e));
	if (!Z) return fcompDiffer();
	Y = nz(2);
	A = nz(rd(indirect(0x60)));
	cmp(A, zp(0x9f));
	if (!Z) return fcompDiffer();
	Y = nz(3);
	A = nz(rd(indirect(0x60)));
	cmp(A, zp(0xa0));
	if (!Z) return fcompDiffer();
	Y = nz(4);
	A = nz(0x7f);
	cmp(A, zp(0xac));
	A = nz(rd(indirect(0x60)));
	sbc(zp(0xa1));
	if (Z) return;
	fcompDiffer();
}

/** EBE9: they differ, C set when the FAC is the smaller. */
function fcompDiffer() {
	lda(0xa2);
	if (C) A = nz(A ^ 0xff);
	signFrom88();
}

/** EBF2 QINT: the FAC to a 32-bit integer in its mantissa ($9E-$A1, two's complement). */
function qint() {
	lda(0x9d);
	if (Z) {
		// EC40
		for (const a of [0x9e, 0x9f, 0xa0, 0xa1]) setZp(a, A);
		Y = nz(A);
		return;
	}
	C = 1;
	sbc(0xa0);
	const m = zp(0xa2);
	N = m > 0x7f;
	V = (m & 0x40) !== 0;
	Z = (m & A) === 0;
	if (N) {
		X = nz(A);
		A = nz(0xff);
		setZp(0xa4, A);
		jsr(0xec02, complementMantissa);
		A = nz(X);
	}
	X = nz(0x9d);
	cmp(A, 0xf9);
	if (N) {
		jsr(0xec0c, shiftRight);
		setZp(0xa4, Y);
		return;
	}
	// EC12: one bit to go, the sign kept
	Y = nz(A);
	lda(0xa2);
	A = nz(A & 0x80);
	lsr(0x9e);
	A = nz(A | zp(0x9e));
	setZp(0x9e, A);
	jsr(0xec1d, shiftRightFrom907);
	setZp(0xa4, Y);
}

/** EC23 INT */
function fnInt() {
	lda(0x9d);
	cmp(A, 0xa0);
	if (C) return;
	jsr(0xec29, qint);
	setZp(0xac, Y);
	lda(0xa2);
	setZp(0xa2, Y);
	A = nz(A ^ 0x80);
	rolA();
	A = nz(0xa0);
	setZp(0x9d, A);
	lda(0xa1);
	setZp(0x0d, A);
	normalizeFrom829();
}

/** EA39 MUL10: FAC * 10, as FAC * 4 + FAC, then * 2. */
function mul10() {
	jsr(0xea39, movaf);
	X = nz(A);
	if (Z) return;
	C = 0;
	adc(0x02);
	if (C) overflow();
	X = nz(0);
	setZp(0xab, 0);
	jsr(0xea48, faddtFrom);
	inc(0x9d);
	if (Z) overflow();
}

/** EA55 DIV10: FAC / 10 (the 10 at $EA50). */
function div10() {
	jsr(0xea55, movaf);
	A = nz(0x50);
	Y = nz(0xea);
	X = nz(0);
	setZp(0xab, 0);
	jsr(0xea60, movfm);
	fdivt();
}

/** ECD5 ADDACC: FAC = FAC + A, FIN's digit. */
function addAcc() {
	push(A);
	jsr(0xecd6, movaf);
	A = nz(pull());
	jsr(0xecda, float);
	lda(0xaa);
	A = nz(A ^ zp(0xa2));
	setZp(0xab, A);
	ldx(0x9d);
	faddt();
}

/** The routine `fn` with the registers of the CPU, then its RTS (or a jump to ERROR). */
const trap =
	(fn: () => void): MathTrap =>
	(ctx: MathContext) => {
		if (ctx.p & FLAG_D) return false;
		A = ctx.a;
		X = ctx.x;
		Y = ctx.y;
		SP = ctx.sp;
		C = ctx.p & FLAG_C;
		Z = (ctx.p & FLAG_Z) !== 0;
		N = (ctx.p & FLAG_N) !== 0;
		V = (ctx.p & FLAG_V) !== 0;
		P_OTHER = ctx.p & ~(FLAG_C | FLAG_Z | FLAG_N | FLAG_V);
		rd = ctx.read;
		wr = ctx.write;
		try {
			fn();
			const lo = pull();
			ctx.pc = ((pull() << 8) | lo) + 1;
		} catch (e) {
			if (e !== romError) throw e;
			ctx.pc = ERROR;
		}
		ctx.a = A;
		ctx.x = X;
		ctx.y = Y;
		ctx.sp = SP;
		ctx.p = flags();
		return CYCLES;
	};

/** The routines trapped, by entry point (a routine to its RTS, however the code gets there). */
export const APPLESOFT_MATH_ENTRIES: Record<string, [number, () => void]> = {
	// The xxx entries (not T) load ARG from (Y,A) first: JSR CONUPK, its return address pushed
	FSUB: [0xe7a7, () => (jsr(0xe7a7, conupk), fsubt())],
	FSUBT: [0xe7aa, fsubt],
	FADD: [0xe7be, () => (jsr(0xe7be, conupk), faddt())],
	FADDT: [0xe7c1, faddt],
	NORMALIZE_FAC2: [0xe829, normalizeFrom829],
	NORMALIZE_FAC: [0xe82e, normalizeFac],
	ZERO_FAC: [0xe84e, zeroFac],
	FMULT: [0xe97f, () => (jsr(0xe97f, conupk), fmultt())],
	FMULTT: [0xe982, fmultt],
	CONUPK: [0xe9e3, conupk],
	MUL10: [0xea39, mul10],
	DIV10: [0xea55, div10],
	FDIV: [0xea66, () => (jsr(0xea66, conupk), fdivt())],
	FDIVT: [0xea69, fdivt],
	MOVFM: [0xeaf9, movfm],
	MOV2F: [0xeb1e, movmfTemp3],
	MOV1F: [0xeb21, movmfTemp2],
	MOVVF: [0xeb27, movmfForpnt],
	MOVMF: [0xeb2b, movmf],
	MOVFA: [0xeb53, movfa],
	MOVAF: [0xeb63, movaf],
	MOVAF2: [0xeb66, movafNoRound],
	ROUND_FAC: [0xeb72, roundFac],
	SIGN: [0xeb82, sign],
	FN_SGN: [0xeb90, sgn],
	FLOAT: [0xeb93, float],
	FCOMP: [0xebb2, fcomp],
	QINT: [0xebf2, qint],
	FN_INT: [0xec23, fnInt],
	ADDACC: [0xecd5, addAcc],
};

/**
 * The traps (MachineConfig.nativeTraps' `export`). The ROM's code: the config's `scope` ("rom") has them decline
 * while the language card is read at $D000-$FFFF.
 */
export function applesoftMathTraps(): Map<number, MathTrap> {
	return new Map(Object.values(APPLESOFT_MATH_ENTRIES).map(([address, fn]) => [address, trap(fn)]));
}
