<template>
	<div class="flex items-center">
		<DebugOptionsPopover v-model="debugOverrides" :debug-options="debugOptions" category="video">
			<template #default>
				<button class="toolbar-btn group" :title="title">
					<Monitor
						class="h-4 w-4"
						:class="
							onCard
								? 'text-amber-400 group-hover:text-amber-300'
								: 'text-cyan-400 group-hover:text-cyan-300'
						"
					/>
					<span
						v-if="onCard"
						class="absolute bottom-1 right-1 min-w-3 h-3 px-0.5 rounded-sm bg-amber-500 text-center text-[9px] leading-3 font-bold font-mono text-gray-900"
					>
						{{ monitor }}
					</span>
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
import { computed } from "vue";
import DebugOptionsPopover from "@/components/DebugOptionsPopover.vue";
import { useMachine } from "@/composables/useMachine";
import { setMonitorFor } from "@/composables/useSlots";
import type { useVideoOptions } from "@/composables/useVideoOptions";
import { bytesToBase64 } from "@/lib/png.lib";

const { debugOptions, debugOverrides } = defineProps<{ options: ReturnType<typeof useVideoOptions> }>().options;

const activeMode = computed(() => {
	const mode = debugOverrides.value.videoMode;
	if (mode === "AUTO" || !mode) return "Auto";
	// HGR2: page 2 forced too (the VIEW command)
	return `${mode}${debugOverrides.value.videoPage === "PAGE2" ? "2" : ""}`;
});

const { vm, monitor } = useMachine();

// The outputs the monitor can be plugged into: none without a video card
const monitors = computed(() => vm.value?.monitors ?? []);

// Plugged into a video card (output = its slot) rather than the motherboard (0)
const onCard = computed(() => monitors.value.length > 0 && monitor.value !== 0);

const title = computed(() => {
	const source = monitors.value.find((m) => m.output === monitor.value)?.label;
	return `Video Settings — ${source ? `${source}, ` : ""}mode: ${activeMode.value}`;
});

const selectMonitor = (output: number) => {
	const machine = vm.value;
	if (!machine) return;
	machine.setMonitor(output);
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
