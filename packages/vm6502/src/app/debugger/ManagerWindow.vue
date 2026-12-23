<template>
	<FloatingWindow
		:id="id"
		:title="title"
		:options="{
			defaultWidth,
			defaultHeight,
			minWidth: 480,
			minHeight: 400,
			contentScrollable: false,
			keepMounted: openCount > 0,
		}"
		@resize="height = $event.height"
		@open="onOpen"
	>
		<template #icon><slot name="icon" /></template>
		<slot
			v-if="openCount > 0"
			:open="isOpen(id)"
			:height="height"
			:open-count="openCount"
			:should-display-disk="shouldDisplayDisk"
		/>
	</FloatingWindow>
</template>

<script setup lang="ts">
import { useKeyModifier } from "@vueuse/core";
import { ref } from "vue";
import FloatingWindow from "@/components/FloatingWindow.vue";
import { useFloatingWindows } from "@/composables/useFloatingWindows";

const props = defineProps<{ id: string; title: string; defaultWidth: number; defaultHeight: number }>();
const { isOpen } = useFloatingWindows();
const isCtrlPressed = useKeyModifier("Control");
const height = ref(props.defaultHeight);
const openCount = ref(0);
const shouldDisplayDisk = ref(false);

const onOpen = () => {
	shouldDisplayDisk.value = !!isCtrlPressed.value;
	openCount.value++;
};
</script>
