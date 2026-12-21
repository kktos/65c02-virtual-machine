<template>
	<button
		type="button"
		@click="toggle"
		class="toolbar-btn text-white"
		:class="{
			'bg-red-600 hover:bg-red-500': isRunning && !plain,
			'bg-green-600 hover:bg-green-500': !isRunning && !plain,
		}"
		:title="`${isRunning ? 'Pause' : 'Run'} (${shortcut})`"
	>
		<Pause v-if="isRunning" class="h-4 w-4" :class="{ 'text-red-400': plain }" />
		<Play v-else class="h-4 w-4" :class="{ 'text-green-400': plain }" />
	</button>
</template>

<script setup lang="ts">
import { computed } from "vue";
import { Pause, Play } from "lucide-vue-next";
import { useMachine } from "@/composables/useMachine";
import { useSettings } from "@/composables/useSettings";
import { debuggerShortcut, formatDebuggerShortcut } from "@/virtualmachine/debuggerShortcuts";

defineProps<{ plain?: boolean }>();

const { vm, isRunning } = useMachine();
const { settings } = useSettings();
const shortcut = computed(() => formatDebuggerShortcut(debuggerShortcut("runPause", settings.disassembly.shortcuts)));

function toggle() {
	if (isRunning.value) vm.value?.pause();
	else vm.value?.play();
}
</script>
