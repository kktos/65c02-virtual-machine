// Moving entries of the disk editor by drag and drop: rows of the directory shown dragged (the ticked ones, if the
// row dragged is ticked), dropped on a directory, in the tree or in the list (`useDiskEditor().moveEntries`). The
// drag carries its own type: a file from the computer (an import) isn't one.

import { useDiskEditor } from "@/composables/useDiskEditor";
import type { DiskEntry } from "@/lib/disk/diskFormat.type";

export const ENTRIES_TYPE = "application/x-vm6502-entries";

/** The ghost under the pointer: "3 entries" */
const dragImage = (label: string) => {
	const ghost = document.createElement("div");
	ghost.textContent = label;
	ghost.style.cssText =
		"position:fixed;top:-100px;left:0;padding:2px 8px;border-radius:4px;font:12px monospace;" +
		"background:#164e63;color:#e0f2fe;border:1px solid #06b6d4";
	document.body.appendChild(ghost);
	setTimeout(() => ghost.remove());
	return ghost;
};

export function useDiskMoveDrop() {
	const { analysis, selected, dragging, dropTarget, canMoveTo, moveEntries } = useDiskEditor();

	const canDrag = (entry: DiskEntry) => !!analysis.value?.edit?.move && !entry.deleted;

	const onDragStart = (e: DragEvent, entry: DiskEntry) => {
		if (!canDrag(entry) || !e.dataTransfer) return;
		const ids = selected.has(entry.id) ? [...selected] : [entry.id];
		dragging.value = ids;
		e.dataTransfer.effectAllowed = "move";
		e.dataTransfer.setData(ENTRIES_TYPE, JSON.stringify(ids));
		if (ids.length > 1) e.dataTransfer.setDragImage(dragImage(`${ids.length} entries`), 0, 0);
	};
	const onDragEnd = () => {
		dragging.value = null;
		dropTarget.value = null;
	};

	/** Over a directory that takes them: it lights up */
	const onDragOver = (e: DragEvent, dirId: string) => {
		if (!e.dataTransfer?.types.includes(ENTRIES_TYPE) || !canMoveTo(dirId)) return;
		e.preventDefault();
		e.stopPropagation();
		e.dataTransfer.dropEffect = "move";
		dropTarget.value = dirId;
	};
	const onDragLeave = (e: DragEvent, dirId: string) => {
		// Into one of its own children (an icon, a cell): still over it
		if ((e.currentTarget as Node).contains(e.relatedTarget as Node | null)) return;
		if (dropTarget.value === dirId) dropTarget.value = null;
	};
	const onDrop = (e: DragEvent, dirId: string) => {
		const ids = dragging.value;
		const takes = canMoveTo(dirId);
		onDragEnd();
		if (!ids || !takes) return;
		e.preventDefault();
		e.stopPropagation();
		void moveEntries(ids, dirId);
	};

	return { canDrag, onDragStart, onDragEnd, onDragOver, onDragLeave, onDrop, dropTarget };
}
