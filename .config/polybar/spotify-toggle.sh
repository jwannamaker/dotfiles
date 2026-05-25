#!/usr/bin/env bash

if pgrep -x spotify >/dev/null; then
	playerctl -p spotify play-pause
else
	spotify &
fi
