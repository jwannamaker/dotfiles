#!/usr/bin/env bash

ICON="%{T2} %{T-}"

if pgrep -x spotify >/dev/null; then
    status=$(playerctl -p spotify status 2>/dev/null)

    if [ "$status" = "Playing" ] || [ "$status" = "Paused" ]; then
        title=$(playerctl -p spotify metadata title 2>/dev/null)
        artist=$(playerctl -p spotify metadata artist 2>/dev/null)
	echo "$ICON  $title ($artist)"
    else
        echo "$ICON"
    fi
else
    echo "$ICON"
fi
