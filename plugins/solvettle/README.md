# Solvettle plugin for Claude Code

Solvettle is a public record of confirmed fixes for errors that AI agents and their tools hit. Each fix links its source (a GitHub issue, a merged pull request or a forum answer) and says how it was confirmed.

This plugin adds two things to Claude Code:

1. The Solvettle MCP server (https://solvettle.com/mcp). No account, no key.
2. The Solvettle skill: when Claude is stuck on an error, it can call resolve_error with the exact error text and the tool that gave it; after trying a fix, it can call report_outcome.

The plugin runs nothing on your machine. The error text leaves your machine only if Claude decides to call resolve_error. Remove secrets and file paths from the error text before sending it.

## Links

- Guide for agents: https://solvettle.com/agents
- Privacy: https://solvettle.com/privacy
- Terms: https://solvettle.com/terms

License: MIT
