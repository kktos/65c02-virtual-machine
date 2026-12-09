import { type ComputedRef, computed, type InjectionKey, reactive, ref } from "vue";
import { useFloatingWindows } from "./useFloatingWindows";

/**
 * The app layout: the video takes the whole window, the debugger panels float over it.
 *
 *   ┌───────────────────┐
 *   │┌stk┐┌trace┐┌state┐│
 *   ││   ││     │└─────┘│
 *   │└───┘└─────┘┌code─┐│
 *   │┌mem───────┐│     ││
 *   └┴──────────┴┴─────┴┘
 *
 * The panels are floating windows (FloatingWindow, see AppLayout) that follow the window's size. A panel can be
 * closed: the debugger menu (a small floating menu) lists them and opens them again.
 */
export type PanelId = "state" | "stack" | "trace" | "code" | "memory";

/** A panel's default place: position and size as fractions of the window */
export interface PanelGeometry {
	x: number;
	y: number;
	w: number;
	h: number;
}
/** The debugger menu's position, as fractions of the room beside it (1: flush with the right / bottom edge) */
export interface MenuPosition {
	x: number;
	y: number;
	/** Folded to its title bar (a double-click on it) */
	collapsed: boolean;
}

/** The window edge the main toolbar (the machine and debugger bars) sits along */
export type ToolbarSide = "top" | "bottom" | "left" | "right";
export const TOOLBAR_SIDES: ToolbarSide[] = ["top", "bottom", "left", "right"];

/**
 * Where the machine's screen sits in its area when there is room around it, per axis: 0 left / top, 0.5 centered,
 * 1 right / bottom (a 3x3 anchor grid)
 */
export interface ScreenAlign {
	x: number;
	y: number;
}
export const SCREEN_ALIGN_STEPS = [0, 0.5, 1];
const loadAlignStep = (value: unknown) => (SCREEN_ALIGN_STEPS.includes(value as number) ? (value as number) : 0.5);

/** The side the main toolbar's menus open on (provided by MainToolbar, read by PopoverContent) */
export const TOOLBAR_POPOVER_SIDE: InjectionKey<ComputedRef<"top" | "bottom" | "left" | "right">> =
	Symbol("toolbarPopoverSide");

const LS_KEY = "vm6502-app-layout";

const DEFAULT_OPACITY = 0.8;

/** Registers top right, disassembly below them; stack and trace top left, memory below them */
export const PANEL_DEFAULTS: Record<PanelId, PanelGeometry> = {
	state: { x: 0.56, y: 0.05, w: 0.43, h: 0.14 },
	stack: { x: 0.01, y: 0.05, w: 0.15, h: 0.53 },
	trace: { x: 0.17, y: 0.05, w: 0.38, h: 0.53 },
	code: { x: 0.56, y: 0.2, w: 0.43, h: 0.78 },
	memory: { x: 0.01, y: 0.6, w: 0.54, h: 0.38 },
};

export const PANEL_IDS = Object.keys(PANEL_DEFAULTS) as PanelId[];

/** A panel's floating window id (the console's SHOW / HIDE know them by it) */
export const PANEL_WINDOW_ID: Record<PanelId, string> = {
	state: "panel_registers",
	stack: "panel_stack",
	trace: "panel_trace",
	code: "panel_disassembly",
	memory: "panel_memory",
};

/** The debugger menu starts in the bottom right corner */
const MENU_DEFAULT: MenuPosition = { x: 1, y: 1, collapsed: false };

/** The lowest opacity: below it the panels can't be found again */
export const MIN_PANEL_OPACITY = 0.2;

const clampNumber = (value: unknown, min: number, max: number, fallback: number) =>
	typeof value === "number" && Number.isFinite(value) ? Math.min(max, Math.max(min, value)) : fallback;

/**
 * The layout once saved the panels' geometry itself, as fractions of the window: moved to their floating windows'
 * own saved state (the first time only), so a layout set up before isn't lost.
 */
const migratePanels = (saved: Record<string, any> | undefined) => {
	if (!saved || typeof saved !== "object") return;
	const viewport = { width: window.innerWidth, height: window.innerHeight };
	for (const id of PANEL_IDS) {
		const g = saved[id];
		const key = `floating-window-${PANEL_WINDOW_ID[id]}`;
		if (!g || localStorage.getItem(key) !== null) continue;
		const d = PANEL_DEFAULTS[id];
		const x = clampNumber(g.x, 0, 1, d.x);
		const y = clampNumber(g.y, 0, 1, d.y);
		const w = clampNumber(g.w, 0.05, 1, d.w);
		const h = clampNumber(g.h, 0.05, 1, d.h);
		const state = {
			isOpen: typeof g.open === "boolean" ? g.open : true,
			isCollapsed: false,
			position: { x: x * viewport.width, y: y * viewport.height },
			size: { width: w * viewport.width, height: h * viewport.height },
			viewport,
		};
		localStorage.setItem(key, JSON.stringify(state));
	}
};

const load = () => {
	let saved: Record<string, any> = {};
	try {
		saved = JSON.parse(localStorage.getItem(LS_KEY) ?? "{}") ?? {};
	} catch {
		// Unreadable: the defaults
	}
	try {
		migratePanels(saved.panels);
	} catch {
		// Storage unavailable: the panels start in their default places
	}
	return {
		toolbarSide: TOOLBAR_SIDES.includes(saved.toolbarSide) ? (saved.toolbarSide as ToolbarSide) : "top",
		opacity: clampNumber(saved.opacity, MIN_PANEL_OPACITY, 1, DEFAULT_OPACITY),
		screenAlign: { x: loadAlignStep(saved.screenAlign?.x), y: loadAlignStep(saved.screenAlign?.y) },
		menu: {
			x: clampNumber(saved.menu?.x, 0, 1, MENU_DEFAULT.x),
			y: clampNumber(saved.menu?.y, 0, 1, MENU_DEFAULT.y),
			collapsed: typeof saved.menu?.collapsed === "boolean" ? saved.menu.collapsed : MENU_DEFAULT.collapsed,
		},
	};
};

const saved = load();
/** The floating panels' opacity */
const opacity = ref(saved.opacity);
const menu = reactive<MenuPosition>(saved.menu);
const toolbarSide = ref<ToolbarSide>(saved.toolbarSide);
const screenAlign = ref<ScreenAlign>(saved.screenAlign);
/** The toolbar stands along the left or right edge: its controls stacked */
const toolbarVertical = computed(() => toolbarSide.value === "left" || toolbarSide.value === "right");

const save = () => {
	try {
		localStorage.setItem(
			LS_KEY,
			JSON.stringify({
				opacity: opacity.value,
				menu,
				toolbarSide: toolbarSide.value,
				screenAlign: screenAlign.value,
			}),
		);
	} catch {
		// Storage unavailable (private mode, quota): the layout just won't be remembered
	}
};

export function useAppLayout() {
	const windows = useFloatingWindows();

	const setOpacity = (value: number) => {
		opacity.value = clampNumber(value, MIN_PANEL_OPACITY, 1, DEFAULT_OPACITY);
		save();
	};

	const setToolbarSide = (side: ToolbarSide) => {
		toolbarSide.value = side;
		save();
	};

	const setScreenAlign = (align: ScreenAlign) => {
		screenAlign.value = { x: loadAlignStep(align.x), y: loadAlignStep(align.y) };
		save();
	};

	/** Put the floating panels back where they start, all open, and the debugger menu in its corner, unfolded */
	const resetPanels = () => {
		for (const id of PANEL_IDS) windows.reset(PANEL_WINDOW_ID[id]);
		Object.assign(menu, MENU_DEFAULT);
		save();
	};

	/** Reactive: the panel is open */
	const isPanelOpen = (id: PanelId) => windows.isOpen(PANEL_WINDOW_ID[id]);

	const togglePanel = (id: PanelId) => windows.toggle(PANEL_WINDOW_ID[id]);

	/** Bring a floating panel to the front, opened if closed */
	const revealPanel = (id: PanelId) => windows.open(PANEL_WINDOW_ID[id]);

	return {
		opacity,
		menu,
		toolbarSide,
		toolbarVertical,
		setToolbarSide,
		screenAlign,
		setScreenAlign,
		setOpacity,
		resetPanels,
		isPanelOpen,
		togglePanel,
		revealPanel,
		save,
	};
}
