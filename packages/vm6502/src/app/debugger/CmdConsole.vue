<template>
	<FloatingWindow
		ref="windowRef"
		id="cmd_console"
		title="Console"
		:options="{
			defaultWidth: defaultWidth,
			defaultHeight: 250,
			defaultX: 20,
			defaultY: defaultY,
			resizable: true,
			snappable: true,
			closable: true,
			collapsible: true,
			contentScrollable: false,
			keepMounted: hasOpened,
		}"
		@close="onWindowClose"
		@open.once="hasOpened = true"
		@click="content?.focusInput()"
	>
		<template #icon>
			<Terminal class="w-4 h-4" />
		</template>

		<template #header-buttons>
			<div class="flex items-center gap-1 text-gray-400">
				<TriangleAlert v-if="errorHistory.length > 0" color="#ff9a21" class="w-4 h-4" />
				<button
					@click="openRoutineEditor"
					title="Open Routine Editor"
					class="p-1 rounded-md text-gray-400 hover:bg-gray-700 hover:text-white focus:outline-none focus:ring-1 focus:ring-inset focus:ring-cyan-500"
				>
					<FileCode2 class="w-4 h-4" />
				</button>
				<button
					@click="decreaseFontSize"
					title="Decrease font size"
					class="p-1 rounded-md text-gray-400 hover:bg-gray-700 hover:text-white focus:outline-none focus:ring-1 focus:ring-inset focus:ring-cyan-500"
				>
					<ZoomOut class="w-4 h-4" />
				</button>
				<button
					@click="increaseFontSize"
					title="Increase font size"
					class="p-1 rounded-md text-gray-400 hover:bg-gray-700 hover:text-white focus:outline-none focus:ring-1 focus:ring-inset focus:ring-cyan-500"
				>
					<ZoomIn class="w-4 h-4" />
				</button>
				<button
					@click="clearConsole"
					title="Clear console"
					class="p-1 rounded-md text-gray-400 hover:bg-gray-700 hover:text-red-400 focus:outline-none focus:ring-1 focus:ring-inset focus:ring-cyan-500"
				>
					<Trash2 class="w-4 h-4" />
				</button>
			</div>
		</template>

		<CmdConsoleContent v-if="hasOpened" ref="content" :open="isOpen" />
	</FloatingWindow>
</template>

<script setup lang="ts">
import { useCmdConsole } from "@/composables/useCmdConsole";
import { useCommands } from "@/composables/useCommands";
import { useConsoleSettings } from "@/composables/useConsoleSettings";
import { computed, defineAsyncComponent, nextTick, onBeforeMount, onMounted, ref, watch } from "vue";
import { FileCode2, ZoomOut, ZoomIn, Trash2, TriangleAlert, Terminal } from "lucide-vue-next";
import { useEventBus } from "@vueuse/core";
import FloatingWindow from "@/components/FloatingWindow.vue";
import { useFloatingWindows } from "@/composables/useFloatingWindows";
import { useScrollbackBuffer } from "@/composables/useScrollbackBuffer";

const CmdConsoleContent = defineAsyncComponent(() => import("./CmdConsoleContent.vue"));
const { loadSettings, increaseFontSize, decreaseFontSize } = useConsoleSettings();

const hasOpened = ref(false);
const content = ref<InstanceType<typeof CmdConsoleContent> | null>(null);
const defaultWidth = ref(200);
const defaultY = ref(0);

const { print, printError, clear } = useScrollbackBuffer();
const windowRef = ref<InstanceType<typeof FloatingWindow> | null>(null);
const { isConsoleVisible, hideConsole, BUS_KEY } = useCmdConsole();
const { success, errorHistory } = useCommands();
const isOpen = computed(() => windowRef.value?.isOpen ?? false);

const { open } = useFloatingWindows();
const openRoutineEditor = () => open("routine_editor");

const clearConsole = () => clear();

useEventBus<string>(BUS_KEY).on((cmd: string, args: unknown[]) => {
	switch (cmd) {
		case "cls":
			clearConsole();
			break;
		case "print":
			if (args[0] === "error") printError(args[1] as string);
			else print(args[1] as string, "output", args[0] as "text" | "markdown");
			break;
	}
});

watch(
	() => isConsoleVisible.value,
	(newVal) => {
		if (newVal) {
			windowRef.value?.open();
			nextTick(() => content.value?.focusInput());
		} else {
			windowRef.value?.close();
		}
	},
);

// A run replaces the array, then pushes to it line by line (a multi-line input), and the watcher may fire
// between the lines: print only what was added since, the first output of a run after a blank line.
let printedCount = 0;
let printedAny = false;
watch(
	() => success.value,
	(outputs, previous) => {
		if (outputs !== previous) {
			printedCount = 0;
			printedAny = false;
		}
		for (const output of outputs.slice(printedCount)) {
			if (!output.content) continue;
			print(printedAny ? output.content : `\n${output.content}`, "output", output.format);
			printedAny = true;
		}
		printedCount = outputs.length;
	},
	{ deep: true },
);

const onWindowClose = () => {
	hideConsole();
};

onBeforeMount(() => {
	defaultWidth.value = window.innerWidth / 2 - 40;
	defaultY.value = window.innerHeight - 250;
});

onMounted(() => {
	loadSettings();
	isConsoleVisible.value = !!windowRef.value?.isOpen;
});
</script>
