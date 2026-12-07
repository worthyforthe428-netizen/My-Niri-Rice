#!/bin/sh
# Short CPU name, e.g. "Intel Core i5-12450HX (12) @ 4.40 GHz"
fastfetch -c ~/.config/fastfetch/cpu-raw.jsonc 2>/dev/null | sed -E 's/^ *//' | {
  IFS='|' read -r name cores freq
  name=$(printf '%s' "$name" | sed -E 's/\((R|TM)\)//g; s/[0-9]+(st|nd|rd|th) Gen //; s/ (CPU|Processor)//g; s/ [0-9]+-Core//; s/ @.*//; s/ +/ /g; s/^ //; s/ $//')
  printf '%s (%s) @ %s\n' "$name" "$cores" "$freq"
}
