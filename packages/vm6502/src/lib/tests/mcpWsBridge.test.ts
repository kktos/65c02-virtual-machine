import { expect, it, vi } from "vitest";
import { nextTick, ref } from "vue";
import { startWsBridge } from "@/lib/mcp/wsBridge";

const selectedMachine = ref({ name: "KlausTest" });
const tools = [{ name: "get_registers" }];

vi.mock("@/composables/useMachine", () => ({ useMachine: () => ({ selectedMachine }) }));
vi.mock("@/lib/mcp/tools", () => ({ findTool: vi.fn(), getToolDescriptors: () => tools }));

class FakeSocket {
	static readonly OPEN = 1;
	static readonly connections: FakeSocket[] = [];

	readyState = 0;
	onopen?: () => void;
	onclose?: (event: { code: number }) => void;
	send = vi.fn<(message: string) => void>();

	constructor() {
		FakeSocket.connections.push(this);
	}

	open() {
		this.readyState = FakeSocket.OPEN;
		this.onopen?.();
	}
}

it("advertises tools on every connection and only the machine name when it changes", async () => {
	vi.useFakeTimers();
	vi.stubGlobal("WebSocket", FakeSocket);
	try {
		startWsBridge();
		const first = FakeSocket.connections[0]!;
		first.open();
		expect(first.send).toHaveBeenNthCalledWith(1, JSON.stringify({ hello: { machine: "KlausTest", tools } }));

		selectedMachine.value = { name: "Apple //e" };
		await nextTick();
		expect(first.send).toHaveBeenNthCalledWith(2, JSON.stringify({ hello: { machine: "Apple //e" } }));

		first.readyState = 3;
		first.onclose?.({ code: 1006 });
		selectedMachine.value = { name: "Commodore PET 3032" };
		await nextTick();
		expect(first.send).toHaveBeenCalledTimes(2);

		await vi.advanceTimersByTimeAsync(1000);
		const second = FakeSocket.connections[1]!;
		second.open();
		expect(second.send).toHaveBeenCalledExactlyOnceWith(
			JSON.stringify({ hello: { machine: "Commodore PET 3032", tools } }),
		);
	} finally {
		vi.unstubAllGlobals();
		vi.useRealTimers();
	}
});
