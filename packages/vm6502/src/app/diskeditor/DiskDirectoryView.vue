<template>
	<div
		v-if="dir"
		class="flex flex-col h-full min-h-0 text-xs"
		:class="{ 'drop-on': dropping }"
		@dragover="onDragOver"
		@dragleave="dropping = false"
		@drop="onDrop"
	>
		<div ref="scroller" class="flex-1 min-h-0 overflow-auto outline-none" tabindex="0" @keydown="onKey">
			<div class="header">
				<span class="flex items-baseline gap-2">
					<DiskRenameField
						v-if="dirId"
						:disk="disk"
						:id="dirId"
						:current="dirName"
						:title="dirId === disk.root?.id ? 'Rename the volume' : 'Rename this directory'"
					>
						<span class="normal-case text-gray-200">{{ dir.title }}</span>
					</DiskRenameField>
					<button
						v-if="canCopy"
						class="copy-btn"
						:disabled="!tickedFiles.length"
						:title="
							tickedFiles.length ? 'Copy the files ticked to another disk' : 'Tick files to copy them'
						"
						@click="panel = { kind: 'copy', ids: tickedFiles }"
					>
						<Copy class="h-3 w-3" /> Copy {{ tickedFiles.length || "" }} to…
					</button>
					<button
						v-if="canImport"
						class="copy-btn"
						title="Files from the computer to this directory (or drop them here)"
						@click="openImport([])"
					>
						<FileUp class="h-3 w-3" /> Add files…
					</button>
					<button
						v-if="canDelete"
						class="copy-btn delete-btn"
						:disabled="!selected.size || confirming"
						:title="
							selected.size
								? 'Delete the files and directories ticked (Del)'
								: 'Tick files or directories to delete them'
						"
						@click="askDelete"
					>
						<Trash2 class="h-3 w-3" /> Delete {{ selected.size || "" }}…
					</button>
				</span>
				<span class="text-gray-500">
					{{ dir.where.label }}
					<button
						v-for="(link, i) in dir.where.links"
						:key="i"
						class="link font-mono mr-1"
						:disabled="!link.view"
						@click="link.view && (view = link.view)"
					>
						{{ link.label }}
					</button>
				</span>
			</div>
			<p v-if="dir.error" class="error">{{ dir.error }}</p>
			<table class="w-full">
				<thead>
					<tr>
						<th v-if="canTick" class="w-6">
							<input
								type="checkbox"
								class="tick"
								title="All of them"
								:checked="tickable.length > 0 && selected.size === tickable.length"
								:indeterminate="selected.size > 0 && selected.size < tickable.length"
								:disabled="!tickable.length"
								@change="toggleAll(($event.target as HTMLInputElement).checked)"
							/>
						</th>
						<th v-for="(col, i) in dir.columns" :key="i" :class="headClass(col.cls)">{{ col.label }}</th>
					</tr>
				</thead>
				<tbody>
					<tr
						v-for="entry in dir.entries"
						:key="entry.id"
						:data-id="entry.id"
						class="row"
						:class="{
							'opacity-50 line-through': entry.deleted,
							'row-on': entry.id === current,
							'move-on': entry.isDir && dropTarget === entry.id,
						}"
						:title="entry.title"
						:draggable="canDrag(entry)"
						@click="current = entry.id"
						@dblclick="openEntry(entry)"
						@dragstart="onDragStart($event, entry)"
						@dragend="onDragEnd"
						@dragover="entry.isDir && onMoveOver($event, entry.id)"
						@dragleave="entry.isDir && onMoveLeave($event, entry.id)"
						@drop="entry.isDir && onMoveDrop($event, entry.id)"
					>
						<td v-if="canTick" class="w-6" @click.stop>
							<input
								v-if="tickable.includes(entry.id)"
								type="checkbox"
								class="tick"
								:checked="selected.has(entry.id)"
								@change="toggle(entry.id)"
							/>
						</td>
						<td v-for="(cell, i) in entry.cells" :key="i" :class="dir.columns[i]?.cls">{{ cell }}</td>
					</tr>
				</tbody>
			</table>
		</div>
		<div v-if="confirming" class="bottom-bar" @keydown.esc.prevent.stop="cancelDelete">
			<TriangleAlert class="h-4 w-4 shrink-0 text-amber-400" />
			<span class="text-red-200">Delete {{ tickedNames }}?</span>
			<button
				ref="confirmBtn"
				class="copy-btn confirm-delete-btn"
				:disabled="deleting"
				title="Delete them from the disk (Enter)"
				@click="deleteTicked"
			>
				<Trash2 class="h-3 w-3" /> Delete
			</button>
			<button class="copy-btn" :disabled="deleting" title="Esc" @click="cancelDelete">Cancel</button>
		</div>
		<div v-else-if="moveErrors.length" class="bottom-bar">
			<TriangleAlert class="h-4 w-4 shrink-0 text-amber-400" />
			<span class="text-red-400">Not moved: {{ moveErrors.join(" · ") }}</span>
			<button class="close-btn ml-auto" title="Close" @click="moveErrors = []"><X class="h-3.5 w-3.5" /></button>
		</div>
		<div v-else-if="deleteErrors.length" class="bottom-bar">
			<span class="text-red-400">Not deleted: {{ deleteErrors.join(" · ") }}</span>
			<button class="copy-btn ml-auto" @click="deleteErrors = []">OK</button>
		</div>
		<DiskEntryBar v-else-if="currentEntry" :disk="disk" :entry="currentEntry" @changed="(id) => (current = id)" />
	</div>
</template>

<script lang="ts" setup>
import { Copy, FileUp, Trash2, TriangleAlert, X } from "lucide-vue-next";
import { computed, nextTick, ref, watch } from "vue";
import { useDiskEditor } from "@/composables/useDiskEditor";
import { useDiskMoveDrop } from "@/composables/useDiskMoveDrop";
import type { DiskEntry, OpenedDisk } from "@/lib/disk/diskFormat.type";
import DiskEntryBar from "./DiskEntryBar.vue";
import DiskRenameField from "./DiskRenameField.vue";

const props = defineProps<{ disk: OpenedDisk }>();
const { view, expanded, selected, panel, deleteEntries, moveErrors, reorderEntry } = useDiskEditor();
/** Rows dragged (the ticked ones, if the row is ticked) to a directory: the tree's, or one of this list */
const {
	canDrag,
	onDragStart,
	onDragEnd,
	onDragOver: onMoveOver,
	onDragLeave: onMoveLeave,
	onDrop: onMoveDrop,
	dropTarget,
} = useDiskMoveDrop();

const dir = computed(() => {
	const v = view.value;
	return v.kind === "dir" ? props.disk.readDir(v.id) : null;
});

/** The directory shown, its name: the last part of its id (the root's: the volume's) */
const dirId = computed(() => (view.value.kind === "dir" ? view.value.id : null));
const dirName = computed(() => dirId.value?.split("/").pop() ?? "");

/** Files can be copied off this disk: the ones of this directory that can (not a directory, not deleted) */
const canCopy = computed(() => !!props.disk.exportFile);
const copyable = computed(() => (dir.value?.entries ?? []).filter((e) => !e.isDir && !e.deleted).map((e) => e.id));
const tickedFiles = computed(() => copyable.value.filter((id) => selected.has(id)));

/** The ticked files can be deleted: the format edits the disk */
const canDelete = computed(() => !!props.disk.edit);
/** Entries are ticked to copy them (files), to delete them (directories too) */
const canTick = computed(() => canCopy.value || canDelete.value);
const tickable = computed(() =>
	canDelete.value ? (dir.value?.entries ?? []).filter((e) => !e.deleted).map((e) => e.id) : copyable.value,
);

/** Delete asked: Delete (or Enter, it has the focus) deletes the files ticked, Cancel (or Esc) doesn't */
const confirming = ref(false);
const deleting = ref(false);
const deleteErrors = ref<string[]>([]);
const confirmBtn = ref<HTMLButtonElement | null>(null);

const entryOf = (id: string) => dir.value?.entries.find((e) => e.id === id);
/** One: its name ("HELLO", "SUB/"); more: how many ("3 files", "2 files and 1 directory") */
const tickedNames = computed(() => {
	const ids = [...selected];
	if (ids.length === 1) {
		const e = entryOf(ids[0]!);
		return e ? `${e.name}${e.isDir ? "/" : ""}` : ids[0];
	}
	const dirs = ids.filter((id) => entryOf(id)?.isDir).length;
	const files = ids.length - dirs;
	const count = (n: number, one: string, many: string) => `${n} ${n === 1 ? one : many}`;
	return [files && count(files, "file", "files"), dirs && count(dirs, "directory", "directories")]
		.filter(Boolean)
		.join(" and ");
});

const askDelete = () => {
	if (!selected.size) return;
	deleteErrors.value = [];
	moveErrors.value = [];
	confirming.value = true;
	nextTick(() => confirmBtn.value?.focus());
};
const cancelDelete = () => {
	confirming.value = false;
	scroller.value?.focus();
};
const deleteTicked = async () => {
	const id = dirId.value;
	if (!id || deleting.value) return;
	deleting.value = true;
	try {
		const results = await deleteEntries([...selected], id);
		deleteErrors.value = results.filter((r) => r.error).map((r) => r.error!);
	} catch (e) {
		deleteErrors.value = [(e as Error).message];
	} finally {
		deleting.value = false;
		cancelDelete();
	}
};

/** Files from the computer can be added to this directory: the disk is writable */
const canImport = computed(() => !!props.disk.target && view.value.kind === "dir");
const dropping = ref(false);

const openImport = (files: File[]) => {
	const v = view.value;
	if (v.kind === "dir") panel.value = { kind: "import", dirId: v.id, files };
};

const hasFiles = (e: DragEvent) => !!e.dataTransfer?.types.includes("Files");
/** A file dragged over a writable directory: taken here, not by the app (which opens a dropped file) */
const onDragOver = (e: DragEvent) => {
	if (!canImport.value || !hasFiles(e)) return;
	e.preventDefault();
	e.dataTransfer!.dropEffect = "copy";
	dropping.value = true;
};
const onDrop = (e: DragEvent) => {
	dropping.value = false;
	if (!canImport.value || !hasFiles(e)) return;
	e.preventDefault();
	openImport([...(e.dataTransfer?.files ?? [])]);
};

/** The row picked (a single click): its bar edits it, a double click or Enter opens it */
const current = ref<string | null>(null);
const currentEntry = computed(() => dir.value?.entries.find((e) => e.id === current.value) ?? null);
const scroller = ref<HTMLElement | null>(null);

// A row picked: what a move said is done with
watch(current, (id) => {
	if (id) moveErrors.value = [];
});

// The ticks and the row picked are this directory's
watch(
	() => (view.value.kind === "dir" ? view.value.id : null),
	() => {
		selected.clear();
		current.value = null;
		confirming.value = false;
		deleteErrors.value = [];
		moveErrors.value = [];
	},
);

/** Up / Down pick the row above / below, Enter opens it, Del asks to delete the files ticked, Esc drops it */
const onKey = (e: KeyboardEvent) => {
	if ((e.target as HTMLElement) !== scroller.value) return;
	const entries = dir.value?.entries ?? [];
	if (e.altKey && (e.key === "ArrowDown" || e.key === "ArrowUp") && current.value && props.disk.edit?.reorder) {
		e.preventDefault();
		void reorderEntry(current.value, e.key === "ArrowDown" ? 1 : -1)
			.then((id) => (current.value = id))
			.catch((err: Error) => (moveErrors.value = [err.message]));
		return;
	}
	const at = entries.findIndex((entry) => entry.id === current.value);
	if (e.key === "ArrowDown" || e.key === "ArrowUp") {
		e.preventDefault();
		const next = entries[e.key === "ArrowDown" ? Math.min(at + 1, entries.length - 1) : Math.max(at - 1, 0)];
		if (!next) return;
		current.value = next.id;
		nextTick(() =>
			scroller.value?.querySelector(`tr[data-id="${CSS.escape(next.id)}"]`)?.scrollIntoView({ block: "nearest" }),
		);
	} else if (e.key === "Enter" && currentEntry.value) {
		e.preventDefault();
		openEntry(currentEntry.value);
	} else if ((e.key === "Delete" || e.key === "Backspace") && canDelete.value && selected.size) {
		e.preventDefault();
		askDelete();
	} else if (e.key === "Escape" && current.value) {
		e.stopPropagation();
		current.value = null;
	}
};

const toggle = (id: string) => {
	if (selected.has(id)) selected.delete(id);
	else selected.add(id);
};
const toggleAll = (on: boolean) => {
	selected.clear();
	if (on) for (const id of tickable.value) selected.add(id);
};

/** A header takes its column's width and alignment, not its cells' colours */
const headClass = (cls = "") =>
	cls
		.split(" ")
		.filter((c) => c.startsWith("w-") || c === "text-right")
		.join(" ");

const openEntry = (entry: DiskEntry) => {
	const v = view.value;
	if (v.kind !== "dir") return;
	if (entry.isDir) {
		expanded.add(v.id);
		expanded.add(entry.id);
		view.value = { kind: "dir", id: entry.id };
	} else view.value = { kind: "file", id: entry.id };
};
</script>

<style scoped>
@reference "@/style.css";

.header {
	@apply sticky top-0 z-10 flex flex-wrap items-baseline justify-between gap-2 px-3 py-1.5 bg-gray-900 border-b border-gray-800 text-[11px] uppercase font-bold tracking-wider text-gray-400;
}
.header button,
.header .text-gray-500 {
	@apply normal-case font-normal tracking-normal;
}
th {
	@apply sticky top-8 bg-gray-900 px-2 py-1 text-left text-[10px] uppercase font-semibold tracking-wider text-gray-500 border-b border-gray-800;
}
td {
	@apply px-2 py-0.5 text-gray-300;
}
.row {
	@apply cursor-pointer select-none hover:bg-gray-800;
}
.row-on,
.row-on:hover {
	@apply bg-cyan-900/50;
}
.row.move-on,
.row.move-on:hover {
	@apply bg-cyan-700/60 outline outline-1 outline-cyan-400 -outline-offset-1;
}
.link {
	@apply text-cyan-400 hover:text-cyan-300 hover:underline;
}
.error {
	@apply px-3 py-1 text-red-400;
}
.copy-btn {
	@apply flex items-center gap-1 px-1.5 py-px rounded border border-gray-700 text-gray-300 hover:border-cyan-500 hover:text-cyan-200 disabled:opacity-40 disabled:hover:border-gray-700 disabled:hover:text-gray-300;
}
.bottom-bar {
	@apply flex flex-wrap items-center gap-x-3 gap-y-1 px-3 py-1.5 border-t border-gray-700 bg-gray-900 text-xs text-gray-400;
}
.confirm-delete-btn {
	@apply border-red-600 bg-red-700 text-white hover:border-red-400 hover:bg-red-600 hover:text-white;
}
.delete-btn {
	@apply hover:border-red-500 hover:text-red-300;
}
.close-btn {
	@apply p-0.5 rounded text-gray-400 hover:bg-gray-800 hover:text-gray-100;
}
.drop-on {
	@apply outline-2 outline-dashed outline-cyan-500 -outline-offset-4;
}
.tick {
	@apply rounded bg-gray-800 border-gray-600 text-cyan-500 focus:ring-cyan-500 cursor-pointer;
}
</style>
