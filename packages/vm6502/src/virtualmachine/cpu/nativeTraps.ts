/*
 * Native traps: routines of a ROM run in JS instead of on the CPU. On a trapped address, before the instruction
 * there, the CPU calls the trap: it does what the routine does (memory, registers, stack) and says where the CPU
 * goes on (`pc`), usually where the routine returns to; or it declines (the bank holds something else, a case it
 * doesn't cover) and the CPU runs the code there as usual.
 *
 * A machine declares its sets (MachineConfig.nativeTraps: a module, its export, the scope its traps need), loaded by
 * the worker (loaders/nativeTraps.loader.ts), off until turned on (`setNativeTraps`). Breakpoints in the
 * routine and the instruction trace don't see what a trap does; read / write breakpoints don't fire on its
 * accesses. The cycles it charges are its own estimate.
 */

/** What a trap works on: the CPU's registers (in, then out) and memory as the CPU sees it. */
export type NativeTrapContext = {
	a: number;
	x: number;
	y: number;
	/** status register */
	p: number;
	sp: number;
	/** where the CPU goes on: set by the trap when it handles the call */
	pc: number;
	read(address: number): number;
	write(address: number, value: number): void;
};

/** The cycles charged, or false: declined, the CPU runs the code. */
export type NativeTrap = (ctx: NativeTrapContext) => number | false;

/** The bus's traps, by name (a set the user turns on or off). */
export type NativeTrapSet = { name: string; traps: Map<number, NativeTrap> };

// Fast check per instruction, as the breakpoints: a trap at this address?
export const nativeTrapMap = new Uint8Array(65536);
export const nativeTraps: (NativeTrap | undefined)[] = Array.from({ length: 65536 });
export let nativeTrapsOn = false;

let available: NativeTrapSet[] = [];
const enabled = new Set<string>();

/** The bus's trap sets (all off). */
export function setNativeTrapSets(sets: NativeTrapSet[]) {
	available = sets;
	enabled.clear();
	rebuild();
}

/** Turns a set on or off: the names of the sets on, or an error for an unknown one. */
export function setNativeTraps(name: string, on: boolean): string[] {
	const set = available.find((s) => s.name.toLowerCase() === name.toLowerCase());
	if (!set)
		throw new Error(
			`No native traps '${name}' on this machine (${available.map((s) => s.name).join(", ") || "none"}).`,
		);
	if (on) enabled.add(set.name);
	else enabled.delete(set.name);
	rebuild();
	return [...enabled];
}

export const nativeTrapSets = () => available.map((s) => ({ name: s.name, on: enabled.has(s.name) }));

function rebuild() {
	nativeTrapMap.fill(0);
	nativeTraps.fill(undefined);
	for (const set of available) {
		if (!enabled.has(set.name)) continue;
		for (const [address, trap] of set.traps) {
			nativeTrapMap[address] = 1;
			nativeTraps[address] = trap;
		}
	}
	nativeTrapsOn = enabled.size > 0;
}
