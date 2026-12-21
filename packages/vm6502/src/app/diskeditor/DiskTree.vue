<template>
	<ul>
		<li v-if="dir.error" class="tree-item text-red-400" :style="indent">{{ dir.error }}</li>
		<li v-for="entry in dir.entries" :key="entry.id">
			<button
				class="tree-item w-full"
				:class="{
					'tree-on': isSelected(entry),
					'opacity-50 line-through': entry.deleted,
					'move-on': entry.isDir && dropTarget === entry.id,
				}"
				:style="indent"
				:title="entry.title"
				:draggable="canDrag(entry)"
				@click="select(entry)"
				@dragstart="onDragStart($event, entry)"
				@dragend="onDragEnd"
				@dragover="entry.isDir && onDragOverDir($event, entry)"
				@dragleave="entry.isDir && onDragLeaveDir($event, entry)"
				@drop="entry.isDir && onDropDir($event, entry)"
			>
				<template v-if="entry.isDir">
					<ChevronDown v-if="expanded.has(entry.id)" class="h-3 w-3 shrink-0" @click.stop="toggle(entry)" />
					<ChevronRight v-else class="h-3 w-3 shrink-0" @click.stop="toggle(entry)" />
					<Folder class="h-3.5 w-3.5 shrink-0 text-amber-300" />
				</template>
				<template v-else>
					<span class="w-3 shrink-0"></span>
					<File class="h-3.5 w-3.5 shrink-0 text-gray-400" />
				</template>
				<span class="truncate font-mono whitespace-pre">{{ entry.displayName ?? entry.name }}</span>
				<Lock v-if="entry.locked" class="h-3 w-3 shrink-0 text-amber-400" />
				<span v-if="!entry.displayName" class="ml-auto pl-2 text-[10px] text-gray-500 font-mono">{{
					entry.type
				}}</span>
			</button>
			<DiskTree
				v-if="entry.isDir && expanded.has(entry.id) && depth < MAX_DEPTH"
				:disk="disk"
				:dir-id="entry.id"
				:depth="depth + 1"
			/>
		</li>
	</ul>
</template>

<script lang="ts" setup>
import { ChevronDown, ChevronRight, File, Folder, Lock } from "lucide-vue-next";
import { computed, onUnmounted } from "vue";
import { useDiskEditor } from "@/composables/useDiskEditor";
import { useDiskMoveDrop } from "@/composables/useDiskMoveDrop";
import type { DiskEntry, OpenedDisk } from "@/lib/disk/diskFormat.type";

const MAX_DEPTH = 16;

/** The entries of a directory, its subdirectories open below them when expanded */
const props = defineProps<{ disk: OpenedDisk; dirId: string; depth: number }>();
const { view, expanded, dragging } = useDiskEditor();
const { canDrag, onDragStart, onDragEnd, onDragOver, onDragLeave, onDrop, dropTarget } = useDiskMoveDrop();

/** Entries held over a closed directory a moment: it opens, to drop them deeper */
const OPEN_AFTER_MS = 600;
let opening: { id: string; timer: ReturnType<typeof setTimeout> } | null = null;
const stopOpening = () => {
	if (opening) clearTimeout(opening.timer);
	opening = null;
};
onUnmounted(stopOpening);

const onDragOverDir = (e: DragEvent, entry: DiskEntry) => {
	onDragOver(e, entry.id);
	if (!dragging.value || expanded.has(entry.id) || opening?.id === entry.id) return;
	stopOpening();
	opening = { id: entry.id, timer: setTimeout(() => expanded.add(entry.id), OPEN_AFTER_MS) };
};
const onDragLeaveDir = (e: DragEvent, entry: DiskEntry) => {
	onDragLeave(e, entry.id);
	if (opening?.id === entry.id && !(e.currentTarget as Node).contains(e.relatedTarget as Node | null)) stopOpening();
};
const onDropDir = (e: DragEvent, entry: DiskEntry) => {
	stopOpening();
	onDrop(e, entry.id);
};

const dir = computed(() => props.disk.readDir(props.dirId));
const indent = computed(() => ({ paddingLeft: `${0.5 + (props.depth + 1) * 0.75}rem` }));

const isSelected = (entry: DiskEntry) => {
	const v = view.value;
	return (v.kind === "dir" || v.kind === "file") && v.id === entry.id;
};

const toggle = (entry: DiskEntry) => {
	if (expanded.has(entry.id)) expanded.delete(entry.id);
	else expanded.add(entry.id);
};

const select = (entry: DiskEntry) => {
	if (entry.isDir) {
		expanded.add(entry.id);
		view.value = { kind: "dir", id: entry.id };
	} else view.value = { kind: "file", id: entry.id };
};
</script>
