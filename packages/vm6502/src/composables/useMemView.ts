import { ref } from "vue";
import { disposeAddressHistory } from "./useAddressHistory";

/** A range of memory a viewer marks (what was picked on the screen), linear addresses */
export interface MemRange {
	start: number;
	length: number;
}

interface Viewer {
	id: number;
	address?: number;
	/** Not saved with the layout */
	highlight?: MemRange;
}

/** Each viewer (pane) has its own jump history */
export const memViewerHistoryName = (id: number) => `memory-${id}`;

const STORAGE_KEY = "memory-viewers-layout";
const activeViewerId = ref(0);
const nextId = ref(1);
const viewers = ref<Viewer[]>([{ id: 0 }]);

const saveLayout = () => {
	localStorage.setItem(STORAGE_KEY, JSON.stringify(viewers.value.map(({ highlight: _, ...viewer }) => viewer)));
};

const loadLayout = () => {
	const stored = localStorage.getItem(STORAGE_KEY);
	if (stored) {
		try {
			const loaded: Viewer[] = JSON.parse(stored);
			if (Array.isArray(loaded) && loaded.length > 0) viewers.value = loaded;
			const maxId = loaded.reduce((max, v) => Math.max(max, v.id), 0);
			nextId.value = maxId + 1;
			if (!viewers.value.some((v) => v.id === activeViewerId.value))
				activeViewerId.value = viewers.value[0]?.id ?? 0;
		} catch (e) {
			console.error("Failed to load memory viewers layout", e);
		}
	}
};

const updateViewerAddress = (index: number, address: number) => {
	if (viewers.value[index]) {
		viewers.value[index].address = address;
		saveLayout();
	}
};

const addViewer = (index: number, currentAddress?: number) => {
	viewers.value.splice(index + 1, 0, {
		id: nextId.value++,
		address: currentAddress,
	});
	saveLayout();
};

const removeViewer = (index: number) => {
	const removedId = viewers.value[index]?.id;
	viewers.value.splice(index, 1);
	if (removedId !== undefined) disposeAddressHistory(memViewerHistoryName(removedId));
	if (removedId === activeViewerId.value) activeViewerId.value = viewers.value[0]?.id ?? 0;
	saveLayout();
};

/**
 * Shows `length` bytes at `address`, marked: in the active viewer, or in a new one opened below it (and made
 * active). Through the viewer's address, not a navigation event: the viewer may not be mounted (an inactive tab).
 */
const showRange = (address: number, length: number, inNewViewer = false) => {
	const highlight = { start: address, length };
	const index = viewers.value.findIndex((v) => v.id === activeViewerId.value);
	if (inNewViewer || index < 0) {
		const id = nextId.value++;
		viewers.value.splice(index + 1, 0, { id, address, highlight });
		activeViewerId.value = id;
	} else {
		const viewer = viewers.value[index] as Viewer;
		viewer.address = address;
		viewer.highlight = highlight;
	}
	saveLayout();
};

export function useMemView() {
	return {
		activeViewerId,
		viewers,
		loadLayout,
		updateViewerAddress,
		addViewer,
		removeViewer,
		showRange,
	};
}
