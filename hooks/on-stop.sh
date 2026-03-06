#!/bin/bash
# Fired when Claude finishes a task (Stop event)
# Plays Glass.aiff + flashes the terminal green

afplay /System/Library/Sounds/Glass.aiff &

# Find Claude's controlling TTY
CLAUDE_PID=$(pgrep -f "node.*claude" 2>/dev/null | head -1)
[[ -z "$CLAUDE_PID" ]] && CLAUDE_PID=$(pgrep -x "claude" 2>/dev/null | head -1)

if [[ -n "$CLAUDE_PID" ]]; then
  TTY=$(ps -o tty= -p "$CLAUDE_PID" 2>/dev/null | tr -d ' ')
  DEV="/dev/$TTY"

  if [[ -n "$TTY" && "$TTY" != "??" && -c "$DEV" && -w "$DEV" ]]; then
    # iTerm2: set tab/title bar color to green, then reset after 1.5 s
    printf '\e]6;1;bg;red;brightness;30\a'   > "$DEV" 2>/dev/null
    printf '\e]6;1;bg;green;brightness;120\a' >> "$DEV" 2>/dev/null
    printf '\e]6;1;bg;blue;brightness;30\a'  >> "$DEV" 2>/dev/null
    sleep 1.5
    printf '\e]6;1;bg;*;default\a'           > "$DEV" 2>/dev/null

    # Terminal.app / generic: reverse-video flash (works in most terminals)
    printf '\e[?5h' > "$DEV" 2>/dev/null
    sleep 0.15
    printf '\e[?5l' > "$DEV" 2>/dev/null
  fi
fi

wait
