<template>
	<Popover>
		<PopoverTrigger as-child>
			<button class="toolbar-btn" title="Layout · Theme">
				<PictureInPicture2 class="h-4 w-4" />
			</button>
		</PopoverTrigger>
		<PopoverContent class="w-64 p-1 bg-gray-800 border-gray-700 text-gray-100" align="end" :side-offset="8">
			<div class="flex flex-col gap-1.5 px-2 pb-1 pt-2">
				<div class="flex items-center gap-2 text-xs text-gray-300">
					<span class="shrink-0">Toolbar</span>
					<div class="ml-auto flex gap-0.5" role="radiogroup" aria-label="Toolbar position">
						<button
							v-for="side in SIDES"
							:key="side.id"
							class="flex h-6 w-6 items-center justify-center rounded hover:bg-gray-700"
							:class="toolbarSide === side.id ? 'bg-gray-700 text-cyan-300' : 'text-gray-400'"
							role="radio"
							:aria-checked="toolbarSide === side.id"
							:title="`Toolbar on the ${side.id}`"
							@click="setToolbarSide(side.id)"
						>
							<component :is="side.icon" class="h-4 w-4" />
						</button>
					</div>
				</div>
				<div class="flex items-center gap-2 text-xs text-gray-300">
					<span class="shrink-0">Screen</span>
					<!-- A 3x3 anchor grid: where the screen sits when there is room around it -->
					<div class="ml-auto grid grid-cols-3 gap-0.5" role="radiogroup" aria-label="Screen position">
						<template v-for="y in SCREEN_ALIGN_STEPS" :key="y">
							<button
								v-for="x in SCREEN_ALIGN_STEPS"
								:key="x"
								class="flex h-4 w-5 items-center justify-center rounded hover:bg-gray-700"
								:class="isScreenAlign(x, y) ? 'bg-gray-700' : ''"
								role="radio"
								:aria-checked="isScreenAlign(x, y)"
								:title="`Screen ${alignName(x, y)}`"
								@click="setScreenAlign({ x, y })"
							>
								<span
									class="h-1.5 w-1.5 rounded-full"
									:class="isScreenAlign(x, y) ? 'bg-cyan-300' : 'bg-gray-500'"
								></span>
							</button>
						</template>
					</div>
				</div>
				<label class="flex items-center gap-2 text-xs text-gray-300">
					<span class="shrink-0">Opacity</span>
					<input
						type="range"
						class="min-w-0 flex-1 accent-cyan-500"
						:min="MIN_PANEL_OPACITY * 100"
						max="100"
						step="5"
						:value="Math.round(opacity * 100)"
						title="The windows' and panels' opacity"
						@input="setOpacity(Number(($event.target as HTMLInputElement).value) / 100)"
					/>
					<span class="w-8 text-right tabular-nums text-gray-400">{{ Math.round(opacity * 100) }}%</span>
				</label>
				<button
					class="flex items-center gap-2 rounded px-1 py-1 text-left text-xs text-gray-300 hover:bg-gray-700"
					@click="resetPanels"
				>
					<RotateCcw class="h-3.5 w-3.5" />
					Reset the panels (all open, back in place)
				</button>
			</div>

			<div class="mt-1 border-t border-gray-700">
				<ThemeOptions />
			</div>
		</PopoverContent>
	</Popover>
</template>

<script setup lang="ts">
import { PanelBottom, PanelLeft, PanelRight, PanelTop, PictureInPicture2, RotateCcw } from "lucide-vue-next";
import { Popover, PopoverContent, PopoverTrigger } from "@/components/ui/popover";
import ThemeOptions from "./ThemeOptions.vue";
import { MIN_PANEL_OPACITY, SCREEN_ALIGN_STEPS, type ToolbarSide, useAppLayout } from "@/composables/useAppLayout";

const { opacity, setOpacity, resetPanels, toolbarSide, setToolbarSide, screenAlign, setScreenAlign } = useAppLayout();

const isScreenAlign = (x: number, y: number) => screenAlign.value.x === x && screenAlign.value.y === y;
const alignName = (x: number, y: number) => {
	if (x === 0.5 && y === 0.5) return "centered";
	const v = y === 0 ? "top" : y === 1 ? "bottom" : "";
	const h = x === 0 ? "left" : x === 1 ? "right" : "";
	return [v, h].filter(Boolean).join(" ");
};

const SIDES: { id: ToolbarSide; icon: typeof PanelTop }[] = [
	{ id: "top", icon: PanelTop },
	{ id: "bottom", icon: PanelBottom },
	{ id: "left", icon: PanelLeft },
	{ id: "right", icon: PanelRight },
];
</script>
