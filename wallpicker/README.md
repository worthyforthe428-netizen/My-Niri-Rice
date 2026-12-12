# wallpicker

A GTK4 / libadwaita wallpaper picker for [niri](https://github.com/YaLTeR/niri) that handles
both static images and **live wallpapers** (videos and GIFs).

- Thumbnail grid of every image and video in `~/Pictures`, `~/Videos`, `~/Downloads`,
  `~/Desktop`, plus any folders you add from the GUI. It rescans when files change
- Filter by All / Static / Live, plus fit modes: fill, fit, center, stretch, tile
- Static images go through noctalia when
  it is running, otherwise through `swaybg`
- Live wallpapers play with `mpvpaper` (muted by default), decoded with VA-API on the GPU
  that drives the screen
- Videos are re-encoded once to your screen size at 30 fps, so a 4K60 file doesn't keep
  the GPU busy
- Remembers the last wallpaper and restores it at login

## Requirements

| Needed for | Package (Arch) |
|---|---|
| GUI | `python`, `python-gobject`, `gtk4`, `libadwaita` |
| static wallpapers | `swaybg` (or `noctalia-shell`) |
| live wallpapers | `mpvpaper` (AUR), `ffmpeg` |
| thumbnails | `ffmpegthumbnailer` |
| screen size detection | `niri` (`niri msg outputs`) |

## Install

```sh
git clone https://github.com/<you>/wallpicker.git
cd wallpicker
./install.sh
```

Then add the lines from [`examples/niri.kdl`](examples/niri.kdl) to your niri config.

## Usage

```sh
wallpicker                  # open the picker
wallpicker FILE             # set FILE as the wallpaper
wallpicker --restore        # re-apply the last wallpaper (run at login)
wallpicker --optimize-all   # prepare screen-sized copies of every live wallpaper
```

Settings live in `~/.config/wallpicker/state.json`. Thumbnails and optimized videos are
cached in `~/.cache/wallpicker/`.

## Notes

- Hardware decoding uses `/dev/dri/renderD128` and `hwdec=vaapi`. These are set at the top
  of `bin/wallpicker` (`INTEL_RENDER_NODE`, `MPV_HWDEC`). Change them if your screen runs
  on a different GPU.
- While a video is playing, noctalia's own wallpaper layer is switched off. Otherwise it
  would cover mpvpaper.

## License

MIT
