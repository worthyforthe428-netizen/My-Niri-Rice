# cachy-splash

A pixel-art CachyOS logo shown fullscreen for ~2 seconds when niri starts,
then it fades out. Press any key or click to close it early.

## Files

| File | What it is |
|------|------------|
| `splash.py` | Small GTK4 window that shows the logo and closes itself |
| `logo.png` | 32×32 pixel-art logo, scaled 12× |
| `make-logo.sh` | Rebuilds `logo.png` from `/usr/share/icons/cachyos.svg` (needs ImageMagick) |
| `niri-snippet.kdl` | The lines to add to your niri `config.kdl` |

## Install

Needs `python-gobject` and `gtk4`.

```sh
mkdir -p ~/.local/share/cachy-splash
cp splash.py logo.png ~/.local/share/cachy-splash/
```

Then add the contents of `niri-snippet.kdl` to `~/.config/niri/config.kdl`
and check it with `niri validate`. (The repo's `install.sh` does the copy step for you.)

## Tweak

In `splash.py`: `SHOW_MS` sets how long it stays, the `CSS` block sets the
background and text colours, and you can delete the two `label` lines to drop the text.
