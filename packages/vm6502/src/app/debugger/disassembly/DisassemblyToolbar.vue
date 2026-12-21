<template>
	<div class="flex flex-wrap items-center gap-1 shrink-0 bg-gray-800 border-b border-gray-700">
		<AddressNavigator name="disassembly" @goto="(addr) => $emit('gotoAddress', addr)" />

		<div class="flex items-center">
			<button
				@click="$emit('syncToPc')"
				:class="[
					'p-1 rounded transition-colors',
					isFollowingPc
						? 'text-cyan-400 bg-cyan-400/10'
						: 'text-gray-500 hover:text-gray-300 hover:bg-gray-700',
				]"
				title="Sync with PC"
			>
				<div class="text-xs flex">
					<LockOpen class="h-4 w-4" v-if="!isFollowingPc" /><Lock v-if="isFollowingPc" class="h-4 w-4" />PC
				</div>
			</button>
			<div class="toolbar-sep"></div>
			<RunPauseButton plain />
			<button
				@click="vm?.stepOver($event.altKey)"
				:disabled="isRunning"
				class="toolbar-btn"
				:title="stepOverTitle"
			>
				<RedoDot class="h-4 w-4" />
			</button>
			<button @click="vm?.step()" :disabled="isRunning" class="toolbar-btn" :title="stepIntoTitle">
				<ArrowDownToDot class="h-4 w-4" />
			</button>
			<button @click="vm?.stepOut($event.altKey)" :disabled="isRunning" class="toolbar-btn" :title="stepOutTitle">
				<ArrowUpFromDot class="h-4 w-4" />
			</button>
			<div class="toolbar-sep"></div>
			<button
				@click="openWindow('symbol_manager')"
				title="Symbol Manager"
				class="p-1 rounded text-gray-500 transition-colors hover:text-gray-300 hover:bg-gray-700"
			>
				<Tags class="h-4 w-4" />
			</button>
			<button
				@click="openWindow('formatting_manager')"
				title="Formatting Manager"
				class="p-1 rounded text-gray-500 transition-colors hover:text-gray-300 hover:bg-gray-700"
			>
				<Binary class="h-4 w-4" />
			</button>
			<button
				ref="settingsBtnRef"
				@click="$emit('toggle-settings')"
				class="p-1 rounded text-gray-400 transition-colors hover:text-cyan-300 hover:bg-gray-700"
				title="Disassembly Options"
				:class="{ 'text-cyan-300 bg-gray-700': isSettingsOpen }"
			>
				<Settings2 class="h-4 w-4" />
			</button>
		</div>
	</div>
</template>

<script lang="ts" setup>
import { computed, ref } from "vue";
import AddressNavigator from "@/app/debugger/AddressNavigator.vue";
import RunPauseButton from "@/app/debugger/RunPauseButton.vue";
import { useFloatingWindows } from "@/composables/useFloatingWindows";
import { useMachine } from "@/composables/useMachine";
import { useSettings } from "@/composables/useSettings";
import { debuggerStepTitle } from "@/virtualmachine/debuggerShortcuts";
import { ArrowDownToDot, ArrowUpFromDot, Binary, Lock, LockOpen, RedoDot, Settings2, Tags } from "lucide-vue-next";

const props = defineProps<{
	isFollowingPc: boolean;
	hasDisassembly: boolean;
	availableScopes: string[];
	hasSelection: boolean;
	isSettingsOpen?: boolean;
}>();

const emit = defineEmits<{
	(e: "syncToPc"): void;
	(e: "gotoAddress", address: number): void;
	(e: "toggle-settings"): void;
}>();

const { open: openWindow } = useFloatingWindows();
const { vm, isRunning } = useMachine();

const { settings } = useSettings();
const stepOverTitle = computed(() => debuggerStepTitle("stepOver", settings.disassembly.shortcuts));
const stepIntoTitle = computed(() => debuggerStepTitle("stepInto", settings.disassembly.shortcuts));
const stepOutTitle = computed(() => debuggerStepTitle("stepOut", settings.disassembly.shortcuts));

const settingsBtnRef = ref<HTMLElement | null>(null);
defineExpose({ settingsBtnRef });
</script>
