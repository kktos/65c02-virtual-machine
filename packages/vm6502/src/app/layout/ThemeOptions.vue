<!-- The theme list, in the layout popover (LayoutPicker) -->
<template>
	<div class="px-2 pb-1 pt-1.5 text-[10px] font-medium uppercase tracking-wider text-gray-500">Theme</div>
	<button
		v-for="option in THEMES"
		:key="option.id"
		:data-theme="option.id"
		class="flex w-full items-center gap-2 rounded px-2 py-1.5 text-left text-xs hover:bg-gray-700"
		:class="theme === option.id ? 'text-cyan-300' : 'text-gray-300'"
		:title="option.hint"
		@click="setTheme(option.id)"
	>
		<!-- The swatch reads its own data-theme ramps: each option previews its colors -->
		<span class="flex h-4 w-7 shrink-0 overflow-hidden rounded-sm border border-gray-600">
			<span class="flex-1 bg-gray-900"></span>
			<span class="flex-1 bg-gray-700"></span>
			<span class="flex-1 bg-cyan-400"></span>
		</span>
		<span class="font-medium">{{ option.label }}</span>
		<Check v-if="theme === option.id" class="ml-auto h-3.5 w-3.5 shrink-0" />
	</button>
</template>

<script setup lang="ts">
import { Check } from "lucide-vue-next";
import { THEMES, useTheme } from "@/composables/useTheme";

const { theme, setTheme } = useTheme();
</script>
