#!/usr/bin/env bash

set -e
SOCK="$XDG_RUNTIME_DIR/nvim-ide.sock"

if [ -S "$SOCK" ] && ! pgrep -f "nvim --listen $SOCK" >/dev/null; then
    rm -f "$SOCK"
fi

swaymsg '[app_id="nnn-ide"] kill' 2>/dev/null || true
swaymsg '[app_id="nvim-ide"] kill' 2>/dev/null || true

swaymsg 'splith' || true
kitty --app-id nnn-ide -e nnn &
sleep 0.4

kitty --app-id nvim-ide --session ~/.config/kitty/ide.session &
sleep 0.6

swaymsg '[app_id="nnn-ide"] focus, move left, resize set width 22 ppt' || true
swaymsg '[app_id="nvim-ide"] focus' || true
