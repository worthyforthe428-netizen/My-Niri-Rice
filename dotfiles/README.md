# Niri dotfiles

niri, Noctalia, kitty, foot, fuzzel, fish, fastfetch, fonts, the lyrics player
(Quickshell `sidetune`) and the scripts bound to keys in niri.

    ./install.sh --dry-run        # see what would change
    ./install.sh                  # packages + configs
    ./install.sh --no-packages    # configs only
    ./install.sh --voice-models   # also download voice typing models (~730 MB)

Replaced files are saved in `~/.dotfiles-backup-<date>`.

After changing your live setup, run `./update.sh` to copy it back here.

| Path | What it is |
|---|---|
| `home/` | the files, laid out exactly as in `$HOME` |
| `files.txt` | what `update.sh` collects |
| `exclude.txt` | what it skips |
| `docs/cachy-splash/` | notes and logo generator for the login splash |
