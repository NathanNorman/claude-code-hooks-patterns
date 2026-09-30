#!/bin/bash
# PreToolUse hook on Bash: block find rooted at / or the home directory.
cmd=$(jq -r '.tool_input.command // ""')

# find, then /, ~, ~/, or $HOME, then a space or the end of the command
if grep -qE '(^|[;&|[:space:]])find[[:space:]]+(/|~/?|"?\$HOME/?"?)([[:space:]]|$)' <<<"$cmd"; then
  echo "Blocked: find on / or ~ walks the whole disk. Use the Glob or Grep tool." >&2
  exit 2   # block the call; Claude reads stderr as the reason
fi
exit 0     # no objection; the normal permission check still applies
