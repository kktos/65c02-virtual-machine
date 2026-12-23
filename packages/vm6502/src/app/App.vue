<template>
	<Toaster rich-colors position="top-right" />
	<LogWindow v-for="win in logWindows.values()" :key="win.id" :window-state="win" />
	<RoutineEditorWindow />
	<DiskEditorWindow />
	<!-- Mounted here, not in the disassembly view: they must stay open when switching to the memory viewer tab -->
	<template v-if="vm">
		<ManagerWindow id="symbol_manager" title="Symbol Manager" :default-width="960" :default-height="700">
			<template #icon><Tags class="h-4 w-4 text-gray-300" /></template>
			<template #default="window">
				<SymbolManager v-bind="window" @goto-address="gotoDisassembly" />
			</template>
		</ManagerWindow>
		<ManagerWindow id="formatting_manager" title="Formatting Rules" :default-width="900" :default-height="600">
			<template #icon><Binary class="h-4 w-4 text-gray-300" /></template>
			<template #default="window">
				<FormattingManager v-bind="window" @goto-address="gotoDisassembly" />
			</template>
		</ManagerWindow>
	</template>
	<CmdConsole />
	<AppLayout v-if="vm" class="bg-gray-900 text-white" :aspect="videoAspect">
		<!-- Toolbar: its width drives the @container breakpoints used inside the controls -->
		<!-- The row only wraps below 26rem, where the separators are hidden, so a separator never ends a wrapped row -->
		<!-- (a container query can't target the @container element itself, hence the inner flex row) -->
		<template #video-header>
			<div class="@container p-1 bg-gray-800">
				<!-- Along a side edge: one column, the machine name and labels dropped (the container is narrow) -->
				<div
					class="flex items-center gap-1"
					:class="toolbarVertical ? 'flex-col' : 'flex-wrap @[26rem]:flex-nowrap'"
				>
					<MachineSelector
						:class="toolbarVertical ? 'flex-col' : 'flex-1 basis-0 min-w-17'"
						:machines="availableMachines"
						:selected-machine="selectedMachine"
						@machine-selected="handleMachineSelected"
						@power-cycle="handlePowerCycle"
					/>
					<div :class="toolbarSep"></div>
					<div class="flex items-center gap-0.5" :class="{ 'flex-col': toolbarVertical }">
						<VideoControl :options="videoOptions" />
						<SoundControl />
						<GamepadControl v-if="hasGamepad" />
						<MouseControl v-if="hasMouse" />
						<DiskDriveControl v-if="hasDisk" />
						<SlotsControl />
					</div>
					<div :class="toolbarSep"></div>
					<SpeedControl />
				</div>
			</div>
		</template>

		<template #video>
			<!-- VideoOutput sizes it to 100% x 100%, aspect ratio kept (object-fit) -->
			<canvas ref="videoCanvas" class="absolute inset-0"></canvas>
			<ScreenPicker />
		</template>

		<template #toolbar>
			<DebuggerControls :isRunning="isRunning" />
		</template>

		<template #state>
			<!-- A stable gutter: the scrollbar doesn't eat into the registers (the panel's width fits them) -->
			<div class="h-full overflow-y-auto overflow-x-hidden p-2 [scrollbar-gutter:stable]">
				<!-- Registers, with the status flags beside P (the flags are part of it) -->
				<RegistersView class="min-w-0" :registers="registers" :virtual-registers="virtualRegisters" />
			</div>
		</template>

		<template #stack>
			<StackView class="h-full min-h-0" :registers="registers" />
		</template>

		<template #trace>
			<TraceView class="h-full min-h-0 min-w-0" />
		</template>

		<template #code>
			<DisassemblyView :address="registers.PC" :memory="vm.sharedMemory" :registers="registers" />
		</template>

		<template #memory>
			<MultiMemoryViewer />
		</template>
	</AppLayout>
</template>

<script setup lang="ts">
import { Binary, Tags } from "lucide-vue-next";
import { computed, defineAsyncComponent, onMounted, onUnmounted, provide, watch } from "vue";
import { Toaster } from "vue-sonner";
import "vue-sonner/style.css";
import { useMachine } from "../composables/useMachine";
import AppLayout from "./layout/AppLayout.vue";
import { useDebuggerNav } from "../composables/useDebuggerNav";
import { availableMachines } from "../machines";
import type { MachineConfig } from "../types/machine.interface";
import ScreenPicker from "./machine/ScreenPicker.vue";
import GamepadControl from "./machine/GamepadControl.vue";
import MachineSelector from "./machine/MachineSelector.vue";
import MouseControl from "./machine/MouseControl.vue";
import SoundControl from "./machine/SoundControl.vue";
import SpeedControl from "./machine/SpeedControl.vue";
import CmdConsole from "./debugger/CmdConsole.vue";
import { useCmdConsole } from "@/composables/useCmdConsole";
import { useFileDrop } from "@/composables/useFileDrop";
import { useLogWindows } from "@/composables/useLogWindows";
import RoutineEditorWindow from "@/app/debugger/RoutineEditorWindow.vue";
import DiskEditorWindow from "@/app/diskeditor/DiskEditorWindow.vue";
import ManagerWindow from "@/app/debugger/ManagerWindow.vue";
import { useDisassembly } from "@/composables/useDisassembly";
import { useAppLayout } from "@/composables/useAppLayout";
import { useMemView } from "@/composables/useMemView";
import { useVideoOptions } from "@/composables/useVideoOptions";

const LogWindow = defineAsyncComponent(() => import("@/components/LogWindow.vue"));
const FormattingManager = defineAsyncComponent(() => import("@/app/debugger/FormattingManager/FormattingManager.vue"));
const SymbolManager = defineAsyncComponent(() => import("@/app/debugger/SymbolManager/SymbolManager.vue"));
const RegistersView = defineAsyncComponent(() => import("./debugger/RegistersView.vue"));
const StackView = defineAsyncComponent(() => import("./debugger/StackView.vue"));
const TraceView = defineAsyncComponent(() => import("./debugger/TraceView.vue"));
const DisassemblyView = defineAsyncComponent(() => import("./debugger/disassembly/DisassemblyView.vue"));
const MultiMemoryViewer = defineAsyncComponent(() => import("./debugger/memoryview/MultiMemoryViewer.vue"));
const DebuggerControls = defineAsyncComponent(() => import("./debugger/DebuggerControls.vue"));
const DiskDriveControl = defineAsyncComponent(() => import("./machine/diskdrivecontrol/DiskDriveControl.vue"));
const SlotsControl = defineAsyncComponent(() => import("./machine/SlotsControl.vue"));
const VideoControl = defineAsyncComponent(() => import("./machine/VideoControl.vue"));

const { vm, registers, selectedMachine, isRunning, videoCanvas, loadMachine, virtualRegisters, videoAspect } =
	useMachine();
const videoOptions = useVideoOptions(vm);
const { showConsole } = useCmdConsole();
const { toolbarVertical, screenAlign } = useAppLayout();
// Wrapped (below 26rem), a horizontal bar hides its dividers: one never ends a row. A vertical bar never wraps
const toolbarSep = computed(() => (toolbarVertical.value ? "toolbar-sep" : "hidden @[26rem]:block toolbar-sep"));
const { logWindows } = useLogWindows();

const hasGamepad = computed(() => vm.value?.inputs.some((d) => d.type === "joystick" || d.type === "gamepad") ?? false);
// A mouse card's, while one is in a slot (VirtualMachine.inputs): a slot change powers on a new vm
const hasMouse = computed(() => vm.value?.inputs.some((d) => d.type === "mouse") ?? false);
const hasDisk = computed(() => selectedMachine.value.disk?.enabled);

const handleGlobalKeydown = (e: KeyboardEvent) => {
	// console.log("keydown", e.key, "ctrl", e.ctrlKey, "shift", e.shiftKey, "alt", e.altKey, "meta", e.metaKey);
	if (e.ctrlKey && e.shiftKey && e.key.toLowerCase() === "d") {
		e.preventDefault();
		showConsole();
	}
};

onMounted(() => window.addEventListener("keydown", handleGlobalKeydown));
onUnmounted(() => window.removeEventListener("keydown", handleGlobalKeydown));

// A file dropped anywhere: a machine's file (a BASIC listing), an .asm listing, a disk image
useFileDrop(vm);

const { setActiveTab } = useDebuggerNav();

const { requestJump } = useDisassembly();
const gotoDisassembly = (address: number) => {
	setActiveTab("disassembly");
	requestJump(address);
};

provide("vm", vm);

onMounted(() => {
	useMemView().loadLayout();
	loadMachine(selectedMachine.value);
});

// Wait for the canvas to be mounted by the AppLayout before setting it on the VM
watch(
	videoCanvas,
	(newCanvasEl) => {
		if (newCanvasEl && vm.value) vm.value.initVideo(newCanvasEl);
	},
	{ once: true },
);

// The layout's screen anchor, on every new VM (a machine or slot change builds one) and when it changes
watch([vm, screenAlign], ([currentVm, align]) => currentVm?.setVideoAlign(align), { immediate: true });

onUnmounted(() => {
	vm.value?.terminate();
});

const handleMachineSelected = (newMachine: MachineConfig) => {
	if (newMachine && newMachine.name !== vm.value?.machineConfig.name) loadMachine(newMachine);
};

const handlePowerCycle = () => {
	if (selectedMachine.value) loadMachine(selectedMachine.value);
};
</script>
