import { computed, ref } from "vue";

export interface WindowInstance {
	open: (options?: { x?: number; y?: number; width?: number; height?: number }) => void;
	close: () => void;
	toggle: () => void;
	/** Back to its default position and size (open if it opens by default) */
	reset: () => void;
	/** Reactive: reads the window's open state */
	isOpen: () => boolean;
	/** Where it is on screen: null while closed */
	rect: () => DOMRect | null;
	title: string;
}

const windows = ref(new Map<string, WindowInstance>());
const globalZIndex = ref(50);
const activeWindowId = ref<string | null>(null);

export function useFloatingWindows() {
	const register = (id: string, instance: WindowInstance) => {
		windows.value.set(id, instance);
	};

	const unregister = (id: string) => {
		windows.value.delete(id);
	};

	const setActiveWindow = (id: string | null) => {
		activeWindowId.value = id;
	};

	const open = (id: string) => {
		const instance = windows.value.get(id);
		if (instance) instance.open();
	};

	const close = (id: string) => {
		const instance = windows.value.get(id);
		if (instance) instance.close();
	};

	const toggle = (id: string) => {
		const instance = windows.value.get(id);
		if (instance) instance.toggle();
	};

	const reset = (id: string) => {
		windows.value.get(id)?.reset();
	};

	/** Reactive: false while the window is closed or not mounted */
	const isOpen = (id: string) => windows.value.get(id)?.isOpen() ?? false;

	/** Where the open windows other than `id` are on screen */
	const otherWindowRects = (id: string) =>
		Array.from(windows.value.entries()).flatMap(([otherId, instance]) => {
			const rect = otherId === id ? null : instance.rect();
			return rect ? [rect] : [];
		});

	const availableWindows = computed(() => {
		return Array.from(windows.value.entries()).map(([id, instance]) => ({
			id,
			title: instance.title,
		}));
	});

	const nextZIndex = () => {
		globalZIndex.value++;
		return globalZIndex.value;
	};

	// Transient overlays (popovers…) are portalled to <body>; they must sit above every floating window.
	const overlayZIndex = computed(() => globalZIndex.value + 1);

	return {
		overlayZIndex,
		register,
		unregister,
		open,
		close,
		toggle,
		reset,
		isOpen,
		otherWindowRects,
		availableWindows,
		activeWindowId,
		setActiveWindow,
		nextZIndex,
	};
}
