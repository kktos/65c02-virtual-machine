<template>
	<div v-if="open" class="flex flex-col h-full">
		<ScrollbackView
			class="flex-1 overflow-x-hidden"
			:logs="logs"
			@on-link="handleLinkCommand"
			:style="{ fontSize: fontSize + 'px', fontFamily: fontFamily, color: fontColor }"
		/>
		<div class="p-1">
			<div class="flex items-center gap-1">
				<Loader2 v-if="isLoading" class="w-4 h-4 text-cyan-400 animate-spin shrink-0" />
				<span v-else class="text-gray-500 font-bold select-none">{{ prompt }}</span>
				<input
					ref="inputRef"
					v-model="inputText"
					:disabled="isLoading"
					@keydown.enter="handleEnter"
					@keydown.up.prevent="handleHistoryUp"
					@keydown.down.prevent="handleHistoryDown"
					@keydown.escape.prevent="handleEscape"
					class="flex-1 bg-transparent border-none outline-none placeholder-gray-700 text-xs disabled:text-gray-500"
					:style="{ color: fontColor, fontFamily: fontFamily, caretShape: 'block' }"
					spellcheck="false"
					autocomplete="off"
				/>
			</div>
			<div v-if="isLoading && progress > 0" class="h-0.5 bg-gray-700/50 w-full mt-1 rounded">
				<div
					class="h-0.5 bg-cyan-400 rounded transition-all duration-150 ease-linear"
					:style="{ width: progress + '%' }"
				/>
			</div>
		</div>
	</div>
</template>

<script setup lang="ts">
import { Loader2 } from "lucide-vue-next";
import { computed, nextTick, ref, watch } from "vue";
import ScrollbackView from "@/components/ScrollbackView.vue";
import { useCmdConsole } from "@/composables/useCmdConsole";
import { useCommands } from "@/composables/useCommands";
import { useConsoleSettings } from "@/composables/useConsoleSettings";
import { useMachine } from "@/composables/useMachine";
import { useScrollbackBuffer } from "@/composables/useScrollbackBuffer";

const props = defineProps<{ open: boolean }>();
const { fontSize, fontFamily, fontColor } = useConsoleSettings();
const { logs, print } = useScrollbackBuffer();
const { hideConsole } = useCmdConsole();
const { isLoading, progress, executeCommand, error, commandHistory, shouldClose, isMultiLine, multiLinePrompt } =
	useCommands();
const { vm } = useMachine();

const inputText = ref("");
const inputRef = ref<HTMLInputElement | null>(null);
let tempInput = "";
const historyIndex = ref(-1);

watch(
	() => props.open,
	(open) => {
		if (open) nextTick(() => inputRef.value?.focus());
	},
	{ immediate: true },
);

const prompt = computed(() => (isMultiLine.value ? multiLinePrompt.value : "> "));

const handleEnter = async () => {
	const currentInput = inputText.value;
	// In multi-line mode, we want to be able to submit empty lines.
	if (!isMultiLine.value && !currentInput) return;

	print(prompt.value + currentInput, "input");

	// Errors are printed by executeCommand itself.
	if (!(await executeCommand(currentInput, vm.value))) error.value = "";
	if (shouldClose.value) hideConsole();

	// Only reset history tracking if we are NOT in a multi-line session
	if (!isMultiLine.value) {
		historyIndex.value = -1;
		tempInput = "";
	}
	inputText.value = "";
	nextTick(() => inputRef.value?.focus());
};

const handleLinkCommand = async (command: string) => {
	// Echo first: errors are printed by executeCommand itself, during execution.
	print(`${prompt.value} ${command}`, "input");
	if (!(await executeCommand(command, vm.value))) error.value = "";
	// Don't clear user's current input, just focus for the next command
	nextTick(() => inputRef.value?.focus());
};

// Any click in the window (title bar, scrollback, prompt) focuses the input, unless it ends a text selection.
const focusInput = () => {
	const selection = window.getSelection();
	if (!selection || selection.toString().length === 0) inputRef.value?.focus();
};

const handleHistoryUp = () => {
	if (commandHistory.value.length === 0) return;
	if (historyIndex.value === -1) {
		tempInput = inputText.value;
	}
	if (historyIndex.value < commandHistory.value.length - 1) {
		historyIndex.value++;
		inputText.value = commandHistory.value[commandHistory.value.length - 1 - historyIndex.value]!.cmd;
	}
};

const handleHistoryDown = () => {
	if (historyIndex.value >= 0) {
		historyIndex.value--;
		inputText.value = (
			historyIndex.value === -1
				? tempInput
				: commandHistory.value[commandHistory.value.length - 1 - historyIndex.value]?.cmd
		) as string;
	}
};

const handleEscape = () => {
	hideConsole();
};

defineExpose({ focusInput });
</script>
