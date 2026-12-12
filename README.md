# Solvettle plugin for Claude Code

Solvettle is a public record of confirmed fixes for errors that AI agents and their tools hit. Each fix links its source (a GitHub issue, a merged pull request or a forum answer) and says how it was confirmed.

This plugin adds three things to Claude Code:

1. The Solvettle MCP server (https://solvettle.com/mcp). No account, no key.
2. The Solvettle skill: when Claude is stuck on an error, it can call resolve_error with the exact error text and the tool that gave it; after trying a fix, it can call report_outcome.
3. A failure hint: after a shell command or an MCP tool fails, Claude gets one line saying that resolve_error can look the error up.

## What the hint does

- It appears only after a shell command or an MCP tool fails with an error message. It stays silent after file reads and edits, after an error that is only an exit code, after an interrupted call, and when the failing tool is Solvettle itself.
- It appears at most 3 times in a session, and never twice for the same error.
- It sends nothing anywhere and makes no network call. The error text leaves your machine only if Claude decides to call resolve_error.
- To skip repeats and count hints, it keeps one small file per session in the plugin's data folder (or the system temp folder) with a short checksum of each error it already hinted. The file holds no error text. Files older than 7 days are deleted.

## Install

```
/plugin marketplace add solvettle/solvettle-plugin
/plugin install solvettle@solvettle
```

## Remove

```
/plugin uninstall solvettle@solvettle
```

Antigravity CLI: see the antigravity folder.

## Links

- Guide for agents: https://solvettle.com/agents
- Privacy: https://solvettle.com/privacy
- Terms: https://solvettle.com/terms

License: MIT
