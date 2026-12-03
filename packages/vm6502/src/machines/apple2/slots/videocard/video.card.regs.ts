// The video card's registers: its 16 I/O bytes, $C080 + slot * $10 + offset (docs/apple2/VIDEOCARD.md).

/** Its memory: 256K, the 320x200x8 bitmap at its start (64000 bytes), the rest off screen (a RAM font among it) */
export const VRAM_SIZE = 0x40000;

// oxfmt-ignore
export const VideoCardReg = {
	/** The mode (VideoCardMode); another value is ignored */
	MODE:       0x0,
	/** The VRAM address, 18 bits: low, middle, high (bits 0-1) bytes. Read back: where the next access goes */
	ADDR_LO:    0x1,
	ADDR_MID:   0x2,
	ADDR_HI:    0x3,
	/** Added to the address after each DATA access: signed 16 bits, 1 at power on (BITMAP_WIDTH for a column) */
	STEP_LO:    0x4,
	STEP_HI:    0x5,
	/** The VRAM byte at the address, read or written; then the address moves by the step */
	DATA:       0x6,
	/**
	 * The VBL (video.card.display.ts). Read: VBL_IRQ_PENDING, VBL_IRQ_ENABLED, VBL_ACTIVE. Written: bit 7 clears the
	 * pending interrupt, bit 6 enables it
	 */
	VBL:        0x7,
	/** The palette entry PAL_DATA reads or writes; setting it starts at its red */
	PAL_INDEX:  0x8,
	/** Red, green, blue in turn; after blue, the next entry */
	PAL_DATA:   0x9,
	/** The command list's address in the //e's memory: low, high bytes */
	CMD_LO:     0xa,
	CMD_HI:     0xb,
	/** Written: runs the list at CMD (any value). Read: the status (STATUS_*) */
	GO:         0xc,
	/** The collision masks' byte COLL_DATA reads (0-7), read back */
	COLL_INDEX: 0xd,
	/** Read: the byte at COLL_INDEX, cleared; then the next (wraps at 8). Bytes 0-3 sprite-sprite, 4-7 sprite-bitmap */
	COLL_DATA:  0xe,
	/** The collisions' interrupt. Read: COLL_IRQ_PENDING, COLL_IRQ_ENABLED. Written: bit 7 clears it, bit 6 enables it */
	COLL:       0xf,
} as const;

/** STATUS: the card is running a list (never yet: it runs one at once) */
export const STATUS_BUSY = 0x80;
/** STATUS: the last list stopped on a bad command (an unknown opcode, a bad parameter); why in STATUS_ERROR_CODE */
export const STATUS_ERROR = 0x40;
/** STATUS, with STATUS_ERROR: why the list stopped (VideoCardError), the code the bad command's own (CMD at it) */
export const STATUS_ERROR_CODE = 0x0f;
