import { ref, watch } from "vue";

const LS_KEY_FONT_SIZE = "vm6502-routine-editor-font-size";

const MIN_SIZE = 8;
const MAX_SIZE = 24;
const DEFAULT_SIZE = 12;

const fontSize = ref(DEFAULT_SIZE);

const saved = Number.parseInt(localStorage.getItem(LS_KEY_FONT_SIZE) ?? "", 10);
if (!Number.isNaN(saved)) fontSize.value = Math.min(MAX_SIZE, Math.max(MIN_SIZE, saved));

watch(fontSize, (size) => localStorage.setItem(LS_KEY_FONT_SIZE, size.toString()));

const increaseFontSize = () => {
	if (fontSize.value < MAX_SIZE) fontSize.value++;
};

const decreaseFontSize = () => {
	if (fontSize.value > MIN_SIZE) fontSize.value--;
};

export function useRoutineEditorSettings() {
	return { fontSize, MIN_SIZE, MAX_SIZE, increaseFontSize, decreaseFontSize };
}
