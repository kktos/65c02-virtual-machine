import type { IBus } from "@/types/bus.interface";
import type { NativeTrapsConfig } from "@/types/machine.interface";
import type { NativeTrap, NativeTrapSet } from "../nativeTraps";

// Vite-specific way to handle dynamic imports in workers.
const trapModules = import.meta.glob("../../../machines/**/*.traps.ts");
const BASE_PATH = "../../../machines";

/**
 * The machine's native trap sets (MachineConfig.nativeTraps), their modules loaded. A set's `scope`: each trap
 * declines while the bus maps another scope at its address (the language card over a ROM). One that doesn't
 * load is logged and left out.
 */
export async function loadNativeTraps(configs: NativeTrapsConfig[] = [], bus: IBus): Promise<NativeTrapSet[]> {
	const sets = await Promise.all(
		configs.map(async (config): Promise<NativeTrapSet | null> => {
			const key = `${BASE_PATH}/${config.path}.ts`;
			const loader = trapModules[key];
			if (!loader) {
				console.error(`Native traps "${config.name}": could not find a module loader for key: ${key}`);
				return null;
			}
			const factory = ((await loader()) as Record<string, unknown>)[config.export];
			if (typeof factory !== "function") {
				console.error(
					`Native traps "${config.name}": could not find function ${config.export} in module ${key}`,
				);
				return null;
			}
			const traps = (factory as () => Map<number, NativeTrap>)();
			const { scope } = config;
			if (scope === undefined) return { name: config.name, traps };
			if (!bus.getScope) {
				console.error(`Native traps "${config.name}": a scope (${scope}), but the bus has no getScope`);
				return null;
			}
			const scoped = new Map<number, NativeTrap>();
			for (const [address, trap] of traps)
				scoped.set(address, (ctx) => (bus.getScope?.(address) === scope ? trap(ctx) : false));
			return { name: config.name, traps: scoped };
		}),
	);
	return sets.filter((set) => set !== null);
}
