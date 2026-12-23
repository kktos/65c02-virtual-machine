<template>
	<!-- keepMounted: closed, only hidden (display: none), its content keeps its state -->
	<div
		v-if="isOpen || config.keepMounted"
		v-show="isOpen"
		ref="root"
		:style="floatingWindowStyle"
		class="fixed grid grid-rows-[auto_1fr] border border-gray-700 shadow-2xl z-50"
		@pointerdown.capture="bringToFront"
	>
		<!--
			Title bar: drags the window; a double-click folds it (collapsible), or restores it (minimized).
			Its buttons do neither.
		-->
		<div
			ref="dragHandle"
			class="flex h-6 items-center justify-between pl-2 pr-1 cursor-move select-none shrink-0 transition-colors [&_svg]:h-3.5 [&_svg]:w-3.5"
			:style="headerStyle"
			:title="barTitle"
			:aria-expanded="config.collapsible ? !isCollapsed : undefined"
			@pointerdown="onBarPointerDown"
			@dblclick="onBarDblClick"
		>
			<div class="flex items-center gap-2 text-gray-300">
				<button
					v-if="config.collapsible && !isMinimized"
					class="-ml-1 rounded p-0.5 text-gray-400 hover:bg-gray-700 hover:text-cyan-300"
					:title="isCollapsed ? 'Unfold' : 'Fold to the title bar'"
					@click="toggleCollapsed"
				>
					<ChevronRight class="transition-transform" :class="{ 'rotate-90': !isCollapsed }" />
				</button>
				<slot name="icon" />
				<span class="text-[11px] font-bold text-gray-200 uppercase tracking-wider">{{ title }}</span>
			</div>
			<div class="flex items-center" :class="isMinimized ? 'gap-0' : 'gap-1'">
				<!-- Minimized: the bar as narrow as it gets, the window's own buttons hidden -->
				<slot v-if="!isMinimized" name="header-buttons" />
				<button
					v-if="config.minimizable"
					class="text-gray-400 hover:text-cyan-300 hover:bg-gray-700 rounded p-1 transition-colors"
					:title="isMinimized ? 'Restore' : 'Minimize to the title bar'"
					@click="toggleMinimized"
				>
					<Maximize2 v-if="isMinimized" />
					<Minus v-else />
				</button>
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
			v-show="!isFolded"
			class="relative flex flex-col min-h-0 min-w-0"
			:class="[
				config.contentScrollable ? 'overflow-auto' : 'overflow-hidden',
				{ 'backdrop-blur-sm': config.backdropBlur },
			]"
			:style="contentStyle"
		>
			<slot />
		</div>

		<!-- The bottom right corner's grip: a hint only, the handles below do the resizing -->
		<MoveDiagonal
			v-if="resizeMode === 'both' && !isFolded"
			class="pointer-events-none absolute bottom-0 right-0 h-4 w-4 scale-x-[-1] text-gray-500"
		/>

		<!-- Resize handles on every edge and corner (folded: the sides only; minimized: none) -->
		<div
			v-for="edge in edges"
			:key="edge"
			class="absolute z-20"
			:class="EDGE_CLASS[edge]"
			@pointerdown="startResize(edge, $event)"
		></div>
	</div>
</template>

<script lang="ts" setup>
import { ChevronRight, Maximize2, Minus, MoveDiagonal, X } from "lucide-vue-next";
import { useElementSize } from "@vueuse/core";
import { computed, nextTick, onMounted, onUnmounted, ref, watch } from "vue";
import { freeSpot } from "@/app/layout/freeSpot";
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
	/**
	 * What the user can resize: true both axes, false none; "height" the height only, the width fitting the
	 * content (its widest row); "width" the width only, the height fitting the content
	 */
	resizable?: boolean | "width" | "height";
	contentScrollable?: boolean;
	defaultWidth?: number;
	defaultHeight?: number;
	minWidth?: number;
	minHeight?: number;
	defaultX?: number;
	defaultY?: number;
	snappable?: boolean;
	closable?: boolean;
	/** Folds to its title bar (a double-click on it, or its chevron); remembered with the rest of its state */
	collapsible?: boolean;
	/** Shrinks to its title bar at its narrowest (the minimize button); remembered with the rest of its state */
	minimizable?: boolean;
	/** Open the first time (no saved state yet) */
	defaultOpen?: boolean;
	/** Closed, only hidden (display: none), not unmounted: its content keeps its state */
	keepMounted?: boolean;
	/** Position and size follow the screen's size, in proportion (a layout tiling the screen) */
	scaleWithViewport?: boolean;
	/**
	 * The content's background blurred. A backdrop-filter is the containing block of the position: fixed
	 * elements inside: off for a content that has some
	 */
	backdropBlur?: boolean;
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
	closable: true,
	collapsible: false,
	minimizable: true,
	defaultOpen: false,
	keepMounted: false,
	scaleWithViewport: false,
	backdropBlur: true,
};

const config = computed(() => ({ ...defaultOptions, ...props.options }));
const emit = defineEmits<{
	/** Opened, or found open at startup (the window remembers it) */
	(e: "open"): void;
	(e: "close"): void;
	(e: "resize", size: { width: number; height: number }): void;
}>();

const { register, unregister, nextZIndex, activeWindowId, setActiveWindow, otherWindowRects } = useFloatingWindows();
const isOpen = ref(config.value.defaultOpen);
/** Folded to the title bar (only with the collapsible option) */
const isCollapsed = ref(false);
/** Minimized to the title bar at its narrowest (only with the minimizable option) */
const isMinimized = ref(false);
/** Only the title bar shows: folded or minimized */
const isFolded = computed(() => isCollapsed.value || isMinimized.value);
const dragHandle = ref<HTMLElement | null>(null);
const root = ref<HTMLElement | null>(null);

const position = ref({ x: config.value.defaultX, y: config.value.defaultY });
const size = ref({ width: config.value.defaultWidth, height: config.value.defaultHeight });
const winSize = ref({ width: window.innerWidth, height: window.innerHeight });
const zIndex = ref(nextZIndex());

const { height: measuredBar } = useElementSize(dragHandle, undefined, { box: "border-box" });
const barHeight = computed(() => measuredBar.value || BAR_HEIGHT);

const resizeMode = computed(() => {
	const { resizable } = config.value;
	return resizable === true ? "both" : resizable === false ? "none" : resizable;
});
/** The size follows the content on that axis: the stored one isn't used there */
const fitWidth = computed(() => resizeMode.value === "height" || isMinimized.value);
const fitHeight = computed(() => resizeMode.value === "width");
const measured = useElementSize(root, undefined, { box: "border-box" });

/** The width on screen: the content's when fitted (the stored size until it's measured) */
const shownWidth = computed(() => (fitWidth.value && measured.width.value ? measured.width.value : size.value.width));
/** The height on screen: the title bar's alone when folded (size keeps the unfolded one); +2, the borders */
const shownHeight = computed(() => {
	if (isFolded.value) return barHeight.value + 2;
	return fitHeight.value && measured.height.value ? measured.height.value : size.value.height;
});

const isFocused = computed(() => activeWindowId.value === props.id);

const isSnappedRight = computed(() => Math.abs(position.value.x + shownWidth.value - winSize.value.width) <= SNAP);
const isSnappedBottom = computed(() => Math.abs(position.value.y + shownHeight.value - winSize.value.height) <= SNAP);

const STORAGE_KEY = computed(() => `floating-window-${props.id}`);

/** The toolbar's opacity setting, the same as the debugger's panels: the content's, not the title bar's */
const { opacity } = useAppLayout();

const floatingWindowStyle = computed(() => ({
	left: `${position.value.x}px`,
	top: `${position.value.y}px`,
	// Fitted: as wide (tall) as the content, wherever the window is (auto would shrink it near the right edge)
	width: fitWidth.value ? "max-content" : `${size.value.width}px`,
	height: isFolded.value ? "auto" : fitHeight.value ? "max-content" : `${size.value.height}px`,
	maxWidth: fitWidth.value ? `${winSize.value.width}px` : undefined,
	maxHeight: fitHeight.value ? `${winSize.value.height}px` : undefined,
	zIndex: zIndex.value,
}));

/** A theme may set --window-bg; black, a little see-through, otherwise */
const contentStyle = computed(() => ({ backgroundColor: "var(--window-bg, #000000cc)", opacity: opacity.value }));

const barTitle = computed(() => {
	if (isMinimized.value) return "Drag to move · double-click: restore";
	if (config.value.collapsible) return `Drag to move · double-click: ${isCollapsed.value ? "unfold" : "fold"}`;
	return undefined;
});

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
		isMinimized: isMinimized.value,
		position: position.value,
		size: size.value,
		// The screen it was saved on: scaleWithViewport scales it to this one
		viewport: winSize.value,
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
		isMinimized.value = config.value.minimizable && state.isMinimized === true;
		if (config.value.scaleWithViewport && isNumber(state.viewport?.width) && isNumber(state.viewport?.height))
			scaleTo(state.viewport);
	}
	// Saved on another screen: brought back on this one
	fitToViewport();
};

/** Position and size from a screen of size `from` to this one, in proportion */
const scaleTo = (from: { width: number; height: number }) => {
	if (from.width <= 0 || from.height <= 0) return;
	const sx = winSize.value.width / from.width;
	const sy = winSize.value.height / from.height;
	if (sx === 1 && sy === 1) return;
	position.value = { x: position.value.x * sx, y: position.value.y * sy };
	size.value = {
		width: Math.max(config.value.minWidth, size.value.width * sx),
		height: Math.max(config.value.minHeight, size.value.height * sy),
	};
};

/** Back to the default position and size, unfolded and restored, open if it opens by default */
const reset = () => {
	const { defaultX, defaultY, defaultWidth, defaultHeight, defaultOpen } = config.value;
	position.value = { x: defaultX, y: defaultY };
	size.value = { width: defaultWidth, height: defaultHeight };
	isCollapsed.value = false;
	isMinimized.value = false;
	if (defaultOpen) open();
	else close();
	fitToViewport();
	saveState();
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
	// Opened (closed while minimized, too): always restored
	isMinimized.value = false;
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

/**
 * Minimize / restore. A window docked to the right or bottom edge stays docked: its bar shrinks (grows back)
 * towards it. Restored anywhere else, it's moved back on screen if it would go off it. Minimized over another
 * window, the bar moves to the nearest spot that hides none (the least, when there's none free).
 */
const toggleMinimized = () => {
	if (!config.value.minimizable) return;
	const dockedRight = isSnappedRight.value;
	const dockedBottom = isSnappedBottom.value;
	isMinimized.value = !isMinimized.value;
	nextTick(() => {
		const { width: W, height: H } = winSize.value;
		// Measured now: the element size's observer reports it only later
		const width = root.value?.offsetWidth ?? shownWidth.value;
		if (dockedRight || position.value.x + width > W) position.value.x = Math.max(0, W - width);
		if (dockedBottom || position.value.y + shownHeight.value > H)
			position.value.y = Math.max(0, H - shownHeight.value);
		if (isMinimized.value)
			position.value = freeSpot(
				position.value,
				{ width, height: shownHeight.value },
				winSize.value,
				otherWindowRects(props.id),
			);
		saveState();
	});
};

/** A press on one of the title bar's own controls (its buttons, a slot's): not the bar's */
const onControl = (event: Event) => event.target instanceof Element && event.target.closest(CONTROLS) !== null;

const onBarDblClick = (event: MouseEvent) => {
	if (onControl(event)) return;
	if (isMinimized.value) toggleMinimized();
	else if (config.value.collapsible) toggleCollapsed();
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
				x = snapToEdge(x, W - shownWidth.value);
				y = snapToEdge(y, H - shownHeight.value);
			}
			position.value = { x: clamp(x, 0, W - MIN_VISIBLE), y: clamp(y, 0, H - barHeight.value) };
		},
		saveState,
	);
};

type Edge = "n" | "s" | "e" | "w" | "ne" | "nw" | "se" | "sw";
const EDGES: Edge[] = ["n", "s", "e", "w", "ne", "nw", "se", "sw"];
// Grab areas straddling the border, as the debugger's panels': half outside, off the content's scrollbars
const EDGE_CLASS: Record<Edge, string> = {
	n: "-top-1 inset-x-2 h-2 cursor-ns-resize",
	s: "-bottom-1 inset-x-2 h-2 cursor-ns-resize",
	e: "-right-1 inset-y-2 w-2 cursor-ew-resize",
	w: "-left-1 inset-y-2 w-2 cursor-ew-resize",
	ne: "-top-1 -right-1 h-3 w-3 cursor-nesw-resize",
	sw: "-bottom-1 -left-1 h-3 w-3 cursor-nesw-resize",
	nw: "-top-1 -left-1 h-3 w-3 cursor-nwse-resize",
	se: "-bottom-1 -right-1 h-3 w-3 cursor-nwse-resize",
};
/** The handles: the axes the user resizes (folded: the width alone; minimized: none) */
const edges = computed<Edge[]>(() => {
	if (isMinimized.value) return [];
	const width = resizeMode.value === "both" || resizeMode.value === "width";
	const height = !isCollapsed.value && (resizeMode.value === "both" || resizeMode.value === "height");
	return EDGES.filter((edge) =>
		edge.length === 2 ? width && height : edge === "e" || edge === "w" ? width : height,
	);
});

/**
 * Resize by an edge or a corner: never below the minimum size, never past the screen's edges; the moved edge
 * sticks to the screen's (snappable).
 */
const startResize = (edge: Edge, event: PointerEvent) => {
	event.stopPropagation();
	const { minWidth, minHeight, snappable } = config.value;
	const start = { ...position.value, ...size.value };
	const right = start.x + start.width;
	const bottom = start.y + start.height;
	const stick = (value: number, max: number) => (snappable ? snapToEdge(value, max) : value);
	trackPointer(
		event,
		(dx, dy) => {
			const { width: W, height: H } = winSize.value;
			let { x, y, width, height } = start;
			if (edge.includes("w")) {
				x = clamp(stick(start.x + dx, W), 0, right - minWidth);
				width = right - x;
			} else if (edge.includes("e")) width = clamp(stick(right + dx, W), x + minWidth, W) - x;
			if (edge.includes("n")) {
				y = clamp(stick(start.y + dy, H), 0, bottom - minHeight);
				height = bottom - y;
			} else if (edge.includes("s")) height = clamp(stick(bottom + dy, H), y + minHeight, H) - y;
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

/**
 * The screen resized: scaleWithViewport, the window scaled with it; otherwise a window docked to its right / bottom
 * edge stays docked. Every window on screen.
 */
const updateWinSize = () => {
	const wasSnappedRight = isSnappedRight.value;
	const wasSnappedBottom = isSnappedBottom.value;

	const from = winSize.value;
	winSize.value = { width: window.innerWidth, height: window.innerHeight };
	const { width: W, height: H } = winSize.value;

	if (config.value.scaleWithViewport) {
		scaleTo(from);
		fitToViewport();
		saveState();
		return;
	}

	if (wasSnappedRight) {
		if (size.value.width > W) size.value.width = W;
		position.value.x = W - shownWidth.value;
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
		reset,
		isOpen: () => isOpen.value,
		rect: () => (isOpen.value ? (root.value?.getBoundingClientRect() ?? null) : null),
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
	toggleMinimized,
	reset,
	isOpen,
	isCollapsed,
	isMinimized,
	size,
});
</script>
