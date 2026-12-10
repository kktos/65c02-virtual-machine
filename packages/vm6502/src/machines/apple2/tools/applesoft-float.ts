// An Applesoft number constant (the text of a literal) to the ROM's 5-byte float, as the ROM's FIN reads it: each
// digit is FAC*10 + digit, the decimal exponent applied by MUL10 / DIV10 steps. Run on the ROM's own routines
// (native/applesoft.traps.ts, already checked against the ROM), so the last bit is the ROM's.
// No DOM, no `@/` import (the type import of the traps is erased): the CLI imports it as it is.
import { APPLESOFT_MATH_ENTRIES, applesoftMathTraps } from "../native/applesoft.traps.ts";

const ERROR = 0xd412;
const PACK = 0x0300;

export class FloatOverflowError extends Error {}

/** Runs the ROM routine `name` on the memory `mem`, as the CPU would at its entry */
function run(mem: Uint8Array, name: string, a = 0, x = 0, y = 0): void {
	const entry = APPLESOFT_MATH_ENTRIES[name];
	if (!entry) throw new Error(`no ROM routine ${name}`);
	const ctx = {
		a,
		x,
		y,
		p: 0x20,
		sp: 0xfd,
		pc: 0,
		read: (n: number) => mem[n] as number,
		write: (n: number, v: number) => (mem[n] = v),
	};
	const trap = traps.get(entry[0]);
	if (!trap) throw new Error(`routine ${name} is not trapped`);
	trap(ctx);
	if (ctx.pc === ERROR) throw new FloatOverflowError("?OVERFLOW");
}

const traps = applesoftMathTraps();

const isDigit = (c: string | undefined) => c !== undefined && c >= "0" && c <= "9";

/**
 * The 5 bytes (exponent, mantissa with the sign bit) of the literal `text`: digits, one `.`, an `E` exponent, signs
 * as `+`/`-`. Throws FloatOverflowError where the ROM would give ?OVERFLOW.
 */
export function packApplesoftFloat(text: string): Uint8Array {
	const mem = new Uint8Array(0x10000);
	mem.set([0x84, 0x20, 0, 0, 0], 0xea50); // DIV10 divides by the 10 the ROM keeps here
	let i = 0;
	let dp = false;
	let decimals = 0;
	for (; i < text.length; i++) {
		const c = text[i] as string;
		if (c === ".") {
			if (dp) break;
			dp = true;
		} else if (isDigit(c)) {
			if (dp) decimals++;
			run(mem, "MUL10");
			run(mem, "ADDACC", c.charCodeAt(0) - 0x30);
		} else break;
	}
	let exponent = 0;
	let negative = false;
	if (text[i] === "E") {
		i++;
		if (text[i] === "-") {
			negative = true;
			i++;
		} else if (text[i] === "+") i++;
		for (; isDigit(text[i]); i++) {
			// the ROM: from 10 on, the exponent saturates to 100 (overflow, or underflow to 0)
			exponent = exponent >= 10 ? 100 : exponent * 10 + (text.charCodeAt(i) - 0x30);
		}
	}
	let total = (negative ? -exponent : exponent) - decimals;
	for (; total > 0; total--) run(mem, "MUL10");
	for (; total < 0; total++) run(mem, "DIV10");
	run(mem, "MOVMF", 0, PACK & 0xff, PACK >> 8);
	return mem.slice(PACK, PACK + 5);
}
