<template>
	<ResizablePanelGroup v-if="open" direction="horizontal" auto-save-id="routineEditorPanelLayout">
		<ResizablePanel :default-size="15" class="flex flex-col">
			<div class="flex-grow overflow-y-auto">
				<ul v-if="routineNames.length > 0 || isCreating">
					<li
						v-if="isCreating"
						class="px-3 py-2 text-xs cursor-pointer hover:bg-gray-700 flex items-center h-8"
					>
						<input
							ref="createInputRef"
							v-model="renamingInput"
							@blur="finishCreation"
							@keydown.enter="finishCreation"
							@keydown.esc="cancelCreation"
							class="w-full bg-gray-800 text-white px-1 border border-cyan-500 outline-none rounded h-6"
							placeholder="NAME or NAMESPACE::NAME"
						/>
					</li>
					<template v-for="row in listRows" :key="row.key">
						<li
							v-if="row.type === 'namespace'"
							@click="toggleNamespace(row.namespace)"
							class="px-2 h-7 text-xs font-semibold text-gray-300 cursor-pointer hover:bg-gray-700 flex items-center gap-1 select-none"
							:title="`Namespace '${row.namespace}'`"
						>
							<ChevronRight v-if="row.collapsed" class="w-3 h-3 shrink-0" />
							<ChevronDown v-else class="w-3 h-3 shrink-0" />
							<Folder v-if="row.collapsed" class="w-3.5 h-3.5 shrink-0 text-amber-400/80" />
							<FolderOpen v-else class="w-3.5 h-3.5 shrink-0 text-amber-400/80" />
							<span class="truncate">{{ row.namespace }}</span>
							<span class="ml-auto shrink-0 font-normal text-gray-500">{{ row.count }}</span>
						</li>
						<li
							v-else
							@click="selectRoutine(row.name)"
							@dblclick="startRenaming(row.name)"
							class="py-2 text-xs cursor-pointer hover:bg-gray-700 flex items-center h-8"
							:class="[
								row.indented ? 'ml-4 pl-3 pr-3 border-l border-gray-700' : 'px-3',
								{ 'bg-indigo-800/50': row.name === selectedRoutineName },
							]"
							:title="row.name"
						>
							<input
								v-if="renamingRoutineName === row.name"
								ref="renameInputRef"
								v-model="renamingInput"
								@blur="finishRenaming"
								@keydown.enter="finishRenaming"
								@keydown.esc="cancelRenaming"
								@click.stop
								class="w-full bg-gray-800 text-white px-1 border border-cyan-500 outline-none rounded h-6"
							/>
							<template v-else>
								<FileCode2 v-if="row.indented" class="w-3 h-3 mr-1.5 shrink-0 text-gray-500" />
								<span class="truncate w-full">{{ row.label }}</span>
								<span
									v-if="isRoutineReadonly(row.name)"
									class="shrink-0 text-amber-400"
									title="Read-only: part of the machine sources"
								>
									<Lock class="w-3 h-3" />
								</span>
							</template>
						</li>
					</template>
				</ul>
				<div v-else class="px-3 py-2 text-xs text-gray-500 italic">No routines defined.</div>
			</div>
			<!-- Toolbar -->
			<div class="p-2 border-t border-gray-700 flex justify-end gap-2 bg-gray-900">
				<button
					@click="createRoutine"
					class="p-1 text-gray-400 hover:text-white hover:bg-gray-700 rounded"
					title="New Routine"
				>
					<Plus class="w-4 h-4" />
				</button>
				<button
					@click="duplicateSelectedRoutine"
					class="p-1 text-gray-400 hover:text-white hover:bg-gray-700 rounded disabled:opacity-40 disabled:pointer-events-none"
					title="Duplicate Routine (editable copy)"
					:disabled="!selectedRoutineName"
				>
					<Copy class="w-4 h-4" />
				</button>
				<button
					@click="deleteSelectedRoutine"
					class="p-1 text-gray-400 hover:text-red-400 hover:bg-gray-700 rounded disabled:opacity-40 disabled:pointer-events-none"
					:title="selectedIsReadonly ? 'Read-only routines cannot be deleted' : 'Delete Routine'"
					:disabled="!selectedRoutineName || selectedIsReadonly"
				>
					<Trash2 class="w-4 h-4" />
				</button>
			</div>
		</ResizablePanel>

		<ResizableHandle />

		<ResizablePanel>
			<div v-if="selectedRoutineName" class="flex flex-col h-full">
				<div class="flex items-center gap-2 p-2 border-b border-gray-700 bg-gray-900/30">
					<span class="text-xs text-gray-500 font-mono select-none">ARGS:</span>
					<input
						v-model="editableArgs"
						:readonly="selectedIsReadonly"
						class="flex-grow bg-transparent text-yellow-200 text-xs font-mono outline-none placeholder-gray-700"
						placeholder="e.g. @addr @val"
					/>
					<span
						v-if="selectedIsReadonly"
						class="flex items-center gap-1 shrink-0 text-[10px] font-bold tracking-wider text-amber-400 select-none"
						title="Part of the machine sources: changes would be lost at the next restart"
					>
						<Lock class="w-3 h-3" />
						READ-ONLY
					</span>
				</div>
				<div class="flex-grow min-h-0 overflow-hidden">
					<Codemirror
						v-model="editableContent"
						:placeholder="`Editing routine '${selectedRoutineName}'...`"
						:extensions="extensions"
						:autofocus="!selectedIsReadonly"
						:disabled="selectedIsReadonly"
						:indent-with-tab="true"
						:tab-size="2"
						class="h-full"
						style="font-family: monospace"
					/>
				</div>
			</div>
			<div v-else class="flex items-center justify-center h-full text-gray-500 text-sm">
				Select a routine to edit.
			</div>
		</ResizablePanel>
	</ResizablePanelGroup>
</template>

<script lang="ts" setup>
import { ref, watch, computed, nextTick } from "vue";
import { Codemirror } from "vue-codemirror";
import { vsCodeDark } from "@fsegurai/codemirror-theme-vscode-dark";
import { useRoutines, splitRoutineName } from "@/composables/useRoutines";
import { useRoutineEditorSettings } from "@/composables/useRoutineEditorSettings";
import { ChevronDown, ChevronRight, Copy, FileCode2, Folder, FolderOpen, Lock, Plus, Trash2 } from "lucide-vue-next";
import { shellRoutine } from "@/lib/codemirror/routine";
import ResizableHandle from "../../components/ui/resizable/ResizableHandle.vue";
import ResizablePanel from "../../components/ui/resizable/ResizablePanel.vue";
import ResizablePanelGroup from "../../components/ui/resizable/ResizablePanelGroup.vue";

defineProps<{ open: boolean }>();

const { fontSize } = useRoutineEditorSettings();

const { getRoutineNames, getRoutine, setRoutine, deleteRoutine, routineExists, isRoutineReadonly, uniqueRoutineName } =
	useRoutines();

const routineNames = computed(() => getRoutineNames().sort());

type ListRow =
	| { type: "namespace"; key: string; namespace: string; collapsed: boolean; count: number }
	| { type: "routine"; key: string; name: string; label: string; indented: boolean };

/** Namespaces folded in the tree */
const collapsedNamespaces = ref(new Set<string>());
const toggleNamespace = (namespace: string) => {
	const set = new Set(collapsedNamespaces.value);
	if (!set.delete(namespace)) set.add(namespace);
	collapsedNamespaces.value = set;
};

/** The global routines first, then each namespace as a folder holding its routines */
const listRows = computed(() => {
	const byNamespace = new Map<string, string[]>();
	for (const name of routineNames.value) {
		const { namespace } = splitRoutineName(name);
		byNamespace.set(namespace, [...(byNamespace.get(namespace) ?? []), name]);
	}
	const namespaces = [...byNamespace.keys()].sort((a, b) => (a === "" ? -1 : b === "" ? 1 : a.localeCompare(b)));

	const rows: ListRow[] = [];
	for (const namespace of namespaces) {
		const names = byNamespace.get(namespace) ?? [];
		const collapsed = collapsedNamespaces.value.has(namespace);
		if (namespace !== "")
			rows.push({ type: "namespace", key: `ns:${namespace}`, namespace, collapsed, count: names.length });
		if (collapsed) continue;
		for (const name of names)
			rows.push({
				type: "routine",
				key: name,
				name,
				label: splitRoutineName(name).name,
				indented: namespace !== "",
			});
	}
	return rows;
});

const selectedRoutineName = ref<string | null>(null);
const editableContent = ref("");
const editableArgs = ref("");
const selectedIsReadonly = computed(() => !!selectedRoutineName.value && isRoutineReadonly(selectedRoutineName.value));

const extensions = [shellRoutine(), vsCodeDark];

// Renaming state
const renamingRoutineName = ref<string | null>(null);
const renamingInput = ref("");
const renameInputRef = ref<HTMLInputElement | null>(null);
const isCreating = ref(false);
const createInputRef = ref<HTMLInputElement | null>(null);

const createRoutine = () => {
	cancelRenaming();
	selectedRoutineName.value = null;
	editableContent.value = "";
	editableArgs.value = "";
	isCreating.value = true;
	renamingInput.value = "";
	nextTick(() => createInputRef.value?.focus());
};

const finishCreation = () => {
	if (!isCreating.value) return;
	const name = renamingInput.value.trim();
	if (!name) {
		cancelCreation();
		return;
	}
	if (routineExists(name)) {
		alert(`Routine '${name}' already exists.`);
		nextTick(() => createInputRef.value?.focus());
		return;
	}
	setRoutine(name, []);
	selectRoutine(name);
	isCreating.value = false;
};

/** Editable copy of the selected routine (the way to customise a read-only one), ready to be renamed */
const duplicateSelectedRoutine = () => {
	const source = selectedRoutineName.value;
	const routine = source ? getRoutine(source) : undefined;
	if (!source || !routine) return;

	const name = uniqueRoutineName(`${source}_copy`);
	setRoutine(name, [...routine.lines], [...routine.args], { readonly: false });
	selectRoutine(name);
	startRenaming(name);
};

const cancelCreation = () => {
	isCreating.value = false;
	renamingInput.value = "";
};

const deleteSelectedRoutine = () => {
	if (selectedRoutineName.value && !selectedIsReadonly.value) {
		if (confirm(`Delete routine '${selectedRoutineName.value}'?`)) {
			deleteRoutine(selectedRoutineName.value);
			selectedRoutineName.value = null;
			editableContent.value = "";
			editableArgs.value = "";
		}
	}
};

const startRenaming = (name: string) => {
	if (isRoutineReadonly(name)) return;
	cancelCreation();
	renamingRoutineName.value = name;
	renamingInput.value = name;
	nextTick(() => renameInputRef.value?.focus());
};

const finishRenaming = () => {
	if (!renamingRoutineName.value) return;
	const oldName = renamingRoutineName.value;
	const newName = renamingInput.value.trim();

	if (newName && newName !== oldName) {
		if (routineExists(newName)) {
			alert(`Routine '${newName}' already exists.`);
		} else {
			const content = getRoutine(oldName) || [];
			setRoutine(newName, content.lines, content.args);
			deleteRoutine(oldName);
			selectRoutine(newName);
		}
	}
	renamingRoutineName.value = null;
};

const cancelRenaming = () => {
	renamingRoutineName.value = null;
};

const selectRoutine = (name: string) => {
	selectedRoutineName.value = name;
	// a routine selected (created, renamed) in a folded namespace shows
	const { namespace } = splitRoutineName(name);
	if (collapsedNamespaces.value.has(namespace)) toggleNamespace(namespace);
	const content = getRoutine(name);
	editableContent.value = content ? content.lines.join("\n") : "";
	editableArgs.value = content ? content.args.join(" ") : "";
};

let debounceTimer: number | null = null;
watch([editableContent, editableArgs], () => {
	if (debounceTimer) clearTimeout(debounceTimer);
	debounceTimer = window.setTimeout(() => {
		if (selectedRoutineName.value && !selectedIsReadonly.value) {
			const lines = editableContent.value.split("\n");
			const args = editableArgs.value
				.trim()
				.split(/\s+/)
				.filter((s) => s.length > 0);
			setRoutine(selectedRoutineName.value, lines, args);
		}
	}, 500);
});

watch(routineNames, (newNames) => {
	if (selectedRoutineName.value && !newNames.includes(selectedRoutineName.value)) {
		selectedRoutineName.value = null;
		editableContent.value = "";
		editableArgs.value = "";
	}
});
</script>

<style scoped>
:deep(.cm-editor) {
	height: 100%;
	/* the theme sets its own size: the zoom buttons' one must win */
	font-size: v-bind("`${fontSize}px`") !important;
}
</style>
