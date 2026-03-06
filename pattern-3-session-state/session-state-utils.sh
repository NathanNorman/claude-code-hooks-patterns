#!/bin/bash
# Pattern 3: Session State Files — Reusable utilities
#
# Provides two functions:
#   find_claude_pid  — Walks up the process tree to find the Claude Code PID
#   lazy_cleanup     — Removes stale state files from dead sessions (5% chance)
#
# Usage in a check script:
#   source "$(dirname "$0")/../pattern-3-session-state/session-state-utils.sh"
#   CLAUDE_PID=$(find_claude_pid)
#   STATE_DIR="$HOME/.claude/hooks/state/my-check"
#   STATE_FILE="$STATE_DIR/$CLAUDE_PID"
#   mkdir -p "$STATE_DIR"
#
#   if [ -f "$STATE_FILE" ]; then
#       exit 0  # Already warned this session
#   fi
#
#   touch "$STATE_FILE"
#   echo "First-time warning..." >&2
#   exit 2
#
#   # Run cleanup occasionally
#   lazy_cleanup "$STATE_DIR"

# Find the Claude Code session PID by walking up the process tree.
# Each hook invocation runs in a child process. This walks up via
# ppid until it finds the "claude" process, giving a stable session ID.
find_claude_pid() {
    local pid=$$
    while [ "$pid" != "1" ] && [ -n "$pid" ]; do
        local proc_name
        proc_name=$(ps -o comm= -p "$pid" 2>/dev/null | tr -d ' ')
        if [[ "$proc_name" == "claude" ]]; then
            echo "$pid"
            return 0
        fi
        pid=$(ps -o ppid= -p "$pid" 2>/dev/null | tr -d ' ')
    done
    # Fallback: use parent PID if claude process not found
    echo "$PPID"
}

# Lazy cleanup: runs with ~5% probability per invocation.
# Checks if the PID in each state filename is still alive.
# Dead PIDs get their state files removed.
#
# Args:
#   $1 — state directory to clean
lazy_cleanup() {
    local state_dir="$1"
    [ -d "$state_dir" ] || return 0

    # 5% chance (RANDOM is 0-32767, mod 20 == 0 is ~5%)
    if (( RANDOM % 20 == 0 )); then
        for pidfile in "$state_dir"/*; do
            [ -f "$pidfile" ] || continue
            local pid
            pid=$(basename "$pidfile")
            # Check if PID is still alive
            ps -p "$pid" >/dev/null 2>&1 || rm -f "$pidfile"
        done
    fi
}
