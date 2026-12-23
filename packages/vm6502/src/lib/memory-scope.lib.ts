import type { DebugGroup, DebugOption } from "@/types/machine.interface";

/** An address's bank (`$1:2000`): bank 0 when it has none */
export const BANK_SHIFT = 16;
const ADDRESS_16_MASK = 0xffff;
export const addressBank = (address: number) => address >> BANK_SHIFT;

/** How the bus's scopes (`IBus.getScope`) read in the chip */
const SCOPE_NAMES: Record<string, string> = {
	main: "Main",
	aux: "Aux",
	io: "I/O",
	rom: "ROM",
	int_rom: "Int ROM",
	slot_rom: "Slot ROM",
	lc_bank1: "BANK1",
	lc_bank2: "BANK2",
};

export const scopeName = (scope: string) => SCOPE_NAMES[scope] ?? scope.toUpperCase();

/** The memory options that pick a view of `address` (those declaring `forAddress`), in the machine's order */
export function scopeOptionsAt(groups: DebugGroup[], address: number): DebugOption[] {
	if (address < 0) return [];
	const addr16 = address & ADDRESS_16_MASK;
	return groups
		.flatMap((group) => group.rows.flat())
		.filter((opt) => opt.forAddress?.some((range) => addr16 >= range.start && addr16 <= range.end));
}

/** Options the chip handles: not repeated in the settings panel */
/** The option that picks the linear bank */
export const BANK_OPTION = "bank";

export const isScopeOption = (opt: DebugOption) => !!opt.forAddress?.length;

/** The groups without the scope options (and the rows and groups left empty) */
export function withoutScopeOptions(groups: DebugGroup[]): DebugGroup[] {
	return groups
		.map((group) => ({ ...group, rows: group.rows.map((row) => row.filter((o) => !isScopeOption(o))) }))
		.map((group) => ({ ...group, rows: group.rows.filter((row) => row.length > 0) }))
		.filter((group) => group.rows.length > 0);
}

export interface ScopeChip {
	/** What the chip shows: "ROM", "LC bank 2 · Aux"... */
	text: string;
	/** The user forced a view (some option is off its default) */
	forced: boolean;
}

/**
 * The chip's text for `options` at an address: each option's choice ("Main · ROM", "Aux · BANK2"), an option left on
 * its "Auto" giving the scope the bus maps now.
 */
export function scopeChip(
	options: DebugOption[],
	values: Record<string, unknown>,
	defaults: Record<string, unknown>,
	busScope: string,
	/** The linear bank the CPU maps at the address now, for a bank left on Auto */
	cpuBank = 0,
	/** The bank the address carries (`$2:2000`): it, not the bank view, is what is shown (main or aux, no number) */
	bank = 0,
): ScopeChip | undefined {
	if (!options.length) return undefined;
	let forced = false;
	const parts = options.map((opt) => {
		if (opt.id === BANK_OPTION && bank > 0) return scopeName("aux"); // every bank but main is on the aux side
		const value = values[opt.id];
		if (value !== undefined && value !== defaults[opt.id]) forced = true;
		if (String(value).toUpperCase() === "AUTO")
			return opt.id === BANK_OPTION ? scopeName(cpuBank > 0 ? "aux" : "main") : scopeName(busScope);
		return opt.options?.find((o) => o.value === value)?.label ?? String(value);
	});
	return { text: parts.join(" · "), forced };
}

/** A typed address with the views it names (`2:bank2:D500`) */
export interface MemoryTarget {
	address: number;
	/** The option values to set (`{ lcView: "BANK2" }`) */
	views: Record<string, unknown>;
}

/** What a choice of a scope option is typed as: its label, lower case, no space ("Language Card" would be `languagecard`) */
const aliasOf = (label: string) => label.toLowerCase().replace(/\s+/g, "");

const HEX_DIGITS = /^(?:0x|\$)?[0-9a-f]+$/i;

/**
 * An address typed with views: `[bank:][view:...]offset`, the views being the labels of the machine's scope options
 * (`options`: `main`, `aux`, `rom`, `bank1`, `bank2`, `internal`, `slots`...), in any order: `bank2:D500` (the language card's
 * bank 2 of the bank shown), `2:bank2:D500` (bank 2's), `aux:rom:E000`. `Auto` is not typed: the chip's reset does it.
 * Undefined when the text names no view (a plain address, a label: the caller's own parsing) or one it doesn't know.
 */
export function parseMemoryTarget(text: string, options: DebugOption[]): MemoryTarget | undefined {
	const tokens = text.split(":").map((t) => t.trim());
	if (tokens.length < 2) return undefined;
	const offsetText = tokens.pop() as string;
	if (!HEX_DIGITS.test(offsetText)) return undefined;
	const views: Record<string, unknown> = {};
	let bank: number | undefined;
	for (const token of tokens) {
		const alias = token.toLowerCase();
		const choice = options
			.filter((opt) => opt.type === "select")
			.flatMap((opt) => (opt.options ?? []).map((o) => ({ id: opt.id, value: o.value, alias: aliasOf(o.label) })))
			.find((c) => c.alias === alias && c.alias !== "auto");
		if (choice) {
			if (choice.id in views) return undefined;
			views[choice.id] = choice.value;
		} else if (HEX_DIGITS.test(token) && bank === undefined) bank = parseInt(token.replace(/^(0x|\$)/i, ""), 16);
		else return undefined;
	}
	const offset = parseInt(offsetText.replace(/^(0x|\$)/i, ""), 16);
	if (offset > ADDRESS_16_MASK || (bank !== undefined && bank > 0xff)) return undefined;
	return { address: ((bank ?? 0) << BANK_SHIFT) | offset, views };
}
