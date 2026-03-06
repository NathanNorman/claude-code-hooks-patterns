#!/bin/bash
# Check module: Warn on rm commands
#
# Called by the orchestrator with the command as $1.
# Exit 0 = pass, exit 2 = block.

COMMAND="$1"

if echo "$COMMAND" | grep -qE '\brm\s+(-[a-zA-Z]*)?.*(/|\*|~)'; then
    cat >&2 <<EOF
WARNING: Potentially dangerous rm command detected.

This rm targets a broad path or uses wildcards. Double-check
that you're removing the right files.

Command: $COMMAND
EOF
    exit 2
fi

exit 0
