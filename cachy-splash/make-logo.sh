#!/usr/bin/env bash
# Regenerate logo.png (32x32 pixel art, scaled 12x) from the CachyOS system icon.
set -euo pipefail
SRC="${1:-/usr/share/icons/cachyos.svg}"
OUT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/logo.png"
magick -background none -density 300 "$SRC" -resize 32x32 \
    -channel A -threshold 50% +channel +dither -colors 6 -depth 8 \
    -filter point -resize 1200% "$OUT"
echo "wrote $OUT"
