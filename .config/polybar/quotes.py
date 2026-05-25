#!/usr/bin/env python3 

import json
import random
import os
import sys

quotes_file = os.path.expanduser("~/.config/polybar/inspiring-quotes.json")

def main():
    # try:
    with open(quotes_file, "r") as f:
       quotes = json.load(f)
            
    if not quotes:
        print("Did not find %", f)
        return

    print(random.choice(quotes))

    # except Exception as e:
        # print("Quote error: %", e)


if __name__ == "__main__":
    main()
