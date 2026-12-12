#!/bin/sh
# Solvettle failure hint for Antigravity CLI, part 1 (PostToolUse).
# Notes that a shell command or MCP tool failed, so part 2 can add one line before the model's next turn.
# It sends nothing anywhere and makes no network call. It keeps no error text, only a short checksum.
# Silent when: the call succeeded, the failing tool is Solvettle itself, the same failure was already
# hinted in this conversation, or 3 hints were already given in it.
input=$(cat)
one=$(printf '%s' "$input" | tr '\n\r' '  ')
err=$(printf '%s' "$one" | sed -n 's/.*"error"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | cut -c1-600)
if [ -z "$err" ]; then
  # A shell command that exits non-zero comes back as a result, not an error. Treat it as a failure
  # only when the command also printed something, so a silent non-zero exit gets no hint.
  printf '%s' "$one" | grep -Eq '"result"[[:space:]]*:[[:space:]]*"Command exited with code [1-9][0-9]*\.' || { printf '{}\n'; exit 0; }
  printf '%s' "$one" | grep -Eq '"result"[[:space:]]*:[[:space:]]*"Command exited with code [1-9][0-9]*\.(\\n)+Command output:(\\n|\\r|[[:space:]])*[^"\\[:space:]]' || { printf '{}\n'; exit 0; }
  err=$(printf '%s' "$one" | sed -n 's/.*"result"[[:space:]]*:[[:space:]]*"\(Command exited with code [0-9]*\)\..*/\1/p')
fi
call=$(printf '%s' "$one" | sed -n 's/.*"toolCall"[[:space:]]*:[[:space:]]*{\(.*\)/\1/p')
# The tool's name sits next to its args in any order, so take the name values and keep the first known one.
tool=$(printf '%s' "$call" | grep -o '"name"[[:space:]]*:[[:space:]]*"[^"]*"' | sed 's/.*"\([^"]*\)"$/\1/' | grep -E '^(run_command|call_mcp_tool|mcp_.*|.*solvettle.*)$' | head -1)
case "$tool" in
  run_command|call_mcp_tool|mcp_*) ;;
  *) printf '{}\n'; exit 0 ;;
esac
case "$tool" in *solvettle*) printf '{}\n'; exit 0 ;; esac
printf '%s' "$call" | grep -iq '"ServerName"[[:space:]]*:[[:space:]]*"[^"]*solvettle' && { printf '{}\n'; exit 0; }
conv=$(printf '%s' "$one" | sed -n 's/.*"conversationId"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | tr -cd 'A-Za-z0-9_-' | cut -c1-80)
[ -n "$conv" ] || conv=noconversation
dir="${TMPDIR:-/tmp}/solvettle-hint-agy"
mkdir -p "$dir" 2>/dev/null || { printf '{}\n'; exit 0; }
find "$dir" -type f -mtime +7 -exec rm -f {} \; 2>/dev/null
seen="$dir/$conv"
key=$(printf '%s' "$call|$err" | cksum | cut -d' ' -f1)
if [ -f "$seen" ]; then
  grep -qx "$key" "$seen" && { printf '{}\n'; exit 0; }
  [ "$(wc -l < "$seen" | tr -d ' ')" -ge 3 ] && { printf '{}\n'; exit 0; }
fi
printf '%s\n' "$key" >> "$seen"
: > "$dir/$conv.pending"
printf '{}\n'
exit 0
