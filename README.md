# sound-alerts

A Claude Code plugin that plays a sound when Claude completes a task or asks for your feedback.

## What it does

| Event | Sound | When |
|-------|-------|------|
| `Stop` | `Glass.aiff` | Claude finishes responding (task done or asked a question) |
| `Notification: idle_prompt` | `Ping.aiff` | Claude waiting for your input 60+ seconds |
| `Notification: permission_prompt` | `Ping.aiff` | Claude needs your permission for a tool |

## Requirements

- macOS (uses `afplay` and built-in system sounds)
- Claude Code

## Install

```bash
claude plugin install /path/to/sound-alerts
```

Or copy the folder and register manually in `~/.claude/plugins/installed_plugins.json`.

Restart Claude Code after installation.

## Structure

```
sound-alerts/
├── .claude-plugin/
│   └── plugin.json    # plugin metadata
└── hooks/
    └── hooks.json     # hook configuration
```
