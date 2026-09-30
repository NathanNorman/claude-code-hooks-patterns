#!/usr/bin/env python3
"""PostToolUse hook: send a reference doc the first time its trigger matches in a session."""
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
STATE = os.path.expanduser("~/.claude/hooks/state/injected")

event = json.load(sys.stdin)
args = event.get("tool_input") or {}
with open(os.path.join(HERE, "triggers.json")) as f:
    rules = json.load(f)["push_triggers"]

for rule in rules:
    t = rule["trigger"]
    if t["tool"] != event.get("tool_name"):
        continue
    # A missing pattern is "" and matches anything.
    if not re.search(t.get("command_pattern", ""), args.get("command", "")):
        continue
    if not re.search(t.get("file_path_pattern", ""), args.get("file_path", "")):
        continue
    marker = os.path.join(STATE, event.get("session_id", "unknown"), rule["resource"])
    if os.path.exists(marker):
        continue  # already sent in this session
    os.makedirs(os.path.dirname(marker), exist_ok=True)
    open(marker, "w").close()
    with open(os.path.join(HERE, "resources", rule["resource"] + ".md")) as f:
        doc = f.read()
    json.dump({"hookSpecificOutput": {"hookEventName": "PostToolUse",
                                      "additionalContext": doc}}, sys.stdout)
    break
