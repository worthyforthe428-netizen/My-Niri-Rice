#!/usr/bin/env bash
# My-Niri-Rice installer for Arch Linux (and Arch-based distros like CachyOS, EndeavourOS).
# Installs niri + everything the configs use, then copies the dotfiles into ~/.config.
# Existing configs are moved to a backup folder first, never deleted.
#
# Usage:  git clone https://github.com/<you>/My-Niri-Rice && cd My-Niri-Rice && ./install.sh

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
BACKUP_DIR="$HOME/.config-backup-$(date +%Y%m%d-%H%M%S)"
FONT_DIR="$HOME/.local/share/fonts/DepartureMono"
FONT_URL="https://github.com/ryanoasis/nerd-fonts/releases/latest/download/DepartureMono.zip"
SPLASH_DIR="$HOME/.local/share/cachy-splash"
FISHER_URL="https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish"

# Folders in this repo that get copied to ~/.config/<name>
CONFIG_FOLDERS=(niri fish kitty fastfetch)

PACKAGES=(
    # Compositor + Wayland basics
    niri xwayland-satellite xdg-desktop-portal-gnome xdg-desktop-portal-gtk
    gnome-keyring wl-clipboard
    # Shell / bar / launcher / lock / wallpaper
    noctalia cliphist swaybg fuzzel swaylock
    # Terminal + shell tools
    kitty fish fastfetch eza zoxide direnv lazygit git
    # Audio, media keys, brightness
    pipewire pipewire-pulse wireplumber playerctl brightnessctl
    # Fonts + tools for the font download
    ttf-nerd-fonts-symbols noto-fonts noto-fonts-emoji curl unzip
    # Pixel CachyOS login splash (cachy-splash/)
    python-gobject gtk4
)

info()  { printf '\e[1;34m::\e[0m %s\n' "$*"; }
warn()  { printf '\e[1;33m!!\e[0m %s\n' "$*"; }
die()   { printf '\e[1;31mxx\e[0m %s\n' "$*" >&2; exit 1; }

ask() { # ask "question" -> returns 0 on yes
    local reply
    read -rp "$1 [y/N] " reply
    [[ $reply =~ ^[Yy]$ ]]
}

check_system() {
    [[ $EUID -ne 0 ]] || die "Run this as your normal user, not root (it uses sudo when needed)."
    command -v pacman >/dev/null || die "pacman not found: this script is for Arch-based distros."
    for folder in "${CONFIG_FOLDERS[@]}"; do
        [[ -d "$REPO_DIR/$folder" ]] || die "Missing '$folder' folder next to install.sh."
    done
    [[ -d "$REPO_DIR/cachy-splash" ]] || die "Missing 'cachy-splash' folder next to install.sh."
}

install_packages() {
    info "Installing packages with pacman..."
    sudo pacman -Syu --needed "${PACKAGES[@]}"
}

install_font() {
    if fc-list | grep -qi "DepartureMono Nerd Font"; then
        info "DepartureMono Nerd Font already installed."
        return
    fi
    info "Installing DepartureMono Nerd Font (used by kitty)..."
    local tmp
    tmp="$(mktemp -d)"
    curl -fL --retry 3 -o "$tmp/DepartureMono.zip" "$FONT_URL"
    mkdir -p "$FONT_DIR"
    unzip -oq "$tmp/DepartureMono.zip" '*.otf' -d "$FONT_DIR"
    rm -rf "$tmp"
    fc-cache -f "$FONT_DIR" >/dev/null
}

copy_configs() {
    info "Copying dotfiles into $CONFIG_DIR..."
    mkdir -p "$CONFIG_DIR"
    for folder in "${CONFIG_FOLDERS[@]}"; do
        local dest="$CONFIG_DIR/$folder"
        if [[ -e "$dest" ]]; then
            mkdir -p "$BACKUP_DIR"
            mv "$dest" "$BACKUP_DIR/"
            warn "Old $folder config moved to $BACKUP_DIR/$folder"
        fi
        cp -a "$REPO_DIR/$folder" "$dest"
        # Don't carry editor/backup leftovers over
        find "$dest" -name '*.bak*' -type f -delete
    done
    mkdir -p "$HOME/Pictures/Screenshots"
}

install_splash() {
    info "Installing pixel CachyOS login splash into $SPLASH_DIR..."
    mkdir -p "$SPLASH_DIR"
    cp "$REPO_DIR/cachy-splash/splash.py" "$REPO_DIR/cachy-splash/logo.png" "$SPLASH_DIR/"
}

install_fish_plugins() {
    info "Installing fisher and fish plugins (tide)..."
    fish -c "curl -fsSL $FISHER_URL | source
             and fisher install jorgebucaran/fisher
             and fisher update" \
        || warn "Fisher setup failed: run 'fisher update' in fish later."
}

set_default_shell() {
    local fish_path
    fish_path="$(command -v fish)"
    [[ "$SHELL" == "$fish_path" ]] && return
    if ask "Make fish your default shell?"; then
        chsh -s "$fish_path"
    fi
}

main() {
    check_system
    info "This will install niri + dependencies and copy: ${CONFIG_FOLDERS[*]}"
    ask "Continue?" || exit 0

    install_packages
    install_font
    copy_configs
    install_splash
    install_fish_plugins
    set_default_shell

    info "Done!"
    cat <<EOF

Next steps:
  * Log out and pick "Niri" in your display manager,
    or run 'niri-session' from a TTY.
  * Run 'tide configure' in fish to set up the prompt style.
  * Set a wallpaper in Noctalia settings (Mod+Shift+Comma).
EOF
    [[ -d "$BACKUP_DIR" ]] && echo "  * Your old configs are in $BACKUP_DIR"
    return 0
}

main "$@"
