// The video card's registers: its 16 I/O bytes, $C080 + slot * $10 + offset (docs/VIDEOCARD.md).

/** Its memory: 128K, the 320x200x8 bitmap at its start (64000 bytes), the rest off screen */
export const VRAM_SIZE = 0x20000;

// oxfmt-ignore
export const VideoCardReg = {
	/** The mode (VideoCardMode); another value is ignored */
	MODE:      0x0,
	/** The VRAM address, 17 bits: low, middle, high (bit 0) bytes. Read back: where the next access goes */
	ADDR_LO:   0x1,
	ADDR_MID:  0x2,
	ADDR_HI:   0x3,
	/** Added to the address after each DATA access: signed 16 bits, 1 at power on (BITMAP_WIDTH for a column) */
	STEP_LO:   0x4,
	STEP_HI:   0x5,
	/** The VRAM byte at the address, read or written; then the address moves by the step */
	DATA:      0x6,
	/** The palette entry PAL_DATA reads or writes; setting it starts at its red */
	PAL_INDEX: 0x8,
	/** Red, green, blue in turn; after blue, the next entry */
	PAL_DATA:  0x9,
} as const;
