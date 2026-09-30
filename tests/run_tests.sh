#!/bin/bash
# Pipes sample hook input into every script and checks the result.
# Runs against a throwaway HOME, so real hook state is never touched.
SRC="$(cd "$(dirname "$0")/.." && pwd)"
PY="${PYTHON:-python3}"
T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT

export HOME="$T/home"
mkdir -p "$HOME/.claude"
cp -R "$SRC/hooks" "$HOME/.claude/hooks"
H="$HOME/.claude/hooks"
C="$H/checks"
chmod +x "$H"/*.sh "$C"/*.sh
pass=0
fail=0

record() {  # record <ok|FAIL> <message>
  if [ "$1" = ok ]; then pass=$((pass + 1)); else fail=$((fail + 1)); fi
  printf '%-4s %s\n' "$1" "$2"
}

pre_input() {  # pre_input <command> [session]
  jq -nc --arg c "$1" --arg s "${2:-s1}" \
    '{session_id: $s, hook_event_name: "PreToolUse", tool_name: "Bash", tool_input: {command: $c}}'
}

expect() {  # expect <exit code> <script> <command> [session]
  local got
  pre_input "$3" "${4:-s1}" | "$2" >"$T/out" 2>"$T/err"
  got=$?
  if [ "$got" = "$1" ]; then r=ok; else r=FAIL; fi
  record "$r" "$(printf 'exit=%s want=%s  %-42s %s' "$got" "$1" "$3" "$(head -c 60 "$T/err")")"
}

echo "== Pattern 1: checks/block-broad-find.sh"
for c in 'find / -name foo' 'find ~ -name foo' 'find ~/ -name foo' 'find $HOME -name foo' \
         'find "$HOME" -name foo' 'ls && find / -name foo' 'find /'; do
  expect 2 "$C/block-broad-find.sh" "$c"
done
for c in 'find ~/Documents -name foo' 'find ~/src -name x' 'find . -name foo' \
         'git log --find-renames' 'echo findings /'; do
  expect 0 "$C/block-broad-find.sh" "$c"
done
echo "   known miss: a regex sees text, not where the command runs"
expect 0 "$C/block-broad-find.sh" 'cd / && find . -name foo'

echo "== Pattern 2: checks/prevent-force-push.sh"
for c in 'git push --force' 'git push -f origin main' 'git push origin main --force' 'git push origin +main'; do
  expect 2 "$C/prevent-force-push.sh" "$c"
done
for c in 'git push --force-with-lease' 'git push origin main' \
         'git push --force-with-lease --force-if-includes' 'git push -u origin feature'; do
  expect 0 "$C/prevent-force-push.sh" "$c"
done

echo "== Pattern 3: checks/rm-warn-once.sh"
expect 2 "$C/rm-warn-once.sh" 'rm foo.txt' A
expect 0 "$C/rm-warn-once.sh" 'rm bar.txt' A
expect 2 "$C/rm-warn-once.sh" 'rm foo.txt' B
expect 0 "$C/rm-warn-once.sh" 'git rm old.txt' C
expect 2 "$C/rm-warn-once.sh" 'ls && rm -rf build' C
expect 0 "$C/rm-warn-once.sh" 'rmdir empty' D

echo "== Pattern 2: pre-bash-orchestrator.sh"
O="$H/pre-bash-orchestrator.sh"
expect 2 "$O" 'git push --force' E
expect 0 "$O" 'ls -la' E
expect 2 "$O" 'rm x' E
expect 0 "$O" 'rm y' E
echo "   a missing check blocks instead of passing silently"
mv "$C/prevent-force-push.sh" "$T/moved.sh"
expect 2 "$O" 'ls -la' E
mv "$T/moved.sh" "$C/prevent-force-push.sh"
echo "   a check that prints JSON ends the run and its JSON is passed through"
cp "$C/rm-warn-once.sh" "$T/rm.bak"
cat >"$C/rm-warn-once.sh" <<'EOF'
#!/bin/bash
cat >/dev/null
echo '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"allow"}}'
EOF
expect 0 "$O" 'ls -la' F
if jq -e '.hookSpecificOutput.permissionDecision == "allow"' "$T/out" >/dev/null; then r=ok; else r=FAIL; fi
record "$r" "rewrite JSON passed through: $(cat "$T/out")"
cp "$T/rm.bak" "$C/rm-warn-once.sh"

echo "== Pattern 4: post-tool-injector.py and reset-injected.sh"
inject() {  # inject <want doc|none> <command> <session>
  local out n
  out=$(jq -nc --arg c "$2" --arg s "$3" \
          '{session_id: $s, hook_event_name: "PostToolUse", tool_name: "Bash", tool_input: {command: $c}}' \
        | "$PY" "$H/post-tool-injector.py")
  if [ "$1" = doc ]; then
    n=$(jq -r '.hookSpecificOutput.additionalContext | length' <<<"$out" 2>/dev/null)
    if [ -n "$n" ] && [ "$n" -gt 0 ] && [ "$n" -lt 10000 ]; then r=ok; else r=FAIL; fi
    record "$r" "$(printf 'doc (%s chars)  %-30s session=%s' "$n" "$2" "$3")"
  else
    if [ -z "$out" ]; then r=ok; else r=FAIL; fi
    record "$r" "$(printf 'no doc          %-30s session=%s' "$2" "$3")"
  fi
}
inject doc  'kubectl apply -f deploy.yaml' S1
inject none 'kubectl apply -f deploy.yaml' S1
inject none 'helm upgrade web ./chart' S1
inject doc  'helm upgrade web ./chart' S2
inject none 'kubectl get pods' S3
echo '{"session_id":"S1","hook_event_name":"SessionStart","source":"compact"}' | "$H/reset-injected.sh"
inject doc  'kubectl apply -f deploy.yaml' S1

echo "passed=$pass failed=$fail"
[ "$fail" -eq 0 ]
