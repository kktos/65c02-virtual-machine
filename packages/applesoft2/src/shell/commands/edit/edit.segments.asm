/* EDIT's memory (PLAN.md, Memory). BIN/EDIT goes where the shell puts it; EDIT.AUX runs in aux RAM, from its start. */
				.segment	EDIT { reloc: true }
				.segment	EDITAUX { start: $0800, size: 0 }
