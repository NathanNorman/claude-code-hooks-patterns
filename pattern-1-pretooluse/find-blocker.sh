#!/bin/bash
# Pattern 1: PreToolUse Interception — Block `find` on broad paths
#
# Prevents Claude Code from running `find` on `/` or `~`, which can be
# extremely slow and noisy. Suggests using Glob or Grep tools instead.
#
# Hook config (settings.json):
#   "PreToolUse": [{ "matcher": "Bash", "hooks": [{ "type": "command", "command": "/path/to/find-blocker.sh" }] }]
#
# Exit codes:
#   0 = allow the command
#   2 = block the command (stderr message shown to Claude)

HOOK_DATA=$(cat)
COMMAND=$(echo "$HOOK_DATA" | jq -r '.tool_input.command // ""')

# Block find on broad paths (/, ~, $HOME)
if echo "$COMMAND" | grep -qE 'find\s+(/|~|\$HOME)\s'; then
    cat >&2 <<EOF
BLOCKED: find on broad path detected.

Use the Glob tool for file name matching or Grep for content search.
These are faster and won't traverse the entire filesystem.

Attempted command: $COMMAND
EOF
    exit 2
fi

exit 0
