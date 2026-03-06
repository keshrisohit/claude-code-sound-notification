# sound-alerts

A Claude Code plugin that plays macOS system sounds so you know when Claude finishes or needs your attention — without watching the screen.

| Event | Sound | When |
|-------|-------|------|
| Task complete | `Glass.aiff` | Claude stops responding |
| Needs attention | `Ping.aiff` | Claude is waiting for input or permission |

## Requirements

- macOS (uses `afplay` + built-in system sounds)
- Claude Code

## Install

```bash
git clone https://github.com/keshrisohit/claude-code-sound-notification  # or copy the folder
cd sound-alerts
./install.sh
```

Then **restart Claude Code**. That's it.

The script is idempotent — safe to run again after updates.

## How it works

Claude Code supports [hooks](https://docs.anthropic.com/en/docs/claude-code/hooks) — shell commands triggered on specific events. This plugin registers two:

```
Stop         → afplay /System/Library/Sounds/Glass.aiff
Notification → afplay /System/Library/Sounds/Ping.aiff
```

> **Why `install.sh` instead of just `claude plugin install`?**
>
> Claude Code's local plugin loader registers the plugin but does **not** automatically apply hooks from the plugin's `hooks/hooks.json`. The hooks must be present in `~/.claude/settings.json` directly. The install script handles this merge automatically.

## Uninstall

Remove the `hooks` block from `~/.claude/settings.json` and delete `"sound-alerts@local"` from `enabledPlugins`. Or run:

```bash
python3 -c "
import json, pathlib
p = pathlib.Path.home() / '.claude/settings.json'
cfg = json.loads(p.read_text())
cfg.pop('hooks', None)
cfg.get('enabledPlugins', {}).pop('sound-alerts@local', None)
p.write_text(json.dumps(cfg, indent=2) + '\n')
print('Uninstalled')
"
```

## Customise sounds

Edit `~/.claude/settings.json` and swap the sound filenames. Available macOS sounds:

```
Basso  Blow  Bottle  Frog  Funk  Glass  Hero  Morse  Ping  Pop  Purr  Sosumi  Submarine  Tink
```

All live in `/System/Library/Sounds/`.

## Structure

```
sound-alerts/
├── .claude-plugin/
│   └── plugin.json     # plugin metadata
├── hooks/
│   └── hooks.json      # hook definitions (reference — applied by install.sh)
├── install.sh          # one-command setup
└── README.md
```
