#!/bin/bash
# PreToolUse hook on Bash: send the same input to each check, in order.
# A check exits 2 to block (its stderr is Claude's reason) or 0 to pass.
input=$(cat)
checks="$HOME/.claude/hooks/checks"

# Blocks first, rewrites last: a check that prints JSON ends the run.
for check in block-broad-find.sh prevent-force-push.sh rm-warn-once.sh; do
  out=$("$checks/$check" <<<"$input")
  status=$?
  [ "$status" -eq 2 ] && exit 2
  if [ "$status" -ne 0 ]; then       # missing or crashed: fail closed, loudly
    echo "Hook check $check failed with exit $status. Fix it before running commands." >&2
    exit 2
  fi
  [ -n "$out" ] && { echo "$out"; exit 0; }
done
exit 0
