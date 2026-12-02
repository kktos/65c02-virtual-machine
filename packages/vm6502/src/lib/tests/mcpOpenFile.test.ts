import { beforeEach, describe, expect, it, vi } from "vitest";
import { ref, shallowRef } from "vue";
import type { MachineConfig } from "@/types/machine.interface";

vi.stubGlobal("localStorage", { getItem: () => null, setItem: () => undefined });

const isRunning = ref(true);
const vm = {
	ready: Promise.resolve(),
	machineConfig: {
		name: "Apple //e",
		disk: { enabled: true, formats: ["apple2"] },
		files: [
			{
				extensions: ["bas"],
				label: "Applesoft BASIC program",
				action: { kind: "type", before: "NEW\n", after: "RUN\n" },
			},
		],
	} as Partial<MachineConfig>,
	typeText: vi.fn(async (text: string) => ({ queued: text.length, skipped: 0 })),
};

const consoleOut = { showConsole: vi.fn(), print: vi.fn() };
const runCommand = vi.fn(async (_text: string) => ({ ok: true, output: [{ content: "Assembled $300-$302" }] }));
const insertFile = vi.fn(async (_vm: unknown, name: string, data: ArrayBuffer) => ({
	key: name,
	size: data.byteLength,
}));

vi.mock("@/composables/useMachine", () => ({ useMachine: () => ({ vm: shallowRef(vm), isRunning }) }));
vi.mock("@/composables/useCmdConsole", () => ({ useCmdConsole: () => consoleOut }));
vi.mock("@/composables/useCommands", () => ({ useCommands: () => ({ runCommand, error: ref(null) }) }));
vi.mock("@/composables/useSymbols", () => ({ useSymbols: () => ({ getAddressForLabel: () => undefined }) }));
vi.mock("@/composables/useDiskDrive", async () => {
	const { formatExtensions } = await import("@/lib/disk/formats");
	const diskExtensions = (v: typeof vm) => formatExtensions(v.machineConfig.disk?.formats ?? []);
	return { diskExtensions, isDiskFor: () => false, useDiskDrive: () => ({ insertFile }) };
});

const { findTool, HOST_FILE_KEY } = await import("@/lib/mcp/tools");
const call = (path: unknown) =>
	findTool("open_file")!
		.execute({ path }, {})
		.then((r) => JSON.parse(r as string));

// What the vm6502-mcp server sends in place of the path it read.
const hostFile = (name: string, text: string) => ({
	name,
	path: `/home/me/${name}`,
	size: text.length,
	data: btoa(text),
});

describe("open_file tool", () => {
	beforeEach(() => {
		isRunning.value = true;
		vm.machineConfig.disk = { enabled: true, formats: ["apple2"] };
		vi.clearAllMocks();
	});

	it("marks path as a host file for the relay", () => {
		const schema = findTool("open_file")!.inputSchema as unknown as {
			properties: Record<string, Record<string, unknown>>;
		};
		expect(schema.properties.path?.[HOST_FILE_KEY]).toBe(true);
	});

	it("types a machine's file: before, the file, after", async () => {
		const result = await call(hostFile("HELLO.BAS", '10 PRINT "HI"\r\n'));
		expect(vm.typeText).toHaveBeenCalledWith('NEW\n10 PRINT "HI"\nRUN\n');
		expect(result).toEqual({
			path: "/home/me/HELLO.BAS",
			as: "Applesoft BASIC program",
			message: "HELLO.BAS: typing 22 keys.",
			queued: 22,
			skipped: 0,
		});
	});

	it("says the keys wait when the machine is paused", async () => {
		isRunning.value = false;
		expect((await call(hostFile("a.bas", "10 END"))).message).toMatch(/paused/);
	});

	it("runs an .asm listing in the console", async () => {
		const result = await call(hostFile("demo.asm", "asm $300\n RTS\n."));
		expect(consoleOut.showConsole).toHaveBeenCalled();
		expect(runCommand).toHaveBeenCalledWith("asm $300\n RTS\n.", vm, { standalone: true, source: "file" });
		expect(result).toMatchObject({ as: "mini-assembler listing", output: "Assembled $300-$302" });
	});

	it("refuses an .asm that isn't a listing, and a listing that fails", async () => {
		await expect(call(hostFile("demo.asm", " RTS"))).rejects.toThrow(/not a mini-assembler listing/);
		runCommand.mockResolvedValueOnce({ ok: false, output: [], error: "Bad opcode" } as never);
		await expect(call(hostFile("demo.asm", "asm $300\n XYZ\n."))).rejects.toThrow("Bad opcode");
		expect(consoleOut.print).toHaveBeenCalledWith("error", "Bad opcode");
	});

	it("puts a disk image in the drive", async () => {
		const result = await call(hostFile("conan.po", "disk"));
		expect(insertFile).toHaveBeenCalledWith(vm, "conan.po", expect.any(ArrayBuffer));
		expect(insertFile.mock.calls[0]![2].byteLength).toBe(4);
		expect(result).toMatchObject({ as: "disk image", message: "conan.po: in the drive" });
	});

	it("refuses a file the machine doesn't take, naming those it does", async () => {
		await expect(call(hostFile("notes.txt", "x"))).rejects.toThrow(
			/notes\.txt: the Apple \/\/e doesn't take this file \(it takes \.bas, \.asm, \.po/,
		);
		vm.machineConfig.disk = { enabled: false, formats: ["apple2"] };
		await expect(call(hostFile("conan.po", "x"))).rejects.toThrow(/it takes \.bas, \.asm\)/);
	});
});
