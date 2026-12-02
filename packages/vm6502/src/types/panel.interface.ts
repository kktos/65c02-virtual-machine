// The panels of the slot cards and the devices (`SlotCardType.panel`, `DeviceConfig.panel`): a Vue component of their
// own on the main thread, the card or device in the worker. The panel asks for its `info()` and sends its actions to
// its `action()` (useCardPanel).

/** The card in a slot, or a device by its config's id. */
export type PanelTarget = { slot: number } | { device: string };

/** What a panel component is given. */
export interface PanelProps {
	target: PanelTarget;
}
