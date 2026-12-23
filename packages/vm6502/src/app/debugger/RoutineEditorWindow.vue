<template>
	<FloatingWindow
		:id="windowId"
		title="Routine Editor"
		:options="{
			defaultWidth: 480,
			defaultHeight: 320,
			minWidth: 320,
			minHeight: 200,
			contentScrollable: false,
			keepMounted: hasOpened,
		}"
		@open.once="hasOpened = true"
		@wheel.stop
	>
		<template #icon>
			<FileCode2 class="w-4 h-4" />
		</template>
		<template #header-buttons>
			<div class="flex items-center gap-1 text-gray-400">
				<button
					@click="decreaseFontSize"
					:disabled="fontSize <= MIN_SIZE"
					title="Decrease font size"
					class="p-1 rounded-md text-gray-400 hover:bg-gray-700 hover:text-white focus:outline-none focus:ring-1 focus:ring-inset focus:ring-cyan-500 disabled:opacity-40 disabled:pointer-events-none"
				>
					<ZoomOut class="w-4 h-4" />
				</button>
				<button
					@click="increaseFontSize"
					:disabled="fontSize >= MAX_SIZE"
					title="Increase font size"
					class="p-1 rounded-md text-gray-400 hover:bg-gray-700 hover:text-white focus:outline-none focus:ring-1 focus:ring-inset focus:ring-cyan-500 disabled:opacity-40 disabled:pointer-events-none"
				>
					<ZoomIn class="w-4 h-4" />
				</button>
			</div>
		</template>
		<RoutineEditor v-if="hasOpened" :open="isOpen(windowId)" />
	</FloatingWindow>
</template>

<script setup lang="ts">
import { FileCode2, ZoomIn, ZoomOut } from "lucide-vue-next";
import { defineAsyncComponent, ref } from "vue";
import FloatingWindow from "@/components/FloatingWindow.vue";
import { useFloatingWindows } from "@/composables/useFloatingWindows";
import { useRoutineEditorSettings } from "@/composables/useRoutineEditorSettings";

const RoutineEditor = defineAsyncComponent(() => import("./RoutineEditor.vue"));
const windowId = "routine_editor";
const { isOpen } = useFloatingWindows();
const { fontSize, MIN_SIZE, MAX_SIZE, increaseFontSize, decreaseFontSize } = useRoutineEditorSettings();
// Keep the editor's selection and pending saves across closes.
const hasOpened = ref(false);
</script>
