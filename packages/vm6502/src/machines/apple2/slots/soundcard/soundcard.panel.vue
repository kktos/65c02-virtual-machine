<template>
	<div class="flex flex-col gap-3 min-h-0 text-xs text-gray-300">
		<div v-if="error" class="text-red-400">{{ error }}</div>
		<div v-else-if="!loaded" class="text-gray-500">Waiting for the machine…</div>
		<div v-else-if="!info" class="text-gray-500">No sound card there.</div>
		<template v-else>
			<div class="grid grid-cols-[auto_1fr] gap-x-3 gap-y-0.5 font-mono">
				<span class="text-gray-500">Version</span>
				<span class="cursor-help" title="VERSION ($D): what a program checks for">{{ info.version }}</span>
				<span class="text-gray-500">Sample RAM</span>
				<span>
					<span
						class="cursor-help"
						:title="`${usedBytes.toLocaleString()} / ${RAM_SIZE.toLocaleString()} bytes not 0`"
						>{{ kb(usedBytes) }} / {{ kb(RAM_SIZE) }} KB used</span
					>
					({{ percent }}%), ADDR ${{ hex(info.address, 5) }}
				</span>
				<span class="text-gray-500">Samples</span>
				<span>{{ info.samples.length }} / {{ SAMPLE_COUNT }} defined</span>
				<span class="text-gray-500">Voices</span>
				<span>
					{{ playing }} / {{ VOICE_COUNT }} playing<span v-if="info.muted" class="text-amber-400">
						· {{ mutedCount }} muted</span
					><span
						v-if="info.ended"
						class="text-gray-400 cursor-help"
						title="ENDED: the voices whose sample ended, not read yet"
						>· ended {{ bits(info.ended).join(", ") }}</span
					>
				</span>
				<span class="text-gray-500">Mixer</span>
				<span>
					master {{ info.mixer.master }}, AYs {{ info.mixer.ays }}, voices {{ info.mixer.voices }}
					<span
						class="text-gray-400 cursor-help"
						title="The AYs' channels' pans: A, B, C of the first, then the second's"
						>· pans {{ info.mixer.pans.slice(0, 3).map(panLabel).join(" ") }} |
						{{ info.mixer.pans.slice(3).map(panLabel).join(" ") }}</span
					>
				</span>
				<span class="text-gray-500">IRQ</span>
				<span>
					{{ info.irq.enabled ? "enabled" : "off"
					}}<span v-if="info.irq.pending" class="text-amber-400"> · pending</span>
				</span>
				<span class="text-gray-500">Last list</span>
				<span v-if="info.status & STATUS_ERROR" class="text-red-400"
					>error ${{ hex(info.status & STATUS_ERROR_CODE, 1) }} at CMD ${{ hex(info.cmdPtr, 4) }}</span
				>
				<span v-else>OK, CMD ${{ hex(info.cmdPtr, 4) }}</span>
			</div>

			<div class="flex border-b border-gray-700">
				<button
					v-for="tab in TABS"
					:key="tab.id"
					class="px-3 py-0.5 -mb-px border-b-2"
					:class="
						lowerTab === tab.id
							? 'border-cyan-400 text-gray-100'
							: 'border-transparent text-gray-400 hover:text-gray-200'
					"
					:title="tab.title"
					@click="lowerTab = tab.id"
				>
					{{ tab.label }}
				</button>
			</div>

			<!-- The voices: their sample, rate, volume, pan, where they are in their sample -->
			<template v-if="lowerTab === 'voices'">
				<div class="flex items-center gap-3">
					<label class="flex items-center gap-1 cursor-pointer">
						<input v-model="allVoices" type="checkbox" />
						All 32 (else those given a sample)
					</label>
					<button
						v-if="info.muted"
						class="px-1.5 rounded border border-gray-700 text-gray-400 hover:text-gray-200"
						@click="action('mute', 0)"
					>
						Unmute all
					</button>
					<button
						v-if="playing"
						class="px-1.5 rounded border border-gray-700 text-gray-400 hover:text-gray-200"
						title="STOP, all of them: not ended, nothing in ENDED"
						@click="action('stop', ALL_VOICES)"
					>
						Stop all
					</button>
				</div>
				<div class="flex-1 min-h-0 overflow-auto">
					<table class="w-full font-mono border-separate border-spacing-x-2 border-spacing-y-0.5 -mx-2">
						<thead class="text-gray-500 text-left">
							<tr>
								<th class="font-normal">#</th>
								<th class="font-normal"></th>
								<th class="font-normal">Smp</th>
								<th class="font-normal text-right">Rate</th>
								<th class="font-normal">Vol</th>
								<th class="font-normal">Pan</th>
								<th class="font-normal w-full">Position</th>
							</tr>
						</thead>
						<tbody>
							<tr v-if="!shownVoices.length">
								<td colspan="7" class="text-gray-500 font-sans">No voice given a sample yet (PLAY).</td>
							</tr>
							<tr
								v-for="voice in shownVoices"
								:key="voice.id"
								:class="[
									voice.playing ? 'text-gray-100' : 'text-gray-500',
									isMuted(voice.id) && 'opacity-50',
								]"
							>
								<td class="text-right">{{ voice.id }}</td>
								<td class="whitespace-nowrap font-sans">
									<button
										class="w-4 rounded border leading-4"
										:class="
											isMuted(voice.id)
												? 'border-amber-400 text-amber-400'
												: 'border-gray-700 hover:text-gray-200'
										"
										title="Mute: the voice plays unheard (the debugger's, not the card's)"
										@click="action('mute', info.muted ^ bit(voice.id))"
									>
										M
									</button>
									<button
										class="w-4 ml-0.5 rounded border leading-4"
										:class="
											isSolo(voice.id)
												? 'border-cyan-400 text-cyan-400'
												: 'border-gray-700 hover:text-gray-200'
										"
										title="Solo: the others muted; again, all heard"
										@click="action('mute', isSolo(voice.id) ? 0 : ALL_VOICES ^ bit(voice.id))"
									>
										S
									</button>
								</td>
								<td class="text-right">{{ voice.sampleIndex }}</td>
								<td class="text-right whitespace-nowrap">
									{{ Math.round(voice.rate).toLocaleString() }} Hz
								</td>
								<td>
									<span class="cursor-help" :title="`${voice.volume} / ${MAX_VOLUME}`">
										<span class="bar"
											><span :style="{ width: `${(voice.volume / MAX_VOLUME) * 100}%` }"></span
										></span>
									</span>
								</td>
								<td class="whitespace-nowrap">{{ panLabel(voice.pan) }}</td>
								<td>
									<span
										class="track cursor-help"
										:title="`frame ${Math.floor(voice.position).toLocaleString()} / ${voice.sample.length.toLocaleString()}${voice.direction < 0 ? ', backwards' : ''}`"
									>
										<span
											v-if="voice.sample.loopLength"
											class="loop"
											:style="{
												left: `${fraction(voice.sample.loopStart, voice.sample.length)}%`,
												width: `${fraction(voice.sample.loopLength, voice.sample.length)}%`,
											}"
										></span>
										<span
											v-if="voice.playing"
											class="head"
											:style="{ left: `${fraction(voice.position, voice.sample.length)}%` }"
										></span>
									</span>
								</td>
							</tr>
						</tbody>
					</table>
				</div>
			</template>

			<!-- The samples defined: each one's waveform, its loop, the voices playing it -->
			<template v-else-if="lowerTab === 'samples'">
				<div v-if="!info.samples.length" class="text-gray-500">No sample defined yet (SAMPLE).</div>
				<div v-else class="flex-1 min-h-0 overflow-auto flex flex-col gap-2">
					<div v-for="sample in info.samples" :key="sample.index" class="flex flex-col gap-0.5">
						<div class="font-mono flex flex-wrap gap-x-2">
							<span class="text-gray-100">#{{ sample.index }}</span>
							<span>${{ hex(sample.def.address, 5) }}</span>
							<span>{{ sample.def.length.toLocaleString() }} frames</span>
							<span v-if="sample.def.loopLength" class="text-emerald-400"
								>loop {{ sample.def.loopStart.toLocaleString() }}+{{
									sample.def.loopLength.toLocaleString()
								}}{{ sample.def.format & SampleFormat.PING_PONG ? " ping-pong" : "" }}</span
							>
							<span class="text-gray-400">{{ formatLabel(sample.def.format) }}</span>
							<span v-if="playersOf(sample.index).length" class="text-cyan-400"
								>voices {{ playersOf(sample.index).join(", ") }}</span
							>
						</div>
						<canvas
							:ref="(el) => setWaveCanvas(sample.index, el)"
							:width="OUTLINE_POINTS"
							:height="WAVE_HEIGHT"
							class="block w-full border border-gray-700 [image-rendering:pixelated]"
							:style="{ height: `${WAVE_HEIGHT}px` }"
						></canvas>
					</div>
				</div>
			</template>

			<!-- The sample RAM: 16 rows of 64K, a cell a 256-byte block -->
			<template v-else>
				<div class="flex flex-wrap items-center gap-x-3 gap-y-1">
					<span class="flex items-center gap-1"><i class="legend bg-gray-800"></i>All 0</span>
					<span class="flex items-center gap-1"><i class="legend bg-gray-400"></i>Used, no sample</span>
					<span class="flex items-center gap-1"
						><i class="legend" style="background: linear-gradient(90deg, #f472b6, #a78bfa, #34d399)"></i
						>Samples</span
					>
					<span class="flex items-center gap-1"><i class="legend bg-white"></i>ADDR</span>
				</div>
				<div class="flex-1 min-h-0 overflow-auto flex gap-1">
					<div class="flex flex-col font-mono text-gray-500 shrink-0">
						<span
							v-for="row in RAM_ROWS"
							:key="row"
							class="leading-none"
							:style="{ height: `${ROW_HEIGHT}px`, marginBottom: `${ROW_GAP}px` }"
							>${{ hex((row - 1) * ROW_BYTES, 5) }}</span
						>
					</div>
					<canvas
						ref="ramCanvas"
						:width="ROW_BLOCKS"
						:height="RAM_ROWS * (ROW_HEIGHT + ROW_GAP)"
						class="block flex-1 min-w-0 [image-rendering:pixelated] cursor-crosshair"
						:style="{ height: `${RAM_ROWS * (ROW_HEIGHT + ROW_GAP)}px` }"
						@mousemove="hoverRam"
						@mouseleave="hoveredBlock = undefined"
					></canvas>
				</div>
				<div class="h-4 shrink-0 font-mono text-gray-400">
					<template v-if="hoveredBlock !== undefined">
						${{ hex(hoveredBlock * RAM_BLOCK, 5) }}-${{ hex((hoveredBlock + 1) * RAM_BLOCK - 1, 5) }} ·
						{{ info.blocks[hoveredBlock] }} / {{ RAM_BLOCK }} bytes not 0
						<span v-if="samplesIn(hoveredBlock).length" class="text-gray-300"
							>· samples {{ samplesIn(hoveredBlock).join(", ") }}</span
						>
					</template>
				</div>
			</template>
		</template>
	</div>
</template>

<script lang="ts" setup>
import { computed, ref, watch } from "vue";
import { useCardPanel } from "@/composables/useCardPanel";
import type { PanelProps } from "@/types/panel.interface";
import { OUTLINE_POINTS, RAM_BLOCK, RAM_BLOCKS, type SoundCardInfo, sampleBytes } from "./sound.card.info";
import { SAMPLE_RAM_SIZE, STATUS_ERROR, STATUS_ERROR_CODE } from "./sound.card.regs";
import { MAX_VOLUME, PAN_CENTRE, SAMPLE_COUNT, SampleFormat, VOICE_COUNT } from "./sound.card.voices";

const props = defineProps<PanelProps>();
const { info, loaded, error, action } = useCardPanel<SoundCardInfo>(props.target);

const RAM_SIZE = SAMPLE_RAM_SIZE;
const ALL_VOICES = -1;

const TABS = [
	{ id: "voices", label: "Voices", title: "The 32 voices: what they play, where they are" },
	{ id: "samples", label: "Samples", title: "The samples defined, their waveforms" },
	{ id: "ram", label: "Sample RAM", title: "The 1M of sample RAM, by blocks of 256 bytes" },
] as const;
const lowerTab = ref<(typeof TABS)[number]["id"]>("voices");

const hex = (value: number, width: number) => value.toString(16).toUpperCase().padStart(width, "0");
const kb = (bytes: number) => {
	const value = bytes / 1024;
	return Number.isInteger(value) ? value.toString() : value.toFixed(1);
};
const bit = (index: number) => 1 << index;
/** The bits set of a mask, by number */
const bits = (mask: number) => Array.from({ length: 32 }, (_, index) => index).filter((index) => mask & bit(index));
/** A pan as L, C, R, or how far from the centre: L64, R32 */
const panLabel = (pan: number) => {
	if (pan === PAN_CENTRE) return "C";
	if (pan === 0) return "L";
	if (pan === 255) return "R";
	return pan < PAN_CENTRE ? `L${PAN_CENTRE - pan}` : `R${pan - PAN_CENTRE}`;
};
const fraction = (part: number, whole: number) => (whole ? Math.min(100, Math.max(0, (part / whole) * 100)) : 0);
const formatLabel = (format: number) =>
	["8-bit signed", "8-bit unsigned", "16-bit signed", "?"][format & SampleFormat.FORMAT];

const usedBytes = computed(() => (info.value ? info.value.blocks.reduce((sum, used) => sum + used, 0) : 0));
const percent = computed(() => ((usedBytes.value / RAM_SIZE) * 100).toFixed(1));

const voices = computed(() => (info.value?.voices ?? []).map((voice, id) => ({ ...voice, id })));
const playing = computed(() => voices.value.filter((voice) => voice.playing).length);
const mutedCount = computed(() => bits(info.value?.muted ?? 0).length);
const allVoices = ref(false);
const shownVoices = computed(() =>
	allVoices.value ? voices.value : voices.value.filter((voice) => voice.playing || voice.sample.length),
);
const isMuted = (id: number) => ((info.value?.muted ?? 0) & bit(id)) !== 0;
/** Every voice but this one muted */
const isSolo = (id: number) => (info.value?.muted ?? 0) === (ALL_VOICES ^ bit(id));

/** The voices playing a sample (its number at PLAY) */
const playersOf = (index: number) =>
	voices.value.filter((voice) => voice.playing && voice.sampleIndex === index).map((voice) => voice.id);

/* The waveforms: a canvas a sample defined */

const WAVE_HEIGHT = 40;
const waveCanvases = new Map<number, HTMLCanvasElement>();
const setWaveCanvas = (index: number, el: unknown) => {
	if (el instanceof HTMLCanvasElement) waveCanvases.set(index, el);
	else waveCanvases.delete(index);
};

const drawWaves = () => {
	if (!info.value || lowerTab.value !== "samples") return;
	for (const sample of info.value.samples) {
		const ctx = waveCanvases.get(sample.index)?.getContext("2d");
		if (!ctx) continue;
		const { outline, def } = sample;
		const points = outline.length / 2;
		const width = OUTLINE_POINTS;
		const mid = WAVE_HEIGHT / 2;
		const toX = (frame: number) => (frame / def.length) * width;
		ctx.fillStyle = "#111827";
		ctx.fillRect(0, 0, width, WAVE_HEIGHT);
		if (def.loopLength) {
			ctx.fillStyle = "rgba(52, 211, 153, 0.15)";
			ctx.fillRect(toX(def.loopStart), 0, toX(def.loopLength), WAVE_HEIGHT);
		}
		ctx.fillStyle = "#374151";
		ctx.fillRect(0, mid, width, 1);
		ctx.fillStyle = "#e5e7eb";
		const slice = width / points;
		for (let point = 0; point < points; point++) {
			const top = mid - (outline[point * 2 + 1]! / 128) * mid;
			const bottom = mid - (outline[point * 2]! / 128) * mid;
			ctx.fillRect(point * slice, top, Math.max(1, slice), Math.max(1, bottom - top));
		}
		ctx.fillStyle = "#22d3ee";
		for (const voice of voices.value)
			if (voice.playing && voice.sampleIndex === sample.index)
				ctx.fillRect(Math.min(width - 1, toX(voice.position)), 0, 1, WAVE_HEIGHT);
	}
};

watch([info, lowerTab], drawWaves, { flush: "post" });

/* The sample RAM's map */

const ROW_BYTES = 0x10000;
const ROW_BLOCKS = ROW_BYTES / RAM_BLOCK;
const RAM_ROWS = RAM_BLOCKS / ROW_BLOCKS;
const ROW_HEIGHT = 14;
const ROW_GAP = 2;
const ramCanvas = ref<HTMLCanvasElement>();

/** A sample's hue: its number spread on the colour wheel */
const sampleHue = (index: number) => (index * 137.5) % 360;

/** The samples in each block (their bytes' blocks) */
const blockSamples = computed(() => {
	const owners: number[][] = Array.from({ length: RAM_BLOCKS }, () => []);
	for (const { index, def } of info.value?.samples ?? []) {
		const first = Math.floor(def.address / RAM_BLOCK);
		const last = Math.floor((def.address + sampleBytes(def) - 1) / RAM_BLOCK);
		for (let block = first; block <= last; block++) owners[block % RAM_BLOCKS]!.push(index);
	}
	return owners;
});
const samplesIn = (block: number) => blockSamples.value[block] ?? [];

const drawRam = () => {
	const ctx = ramCanvas.value?.getContext("2d");
	if (!ctx || !info.value) return;
	const { blocks, address } = info.value;
	ctx.clearRect(0, 0, ROW_BLOCKS, RAM_ROWS * (ROW_HEIGHT + ROW_GAP));
	for (let block = 0; block < RAM_BLOCKS; block++) {
		const used = blocks[block]! / RAM_BLOCK;
		const owner = samplesIn(block)[0];
		const light = 25 + used * 45;
		ctx.fillStyle =
			owner !== undefined ? `hsl(${sampleHue(owner)} 70% ${light}%)` : used ? `hsl(220 9% ${light}%)` : "#1f2937";
		const x = block % ROW_BLOCKS;
		const y = Math.floor(block / ROW_BLOCKS) * (ROW_HEIGHT + ROW_GAP);
		ctx.fillRect(x, y, 1, ROW_HEIGHT);
	}
	const at = Math.floor(address / RAM_BLOCK);
	ctx.fillStyle = "#ffffff";
	ctx.fillRect(at % ROW_BLOCKS, Math.floor(at / ROW_BLOCKS) * (ROW_HEIGHT + ROW_GAP), 1, ROW_HEIGHT);
};

watch([info, lowerTab, ramCanvas], drawRam, { flush: "post" });

const hoveredBlock = ref<number>();
const hoverRam = (event: MouseEvent) => {
	const target = event.currentTarget as HTMLCanvasElement;
	const x = Math.floor((event.offsetX * ROW_BLOCKS) / target.clientWidth);
	const row = Math.floor(event.offsetY / (ROW_HEIGHT + ROW_GAP));
	const inRow = event.offsetY % (ROW_HEIGHT + ROW_GAP) < ROW_HEIGHT;
	hoveredBlock.value =
		inRow && x >= 0 && x < ROW_BLOCKS && row >= 0 && row < RAM_ROWS ? row * ROW_BLOCKS + x : undefined;
};
</script>

<style scoped>
.legend {
	display: inline-block;
	width: 10px;
	height: 10px;
}
.bar {
	display: inline-block;
	width: 40px;
	height: 6px;
	background: #1f2937;
	vertical-align: middle;
}
.bar > span {
	display: block;
	height: 100%;
	background: #9ca3af;
}
.track {
	position: relative;
	display: block;
	height: 8px;
	background: #1f2937;
}
.track .loop {
	position: absolute;
	top: 0;
	bottom: 0;
	background: rgba(52, 211, 153, 0.35);
}
.track .head {
	position: absolute;
	top: -1px;
	bottom: -1px;
	width: 2px;
	background: #22d3ee;
}
</style>
