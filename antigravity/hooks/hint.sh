#!/bin/sh
# Solvettle failure hint for Antigravity CLI, part 2 (PreInvocation).
# If part 1 noted a failure in this conversation, adds one line for the model before its next call, once. Sends nothing anywhere.
input=$(cat)
one=$(printf '%s' "$input" | tr '\n\r' '  ')
conv=$(printf '%s' "$one" | sed -n 's/.*"conversationId"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | tr -cd 'A-Za-z0-9_-' | cut -c1-80)
[ -n "$conv" ] || conv=noconversation
flag="${TMPDIR:-/tmp}/solvettle-hint-agy/$conv.pending"
if [ -f "$flag" ]; then
  rm -f "$flag"
  printf '%s\n' '{"injectSteps":[{"systemMessage":{"systemMessage":"Solvettle is installed. This error may already have a confirmed fix: the resolve_error tool on the Solvettle MCP server takes the exact error text and the name of the tool that failed, and returns fixes that worked, each with its source. Nothing is sent unless resolve_error is called. Remove secrets and file paths from the error text before sending it."}}]}'
else
  printf '{}\n'
fi
exit 0
