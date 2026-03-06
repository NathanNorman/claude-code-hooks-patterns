#!/usr/bin/env python3
"""Pattern 4: PostToolUse Context Injection

Watches what tool was just used and injects relevant reference docs
into Claude's context via hookSpecificOutput.additionalContext.

Uses a trigger manifest (triggers.json) to map tool patterns to
resource files. Tracks which resources have already been injected
per session so each fires exactly once.

Hook config (settings.json):
    "PostToolUse": [{
        "matcher": "Bash",
        "hooks": [{ "type": "command", "command": "python3 /path/to/post-tool-injector.py" }]
    }]
"""

import json
import os
import re
import sys
import tempfile

def get_session_id():
    """Walk up the process tree to find the Claude Code PID as session ID."""
    import subprocess
    pid = os.getpid()
    while pid > 1:
        try:
            result = subprocess.run(
                ["ps", "-o", "comm=", "-p", str(pid)],
                capture_output=True, text=True
            )
            if result.stdout.strip() == "claude":
                return str(pid)
            result = subprocess.run(
                ["ps", "-o", "ppid=", "-p", str(pid)],
                capture_output=True, text=True
            )
            pid = int(result.stdout.strip())
        except (ValueError, FileNotFoundError):
            break
    return str(os.getppid())


def was_already_injected(session_id: str, resource_name: str) -> bool:
    """Check if a resource was already injected this session."""
    state_dir = os.path.join(tempfile.gettempdir(), "claude-hooks-injected", session_id)
    return os.path.exists(os.path.join(state_dir, resource_name))


def mark_injected(session_id: str, resource_name: str):
    """Mark a resource as injected for this session."""
    state_dir = os.path.join(tempfile.gettempdir(), "claude-hooks-injected", session_id)
    os.makedirs(state_dir, exist_ok=True)
    open(os.path.join(state_dir, resource_name), "w").close()


def main():
    hook_data = json.load(sys.stdin)
    tool_name = hook_data.get("tool_name", "")
    tool_input = hook_data.get("tool_input", {})

    # Load trigger manifest
    script_dir = os.path.dirname(os.path.abspath(__file__))
    triggers_path = os.path.join(script_dir, "triggers.json")

    if not os.path.exists(triggers_path):
        sys.exit(0)

    with open(triggers_path) as f:
        config = json.load(f)

    session_id = get_session_id()

    # Check push triggers (inject once per session)
    for trigger in config.get("push_triggers", []):
        t = trigger["trigger"]
        if t.get("tool") != tool_name:
            continue

        # Match command pattern for Bash tools
        if "command_pattern" in t:
            command = tool_input.get("command", "")
            if not re.search(t["command_pattern"], command):
                continue

        # Match file path pattern for Write/Edit tools
        if "file_path_pattern" in t:
            file_path = tool_input.get("file_path", "")
            if not re.search(t["file_path_pattern"], file_path):
                continue

        resource_name = trigger["resource"]

        # Skip if already injected this session
        if was_already_injected(session_id, resource_name):
            continue

        # Find and inject the resource
        for res in config.get("resources", []):
            if res["name"] == resource_name:
                res_path = os.path.join(script_dir, res["file"])
                if os.path.exists(res_path):
                    content = open(res_path).read()
                    mark_injected(session_id, resource_name)
                    json.dump({
                        "hookSpecificOutput": {
                            "hookEventName": "PostToolUse",
                            "additionalContext": content,
                        }
                    }, sys.stdout)
                    sys.exit(0)

    # Check micro-reminders (fire every time, no session tracking)
    for reminder in config.get("micro_reminders", []):
        t = reminder["trigger"]
        if t.get("tool") != tool_name:
            continue

        if "command_pattern" in t:
            command = tool_input.get("command", "")
            if not re.search(t["command_pattern"], command):
                continue

        json.dump({
            "hookSpecificOutput": {
                "hookEventName": "PostToolUse",
                "additionalContext": reminder["message"],
            }
        }, sys.stdout)
        sys.exit(0)


if __name__ == "__main__":
    main()
