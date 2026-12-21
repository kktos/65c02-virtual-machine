type ShortcutKeys = Pick<KeyboardEvent, "code" | "altKey" | "ctrlKey" | "metaKey" | "shiftKey">;
export type DebuggerShortcut = ShortcutKeys & { key: string };
export type DebuggerShortcutOverrides = Partial<Record<DebuggerAction, DebuggerShortcut | null>>;

const functionKey = (code: string, shiftKey = false): DebuggerShortcut => ({
	code,
	key: code,
	shiftKey,
	metaKey: false,
	ctrlKey: false,
	altKey: false,
});

export const debuggerActions = {
	runPause: { label: "Run / Pause", defaultShortcut: functionKey("F5") },
	stepOver: { label: "Step Over", defaultShortcut: functionKey("F10") },
	stepInto: { label: "Step Into", defaultShortcut: functionKey("F11") },
	stepOut: { label: "Step Out", defaultShortcut: functionKey("F11", true) },
} as const;

export type DebuggerAction = keyof typeof debuggerActions;
export const debuggerActionIds = Object.keys(debuggerActions) as DebuggerAction[];

function isMacPlatform(): boolean {
	return typeof navigator !== "undefined" && navigator.platform.startsWith("Mac");
}

export function debuggerShortcut(action: DebuggerAction, overrides: DebuggerShortcutOverrides): DebuggerShortcut {
	// Older settings used null to clear the alternate binding.
	return overrides[action] ?? debuggerActions[action].defaultShortcut;
}

function supportsStepThrough(action: DebuggerAction) {
	return action === "stepOver" || action === "stepOut";
}

function matchesShortcut(event: ShortcutKeys, shortcut: DebuggerShortcut, altKey = event.altKey) {
	return (
		event.code === shortcut.code &&
		event.ctrlKey === shortcut.ctrlKey &&
		event.metaKey === shortcut.metaKey &&
		event.shiftKey === shortcut.shiftKey &&
		altKey === shortcut.altKey
	);
}

function matchStepThrough(event: ShortcutKeys, shortcut: DebuggerShortcut, action: DebuggerAction) {
	return event.altKey && !shortcut.altKey && supportsStepThrough(action) && matchesShortcut(event, shortcut, false);
}

export function resolveDebuggerShortcut(event: ShortcutKeys, overrides: DebuggerShortcutOverrides) {
	for (const action of debuggerActionIds) {
		const shortcut = debuggerShortcut(action, overrides);
		if (matchesShortcut(event, shortcut)) return { action, through: false };
		if (matchStepThrough(event, shortcut, action)) return { action, through: true };
	}
}

export function conflictingDebuggerAction(
	action: DebuggerAction,
	shortcut: DebuggerShortcut,
	overrides: DebuggerShortcutOverrides,
) {
	return debuggerActionIds.find((other) => {
		if (other === action) return false;
		const otherShortcut = debuggerShortcut(other, overrides);
		return (
			matchesShortcut(shortcut, otherShortcut) ||
			matchStepThrough(shortcut, otherShortcut, other) ||
			matchStepThrough(otherShortcut, shortcut, action)
		);
	});
}

export function formatDebuggerShortcut(shortcut: DebuggerShortcut) {
	const mac = isMacPlatform();
	const modifiers = [
		shortcut.ctrlKey && (mac ? "⌃" : "Ctrl"),
		shortcut.altKey && (mac ? "⌥" : "Alt"),
		shortcut.shiftKey && (mac ? "⇧" : "Shift"),
		shortcut.metaKey && (mac ? "⌘" : "Meta"),
	];
	const key =
		shortcut.key === " "
			? "Space"
			: shortcut.key.toUpperCase().length === 1
				? shortcut.key.toUpperCase()
				: shortcut.key;
	return [...modifiers.filter(Boolean), key].join(mac ? "" : "+");
}

export function debuggerStepTitle(action: "stepOver" | "stepInto" | "stepOut", overrides: DebuggerShortcutOverrides) {
	const shortcut = debuggerShortcut(action, overrides);
	const title = `${debuggerActions[action].label} (${formatDebuggerShortcut(shortcut)})`;
	if (!supportsStepThrough(action) || shortcut.altKey) return title;
	const through = formatDebuggerShortcut({ ...shortcut, altKey: true });
	return `${title}\n${isMacPlatform() ? "Option" : "Alt"}: through the breakpoints (${through})`;
}
