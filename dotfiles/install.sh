#!/usr/bin/env bash
# Niri dotfiles installer for Arch-based distros (made on CachyOS).
# Installs the packages niri and its scripts need, then copies home/ into $HOME.
# Files that would be overwritten are moved to a backup folder first.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.dotfiles-backup-$(date +%Y%m%d-%H%M%S)"
MODEL_DIR="$HOME/.local/share/voice-type/models"
WHISPER_URL="https://huggingface.co/ggerganov/whisper.cpp/resolve/main"
VAD_URL="https://huggingface.co/ggml-org/whisper-vad/resolve/main"

PACKAGES=(
    # Compositor + Wayland basics
    niri xwayland-satellite xdg-desktop-portal-gnome xdg-desktop-portal-gtk
    gnome-keyring wl-clipboard libnotify rsync
    # Bar, launcher, lock screen, wallpaper, lyrics player
    noctalia cliphist fuzzel swaylock swaybg mpvpaper ffmpeg quickshell
    # Login splash and wallpaper picker (GTK)
    python python-gobject gtk4 libadwaita
    # Terminals + shell tools
    kitty foot fish fastfetch eza zoxide direnv lazygit git
    # Audio, media keys, brightness
    pipewire pipewire-audio pipewire-pulse wireplumber playerctl brightnessctl
    # Screenshots, recording, voice typing
    grim slurp jq satty gpu-screen-recorder whisper-cpp wtype python-numpy
    # Fonts
    ttf-jetbrains-mono-nerd ttf-nerd-fonts-symbols noto-fonts noto-fonts-emoji
)
AUR_PACKAGES=(pixora-icons-git)

DRY_RUN=no
SKIP_PACKAGES=no
VOICE_MODELS=no
STAGING=""

info() { printf '\e[1;34m::\e[0m %s\n' "$*"; }
warn() { printf '\e[1;33m!!\e[0m %s\n' "$*"; }
die()  { printf '\e[1;31mxx\e[0m %s\n' "$*" >&2; exit 1; }

usage() {
    cat <<'USAGE'
Usage: ./install.sh [options]
  --dry-run        show which files would change, change nothing
  --no-packages    only copy the config files
  --voice-models   also download the voice typing models (about 730 MB)
  -h, --help       show this help
USAGE
}

ask() {
    local reply
    read -rp "$1 [y/N] " reply
    [[ $reply =~ ^[Yy]$ ]]
}

parse_args() {
    while (($#)); do
        case "$1" in
            --dry-run) DRY_RUN=yes ;;
            --no-packages) SKIP_PACKAGES=yes ;;
            --voice-models) VOICE_MODELS=yes ;;
            -h|--help) usage; exit 0 ;;
            *) usage >&2; die "Unknown option: $1" ;;
        esac
        shift
    done
}

check_system() {
    [[ $EUID -ne 0 ]] || die "Run this as your normal user; it uses sudo when needed."
    [[ -d "$REPO_DIR/home" ]] || die "Missing home/ next to install.sh."
    [[ $SKIP_PACKAGES = yes || $DRY_RUN = yes ]] || command -v pacman >/dev/null \
        || die "pacman not found: use --no-packages on other distros."
}

install_packages() {
    local package helper available=() missing=()
    info "Updating the system and installing packages..."
    sudo pacman -Syu
    for package in "${PACKAGES[@]}"; do
        if pacman -Si "$package" >/dev/null 2>&1; then available+=("$package"); else missing+=("$package"); fi
    done
    sudo pacman -S --needed "${available[@]}"

    # Some of these are in the CachyOS repos but only in the AUR on plain Arch.
    missing+=("${AUR_PACKAGES[@]}")
    helper="$(command -v paru || command -v yay || true)"
    if [[ -z $helper ]]; then
        warn "No AUR helper (paru/yay). Install these yourself: ${missing[*]}"
        return
    fi
    "$helper" -S --needed "${missing[@]}" || warn "Some AUR packages failed: ${missing[*]}"
}

# Copy home/ to a temporary folder and point absolute paths at this user's home.
prepare_files() {
    local source_home file
    STAGING="$(mktemp -d)"
    trap 'rm -rf "$STAGING"' EXIT
    cp -a "$REPO_DIR/home/." "$STAGING/"
    source_home="$(<"$REPO_DIR/source-home.txt")"
    [[ $source_home != "$HOME" ]] || return 0
    while IFS= read -r -d '' file; do
        SRC="$source_home" DST="$HOME" perl -pi -e 's/\Q$ENV{SRC}\E(?![\w.-])/$ENV{DST}/g' "$file"
    done < <(grep -rlIZF -- "$source_home" "$STAGING" || true)
}

copy_files() {
    # No -p: existing folders such as $HOME keep their own permissions.
    local options=(-rlt --keep-dirlinks --executability --checksum --omit-dir-times --itemize-changes)
    if [[ $DRY_RUN = yes ]]; then
        info "Files that would change:"
        rsync "${options[@]}" --dry-run "$STAGING/" "$HOME/"
        return
    fi
    info "Copying config files..."
    rsync "${options[@]}" --backup --backup-dir="$BACKUP_DIR" "$STAGING/" "$HOME/"
    mkdir -p "$HOME/Pictures/Screenshots" "$HOME/Videos/Recordings"
    fc-cache -f "$HOME/.local/share/fonts" || warn "Could not refresh the font cache."
}

download() {
    [[ ! -s $2 ]] || return 0
    info "Downloading $(basename "$2")"
    curl -fL --retry 3 --progress-bar -o "$2.part" "$1"
    mv "$2.part" "$2"
}

install_voice_models() {
    mkdir -p "$MODEL_DIR"
    download "$WHISPER_URL/ggml-small-q5_1.bin" "$MODEL_DIR/ggml-small-q5_1.bin"
    download "$WHISPER_URL/ggml-large-v3-turbo-q5_0.bin" "$MODEL_DIR/ggml-large-v3-turbo-q5_0.bin"
    download "$VAD_URL/ggml-silero-v5.1.2.bin" "$MODEL_DIR/ggml-silero-v5.1.2.bin"
}

set_default_shell() {
    local fish_path
    fish_path="$(command -v fish)" || return 0
    [[ $(getent passwd "$USER" | cut -d: -f7) != */fish ]] || return 0
    ask "Make fish your default shell?" || return 0
    chsh -s "$fish_path" || warn "Could not change the shell; run: chsh -s $fish_path"
}

finish() {
    if command -v niri >/dev/null; then
        niri validate -c "$HOME/.config/niri/config.kdl" || warn "niri reported a config problem, see above."
    fi
    info "Done. Log out and pick Niri on the login screen."
    [[ ! -d $BACKUP_DIR ]] || info "Replaced files were saved in $BACKUP_DIR"
    echo "On a different computer, check the 'output' and 'render-drm-device' lines in ~/.config/niri/config.kdl."
    echo "Optional: gaming mode needs 'sudo ~/.local/share/gaming-mode/install.sh', the VPN key needs proton-vpn-cli."
}

main() {
    parse_args "$@"
    check_system
    if [[ $DRY_RUN = no ]]; then
        ask "Install the niri dotfiles into $HOME?" || exit 0
        [[ $SKIP_PACKAGES = yes ]] || install_packages
    fi
    command -v rsync >/dev/null || die "rsync is required."
    prepare_files
    copy_files
    [[ $DRY_RUN = no ]] || exit 0
    [[ $VOICE_MODELS = no ]] || install_voice_models
    [[ $SKIP_PACKAGES = yes ]] || set_default_shell
    finish
}

main "$@"
