#!/bin/bash
# Pattern 1: PreToolUse Interception — Warn on rm commands
#
# Blocks `rm` commands with a warning message. This is the simplest
# version — see pattern-3 for a "warn once, allow after" variant
# that uses session state.
#
# Exit codes:
#   0 = allow the command
#   2 = block the command (stderr message shown to Claude)

HOOK_DATA=$(cat)
COMMAND=$(echo "$HOOK_DATA" | jq -r '.tool_input.command // ""')

# Warn on any rm command
if echo "$COMMAND" | grep -qE '\brm\s'; then
    cat >&2 <<EOF
WARNING: rm command detected.

Please confirm this is intentional. If you need to remove files,
be specific about which files and why.

Attempted command: $COMMAND
EOF
    exit 2
fi

exit 0
