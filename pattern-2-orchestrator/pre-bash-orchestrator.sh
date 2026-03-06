#!/bin/bash
# Pattern 2: The Orchestrator — Single entry point for multiple checks
#
# Instead of registering 8 separate hooks in settings.json, register
# this one script. It delegates to check modules in a checks/ directory.
#
# Each check module:
#   - Takes the command as $1
#   - Exits 0 to pass, 2 to block (with message on stderr)
#   - Is independently testable: echo "git push --force" | ./checks/prevent-force-push.sh
#
# Hook config (settings.json):
#   "PreToolUse": [{ "matcher": "Bash", "hooks": [{ "type": "command", "command": "/path/to/pre-bash-orchestrator.sh" }] }]

HOOK_DATA=$(cat)
COMMAND=$(echo "$HOOK_DATA" | jq -r '.tool_input.command // ""')
[[ -z "$COMMAND" ]] && exit 0

# Resolve checks directory relative to this script
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CHECKS_DIR="$SCRIPT_DIR/checks"

# Run checks sequentially — first block wins.
# Order matters: put hard blocks (force-push, rm) before soft warnings.
for check in \
    "$CHECKS_DIR/prevent-force-push.sh" \
    "$CHECKS_DIR/rm-safety-check.sh" \
    "$CHECKS_DIR/block-broad-find.sh"
do
    if [[ -x "$check" ]]; then
        "$check" "$COMMAND"
        [[ $? -eq 2 ]] && exit 2
    fi
done

exit 0
