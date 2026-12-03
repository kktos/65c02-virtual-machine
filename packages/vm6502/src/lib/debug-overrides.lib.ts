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

/** Where the panel saves the category's values for that machine (each machine has its own) */
export const debugOverridesKey = (machine: string, category: string) => `debug-options-${machine}-${category}`;

/**
 * The category's values saved by its panel for that machine (`useDebugOptions` saveOptions), {} if none. Not saved
 * for it yet: those saved for all machines, before they had their own.
 */
export function savedDebugOverrides(machine: string, category: string): Values {
	try {
		const saved =
			localStorage.getItem(debugOverridesKey(machine, category)) ??
			localStorage.getItem(`debug-options-${category}`);
		return saved ? JSON.parse(saved) : {};
	} catch (e) {
		console.error(`Failed to load ${category} options`, e);
		return {};
	}
}

/**
 * The canvas size the user asked for that machine in the video options (Canvas Size: Custom), undefined for Auto. The
 * machine gets it when built: its video buffer is allocated once, so a change takes effect at the next machine reboot.
 */
export function savedCanvasSize(machine: string): { width: number; height: number } | undefined {
	const { canvasSize, customWidth, customHeight } = savedDebugOverrides(machine, "video");
	if (canvasSize !== "CUSTOM") return undefined;
	const size = (value: unknown) => (typeof value === "number" && Number.isFinite(value) ? Math.round(value) : 0);
	return { width: size(customWidth), height: size(customHeight) };
}
