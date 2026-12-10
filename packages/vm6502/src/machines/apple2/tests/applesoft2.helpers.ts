// Shared by the Applesoft2 runtime's tests: the runtime built with tsasm, a headless //e booted to the BASIC prompt.
import { vi } from "vitest";
import { parseHexData } from "@/lib/array.utils";
import { initCPU, setRunning, stepInstruction } from "@/virtualmachine/cpu/cpu.65c02";
import { MEMORY_OFFSET, REG_PC_OFFSET, STACK_METADATA_OFFSET } from "@/virtualmachine/cpu/shared-memory";
import { AppleBus } from "../apple.bus";
import { apple2e } from "../apple.machine";

// Node's modules, whose types the app's tsconfig leaves out (as in the benches)
declare const process: {
	getBuiltinModule(id: "node:fs"): { readFileSync(path: string): Uint8Array };
	getBuiltinModule(id: "node:child_process"): {
		execFileSync(file: string, args: string[], options: { cwd?: string; stdio: "ignore" }): unknown;
	};
};
export const { readFileSync } = process.getBuiltinModule("node:fs");
export const { execFileSync } = process.getBuiltinModule("node:child_process");
export const project = new URL("../applesoft2/", import.meta.url).pathname;
export const RUNTIME = 0x6000;
export const PROGRAM = 0xa000;
export const DRIVER = 0x300;
export const SPIN = DRIVER + 7; // where the driver waits once the runtime has returned
export const KEYIN_LOOP = 0xc28b;

export const hasTsasm = (() => {
	try {
		execFileSync("tsasm", ["--help"], { stdio: "ignore" });
		return true;
	} catch {
		return false;
	}
})();

export type Machine = { bus: AppleBus; regs: DataView };
export const pc = (m: Machine) => m.regs.getUint16(REG_PC_OFFSET, true);

export const boot = (): Machine => {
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

export const runUntil = (m: Machine, until: () => boolean, maxSteps = 5_000_000) => {
	for (let i = 0; i < maxSteps; i++) {
		if (until()) return;
		if (m.bus.readPhysical(pc(m)) === 0x00) throw new Error(`BRK at $${pc(m).toString(16)}`);
		stepInstruction();
	}
	throw new Error(`not reached (PC=$${pc(m).toString(16)})`);
};

/** Builds the runtime (tsasm) and returns its bytes. */
export const buildRuntime = (): Uint8Array => {
	execFileSync("tsasm", ["applesoft2.yaml"], { cwd: project, stdio: "ignore" });
	return new Uint8Array(readFileSync(`${project}build/runtime.bin`));
};

/** The runtime's labels, from its symbol file. */
export const runtimeSymbols = (): Record<string, number> => {
	const text = new TextDecoder().decode(readFileSync(`${project}build/runtime.sym`));
	const symbols: Record<string, number> = {};
	for (const m of text.matchAll(/^\s+(\w+): label number = \$([0-9A-F]+)/gm))
		symbols[m[1]!] = Number.parseInt(m[2]!, 16);
	return symbols;
};
