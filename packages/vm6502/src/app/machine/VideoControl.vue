<template>
	<div class="flex items-center">
		<DebugOptionsPopover ref="debugOptionsPopover" category="video" update-vm-globally>
			<template #default>
				<button class="toolbar-btn group" :title="`Video Settings (mode: ${activeMode})`">
					<Monitor class="h-4 w-4 text-cyan-400 group-hover:text-cyan-300" />
				</button>
			</template>
			<template #extra-content>
				<label v-if="monitors.length" class="flex flex-col space-y-1">
					<span class="text-[10px] uppercase text-cyan-400 font-bold tracking-wider">Monitor</span>
					<select
						:value="monitor"
						title="The output the monitor is plugged into"
						class="w-full bg-gray-900 text-xs text-gray-300 border border-gray-600 rounded px-2 py-1 focus:ring-1 focus:ring-cyan-500 outline-none"
						@change="selectMonitor(Number(($event.target as HTMLSelectElement).value))"
					>
						<option v-for="m in monitors" :key="m.output" :value="m.output">{{ m.label }}</option>
					</select>
				</label>
				<div class="flex flex-col space-y-1 mt-2">
					<span class="text-[10px] uppercase text-cyan-400 font-bold tracking-wider">Capture</span>
					<button
						@click="saveSnapshot"
						class="flex items-center space-x-2 w-full bg-gray-900 text-xs text-gray-300 border border-gray-600 rounded px-2 py-1 hover:bg-gray-800 transition-colors"
					>
						<Camera class="w-3 h-3" />
						<span>Save Screenshot</span>
					</button>
				</div>
			</template>
		</DebugOptionsPopover>
		<span class="hidden @[48rem]:block max-w-[5rem] pl-0.5 pr-1.5 text-xs font-mono truncate text-gray-300">
			{{ activeMode }}
		</span>
	</div>
</template>

<script lang="ts" setup>
import { Camera, Monitor } from "lucide-vue-next";
import { computed, ref, watch } from "vue";
import DebugOptionsPopover from "@/components/DebugOptionsPopover.vue";
import { useMachine } from "@/composables/useMachine";
import { setMonitorFor } from "@/composables/useSlots";
import { bytesToBase64 } from "@/lib/png.lib";

const debugOptionsPopover = ref<InstanceType<typeof DebugOptionsPopover> | null>(null);
const debugOverrides = computed(() => debugOptionsPopover.value?.debugOverrides || {});

const activeMode = computed(() => {
	const mode = debugOverrides.value.videoMode;
	if (mode === "AUTO" || !mode) return "Auto";
	return String(mode);
});

const { vm } = useMachine();

// The outputs the monitor can be plugged into: none without a video card
const monitors = computed(() => vm.value?.monitors ?? []);
const monitor = ref(0);
watch(vm, (newVm) => (monitor.value = newVm?.monitor ?? 0), { immediate: true });

const selectMonitor = (output: number) => {
	const machine = vm.value;
	if (!machine) return;
	machine.setMonitor(output);
	monitor.value = output;
	setMonitorFor(machine.machineConfig, output);
};

// The same capture as the MCP `screenshot` tool: the emulator's frame at its resolution, not the canvas
const saveSnapshot = async () => {
	const shot = await vm.value?.screenshot();
	if (!shot) return;
	const link = document.createElement("a");
	link.download = `snapshot-${new Date().toISOString().replace(/[:.]/g, "-")}.png`;
	link.href = `data:image/png;base64,${bytesToBase64(shot.png)}`;
	link.click();
};
</script>
