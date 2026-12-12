# Solvettle plugin for Antigravity CLI

Solvettle is a public record of confirmed fixes for errors that AI agents and their tools hit. Each fix links its source (a GitHub issue, a merged pull request or a forum answer) and says how it was confirmed.

This plugin adds three things to Antigravity:

1. The Solvettle MCP server (https://solvettle.com/mcp). No account, no key.
2. The Solvettle skill: when the agent is stuck on an error, it can call resolve_error with the exact error text and the tool that gave it; after trying a fix, it can call report_outcome.
3. A failure hint: after a shell command or an MCP tool fails, the agent gets one line saying that resolve_error can look the error up.

## What the hint does

- It appears after a shell command exits with a non-zero code and prints an error, or after an MCP tool returns an error. It stays silent after a command that fails without printing anything, after other tools, and when the failing tool is Solvettle itself.
- It appears at most 3 times in a conversation, and never twice for the same failure.
- It sends nothing anywhere and makes no network call. The error text leaves your machine only if the agent decides to call resolve_error.
- To skip repeats and count hints, it keeps one small file per conversation in the system temp folder with a short checksum of each failure it already hinted. The file holds no error text. Files older than 7 days are deleted.
- The hint runs in Antigravity CLI. The MCP server and the skill work wherever the plugin is installed.

## Install

```
agy plugin install https://github.com/solvettle/solvettle-plugin/antigravity
```

## Remove

```
agy plugin uninstall solvettle
```

## Links

- Guide for agents: https://solvettle.com/agents
- Privacy: https://solvettle.com/privacy
- Terms: https://solvettle.com/terms

License: MIT
