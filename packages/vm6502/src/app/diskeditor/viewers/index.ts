// The disk editor's viewers: how the bytes of a file / sector / block are shown. A machine's config lists the ones
// that make sense for it (`disk.viewers`): the editor's own by id (the hex dump, the text, the disassembly), and its own as
// objects whose component lives with the machine (`src/machines/<machine>/**/*.viewer.vue`, loaded when shown: the
// Apple II's BASIC listing and HGR picture). Of those, a file shows the ones its type fits (its format says:
// `DiskFile.viewers`, a BASIC program its listing), and opens in the one it fits best. The hex dump is always there.
//
// A viewer is a component taking { bytes, base, skip, raw }: base, where the bytes load (a file's load address,
// the boot code's $0800); skip, data bytes before the code; raw, the bytes are raw sectors / blocks stepped
// through (not a file). `span`: the bytes it wants from the raw sectors / blocks, from the one shown (a picture's
// 8K); without, the sector / block alone. `fileOnly`: a file's bytes only, not raw sectors / blocks (a listing).

import { type Component, computed, defineAsyncComponent } from "vue";
import { useDiskEditor } from "@/composables/useDiskEditor";
import { currentViewer, HEX_VIEWER, shownViewers } from "@/lib/disk/diskViewers.utils";
import type { MachineDiskViewer } from "@/types/machine.interface";
import DiskDisasmView from "./DiskDisasmView.vue";
import DiskHexDump from "./DiskHexDump.vue";
import DiskTextView from "./DiskTextView.vue";

export type DiskViewerDef = {
	id: string;
	label: string;
	title: string;
	component: Component;
	span?: number;
	fileOnly?: boolean;
};

export { HEX_VIEWER };

/** The editor's own viewers, for any machine: a machine's config names them by id */
export const DISK_VIEWERS: DiskViewerDef[] = [
	{ id: HEX_VIEWER, label: "Hex", title: "Hex + text dump", component: DiskHexDump },
	{ id: "text", label: "Text", title: "As text: its lines, in the disk's charset", component: DiskTextView },
	{ id: "disasm", label: "Disasm", title: "65C02 disassembly, from the load address", component: DiskDisasmView },
];

// Vite-specific way to handle dynamic imports: the machines' viewers, each its own chunk
const viewerModules = import.meta.glob<{ default: Component }>("../../../machines/**/*.viewer.vue");
const BASE_PATH = "../../../machines";
const components = new Map<string, Component>();

/** The component of a machine's viewer at `path` (relative to `src/machines`, without `.vue`) */
function viewerComponent(path: string): Component | undefined {
	const loader = viewerModules[`${BASE_PATH}/${path}.vue`];
	if (!loader) {
		console.error(`No disk viewer component at ${BASE_PATH}/${path}.vue (it must be a *.viewer.vue)`);
		return undefined;
	}
	let component = components.get(path);
	if (!component) {
		component = defineAsyncComponent(loader);
		components.set(path, component);
	}
	return component;
}

const machineViewer = (entry: string | MachineDiskViewer): DiskViewerDef[] => {
	if (typeof entry === "string") return DISK_VIEWERS.filter((v) => v.id === entry);
	const { path, ...def } = entry;
	const component = viewerComponent(path);
	return component ? [{ ...def, component }] : [];
};

/** The viewers of a machine, in its config's order: the hex dump first if the config doesn't place it */
export function machineViewers(entries: readonly (string | MachineDiskViewer)[]): DiskViewerDef[] {
	const list = entries.includes(HEX_VIEWER) ? entries : [HEX_VIEWER, ...entries];
	return list.flatMap(machineViewer);
}

/**
 * The viewers shown (the machine's the file fits), the one shown (the one picked, else the one the file fits
 * best), and picking one
 */
export function useMachineViewers() {
	const { viewers, viewer, viewerOver, fileViewers, view } = useDiskEditor();
	const shown = computed(() =>
		shownViewers(machineViewers(viewers.value), fileViewers.value, view.value.kind !== "file"),
	);
	const list = computed(() => shown.value.list);
	const current = computed(() =>
		currentViewer(list.value, shown.value.preferred, { id: viewer.value, over: viewerOver.value }),
	);
	const pick = (id: string) => {
		viewer.value = id;
		viewerOver.value = shown.value.preferred.id;
	};
	return { list, current, pick };
}

export const useCurrentViewer = () => useMachineViewers().current;
