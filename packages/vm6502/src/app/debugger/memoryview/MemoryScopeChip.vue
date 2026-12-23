<!--
  MemoryScopeChip — which memory a viewer shows at its address (ROM, LC bank 2, aux RAM...): one chip in the
  toolbar, its menu the choices that matter at this address only (the machine's options declaring `forAddress`).
-->
<template>
	<Popover v-if="chip" v-model:open="isOpen">
		<PopoverTrigger as-child>
			<button
				type="button"
				class="flex items-center gap-1 h-5 px-1.5 rounded border text-[10px] font-medium whitespace-nowrap transition-colors"
				:class="
					chip.forced
						? 'bg-cyan-900/40 border-cyan-700/50 text-cyan-100 hover:bg-cyan-900/70'
						: 'bg-gray-700/40 border-gray-600 text-gray-300 hover:text-cyan-300'
				"
				:title="
					chip.forced
						? 'Memory view forced: click to change'
						: 'Memory shown at this address: click to pick another bank or view'
				"
			>
				<Layers class="h-3 w-3" />
				{{ chip.text }}
				<ChevronDown class="h-3 w-3 opacity-60" />
			</button>
		</PopoverTrigger>
		<PopoverContent
			class="w-auto p-2 bg-gray-800 border-gray-700 text-gray-200 text-xs"
			align="start"
			:side-offset="6"
		>
			<div class="mb-1 text-[10px] uppercase tracking-wider text-gray-400">
				Memory at {{ formatAddress(address) }}
			</div>
			<SettingRow v-for="opt in options" :key="opt.id" :label="opt.label">
				<!-- An address carrying its bank ($2:2000): none of the views is selected, picking one drops the bank -->
				<SegmentControl
					v-if="opt.id === BANK_OPTION && bank > 0 && opt.options"
					:options="opt.options"
					@update:model-value="emit('pick-bank', $event as string)"
				/>
				<SegmentControl
					v-else-if="opt.type === 'select' && opt.options"
					:options="opt.options"
					:model-value="overrides[opt.id] as string | number"
					@update:model-value="setValue(opt.id, $event)"
				/>
			</SettingRow>
			<button
				v-if="chip.forced"
				type="button"
				class="mt-2 w-full text-left text-[10px] uppercase tracking-widest text-gray-500 hover:text-red-400"
				@click="resetViews"
			>
				↺ Back to what the CPU sees
			</button>
		</PopoverContent>
	</Popover>
</template>

<script lang="ts" setup>
import { ChevronDown, Layers } from "lucide-vue-next";
import { computed, inject, type Ref, ref } from "vue";
import SegmentControl from "@/components/settings/SegmentControl.vue";
import SettingRow from "@/components/settings/SettingRow.vue";
import { Popover, PopoverContent, PopoverTrigger } from "@/components/ui/popover";
import { formatAddress } from "@/lib/hex.utils";
import { addressBank, BANK_OPTION, scopeChip, scopeOptionsAt } from "@/lib/memory-scope.lib";
import type { DebugGroup } from "@/types/machine.interface";
import type { VirtualMachine } from "@/virtualmachine/virtualmachine.class";

const props = defineProps<{
	/** The address the viewer shows (its first row) */
	address: number;
	debugOptions: DebugGroup[];
	defaults: Record<string, unknown>;
	/** Changes when the memory was read again: the CPU's mapping may have moved */
	tick?: number;
}>();

const emit = defineEmits<{
	/** The viewer is to show this bank view (MAIN, AUX) at the address without its bank */
	(e: "pick-bank", view: string): void;
}>();

const overrides = defineModel<Record<string, unknown>>("overrides", { required: true });
const vm = inject<Ref<VirtualMachine | null>>("vm");
const isOpen = ref(false);

const bank = computed(() => addressBank(props.address));

const options = computed(() => scopeOptionsAt(props.debugOptions, props.address));

/** The bank the CPU maps at the address now (aux RAM: RAMRD, ALTZP, 80STORE): read again at each `tick` */
const cpuBank = computed(() => {
	void props.tick;
	const addr16 = props.address & 0xffff;
	if (addr16 < 0xc000) return vm?.value?.getScope(addr16) === "aux" ? 1 : 0;
	return vm?.value?.getBank(addr16) ?? 0;
});

const chip = computed(() => {
	void props.tick;
	return scopeChip(
		options.value,
		overrides.value,
		props.defaults,
		vm?.value?.getScope(props.address & 0xffff) ?? "main",
		cpuBank.value,
		bank.value,
	);
});

const setValue = (id: string, value: unknown) => {
	overrides.value = { ...overrides.value, [id]: value };
};

/** Every view option back at its default, not only those of this address: a forced view elsewhere stays surprising */
const resetViews = () => {
	const next = { ...overrides.value };
	for (const opt of options.value) next[opt.id] = props.defaults[opt.id];
	overrides.value = next;
};
</script>
