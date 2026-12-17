import { fileURLToPath } from "node:url";
import { defineConfig } from "vitest/config";

export default defineConfig({
	resolve: {
		alias: {
			"@": fileURLToPath(new URL("../vm6502/src", import.meta.url)),
		},
	},
	test: {
		name: "applesoft2",
	},
});
