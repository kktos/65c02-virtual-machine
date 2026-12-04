<template>
	<div class="panel-card import-card">
		<header class="panel-head">
			<FileUp class="h-4 w-4 text-cyan-400" />
			<span>Add files to {{ dirId }}</span>
			<button class="ml-auto text-gray-400 hover:text-gray-100" title="Close" @click="panel = null">
				<X class="h-4 w-4" />
			</button>
		</header>

		<p v-if="!files.length" class="text-gray-400">Pick files on the computer, or drop them on the directory.</p>
		<table v-else class="w-full">
			<thead>
				<tr class="text-gray-500">
					<th class="text-left font-normal">File</th>
					<th class="text-left font-normal">Name on the disk</th>
					<th class="text-left font-normal">Type</th>
					<th class="text-left font-normal" title="A binary's load address, a SYS's $2000…">Aux</th>
					<th />
				</tr>
			</thead>
			<tbody>
				<tr v-for="(f, i) in files" :key="i">
					<td
						class="font-mono text-gray-400 truncate max-w-36"
						:title="`${f.file.name}: ${f.file.size} bytes`"
					>
						{{ f.file.name }}
					</td>
					<td>
						<input v-model="f.name" class="field w-40 font-mono" spellcheck="false" />
						<span
							v-if="target && target.fileName(f.name) !== f.name"
							class="block text-gray-500 font-mono"
							title="As the file system takes it"
						>
							→ {{ target.fileName(f.name) }}
						</span>
					</td>
					<td>
						<select v-model.number="f.fileType" class="field font-mono">
							<option v-for="t in target?.fileTypes ?? []" :key="t.value" :value="t.value">
								{{ t.label }}
							</option>
						</select>
					</td>
					<td>
						<input
							:value="hex4(f.auxType)"
							class="field w-16 font-mono"
							spellcheck="false"
							@change="f.auxType = parseHex(($event.target as HTMLInputElement).value, f.auxType)"
						/>
					</td>
					<td>
						<button
							class="text-gray-500 hover:text-red-400"
							title="Leave it out"
							@click="files.splice(i, 1)"
						>
							<X class="h-3.5 w-3.5" />
						</button>
					</td>
				</tr>
			</tbody>
		</table>
		<p v-if="files.some((f) => f.fileType === TXT)" class="text-gray-500">
			A text file (TXT) gets ProDOS's line ends: CR.
		</p>

		<p v-if="error" class="text-red-400">{{ error }}</p>
		<ul v-if="results.length" class="space-y-0.5 max-h-40 overflow-auto font-mono">
			<li v-for="(r, i) in results" :key="i" :class="r.error ? 'text-red-400' : 'text-green-400'">
				{{ r.from }} → {{ r.error ?? r.to }}
			</li>
		</ul>
		<p v-if="results.some((r) => r.to) && inDrive" class="flex items-center gap-2 text-amber-300">
			The disk is in the drive: the machine sees the new files once it's inserted again.
			<button class="panel-btn" @click="reinsert">Insert it again</button>
		</p>

		<footer class="flex items-center gap-2 pt-1">
			<button class="panel-btn" @click="picker?.click()">Pick files…</button>
			<input ref="picker" type="file" multiple class="hidden" @change="onPicked" />
			<span class="flex-1" />
			<button class="panel-btn" @click="panel = null">Close</button>
			<button class="panel-btn panel-btn-primary" :disabled="!target || !files.length || busy" @click="add">
				Add
			</button>
		</footer>
	</div>
</template>

<script lang="ts" setup>
// Files from the computer to a directory of the disk looked at: their names, types and aux types as the file
// system will have them, editable; then written to the disk's bytes, saved to the library (as DiskCopyPanel).

import { FileUp, X } from "lucide-vue-next";
import { computed, reactive, ref } from "vue";
import { useDiskDrive } from "@/composables/useDiskDrive";
import { useDiskEditor } from "@/composables/useDiskEditor";
import { useDiskStorage } from "@/composables/useDiskStorage";
import { useMachine } from "@/composables/useMachine";
import type { DiskCopyResult } from "@/lib/disk/diskFormat.type";

const TXT = 0x04;

type ImportFile = { file: File; name: string; fileType: number; auxType: number };

const { analysis, panel, source, fetchDiskData, openWithFormats, refreshDisk } = useDiskEditor();
const { inserted, insertFromLibrary } = useDiskDrive();
const { updateDiskData } = useDiskStorage();
const { vm } = useMachine();

const target = computed(() => analysis.value?.target ?? null);
const dirId = computed(() => (panel.value?.kind === "import" ? panel.value.dirId : ""));
const files = reactive<ImportFile[]>([]);
const picker = ref<HTMLInputElement | null>(null);
const busy = ref(false);
const error = ref<string | null>(null);
const results = ref<DiskCopyResult[]>([]);
const inDrive = computed(() => !!source.value && inserted.value?.key === source.value.key);

const hex4 = (value: number) => `$${value.toString(16).toUpperCase().padStart(4, "0")}`;
const parseHex = (text: string, fallback: number) => {
	const value = Number.parseInt(text.trim().replace(/^\$|^0x/i, ""), 16);
	return Number.isNaN(value) ? fallback : value & 0xffff;
};

const addPicked = (list: File[]) => {
	for (const file of list) {
		const type = target.value?.typeFor(file.name) ?? { fileType: 0x06, auxType: 0 };
		files.push({ file, name: target.value?.fileName(file.name) ?? file.name, ...type });
	}
};

const onPicked = (e: Event) => {
	const input = e.target as HTMLInputElement;
	addPicked([...(input.files ?? [])]);
	input.value = "";
};

/** Written on the disk's bytes as the library has them (read again: what the editor shows may be older), saved */
const add = async () => {
	const src = source.value;
	if (!src || !files.length) return;
	busy.value = true;
	error.value = null;
	try {
		const { disk, data } = await fetchDiskData(src.key);
		if (disk.type === "url") throw new Error("A URL disk is fetched each time it's used: nothing to write to.");
		const opened = openWithFormats(data, disk).disk?.target;
		if (!opened) throw new Error("Files can't be written to this disk");
		const copies = await Promise.all(
			files.map(async (f) => ({
				name: f.name,
				data: opened.importData(new Uint8Array(await f.file.arrayBuffer()), f.fileType),
				fileType: f.fileType,
				auxType: f.auxType,
				locked: false,
			})),
		);
		results.value = opened.addFiles(dirId.value, copies);
		if (results.value.some((r) => r.to)) {
			await updateDiskData(
				src.key,
				data.buffer.slice(data.byteOffset, data.byteOffset + data.byteLength) as ArrayBuffer,
			);
			await refreshDisk(src.key);
		}
		// The ones written are done; the others stay, to rename and add again
		const failed = new Set(results.value.filter((r) => r.error).map((r) => r.from));
		files.splice(0, files.length, ...files.filter((f) => failed.has(f.name)));
	} catch (e) {
		error.value = (e as Error).message;
	} finally {
		busy.value = false;
	}
};

const reinsert = async () => {
	if (vm.value && source.value) await insertFromLibrary(vm.value, source.value.key);
};

if (panel.value?.kind === "import") addPicked(panel.value.files);
</script>

<style scoped>
@reference "@/style.css";

.import-card {
	@apply max-w-3xl!;
}
th,
td {
	@apply px-1 py-0.5 align-top;
}
</style>
