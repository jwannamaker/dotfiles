#!/usr/bin/env python3
import datetime
import os
import sys
import time
from pathlib import Path

# --- GRAB COLORS FROM SWAY ENVIRONMENT ---
# .get("ENV_VAR_NAME", "FALLBACK_HEX")
BATTERY_COLOR = os.environ.get("BATTERY_COLOR")
TIME_COLOR = os.environ.get("TIME_COLOR")


def battery_status():
    path = Path("/sys/class/power_supply/BAT1")
    capacity = (path / "capacity").read_text().strip()
    return f" <span foreground='{BATTERY_COLOR}'>[ {capacity}% ]</span> "


def date_status():
    now = datetime.datetime.now()
    date_str = now.strftime("%a %-m/%-d").lower()
    time_str = now.strftime("%-I:%M:%S %p").lower()
    return f" <span foreground='{TIME_COLOR}'>[ {date_str} @ {time_str} ]</span> "


def main():
    try:
        while True:
            status = f"{battery_status()}{date_status()}"
            print(status)
            sys.stdout.flush()
            time.sleep(1)
    except KeyboardInterrupt:
        pass


if __name__ == "__main__":
    main()
