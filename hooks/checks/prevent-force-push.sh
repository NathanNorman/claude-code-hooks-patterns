#!/bin/bash
# PreToolUse check: block git push --force, -f, and +refspec pushes.
# --force-with-lease passes; it refuses to overwrite commits you haven't fetched.
cmd=$(jq -r '.tool_input.command // ""')

if grep -qE 'git[[:space:]]+push([[:space:]][^;&|]*)?[[:space:]](--force|-f|\+[^[:space:]]+)([[:space:]]|$)' <<<"$cmd"; then
  echo "Blocked: force push. Use --force-with-lease if you have to overwrite." >&2
  exit 2
fi
exit 0
