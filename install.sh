#!/bin/bash
# Sound Alerts for Claude Code — install script
# Adds hooks to ~/.claude/settings.json so Claude plays sounds on task completion

set -e

SETTINGS="$HOME/.claude/settings.json"
PLUGIN_DIR="$HOME/.claude/plugins/cache/local/sound-alerts/1.0.0"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

# ── 1. Verify macOS (afplay required) ────────────────────────────────────────
if ! command -v afplay &>/dev/null; then
  echo "❌  afplay not found — this plugin requires macOS."
  exit 1
fi

# ── 2. Verify sound files exist ───────────────────────────────────────────────
for f in Glass Ping; do
  if [[ ! -f "/System/Library/Sounds/$f.aiff" ]]; then
    echo "❌  /System/Library/Sounds/$f.aiff not found."
    exit 1
  fi
done

# ── 3. Copy plugin files to Claude cache ─────────────────────────────────────
mkdir -p "$PLUGIN_DIR/.claude-plugin" "$PLUGIN_DIR/hooks"
cp "$SCRIPT_DIR/.claude-plugin/plugin.json" "$PLUGIN_DIR/.claude-plugin/plugin.json"
cp "$SCRIPT_DIR/hooks/hooks.json"            "$PLUGIN_DIR/hooks/hooks.json"
cp "$SCRIPT_DIR/hooks/on-stop.sh"            "$PLUGIN_DIR/hooks/on-stop.sh"
cp "$SCRIPT_DIR/hooks/on-notify.sh"          "$PLUGIN_DIR/hooks/on-notify.sh"
chmod +x "$PLUGIN_DIR/hooks/on-stop.sh" "$PLUGIN_DIR/hooks/on-notify.sh"

# ── 4. Ensure ~/.claude/settings.json exists ─────────────────────────────────
if [[ ! -f "$SETTINGS" ]]; then
  echo "{}" > "$SETTINGS"
fi

# ── 5. Inject hooks using Python (built-in, no deps) ─────────────────────────
python3 - "$SETTINGS" <<'PYEOF'
import json, os, sys

path = sys.argv[1]
with open(path) as f:
    cfg = json.load(f)

plugin_dir = os.path.expanduser("~/.claude/plugins/cache/local/sound-alerts/1.0.0/hooks")
stop_cmd   = f'bash "{plugin_dir}/on-stop.sh"'
notify_cmd = f'bash "{plugin_dir}/on-notify.sh"'

new_hooks = {
    "Stop": [
        {
            "hooks": [
                {"type": "command", "command": stop_cmd, "async": True}
            ]
        }
    ],
    "Notification": [
        {
            "matcher": "idle_prompt",
            "hooks": [
                {"type": "command", "command": notify_cmd, "async": True}
            ]
        },
        {
            "matcher": "permission_prompt",
            "hooks": [
                {"type": "command", "command": notify_cmd, "async": True}
            ]
        }
    ]
}

existing = cfg.get("hooks", {})

# Merge: add only entries not already present (idempotent)
for event, entries in new_hooks.items():
    if event not in existing:
        existing[event] = entries
    else:
        cmds = {str(h) for blk in existing[event] for h in blk.get("hooks", [])}
        for blk in entries:
            for h in blk.get("hooks", []):
                if str(h) not in cmds:
                    existing[event].append(blk)
                    break

cfg["hooks"] = existing

# Register plugin as enabled
cfg.setdefault("enabledPlugins", {})["sound-alerts@local"] = True

with open(path, "w") as f:
    json.dump(cfg, f, indent=2)
    f.write("\n")

print("✅  settings.json updated")
PYEOF

# ── 6. Register in installed_plugins.json ─────────────────────────────────────
INSTALLED="$HOME/.claude/plugins/installed_plugins.json"
python3 - "$INSTALLED" "$PLUGIN_DIR" <<'PYEOF'
import json, sys
from datetime import datetime

path, install_path = sys.argv[1], sys.argv[2]
try:
    with open(path) as f:
        db = json.load(f)
except (FileNotFoundError, json.JSONDecodeError):
    db = {"version": 2, "plugins": {}}

key = "sound-alerts@local"
entry = {
    "scope": "user",
    "installPath": install_path,
    "version": "1.0.0",
    "installedAt": datetime.utcnow().isoformat() + "Z",
    "lastUpdated": datetime.utcnow().isoformat() + "Z"
}
db.setdefault("plugins", {})[key] = [entry]

with open(path, "w") as f:
    json.dump(db, f, indent=2)
    f.write("\n")

print("✅  installed_plugins.json updated")
PYEOF

echo ""
echo "🔊  Sound + Colour Alerts installed! Restart Claude Code to activate."
echo "    Stop event        →  Glass.aiff  + terminal flashes green"
echo "    Notification      →  Ping.aiff   + terminal flashes amber"
