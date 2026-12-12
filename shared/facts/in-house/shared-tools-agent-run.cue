package inhouse

inHouse: "shared/tools/src/bin/agent-run.ts": {
	verdict:    "build"
	owner_role: "platform"
	purpose:    "The agent port: runs a versioned task of shared/agents/tasks through one adapter of an agent command-line tool (Claude Code headless today), the same locally and in CI"
	reason:     "The founder chose one entry point of ours over the vendor's action (decision 2026-12-11-mutation-testing-renovate-and-the-agent-port); the adapter is a thin call of the pinned CLI in print mode, and another CLI is another adapter"
	alternatives: [
		{name: "anthropics/claude-code-action", url: "https://github.com/anthropics/claude-code-action", read: "2026-12-11"},
		{name: "Claude Code headless mode", url: "https://docs.claude.com/en/docs/claude-code/headless", read: "2026-12-11"},
		{name: "OpenCode run", url: "https://opencode.ai/docs/cli/", read: "2026-12-11"},
	]
}
