// The sound card (docs/apple2/SOUNDCARD.md): a Mockingboard, its VIAs and AYs in its $Cn00-$CnFF space, the
// programs written for one unchanged; and its own registers in its I/O space (sound.card.regs.ts), which a
// Mockingboard doesn't decode: an ID, a sample RAM (1M) through an address and data port, command lists in the
// //e's memory read by DMA (sound.card.commands.ts), its own IRQ, ORed with the VIAs' on the //e's IRQ line. Its 32
// voices play the sample RAM's samples (sound.card.voices.ts), mixed with the AYs; with the sound off, they still
// move on, and end when they would (`advance`). Its mixer (MIXER) sets their levels and the AYs' channels' pans.

import type { IBus } from "@/types/bus.interface";
import type { AudioSource } from "../../speaker";
import type { ISlotCard } from "../slotcard.interface";
import { MockingboardCard } from "../mockingboard/mockingboard.card";
import { MOCKINGBOARD_PANS } from "../mockingboard/mockingboard.card";
import { MIXER_FULL, type Mixer, runSoundCommandList, type SoundCommandTarget } from "./sound.card.commands";
import { ramBlocks, samplesInfo, type SoundCardInfo } from "./sound.card.info";
import { Voices, type VoicesSnapshot } from "./sound.card.voices";
import {
	IRQ_ENABLED,
	IRQ_ENDED,
	IRQ_PENDING,
	NO_VOICE,
	SAMPLE_RAM_SIZE,
	SOUNDCARD_ID,
	SOUNDCARD_VERSION,
	STATUS_ERROR,
	SoundCardReg,
} from "./sound.card.regs";

export { OUTLINE_POINTS, RAM_BLOCK, RAM_BLOCKS, type SampleInfo, type SoundCardInfo } from "./sound.card.info";
export { MIXER_FULL, type Mixer, SoundCardCmd, SoundCardError } from "./sound.card.commands";
export * from "./sound.card.regs";
export {
	AMIGA_CLOCK,
	MAX_VOLUME,
	PAN_CENTRE,
	PlayFlag,
	SAMPLE_COUNT,
	SampleFormat,
	SetField,
	VOICE_COUNT,
} from "./sound.card.voices";

/** What the card needs of the bus: the //e's memory as the 6502 sees it (its DMA), the clock, its IRQ line */
export type SoundCardBus = Pick<IBus, "read" | "tick"> & { updateIrq(): void };

type SoundCardRegs = {
	address: number;
	cmdPtr: number;
	status: number;
	irqEnabled: boolean;
	irqCauses: number;
};

/** The mixer at power on: all at full, the AYs' channels as on the Mockingboard C */
const powerOnMixer = (): Mixer => ({
	master: MIXER_FULL,
	ays: MIXER_FULL,
	voices: MIXER_FULL,
	pans: [...MOCKINGBOARD_PANS],
});

export class SoundCard implements ISlotCard, AudioSource, SoundCommandTarget {
	/** Its Mockingboard: the VIAs and AYs, in the $Cn00-$CnFF space */
	public readonly mockingboard: MockingboardCard;
	public readonly sampleRam = new Uint8Array(SAMPLE_RAM_SIZE);
	public readonly voices = new Voices(this.sampleRam, () => this.raise(IRQ_ENDED));

	/** Where the next DATA access goes (ADDR_*) */
	public address = 0;
	/** The command list's address (CMD_*) */
	public cmdPtr = 0;
	/** STATUS (GO read) */
	public status = 0;
	/** IRQ: enabled, and its causes pending (IRQ_ENDED) */
	public irqEnabled = false;
	public irqCauses = 0;
	/** The output's levels and the AYs' channels' pans (MIXER); the Mockingboard's `pans` are its */
	public mixer = powerOnMixer();

	constructor(
		private bus: SoundCardBus,
		public slot: number,
	) {
		this.mockingboard = new MockingboardCard(bus, slot);
		this.mockingboard.pans = this.mixer.pans;
	}

	private setMixer(mixer: Mixer) {
		this.mixer = { ...mixer, pans: [...mixer.pans] };
		this.mockingboard.pans = this.mixer.pans;
	}

	/** The Apple's RESET line: the Mockingboard's, the registers and the mixer back to their power-on values; the sample RAM kept */
	public reset() {
		this.mockingboard.reset();
		this.voices.reset();
		this.setMixer(powerOnMixer());
		this.address = 0;
		this.cmdPtr = 0;
		this.status = 0;
		this.irqEnabled = false;
		this.irqCauses = 0;
	}

	public get irq() {
		return this.mockingboard.irq || this.cardIrq;
	}

	private get cardIrq() {
		return this.irqEnabled && this.irqCauses !== 0;
	}

	/** Its IRQ's causes changed: the line told, if that changes it */
	private setCauses(causes: number) {
		const was = this.irq;
		this.irqCauses = causes;
		if (this.irq !== was) this.bus.updateIrq();
	}

	private raise(cause: number) {
		this.setCauses(this.irqCauses | cause);
	}

	tick(cycles: number) {
		this.mockingboard.tick(cycles);
	}

	nextEvent() {
		return this.mockingboard.nextEvent();
	}

	render(left: Float32Array, right: Float32Array, start: number, count: number, sampleRate: number) {
		const { master, ays, voices } = this.mixer;
		const full = MIXER_FULL * MIXER_FULL;
		this.mockingboard.render(left, right, start, count, sampleRate, (master * ays) / full);
		this.voices.render(left, right, start, count, sampleRate, (master * voices) / full);
	}

	/** The sound off: the voices move on unheard */
	advance(count: number, sampleRate: number) {
		this.voices.advance(count, sampleRate);
	}

	readRom(offset: number): number {
		return this.mockingboard.readRom(offset);
	}

	writeRom(offset: number, value: number): void {
		this.mockingboard.writeRom(offset, value);
	}

	readExpansion(_offset: number): number {
		return 0;
	}

	/** GO: the list at CMD, read by DMA; the 6502 halted a cycle per byte read. The commands run at once. */
	private runList() {
		const { bytesRead, error, at } = runSoundCommandList(this, (address) => this.bus.read(address), this.cmdPtr);
		this.status = error ? STATUS_ERROR | error : 0;
		// On a bad command, CMD at it: its opcode tells what its error code means
		if (error) this.cmdPtr = at;
		this.bus.tick(bytesRead);
	}

	/** `readIo` without its side effects: DATA doesn't advance */
	peekIo(offset: number): number {
		if (offset === SoundCardReg.DATA) return this.sampleRam[this.address]!;
		if (offset === SoundCardReg.ENDED) return this.voices.takeEnded(true) ?? NO_VOICE;
		return this.readIo(offset);
	}

	readIo(offset: number): number {
		switch (offset) {
			case SoundCardReg.ENDED: {
				const voice = this.voices.takeEnded();
				// All read: the cause gone
				if (!this.voices.ended && this.irqCauses & IRQ_ENDED) this.setCauses(this.irqCauses & ~IRQ_ENDED);
				return voice ?? NO_VOICE;
			}
			case SoundCardReg.ADDR_LO:
				return this.address & 0xff;
			case SoundCardReg.ADDR_MID:
				return (this.address >> 8) & 0xff;
			case SoundCardReg.ADDR_HI:
				return this.address >> 16;
			case SoundCardReg.DATA: {
				const value = this.sampleRam[this.address]!;
				this.address = (this.address + 1) & (SAMPLE_RAM_SIZE - 1);
				return value;
			}
			case SoundCardReg.IRQ:
				return (this.cardIrq ? IRQ_PENDING : 0) | (this.irqEnabled ? IRQ_ENABLED : 0) | this.irqCauses;
			case SoundCardReg.CMD_LO:
				return this.cmdPtr & 0xff;
			case SoundCardReg.CMD_HI:
				return this.cmdPtr >> 8;
			case SoundCardReg.GO:
				return this.status;
			case SoundCardReg.VERSION:
				return SOUNDCARD_VERSION;
			case SoundCardReg.ID_0:
				return SOUNDCARD_ID[0];
			case SoundCardReg.ID_1:
				return SOUNDCARD_ID[1];
		}
		// $5-$7, $9: reserved
		return 0;
	}

	writeIo(offset: number, value: number): void {
		switch (offset) {
			case SoundCardReg.ADDR_LO:
				this.address = (this.address & ~0xff) | value;
				break;
			case SoundCardReg.ADDR_MID:
				this.address = (this.address & ~0xff00) | (value << 8);
				break;
			case SoundCardReg.ADDR_HI:
				this.address = (this.address & 0xffff) | ((value & 0x0f) << 16);
				break;
			case SoundCardReg.DATA:
				this.sampleRam[this.address] = value;
				this.address = (this.address + 1) & (SAMPLE_RAM_SIZE - 1);
				break;
			case SoundCardReg.IRQ: {
				const was = this.irq;
				this.irqEnabled = (value & IRQ_ENABLED) !== 0;
				if (value & IRQ_PENDING) this.irqCauses = 0;
				if (this.irq !== was) this.bus.updateIrq();
				break;
			}
			case SoundCardReg.CMD_LO:
				this.cmdPtr = (this.cmdPtr & 0xff00) | value;
				break;
			case SoundCardReg.CMD_HI:
				this.cmdPtr = (this.cmdPtr & 0xff) | (value << 8);
				break;
			case SoundCardReg.GO:
				this.runList();
				break;
		}
	}

	/** What its panel shows (soundcard.panel.vue): copies */
	public info(): SoundCardInfo {
		return {
			version: SOUNDCARD_VERSION,
			address: this.address,
			cmdPtr: this.cmdPtr,
			status: this.status,
			irq: { enabled: this.irqEnabled, pending: this.cardIrq, causes: this.irqCauses },
			ended: this.voices.ended,
			mixer: { ...this.mixer, pans: [...this.mixer.pans] },
			voices: this.voices.voices.map((voice) => ({ ...voice, sample: { ...voice.sample } })),
			muted: this.voices.muted,
			samples: samplesInfo(this.sampleRam, this.voices),
			blocks: ramBlocks(this.sampleRam),
		};
	}

	/**
	 * Its panel's actions, the debugger's: `mute`, the voices muted (a mask, bit n voice n: Voices.muted); `stop`,
	 * the voices of a mask stopped as STOP does
	 */
	public action(name: string, value?: unknown) {
		if (typeof value !== "number") return;
		if (name === "mute") this.voices.muted = value | 0;
		else if (name === "stop") this.voices.stop(value | 0);
	}

	snapshot() {
		const { address, cmdPtr, status, irqEnabled, irqCauses } = this;
		return {
			mockingboard: this.mockingboard.snapshot(),
			voices: this.voices.snapshot() satisfies VoicesSnapshot,
			sampleRam: this.sampleRam.slice(),
			regs: { address, cmdPtr, status, irqEnabled, irqCauses } satisfies SoundCardRegs,
			mixer: { ...this.mixer, pans: [...this.mixer.pans] } satisfies Mixer,
		};
	}

	restoreSnapshot(state: unknown) {
		const { mockingboard, voices, sampleRam, regs, mixer } = state as ReturnType<SoundCard["snapshot"]>;
		this.mockingboard.restoreSnapshot(mockingboard);
		this.voices.restoreSnapshot(voices);
		this.sampleRam.set(sampleRam);
		Object.assign(this, regs);
		// A state saved before the mixer: at power on
		this.setMixer(mixer ?? powerOnMixer());
	}
}
