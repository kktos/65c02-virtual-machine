// The sound card's registers: its 16 I/O bytes, $C080 + slot * $10 + offset (docs/apple2/SOUNDCARD.md). The
// Mockingboard's VIAs take its $Cn00-$CnFF space; these are the card's own, which a Mockingboard doesn't decode.

/** Its sample RAM: 1M, a 20-bit address */
export const SAMPLE_RAM_SIZE = 0x100000;

/** ID's bytes: "SC" */
export const SOUNDCARD_ID = [0x53, 0x43] as const;
/**
 * VERSION: 1, the Mockingboard, the sample RAM, UPLOAD; 2, the voices (SAMPLE, PLAY, SET, STOP, ENDED); 3, PLAY's
 * offset (its parameters 3 bytes longer); 4, MIXER
 */
export const SOUNDCARD_VERSION = 0x04;

// oxfmt-ignore
export const SoundCardReg = {
	/** Read: the lowest voice whose sample ended (0-31), its bit cleared; NO_VOICE none */
	ENDED:    0x0,
	/** The sample RAM's address, 20 bits: low, middle, high (bits 0-3) bytes. Read back: where the next access goes */
	ADDR_LO:  0x1,
	ADDR_MID: 0x2,
	ADDR_HI:  0x3,
	/** The sample RAM's byte at the address, read or written; then the address + 1 (wraps at 1M) */
	DATA:     0x4,
	/** The card's IRQ. Read: IRQ_PENDING, IRQ_ENABLED, IRQ_ENDED. Written: bit 7 clears it, bit 6 enables it */
	IRQ:      0x8,
	/** The command list's address in the //e's memory: low, high bytes */
	CMD_LO:   0xa,
	CMD_HI:   0xb,
	/** Written: runs the list at CMD (any value). Read: the status (STATUS_*) */
	GO:       0xc,
	/** Read: SOUNDCARD_VERSION */
	VERSION:  0xd,
	/** Read: SOUNDCARD_ID */
	ID_0:     0xe,
	ID_1:     0xf,
} as const;

/** ENDED: no voice ended */
export const NO_VOICE = 0xff;

/** IRQ: the card asserts the IRQ line (a cause below, while enabled) */
export const IRQ_PENDING = 0x80;
/** IRQ: the card may assert it */
export const IRQ_ENABLED = 0x40;
/** IRQ's cause: a voice's sample ended (ENDED) */
export const IRQ_ENDED = 0x01;

/** STATUS: the card is running a list (never: it runs one at once) */
export const STATUS_BUSY = 0x80;
/** STATUS: the last list stopped on a bad command; why in STATUS_ERROR_CODE (SoundCardError) */
export const STATUS_ERROR = 0x40;
export const STATUS_ERROR_CODE = 0x0f;
