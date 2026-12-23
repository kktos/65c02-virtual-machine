<template>
	<FloatingWindow
		:id="DISK_EDITOR_ID"
		title="Disk Editor"
		:options="{
			defaultWidth: 900,
			defaultHeight: 600,
			minWidth: 560,
			minHeight: 320,
			contentScrollable: false,
			keepMounted: openCount > 0,
		}"
		@open="openCount++"
		@wheel.stop
	>
		<template #icon>
			<Disc3 class="h-4 w-4 text-gray-300" />
		</template>
		<DiskEditor v-if="openCount > 0" :open="isOpen(DISK_EDITOR_ID)" :open-count="openCount" />
	</FloatingWindow>
</template>

<script setup lang="ts">
import { Disc3 } from "lucide-vue-next";
import { defineAsyncComponent, ref } from "vue";
import FloatingWindow from "@/components/FloatingWindow.vue";
import { DISK_EDITOR_ID } from "@/composables/useDiskEditor";
import { useFloatingWindows } from "@/composables/useFloatingWindows";

const DiskEditor = defineAsyncComponent(() => import("./DiskEditor.vue"));
const { isOpen } = useFloatingWindows();
// The open event also fires when an already visible window is brought forward.
const openCount = ref(0);
</script>
