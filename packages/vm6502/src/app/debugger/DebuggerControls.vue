<template>
	<!-- Same frame as the machine toolbar (App.vue) so both bars line up edge to edge; MainToolbar draws the rules -->
	<!-- @container: the BRK text label are dropped (icons + tooltips remain) when the toolbar is narrow -->
	<!-- Along a side edge (useAppLayout): one column -->
	<div class="@container flex items-center gap-1 p-1 bg-gray-800" :class="toolbarVertical ? 'flex-col' : 'flex-wrap'">
		<!-- Execution -->
		<button
			@click="toggle"
			class="toolbar-btn text-white"
			:class="isRunning ? 'bg-red-600 hover:bg-red-500' : 'bg-green-600 hover:bg-green-500'"
			:title="isRunning ? 'Pause' : 'Run'"
		>
			<Pause v-if="isRunning" class="h-4 w-4" />
			<Play v-else class="h-4 w-4" />
		</button>
		<button
			@click="vm?.stepOver($event.altKey)"
			:disabled="isRunning"
			class="toolbar-btn"
			title="Step Over (F10)&#10;Alt: through the breakpoints (Alt+F10)"
		>
			<RedoDot class="h-4 w-4" />
		</button>
		<button @click="vm?.step()" :disabled="isRunning" class="toolbar-btn" title="Step Into (F11)">
			<ArrowDownToDot class="h-4 w-4" />
		</button>
		<button
			@click="vm?.stepOut($event.altKey)"
			:disabled="isRunning"
			class="toolbar-btn"
			title="Step Out (Shift+F11)&#10;Alt: through the breakpoints (Alt+Shift+F11)"
		>
			<ArrowUpFromDot class="h-4 w-4" />
		</button>

		<div class="toolbar-sep"></div>

		<button
			@click="toggleBreakOnBrk"
			class="toolbar-btn px-2"
			:class="{ 'bg-yellow-600 hover:bg-yellow-500 text-white': breakOnBrk }"
			:aria-pressed="breakOnBrk"
			title="Pause on BRK instruction"
		>
			<Octagon class="h-4 w-4" />
			<span class="hidden @[35rem]:inline">BRK</span>
		</button>

		<div class="toolbar-sep"></div>

		<!-- Reset: kept in its own group, away from the stepping buttons, so a slip while stepping can't wipe the machine -->
		<button @click="vm?.reset()" class="toolbar-btn group hover:bg-red-900/30" title="Reset the CPU and memory">
			<RotateCcw class="h-4 w-4 text-red-400 group-hover:text-red-300" />
		</button>

		<div class="toolbar-sep"></div>

		<!-- Tools -->
		<BreakpointsWindow />
		<MemoryMap />
		<MachineState />
		<Interrupts />
		<!-- Only meaningful while paused: the running VM redraws the screen every frame -->
		<button
			@click="vm?.refreshVideo()"
			:disabled="isRunning"
			class="toolbar-btn group"
			:title="isRunning ? 'Video refresh (pause the VM first)' : 'Force a video refresh'"
		>
			<Monitor class="h-4 w-4 text-gray-400 group-enabled:group-hover:text-cyan-300" />
			<RefreshCw
				class="absolute h-2 w-2 -mt-1 text-cyan-400 group-disabled:text-gray-400 group-enabled:group-hover:text-cyan-300"
			/>
		</button>
		<button @click="pasteFromClipboard" class="toolbar-btn" title="Paste from Clipboard">
			<ClipboardPaste class="h-4 w-4" />
		</button>
		<button
			@click="toggleCommandInterface"
			class="toolbar-btn"
			:class="{ 'bg-gray-700 text-cyan-300': isConsoleVisible }"
			:aria-pressed="isConsoleVisible"
			:title="`${isConsoleVisible ? 'Close' : 'Open'} Command Interface (Ctrl+Shift+D)`"
		>
			<Terminal class="h-4 w-4" />
		</button>

		<div class="toolbar-sep"></div>

		<LayoutPicker />
	</div>
</template>
<script lang="ts" setup>
import {
	ArrowDownToDot,
	ArrowUpFromDot,
	ClipboardPaste,
	Monitor,
	Octagon,
	Pause,
	Play,
	RedoDot,
	RefreshCw,
	RotateCcw,
	Terminal,
} from "lucide-vue-next";
import { inject, type Ref } from "vue";
import BreakpointsWindow from "@/app/debugger/BreakpointsWindow.vue";
import MemoryMap from "@/app/debugger/memorymap/MemoryMap.vue";
import MachineState from "@/app/debugger/MachineState.vue";
import Interrupts from "@/app/debugger/Interrupts.vue";
import LayoutPicker from "@/app/layout/LayoutPicker.vue";
import type { VirtualMachine } from "@/virtualmachine/virtualmachine.class";
import { useAppLayout } from "@/composables/useAppLayout";
import { useCmdConsole } from "@/composables/useCmdConsole";
import { useMachine } from "@/composables/useMachine";

const vm = inject<Ref<VirtualMachine>>("vm");

interface Props {
	isRunning: boolean;
}
const { isRunning } = defineProps<Props>();

const toggle = () => {
	if (isRunning) vm?.value.pause();
	else vm?.value.play();
};

const { breakOnBrk, setBreakOnBrk } = useMachine();
const toggleBreakOnBrk = () => setBreakOnBrk(!breakOnBrk.value);

const pasteFromClipboard = async () => {
	if (!vm?.value) return;

	try {
		// Read text from the system clipboard
		const text = await navigator.clipboard.readText();
		// Send to VM to simulate keystrokes
		if (text) await vm.value.typeText(text);
	} catch (err) {
		console.error("Failed to read clipboard:", err);
		// Fallback or alert if permission denied
		alert("Could not paste: Clipboard access denied or empty.");
	}
};

const { toolbarVertical } = useAppLayout();

const { isConsoleVisible } = useCmdConsole();
const toggleCommandInterface = () => {
	isConsoleVisible.value = !isConsoleVisible.value;
};
</script>
