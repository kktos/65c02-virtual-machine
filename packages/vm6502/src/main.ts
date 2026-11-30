import { createApp } from "vue";
import "./style.css";
// Applies the saved theme before the first render
import "./composables/useTheme";
import App from "./app/App.vue";
import { startMcp } from "./lib/mcp";
import { routeHypercallLogs } from "./lib/hypercallEffects";

createApp(App).mount("#app");

routeHypercallLogs();

startMcp();
