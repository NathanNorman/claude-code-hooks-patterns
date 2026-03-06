#!/bin/bash
# Check module: Block git push --force
#
# Called by the orchestrator with the command as $1.
# Exit 0 = pass, exit 2 = block.

COMMAND="$1"

if echo "$COMMAND" | grep -qE 'git\s+push\s+.*--force|git\s+push\s+-f\b'; then
    cat >&2 <<EOF
BLOCKED: Force push detected.

Force pushing can overwrite other people's work. Use --force-with-lease
if you need to overwrite, or better yet, create a new commit.

Command: $COMMAND
EOF
    exit 2
fi

exit 0
