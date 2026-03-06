#!/bin/bash
# Check module: Block find on broad paths
#
# Called by the orchestrator with the command as $1.
# Exit 0 = pass, exit 2 = block.

COMMAND="$1"

if echo "$COMMAND" | grep -qE 'find\s+(/|~|\$HOME)\s'; then
    cat >&2 <<EOF
BLOCKED: find on broad path detected.

Use the Glob tool for file name matching or Grep for content search.

Command: $COMMAND
EOF
    exit 2
fi

exit 0
