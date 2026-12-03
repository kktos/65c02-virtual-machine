import { inject, onScopeDispose, type Ref, ref, watch } from "vue";
import { debugOverridesKey, registerDebugOverrides, savedDebugOverrides } from "@/lib/debug-overrides.lib";
import type { DebugGroup, DebugOption } from "@/types/machine.interface";
import type { VirtualMachine } from "@/virtualmachine/virtualmachine.class";
import { useMachine } from "./useMachine";

/** The value an option has when the user hasn't touched it */
export function defaultValueOf(opt: DebugOption): unknown {
	if (opt.defaultValue !== undefined) return opt.defaultValue;
	if (opt.type === "select" && opt.options?.length) return opt.options[0]?.value;
	if (opt.type === "boolean") return false;
	return undefined;
}

/** The numbers kept within their option's min / max (the range may have changed since: another canvas size) */
function clampToRange(values: Record<string, unknown>, groups: DebugGroup[]) {
	const clamped = { ...values };
	for (const group of groups)
		for (const row of group.rows)
			for (const opt of row) {
				const value = clamped[opt.id];
				if (typeof value !== "number" || !Number.isFinite(value)) continue;
				clamped[opt.id] = Math.min(opt.max ?? Infinity, Math.max(opt.min ?? -Infinity, value));
			}
	return clamped;
}

/**
 * The machine's debug options for one category (memory, video...) and the user's current values.
 * Values start at their defaults, then saved values (see saveOptions) are applied on top.
 * Must be called from a component setup (it injects the vm).
 */
export function useDebugOptions(category: string) {
	const vm = inject<Ref<VirtualMachine>>("vm");
	const { monitor } = useMachine();
	const debugOptions = ref<DebugGroup[]>([]);
	const debugOverrides = ref<Record<string, unknown>>({});
	const defaults = ref<Record<string, unknown>>({});

	// A command (the //e's VIEW) changes them too
	onScopeDispose(registerDebugOverrides(category, debugOverrides));

	// Saved for each machine
	const machineName = () => vm?.value?.machineConfig.name;
	const savedValues = () => {
		const machine = machineName();
		return machine ? savedDebugOverrides(machine, category) : {};
	};

	/** Persists the values of the options flagged `savable` (those not shown now, of another output, are kept) */
	const saveOptions = () => {
		const machine = machineName();
		if (!machine) return;
		const valuesToSave = savedValues();
		for (const group of debugOptions.value)
			for (const row of group.rows)
				for (const opt of row)
					if (opt.savable && debugOverrides.value[opt.id] !== undefined)
						valuesToSave[opt.id] = debugOverrides.value[opt.id];
		localStorage.setItem(debugOverridesKey(machine, category), JSON.stringify(valuesToSave));
	};

	const resetOptions = () => {
		debugOverrides.value = { ...defaults.value };
	};

	// A new VM: its options at their defaults, the saved values on top. The monitor plugged into another output (its
	// own options, see VirtualMachine.getDebugOptions): the options still there keep their values, the others go, the
	// new ones come with their saved values.
	watch(
		[() => vm?.value, monitor],
		async ([newVm], [oldVm]) => {
			if (!newVm) return;
			await newVm.ready;
			debugOptions.value = newVm.getDebugOptions().filter((grp) => grp.category === category);

			const values: Record<string, unknown> = {};
			for (const group of debugOptions.value)
				for (const row of group.rows) for (const opt of row) values[opt.id] = defaultValueOf(opt);
			defaults.value = values;

			const saved = clampToRange(savedValues(), debugOptions.value);
			if (newVm !== oldVm) {
				debugOverrides.value = { ...values, ...saved };
				return;
			}
			const shown = (entries: Record<string, unknown>) => Object.entries(entries).filter(([id]) => id in values);
			debugOverrides.value = {
				...values,
				...Object.fromEntries(shown(saved)),
				...Object.fromEntries(shown(debugOverrides.value)),
			};
		},
		{ immediate: true },
	);

	return { debugOptions, debugOverrides, defaults, saveOptions, resetOptions };
}
