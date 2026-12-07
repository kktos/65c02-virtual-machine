import { defineCommand } from "@/composables/useCommands";
import type { CommandContext } from "@/types/command";

export const slotsCmd = defineCommand({
	description:
		"Lists the machine's slots: each one's number, its card (its id, as SLOT() takes it, and its name) or what the machine has there.\n" +
		'In expressions: SLOT("videocard"), the slot of a card (0: none); CARD(1), the card in a slot ("": empty).',
	paramDef: [],
	group: "Execution",
	fn: ({ vm }: CommandContext) => {
		const slots = vm.slots;
		if (!slots.length) return `${vm.machineConfig.name} has no slots`;
		const rows = slots.map(
			({ slot, card, label, builtin }) =>
				`| ${slot} | ${card ? `\`${card}\`` : ""} | ${label ?? (builtin ? `(${builtin})` : "")} |`,
		);
		return { content: ["| Slot | Card | Name |", "|--:|---|---|", ...rows].join("\n"), format: "markdown" };
	},
});
