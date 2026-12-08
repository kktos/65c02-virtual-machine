// Applesoft's float routines in JS against the ROM's: the same state in, the same out (zero page, stack, registers).
import { beforeAll, describe, expect, it, vi } from "vitest";
import { parseHexData } from "@/lib/array.utils";
import { initCPU, setRunning, stepInstruction } from "@/virtualmachine/cpu/cpu.65c02";
import { setNativeTrapSets, setNativeTraps } from "@/virtualmachine/cpu/nativeTraps";
import {
	MEMORY_OFFSET,
	REG_A_OFFSET,
	REG_PC_OFFSET,
	REG_SP_OFFSET,
	REG_STATUS_OFFSET,
	REG_X_OFFSET,
	REG_Y_OFFSET,
	STACK_METADATA_OFFSET,
} from "@/virtualmachine/cpu/shared-memory";
import { AppleBus } from "../apple.bus";
import { apple2e } from "../apple.machine";
import { loadNativeTraps } from "@/virtualmachine/cpu/loaders/nativeTraps.loader";
import { APPLESOFT_MATH_ENTRIES } from "../native/applesoft.traps";

const RETURN = 0x1000; // where the routine returns to (its RTS)
const ERROR = 0xd412;
const OPERAND = 0x0300; // the packed float the xxx entries load ARG from

let bus: AppleBus;
let regs: DataView;

// A small deterministic PRNG (mulberry32): the failures reproduce
let seed = 0x6502;
const random = () => {
	seed = (seed + 0x6d2b79f5) | 0;
	let t = seed;
	t = Math.imul(t ^ (t >>> 15), t | 1);
	t ^= t + Math.imul(t ^ (t >>> 7), t | 61);
	return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
};
const byte = () => Math.floor(random() * 256);
const pick = <T>(list: T[]) => list[Math.floor(random() * list.length)] as T;

type State = { mem: number[]; a: number; x: number; y: number; p: number; sp: number };

const exponent = (near: number) => {
	const r = random();
	if (r < 0.1) return 0;
	if (r < 0.2) return pick([1, 2, 0x7f, 0x80, 0x81, 0xfe, 0xff]);
	if (r < 0.7) return (near + Math.floor(random() * 9) - 4) & 0xff; // close: the mantissas added / subtracted
	return (near + Math.floor(random() * 80) - 40) & 0xff;
};
const mantissa = () =>
	random() < 0.15
		? pick([
				[0x80, 0, 0, 0],
				[0xff, 0xff, 0xff, 0xff],
				[0x80, 0, 0, 1],
				[0xff, 0xff, 0xff, 0xfe],
			])
		: [byte() | 0x80, byte(), byte(), byte()];

/** A random state: the zero page, the stack page, FAC / ARG / the operand as floats, the registers. */
function randomState(): State {
	const mem = Array.from({ length: 0x200 }, byte);
	const facExp = exponent(0x80 + Math.floor(random() * 40) - 20);
	const [m0, m1, m2, m3] = mantissa() as number[];
	Object.assign(mem, { [0x9d]: facExp, [0x9e]: m0, [0x9f]: m1, [0xa0]: m2, [0xa1]: m3 });
	mem[0xa2] = random() < 0.5 ? 0 : 0xff;
	const argExp = exponent(facExp || 0x80);
	const [a0, a1, a2, a3] = mantissa() as number[];
	Object.assign(mem, { [0xa5]: argExp, [0xa6]: a0, [0xa7]: a1, [0xa8]: a2, [0xa9]: a3 });
	mem[0xaa] = random() < 0.5 ? 0 : 0xff;
	mem[0xab] = mem[0xa2]! ^ mem[0xaa]!;
	if (random() < 0.8) mem[0xa4] = 0; // SHIFT_SIGN_EXT: 0 but after QINT
	if (random() < 0.3) mem[0xac] = 0;
	// The operand (in mem past the stack page: written separately)
	const p = byte() & ~0x08 & 0xff; // decimal off
	return { mem, a: byte(), x: byte(), y: byte(), p: p | 0x30, sp: 0x40 + (byte() & 0x7f) };
}

function load(state: State, entry: number, operand: number[]) {
	for (let i = 0; i < 0x200; i++) bus.write(i, state.mem[i]!);
	operand.forEach((b, i) => bus.write(OPERAND + i, b));
	// The return address, as a JSR pushes it
	bus.write(0x100 | state.sp, (RETURN - 1) >> 8);
	bus.write(0x100 | ((state.sp - 1) & 0xff), (RETURN - 1) & 0xff);
	regs.setUint8(REG_A_OFFSET, state.a);
	regs.setUint8(REG_X_OFFSET, state.x);
	regs.setUint8(REG_Y_OFFSET, state.y);
	regs.setUint8(REG_STATUS_OFFSET, state.p);
	regs.setUint8(REG_SP_OFFSET, (state.sp - 2) & 0xff);
	regs.setUint16(REG_PC_OFFSET, entry, true);
}

function run(native: boolean) {
	setNativeTraps("applesoft", native);
	let steps = 0;
	for (;;) {
		const pc = regs.getUint16(REG_PC_OFFSET, true);
		if (pc === RETURN || pc === ERROR) break;
		if (++steps > 100_000) throw new Error(`no return (native: ${native})`);
		stepInstruction();
	}
	return {
		steps,
		zp: Array.from({ length: 0x200 }, (_, i) => bus.read(i)),
		operand: Array.from({ length: 5 }, (_, i) => bus.read(OPERAND + i)),
		pc: regs.getUint16(REG_PC_OFFSET, true),
		a: regs.getUint8(REG_A_OFFSET),
		x: regs.getUint8(REG_X_OFFSET),
		y: regs.getUint8(REG_Y_OFFSET),
		p: regs.getUint8(REG_STATUS_OFFSET),
		sp: regs.getUint8(REG_SP_OFFSET),
	};
}

const hex = (n: number) => `$${n.toString(16).toUpperCase().padStart(2, "0")}`;

/** The differences between two runs, readable. */
function diff(rom: ReturnType<typeof run>, js: ReturnType<typeof run>) {
	const out: string[] = [];
	for (const r of ["pc", "a", "x", "y", "p", "sp"] as const)
		if (rom[r] !== js[r]) out.push(`${r}: rom ${hex(rom[r])} js ${hex(js[r])}`);
	rom.operand.forEach((b, i) => {
		if (b !== js.operand[i]) out.push(`operand+${i}: rom ${hex(b)} js ${hex(js.operand[i]!)}`);
	});
	rom.zp.forEach((b, i) => {
		if (b !== js.zp[i]) out.push(`${hex(i)}: rom ${hex(b)} js ${hex(js.zp[i]!)}`);
	});
	return out;
}

// FAC and ARG already loaded, A and Z the FAC's exponent
const T_ENTRIES = new Set(["FSUBT", "FADDT", "FMULTT", "FDIVT"]);
// A packed float at (Y,A), (Y,X), FORPNT ($85)
const AY_POINTER = new Set(["FSUB", "FADD", "FMULT", "FDIV", "CONUPK", "MOVFM", "FCOMP"]);
const XY_POINTER = new Set(["MOVMF"]);
const FORPNT = new Set(["MOVVF"]);

describe("Applesoft's float routines, native", () => {
	beforeAll(async () => {
		vi.stubGlobal("self", { postMessage: () => {} });
		vi.stubGlobal("performance", { now: () => 0 });
		const size = apple2e.memory.size;
		const buffer = new SharedArrayBuffer(MEMORY_OFFSET + size);
		regs = new DataView(buffer, 0, MEMORY_OFFSET);
		const mem = new Uint8Array(buffer, MEMORY_OFFSET, size);
		bus = new AppleBus(mem);
		bus.setRegistersView(regs);
		for (const c of apple2e.memory.chunks ?? [])
			bus.load(c.addr, typeof c.data === "string" ? parseHexData(c.data) : (c.data as Uint8Array), c.bank, c.tag);
		initCPU(bus, regs, null, mem, new Uint8Array(buffer, STACK_METADATA_OFFSET, 256));
		setRunning(false);
		// As the worker: the //e's config, its scope ("rom") through the bus
		const sets = await loadNativeTraps(apple2e.nativeTraps, bus);
		expect(sets.map((s) => s.name)).toEqual(["applesoft"]);
		setNativeTrapSets(sets);
	});

	for (const [name, [entry]] of Object.entries(APPLESOFT_MATH_ENTRIES)) {
		it(`${name} leaves what the ROM leaves`, () => {
			seed = entry;
			for (let n = 0; n < 3000; n++) {
				const state = randomState();
				// T entries: A and Z are the FAC's exponent, as their callers leave them (mostly)
				const tEntry = T_ENTRIES.has(name);
				if (tEntry && random() < 0.9) {
					state.a = state.mem[0x9d]!;
					state.p = (state.p & ~0x82) | (state.a === 0 ? 0x02 : 0) | (state.a & 0x80);
				}
				let operand = [exponent(state.mem[0x9d] || 0x80), ...mantissa()];
				operand[1] = (operand[1]! & 0x7f) | (random() < 0.5 ? 0x80 : 0); // packed: the sign in the top bit
				// The FAC itself, packed (FCOMP's equal), its last byte off by one at times
				if (random() < 0.3) {
					const m = state.mem;
					operand = [m[0x9d]!, (m[0x9e]! & 0x7f) | (m[0xa2]! & 0x80), m[0x9f]!, m[0xa0]!, m[0xa1]!];
					if (random() < 0.3) operand[4] = (operand[4]! + pick([1, 0xff])) & 0xff;
				}
				if (AY_POINTER.has(name)) {
					state.a = OPERAND & 0xff;
					state.y = OPERAND >> 8;
				}
				if (XY_POINTER.has(name)) {
					state.x = OPERAND & 0xff;
					state.y = OPERAND >> 8;
				}
				if (FORPNT.has(name)) {
					state.mem[0x85] = OPERAND & 0xff;
					state.mem[0x86] = OPERAND >> 8;
				}
				load(state, entry, operand);
				const rom = run(false);
				load(state, entry, operand);
				const js = run(true);
				expect(js.steps, "the trap ran").toBe(1);
				const d = diff(rom, js);
				if (d.length)
					throw new Error(
						`${name} #${n}: FAC ${state.mem.slice(0x9d, 0xa3).map(hex)} ARG ${state.mem.slice(0xa5, 0xab).map(hex)} ` +
							`AC ${hex(state.mem[0xac]!)} A4 ${hex(state.mem[0xa4]!)} op ${operand.map(hex)} P ${hex(state.p)}\n${d.join("\n")}`,
					);
			}
		});
	}

	it("declines when the language card is read (its scope not the ROM: the code there runs)", () => {
		const state = randomState();
		load(state, APPLESOFT_MATH_ENTRIES.FADDT![0], [0, 0, 0, 0, 0]);
		bus.lcReadRam = true;
		try {
			setNativeTraps("applesoft", true);
			stepInstruction();
			expect(regs.getUint16(REG_PC_OFFSET, true)).not.toBe(RETURN);
		} finally {
			bus.lcReadRam = false;
		}
	});
});
