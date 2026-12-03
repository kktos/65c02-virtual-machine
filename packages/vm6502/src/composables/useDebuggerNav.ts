import { ref } from "vue";
import { useAppLayout } from "./useAppLayout";

const memoryViewAddress = ref<number | null>(null);

export function useDebuggerNav() {
	const setMemoryViewAddress = (address: number) => {
		memoryViewAddress.value = address;
	};

	const { revealPanel } = useAppLayout();

	/** Show a view: its panel, to the front, opened if closed */
	const setActiveTab = (tab: "disassembly" | "memory") => {
		revealPanel(tab === "memory" ? "memory" : "code");
	};

	return {
		memoryViewAddress,
		setMemoryViewAddress,
		setActiveTab,
	};
}
