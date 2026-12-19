import { defineCommand, isParamListItemIdentifier } from "@/composables/useCommands";
import { isMarker, type MemoryRegion, useMemoryMap } from "@/composables/useMemoryMap";
import type { CommandContext } from "@/types/command";

const BANK_SHIFT = 16;
const OFFSET_MASK = 0xffff;
const MAX_ADDRESS = 0xffffff;
const ADDR_SPACE = 0x10000;
const HEX_DIGITS = 4;

const hex = (v: number) => `$${v.toString(16).toUpperCase().padStart(HEX_DIGITS, "0")}`;

const describe = (r: MemoryRegion) => {
	const where = isMarker(r) ? hex(r.start) : `${hex(r.start)}..${hex(r.start + r.size - 1)}`;
	return `${r.name} ${where}${r.bank === undefined ? "" : ` (bank ${r.bank})`}${r.removable === false ? " (locked)" : ""}`;
};

const nameOf = (param: unknown) => (isParamListItemIdentifier(param) ? param.text : (param as string));

export const regionCmd = defineCommand({
	description:
		"Add a region to the Memory Map: REGION <​name> <​address> [size]. " +
		"Without a size it is a marker, a line at `address` (e.g. HIMEM); setting a marker again moves it. " +
		"The address says the bank, as everywhere: $2000 is bank 0, $12000 bank 1 $2000. `--all`: shown in every bank.",
	// "number", not "address": the parser's address stops at $FFFF, the bank is above
	paramDef: ["name|string", "number", "word?"],
	paramHelp: "name address [size] [--all]",
	options: [{ name: "all" }] as const,
	group: "Memory",
	fn: ({ params, opts }) => {
		const name = nameOf(params[0]).trim();
		const address = params[1] as number;
		const size = (params[2] as number | undefined) ?? 0;
		if (!name) throw new Error("A region needs a name.");
		if (!Number.isInteger(address) || address < 0 || address > MAX_ADDRESS)
			throw new Error("The address must be $0000-$FFFFFF (bank in the high byte).");

		const start = address & OFFSET_MASK;
		const addressBank = address >> BANK_SHIFT;
		if (opts.all && addressBank > 0) throw new Error("--all shows it in every bank: give no bank in the address.");
		const bank = opts.all ? undefined : addressBank;
		const { regions, addRegion } = useMemoryMap();

		const existing = regions.value.find((r) => r.name === name);
		const movesMarker = existing && isMarker(existing) && size === 0;
		if (existing && !movesMarker) throw new Error(`"${name}" already exists.`);

		addRegion({ name, start, size: Math.min(size, ADDR_SPACE - start), bank });
		const added = regions.value.find((r) => r.name === name);
		return `${movesMarker ? "Marker moved" : "Added"}: ${added ? describe(added) : name}`;
	},
});

export const unregionCmd = defineCommand({
	description: "Remove a region or marker from the Memory Map: UNREGION <​name>. The machine's own can't be removed.",
	paramDef: ["name|string"],
	group: "Memory",
	fn: ({ params }: CommandContext) => {
		const name = nameOf(params[0]).trim();
		const { regions, removeRegion } = useMemoryMap();
		const region = regions.value.find((r) => r.name === name);
		if (!region) throw new Error(`No region named "${name}".`);
		if (region.removable === false) throw new Error(`"${name}" is a machine region: it can't be removed.`);
		removeRegion(name);
		return `Removed: ${describe(region)}`;
	},
});

export const regionsCmd = defineCommand({
	description: "Lists the Memory Map's regions and markers.",
	paramDef: [],
	group: "Memory",
	fn: () => {
		const { regions } = useMemoryMap();
		return regions.value.length ? regions.value.map(describe).join("\n") : "No regions.";
	},
});
