import { createApp } from "vue";
import "./style.css";
// Applies the saved theme before the first render
import "./composables/useTheme";
import App from "./app/App.vue";
import { isWebMcpSupported } from "./lib/mcp/modelContext";
import { routeHypercallLogs } from "./lib/hypercallEffects";

createApp(App).mount("#app");

routeHypercallLogs();

if (new URLSearchParams(window.location.search).has("mcp") || isWebMcpSupported()) {
	void import("./lib/mcp")
		.then(({ startMcp }) => startMcp())
		.catch((error) => console.error("Could not load MCP", error));
}
