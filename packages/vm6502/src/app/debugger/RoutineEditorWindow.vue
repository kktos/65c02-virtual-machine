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
		<RoutineEditor v-if="hasOpened" :open="isOpen(windowId)" />
	</FloatingWindow>
</template>

<script setup lang="ts">
import { FileCode2 } from "lucide-vue-next";
import { defineAsyncComponent, ref } from "vue";
import FloatingWindow from "@/components/FloatingWindow.vue";
import { useFloatingWindows } from "@/composables/useFloatingWindows";

const RoutineEditor = defineAsyncComponent(() => import("./RoutineEditor.vue"));
const windowId = "routine_editor";
const { isOpen } = useFloatingWindows();
// Keep the editor's selection and pending saves across closes.
const hasOpened = ref(false);
</script>
