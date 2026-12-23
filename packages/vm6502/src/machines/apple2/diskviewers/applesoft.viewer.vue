<template>
	<div class="flex flex-col text-xs text-gray-400">
		<div class="flex flex-wrap items-center gap-3 px-3 py-1.5">
			<span class="text-gray-500">{{ listing.lines.length.toLocaleString() }} lines</span>
			<span v-if="listing.error" class="text-red-400">{{ listing.error }}</span>
		</div>

		<div ref="listRef" class="font-mono text-xs leading-5 select-text">
			<div
				v-for="line in listing.lines"
				:key="line.offset"
				class="flex gap-3 px-2 hover:bg-gray-800/60"
				:class="{ 'bg-cyan-900/60': flashed === line.number }"
				:data-line="line.number"
			>
				<span class="w-[5ch] shrink-0 text-right text-gray-500 tabular-nums">{{ line.number }}</span>
				<span class="whitespace-pre-wrap break-all text-gray-200"
					><template v-for="(part, i) in line.parts" :key="i"
						><button
							v-if="part.kind === 'ref' && part.line !== undefined && numbers.has(part.line)"
							class="text-cyan-400 hover:text-cyan-300 hover:underline"
							:title="`Go to line ${part.line}`"
							@click="goTo(part.line)"
						>
							{{ part.text }}</button
						><span v-else :class="CLASSES[part.kind]">{{ part.text }}</span></template
					></span
				>
			</div>
		</div>
	</div>
</template>

<script lang="ts" setup>
import { computed, nextTick, ref } from "vue";
import { type ApplesoftPart, listApplesoft } from "@/lib/disk/applesoft.utils";

/** A disk editor viewer (`disk.viewers` in apple.machine.ts) of a file's bytes as loaded ($0801): an Applesoft program's listing */
const props = defineProps<{ bytes: Uint8Array; base?: number }>();

const CLASSES: Record<ApplesoftPart["kind"], string> = {
	kw: "text-cyan-300",
	str: "text-amber-300",
	rem: "text-blue-400",
	ref: "text-red-400/80",
	text: "",
};

const listing = computed(() => listApplesoft(props.bytes));
const numbers = computed(() => new Set(listing.value.lines.map((l) => l.number)));

const listRef = ref<HTMLElement | null>(null);
const flashed = ref<number | null>(null);

/** Scrolls to the line, and flashes it */
const goTo = async (number: number) => {
	await nextTick();
	listRef.value?.querySelector(`[data-line="${number}"]`)?.scrollIntoView({ block: "center" });
	flashed.value = number;
	setTimeout(() => {
		if (flashed.value === number) flashed.value = null;
	}, 1200);
};
</script>
