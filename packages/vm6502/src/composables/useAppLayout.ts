import { reactive, ref } from "vue";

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
 * A panel can be closed: the debugger menu (a small floating menu) lists them and opens them again.
 */
export type PanelId = "state" | "stack" | "trace" | "code" | "memory";
/** A floating panel: position and size as fractions of the window, so they follow its size */
export interface PanelGeometry {
	x: number;
	y: number;
	w: number;
	h: number;
	/** Closed panels are hidden (not unmounted): the debugger menu opens them again */
	open: boolean;
}
/** The debugger menu's position, as fractions of the room beside it (1: flush with the right / bottom edge) */
export interface MenuPosition {
	x: number;
	y: number;
	/** Folded to its title bar (a double-click on it) */
	collapsed: boolean;
}

const LS_KEY = "vm6502-app-layout";

const DEFAULT_OPACITY = 0.8;

/** Registers top right, disassembly below them; stack and trace top left, memory below them */
const PANEL_DEFAULTS: Record<PanelId, PanelGeometry> = {
	state: { x: 0.56, y: 0.05, w: 0.43, h: 0.14, open: true },
	stack: { x: 0.01, y: 0.05, w: 0.15, h: 0.53, open: true },
	trace: { x: 0.17, y: 0.05, w: 0.38, h: 0.53, open: true },
	code: { x: 0.56, y: 0.2, w: 0.43, h: 0.78, open: true },
	memory: { x: 0.01, y: 0.6, w: 0.54, h: 0.38, open: true },
};

export const PANEL_IDS = Object.keys(PANEL_DEFAULTS) as PanelId[];

/** The debugger menu starts in the bottom right corner */
const MENU_DEFAULT: MenuPosition = { x: 1, y: 1, collapsed: false };

/** The lowest opacity: below it the panels can't be found again */
export const MIN_PANEL_OPACITY = 0.2;

const clampNumber = (value: unknown, min: number, max: number, fallback: number) =>
	typeof value === "number" && Number.isFinite(value) ? Math.min(max, Math.max(min, value)) : fallback;

const loadPanel = (saved: Partial<PanelGeometry> | undefined, defaults: PanelGeometry): PanelGeometry => ({
	x: clampNumber(saved?.x, 0, 1, defaults.x),
	y: clampNumber(saved?.y, 0, 1, defaults.y),
	w: clampNumber(saved?.w, 0.05, 1, defaults.w),
	h: clampNumber(saved?.h, 0.05, 1, defaults.h),
	open: typeof saved?.open === "boolean" ? saved.open : defaults.open,
});

const load = () => {
	let saved: Record<string, any> = {};
	try {
		saved = JSON.parse(localStorage.getItem(LS_KEY) ?? "{}") ?? {};
	} catch {
		// Unreadable: the defaults
	}
	return {
		opacity: clampNumber(saved.opacity, MIN_PANEL_OPACITY, 1, DEFAULT_OPACITY),
		panels: Object.fromEntries(
			PANEL_IDS.map((id) => [id, loadPanel(saved.panels?.[id], PANEL_DEFAULTS[id])]),
		) as Record<PanelId, PanelGeometry>,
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
const panels = reactive<Record<PanelId, PanelGeometry>>(saved.panels);
const menu = reactive<MenuPosition>(saved.menu);
/** The last panel asked to be shown (seq: so asking again for the same one is seen) */
const revealed = ref<{ id: PanelId; seq: number } | null>(null);

const save = () => {
	try {
		localStorage.setItem(LS_KEY, JSON.stringify({ opacity: opacity.value, panels, menu }));
	} catch {
		// Storage unavailable (private mode, quota): the layout just won't be remembered
	}
};

export function useAppLayout() {
	const setOpacity = (value: number) => {
		opacity.value = clampNumber(value, MIN_PANEL_OPACITY, 1, DEFAULT_OPACITY);
		save();
	};

	/** Put the floating panels back where they start, all open, and the debugger menu in its corner, unfolded */
	const resetPanels = () => {
		for (const id of PANEL_IDS) Object.assign(panels[id], PANEL_DEFAULTS[id]);
		Object.assign(menu, MENU_DEFAULT);
		save();
	};

	const setPanelOpen = (id: PanelId, value: boolean) => {
		panels[id].open = value;
		save();
	};

	/** Bring a floating panel to the front, opened if closed */
	const revealPanel = (id: PanelId) => {
		revealed.value = { id, seq: (revealed.value?.seq ?? 0) + 1 };
	};

	return {
		opacity,
		panels,
		menu,
		revealed,
		setOpacity,
		resetPanels,
		setPanelOpen,
		revealPanel,
		save,
	};
}
