#!/usr/bin/env python3
import datetime
import json
import os
import sys
import time
from pathlib import Path

# --- GRAB COLORS FROM SWAY ENVIRONMENT ---
BATTERY_COLOR = os.environ.get("BATTERY_COLOR")
TIME_COLOR = os.environ.get("TIME_COLOR")


def battery_status():
    path = Path("/sys/class/power_supply/BAT1")
    if not path.exists():
        return None

    try:
        capacity = (path / "capacity").read_text().strip()
        return {
            "name": "battery",
            "full_text": f"[ {capacity}% ]",
            "color": BATTERY_COLOR,
        }
    except Exception:
        return {"name": "battery", "full_text": "[ bat error ]", "color": "#E82424"}


def date_status():
    now = datetime.datetime.now()
    date_str = now.strftime("%a %-m/%-d").lower()
    time_str = now.strftime("%-I:%M:%S %p").lower()
    return {
        "name": "time",
        "full_text": f"[ {date_str} @ {time_str} ]",
        "color": TIME_COLOR,
    }


def main():
    try:
        # The JSON protocol requires a one-time header to initialize the array stream
        print(json.dumps({"version": 1}) + "\n[")
        sys.stdout.flush()

        while True:
            blocks = []

            # Add battery block if it exists
            bat_block = battery_status()
            if bat_block:
                blocks.append(bat_block)

            # Add date/time block
            blocks.append(date_status())

            # Print the blocks as a continuous JSON array line followed by a comma
            print(json.dumps(blocks) + ",")
            sys.stdout.flush()

            time.sleep(1)
    except KeyboardInterrupt:
        pass


if __name__ == "__main__":
    main()
