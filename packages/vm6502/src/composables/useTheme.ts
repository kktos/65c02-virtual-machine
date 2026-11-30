import { ref, watch } from "vue";

/** The app themes: each one remaps the gray / cyan ramps (see themes.css) */
export const THEMES = [
	{ id: "default", label: "Default", hint: "Gray, cyan accent" },
	{ id: "slate", label: "Slate", hint: "Blue-gray, violet accent" },
	{ id: "amber", label: "Amber phosphor", hint: "Warm dark, amber accent" },
	{ id: "green", label: "Green phosphor", hint: "Green-black, green accent" },
] as const;

export type ThemeId = (typeof THEMES)[number]["id"];

const LS_KEY = "vm6502_theme";

const isTheme = (id: unknown): id is ThemeId => THEMES.some((theme) => theme.id === id);

const load = (): ThemeId => {
	try {
		const saved = localStorage.getItem(LS_KEY);
		if (isTheme(saved)) return saved;
	} catch {
		// storage blocked: the default theme
	}
	return "default";
};

const theme = ref<ThemeId>(load());

// Applied at import time (main.ts imports it before mounting): no flash of the default theme
watch(
	theme,
	(id) => {
		document.documentElement.dataset.theme = id;
		try {
			localStorage.setItem(LS_KEY, id);
		} catch {
			// storage blocked: the theme lasts for the session
		}
	},
	{ immediate: true },
);

export function useTheme() {
	const setTheme = (id: ThemeId) => {
		theme.value = id;
	};
	return { theme, setTheme };
}
