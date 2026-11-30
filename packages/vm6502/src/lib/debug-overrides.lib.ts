// The debug options' values of each category (video, memory…), as their panel holds them (useDebugOptions): a
// command changes them there, so the panel shows the change and sends it to the machine as if chosen in it.

import type { Ref } from "vue";

type Values = Record<string, unknown>;

const live = new Map<string, Ref<Values>>();

/** The panel's values for that category, from now on. Returns what unregisters them (the panel gone). */
export function registerDebugOverrides(category: string, values: Ref<Values>): () => void {
	live.set(category, values);
	return () => {
		if (live.get(category) === values) live.delete(category);
	};
}

/** The category's values now, undefined without a panel for it */
export function getDebugOverrides(category: string): Values | undefined {
	return live.get(category)?.value;
}

/** Changes some of the category's values (the others kept). False without a panel for it. */
export function updateDebugOverrides(category: string, values: Values): boolean {
	const current = live.get(category);
	if (!current) return false;
	current.value = { ...current.value, ...values };
	return true;
}
