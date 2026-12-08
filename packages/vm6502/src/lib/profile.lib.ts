import { useSymbols } from "@/composables/useSymbols";
import { toHex } from "@/lib/hex.utils";
import type { ProfileSnapshot } from "@/virtualmachine/cpu/profiler";
import type { VirtualMachine } from "@/virtualmachine/virtualmachine.class";

/** How far back from an address its routine's label is looked for: further, the address is grouped by its page. */
const ROUTINE_LOOKBACK = 256;

export type ProfileEntry = { cycles: number; share: number };
export type ProfileLine = ProfileEntry & { line: number | "direct" };
export type ProfileRoutine = ProfileEntry & { name: string; address: number };
export type ProfileAddress = ProfileEntry & { address: number; label?: string };
export type ProfileRegion = ProfileEntry & { name: string };
export type ProfileRegionDef = { name: string; start: number; end: number };

export type ProfileReport = {
	recording: boolean;
	cycles: number;
	/** At the real machine's clock. */
	seconds: number;
	/** By line of the machine's BASIC, the most cycles first: none when it has no line word. */
	lines: ProfileLine[];
	/** By routine: an address's cycles go to the nearest label at or before it, its page without one. */
	routines: ProfileRoutine[];
	/** The busiest instructions. */
	addresses: ProfileAddress[];
	/** By the machine's regions (all of them with cycles, the most first): none when it has none. */
	regions: ProfileRegion[];
};

/** What the report needs from the VM: the label at an address (physical: bank << 16 | pc), its size if it has one. */
export type ProfileLabels = (address: number) => { label: string; size?: number } | undefined;

const byCycles = (a: ProfileEntry, b: ProfileEntry) => b.cycles - a.cycles;

/**
 * The profiler's snapshot as lines, routines and addresses, each list cut to `limit` (the most cycles first).
 * `mhz`: the real machine's clock, for the time.
 */
export function buildProfileReport(
	snapshot: ProfileSnapshot,
	labelOf: ProfileLabels,
	{ mhz = 1, limit = 15, regions = [] }: { mhz?: number; limit?: number; regions?: ProfileRegionDef[] } = {},
): ProfileReport {
	const total = snapshot.total;
	const share = (cycles: number) => (total ? cycles / total : 0);

	// Applesoft's direct mode: CURLIN's high byte $FF. Lumped together.
	const lineMap = new Map<number | "direct", number>();
	for (let i = 0; i < snapshot.lines.length; i++) {
		const line = snapshot.lines[i]!;
		const key = line >= 0xff00 ? "direct" : line;
		lineMap.set(key, (lineMap.get(key) ?? 0) + snapshot.lineCycles[i]!);
	}
	const lines = [...lineMap].map(([line, cycles]) => ({ line, cycles, share: share(cycles) })).sort(byCycles);

	const regionMap = new Map<string, number>();
	const regionOf = (address: number) =>
		address > 0xffff ? "aux" : (regions.find((r) => address >= r.start && address <= r.end)?.name ?? "other");

	const routineMap = new Map<string, ProfileRoutine>();
	const addresses: ProfileAddress[] = [];
	for (let i = 0; i < snapshot.addresses.length; i++) {
		const address = snapshot.addresses[i]!;
		const cycles = snapshot.addressCycles[i]!;
		const routine = routineOf(address, labelOf);
		const entry = routineMap.get(routine.name);
		if (entry) entry.cycles += cycles;
		else routineMap.set(routine.name, { ...routine, cycles, share: 0 });
		if (regions.length) {
			const region = regionOf(address);
			regionMap.set(region, (regionMap.get(region) ?? 0) + cycles);
		}
		const label = labelOf(address)?.label;
		addresses.push({ address, ...(label && { label }), cycles, share: share(cycles) });
	}
	const routines = [...routineMap.values()].map((r) => ({ ...r, share: share(r.cycles) })).sort(byCycles);

	return {
		recording: snapshot.enabled,
		cycles: total,
		seconds: total / (mhz * 1_000_000),
		lines: lines.slice(0, limit),
		routines: routines.slice(0, limit),
		addresses: addresses.sort(byCycles).slice(0, limit),
		regions: [...regionMap].map(([name, cycles]) => ({ name, cycles, share: share(cycles) })).sort(byCycles),
	};
}

/**
 * The nearest label at or before `address` (same bank, within ROUTINE_LOOKBACK), else its page: `$C3xx`. A sized
 * label (a range: INPUTBUF) that ends before the address stops the search.
 */
function routineOf(address: number, labelOf: ProfileLabels): { name: string; address: number } {
	const bank = address & ~0xffff;
	const pc = address & 0xffff;
	for (let i = 0; i <= ROUTINE_LOOKBACK && pc - i >= 0; i++) {
		const symbol = labelOf(bank | (pc - i));
		if (!symbol) continue;
		if (symbol.size !== undefined && i >= symbol.size) break;
		return { name: symbol.label, address: bank | (pc - i) };
	}
	const page = bank | (pc & 0xff00);
	return { name: `$${formatAddress(page).slice(0, -2)}xx`, address: page };
}

/** $1234, or $01:1234 in a bank. */
export const formatAddress = (address: number) =>
	address > 0xffff ? `${toHex(address >> 16, 2)}:${toHex(address & 0xffff, 4)}` : toHex(address, 4);

/** The labels of the profiled addresses: their scope as the machine maps them now (aux in another bank). */
export function profileLabels(vm: VirtualMachine): ProfileLabels {
	const { getSymbolForAddress } = useSymbols();
	const cache = new Map<number, ReturnType<ProfileLabels>>();
	return (address) => {
		if (cache.has(address)) return cache.get(address);
		const pc = address & 0xffff;
		const scope = address > 0xffff ? "aux" : vm.getScope(pc);
		const symbol = getSymbolForAddress(pc, scope);
		const found = symbol && { label: symbol.label, ...(symbol.size !== undefined && { size: symbol.size }) };
		cache.set(address, found);
		return found;
	};
}

/** The machine's real clock (MHz), for the time from the cycles. */
export const machineClock = (vm: VirtualMachine) => vm.machineConfig.clockMhz ?? 1;

/** The report as the machine has it: its clock, its regions. */
export const machineReportOptions = (vm: VirtualMachine) => ({
	mhz: machineClock(vm),
	regions: vm.machineConfig.profileRegions ?? [],
});
