// The profiler: where the cycles go. Off by default; when on, the CPU adds each instruction's cycles to its address
// (physical: bank << 16 | pc) and to the current "line" of the machine's BASIC (a word in memory, `setProfileLine`:
// Applesoft's CURLIN), read before the instruction.

/** What `readProfile` returns: the addresses and lines that took cycles, each with its cycles. */
export type ProfileSnapshot = {
	enabled: boolean;
	/** Cycles recorded since it was enabled or cleared. */
	total: number;
	/** The line word's address (-1: none, `lines` empty). */
	lineAddress: number;
	addresses: Uint32Array;
	addressCycles: Float64Array;
	lines: Uint32Array;
	lineCycles: Float64Array;
};

// Bank 0 in a table (most of the time spent), the other banks in a map
const mainCycles = new Float64Array(0x10000);
const bankedCycles = new Map<number, number>();
const lineCycles = new Float64Array(0x10000);
let total = 0;
let lineAddress = -1;
export let profilerOn = false;

/** The word the cycles are grouped by too (a BASIC's current line number), -1 for none. */
export function setProfileLine(address: number | undefined) {
	lineAddress = address === undefined ? -1 : address & 0xffff;
}
export const getProfileLine = () => lineAddress;

/** On: starts recording (`clear` first, by default). Off: stops, keeps what was recorded. */
export function setProfiler(enabled: boolean, clear = true) {
	if (enabled && clear) clearProfile();
	profilerOn = enabled;
}

export function clearProfile() {
	mainCycles.fill(0);
	bankedCycles.clear();
	lineCycles.fill(0);
	total = 0;
}

/** Called by the CPU after an instruction at `address` (physical) ran on `line` (check `profilerOn` first). */
export function recordCycles(address: number, line: number, cycles: number) {
	if (address <= 0xffff) mainCycles[address]! += cycles;
	else bankedCycles.set(address, (bankedCycles.get(address) ?? 0) + cycles);
	if (lineAddress >= 0) lineCycles[line]! += cycles;
	total += cycles;
}

/** What was recorded: only the addresses and lines with cycles. */
export function readProfile(): ProfileSnapshot {
	const addresses: number[] = [];
	const addressCycles: number[] = [];
	for (let a = 0; a < 0x10000; a++) {
		const c = mainCycles[a]!;
		if (c) {
			addresses.push(a);
			addressCycles.push(c);
		}
	}
	for (const [a, c] of bankedCycles) {
		addresses.push(a);
		addressCycles.push(c);
	}
	const lines: number[] = [];
	const cyclesByLine: number[] = [];
	if (lineAddress >= 0)
		for (let l = 0; l < 0x10000; l++) {
			const c = lineCycles[l]!;
			if (c) {
				lines.push(l);
				cyclesByLine.push(c);
			}
		}
	return {
		enabled: profilerOn,
		total,
		lineAddress,
		addresses: Uint32Array.from(addresses),
		addressCycles: Float64Array.from(addressCycles),
		lines: Uint32Array.from(lines),
		lineCycles: Float64Array.from(cyclesByLine),
	};
}
