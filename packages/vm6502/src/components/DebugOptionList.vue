<template>
	<Accordion type="multiple" v-model="openItems" class="w-full space-y-1">
		<AccordionItem
			v-for="(group, gIdx) in debugOptions"
			:key="gIdx"
			:value="`item-${gIdx}`"
			class="border-b border-gray-700/50 last:border-0"
		>
			<AccordionTrigger
				class="-mx-2 px-2 py-1.5 bg-white/5 text-[10px] font-bold text-cyan-400 uppercase tracking-wider hover:no-underline hover:bg-white/10 hover:text-cyan-300"
			>
				{{ group.label }}
			</AccordionTrigger>
			<AccordionContent class="pb-3 pt-1">
				<div class="space-y-3">
					<!-- A row of hidden notes takes no room (its min height and the spacing around it) -->
					<div
						v-for="(row, rIdx) in group.rows.filter(isRowShown)"
						:key="rIdx"
						class="flex items-center gap-4 min-h-[24px]"
					>
						<template v-for="opt in row" :key="opt.id">
							<!-- Sub-heading: a rule after the text marks the start of a group, with more space above than below -->
							<div
								v-if="opt.type === 'label'"
								class="flex-1 flex items-center gap-2 pt-2 -mb-1.5 text-[10px] font-semibold text-gray-300 uppercase tracking-wider select-none"
							>
								<span>{{ opt.label }}</span>
								<span class="flex-1 h-px bg-gray-600" aria-hidden="true"></span>
							</div>
							<template v-else-if="opt.type === 'note'">
								<p
									v-if="noteText(opt)"
									class="flex-1 flex items-start gap-1.5 text-[11px] leading-snug select-none"
									:class="opt.level === 'warning' ? 'text-amber-300' : 'text-gray-400'"
								>
									<TriangleAlert
										v-if="opt.level === 'warning'"
										class="h-3 w-3 mt-0.5 flex-shrink-0 text-amber-400"
										aria-hidden="true"
									/>
									<Info
										v-else
										class="h-3 w-3 mt-0.5 flex-shrink-0 text-cyan-500"
										aria-hidden="true"
									/>
									<span>{{ noteText(opt) }}</span>
								</p>
							</template>
							<div
								v-else
								class="flex-1 flex items-center justify-between min-w-0"
								:class="{ 'opacity-50': isDisabled(opt) }"
							>
								<label
									:for="`${opt.id}${idSuffix}`"
									class="text-xs text-gray-300 select-none flex items-center whitespace-nowrap"
									:class="[
										isDisabled(opt) ? 'cursor-not-allowed' : 'cursor-pointer',
										opt.type === 'slider' ? 'flex-shrink-0 w-16' : 'flex-grow',
									]"
								>
									<span>{{ opt.label }}</span>
									<Save
										v-if="opt.savable"
										class="inline-block h-3 w-3 ml-1.5 text-gray-500 flex-shrink-0"
										title="This setting is saved locally"
									/>
								</label>
								<input
									v-if="opt.type === 'boolean'"
									type="checkbox"
									:id="`${opt.id}${idSuffix}`"
									:checked="modelValue[opt.id] as boolean"
									:disabled="isDisabled(opt)"
									@change="updateValue(opt.id, ($event.target as HTMLInputElement).checked)"
									class="rounded bg-gray-700 border-gray-600 text-cyan-500 focus:ring-cyan-500 h-4 w-4 ml-2 flex-shrink-0 disabled:cursor-not-allowed"
								/>
								<select
									v-if="opt.type === 'select'"
									:id="`${opt.id}${idSuffix}`"
									:value="modelValue[opt.id]"
									:disabled="isDisabled(opt)"
									@change="updateValue(opt.id, ($event.target as HTMLSelectElement).value)"
									class="bg-gray-700 text-yellow-300 font-mono text-xs rounded-md px-2 py-0.5 border border-gray-600 focus:ring-2 focus:ring-cyan-500 outline-none ml-2 max-w-[120px] flex-shrink-0 disabled:cursor-not-allowed"
								>
									<option v-for="option in opt.options" :key="option.value" :value="option.value">
										{{ option.label }}
									</option>
								</select>
								<input
									v-if="opt.type === 'number'"
									type="number"
									:id="`${opt.id}${idSuffix}`"
									:min="opt.min"
									:max="opt.max"
									:value="modelValue[opt.id] as number"
									:disabled="isDisabled(opt)"
									@input="updateValue(opt.id, ($event.target as HTMLInputElement).valueAsNumber)"
									class="bg-gray-700 text-yellow-300 font-mono text-xs rounded-md px-2 py-0.5 border border-gray-600 focus:ring-2 focus:ring-cyan-500 outline-none ml-2 flex-shrink-0 disabled:cursor-not-allowed"
									:class="row.length > 1 ? 'w-14' : 'w-20'"
								/>
								<template v-if="opt.type === 'slider'">
									<input
										type="range"
										:id="`${opt.id}${idSuffix}`"
										:min="opt.min"
										:max="opt.max"
										:value="modelValue[opt.id] as number"
										:disabled="isDisabled(opt)"
										@input="updateValue(opt.id, ($event.target as HTMLInputElement).valueAsNumber)"
										class="flex-1 min-w-0 h-1 ml-3 accent-cyan-500 cursor-pointer disabled:cursor-not-allowed"
									/>
									<span class="w-6 ml-2 text-right font-mono text-xs text-yellow-300 flex-shrink-0">
										{{ modelValue[opt.id] }}
									</span>
								</template>
								<DebugColorPicker
									v-if="opt.type === 'color' && opt.options"
									:id="`${opt.id}${idSuffix}`"
									:model-value="modelValue[opt.id]"
									:options="opt.options"
									:disabled="isDisabled(opt)"
									@update:model-value="updateValue(opt.id, $event)"
								/>
							</div>
						</template>
					</div>
				</div>
			</AccordionContent>
		</AccordionItem>
	</Accordion>
</template>

<script lang="ts" setup>
import { Info, Save, TriangleAlert } from "lucide-vue-next";
import { type PropType, ref, watch } from "vue";
import { Accordion, AccordionContent, AccordionItem, AccordionTrigger } from "@/components/ui/accordion";
import type { DebugGroup, DebugOption } from "@/types/machine.interface";
import DebugColorPicker from "./DebugColorPicker.vue";

const props = defineProps({
	debugOptions: { type: Array as PropType<DebugGroup[]>, required: true },
	modelValue: { type: Object as PropType<Record<string, unknown>>, required: true },
	idSuffix: { type: String, default: "" },
	storageKey: { type: String, default: undefined },
});

const emit = defineEmits(["update:modelValue"]);

const updateValue = (id: string, value: unknown) => {
	const finalValue = typeof value === "number" && Number.isNaN(value) ? undefined : value;
	emit("update:modelValue", { ...props.modelValue, [id]: finalValue });
};

const isDisabled = (opt: DebugOption) => {
	if (!opt.disableIf) return false;
	return props.modelValue[opt.disableIf.optionId] === opt.disableIf.value;
};

const noteText = (opt: DebugOption) => (opt.message ? opt.message(props.modelValue) : opt.label);

const isRowShown = (row: DebugOption[]) => row.some((opt) => opt.type !== "note" || !!noteText(opt));

const openItems = ref<string[]>([]);

if (props.storageKey) {
	const saved = localStorage.getItem(props.storageKey);
	if (saved) {
		try {
			openItems.value = JSON.parse(saved);
		} catch (e) {
			// Ignore parse error
		}
	}
}

watch(openItems, (newVal) => {
	if (props.storageKey) localStorage.setItem(props.storageKey, JSON.stringify(newVal));
});
</script>
