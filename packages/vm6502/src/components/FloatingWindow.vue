<template>
	<div
		v-if="isOpen"
		:style="floatingWindowStyle"
		class="fixed grid grid-rows-[auto_1fr] border border-gray-700 shadow-2xl z-50 overflow-hidden"
		@pointerdown.capture="bringToFront"
	>
		<!-- Title bar: drags the window; a double-click folds it (collapsible). Its buttons do neither. -->
		<div
			ref="dragHandle"
			class="flex h-6 items-center justify-between pl-2 pr-1 cursor-move select-none shrink-0 transition-colors [&_svg]:h-3.5 [&_svg]:w-3.5"
			:style="headerStyle"
			:title="config.collapsible ? `Drag to move · double-click: ${isCollapsed ? 'unfold' : 'fold'}` : undefined"
			:aria-expanded="config.collapsible ? !isCollapsed : undefined"
			@pointerdown="onBarPointerDown"
			@dblclick="onBarDblClick"
		>
			<div class="flex items-center gap-2 text-gray-300">
				<button
					v-if="config.collapsible"
					class="-ml-1 rounded p-0.5 text-gray-400 hover:bg-gray-700 hover:text-cyan-300"
					:title="isCollapsed ? 'Unfold' : 'Fold to the title bar'"
					@click="toggleCollapsed"
				>
					<ChevronRight class="transition-transform" :class="{ 'rotate-90': !isCollapsed }" />
				</button>
				<slot name="icon" />
				<span class="text-[11px] font-bold text-gray-200 uppercase tracking-wider">{{ title }}</span>
			</div>
			<div class="flex items-center gap-1">
				<slot name="header-buttons" />
				<button
					v-if="config.closable"
					class="text-gray-400 hover:text-cyan-300 hover:bg-gray-700 rounded p-1 transition-colors"
					title="Close"
					@click="close"
				>
					<X />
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
		<template v-if="!isCollapsed && config.snappableResize">
			<div
				v-if="isSnappedBottom"
				class="absolute -top-1 left-0 right-0 h-2 cursor-row-resize hover:bg-cyan-500/50 transition-colors z-20"
				@pointerdown="startResize('n', $event)"
			></div>
			<div
				v-if="isSnappedTop"
				class="absolute -bottom-1 left-0 right-0 h-2 cursor-row-resize hover:bg-cyan-500/50 transition-colors z-20"
				@pointerdown="startResize('s', $event)"
			></div>
			<div
				v-if="isSnappedRight"
				class="absolute top-0 -left-1 bottom-0 w-2 cursor-col-resize hover:bg-cyan-500/50 transition-colors z-20"
				@pointerdown="startResize('w', $event)"
			></div>
			<div
				v-if="isSnappedLeft"
				class="absolute top-0 -right-1 bottom-0 w-2 cursor-col-resize hover:bg-cyan-500/50 transition-colors z-20"
				@pointerdown="startResize('e', $event)"
			></div>
		</template>

		<!-- Resize Handle -->
		<div
			v-if="!isCollapsed && config.resizable && (!config.snappableResize || !isAnySnapped)"
			class="absolute bottom-0 right-0 w-4 h-4 cursor-se-resize flex items-end justify-end z-10 text-gray-500 hover:text-cyan-300 transition-colors"
			@pointerdown="startResize('se', $event)"
		>
			<MoveDiagonal class="scale-x-[-1]" />
		</div>
	</div>
</template>

<script lang="ts" setup>
import { ChevronRight, X, MoveDiagonal } from "lucide-vue-next";
import { useElementSize } from "@vueuse/core";
import { computed, nextTick, onMounted, onUnmounted, ref, watch } from "vue";
import { clamp, SNAP, snapToEdge, trackPointer } from "@/app/layout/trackPointer";
import { useAppLayout } from "@/composables/useAppLayout";
import { useFloatingWindows } from "@/composables/useFloatingWindows";

/** How much of a window's width always stays on screen (px) */
const MIN_VISIBLE = 50;
/** The title bar's height (h-6) until it's measured: the bar always stays on screen */
const BAR_HEIGHT = 24;
/** What in the title bar is its own control: pressing it neither drags nor folds the window */
const CONTROLS = "button, input, select, textarea, a, [role='button']";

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
	/** Opened, or found open at startup (the window remembers it) */
	(e: "open"): void;
	(e: "close"): void;
	(e: "resize", size: { width: number; height: number }): void;
}>();

const { register, unregister, nextZIndex, activeWindowId, setActiveWindow } = useFloatingWindows();
const isOpen = ref(false);
/** Folded to the title bar (only with the collapsible option) */
const isCollapsed = ref(false);
const dragHandle = ref<HTMLElement | null>(null);

const position = ref({ x: config.value.defaultX, y: config.value.defaultY });
const size = ref({ width: config.value.defaultWidth, height: config.value.defaultHeight });
const winSize = ref({ width: window.innerWidth, height: window.innerHeight });
const zIndex = ref(nextZIndex());

const { height: measuredBar } = useElementSize(dragHandle, undefined, { box: "border-box" });
const barHeight = computed(() => measuredBar.value || BAR_HEIGHT);
/** The height on screen: the title bar's alone when folded (size keeps the unfolded one); +2, the borders */
const shownHeight = computed(() => (isCollapsed.value ? barHeight.value + 2 : size.value.height));

const isFocused = computed(() => activeWindowId.value === props.id);

const isSnappedLeft = computed(() => position.value.x <= SNAP);
const isSnappedTop = computed(() => position.value.y <= SNAP);
const isSnappedRight = computed(() => Math.abs(position.value.x + size.value.width - winSize.value.width) <= SNAP);
const isSnappedBottom = computed(() => Math.abs(position.value.y + shownHeight.value - winSize.value.height) <= SNAP);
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

/** A theme may set --window-bg; black, a little see-through, otherwise */
const contentStyle = computed(() => ({ backgroundColor: "var(--window-bg, #000000cc)", opacity: opacity.value }));

const headerStyle = computed(() => ({
	backgroundColor: isFocused.value ? "var(--titlebar-focused)" : "var(--titlebar)",
}));

/**
 * Keep the window on screen: no bigger than it, the title bar always in it (it's what moves the window back),
 * MIN_VISIBLE px of its width at least.
 */
const fitToViewport = () => {
	const { width: W, height: H } = winSize.value;
	const { minWidth, minHeight } = config.value;
	const width = clamp(size.value.width, Math.min(minWidth, W), W);
	const height = clamp(size.value.height, Math.min(minHeight, H), H);
	if (width !== size.value.width || height !== size.value.height) size.value = { width, height };
	const x = clamp(position.value.x, 0, W - MIN_VISIBLE);
	const y = clamp(position.value.y, 0, H - barHeight.value);
	if (x !== position.value.x || y !== position.value.y) position.value = { x, y };
};

const stateJson = () =>
	JSON.stringify({
		isOpen: isOpen.value,
		isCollapsed: isCollapsed.value,
		position: position.value,
		size: size.value,
	});

/** The last state written: a save that would write the same is skipped */
let savedJson: string | null = null;
const saveState = () => {
	const json = stateJson();
	if (json === savedJson) return;
	try {
		localStorage.setItem(STORAGE_KEY.value, json);
		savedJson = json;
	} catch {
		// Storage unavailable (private mode, quota): the window just won't be remembered
	}
};

const isNumber = (value: unknown): value is number => typeof value === "number" && Number.isFinite(value);

const loadState = () => {
	let state: Record<string, any> | null = null;
	try {
		const saved = localStorage.getItem(STORAGE_KEY.value);
		savedJson = saved;
		state = saved ? JSON.parse(saved) : null;
	} catch (e) {
		console.error("Failed to load floating window state", e);
	}
	if (state) {
		if (isNumber(state.position?.x) && isNumber(state.position?.y))
			position.value = { x: state.position.x, y: state.position.y };
		// Never restore a size below the window's minimum (a too-small saved size clips the content)
		if (isNumber(state.size?.width) && isNumber(state.size?.height))
			size.value = {
				width: Math.max(config.value.minWidth, state.size.width),
				height: Math.max(config.value.minHeight, state.size.height),
			};
		if (typeof state.isOpen === "boolean") isOpen.value = state.isOpen;
		isCollapsed.value = config.value.collapsible && state.isCollapsed === true;
	}
	// Saved on another screen: brought back on this one
	fitToViewport();
};

const bringToFront = () => {
	zIndex.value = nextZIndex();
	setActiveWindow(props.id);
};

const open = (options?: { x?: number; y?: number; width?: number; height?: number }) => {
	if (options?.x !== undefined) position.value.x = options.x;
	if (options?.y !== undefined) position.value.y = options.y;
	if (options?.width !== undefined) size.value.width = options.width;
	if (options?.height !== undefined) size.value.height = options.height;

	isOpen.value = true;
	bringToFront();
	fitToViewport();
	saveState();
	emit("open");
};

// Resize programmatically (keeps a window snapped to the right edge anchored there)
const resize = (newSize: { width?: number; height?: number }) => {
	const wasSnappedRight = isSnappedRight.value;
	const { width: W, height: H } = winSize.value;
	const width = clamp(newSize.width ?? size.value.width, config.value.minWidth, W);
	const height = clamp(newSize.height ?? size.value.height, config.value.minHeight, H);
	if (wasSnappedRight) position.value.x = W - width;
	size.value = { width, height };
	fitToViewport();
	saveState();
	emit("resize", size.value);
};

const close = () => {
	isOpen.value = false;
	if (isFocused.value) setActiveWindow(null);
	saveState();
	emit("close");
};

const toggle = () => {
	if (isOpen.value) close();
	else open();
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
		if (dockedBottom || position.value.y + shownHeight.value > H)
			position.value.y = Math.max(0, H - shownHeight.value);
		saveState();
	});
};

/** A press on one of the title bar's own controls (its buttons, a slot's): not the bar's */
const onControl = (event: Event) => event.target instanceof Element && event.target.closest(CONTROLS) !== null;

const onBarDblClick = (event: MouseEvent) => {
	if (config.value.collapsible && !onControl(event)) toggleCollapsed();
};

/** Drag by the title bar, stuck to the screen's edges (snappable) and kept on screen */
const onBarPointerDown = (event: PointerEvent) => {
	if (onControl(event)) return;
	const start = { ...position.value };
	trackPointer(
		event,
		(dx, dy) => {
			const { width: W, height: H } = winSize.value;
			let x = start.x + dx;
			let y = start.y + dy;
			if (config.value.snappable) {
				x = snapToEdge(x, W - size.value.width);
				y = snapToEdge(y, H - shownHeight.value);
			}
			position.value = { x: clamp(x, 0, W - MIN_VISIBLE), y: clamp(y, 0, H - barHeight.value) };
		},
		saveState,
	);
};

type Edge = "se" | "n" | "s" | "e" | "w";

/** Resize by an edge or the corner: never below the minimum size, never past the screen's edges */
const startResize = (edge: Edge, event: PointerEvent) => {
	event.stopPropagation();
	const { minWidth, minHeight } = config.value;
	const start = { ...position.value, ...size.value };
	const right = start.x + start.width;
	const bottom = start.y + start.height;
	trackPointer(
		event,
		(dx, dy) => {
			const { width: W, height: H } = winSize.value;
			let { x, y, width, height } = start;
			if (edge === "n") {
				y = clamp(start.y + dy, 0, bottom - minHeight);
				height = bottom - y;
			} else if (edge === "w") {
				x = clamp(start.x + dx, 0, right - minWidth);
				width = right - x;
			}
			if (edge === "se" || edge === "e") width = clamp(start.width + dx, minWidth, W - x);
			if (edge === "se" || edge === "s") height = clamp(start.height + dy, minHeight, H - y);
			size.value = { width, height };
			position.value = { x, y };
			emit("resize", size.value);
		},
		saveState,
	);
};

watch(
	() => props.id,
	() => {
		loadState();
		emit("resize", size.value);
	},
	{ immediate: true },
);

/** The screen resized: a window docked to its right / bottom edge stays docked, and every window on screen */
const updateWinSize = () => {
	const wasSnappedRight = isSnappedRight.value;
	const wasSnappedBottom = isSnappedBottom.value;

	winSize.value = { width: window.innerWidth, height: window.innerHeight };
	const { width: W, height: H } = winSize.value;

	if (wasSnappedRight) {
		if (size.value.width > W) size.value.width = W;
		position.value.x = W - size.value.width;
	}
	if (wasSnappedBottom) {
		if (size.value.height > H) size.value.height = H;
		position.value.y = H - shownHeight.value;
	}
	fitToViewport();
	saveState();
};

onMounted(() => {
	window.addEventListener("resize", updateWinSize);
	register(props.id, {
		open,
		close,
		toggle,
		isOpen: () => isOpen.value,
		// A getter: a window's title can change (a log's name, a note's address)
		get title() {
			return props.title;
		},
	});
	// Restored open: its owner hears of it as of any opening
	if (isOpen.value) nextTick(() => emit("open"));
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
