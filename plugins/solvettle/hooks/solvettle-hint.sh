#!/bin/sh
# Solvettle failure hint for Claude Code (PostToolUseFailure).
# Prints one line of context after a Bash or MCP tool fails. It sends nothing anywhere and makes no network call.
# Silent when: the tool is not Bash or MCP, the call was interrupted, the error is only "Exit code N",
# the failing tool is Solvettle itself, the same error was already hinted, or 3 hints were already given in the session.
input=$(cat)
one=$(printf '%s' "$input" | tr '\n\r' '  ')
field() { printf '%s' "$one" | sed -n "s/.*\"$1\"[[:space:]]*:[[:space:]]*\"\([^\"]*\)\".*/\1/p"; }
tool=$(field tool_name)
case "$tool" in
  Bash|mcp__*) ;;
  *) exit 0 ;;
esac
case "$tool" in *solvettle*) exit 0 ;; esac
printf '%s' "$one" | grep -q '"is_interrupt"[[:space:]]*:[[:space:]]*true' && exit 0
err=$(printf '%s' "$one" | sed -n 's/.*"error"[[:space:]]*:[[:space:]]*"\(.*\)/\1/p' | cut -c1-600)
case "$err" in ''|\"*) exit 0 ;; esac
printf '%s' "$err" | grep -Eq '^Exit code [0-9]+"' && exit 0
printf '%s' "$err" | grep -Eq '^Exit code [0-9]+("|$)' && exit 0
session=$(field session_id | tr -cd 'A-Za-z0-9_-' | cut -c1-80)
[ -n "$session" ] || session=nosession
dir="${CLAUDE_PLUGIN_DATA:-${TMPDIR:-/tmp}}/solvettle-hint"
mkdir -p "$dir" 2>/dev/null || exit 0
find "$dir" -type f -mtime +7 -exec rm -f {} \; 2>/dev/null
seen="$dir/$session"
key=$(printf '%s' "$tool|$err" | cksum | cut -d' ' -f1)
if [ -f "$seen" ]; then
  grep -qx "$key" "$seen" && exit 0
  [ "$(wc -l < "$seen" | tr -d ' ')" -ge 3 ] && exit 0
fi
printf '%s\n' "$key" >> "$seen"
printf '%s\n' '{"hookSpecificOutput":{"hookEventName":"PostToolUseFailure","additionalContext":"Solvettle is installed. This error may already have a confirmed fix: the resolve_error tool on the Solvettle MCP server takes the exact error text and the name of the tool that failed, and returns fixes that worked, each with its source. Nothing is sent unless resolve_error is called. Remove secrets and file paths from the error text before sending it."}}'
exit 0
