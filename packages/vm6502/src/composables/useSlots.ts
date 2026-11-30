// The cards the user put in a machine's slots (MachineConfig.slots), kept in localStorage by machine name.
// A change takes effect at the next power on: setSlotLayout then loadMachine().
// And the output the monitor is plugged into (VirtualMachine.setMonitor), live.

import { applySlotChanges, resolveSlotLayout, sameVideoOutputs } from "@/lib/slots.lib";
import type { MachineConfig, SlotLayout } from "@/types/machine.interface";

const STORAGE_KEY = "vm6502_slots";
const MONITOR_STORAGE_KEY = "vm6502_monitor";

function readAll<T>(key = STORAGE_KEY): Record<string, T> {
	try {
		const saved = JSON.parse(localStorage.getItem(key) ?? "{}");
		return saved && typeof saved === "object" ? saved : {};
	} catch {
		return {};
	}
}

/** What `machine` is built with: the user's layout (what it can't take dropped), else its default. Undefined: no slots. */
export function slotLayoutFor(machine: MachineConfig): SlotLayout | undefined {
	if (!machine.slots?.count) return undefined;
	return resolveSlotLayout(machine.slots, readAll<SlotLayout>()[machine.name]);
}

/** Saves `layout` as the user's for `machine` (undefined: back to its default). Throws on what it can't take. */
export function setSlotLayout(machine: MachineConfig, layout: SlotLayout | undefined) {
	if (!machine.slots?.count) throw new Error(`${machine.name} has no slots`);
	const all = readAll<SlotLayout>();
	const previous = slotLayoutFor(machine);
	if (layout) all[machine.name] = applySlotChanges(machine.slots, {}, layout);
	else delete all[machine.name];
	localStorage.setItem(STORAGE_KEY, JSON.stringify(all));
	// Video cards plugged in or out: the monitor's cable is moved too (to the first card's, see resolveMonitor)
	if (!sameVideoOutputs(machine.slots, previous, slotLayoutFor(machine))) setMonitorFor(machine, undefined);
}

/** The output the user plugged `machine`'s monitor into (0: the machine's own, n: slot n), undefined: none chosen. */
export function monitorFor(machine: MachineConfig): number | undefined {
	const output = readAll<number>(MONITOR_STORAGE_KEY)[machine.name];
	return typeof output === "number" ? output : undefined;
}

/** Saves the output `machine`'s monitor is plugged into (undefined: back to the default). */
export function setMonitorFor(machine: MachineConfig, output: number | undefined) {
	const all = readAll<number>(MONITOR_STORAGE_KEY);
	if (output === undefined) delete all[machine.name];
	else all[machine.name] = output;
	localStorage.setItem(MONITOR_STORAGE_KEY, JSON.stringify(all));
}
