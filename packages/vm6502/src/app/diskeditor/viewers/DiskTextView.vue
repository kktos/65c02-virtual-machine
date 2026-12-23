<template>
	<div class="font-mono text-xs leading-5 select-text">
		<div v-for="line in text.lines" :key="line.number" class="flex gap-3 px-2 hover:bg-gray-800/60">
			<span class="w-[5ch] shrink-0 text-right text-gray-500 tabular-nums">{{ line.number }}</span>
			<span class="whitespace-pre-wrap break-all text-gray-200"
				><span
					v-for="(part, i) in line.parts"
					:key="i"
					:class="part.kind === 'ctrl' ? 'text-gray-600' : ''"
					:title="part.kind === 'ctrl' ? 'A control character' : undefined"
					>{{ part.text }}</span
				></span
			>
		</div>
		<button
			v-if="text.more"
			class="mx-2 my-1 px-2 py-0.5 text-xs text-cyan-400 hover:text-cyan-300 hover:bg-gray-800 rounded"
			@click="shown += MORE"
		>
			Show more lines
		</button>
	</div>
</template>

<script lang="ts" setup>
import { computed, ref, watch } from "vue";
import { useDiskEditor } from "@/composables/useDiskEditor";
import { textLines } from "@/lib/disk/text.utils";

/** A viewer (`viewers/index.ts`): the bytes as lines of text, in the disk's charset */
const props = defineProps<{ bytes: Uint8Array; base?: number; skip?: number; raw?: boolean }>();
const { analysis } = useDiskEditor();

/** Big files render a part at a time */
const FIRST = 1000;
const MORE = 5000;
const shown = ref(FIRST);
watch(
	() => props.bytes,
	() => {
		shown.value = FIRST;
	},
);

const text = computed(() => textLines(props.bytes, analysis.value?.charset ?? "apple", shown.value));
</script>
