// The panels of the slot cards and the devices (`SlotCardType.panel`, `DeviceConfig.panel`): their Vue components,
// loaded when shown, and what they show, the card's or the device's `info()` asked of the worker.

import { type Component, defineAsyncComponent, inject, onUnmounted, type Ref, shallowRef, watch } from "vue";
import type { PanelTarget } from "@/types/panel.interface";
import type { VirtualMachine } from "@/virtualmachine/virtualmachine.class";

// Vite-specific way to handle dynamic imports (the main thread only: the worker never loads a panel)
const panelModules = import.meta.glob<{ default: Component }>("../machines/**/*.panel.vue");
const BASE_PATH = "../machines";

const components = new Map<string, Component>();

/** The component of the panel at `path` (relative to `src/machines`, without `.vue`), undefined when there is none. */
export function panelComponent(path: string): Component | undefined {
	const loader = panelModules[`${BASE_PATH}/${path}.vue`];
	if (!loader) {
		console.error(`No panel component at ${BASE_PATH}/${path}.vue (it must be a *.panel.vue)`);
		return undefined;
	}
	let component = components.get(path);
	if (!component) {
		component = defineAsyncComponent(loader);
		components.set(path, component);
	}
	return component;
}

/**
 * In a panel: the `info()` of its card or device (`T` its shape), refreshed every `interval` ms while it is shown
 * (null when there is none). `loaded`: the first answer came; `error`: why the last ask failed.
 */
export function useCardPanel<T>(target: PanelTarget, interval = 250) {
	const vm = inject<Ref<VirtualMachine>>("vm");
	const info = shallowRef<T | null>(null);
	const loaded = shallowRef(false);
	const error = shallowRef<string>();

	const refresh = async () => {
		if (!vm?.value) return;
		try {
			info.value = await vm.value.getPanelInfo<T>(target);
			loaded.value = true;
			error.value = undefined;
		} catch (e) {
			error.value = e instanceof Error ? e.message : String(e);
		}
	};

	let poll: number | undefined;
	watch(
		() => vm?.value,
		async (newVm) => {
			window.clearInterval(poll);
			info.value = null;
			loaded.value = false;
			if (!newVm) return;
			await newVm.ready;
			await refresh();
			poll = window.setInterval(refresh, interval);
		},
		{ immediate: true },
	);
	onUnmounted(() => window.clearInterval(poll));

	/** Its panel's action `name` (the card's or the device's `action()`), then what it shows asked again */
	const action = async (name: string, value?: unknown) => {
		if (!vm?.value) return;
		try {
			await vm.value.panelAction(target, name, value);
		} catch (e) {
			error.value = e instanceof Error ? e.message : String(e);
		}
		await refresh();
	};

	return { info, loaded, error, refresh, action };
}
