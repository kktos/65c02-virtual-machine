<template>
	<div v-if="file" class="flex flex-col h-full min-h-0 text-xs text-gray-300">
		<div class="px-3 py-2 border-b border-gray-800 space-y-1.5">
			<div class="flex items-baseline gap-2">
				<DiskRenameField v-if="fileId && !file.deleted" :disk="disk" :id="fileId" :current="fileName">
					<span class="font-mono text-sm text-gray-100 whitespace-pre">{{ file.name }}</span>
				</DiskRenameField>
				<span v-else class="font-mono text-sm text-gray-100 whitespace-pre">{{ file.name }}</span>
				<span class="text-gray-400">{{ file.typeLabel }}</span>
				<span v-if="file.locked" class="text-amber-400">locked</span>
				<span v-if="file.deleted" class="text-red-400">deleted</span>
				<button
					v-if="fileId && disk.exportFile?.(fileId)"
					class="copy-btn ml-auto"
					title="Copy this file to another disk"
					@click="panel = { kind: 'copy', ids: [fileId] }"
				>
					<Copy class="h-3 w-3" /> Copy to…
				</button>
			</div>
			<div class="flex flex-wrap gap-x-4 gap-y-0.5 text-gray-400">
				<span v-for="[label, value] in file.fields" :key="label" class="whitespace-nowrap">
					{{ label }} <span class="text-gray-200 font-mono">{{ value }}</span>
				</span>
			</div>
			<p v-if="file.error" class="text-red-400">{{ file.error }}</p>

			<!-- Its sectors / blocks, in runs: click one to see its first in the disk -->
			<div v-for="group in groups" :key="group.label">
				<div class="flex flex-wrap items-baseline gap-1">
					<button
						v-if="group.folded !== null"
						class="flex items-center text-gray-500 hover:text-gray-300 mr-1"
						:title="group.folded ? 'Show them all' : 'Hide them'"
						@click="toggle(group.label)"
					>
						<ChevronRight class="h-3 w-3 transition-transform" :class="{ 'rotate-90': !group.folded }" />
						{{ group.label }}
					</button>
					<span v-else class="text-gray-500 mr-1">{{ group.label }}</span>
					<span class="text-gray-500 mr-1">{{ group.summary }}</span>
					<template v-if="group.folded === null">
						<button
							v-for="run in group.runs"
							:key="run.start"
							class="chip"
							:class="[`chip-${group.kind}`, run.view ? '' : 'opacity-40 cursor-default']"
							:disabled="!run.view"
							:title="runTitle(group, run)"
							@click="open(group, run)"
						>
							{{ run.label }}
						</button>
					</template>
				</div>
				<div
					v-if="group.folded === false"
					class="mt-1 ml-4 max-h-28 overflow-auto flex flex-wrap content-start gap-1 pr-1"
				>
					<button
						v-for="run in group.runs"
						:key="run.start"
						class="chip"
						:class="[`chip-${group.kind}`, run.view ? '' : 'opacity-40 cursor-default']"
						:disabled="!run.view"
						:title="runTitle(group, run)"
						@click="open(group, run)"
					>
						{{ run.label }}
					</button>
				</div>
			</div>
		</div>

		<div class="flex items-center gap-3 px-3 py-1 border-b border-gray-800 text-gray-400">
			<DiskViewerSwitch />
			<span>{{ shown.bytes.length.toLocaleString() }} bytes</span>
			<label v-if="file.loaded" class="flex items-center gap-1.5 cursor-pointer select-none">
				<input
					type="checkbox"
					v-model="asLoaded"
					class="rounded bg-gray-800 border-gray-600 text-cyan-500 focus:ring-cyan-500"
				/>
				As loaded at ${{ toHex(file.loaded.address, 4) }}
			</label>
		</div>
		<div class="flex-1 min-h-0 overflow-auto py-1">
			<component :is="current.component" :bytes="shown.bytes" :base="shown.base" />
		</div>
	</div>
</template>

<script lang="ts" setup>
import { ChevronRight, Copy } from "lucide-vue-next";
import { computed, reactive, ref, watch } from "vue";
import { useDiskEditor } from "@/composables/useDiskEditor";
import type { DiskFile, OpenedDisk } from "@/lib/disk/diskFormat.type";
import { type DiskLinkRun, linkRuns } from "@/lib/disk/diskLayout.utils";
import { toHex } from "@/lib/hex.utils";
import DiskRenameField from "./DiskRenameField.vue";
import DiskViewerSwitch from "./DiskViewerSwitch.vue";
import { useCurrentViewer } from "./viewers";

/** More runs than that in a group: folded, its count and runs said, the chips shown on demand */
const MAX_INLINE_RUNS = 12;

const props = defineProps<{ disk: OpenedDisk }>();
const { view, panel, fileTrail } = useDiskEditor();
const current = useCurrentViewer();
const asLoaded = ref(true);

const file = computed(() => {
	const v = view.value;
	return v.kind === "file" ? props.disk.readFile(v.id) : null;
});

const fileId = computed(() => (view.value.kind === "file" ? view.value.id : null));
/** Its name in its directory: the last part of its id (a ProDOS file's `name` is its whole path) */
const fileName = computed(() => fileId.value?.split("/").pop() ?? "");

/** The groups unfolded, by label: back to folded for another file */
const unfolded = reactive(new Set<string>());
watch(fileId, () => unfolded.clear());
const toggle = (label: string) => (unfolded.has(label) ? unfolded.delete(label) : unfolded.add(label));

type Group = DiskFile["groups"][number] & {
	runs: DiskLinkRun[];
	summary: string;
	/** null: few runs, shown inline; else whether they're hidden */
	folded: boolean | null;
};

const groups = computed<Group[]>(() =>
	(file.value?.groups ?? []).map((group) => {
		const runs = linkRuns(props.disk.layout, group.items);
		const unit = group.items.find((item) => item.view)?.view?.kind === "sector" ? "sector" : "block";
		const n = group.items.length;
		const summary = `${n} ${unit}${n > 1 ? "s" : ""}${runs.length > 1 ? `, ${runs.length} runs` : ""}`;
		const folded = runs.length > MAX_INLINE_RUNS ? !unfolded.has(group.label) : null;
		return { ...group, runs, summary, folded };
	}),
);

/** A run's tooltip: where it is in the file */
const runTitle = (group: Group, run: DiskLinkRun) => {
	const unit = run.view?.kind === "sector" ? "sector" : "block";
	const at = run.count > 1 ? `${unit}s ${run.start}–${run.start + run.count - 1}` : `${unit} ${run.start}`;
	return `${group.label} ${at} of the file (${run.count})`;
};

/** Its first block / sector, the raw view then stepping through the group in the file's order */
const open = (group: Group, run: DiskLinkRun) => {
	if (!run.view || !fileId.value) return;
	fileTrail.value = { fileId: fileId.value, group: group.label, kind: group.kind, items: group.items };
	view.value = run.view;
};

const shown = computed(() => {
	const f = file.value;
	if (f?.loaded && asLoaded.value) return { bytes: f.loaded.bytes, base: f.loaded.address };
	return { bytes: f?.data ?? new Uint8Array(), base: 0 };
});
</script>

<style scoped>
@reference "@/style.css";

.copy-btn {
	@apply flex items-center gap-1 px-1.5 py-px rounded border border-gray-700 text-gray-300 hover:border-cyan-500 hover:text-cyan-200;
}
.chip {
	@apply px-1 rounded font-mono text-[10px] leading-4 transition-colors;
}
.chip-index {
	@apply bg-amber-900/40 text-amber-300 hover:bg-amber-800/60;
}
.chip-data {
	@apply bg-cyan-900/40 text-cyan-300 hover:bg-cyan-800/60;
}
</style>
