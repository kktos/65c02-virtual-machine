import type { MediaFile } from "@/types/bus.interface";
import type { Dict } from "@/types/dict.type";
import type { CpuRegisters } from "@/virtualmachine/cpu/cpuRegisters";
import type { ApplePicture, PictureContext } from "../video/picture";

export interface ISlotCard {
	slot: number;

	readRom(offset: number): number;
	writeRom?(offset: number, value: number): void;
	readIo(offset: number): number;
	/** What `readIo` would give, without its side effects (the debugger's reads). None: 0. */
	peekIo?(offset: number): number;
	writeIo(offset: number, value: number): void;
	/** Its $C800-$CFFF ROM, once its $Cn page selected it ($CFFF releases it). No side effects: the debugger reads it too. */
	readExpansion(offset: number): number;
	writeExpansion?(offset: number, value: number): void;
	setRegisters?(view: DataView): void;
	/** The CPU's registers, for a card that reads or sets them as it serves a call (not the view's while it runs). */
	setCpuRegisters?(registers: CpuRegisters): void;
	insertMedia?(data: Uint8Array, metadata?: Record<string, unknown>): void;
	ejectMedia?(): void;
	/** The disk as it is now, see IBus.getMedia */
	getMedia?(): MediaFile | null;
	/** New bytes for the disk, see IBus.setMedia */
	setMedia?(data: Uint8Array): boolean;
	/** The cycles gone by since its last tick: batched, and before any access to its I/O or ROM spaces. */
	tick?(cycles: number): void;
	/** The cycles until it must be ticked (it raises an interrupt), Infinity when nothing is coming. */
	nextEvent?(): number;

	/** The card asserts its IRQ line (the bus gives it to the IMU, ID = slot: see AppleBus.updateIrq). */
	readonly irq?: boolean;
	/** The Apple's RESET line. */
	reset?(): void;
	/**
	 * The //e's video mode switches hit, read or written: TEXTOFF, TEXTON, LORES, HIRES ($C050, $C051, $C056, $C057).
	 * The address bus reaches every slot: a card can decode them as well as its own (a video card watches them).
	 */
	videoSwitch?(address: number): void;
	/**
	 * The text page's page 1 ($0400-$07FF) as the CPU accesses it, the bus reaching every slot: each read and write,
	 * `aux` the bank the //e's switches gave it, while `watchingText` (a video card colouring the text: COLOURS' TRACK)
	 */
	readonly watchingText?: boolean;
	textAccess?(address: number, value: number, aux: boolean, write: boolean): void;

	setDebugOverrides?(overrides: Dict): void;

	/**
	 * A video card: the picture of its output, which the monitor can be plugged into (built once, by the worker's
	 * video). It draws the //e's modes too: `motherboard` draws them, a card wraps it and adds its own. Its card
	 * type gives its size (SlotCardType.video).
	 */
	createPicture?(motherboard: ApplePicture, context: PictureContext): ApplePicture;

	/**
	 * What its panel shows (SlotCardType.panel): structured-clonable, its shape the card's own (a type both share).
	 * Asked for while the panel is open; no side effects.
	 */
	info?(): unknown;
	/**
	 * What its panel does (AppleBus.panelAction): `name` an action of the card's own, `value` its argument. A debugger
	 * view, not the machine's state the program sees.
	 */
	action?(name: string, value?: unknown): void;

	/** The card's state for a save state (see IBus.snapshot), and putting it back. */
	snapshot?(): unknown;
	restoreSnapshot?(state: unknown): void;
}
