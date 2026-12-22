#!/usr/bin/env python3
"""Print the path of the waifu image whose colour matches the current wallpaper.

The choice is stable: the same wallpaper always gives the same image.
Usage: pick-waifu.py [wallpaper]   (default: ask Noctalia)
"""
import colorsys
import hashlib
import json
import subprocess
import sys
from pathlib import Path

WAIFU_DIR = Path.home() / ".config/fastfetch/waifus"
CACHE_FILE = Path.home() / ".cache/fastfetch-waifu/choice.json"

# Hue (degrees) at the centre of each colour group; "gray" has no hue.
GROUP_HUES = {"red": 15, "green": 95, "blue": 210, "pink": 320}
# Hair colour set by hand: skin and clothes confuse the detection.
# Images not listed here are detected automatically.
KNOWN_GROUPS = {
    "waifu2.png": "red",
    "waifu3.png": "blue",
    "waifu4.png": "green",
    "waifu5.png": "gray",
    "waifu6.png": "pink",
}
SAMPLE_SIZE = (96, 96)
MIN_ALPHA = 128
GRAY_CHROMA = 0.05  # mean chroma below this counts as black and white
SKIN_WEIGHT = 0.15  # skin is on almost every wallpaper, so it barely counts


def hue_distance(a, b):
    diff = abs(a - b) % 360
    return min(diff, 360 - diff)


def is_skin(hue, saturation, value):
    return (hue < 45 or hue > 350) and saturation < 0.55 and value > 0.5


def color_group(path):
    """Classify an image by the colour group holding the most chroma."""
    from PIL import Image  # slow import, only needed on a cache miss

    with Image.open(path) as image:
        raw = image.convert("RGBA").resize(SAMPLE_SIZE).tobytes()
    pixels = [raw[i:i + 4] for i in range(0, len(raw), 4)]
    opaque = [p for p in pixels if p[3] >= MIN_ALPHA]
    weights = dict.fromkeys(GROUP_HUES, 0.0)
    total = 0.0
    for r, g, b, _ in opaque:
        chroma = (max(r, g, b) - min(r, g, b)) / 255
        hue, saturation, value = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)
        hue *= 360
        group = min(GROUP_HUES, key=lambda name: hue_distance(hue, GROUP_HUES[name]))
        skin = SKIN_WEIGHT if is_skin(hue, saturation, value) else 1
        weights[group] += skin * chroma ** 2  # vivid pixels matter more
        total += chroma
    if not opaque or total / len(opaque) < GRAY_CHROMA:
        return "gray"
    return max(weights, key=weights.get)


def current_wallpaper():
    result = subprocess.run(
        ["noctalia", "msg", "wallpaper-get"],
        capture_output=True, text=True, timeout=2, check=True,
    )
    return Path(result.stdout.strip())


def choose(wallpaper, waifus):
    group = color_group(wallpaper)
    matches = [w for w in waifus if (KNOWN_GROUPS.get(w.name) or color_group(w)) == group]
    candidates = matches or waifus
    digest = hashlib.sha256(str(wallpaper).encode()).digest()
    return candidates[int.from_bytes(digest[:4], "big") % len(candidates)], group


def read_cache():
    try:
        return json.loads(CACHE_FILE.read_text())
    except (OSError, ValueError):
        return {}


def main():
    if len(sys.argv) > 1:  # manual check, does not touch the cache
        waifu, group = choose(Path(sys.argv[1]), sorted(WAIFU_DIR.glob("*.png")))
        print(f"{group}\t{waifu}")
        return 0

    cache = read_cache()
    try:
        wallpaper = current_wallpaper()
        waifus = sorted(WAIFU_DIR.glob("*.png"))
        files = [wallpaper, Path(__file__), *waifus]
        key = [[str(f), f.stat().st_mtime_ns] for f in files]
        if cache.get("key") != key:
            cache = {"key": key, "waifu": str(choose(wallpaper, waifus)[0])}
            CACHE_FILE.parent.mkdir(parents=True, exist_ok=True)
            CACHE_FILE.write_text(json.dumps(cache))
    except (OSError, ValueError, ArithmeticError, subprocess.SubprocessError) as error:
        # Noctalia not running or unreadable wallpaper: keep the last choice.
        if not Path(cache.get("waifu", "")).is_file():
            print(f"pick-waifu: {error}", file=sys.stderr)
            return 1
    print(cache["waifu"])
    return 0


if __name__ == "__main__":
    sys.exit(main())
