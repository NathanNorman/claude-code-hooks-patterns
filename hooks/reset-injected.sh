#!/bin/bash
# SessionStart hook, matcher "compact": compaction summarizes injected docs away,
# so forget which ones this session was sent and let them fire again.
session=$(jq -r '.session_id // empty')
[ -n "$session" ] && rm -rf "$HOME/.claude/hooks/state/injected/$session"
exit 0
