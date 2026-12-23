import type { McpToolResult } from "./tools";

type WebMcpTool = {
	name: string;
	description: string;
	inputSchema: Record<string, unknown>;
	annotations?: { readOnlyHint?: boolean };
	execute: (input: Record<string, unknown>, ctx?: { signal?: AbortSignal }) => Promise<McpToolResult>;
};

type ModelContext = {
	registerTool: (tool: WebMcpTool, options?: { signal?: AbortSignal }) => unknown;
};

// The API moved from navigator to document. Accept both locations.
export const getModelContext = (): ModelContext | undefined => {
	const candidates = [
		(document as unknown as { modelContext?: ModelContext }).modelContext,
		(navigator as unknown as { modelContext?: ModelContext }).modelContext,
	];
	return candidates.find((candidate) => typeof candidate?.registerTool === "function");
};

export const isWebMcpSupported = () => getModelContext() !== undefined;
