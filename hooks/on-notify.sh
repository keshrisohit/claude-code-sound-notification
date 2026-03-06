#!/bin/bash
# Fired when Claude needs attention (idle_prompt / permission_prompt)
# Plays Ping.aiff + flashes the terminal yellow/amber

afplay /System/Library/Sounds/Ping.aiff &

# Find Claude's controlling TTY
CLAUDE_PID=$(pgrep -f "node.*claude" 2>/dev/null | head -1)
[[ -z "$CLAUDE_PID" ]] && CLAUDE_PID=$(pgrep -x "claude" 2>/dev/null | head -1)

if [[ -n "$CLAUDE_PID" ]]; then
  TTY=$(ps -o tty= -p "$CLAUDE_PID" 2>/dev/null | tr -d ' ')
  DEV="/dev/$TTY"

  if [[ -n "$TTY" && "$TTY" != "??" && -c "$DEV" && -w "$DEV" ]]; then
    # iTerm2: amber/orange tab color
    printf '\e]6;1;bg;red;brightness;200\a'   > "$DEV" 2>/dev/null
    printf '\e]6;1;bg;green;brightness;140\a' >> "$DEV" 2>/dev/null
    printf '\e]6;1;bg;blue;brightness;0\a'    >> "$DEV" 2>/dev/null
    sleep 2
    printf '\e]6;1;bg;*;default\a'            > "$DEV" 2>/dev/null

    # Generic reverse-video flash
    printf '\e[?5h' > "$DEV" 2>/dev/null
    sleep 0.15
    printf '\e[?5l' > "$DEV" 2>/dev/null
  fi
fi

wait
