<template>
	<Dialog :open="!!panel" @update:open="(isOpen) => !isOpen && emit('close')">
		<DialogContent class="w-auto sm:max-w-none bg-gray-900 border-gray-700 text-gray-100">
			<DialogHeader>
				<DialogTitle class="text-sm">{{ panel?.title }}</DialogTitle>
				<DialogDescription class="sr-only">The panel of {{ panel?.title }}</DialogDescription>
			</DialogHeader>
			<component :is="component" v-if="panel && component" :target="panel.target" />
		</DialogContent>
	</Dialog>
</template>

<script lang="ts" setup>
import { computed } from "vue";
import { Dialog, DialogContent, DialogDescription, DialogHeader, DialogTitle } from "@/components/ui/dialog";
import { panelComponent } from "@/composables/useCardPanel";
import type { PanelTarget } from "@/types/panel.interface";

/** The panel shown (its component's path, see `SlotCardType.panel`), none: closed. */
export interface OpenPanel {
	title: string;
	path: string;
	target: PanelTarget;
}

const props = defineProps<{ panel?: OpenPanel }>();
const emit = defineEmits<{ close: [] }>();

const component = computed(() => (props.panel ? panelComponent(props.panel.path) : undefined));
</script>
