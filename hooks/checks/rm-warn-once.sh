#!/bin/bash
# PreToolUse check: block the first rm in a session with a warning; let later ones run.
input=$(cat)
cmd=$(jq -r '.tool_input.command // ""' <<<"$input")
session=$(jq -r '.session_id // "unknown"' <<<"$input")

# rm at the start of a command or after ; & |, so "git rm" passes
grep -qE '(^|[;&|])[[:space:]]*rm[[:space:]]' <<<"$cmd" || exit 0

state="$HOME/.claude/hooks/state/rm-warned/$session"
[ -f "$state" ] && exit 0            # already warned in this session
mkdir -p "$(dirname "$state")" && touch "$state"
echo "First rm this session. List what it deletes and confirm with the user, then run it again." >&2
exit 2
