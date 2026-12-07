// A machine's expansion slots (MachineConfig.slots): which card in which slot, checked against what the machine
// has. Pure: the UI, the MCP tools and the user's saved setting (useSlots) share these.

import type { SlotLayout, SlotsConfig, VideoConfig } from "@/types/machine.interface";

/** Why `cardId` can't go in `slot`, or undefined when it can. */
export function slotError(config: SlotsConfig, slot: number, cardId: string): string | undefined {
	if (!Number.isInteger(slot) || slot < 1 || slot > config.count)
		return `slot ${slot}: the slots are 1 to ${config.count}`;
	const card = config.cards.find((c) => c.id === cardId);
	if (!card) return `slot ${slot}: no card "${cardId}" (the cards: ${config.cards.map((c) => c.id).join(", ")})`;
	if (card.slots && !card.slots.includes(slot))
		return `slot ${slot}: ${card.label} goes in slot ${card.slots.join(", ")} only`;
	return undefined;
}

/** The layout to build the machine with: `stored` (the user's), without what this machine can't take; else the default. */
export function resolveSlotLayout(config: SlotsConfig, stored?: SlotLayout): SlotLayout {
	const layout: SlotLayout = {};
	for (const [key, cardId] of Object.entries(stored ?? config.default)) {
		const slot = Number(key);
		if (!slotError(config, slot, cardId)) layout[slot] = cardId;
	}
	return layout;
}

/**
 * `base` with `changes` applied: slot (number or "4") → a card id, or null / "" to empty it. The other slots are
 * kept. Throws on a slot or a card the machine doesn't have.
 */
export function applySlotChanges(
	config: SlotsConfig,
	base: SlotLayout,
	changes: Record<string, string | null>,
): SlotLayout {
	const layout: SlotLayout = { ...base };
	for (const [key, cardId] of Object.entries(changes)) {
		const slot = Number(key);
		if (cardId === null || cardId === "") {
			if (!Number.isInteger(slot) || slot < 1 || slot > config.count)
				throw new Error(`slot ${key}: the slots are 1 to ${config.count}`);
			delete layout[slot];
			continue;
		}
		const error = slotError(config, slot, cardId);
		if (error) throw new Error(error);
		layout[slot] = cardId;
	}
	return layout;
}

/** A slot and what is in it: `card` its card's id (null when empty), `builtin` what the machine has there. */
export interface SlotContent {
	slot: number;
	card: string | null;
	label?: string;
	builtin?: string;
}

/** The machine's slots, 1 to `config.count`, with `layout`'s cards (the default's without one). */
export function slotContents(config: SlotsConfig | undefined, layout: SlotLayout | undefined): SlotContent[] {
	if (!config?.count) return [];
	const current = layout ?? resolveSlotLayout(config);
	return Array.from({ length: config.count }, (_, i) => {
		const card = current[i + 1];
		const builtin = config.builtin?.[i + 1];
		const label = card && (config.cards.find((c) => c.id === card)?.label ?? card);
		return { slot: i + 1, card: card ?? null, ...(label && { label }), ...(builtin && { builtin }) };
	});
}

export const sameSlotLayout = (a: SlotLayout, b: SlotLayout) => {
	const keys = new Set([...Object.keys(a), ...Object.keys(b)].map(Number));
	return [...keys].every((slot) => a[slot] === b[slot]);
};

/** A video card's output, the monitor can be plugged into it. */
export interface VideoOutput {
	slot: number;
	cardId: string;
	label: string;
	width: number;
	height: number;
}

/** The video cards in `layout` (card types with `video`), by slot. */
export function videoOutputs(config: SlotsConfig | undefined, layout: SlotLayout | undefined): VideoOutput[] {
	if (!config || !layout) return [];
	return Object.keys(layout)
		.map(Number)
		.sort((a, b) => a - b)
		.flatMap((slot) => {
			const card = config.cards.find((c) => c.id === layout[slot]);
			return card?.video ? [{ slot, cardId: card.id, label: card.label, ...card.video }] : [];
		});
}

/**
 * The output the monitor is plugged into: `saved` (the user's) while there is one there, else the first video card's
 * (the lowest slot), else 0, the machine's own.
 */
export function resolveMonitor(config: SlotsConfig | undefined, layout: SlotLayout | undefined, saved?: number) {
	const outputs = videoOutputs(config, layout);
	if (saved === 0 || outputs.some((output) => output.slot === saved)) return saved as number;
	return outputs[0]?.slot ?? 0;
}

/** Whether two layouts have the same video cards in the same slots (else the monitor goes back to its default). */
export const sameVideoOutputs = (
	config: SlotsConfig | undefined,
	a: SlotLayout | undefined,
	b: SlotLayout | undefined,
) => {
	const key = (layout: SlotLayout | undefined) =>
		videoOutputs(config, layout)
			.map((output) => `${output.slot}:${output.cardId}`)
			.join();
	return key(a) === key(b);
};

/** The machine's video with the buffer large enough for the pictures of all the video cards (the monitor can switch). */
export function videoConfigFor(video: VideoConfig, config: SlotsConfig | undefined, layout: SlotLayout | undefined) {
	const outputs = videoOutputs(config, layout);
	if (!outputs.length) return video;
	const width = Math.max(video.width, ...outputs.map((output) => output.width));
	const height = Math.max(video.height, ...outputs.map((output) => output.height));
	return width === video.width && height === video.height ? video : { ...video, width, height };
}
