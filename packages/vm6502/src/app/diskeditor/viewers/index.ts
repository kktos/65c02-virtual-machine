// The disk editor's viewers: how the bytes of a file / sector / block are shown. A machine's config lists the ones
// that make sense for it (`disk.viewers`: no HGR on a PET); of those, a file shows the ones its type fits (its
// format says: `DiskFile.viewers`, a BASIC program its listing), and opens in the one it fits best. The hex dump is
// always there.
//
// A viewer is a component taking { bytes, base, skip, raw }: base, where the bytes load (a file's load address,
// the boot code's $0800); skip, data bytes before the code; raw, the bytes are raw sectors / blocks stepped
// through (not a file). `span`: the bytes it wants from the raw sectors / blocks, from the one shown (a picture's
// 8K); without, the sector / block alone. `fileOnly`: a file's bytes only, not raw sectors / blocks (a listing).

import { type Component, computed } from "vue";
import { useDiskEditor } from "@/composables/useDiskEditor";
import { currentViewer, HEX_VIEWER, shownViewers } from "@/lib/disk/diskViewers.utils";
import { HGR_SIZE } from "@/lib/disk/hgrImage.utils";
import DiskApplesoftView from "./DiskApplesoftView.vue";
import DiskDisasmView from "./DiskDisasmView.vue";
import DiskHexDump from "./DiskHexDump.vue";
import DiskHgrView from "./DiskHgrView.vue";

export type DiskViewerDef = {
	id: string;
	label: string;
	title: string;
	component: Component;
	span?: number;
	fileOnly?: boolean;
};

export { HEX_VIEWER };

export const DISK_VIEWERS: DiskViewerDef[] = [
	{ id: HEX_VIEWER, label: "Hex", title: "Hex + text dump", component: DiskHexDump },
	{
		id: "applesoft",
		label: "BASIC",
		title: "Applesoft BASIC listing",
		component: DiskApplesoftView,
		fileOnly: true,
	},
	{
		id: "hgr",
		label: "HGR",
		title: "As an Apple II HGR picture (hi-res page, 8K)",
		component: DiskHgrView,
		span: HGR_SIZE,
	},
	{ id: "disasm", label: "Disasm", title: "65C02 disassembly, from the load address", component: DiskDisasmView },
];

/** The viewers of a machine, in its config's order: the hex dump first if the config doesn't place it */
export function machineViewers(ids: readonly string[]): DiskViewerDef[] {
	const list = ids.includes(HEX_VIEWER) ? ids : [HEX_VIEWER, ...ids];
	return list.flatMap((id) => DISK_VIEWERS.find((v) => v.id === id) ?? []);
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
