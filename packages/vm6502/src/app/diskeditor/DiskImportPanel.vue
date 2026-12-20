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
		<fieldset v-else class="min-w-0" :disabled="busy || conflicts.length > 0">
			<table class="w-full">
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
								v-if="isReplaced(f)"
								class="inline-block ml-1 align-middle"
								title="A file of this name is already in the directory: it will be replaced"
							>
								<TriangleAlert class="h-3.5 w-3.5 text-red-400" />
							</span>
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
								<option
									v-if="!target?.fileTypes.some((t) => t.value === f.fileType)"
									:value="f.fileType"
								>
									{{ hex(f.fileType, 2) }}
								</option>
								<option v-for="t in target?.fileTypes ?? []" :key="t.value" :value="t.value">
									{{ t.label }}
								</option>
							</select>
						</td>
						<td>
							<input
								:value="hex(f.auxType, 4)"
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
		</fieldset>
		<p v-if="files.some((f) => f.fileType === TXT)" class="text-gray-500">
			A text file (TXT) gets ProDOS's line ends: CR.
		</p>

		<p v-if="error" class="text-red-400">{{ error }}</p>
		<p v-if="conflicts.length" role="status" class="text-amber-400">
			Replace {{ conflicts.join(", ") }} in {{ dirId }}?
		</p>
		<ul v-if="results.length" class="space-y-0.5 max-h-40 overflow-auto font-mono">
			<li v-for="(r, i) in results" :key="i" :class="r.error ? 'text-red-400' : 'text-green-400'">
				{{ r.from }} → {{ r.error ?? r.to }}
			</li>
		</ul>

		<footer v-if="conflicts.length" class="flex justify-end gap-2 pt-1">
			<button class="panel-btn" :disabled="busy" @click="panel = null">Cancel</button>
			<button class="panel-btn panel-btn-danger" :disabled="busy" @click="add(conflicts)">Replace</button>
		</footer>
		<footer v-else class="flex items-center gap-2 pt-1">
			<button class="panel-btn" :disabled="busy" @click="picker?.click()">Pick files…</button>
			<input ref="picker" type="file" multiple class="hidden" @change="onPicked" />
			<span class="flex-1" />
			<button class="panel-btn" @click="panel = null">Cancel</button>
			<button
				class="panel-btn"
				:class="replacing.length ? 'panel-btn-danger' : 'panel-btn-primary'"
				:disabled="!target || !files.length || busy"
				@click="add(replacing)"
			>
				{{ addLabel }}
			</button>
		</footer>
	</div>
</template>

<script lang="ts" setup>
// Files from the computer to a directory of the disk looked at: their names, types and aux types as the file
// system will have them, editable; then written to the disk's bytes, saved to the library (as DiskCopyPanel).

import { FileUp, TriangleAlert, X } from "lucide-vue-next";
import { computed, onBeforeUnmount, onMounted, reactive, ref } from "vue";
import { useDiskEditor } from "@/composables/useDiskEditor";
import { parseCiderName } from "@/lib/disk/diskFile.lib";
import type { DiskCopyResult } from "@/lib/disk/diskFormat.type";

const TXT = 0x04;

type ImportFile = { file: File; name: string; fileType: number; auxType: number };

const { analysis, panel, source, reading, openWithFormats, writeLibraryDisk } = useDiskEditor();

const target = computed(() => analysis.value?.target ?? null);
const dirId = computed(() => (panel.value?.kind === "import" ? panel.value.dirId : ""));
const files = reactive<ImportFile[]>([]);
const picker = ref<HTMLInputElement | null>(null);
const busy = ref(false);
const error = ref<string | null>(null);
const results = ref<DiskCopyResult[]>([]);
const conflicts = ref<string[]>([]);

/** On-disk names of the files that already exist in the directory: adding them means replacing them */
const replacing = computed(() => {
	const writer = target.value;
	const entries = analysis.value?.readDir(dirId.value).entries;
	if (!writer || !entries) return [];
	const existing = new Set(entries.filter((e) => !e.isDir && !e.deleted).map((e) => e.name));
	return [...new Set(files.map((f) => writer.fileName(f.name)).filter((name) => existing.has(name)))];
});
const isReplaced = (f: ImportFile) => replacing.value.includes(target.value?.fileName(f.name) ?? f.name);
const addLabel = computed(() => {
	if (!replacing.value.length) return "Add";
	return files.every(isReplaced) ? "Replace" : "Add / Replace";
});

const hex = (value: number, width: number) => `$${value.toString(16).toUpperCase().padStart(width, "0")}`;
const parseHex = (text: string, fallback: number) => {
	const value = Number.parseInt(text.trim().replace(/^\$|^0x/i, ""), 16);
	return Number.isNaN(value) ? fallback : value & 0xffff;
};

const addPicked = (list: File[]) => {
	for (const file of list) {
		const cider = parseCiderName(file.name);
		const name = cider?.name ?? file.name;
		const { fileType, auxType } = cider ?? target.value?.typeFor(name) ?? { fileType: 0x06, auxType: 0 };
		files.push({ file, name: target.value?.fileName(name) ?? name, fileType, auxType });
	}
};

const onPicked = (e: Event) => {
	const input = e.target as HTMLInputElement;
	addPicked([...(input.files ?? [])]);
	input.value = "";
};

/** Written on the disk's latest bytes, saved; in the drive, the machine sees the new files at once (`writeLibraryDisk`) */
const add = async (approved: readonly string[] = []) => {
	const src = source.value;
	const request = panel.value;
	if (!src || request?.kind !== "import" || !files.length || busy.value) return;
	const { dirId } = request;
	const how = reading.value;
	const pending = files.map((f) => ({ ...f }));
	busy.value = true;
	error.value = null;
	try {
		const contents = await Promise.all(pending.map(async (f) => new Uint8Array(await f.file.arrayBuffer())));
		let written: DiskCopyResult[] | undefined;
		let replacements: string[] = [];
		await writeLibraryDisk(src.key, (data, disk) => {
			if (panel.value !== request || source.value?.key !== src.key) return;
			const opened = openWithFormats(data, disk, how).disk;
			const writer = opened?.target;
			if (!writer) throw new Error("Files can't be written to this disk");

			const names = pending.map((f) => writer.fileName(f.name));
			const existing = new Set(
				opened
					.readDir(dirId)
					.entries.filter((e) => !e.isDir && !e.deleted)
					.map((e) => e.name),
			);
			replacements = [...new Set(names.filter((name) => existing.has(name)))];
			if (replacements.some((name) => !approved.includes(name))) return;

			const copies = pending.map((f, i) => ({
				name: names[i],
				data: writer.importData(contents[i], f.fileType),
				fileType: f.fileType,
				auxType: f.auxType,
				locked: false,
			}));
			written = writer.addFiles(dirId, copies, replacements);
		});
		if (!written) {
			conflicts.value = replacements;
			return;
		}
		conflicts.value = [];
		results.value = written;
		// Keep failed rows by position, since two incoming files can have the same on-disk name.
		files.splice(0, files.length, ...pending.filter((_, i) => results.value[i]?.error));
		// All copied: nothing left to show; on failures the panel stays open with the errors.
		if (!files.length) panel.value = null;
	} catch (e) {
		error.value = (e as Error).message;
	} finally {
		busy.value = false;
	}
};

/** Esc is Cancel (a field that took it for itself stops it before it gets here) */
const onKey = (e: KeyboardEvent) => {
	if (e.key === "Escape" && !e.defaultPrevented && !busy.value) panel.value = null;
};
onMounted(() => window.addEventListener("keydown", onKey));
onBeforeUnmount(() => window.removeEventListener("keydown", onKey));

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
