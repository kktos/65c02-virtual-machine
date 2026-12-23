import { expect, it, vi } from "vitest";
import { effectScope, nextTick, shallowRef } from "vue";
import { useVideoOptions } from "@/composables/useVideoOptions";
import { updateDebugOverrides } from "@/lib/debug-overrides.lib";
import type { VirtualMachine } from "@/virtualmachine/virtualmachine.class";

vi.mock("@/composables/useMachine", async () => {
	const { ref } = await import("vue");
	const monitor = ref(0);
	return { useMachine: () => ({ monitor }) };
});

it("applies saved and console video settings before the toolbar mounts", async () => {
	const storage = { getItem: vi.fn(() => '{"monitor":"AMBER"}'), setItem: vi.fn() };
	vi.stubGlobal("localStorage", storage);
	const scope = effectScope();
	try {
		const machine = {
			ready: Promise.resolve(),
			machineConfig: { name: "Apple //e" },
			getDebugOptions: () => [
				{ category: "video", rows: [[{ id: "monitor", defaultValue: "COLOR", savable: true }]] },
			],
			setDebugOverrides: vi.fn(),
			refreshVideo: vi.fn(),
		};
		const vm = shallowRef<VirtualMachine | null>(null);
		const options = scope.run(() => useVideoOptions(vm));
		vm.value = machine as unknown as VirtualMachine;
		await nextTick();
		await nextTick();
		expect(machine.setDebugOverrides).toHaveBeenLastCalledWith("video", { monitor: "AMBER" });

		expect(updateDebugOverrides("video", { monitor: "GREEN" })).toBe(true);
		await nextTick();
		expect(options?.debugOverrides.value).toEqual({ monitor: "GREEN" });
		expect(machine.setDebugOverrides).toHaveBeenLastCalledWith("video", { monitor: "GREEN" });
		expect(storage.setItem).toHaveBeenLastCalledWith("debug-options-Apple //e-video", '{"monitor":"GREEN"}');
	} finally {
		scope.stop();
		vi.unstubAllGlobals();
	}
});
