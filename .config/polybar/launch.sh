#!/usr/bin/env bash

# Terminate existing running bar instances
polybar-msg cmd quit

# Launch bar
echo "---" | tee -a /tmp/polybar-minimal.log
polybar minimal | tee -a /tmp/polybar-minimal.log & disown

