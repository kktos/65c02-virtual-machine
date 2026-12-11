<template>
	<form class="entry-bar" @submit.prevent="save" @keydown.esc.prevent.stop="revert">
		<template v-if="info">
			<label class="bar-field">
				Name
				<input v-model="name" class="field w-40 font-mono" spellcheck="false" :disabled="busy" />
				<span
					v-if="taken && taken !== name.trim()"
					class="text-gray-500 font-mono"
					title="As the file system takes it"
				>
					→ {{ taken }}
				</span>
			</label>
			<label class="bar-field">
				Type
				<select
					v-model.number="fileType"
					class="field font-mono"
					:disabled="busy || info.typeFixed"
					:title="info.typeFixed ? 'A directory stays one' : 'The file type'"
				>
					<option v-if="info.typeFixed" :value="info.fileType">{{ entry.type }}</option>
					<option v-else-if="!knownType" :value="info.fileType">{{ hex(info.fileType, 2) }}</option>
					<option v-for="t in edit!.fileTypes" :key="t.value" :value="t.value">{{ t.label }}</option>
				</select>
			</label>
			<label v-if="auxType !== null" class="bar-field">
				Aux
				<input
					:value="hex(auxType, 4)"
					class="field w-16 font-mono"
					spellcheck="false"
					:disabled="busy"
					title="The aux type: a binary's load address, a text file's record length..."
					@change="auxType = parseHex(($event.target as HTMLInputElement).value, auxType ?? 0)"
				/>
			</label>
			<label class="bar-field" title="Locked: can't be renamed, written to or deleted">
				<input v-model="locked" type="checkbox" class="tick" :disabled="busy" />
				Locked
			</label>
			<button
				type="submit"
				class="bar-btn"
				:disabled="!dirty || busy"
				title="Write the changes to the disk (Enter)"
			>
				<Save class="h-3 w-3" /> Save
			</button>
			<button
				v-if="dirty"
				type="button"
				class="bar-btn"
				:disabled="busy"
				title="Drop the changes (Esc)"
				@click="revert"
			>
				Revert
			</button>
			<span
				v-if="edit!.reorder"
				class="bar-field ml-auto"
				title="Its place in the directory: ProDOS starts the first system file it finds"
			>
				<button type="button" class="bar-btn" :disabled="busy" title="Up (Alt+Up)" @click="reorder(-1)">
					<ArrowUp class="h-3 w-3" />
				</button>
				<button type="button" class="bar-btn" :disabled="busy" title="Down (Alt+Down)" @click="reorder(1)">
					<ArrowDown class="h-3 w-3" />
				</button>
			</span>
			<span v-if="error" class="text-red-400">{{ error }}</span>
		</template>
		<span v-else-if="entry.deleted" class="text-gray-500">Deleted</span>
		<span v-else-if="disk.readOnlyReason" class="text-gray-500">{{ disk.readOnlyReason }}</span>
	</form>
</template>

<script lang="ts" setup>
// The entry picked in a directory (a single click; a double click opens it): on a disk the format edits, its name, type,
// aux type, lock, written at once (Save or Enter; Esc drops them).

import { ArrowDown, ArrowUp, Save } from "lucide-vue-next";
import { computed, ref, watch } from "vue";
import { useDiskEditor } from "@/composables/useDiskEditor";
import type { DiskEntry, DiskEntryChange, OpenedDisk } from "@/lib/disk/diskFormat.type";

const props = defineProps<{ disk: OpenedDisk; entry: DiskEntry }>();
const emit = defineEmits<{ changed: [id: string] }>();
const { editEntry, reorderEntry } = useDiskEditor();

const edit = computed(() => props.disk.edit);
const info = computed(() => edit.value?.info(props.entry.id) ?? null);

const name = ref("");
const fileType = ref(0);
const auxType = ref<number | null>(null);
const locked = ref(false);
const busy = ref(false);
const error = ref<string | null>(null);

const revert = () => {
	const i = info.value;
	name.value = i?.name ?? "";
	fileType.value = i?.fileType ?? 0;
	auxType.value = i?.auxType ?? null;
	locked.value = i?.locked ?? false;
	error.value = null;
};
// Another entry, or the disk read again (saved): what it is now
watch(info, revert, { immediate: true });

const hex = (value: number, digits: number) => `$${value.toString(16).toUpperCase().padStart(digits, "0")}`;
const parseHex = (text: string, fallback: number) => {
	const value = Number.parseInt(text.trim().replace(/^\$|^0x/i, ""), 16);
	return Number.isNaN(value) ? fallback : value & 0xffff;
};

const knownType = computed(() => edit.value?.fileTypes.some((t) => t.value === info.value?.fileType));
/** The name as the file system will have it */
const taken = computed(() => (name.value.trim() ? (edit.value?.renameName(name.value.trim()) ?? "") : ""));

/** What changed: only that is written */
const change = computed((): DiskEntryChange => {
	const i = info.value;
	if (!i) return {};
	const c: DiskEntryChange = {};
	if (taken.value && taken.value !== i.name) c.name = name.value.trim();
	if (fileType.value !== i.fileType) c.fileType = fileType.value;
	if (auxType.value !== null && auxType.value !== i.auxType) c.auxType = auxType.value;
	if (locked.value !== i.locked) c.locked = locked.value;
	return c;
});
const dirty = computed(() => Object.keys(change.value).length > 0);

/** One place up / down in the directory */
const reorder = async (delta: -1 | 1) => {
	if (busy.value) return;
	busy.value = true;
	error.value = null;
	try {
		emit("changed", await reorderEntry(props.entry.id, delta));
	} catch (e) {
		error.value = (e as Error).message;
	} finally {
		busy.value = false;
	}
};
defineExpose({ reorder });

const save = async () => {
	if (!dirty.value || busy.value) return;
	busy.value = true;
	error.value = null;
	try {
		emit("changed", await editEntry(props.entry.id, change.value));
	} catch (e) {
		error.value = (e as Error).message;
	} finally {
		busy.value = false;
	}
};
</script>

<style scoped>
@reference "@/style.css";

.entry-bar {
	@apply flex flex-wrap items-center gap-x-3 gap-y-1 px-3 py-1.5 border-t border-gray-700 bg-gray-900 text-xs text-gray-400;
}
.bar-field {
	@apply inline-flex items-center gap-1.5;
}
.bar-btn {
	@apply flex items-center gap-1 px-1.5 py-px rounded border border-gray-700 text-gray-300 hover:border-cyan-500 hover:text-cyan-200 disabled:opacity-40 disabled:hover:border-gray-700 disabled:hover:text-gray-300;
}
.tick {
	@apply rounded bg-gray-800 border-gray-600 text-cyan-500 focus:ring-cyan-500 cursor-pointer;
}
</style>
