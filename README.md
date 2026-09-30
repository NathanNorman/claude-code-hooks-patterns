# Claude Code Hooks Patterns

Four hook patterns for steering Claude Code, from the post [Four Hooks Patterns for Steering Claude Code](https://nathan-norman.vercel.app/blog/claude-code-hooks-patterns). Rewritten in September 2026 against the current hooks API. The March 2026 version is in the git history.

## Patterns

| # | Pattern | Hook event | Files |
|---|---------|------------|-------|
| 1 | PreToolUse interception | `PreToolUse` | `hooks/checks/block-broad-find.sh` |
| 2 | Orchestrator | `PreToolUse` | `hooks/pre-bash-orchestrator.sh`, `hooks/checks/` |
| 3 | Session state | Any | `hooks/checks/rm-warn-once.sh` |
| 4 | Context injection | `PostToolUse`, `SessionStart` | `hooks/post-tool-injector.py`, `hooks/triggers.json`, `hooks/resources/`, `hooks/reset-injected.sh` |

Every check reads the hook's JSON input on stdin, so it works as a standalone hook, under the orchestrator, or from a test pipe.

`examples/rules/css.md` is a path-scoped rule, the built-in alternative to Pattern 4 when the trigger is a file rather than a command. Copy it into a project's `.claude/rules/`.

## Install

The `hooks/` folder mirrors `~/.claude/hooks/`. Back up any files with the same names, then copy it over and merge `settings-example.json` into `~/.claude/settings.json`:

```bash
cp -R hooks/. ~/.claude/hooks/
chmod +x ~/.claude/hooks/*.sh ~/.claude/hooks/checks/*.sh
```

## Test

`tests/run_tests.sh` pipes sample hook input into every script. It runs against a throwaway `HOME`, so it doesn't touch your real hook state:

```bash
bash tests/run_tests.sh
```

Set `PYTHON` to choose the interpreter for the Python hook (default `python3`).

## Requirements

- macOS or Linux
- bash, [jq](https://jqlang.github.io/jq/), and Python 3
- [Claude Code](https://code.claude.com/docs/en/overview)

## Docs

- [Hooks reference](https://code.claude.com/docs/en/hooks)
- [Hooks guide](https://code.claude.com/docs/en/hooks-guide)
- [Path-scoped rules](https://code.claude.com/docs/en/memory#path-specific-rules)

## License

MIT
