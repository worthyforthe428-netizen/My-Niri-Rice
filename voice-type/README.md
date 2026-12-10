# voice-type

Push-to-toggle voice dictation for Wayland (built for [niri](https://github.com/YaLTeR/niri)).
Press a shortcut, speak, press it again — the speech is transcribed locally with
[whisper.cpp](https://github.com/ggerganov/whisper.cpp) and typed into the focused window.
Nothing leaves your machine.

- Runs `large-v3-turbo` on the GPU (Vulkan/CUDA, ~1 s), falls back to `small` on the CPU
- Silero VAD skips silence: faster and fewer hallucinations
- Optional click-through overlay with a live microphone level meter (Quickshell)
- Desktop notifications for each stage

## Requirements

| Needed for | Package (Arch) |
|---|---|
| recording | `pipewire` (`pw-record`) |
| transcription | `whisper.cpp` (`whisper-cli`; a Vulkan or CUDA build for GPU) |
| typing | `wtype` |
| notifications | `libnotify` (`notify-send`) |
| overlay (optional) | `quickshell` (`qs`), `python-numpy` |

## Install

```sh
git clone https://github.com/<you>/voice-type.git
cd voice-type
./install.sh            # add --no-turbo on a machine without a GPU
```

This copies the script to `~/.local/bin`, the overlay to `~/.local/share/voice-type`,
and downloads the models (~770 MB with turbo, ~190 MB without).

Then bind it to a key. For niri, see [`examples/niri.kdl`](examples/niri.kdl):
`Mod+Z` starts/stops, `Mod+Shift+Z` cancels.

## Usage

```sh
voice-type          # 1st call: start recording; 2nd call: stop, transcribe, type
voice-type cancel   # stop and discard the recording
```

## Configuration

Environment variables:

| Variable | Default | Meaning |
|---|---|---|
| `VOICE_TYPE_MODEL` | turbo on GPU, small on CPU | path to a ggml whisper model |
| `VOICE_TYPE_LANG` | `ru` | language code (`en`, `uk`, …) or `auto` |
| `VOICE_TYPE_BEAM` | `5` on GPU, `1` on CPU | beam size; 1 is fastest |
| `VOICE_TYPE_GPU` | `1` | Vulkan device index — **check yours**, `0` is often the integrated GPU |

List your Vulkan devices with `vulkaninfo --summary`.

## Layout

```
bin/voice-type          main script
share/meter.py          mic level reader for the overlay
share/overlay/shell.qml Quickshell overlay
install.sh              installer + model downloader
examples/niri.kdl       key bindings
```

## License

MIT
