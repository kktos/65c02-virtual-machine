<template>
	<div
		v-if="isOpen"
		ref="floatingWindow"
		:style="floatingWindowStyle"
		class="fixed grid grid-rows-[auto_1fr] border border-gray-700 rounded-lg shadow-2xl z-50 overflow-hidden"
		:class="windowClass"
		@mousedown="bringToFront"
	>
		<!-- Header / Drag Handle -->
		<div
			ref="dragHandle"
			@mousedown="startDrag"
			@dblclick="config.collapsible && toggleCollapsed()"
			class="flex h-6 items-center justify-between pl-2 pr-1 cursor-move select-none shrink-0 transition-colors [&_svg]:h-3.5 [&_svg]:w-3.5"
			:style="headerStyle"
			:class="isFocused ? 'bg-cyan-900/30 border-b-cyan-700' : 'bg-gray-900/70 border-b-gray-700'"
			:title="config.collapsible ? `Drag to move · double-click: ${isCollapsed ? 'unfold' : 'fold'}` : undefined"
			:aria-expanded="config.collapsible ? !isCollapsed : undefined"
		>
			<div class="flex items-center gap-2 text-gray-300">
				<button
					v-if="config.collapsible"
					class="-ml-1 rounded p-0.5 text-gray-400 hover:bg-gray-700 hover:text-cyan-300"
					:title="isCollapsed ? 'Unfold' : 'Fold to the title bar'"
					@mousedown.stop
					@dblclick.stop
					@click="toggleCollapsed"
				>
					<ChevronRight class="h-3.5 w-3.5 transition-transform" :class="{ 'rotate-90': !isCollapsed }" />
				</button>
				<slot name="icon" />
				<span class="text-[11px] font-bold text-gray-200 uppercase tracking-wider">{{ title }}</span>
			</div>
			<div class="flex items-center gap-1">
				<slot name="header-buttons" />
				<button
					v-if="config.closable"
					@mousedown.stop
					@dblclick.stop
					@click="close"
					class="text-gray-400 hover:text-cyan-300 hover:bg-gray-700 rounded p-1 transition-colors"
					title="Close"
				>
					<X class="h-4 w-4" />
				</button>
			</div>
		</div>

		<!-- Content Slot: faded by the opacity setting, its background and blur with it; the title bar stays opaque -->
		<div
			v-show="!isCollapsed"
			class="relative flex flex-col min-h-0 backdrop-blur-sm"
			:class="{ 'overflow-auto': config.contentScrollable }"
			:style="contentStyle"
		>
			<slot />
		</div>

		<!-- Edge Resize Handles (when snappableResize is enabled and snapped) -->
		<div
			v-if="!isCollapsed && config.snappableResize && isSnappedBottom"
			class="absolute -top-1 left-0 right-0 h-2 cursor-row-resize hover:bg-cyan-500/50 transition-colors z-20"
			@mousedown.prevent="startResize('n', $event)"
		></div>
		<div
			v-if="!isCollapsed && config.snappableResize && isSnappedTop"
			class="absolute -bottom-1 left-0 right-0 h-2 cursor-row-resize hover:bg-cyan-500/50 transition-colors z-20"
			@mousedown.prevent="startResize('s', $event)"
		></div>
		<div
			v-if="!isCollapsed && config.snappableResize && isSnappedRight"
			class="absolute top-0 -left-1 bottom-0 w-2 cursor-col-resize hover:bg-cyan-500/50 transition-colors z-20"
			@mousedown.prevent="startResize('w', $event)"
		></div>
		<div
			v-if="!isCollapsed && config.snappableResize && isSnappedLeft"
			class="absolute top-0 -right-1 bottom-0 w-2 cursor-col-resize hover:bg-cyan-500/50 transition-colors z-20"
			@mousedown.prevent="startResize('e', $event)"
		></div>

		<!-- Resize Handle -->
		<div
			v-if="!isCollapsed && config.resizable && (!config.snappableResize || !isAnySnapped)"
			class="absolute bottom-0 right-0 w-4 h-4 cursor-se-resize flex items-end justify-end z-10 text-gray-500 hover:text-cyan-300 transition-colors"
			@mousedown.prevent="startResize('se', $event)"
		>
			<MoveDiagonal class="scale-x-[-1]" />
		</div>
	</div>
</template>

<script lang="ts" setup>
import { ChevronRight, X, MoveDiagonal } from "lucide-vue-next";
import { useElementSize } from "@vueuse/core";
import { computed, nextTick, onMounted, onUnmounted, ref, watch } from "vue";
import { useAppLayout } from "@/composables/useAppLayout";
import { useFloatingWindows } from "@/composables/useFloatingWindows";

const SNAP_THRESHOLD = 20;

export interface FloatingWindowOptions {
	resizable?: boolean;
	contentScrollable?: boolean;
	defaultWidth?: number;
	defaultHeight?: number;
	minWidth?: number;
	minHeight?: number;
	defaultX?: number;
	defaultY?: number;
	snappable?: boolean;
	snappableResize?: boolean;
	closable?: boolean;
	/** Folds to its title bar (a double-click on it, or its chevron); remembered with the rest of its state */
	collapsible?: boolean;
}

const props = defineProps<{
	title: string;
	id: string;
	options?: FloatingWindowOptions;
	windowClass?: string | Record<string, boolean> | (string | Record<string, boolean>)[];
}>();

const defaultOptions: Required<FloatingWindowOptions> = {
	resizable: true,
	contentScrollable: true,
	defaultWidth: 320,
	defaultHeight: 240,
	minWidth: 200,
	minHeight: 150,
	defaultX: 100,
	defaultY: 100,
	snappable: true,
	snappableResize: false,
	closable: true,
	collapsible: false,
};

const config = computed(() => ({ ...defaultOptions, ...props.options }));
const emit = defineEmits<{
	(e: "open"): void;
	(e: "close"): void;
	(e: "resize", size: { width: number; height: number }): void;
}>();

const { register, unregister, nextZIndex, activeWindowId, setActiveWindow } = useFloatingWindows();
const isOpen = ref(false);
/** Folded to the title bar (only with the collapsible option) */
const isCollapsed = ref(false);
const floatingWindow = ref<HTMLElement | null>(null);
const dragHandle = ref<HTMLElement | null>(null);
const { height: headerHeight } = useElementSize(dragHandle, undefined, { box: "border-box" });
/** The height on screen: the title bar's alone when folded (size keeps the unfolded one) */
const shownHeight = computed(() => (isCollapsed.value ? headerHeight.value + 2 : size.value.height));

// State for position and size
const position = ref({ x: config.value.defaultX, y: config.value.defaultY });
const size = ref({ width: config.value.defaultWidth, height: config.value.defaultHeight });
const winSize = ref({ width: window.innerWidth, height: window.innerHeight });
const zIndex = ref(nextZIndex());

const isFocused = computed(() => activeWindowId.value === props.id);

const isSnappedLeft = computed(() => position.value.x <= SNAP_THRESHOLD);
const isSnappedTop = computed(() => position.value.y <= SNAP_THRESHOLD);
const isSnappedRight = computed(
	() => Math.abs(position.value.x + size.value.width - winSize.value.width) <= SNAP_THRESHOLD,
);
const isSnappedBottom = computed(
	() => Math.abs(position.value.y + shownHeight.value - winSize.value.height) <= SNAP_THRESHOLD,
);
const isAnySnapped = computed(
	() => isSnappedLeft.value || isSnappedTop.value || isSnappedRight.value || isSnappedBottom.value,
);

const STORAGE_KEY = computed(() => `floating-window-${props.id}`);

/** The toolbar's opacity setting, the same as the debugger's panels: the content's, not the title bar's */
const { opacity } = useAppLayout();

const floatingWindowStyle = computed(() => ({
	left: `${position.value.x}px`,
	top: `${position.value.y}px`,
	width: `${size.value.width}px`,
	height: isCollapsed.value ? "auto" : `${size.value.height}px`,
	zIndex: zIndex.value,
}));

const contentStyle = computed(() => ({ backgroundColor: "#000000cc", opacity: opacity.value }));

const headerStyle = computed(() => ({
	backgroundColor: isFocused.value ? "var(--titlebar-focused)" : "var(--titlebar)",
}));

const clampToViewport = (options?: { ignoreRight?: boolean; ignoreBottom?: boolean }) => {
	if (!floatingWindow.value) return;

	const winWidth = winSize.value.width;
	const winHeight = winSize.value.height;

	// Ensure window is at least partially visible
	const newX = options?.ignoreRight
		? Math.max(0, position.value.x)
		: Math.min(Math.max(0, position.value.x), winWidth - 50);
	const newY = options?.ignoreBottom
		? Math.max(0, position.value.y)
		: Math.min(Math.max(0, position.value.y), winHeight - 50);

	if (newX !== position.value.x || newY !== position.value.y) position.value = { x: newX, y: newY };
};

const saveState = () => {
	const state = {
		isOpen: isOpen.value,
		isCollapsed: isCollapsed.value,
		position: position.value,
		size: size.value,
	};
	localStorage.setItem(STORAGE_KEY.value, JSON.stringify(state));
};

const loadState = () => {
	const saved = localStorage.getItem(STORAGE_KEY.value);
	if (saved) {
		try {
			const state = JSON.parse(saved);
			if (state.position) position.value = state.position;
			// Never restore a size below the window's minimum (a too-small saved size clips the content)
			if (state.size)
				size.value = {
					width: Math.max(config.value.minWidth, state.size.width),
					height: Math.max(config.value.minHeight, state.size.height),
				};
			if (typeof state.isOpen === "boolean") isOpen.value = state.isOpen;
			isCollapsed.value = config.value.collapsible && state.isCollapsed === true;
		} catch (e) {
			console.error("Failed to load floating window state", e);
		}
	}
};

const open = (options?: { x?: number; y?: number; width?: number; height?: number }) => {
	if (options?.x) position.value.x = options.x;
	if (options?.y) position.value.y = options.y;
	if (options?.width) size.value.width = options.width;
	if (options?.height) size.value.height = options.height;

	isOpen.value = true;
	bringToFront();
	emit("open");
	// Save new state if opened programmatically with new coordinates
	saveState();
	nextTick(() => {
		clampToViewport();
		saveState();
	});
};

// Resize programmatically (keeps a window snapped to the right edge anchored there)
const resize = (newSize: { width?: number; height?: number }) => {
	const wasSnappedRight = isSnappedRight.value;
	const width = Math.max(config.value.minWidth, Math.min(newSize.width ?? size.value.width, winSize.value.width));
	const height = Math.max(
		config.value.minHeight,
		Math.min(newSize.height ?? size.value.height, winSize.value.height),
	);
	if (wasSnappedRight) position.value.x = winSize.value.width - width;
	size.value = { width, height };
	nextTick(() => {
		clampToViewport();
		saveState();
	});
	emit("resize", size.value);
};

const close = () => {
	isOpen.value = false;
	if (isFocused.value) {
		setActiveWindow(null);
	}
	saveState();
	emit("close");
};

/**
 * Fold / unfold. The title bar stays where it is, but a window docked to the bottom stays docked: folded, its bar
 * goes down to the edge; unfolded, it grows upwards. Unfolded anywhere else, it's moved up if it would go off screen.
 */
const toggleCollapsed = () => {
	if (!config.value.collapsible) return;
	const dockedBottom = isSnappedBottom.value;
	isCollapsed.value = !isCollapsed.value;
	nextTick(() => {
		const H = winSize.value.height;
		if (dockedBottom) position.value.y = Math.max(0, H - shownHeight.value);
		else if (position.value.y + shownHeight.value > H) position.value.y = Math.max(0, H - shownHeight.value);
		saveState();
	});
};

const toggle = () => {
	if (isOpen.value) close();
	else open();
};

const bringToFront = () => {
	zIndex.value = nextZIndex();
	setActiveWindow(props.id);
};

const startDrag = (event: MouseEvent) => {
	if (event.button !== 0) return;

	const startX = event.clientX;
	const startY = event.clientY;
	const startLeft = position.value.x;
	const startTop = position.value.y;

	const doDrag = (e: MouseEvent) => {
		let nextX = startLeft + e.clientX - startX;
		let nextY = startTop + e.clientY - startY;

		const viewportWidth = window.innerWidth;
		const viewportHeight = window.innerHeight;

		if (config.value.snappable) {
			// Snap to left/right
			if (Math.abs(nextX) < SNAP_THRESHOLD) {
				nextX = 0;
			} else if (Math.abs(nextX + size.value.width - viewportWidth) < SNAP_THRESHOLD) {
				nextX = viewportWidth - size.value.width;
			}

			// Snap to top/bottom
			if (Math.abs(nextY) < SNAP_THRESHOLD) {
				nextY = 0;
			} else if (Math.abs(nextY + shownHeight.value - viewportHeight) < SNAP_THRESHOLD) {
				nextY = viewportHeight - shownHeight.value;
			}
		}

		position.value.x = nextX;
		position.value.y = nextY;
	};

	const stopDrag = () => {
		window.removeEventListener("mousemove", doDrag);
		window.removeEventListener("mouseup", stopDrag);
		saveState();
	};

	window.addEventListener("mousemove", doDrag);
	window.addEventListener("mouseup", stopDrag);
};

const startResize = (direction: "se" | "n" | "s" | "e" | "w", event: MouseEvent) => {
	if (event.button !== 0) return;
	event.stopPropagation();

	const startX = event.clientX;
	const startY = event.clientY;
	const startLeft = position.value.x;
	const startTop = position.value.y;
	const startWidth = size.value.width;
	const startHeight = size.value.height;

	const onMouseMove = (e: MouseEvent) => {
		const dx = e.clientX - startX;
		const dy = e.clientY - startY;
		let newWidth = startWidth;
		let newHeight = startHeight;
		let newX = startLeft;
		let newY = startTop;

		if (direction === "se") {
			newWidth = Math.max(config.value.minWidth, startWidth + dx);
			newHeight = Math.max(config.value.minHeight, startHeight + dy);
		} else if (direction === "n") {
			const rawHeight = startHeight - dy;
			newHeight = Math.max(config.value.minHeight, rawHeight);
			newY = startTop + (startHeight - newHeight);
		} else if (direction === "s") {
			newHeight = Math.max(config.value.minHeight, startHeight + dy);
		} else if (direction === "w") {
			const rawWidth = startWidth - dx;
			newWidth = Math.max(config.value.minWidth, rawWidth);
			newX = startLeft + (startWidth - newWidth);
		} else if (direction === "e") {
			newWidth = Math.max(config.value.minWidth, startWidth + dx);
		}

		size.value = { width: newWidth, height: newHeight };
		position.value = { x: newX, y: newY };
		emit("resize", size.value);
	};

	const onMouseUp = () => {
		window.removeEventListener("mousemove", onMouseMove);
		window.removeEventListener("mouseup", onMouseUp);
		saveState();
	};

	window.addEventListener("mousemove", onMouseMove);
	window.addEventListener("mouseup", onMouseUp);
};

watch(
	() => props.id,
	() => {
		loadState();
		emit("resize", size.value);
	},
	{ immediate: true },
);

const updateWinSize = () => {
	const wasSnappedRight = isSnappedRight.value;
	const wasSnappedBottom = isSnappedBottom.value;

	winSize.value = { width: window.innerWidth, height: window.innerHeight };

	if (wasSnappedRight) {
		if (size.value.width > winSize.value.width) size.value.width = winSize.value.width;
		position.value.x = winSize.value.width - size.value.width;
	}
	if (wasSnappedBottom) {
		if (size.value.height > winSize.value.height) size.value.height = winSize.value.height;
		position.value.y = winSize.value.height - shownHeight.value;
	}

	clampToViewport({
		ignoreRight: wasSnappedRight,
		ignoreBottom: wasSnappedBottom,
	});
	saveState();
};

onMounted(() => {
	window.addEventListener("resize", updateWinSize);
	register(props.id, {
		open,
		close,
		toggle,
		isOpen: () => isOpen.value,
		title: props.title,
	});
});

onUnmounted(() => {
	window.removeEventListener("resize", updateWinSize);
	unregister(props.id);
});

defineExpose({
	open,
	close,
	toggle,
	resize,
	toggleCollapsed,
	isOpen,
	isCollapsed,
	size,
});
</script>
