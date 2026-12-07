<template>
	<span v-if="editing" class="rename-field" @click.stop>
		<input
			ref="input"
			v-model="name"
			class="field w-40 font-mono normal-case"
			spellcheck="false"
			:disabled="busy"
			@keydown.enter.prevent="commit"
			@keydown.esc.prevent.stop="cancel"
			@blur="onBlur"
		/>
		<span v-if="taken && taken !== name" class="text-gray-500 font-mono" title="As the file system takes it">
			→ {{ taken }}
		</span>
		<span v-if="error" class="text-red-400 normal-case">{{ error }}</span>
	</span>
	<span v-else class="rename-field group/rename">
		<slot>{{ current }}</slot>
		<button v-if="canRename" class="rename-btn" :title="title ?? `Rename ${current}`" @click.stop="start">
			<Pencil class="h-3 w-3" />
		</button>
	</span>
</template>

<script lang="ts" setup>
// A name of the disk that can be renamed in place: its pencil, then a field (Enter renames, Esc or leaving it
// doesn't). The disk must be one the format writes (`DiskTarget.rename`).

import { Pencil } from "lucide-vue-next";
import { computed, nextTick, ref } from "vue";
import { useDiskEditor } from "@/composables/useDiskEditor";
import type { OpenedDisk } from "@/lib/disk/diskFormat.type";

const props = defineProps<{ disk: OpenedDisk; id: string; current: string; title?: string }>();
const { renameEntry } = useDiskEditor();

const canRename = computed(() => !!props.disk.target?.rename);
const editing = ref(false);
const busy = ref(false);
const name = ref("");
const error = ref<string | null>(null);
const input = ref<HTMLInputElement | null>(null);

/** The name as the file system will have it */
const taken = computed(() => (name.value.trim() ? (props.disk.target?.renameName?.(name.value.trim()) ?? "") : ""));

const start = async () => {
	name.value = props.current;
	error.value = null;
	editing.value = true;
	await nextTick();
	input.value?.select();
};

const cancel = () => {
	editing.value = false;
	error.value = null;
};

const commit = async () => {
	const text = name.value.trim();
	if (!text || busy.value) return;
	if (taken.value === props.current) return cancel();
	busy.value = true;
	error.value = null;
	try {
		await renameEntry(props.id, text);
		editing.value = false;
	} catch (e) {
		error.value = (e as Error).message;
	} finally {
		busy.value = false;
		if (editing.value) nextTick(() => input.value?.focus());
	}
};

/** Leaving the field drops the edit, unless it's renaming or says why it couldn't */
const onBlur = () => {
	if (!busy.value && !error.value) cancel();
};
</script>

<style scoped>
@reference "@/style.css";

.rename-field {
	@apply inline-flex items-baseline gap-1.5;
}
.rename-btn {
	@apply self-center text-gray-500 opacity-0 hover:text-cyan-300 focus:opacity-100 group-hover/rename:opacity-100;
}
tr:hover .rename-btn {
	@apply opacity-100;
}
</style>
