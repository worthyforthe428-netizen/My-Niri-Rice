#!/usr/bin/env bash
# Install wallpicker into ~/.local and report missing dependencies.
set -euo pipefail

readonly SRC="$(cd "$(dirname "$0")" && pwd)"

install -Dm755 "$SRC/bin/wallpicker"           "$HOME/.local/bin/wallpicker"
install -Dm644 "$SRC/share/wallpicker.desktop" "$HOME/.local/share/applications/wallpicker.desktop"
echo "Installed to ~/.local/bin/wallpicker"

echo "Checking dependencies"
for dep in swaybg mpvpaper ffmpeg ffprobe ffmpegthumbnailer niri; do
  command -v "$dep" >/dev/null || echo "  missing: $dep"
done
python3 -c 'import gi; gi.require_version("Gtk", "4.0"); gi.require_version("Adw", "1")' 2>/dev/null \
  || echo "  missing: python-gobject with gtk4 and libadwaita"
command -v noctalia >/dev/null || echo "  optional: noctalia (otherwise swaybg sets static images)"

echo "Done. Add the key binding from examples/niri.kdl"
