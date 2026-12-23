import { type Ref, watch } from "vue";
import type { VirtualMachine } from "@/virtualmachine/virtualmachine.class";
import { useDebugOptions } from "./useDebugOptions";

/** The video settings are live for console commands even while the toolbar is loading. */
export function useVideoOptions(vm: Ref<VirtualMachine | null>) {
	const options = useDebugOptions("video", vm);
	const { debugOptions, debugOverrides, saveOptions } = options;
	let lastValues = { ...debugOverrides.value };

	watch(
		debugOverrides,
		(values) => {
			const machine = vm.value;
			machine?.setDebugOverrides("video", values);
			machine?.refreshVideo();
			saveOptions();
			// A choice marked running starts the CPU only when the choice changes.
			const choseRunning = debugOptions.value.some((group) =>
				group.rows.some((row) =>
					row.some(
						(opt) =>
							values[opt.id] !== lastValues[opt.id] &&
							opt.options?.some((choice) => choice.running && choice.value === values[opt.id]),
					),
				),
			);
			if (choseRunning && !machine?.isRunningOrStarting) machine?.play();
			lastValues = { ...values };
		},
		{ deep: true },
	);

	return options;
}
