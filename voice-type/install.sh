#!/usr/bin/env bash
# Install voice-type into ~/.local and download the whisper models.
#   ./install.sh            install script, overlay and all models
#   ./install.sh --no-turbo skip the 550 MB large-v3-turbo model (CPU-only machines)
set -euo pipefail

readonly SRC="$(cd "$(dirname "$0")" && pwd)"
readonly BIN_DIR="$HOME/.local/bin"
readonly SHARE_DIR="$HOME/.local/share/voice-type"
readonly MODEL_DIR="$SHARE_DIR/models"
readonly WHISPER_URL="https://huggingface.co/ggerganov/whisper.cpp/resolve/main"
readonly VAD_URL="https://huggingface.co/ggml-org/whisper-vad/resolve/main"

download() { # download <url> <dest>  — skips files that already exist
  if [[ -s "$2" ]]; then echo "  have $(basename "$2")"; return; fi
  echo "  fetching $(basename "$2")"
  curl -fL --progress-bar -o "$2.part" "$1" && mv "$2.part" "$2"
}

echo "Installing files"
install -Dm755 "$SRC/bin/voice-type"         "$BIN_DIR/voice-type"
install -Dm755 "$SRC/share/meter.py"         "$SHARE_DIR/meter.py"
install -Dm644 "$SRC/share/overlay/shell.qml" "$SHARE_DIR/overlay/shell.qml"

echo "Downloading models into $MODEL_DIR"
mkdir -p "$MODEL_DIR"
download "$WHISPER_URL/ggml-small-q5_1.bin"  "$MODEL_DIR/ggml-small-q5_1.bin"
download "$VAD_URL/ggml-silero-v5.1.2.bin"   "$MODEL_DIR/ggml-silero-v5.1.2.bin"
if [[ "${1:-}" != --no-turbo ]]; then
  download "$WHISPER_URL/ggml-large-v3-turbo-q5_0.bin" "$MODEL_DIR/ggml-large-v3-turbo-q5_0.bin"
fi

echo "Checking dependencies"
for dep in pw-record whisper-cli wtype notify-send; do
  command -v "$dep" >/dev/null || echo "  missing: $dep"
done
command -v qs >/dev/null || echo "  optional: qs (quickshell) for the live mic-level overlay"
python3 -c 'import numpy' 2>/dev/null || echo "  optional: python-numpy for the overlay"

echo "Done. Bind $BIN_DIR/voice-type to a key — see examples/niri.kdl"
