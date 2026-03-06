# Claude Code Hooks Patterns

Four composable patterns for steering Claude Code agent behavior using hooks.

**Blog post:** [Four Hooks Patterns for Steering Claude Code](https://nathan-norman.vercel.app/blog/claude-code-hooks-patterns)

## Patterns

| # | Pattern | Hook Event | Purpose |
|---|---------|-----------|---------|
| 1 | [PreToolUse Interception](pattern-1-pretooluse/) | `PreToolUse` | Block or warn before a command runs |
| 2 | [Orchestrator](pattern-2-orchestrator/) | `PreToolUse` | Single entry point for multiple checks |
| 3 | [Session State Files](pattern-3-session-state/) | Any | Fire a hook once per session, not every time |
| 4 | [PostToolUse Context Injection](pattern-4-context-injection/) | `PostToolUse` | Push reference docs into context at the right moment |

## Quick Start

1. Copy any pattern's scripts to `~/.claude/hooks/`
2. Add the hook configuration to `~/.claude/settings.json` (see [settings-example.json](settings-example.json))
3. Make scripts executable: `chmod +x ~/.claude/hooks/*.sh`

## How They Compose

```
Agent wants to           Pattern 1              Command runs            Pattern 4
run a command  ────────► PreToolUse  ──allow──►  (tool executes)  ────► PostToolUse
                         │                                               │
                         │ block                                         │
                         ▼                                               ▼
                   Blocked with              Context injected
                   message to agent          for next step

             ┌─────────────────────────────────────────────────┐
             │  Pattern 2 (Orchestrator) manages the checks    │
             │  Pattern 3 (Session State) controls frequency   │
             └─────────────────────────────────────────────────┘
```

Start with Pattern 1. When you have 3+ checks, wrap them in an orchestrator (Pattern 2). Add session state (Pattern 3) when "warn once" beats "block every time." Graduate to Pattern 4 when you have reference docs that are only relevant at specific moments.

## Requirements

- macOS or Linux
- [jq](https://jqlang.github.io/jq/) (for JSON parsing in bash hooks)
- Python 3 (for Pattern 4)
- [Claude Code](https://docs.anthropic.com/en/docs/claude-code)

## Official Docs

- [Claude Code Hooks Reference](https://code.claude.com/docs/en/hooks)
- [Claude Code Hooks Guide](https://code.claude.com/docs/en/hooks-guide)

## License

MIT
