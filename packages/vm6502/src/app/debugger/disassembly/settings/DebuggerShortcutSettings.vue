<template>
	<SettingsGroup label="Debugger Shortcuts">
		<p class="px-3 py-2 text-gray-400">Click a shortcut and press a key combination to replace it. Esc cancels.</p>
		<SettingRow v-for="action in debuggerActionIds" :key="action" :label="debuggerActions[action].label" tag="div">
			<button
				type="button"
				class="min-w-20 rounded border border-gray-700 px-2 py-1 text-gray-200 hover:border-cyan-500 focus-visible:border-cyan-500"
				:class="{ 'border-cyan-500': recording === action }"
				:aria-label="debuggerActions[action].label + ' shortcut, ' + bindingLabel(action)"
				@click="startRecording(action)"
				@blur="stopRecording"
				@keydown="recordShortcut"
			>
				{{ bindingLabel(action) }}
			</button>
		</SettingRow>
		<p v-if="message" role="status" class="px-3 py-2 text-amber-300">{{ message }}</p>
		<button type="button" class="self-start px-3 py-2 text-gray-300 hover:text-cyan-300" @click="resetShortcuts">
			Reset shortcuts
		</button>
	</SettingsGroup>
</template>

<script setup lang="ts">
import { ref } from "vue";
import SettingRow from "@/components/settings/SettingRow.vue";
import SettingsGroup from "@/components/settings/SettingsGroup.vue";
import { useSettings } from "@/composables/useSettings";
import {
	conflictingDebuggerAction,
	debuggerActionIds,
	debuggerActions,
	debuggerShortcut,
	formatDebuggerShortcut,
	type DebuggerAction,
} from "@/virtualmachine/debuggerShortcuts";

const { settings } = useSettings();
const recording = ref<DebuggerAction | null>(null);
const message = ref("");

function bindingLabel(action: DebuggerAction) {
	if (recording.value === action) return "Press keys…";
	return formatDebuggerShortcut(debuggerShortcut(action, settings.disassembly.shortcuts));
}

function startRecording(action: DebuggerAction) {
	recording.value = action;
	message.value = "";
}

function stopRecording() {
	recording.value = null;
	message.value = "";
}

function recordShortcut(event: KeyboardEvent) {
	const action = recording.value;
	if (event.key === "Tab") return;
	if (!action && !event.repeat) {
		if (event.key === "Enter" || event.key === " ") event.stopPropagation();
		return;
	}
	event.preventDefault();
	event.stopPropagation();
	if (!action || event.repeat) return;

	const { code, key, ctrlKey, altKey, shiftKey, metaKey } = event;
	if (["Alt", "AltGraph", "Control", "Meta", "Shift"].includes(key)) return;
	if (key === "Escape") {
		stopRecording();
		return;
	}

	if (!code || key === "Dead" || key === "Unidentified" || (!ctrlKey && !altKey && !metaKey && !/^F\d+$/.test(key))) {
		message.value = "Use a function key or hold Control, Alt, Option, or Command.";
		return;
	}

	const shortcut = { code, key, ctrlKey, altKey, shiftKey, metaKey };
	const conflict = conflictingDebuggerAction(action, shortcut, settings.disassembly.shortcuts);
	if (conflict) {
		message.value = `That shortcut is already used by ${debuggerActions[conflict].label}.`;
		return;
	}
	settings.disassembly.shortcuts[action] = shortcut;
	stopRecording();
}

function resetShortcuts() {
	settings.disassembly.shortcuts = {};
	stopRecording();
}
</script>
